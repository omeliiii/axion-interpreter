defmodule AxionInterpreter.Kujira.CoinBehaviour do
  @moduledoc """
  Defines the behaviour for parsing coins within the Axion ecosystem using the Kujira protocol.

  This behaviour specifies a single callback, `parse_coins/2`, which is responsible for parsing
  coin amounts based on the provided channel and amounts.

  ## Callbacks

    * `parse_coins/2` - Parses coin amounts using the specified channel and amounts.

  ## Example Implementation

      defmodule MyCoinParser do
        @behaviour AxionInterpreter.Kujira.CoinBehaviour

        @impl true
        def parse_coins(channel, amounts) do
          # Implementation logic here
        end
      end
  """

  @callback parse_coins(String.t(), String.t()) :: {:ok, list()} | {:error, any()}
end
