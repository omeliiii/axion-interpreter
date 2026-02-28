defmodule AxionInterpreter.Transactions do
  @moduledoc """
  Transaction decoder
  """

  alias AxionInterpreter.Protocol.Utils
  alias AxionInterpreter.Protocols

  require Logger

  @doc """
  Takes a Cosmos V1Beta1 transaction event and expands the transaction hash into a JSON object.

  ## Examples

      iex> tx_event = %{TxResult: %{tx: tx}}
      iex> {:ok, expanded_tx_event} = Transactions.expand_transaction(tx_event)
      iex> %{TxResult: %{tx: tx}} = expanded_tx_event
      iex> %{body: _} = tx
  """
  @spec expand_transaction(map()) :: {:ok, map()} | {:error, any()}
  def expand_transaction(tx_event = %{TxResult: %{tx: tx}}) do
    with {:ok, tx64} <- Base.decode64(tx),
         expanded_tx <- Kujira.decode_tx(tx64) do
      expanded_tx_event = put_in(tx_event, [:TxResult, :tx], expanded_tx)
      {:ok, expanded_tx_event}
    else
      error -> {:error, error}
    end
  end

  @doc false
  def expand_transaction(_) do
    {:error, "Invalid transaction event"}
  end

  @doc """
  Builds the transaction hash from the transaction object.

  ## Examples

      iex> tx_event = %{TxResult: %{tx: tx}}
      iex> {:ok, expanded_tx_event} = Transactions.expand_transaction(tx_event)
      iex> %{TxResult: %{tx: tx}} = expanded_tx_event
      iex> hash = Transactions.get_tx_hash(tx)
      iex> hash
      "033D7D54E5BC9C72773AEEE08BDB5BFB6AFB1ECD1EF63927F056364E625585E7"
  """
  @spec get_tx_hash(String.t()) :: {:ok, String.t()} | {:error, String.t()}
  def get_tx_hash(tx) when is_binary(tx) do
    Logger.debug("Getting transaction hash")

    case Base.decode64(tx) do
      {:ok, tx_binary} ->
        tx_hash = Base.encode16(:crypto.hash(:sha256, tx_binary))
        Logger.debug("Got transaction hash: #{tx_hash}")
        {:ok, tx_hash}

      :error ->
        {:error, "Cannot decode base64 transaction for hash computation"}
    end
  end

  def get_tx_hash(_), do: {:error, "Invalid input: expected a base64-encoded binary"}

  @doc """
  Compacts transaction event into a normalized structure.

  ## Examples

      iex> axion_channel = "channel"
      iex> messages = [%{sender: "sender1", msg: %{"key": "value1"}}, %{sender: "sender2", msg: %{"key": "value2"}}]
      iex> logs = [%{"msg_index": 0}, %{"msg_index": 1}]
      iex> tx_hash = "033D7D54E5BC9C72773AEEE08BDB5BFB6AFB1ECD1EF63927F056364E625585E7"
      iex> fee_amounts = [%{denom: "denom1", amount: "10"}, %{denom: "denom2", amount: "20"}]
      iex> normalized = Transactions.normalize_tx_event(axion_channel, messages, logs, tx_hash, fee_amounts, height)
      iex> List.first(normalized)
      %{
        attributes: %{},
        fee: {:ok, ["10denom1", "20denom2"]},
        logs: [%{"msg_index" => 0}],
        msg: %{"key": "value1"},
        protocol: %{protocol_name: "protocol1"},
        sender: "sender1",
        height: "14050500",
        tx_hash: "033D7D54E5BC9C72773AEEE08BDB5BFB6AFB1ECD1EF63927F056364E625585E7"
      }
  """
  @spec normalize_tx_event(String.t(), list(), any(), list(), map(), String.t(), list(), String.t()) :: {:ok, list()} | {:error, String.t()}
  def normalize_tx_event(axion_channel, extra_contracts, code_ids, messages, result, tx_hash, fee_amounts, height) do
    Logger.debug("Normalizing transaction event")

    normalized =
      messages
      |> Enum.filter(&(match?(%Cosmwasm.Wasm.V1.MsgExecuteContract{}, &1) || match?(%Cosmwasm.Wasm.V1.MsgInstantiateContract{}, &1)))
      |> Enum.with_index()
      |> Enum.map(fn {msg, index} ->
        cond do
          match?(%Cosmwasm.Wasm.V1.MsgExecuteContract{}, msg) ->
            Logger.info("Normalizing MsgExecuteContract event")

            %{
              sender: msg.sender,
              contract: msg.contract,
              protocol: elem(Protocols.get_protocol_from_message(msg, extra_contracts), 1),
              msg: decode_msg(msg),
              msg_index: index,
              height: height,
              logs: get_logs_by_msg_index(result, index),
              tx_hash: tx_hash,
              fee: get_fees(axion_channel, fee_amounts),
              attributes: %{}
            }

          match?(%Cosmwasm.Wasm.V1.MsgInstantiateContract{}, msg) ->
            Logger.info("Normalizing MsgInstantiateContract event")

            %{
              sender: msg.sender,
              label: msg.label,
              protocol: elem(Protocols.get_protocol_from_message_no_contracts(msg, code_ids), 1),
              msg: decode_msg(msg),
              msg_index: index,
              height: height,
              logs: get_logs_by_msg_index(result, index),
              tx_hash: tx_hash,
              fee: get_fees(axion_channel, fee_amounts),
              attributes: %{}
            }
        end
      end)

    Logger.debug("Normalized transaction: #{inspect(normalized)}")

    {:ok, normalized}
  end

  # decodes GRPC message that is already a JSON
  defp decode_msg(message = %{msg: %{_: %{_: _}}}) do
    message.msg
  end

  # decodes WebSocket message that is a string
  defp decode_msg(%{msg: msg}) do
    Jason.decode!(msg)
  end

  @doc """
  Extracts fees from the transaction and parses the denom into a Kujira token.
  """
  @spec get_fees(String.t(), list()) :: list() | nil
  def get_fees(_, []), do: nil

  def get_fees(axion_channel, fee_amounts) do
    amounts = Enum.map_join(fee_amounts, ", ", fn %{denom: denom, amount: amount} -> "#{amount}#{denom}" end)

    case Utils.get_kujira_coin_module().parse_coins(axion_channel, amounts) do
      {:ok, coins} ->
        Utils.parse_kujira_coins(coins)

      {:error, reason} ->
        Logger.error("Unable to get fees from transaction: #{inspect(reason)}")
        nil
    end
  end

  defp get_logs_by_msg_index(%{log: logs}, msg_index) do
    Jason.decode!(logs)
    |> Enum.filter(&(&1["msg_index"]) == msg_index)
    |> Enum.flat_map(&Utils.get_from_map_by_key(&1, :events))
  end

  defp get_logs_by_msg_index(%{events: events}, msg_index) do
    events
    |> Enum.filter(fn event ->
      event.attributes
      |> Enum.any?(fn attr -> (attr.key == :msg_index or attr.key == "msg_index") and attr.value == to_string(msg_index) end)
    end)
  end

end
