defmodule AxionInterpreter.Application do
  @moduledoc """
  OTP Application module for AxionInterpreter.

  Defines the supervision tree for the blockchain event interpreter.
  The `:rest_for_one` strategy ensures that if a child process crashes,
  all subsequent children are restarted — preserving dependency ordering
  between connection, processing, and persistence layers.

  ## Architecture

  The supervision tree is designed for future expansion:

      AxionInterpreter.Supervisor (rest_for_one)
      ├── Future: WebSocket Connection Manager (GenServer)
      ├── Future: Block Height Tracker (GenServer + ETS)
      └── Future: Event Pipeline (Broadway / GenStage)

  Currently the application starts with an empty children list,
  serving as the OTP scaffolding for the interpreter library.
  """

  use Application

  @impl Application
  def start(_type, _args) do
    children = [
      # Future supervised processes:
      # {AxionInterpreter.Connection.WebSocket, []},
      # {AxionInterpreter.BlockTracker, []},
      # {AxionInterpreter.Pipeline, []}
    ]

    opts = [
      strategy: :rest_for_one,
      name: AxionInterpreter.Supervisor,
      max_restarts: 5,
      max_seconds: 30
    ]

    Supervisor.start_link(children, opts)
  end
end
