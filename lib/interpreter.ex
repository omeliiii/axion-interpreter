defmodule AxionInterpreter.Interpreter do
  @moduledoc """
  Entry point for kujira transaction event interpreter
  """

  alias AxionInterpreter.Transactions
  alias AxionInterpreter.Protocol

  require Logger

  @doc """
  Takes a Cosmos V1Beta1 transaction event, and extracts relevant information based on the transaction protocol.

  ## Examples

      iex> tx_event = %{
      ...>   TxResult: %{
      ...>     tx: "...",
      ...>     result: %{
      ...>       log: "[{\\\"msg_index\\\":0},{\\\"msg_index\\\":1},{\\\"msg_index\\\":2},{\\\"msg_index\\\":3},{\\\"msg_index\\\":4}]"
      ...>     }
      ...>   }
      ...> }
      iex> {:ok, txs} = AxionInterpreter.Interpreter.decode_tx(tx_event, nil)
      iex> length(txs)
      5

  """
  @spec decode_tx(map(), any(), any(), any()) :: {:ok, list()} | {:error, String.t()}
  # Decodes WebSocket transaction
  def decode_tx(tx_event = %{TxResult: %{tx: tx_base64}}, axion_channel, extra_contracts, code_ids) do
    try do
      with {:ok, %{TxResult: %{tx: %{body: %{messages: messages}, auth_info: %{fee: %{amount: fee_amounts}}}, result: result, height: height}} = _expanded_tx_event} <- Transactions.expand_transaction(tx_event),
           {:ok, tx_hash} <- Transactions.get_tx_hash(tx_base64),
           {:ok, normalized_txs} <- Transactions.normalize_tx_event(axion_channel, extra_contracts, code_ids, messages, result, tx_hash, fee_amounts, height),
           result <- Enum.map(normalized_txs, fn normalized_tx -> call_module_with_transaction(axion_channel, normalized_tx) end) do
        {:ok, result}
      else
        {:error, reason} -> {:error, "Unable to decode the WebSocket transaction: #{reason}"}
        other -> {:error, "Unable to decode the WebSocket transaction: #{inspect(other)}"}
      end
    rescue
      error -> Logger.error("Error decoding the WebSocket transaction: #{inspect(error)}")
               {:fatal, error}
    end
  end

  # Decodes GRPC transaction
  def decode_tx(%{tx: %Google.Protobuf.Any{} = tx, raw_log: log, txhash: tx_hash, height: height}, axion_channel, extra_contracts, code_ids) do
    %{body: %{messages: messages}, auth_info: %{fee: %{amount: fee_amounts}}} = Kujira.decode_any(tx)
    decoded_messages = messages |> Enum.map(&Kujira.decode_any/1)

    try do
      with {:ok, normalized_txs} <- Transactions.normalize_tx_event(axion_channel, extra_contracts, code_ids, decoded_messages, %{log: log}, tx_hash, fee_amounts, height),
           result <- Enum.map(normalized_txs, fn normalized_tx -> call_module_with_transaction(axion_channel, normalized_tx) end) do
        {:ok, result}
      else
        {:error, reason} -> {:error, "Unable to decode the GRPC transaction: #{reason}"}
        other -> {:error, "Unable to decode the GRPC transaction: #{inspect(other)}"}
      end
    rescue
      error -> Logger.error("Error decoding the GRPC transaction: #{inspect(error)}")
               {:fatal, error}
    end
  end

  defp call_module_with_transaction(axion_channel, normalized_tx = %{protocol: %{protocol_name: protocol_name}}) do
    case Protocol.Utils.get_protocol_module_from_string(protocol_name) do
      {:ok, protocol_module} ->
        case protocol_module.parse_tx(axion_channel, normalized_tx) do
          {:ok, parsed} ->
            parsed
            |> Map.drop([:logs, :msg])
          {:error, err} ->
            {:error, err}
        end
      {:error, _} ->
        {:not_found, normalized_tx}
      {:not_found, _} ->
        {:not_found, normalized_tx}
    end
  end
end
