#!/usr/bin/env bash

# Script to compare dialyzer performance with and without incremental mode
# This script tests the incremental mode feature we just implemented

set -e

PROJECT_DIR="/Users/chase/code/dialyxir_incremental_test"
RESULTS_DIR="$PROJECT_DIR/dialyzer_results"

echo "🔍 Dialyzer Incremental Mode Comparison Test"
echo "============================================="
echo ""

# Create results directory
mkdir -p "$RESULTS_DIR"

# Function to run dialyzer and capture timing
run_dialyzer_test() {
    local mode=$1
    local config_file=$2
    local output_file=$3
    
    echo "📊 Testing $mode mode..."
    
    # Backup original mix.exs
    cp "$PROJECT_DIR/mix.exs" "$PROJECT_DIR/mix.exs.backup"
    
    # Apply configuration
    cp "$config_file" "$PROJECT_DIR/mix.exs"
    
    # Clean any existing PLTs
    rm -rf "$PROJECT_DIR/_build/dev/dialyxir_*.plt" 2>/dev/null || true
    
    # Run dialyzer and capture output with timing
    echo "  Running dialyzer (this may take a while for first run)..."
    start_time=$(date +%s.%N)
    
    if mix dialyzer --ignore-exit-status > "$output_file" 2>&1; then
        end_time=$(date +%s.%N)
        duration=$(echo "$end_time - $start_time" | bc)
        echo "  ✅ Completed in ${duration}s"
        echo "  📄 Output saved to: $output_file"
    else
        end_time=$(date +%s.%N)
        duration=$(echo "$end_time - $start_time" | bc)
        echo "  ⚠️  Completed with warnings in ${duration}s"
        echo "  📄 Output saved to: $output_file"
    fi
    
    # Restore original mix.exs
    mv "$PROJECT_DIR/mix.exs.backup" "$PROJECT_DIR/mix.exs"
    
    echo ""
}

# Create configuration files
echo "📝 Creating test configurations..."

# Standard mode configuration
cat > "$RESULTS_DIR/mix_standard.exs" << 'EOF'
defmodule DialyxirIncrementalTest.MixProject do
  use Mix.Project

  def project do
    [
      app: :dialyxir_incremental_test,
      version: "0.1.0",
      elixir: "~> 1.15",
      elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      aliases: aliases(),
      deps: deps(),
      compilers: [:phoenix_live_view] ++ Mix.compilers(),
      listeners: [Phoenix.CodeReloader],
      dialyzer: [
        incremental: false
      ]
    ]
  end

  def application do
    [
      mod: {DialyxirIncrementalTest.Application, []},
      extra_applications: [:logger, :runtime_tools]
    ]
  end

  def cli do
    [
      preferred_envs: [precommit: :test]
    ]
  end

  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  defp deps do
    [
      {:phoenix, "~> 1.8.1"},
      {:phoenix_html, "~> 4.1"},
      {:phoenix_live_reload, "~> 1.2", only: :dev},
      {:phoenix_live_view, "~> 1.1.0"},
      {:lazy_html, ">= 0.1.0", only: :test},
      {:phoenix_live_dashboard, "~> 0.8.3"},
      {:esbuild, "~> 0.10", runtime: Mix.env() == :dev},
      {:tailwind, "~> 0.3", runtime: Mix.env() == :dev},
      {:heroicons,
       github: "tailwindlabs/heroicons",
       tag: "v2.2.0",
       sparse: "optimized",
       app: false,
       compile: false,
       depth: 1},
      {:telemetry_metrics, "~> 1.0"},
      {:telemetry_poller, "~> 1.0"},
      {:gettext, "~> 0.26"},
      {:jason, "~> 1.2"},
      {:dns_cluster, "~> 0.2.0"},
      {:bandit, "~> 1.5"},
      {:dialyxir, "~> 1.4", only: [:dev], runtime: false}
    ]
  end

  defp aliases do
    [
      setup: ["deps.get", "assets.setup", "assets.build"],
      "assets.setup": ["tailwind.install --if-missing", "esbuild.install --if-missing"],
      "assets.build": ["compile", "tailwind dialyxir_incremental_test", "esbuild dialyxir_incremental_test"],
      "assets.deploy": [
        "tailwind dialyxir_incremental_test --minify",
        "esbuild dialyxir_incremental_test --minify",
        "phx.digest"
      ],
      precommit: ["compile --warning-as-errors", "deps.unlock --unused", "format", "test"]
    ]
  end
end
EOF

# Incremental mode configuration
cat > "$RESULTS_DIR/mix_incremental.exs" << 'EOF'
defmodule DialyxirIncrementalTest.MixProject do
  use Mix.Project

  def project do
    [
      app: :dialyxir_incremental_test,
      version: "0.1.0",
      elixir: "~> 1.15",
      elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      aliases: aliases(),
      deps: deps(),
      compilers: [:phoenix_live_view] ++ Mix.compilers(),
      listeners: [Phoenix.CodeReloader],
      dialyzer: [
        incremental: true
      ]
    ]
  end

  def application do
    [
      mod: {DialyxirIncrementalTest.Application, []},
      extra_applications: [:logger, :runtime_tools]
    ]
  end

  def cli do
    [
      preferred_envs: [precommit: :test]
    ]
  end

  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  defp deps do
    [
      {:phoenix, "~> 1.8.1"},
      {:phoenix_html, "~> 4.1"},
      {:phoenix_live_reload, "~> 1.2", only: :dev},
      {:phoenix_live_view, "~> 1.1.0"},
      {:lazy_html, ">= 0.1.0", only: :test},
      {:phoenix_live_dashboard, "~> 0.8.3"},
      {:esbuild, "~> 0.10", runtime: Mix.env() == :dev},
      {:tailwind, "~> 0.3", runtime: Mix.env() == :dev},
      {:heroicons,
       github: "tailwindlabs/heroicons",
       tag: "v2.2.0",
       sparse: "optimized",
       app: false,
       compile: false,
       depth: 1},
      {:telemetry_metrics, "~> 1.0"},
      {:telemetry_poller, "~> 1.0"},
      {:gettext, "~> 0.26"},
      {:jason, "~> 1.2"},
      {:dns_cluster, "~> 0.2.0"},
      {:bandit, "~> 1.5"},
      {:dialyxir, "~> 1.4", only: [:dev], runtime: false}
    ]
  end

  defp aliases do
    [
      setup: ["deps.get", "assets.setup", "assets.build"],
      "assets.setup": ["tailwind.install --if-missing", "esbuild.install --if-missing"],
      "assets.build": ["compile", "tailwind dialyxir_incremental_test", "esbuild dialyxir_incremental_test"],
      "assets.deploy": [
        "tailwind dialyxir_incremental_test --minify",
        "esbuild dialyxir_incremental_test --minify",
        "phx.digest"
      ],
      precommit: ["compile --warning-as-errors", "deps.unlock --unused", "format", "test"]
    ]
  end
end
EOF

echo "✅ Configuration files created"
echo ""

# Change to project directory
cd "$PROJECT_DIR"

# Test 1: Standard mode (first run)
run_dialyzer_test "Standard" "$RESULTS_DIR/mix_standard.exs" "$RESULTS_DIR/standard_first_run.txt"

# Test 2: Incremental mode (first run)
run_dialyzer_test "Incremental" "$RESULTS_DIR/mix_incremental.exs" "$RESULTS_DIR/incremental_first_run.txt"

# Test 3: Standard mode (second run - should be similar to first)
run_dialyzer_test "Standard (2nd run)" "$RESULTS_DIR/mix_standard.exs" "$RESULTS_DIR/standard_second_run.txt"

# Test 4: Incremental mode (second run - should be faster)
run_dialyzer_test "Incremental (2nd run)" "$RESULTS_DIR/mix_incremental.exs" "$RESULTS_DIR/incremental_second_run.txt"

# Test 5: Make a small change and test incremental again
echo "🔧 Making a small change to test incremental behavior..."
echo "# Small change for incremental test" >> "$PROJECT_DIR/lib/dialyxir_incremental_test/problematic_module.ex"

run_dialyzer_test "Incremental (after change)" "$RESULTS_DIR/mix_incremental.exs" "$RESULTS_DIR/incremental_after_change.txt"

echo "📊 Results Summary"
echo "=================="
echo ""
echo "All test results are saved in: $RESULTS_DIR"
echo ""
echo "Files created:"
echo "  - standard_first_run.txt"
echo "  - incremental_first_run.txt"
echo "  - standard_second_run.txt"
echo "  - incremental_second_run.txt"
echo "  - incremental_after_change.txt"
echo ""
echo "🔍 To analyze the results:"
echo "  1. Check the timing differences between runs"
echo "  2. Look for 'incremental' mentions in the output"
echo "  3. Compare PLT file sizes and locations"
echo ""
echo "💡 Expected behavior:"
echo "  - First runs should be similar in time (building PLTs)"
echo "  - Second incremental run should be faster"
echo "  - After changes, incremental should still be faster than standard"
echo ""
echo "✅ Test completed! Check the results directory for detailed output."
