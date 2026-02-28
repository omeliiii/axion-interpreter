import Config

# Runtime configuration for production secrets.
# These values are loaded from environment variables at runtime,
# NOT at compile time — ensuring no secrets are ever committed to source control.

if config_env() == :prod do
  config :axion_interpreter,
    rpc_endpoint: System.fetch_env!("AXION_RPC_ENDPOINT"),
    ws_endpoint: System.fetch_env!("AXION_WS_ENDPOINT"),
    kujira_coin_module: AxionInterpreter.Kujira.Coin
end
