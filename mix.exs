defmodule Interpreter.MixProject do
  use Mix.Project

  @version "0.4.0"
  @source_url "https://github.com/alessandromelillo/axion-interpreter"

  def project do
    [
      app: :axion_interpreter,
      version: @version,
      elixir: "~> 1.16",
      start_permanent: Mix.env() == :prod,
      elixirc_paths: elixirc_paths(Mix.env()),
      deps: deps(),
      description: "High-performance Cosmos SDK blockchain event interpreter built on OTP",
      source_url: @source_url,
      docs: docs(),
      dialyzer: [
        plt_add_apps: [:mix, :ex_unit],
        plt_file: {:no_warn, "priv/plts/dialyzer.plt"}
      ],
      aliases: aliases()
    ]
  end

  def application do
    [
      mod: {AxionInterpreter.Application, []},
      extra_applications: [:logger]
    ]
  end

  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  defp deps do
    [
      {:kujira, "~> 0.1.51"},
      {:gun, "~> 2.0.1", hex: :grpc_gun, override: true},
      {:memoize, "~> 1.4"},
      {:mox, "~> 1.1", only: :test},
      # NOTE: Credo 1.7.7 has a regex incompatibility with OTP 28. Uncomment when fixed upstream.
      # {:credo, "~> 1.7", only: [:dev, :test], runtime: false},
      {:dialyxir, "~> 1.4", only: [:dev, :test], runtime: false},
      {:ex_doc, "~> 0.31", only: :dev, runtime: false}
    ]
  end

  defp docs do
    [
      main: "readme",
      extras: ["README.md"],
      source_ref: "v#{@version}"
    ]
  end

  defp aliases do
    [
      quality: ["compile --warnings-as-errors", "credo --strict", "dialyzer"]
    ]
  end
end
