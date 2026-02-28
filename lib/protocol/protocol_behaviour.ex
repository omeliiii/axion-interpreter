defmodule AxionInterpreter.Protocol.Behaviour do
  @moduledoc """
  Defines the protocols' interface
  """

  @callback parse_tx(axion_channel :: term, expandedTx :: term) :: {:ok, protocolTx :: term} | {:error}
end