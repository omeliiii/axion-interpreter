defmodule AxionInterpreter.Kujira.Coin do
  @moduledoc """
  This module provides functions for parsing coins within the Axion ecosystem using the Kujira protocol.

  It implements the `AxionInterpreter.Kujira.CoinBehaviour` behaviour to ensure consistency and standardization
  of the coin parsing process.

  ## Functions

    * `parse_coins/2` - Parses coin amounts using the specified Axion channel.

  ## Examples

      iex> AxionInterpreter.Kujira.Coin.parse_coins("channel-1", [%{denom: "ukuji", amount: "1000"}])
      {:ok, [%{denom: "ukuji", amount: 1000}]}
  """

  @behaviour AxionInterpreter.Kujira.CoinBehaviour

  @doc """
  Parses the given amounts of coins using the specified Axion channel.

  This function delegates the parsing logic to `Kujira.Coin.parse_coins/2`.

  ## Parameters

    * `axion_channel` - The channel through which the coins are being parsed.
    * `amounts` - A list of coin amounts to be parsed.

  ## Examples

      iex> AxionInterpreter.Kujira.Coin.parse_coins("channel-1", [%{denom: "ukuji", amount: "1000"}])
      {:ok, [%{denom: "ukuji", amount: 1000}]}

  """
  @impl AxionInterpreter.Kujira.CoinBehaviour
  def parse_coins(axion_channel, amounts) do
    Kujira.Coin.parse_coins(axion_channel, amounts)
  end
end
