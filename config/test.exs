import Config

# We don't run a server during test. If one is required,
# you can enable the server option below.
config :dialyxir_incremental_test, DialyxirIncrementalTestWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "JPs3FvI/Sx84WCX8P2E/E1cxoSV1ieO5JwNkfZXO4OtOTnT0b4XGbsV+1jfK/lsq",
  server: false

# Print only warnings and errors during test
config :logger, level: :warning

# Initialize plugs at runtime for faster test compilation
config :phoenix, :plug_init_mode, :runtime

# Enable helpful, but potentially expensive runtime checks
config :phoenix_live_view,
  enable_expensive_runtime_checks: true
