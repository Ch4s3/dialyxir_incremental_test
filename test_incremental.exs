# Quick test to verify CLI flag parsing
{opts, _, dargs} = OptionParser.parse(["--incremental"], strict: [incremental: :boolean])
IO.puts("opts: #{inspect(opts)}")
IO.puts("dargs: #{inspect(dargs)}")
IO.puts("incremental value: #{inspect(opts[:incremental])}")
