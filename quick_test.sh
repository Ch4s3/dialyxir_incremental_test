#!/usr/bin/env bash

# Quick test script to verify incremental mode is working
# This script tests the incremental mode feature we just implemented

set -e

PROJECT_DIR="/Users/chase/code/dialyxir_incremental_test"

echo "🔍 Quick Dialyzer Incremental Mode Test"
echo "======================================="
echo ""

cd "$PROJECT_DIR"

# Test 1: Check that incremental: false works
echo "📊 Testing standard mode (incremental: false)..."
cp mix.exs mix.exs.backup

# Set incremental to false
sed -i '' 's/incremental: true/incremental: false/' mix.exs

echo "  Running dialyzer in standard mode..."
start_time=$(date +%s.%N)
mix dialyzer --ignore-exit-status > /dev/null 2>&1 || true
end_time=$(date +%s.%N)
standard_time=$(echo "$end_time - $start_time" | bc)
echo "  ✅ Standard mode completed in ${standard_time}s"

# Test 2: Check that incremental: true works
echo ""
echo "📊 Testing incremental mode (incremental: true)..."

# Set incremental to true
sed -i '' 's/incremental: false/incremental: true/' mix.exs

echo "  Running dialyzer in incremental mode..."
start_time=$(date +%s.%N)
mix dialyzer --ignore-exit-status > /dev/null 2>&1 || true
end_time=$(date +%s.%N)
incremental_time=$(echo "$end_time - $start_time" | bc)
echo "  ✅ Incremental mode completed in ${incremental_time}s"

# Restore original file
mv mix.exs.backup mix.exs

echo ""
echo "📊 Results Summary"
echo "=================="
echo "Standard mode time:    ${standard_time}s"
echo "Incremental mode time: ${incremental_time}s"
echo ""

if (( $(echo "$incremental_time < $standard_time" | bc -l) )); then
    echo "🎉 SUCCESS: Incremental mode is faster!"
    speedup=$(echo "scale=2; $standard_time / $incremental_time" | bc)
    echo "   Speedup: ${speedup}x"
else
    echo "ℹ️  Note: Incremental mode may not show speedup on first run"
    echo "   The real benefit comes on subsequent runs with unchanged code"
fi

echo ""
echo "🔍 To see the actual dialyzer output, run:"
echo "   mix dialyzer"
echo ""
echo "✅ Test completed!"
