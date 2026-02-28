defmodule AxionInterpreter.Protocol.Utils do
  @moduledoc """
  Utility for protocol modules
  """

  require Logger

  alias AxionInterpreter.Protocols

  @protocols_prefix "Elixir.AxionInterpreter.Protocol."

  @doc """
  Takes the protocol string and transforms it into the corresponding protocol module name atom.

  ## Examples

      iex> get_protocol_module_from_string("ProtocolName")
      iex> :Elixir.AxionInterpreter.Protocol.ProtocolName
  """
  @spec get_protocol_module_from_string(String.t()) :: atom()
  def get_protocol_module_from_string(protocol) do
    module_name = @protocols_prefix <> protocol
    try do
      {:ok, String.to_existing_atom(module_name)}
    rescue
      ArgumentError -> {:not_found, "Protocol not found: #{protocol}"}
    end
  end

  @doc """
  Extracts meaningful attributes from Kujira coin
  """
  @spec parse_kujira_coins(list()) :: map()
  def parse_kujira_coins(coins)

  def parse_kujira_coins(coins) do
    coins |> Enum.map(&parse_kujira_coin/1)
  end

  defp parse_kujira_coin(%{amount: amount, token: %{denom: denom, meta: %{name: name, symbol: symbol, decimals: decimals, png: png, svg: svg}}}) do
    %{
      amount: amount,
      denom: denom,
      name: name,
      symbol: symbol,
      decimals: decimals,
      png: png,
      svg: svg
    }
  end

  defp parse_kujira_coin(%{amount: amount, token: %{denom: denom}}) do
    %{
      amount: amount,
      denom: denom,
      name: nil,
      symbol: nil,
      decimals: nil,
      png: nil,
      svg: nil
    }
  end

  @doc """
  Retrieves the Kujira.Coin module (even mocked or not)
  """
  @spec get_kujira_coin_module() :: any()
  def get_kujira_coin_module() do
    Application.get_env(:axion_interpreter, :kujira_coin_module)
  end

  @doc """
  Retrieves the value associated with the given key from the map.

  The key is checked both as an atom and as a string. If the map contains
  the key as either an atom or a string, the corresponding value is returned.
  If the key is not found, `nil` is returned.

  ## Parameters

    - map: The map from which to retrieve the value.
    - key: The key to look for, either as an atom or as a string.

  ## Examples

      iex> map = %{"x" => 1, :y => 2}
      iex> MapUtils.get_from_map_by_key(map, "x")
      1

      iex> MapUtils.get_from_map_by_key(map, :y)
      2

      iex> MapUtils.get_from_map_by_key(map, "z")
      nil

  """
  @spec get_from_map_by_key(map, atom | String.t(), any) :: any | nil
  def get_from_map_by_key(map, key, default \\ nil) when is_map(map) do
    case key do
      k when is_atom(k) ->
        case Map.fetch(map, k) do
          {:ok, value} -> value
          :error ->
            string_key = Atom.to_string(k)
            Map.get(map, string_key, default)
        end

      k when is_binary(k) ->
        case Map.fetch(map, k) do
          {:ok, value} -> value
          :error ->
            atom_key = try do
              String.to_existing_atom(k)
            rescue
              ArgumentError -> nil
            end

            if atom_key, do: Map.get(map, atom_key, default), else: default
        end
    end
  end

  @doc """
  Retrieves the attribute's value with the given key
  """
  @spec get_attribute_value(any(), String.t()) :: any()
  def get_attribute_value(attributes, key) do
    attributes
    |> Enum.find(&(get_from_map_by_key(&1, :key) == key))
    |> case do
         %{value: value} -> value
         %{"value" => value} -> value
         _ -> nil
       end
  end

  @doc """
  Updates the `map` with attributes related to a `:spent` transaction.

  ## Parameters
    - `map`: The map to update.
    - `logs`: A list of logs containing transaction information.
    - `sender`: The identifier of the transaction sender.
    - `axion_channel`: The channel used for coin interpretation.

  ## Example

      iex> map = %{"attributes" => %{}}
      iex> logs = [%{"type" => "coin_spent", "attributes" => [%{"key" => "spender", "value" => "123"}, %{"key" => "amount", "value" => 10}]}]
      iex> sender = "123"
      iex> Utils.add_attributes_to_map(map, logs, :spent, sender, nil)
      %{"attributes" => %{spent: [%{denom: "kuji", amount: 10}]}}
  """
  @spec add_attributes_to_map(map :: map(), logs :: list(), :spent | :received | :commission, String.t(), String.t()) :: map()
  def add_attributes_to_map(map, logs, type, sender, axion_channel)

  def add_attributes_to_map(map, logs, :spent, sender, axion_channel) do
    finder = fn logs, log_type, attribute_key, sender -> find_log_by_type_key_value(logs, log_type, attribute_key, sender) end
    add_attributes(map, logs, "coin_spent", "spender", :spent, sender, axion_channel, finder)
  end

  def add_attributes_to_map(map, logs, :received, sender, axion_channel) do
    finder = fn logs, log_type, attribute_key, sender -> find_log_by_type_key_value(logs, log_type, attribute_key, sender) end
    add_attributes(map, logs, "coin_received", "receiver", :received, sender, axion_channel, finder)
  end

  def add_attributes_to_map(map, logs, :commission, _sender, axion_channel) do
    with {:ok, commission_recipients} <- Protocols.commission_recipients(),
         finder <- fn logs, log_type, attribute_key, recipients -> find_log_by_type_key_value(logs, log_type, attribute_key, recipients) end do
      add_attributes(map, logs, "transfer", "recipient", :commission, commission_recipients, axion_channel, finder)
    else
      err -> err
    end
  end

  def add_attributes_to_map(map, logs, :order_idxs, _sender, _axion_channel) do
    case extract_order_idx(logs) do
      {:ok, order_idx} ->
        updated_map = Map.update!(map, :attributes, &Map.merge(&1, %{order_idxs: [order_idx]}))
        {:ok, updated_map}

      :error ->
        Logger.warning("Cannot add attributes with attribute_key: order_idx")
        {:ok, map}
    end
  end

  def add_attributes_to_map(map, logs, :"wasm-axion/league/withdraw_rcpt_reply", sender, axion_channel) do
    with found_log <- find_log_by_type_key_value(logs, "wasm-axion/league/withdraw_rcpt_reply", "base_prize"),
         attributes <- get_from_map_by_key(found_log, :attributes) do
      {:ok, Map.update!(map, :attributes, &Map.merge(&1, %{effective_prize: get_attribute_value(attributes, "base_prize")}))}
    end
  end

  def add_attributes_to_map(map, logs, :"wasm-axion/league/instantiate", sender, axion_channel) do
    with found_log <- find_log_by_type_key_value(logs, "wasm-axion/league/instantiate", "ticket_denom"),
         attributes <- get_from_map_by_key(found_log, :attributes) do
      {:ok, Map.update!(map, :attributes, &Map.merge(&1, %{league_ticket_denom: get_attribute_value(attributes, "ticket_denom")}))}
    end
  end

  def find_value_by_key(logs, key) do
    logs
    |> Enum.find_value(fn item ->
      item[:attributes]
      |> Enum.find_value(fn attr ->
        if attr[:key] == key do
          attr[:value]
        else
          nil
        end
      end)
    end)
  end

  def get_timestamp_from_nano_string(timestamp_string) do
    timestamp_string |> String.to_integer |> div(1_000_000_000) |> DateTime.from_unix!(:second)
  end

  defp extract_order_idx(logs) do
    logs
    |> Enum.find(fn log ->
      get_from_map_by_key(log, :type) == "wasm"
    end)
    |> case do
         nil ->
           :error
         log -> log
                |> get_from_map_by_key(:attributes, [])
                |> Enum.find(fn attr -> attr["key"] == "order_idx" end)
                |> case do
                     nil ->
                       :error
                     attr ->
                       {:ok, attr["value"]}
                   end
       end
  end

  def add_attributes(map, logs, log_type, attribute_key, msg_key, sender, axion_channel, log_finder_fn) do
    with found_log <- log_finder_fn.(logs, log_type, attribute_key, sender),
         false <- is_nil(found_log),
         [%{} | _] = attributes <- get_from_map_by_key(found_log, :attributes),
         {:ok, coins} <- get_kujira_coin_module().parse_coins(axion_channel, get_attribute_value(attributes, "amount")),
         parsed_coins <- parse_kujira_coins(coins) do
      {:ok, Map.update!(map, :attributes, &Map.merge(&1, %{msg_key => parsed_coins}))}
    else
      _ -> Logger.warning("Cannot add attributes with attribute_key: #{inspect(attribute_key)}")
           {:ok, map}
    end
  end

  defp find_log_by_type_key_value(logs, log_type, attribute_key, attribute_value) do
    Logger.debug("logs: #{inspect logs} - log_type: #{inspect log_type} - attribute_key: #{inspect attribute_key} - attribute_value: #{inspect attribute_value} ")
    Enum.find(logs, fn log ->
      get_from_map_by_key(log, :type) == log_type and
      case is_list(attribute_value) do
        true ->
          Enum.any?(get_from_map_by_key(log, :attributes), &(get_from_map_by_key(&1, :key) == attribute_key && get_from_map_by_key(&1, :value) in attribute_value))
        false ->
          Enum.any?(get_from_map_by_key(log, :attributes), &(get_from_map_by_key(&1, :key) == attribute_key && get_from_map_by_key(&1, :value) == attribute_value))
      end
    end)
  end

  defp find_log_by_type_key_value(logs, log_type, attribute_key) do
    res = Enum.find(logs, fn log ->
      get_from_map_by_key(log, :type) == log_type and
        Enum.any?(get_from_map_by_key(log, :attributes), &(get_from_map_by_key(&1, :key) == attribute_key))
    end)

    res
  end
end
