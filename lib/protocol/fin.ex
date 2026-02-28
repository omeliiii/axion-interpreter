defmodule AxionInterpreter.Protocol.Fin do
  @moduledoc """
  Interpreter for kujira Fin protocol
  """

  require Logger

  alias AxionInterpreter.Protocol
  alias AxionInterpreter.Protocol.Utils

  @behaviour Protocol.Behaviour

  @impl Protocol.Behaviour
  def parse_tx(axion_channel, normalized_tx = %{msg: msg, logs: logs, sender: sender, tx_hash: tx_hash}) do
    Logger.info("Parsing transaction for FIN")

    with {:ok, %{type: type, order_idxs: order_idxs, price: price}} <- determine_type(msg),
         {:ok, fin_tx} <- Map.update!(normalized_tx, :attributes, &Map.merge(&1, %{type: type, order_idxs: order_idxs, price: price, tx_hash: tx_hash}))
                          |> add_attributes_to_map(logs, type, sender, axion_channel) do

      Logger.debug("FIN Transaction parsed: #{inspect(fin_tx)}")
      {:ok, fin_tx}
    else
      {:error, reason} -> {:error, "Cannot parse FIN transaction with reason: #{reason}"}
      err -> {:error, "Cannot parse FIN transaction: #{err}"}
    end
  end

  defp determine_type(%{"submit_order" => %{"price" => price}}) do
    {
      :ok,
      %{
        type: :submit,
        order_idxs: nil,
        price: price
      }
    }
  end

  defp determine_type(%{"retract_order" => %{"order_idx" => id}}) do
    {
      :ok,
      %{
        type: :retract,
        order_idxs: [id],
        price: nil
      }
    }
  end

  defp determine_type(%{"retract_orders" => %{"order_idxs" => ids}}) do
    {
      :ok,
      %{
        type: :retract,
        order_idxs: ids,
        price: nil
      }
    }
  end

  defp determine_type(%{"withdraw_order" => %{"order_idx" => id}}) do
    {
      :ok,
      %{
        type: :withdraw,
        order_idxs: [id],
        price: nil
      }
    }
  end

  defp determine_type(%{"withdraw_orders" => %{"order_idxs" => ids}}) do
    {
      :ok,
      %{
        type: :withdraw,
        order_idxs: ids,
        price: nil
      }
    }
  end

  defp determine_type(%{"swap" => _}) do
    {
      :ok,
      %{
        type: :swap,
        order_idxs: nil,
        price: nil
      }
    }
  end

  defp determine_type(_),
       do: {:error, :not_found}

  defp add_attributes_to_map(map, logs, type, sender, axion_channel) do
    keys = case type do
      :submit -> [:spent, :order_idxs]
      :retract -> [:received]
      :withdraw -> [:received, :commission]
      :swap -> [:spent, :received, :commission]
    end

    Enum.reduce_while(keys, {:ok, map}, fn key, {:ok, current_map} ->
      case Utils.add_attributes_to_map(current_map, logs, key, sender, axion_channel) do
        {:ok, _} = result -> {:cont, result}
        error -> {:halt, error}
      end
    end)
  end
end
