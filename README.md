# ⚡ Axion Interpreter

> High-performance **Cosmos SDK blockchain event interpreter** built on Elixir/OTP, designed for real-time monitoring and processing of on-chain transactions on [Kujira](https://kujira.app/) Network.

[![Elixir](https://img.shields.io/badge/Elixir-1.16+-4B275F?style=flat-square&logo=elixir)](https://elixir-lang.org/)
[![OTP](https://img.shields.io/badge/OTP-26+-B83998?style=flat-square)](https://www.erlang.org/)
[![License](https://img.shields.io/badge/License-MIT-blue?style=flat-square)](LICENSE)

---

## Why Elixir?

This project is intentionally built on **Elixir/OTP** because blockchain event processing demands exactly the properties that the BEAM VM delivers:

| Challenge | Elixir/OTP Solution |
|---|---|
| **Concurrent WebSocket + RPC connections** | Lightweight BEAM processes (~2KB each) |
| **Fault tolerance** (nodes go down, events are malformed) | Supervision trees with automatic restart strategies |
| **Backpressure** (chain produces blocks faster than we process) | GenStage / Broadway pipelines |
| **Hot code upgrades** in production | OTP releases with zero-downtime deploys |
| **Pattern matching on complex nested Protobuf structures** | First-class pattern matching on deeply nested maps |

---

## Architecture

### System Overview

```
┌─────────────────────────────────────────────────────────┐
│                   Cosmos SDK Node                        │
│              (Kujira / CometBFT)                         │
└──────────┬────────────────────┬──────────────────────────┘
           │ WebSocket (base64) │ gRPC (Protobuf.Any)
           ▼                    ▼
┌──────────────────────────────────────────────────────────┐
│              AxionInterpreter.Interpreter                 │
│   ┌──────────────────────────────────────────────────┐   │
│   │           decode_tx/4 (Entry Point)               │   │
│   │  • Base64 → Protobuf decode (WebSocket)           │   │
│   │  • Google.Protobuf.Any unwrap (gRPC)              │   │
│   └────────────────────┬─────────────────────────────┘   │
│                        ▼                                  │
│   ┌──────────────────────────────────────────────────┐   │
│   │         Transactions.normalize_tx_event/8         │   │
│   │  • Filter CosmWasm messages                       │   │
│   │  • Extract logs, fees, protocol metadata          │   │
│   │  • Build normalized tx structure                  │   │
│   └────────────────────┬─────────────────────────────┘   │
│                        ▼                                  │
│   ┌──────────────────────────────────────────────────┐   │
│   │          Protocol.Behaviour.parse_tx/2            │   │
│   │  ┌──────┐  ┌──────────┐  ┌──────────────┐       │   │
│   │  │ Fin  │  │  League  │  │   Referral   │       │   │
│   │  └──────┘  └──────────┘  └──────────────┘       │   │
│   └──────────────────────────────────────────────────┘   │
└──────────────────────────────────────────────────────────┘
```

### Supervision Tree

```mermaid
graph TD
    A["AxionInterpreter.Supervisor<br/><small>strategy: :rest_for_one</small>"] --> B["🔌 WebSocket Manager<br/><small>(future)</small>"]
    A --> C["📊 Block Tracker<br/><small>(future)</small>"]
    A --> D["⚙️ Event Pipeline<br/><small>(future)</small>"]

    style A fill:#4B275F,color:#fff,stroke:#333
    style B fill:#2d3748,color:#a0aec0,stroke:#4a5568,stroke-dasharray:5
    style C fill:#2d3748,color:#a0aec0,stroke:#4a5568,stroke-dasharray:5
    style D fill:#2d3748,color:#a0aec0,stroke:#4a5568,stroke-dasharray:5
```

The `:rest_for_one` strategy ensures cascading restarts: if the WebSocket connection drops, the block tracker and pipeline are restarted in order.

### Data Flow

```
On-chain Event → Base64/Protobuf Decode → Message Filtering
    → Protocol Detection → Attribute Extraction → Normalized Output
```

Each step is a pure function with well-defined input/output types, enabling:
- **Unit testing** at every layer
- **Mock injection** via `Mox` behaviours
- **Protocol extensibility** via the `Protocol.Behaviour` callback

---

## Supported Protocols

| Protocol | Operations | Module |
|----------|-----------|--------|
| **Fin** (DEX) | `submit_order`, `retract_order`, `withdraw_order`, `swap` | `Protocol.Fin` |
| **Axion League** | `participate`, `donate`, `refund`, `claim`, `set_winners`, `instantiate` | `Protocol.Axion.League` |
| **Axion Referral** | `gen_code`, `claim_rewards`, `instantiate` | `Protocol.Axion.Referral` |

Adding a new protocol requires:
1. Create a module implementing `Protocol.Behaviour`
2. Add the protocol's contract addresses to `priv/data/protocols.json`

---

## Getting Started

### Prerequisites

- **Elixir** >= 1.16
- **Erlang/OTP** >= 26
- **Git**

### Installation

```bash
# Clone the repository
git clone https://github.com/alessandromelillo/axion-interpreter.git
cd axion-interpreter

# Install dependencies
mix deps.get

# Compile the project
mix compile
```

### Configuration

The interpreter uses `config/config.exs` for compile-time settings and `config/runtime.exs` for production secrets:

```elixir
# config/config.exs
config :axion_interpreter, :kujira_coin_module, AxionInterpreter.Kujira.Coin

# config/runtime.exs (production — loaded from env vars)
config :axion_interpreter,
  rpc_endpoint: System.fetch_env!("AXION_RPC_ENDPOINT"),
  ws_endpoint: System.fetch_env!("AXION_WS_ENDPOINT")
```

### Running Tests

```bash
# Run the full test suite
mix test

# Run with verbose output
mix test --trace

# Run the full quality pipeline (compile warnings + credo + dialyzer)
mix quality
```

### Static Analysis

```bash
# Credo (style & consistency)
mix credo --strict

# Dialyzer (type checking) — first run builds the PLT
mix dialyzer
```

---

## Usage

### Decoding a WebSocket Transaction

```elixir
# A raw transaction event from a Cosmos WebSocket subscription
tx_event = %{
  TxResult: %{
    tx: "CrMK...",  # base64-encoded transaction
    result: %{
      log: "[{\"msg_index\":0, ...}]"
    },
    height: "14050500"
  }
}

# Decode and parse the transaction
{:ok, parsed_txs} = AxionInterpreter.Interpreter.decode_tx(
  tx_event,
  "channel-0",       # axion_channel
  extra_contracts,   # additional protocol contracts
  code_ids           # code IDs for instantiation lookup
)

# Each parsed_tx contains:
# %{
#   sender: "kujira1...",
#   contract: "kujira1...",
#   protocol: %{protocol_name: "Fin", ...},
#   attributes: %{type: :swap, spent: [...], received: [...]},
#   tx_hash: "033D7D54...",
#   height: "14050500",
#   fee: [%{symbol: "KUJI", amount: 100, ...}]
# }
```

### Decoding a gRPC Transaction

```elixir
tx_event = %{
  tx: %Google.Protobuf.Any{type_url: "/cosmos.tx.v1beta1.Tx", value: <<...>>},
  raw_log: "[...]",
  txhash: "669EA11B...",
  height: "1"
}

{:ok, parsed_txs} = AxionInterpreter.Interpreter.decode_tx(
  tx_event, "channel-0", extra_contracts, code_ids
)
```

---

## Design Decisions

### Error Handling Strategy

- **Pattern matching** over `try/rescue` — errors are values, not exceptions
- **`with` chains** for composable, readable error pipelines
- **`Enum.reduce_while/3`** for safe accumulation with early termination
- Supervision trees handle truly unexpected crashes at the process level

### Security

- **No `String.to_atom/1`** with untrusted input — prevents BEAM atom table exhaustion (DoS vector)
- **`String.to_existing_atom/1`** used only where atoms are known at compile time
- **Runtime secrets** via `config/runtime.exs` — no credentials in source control
- **Mox behaviours** for dependency injection — no production code for test-only concerns

### Extensibility

The `Protocol.Behaviour` callback pattern enables adding new Cosmos protocol interpreters without modifying existing code:

```elixir
defmodule AxionInterpreter.Protocol.MyNewProtocol do
  @behaviour AxionInterpreter.Protocol.Behaviour

  @impl Protocol.Behaviour
  def parse_tx(axion_channel, normalized_tx) do
    # Your protocol-specific parsing logic
    {:ok, parsed_tx}
  end
end
```

---

## Project Structure

```
lib/
├── axion_interpreter/
│   └── application.ex          # OTP Application & Supervision Tree
├── interpreter.ex              # Entry point: decode_tx/4
├── transactions.ex             # Transaction expansion & normalization
├── protocols.ex                # Protocol detection from contract addresses
├── protocol/
│   ├── protocol_behaviour.ex   # @callback parse_tx/2
│   ├── utils.ex                # Shared utilities (coin parsing, log search)
│   ├── fin.ex                  # Kujira FIN DEX interpreter
│   └── axion/
│       ├── league.ex           # Axion League interpreter
│       └── referral.ex         # Axion Referral interpreter
├── kujira/
│   ├── kujira_coin_behaviour.ex # Behaviour for DI
│   └── kujira_coin.ex          # Production Kujira.Coin wrapper
└── macro/
    └── memo_from_source_generator.ex  # Memoization macros

config/
├── config.exs                  # Compile-time config
└── runtime.exs                 # Production secrets (env vars)

priv/data/
├── protocols.json              # Protocol contract registry
└── commission_recipients.json  # Commission recipient addresses

test/
├── interpreter_test.exs        # End-to-end decode tests (WS + gRPC)
├── transactions_test.exs       # Transaction normalization tests
├── protocols_test.exs          # Protocol detection tests
├── referral_test.exs           # Referral parsing tests
└── protocol/
    ├── utils_test.exs          # Utility function tests
    └── axion/
        └── leagues_test.exs    # League attribute tests
```

---

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/new-protocol`)
3. Ensure all checks pass: `mix quality`
4. Run the test suite: `mix test`
5. Submit a Pull Request

---

## License

MIT © Alessandro Melillo