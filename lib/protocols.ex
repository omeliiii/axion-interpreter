defmodule AxionInterpreter.Protocols do
  @moduledoc """
  Protocols protocol
  """

  use Memoize
  require Logger

  import AxionInterpreter.MemoFromSourceGenerator

  defmemo_from_json(:protocols_details, "data", "protocols.json")
  defmemo_from_json(:commission_recipients, "data", "commission_recipients.json")

  def get_protocol_from_message(message, nil) do
    get_protocol_from_message(message)
  end

  @doc """
  Takes a transaction message and extracts the underlying kujira protocol.

  ## Examples

      iex> tx_hash = "..."
      iex> {:ok, tx64} = Base.decode64(tx_hash)
      iex> tx = Kujira.decode_tx(tx64)
      iex> %{
      ...>   TxResult: %{
      ...>     tx: %{
      ...>       body: %{
      ...>         messages: messages
      ...>       },
      ...>       auth_info: %{
      ...>         fee: %{
      ...>           amount: fee_amounts
      ...>         }
      ...>       }
      ...>     }
      ...>   }
      ...> } = tx
      iex> protocols = Protocols.get_protocol_from_message(hd(messages), extra_protocols)
      iex> protocols
      ["Fin", "Fin"]
  """
  @spec get_protocol_from_message(any(), list()) :: {:ok, any()} | {:error, String.t()}
  def get_protocol_from_message(message, extra_contracts \\ []) do
    Logger.debug("Getting protocol from message")

    with {:ok, %{"protocols" => protocols}} <- protocols_details() do
      all_protocols = if extra_contracts == [], do: protocols, else: merge_extra_contracts(protocols, extra_contracts)
      protocol = get_protocol(all_protocols, message)

      if protocol != nil do
        {:ok, protocol}
      else
        {:warn, %{protocol_name: "Protocol not supported yet.", contract_address: message.contract}}
      end
    end
  end

  def get_protocol_from_message_no_contracts(message, %{"Axion.League" => league_code_id, "Axion.Referral" => referral_code_id}) do
    Logger.debug("Getting protocol from message without extra contracts #{inspect message.code_id}")

    case message.code_id do
      ^league_code_id -> {:ok, %{protocol_name: "Axion.League"}}
      ^referral_code_id -> {:ok, %{protocol_name: "Axion.Referral"}}
      _ -> {:warn, %{protocol_name: "Protocol not supported yet."}}
    end
  end

  defp merge_extra_contracts(protocols_from_json, extra_contracts) do
    Enum.reduce(extra_contracts, protocols_from_json, &update_protocol/2)
  end

  defp update_protocol(%{name: protocol_name, contract_name: contract_name, id: address}, protocols) do
    Enum.map(protocols, fn protocol ->
      if protocol["name"] == protocol_name do
        update_contracts(protocol, address, contract_name)
      else
        protocol
      end
    end)
  end

  defp update_contracts(protocol, address, contract_name) do
    Map.update!(protocol, "contracts", fn contracts ->
      [%{"address" => address, "name" => contract_name} | contracts]
    end)
  end

  defp get_protocol(protocol_list, message) do
    protocols =
      protocol_list
      |> Enum.map(&extract_protocol_info(&1, message.contract))
      |> Enum.filter(&(&1 != nil))

    if Enum.empty?(protocols) do
      nil
    else
      hd(protocols)
    end
  end

  defp extract_protocol_info(protocol, contract_address) do
    Enum.reduce(protocol["contracts"], nil, fn contract, acc ->
      if contract["address"] == contract_address do
        %{
          protocol_name: protocol["name"],
          contract_address: contract["address"],
          contract_name: contract["name"],
          den: contract["den"],
          num: contract["num"]
        }
      else
        acc
      end
    end)
  end
end