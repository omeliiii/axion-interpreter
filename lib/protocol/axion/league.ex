defmodule AxionInterpreter.Protocol.Axion.League do
  @moduledoc """
  Interpreter for kujira Axion League protocol
  """

  require Logger

  alias AxionInterpreter.Protocol
  alias AxionInterpreter.Protocol.Utils

  @behaviour Protocol.Behaviour

  @impl Protocol.Behaviour
  def parse_tx(axion_channel, normalized_tx = %{msg: msg, logs: logs, sender: sender, contract: _contract}) do
    Logger.info("Parsing transaction for Axion League Execute Contract")

    with {:ok, %{type: type} = attributes} <- determine_type(msg),
         league_tx <- Map.update!(normalized_tx, :attributes, &Map.merge(&1, %{type: type, referral_code: Utils.get_from_map_by_key(attributes, :referral_code)})),
         Logger.debug("league_tx: #{inspect league_tx} - attributes: #{inspect attributes}"),
         {:ok, league_tx} <- Map.update!(league_tx, :attributes, &Map.merge(&1, %{type: type, winners: Utils.get_from_map_by_key(attributes, :winners)}))
                             |> add_attributes_to_map(logs, type, sender, axion_channel) do
      Logger.info("Axion League Transaction execute parsed: #{inspect(league_tx)}")
      {:ok, league_tx}
    else
      {:error, reason} -> {:error, "Cannot parse Axion League transaction execute with reason: #{reason}"}
      err -> {:error, "Cannot parse Axion League transaction execute: #{err}"}
    end
  end

  @impl Protocol.Behaviour
  def parse_tx(axion_channel, normalized_tx = %{msg: msg, logs: logs, sender: sender, label: _label}) do
    Logger.info("Parsing transaction for Axion League Instantiate Contract")

    with league_id <- Utils.find_value_by_key(logs, "_contract_address"),
         %{"name" => league_name, "protocols" => league_protocols, "rules" => league_rules, "description" => league_description,
           "start_at" => start_at, "end_at" => end_at, "partnerships" => league_partnerships, "ticket_amount" => ticket_amount,
           "display_rules" => league_display_rules, "whitelisted_denoms" => donations_whitelisted_denoms,
           "contracts" => %{"referral" => league_referral_program, "vault" => league_vault_address}, "distribution" => %{"rewards" => rewards, "referral_fee" => referral_fee}} <- msg,
         type <- :instantiate,
         league_rules <- Jason.decode!(league_rules),
         league_winners_number <- length(rewards),
         league_prizes <- Enum.map(rewards, &(String.to_float(&1) * 100 |> trunc)),
         league_start_date <- Utils.get_timestamp_from_nano_string(start_at),
         league_end_date <- Utils.get_timestamp_from_nano_string(end_at),
         league_ticket_amount <- String.to_integer(ticket_amount),
         league_referral_reward_percent <- String.to_float(referral_fee) * 100 |> trunc,
         league_winners_reward_percent <- 100 - league_referral_reward_percent,
         league_donations_whitelisted_denoms <- convert_donations_whitelisted_denoms(donations_whitelisted_denoms),
         {:ok, league_tx} <- Map.update!(normalized_tx, :attributes, &Map.merge(&1, %{type: type, league_id: league_id,
           league_name: league_name, league_protocols: league_protocols, league_rules: league_rules,
           league_referral_program: league_referral_program, league_winners_number: league_winners_number, league_prizes: league_prizes,
           league_description: league_description, league_start_date: league_start_date, league_end_date: league_end_date,
           league_partnerships: league_partnerships, league_ticket_amount: league_ticket_amount,
           league_display_rules: league_display_rules, league_donations_whitelisted_denoms: league_donations_whitelisted_denoms,
           league_vault_address: league_vault_address, league_winners_reward_percent: league_winners_reward_percent,
           league_referral_reward_percent: league_referral_reward_percent}))
                             |> add_attributes_to_map(logs, type, sender, axion_channel) do
      Logger.debug("Axion League Transaction instantiate parsed: #{inspect(league_tx)}")
      {:ok, league_tx}
    else
      err -> {:error, "Cannot parse Axion League transaction instantiate: #{inspect err}"}
    end
  end

  defp determine_type(%{"participate" => %{"amount" => _}}) do
    {
      :ok,
      %{
        type: :angel
      }
    }
  end

  defp determine_type(%{"participate" => %{} = participate_params}) do
    {
      :ok,
      %{
        type: :participation,
        referral_code: Utils.get_from_map_by_key(participate_params, :ref_code)
      }
    }
  end

  defp determine_type(%{"donate" => %{}}) do
    {
      :ok,
      %{
        type: :donation
      }
    }
  end

  defp determine_type(%{"refund" => %{}}) do
    {
      :ok,
      %{
        type: :refund
      }
    }
  end

  defp determine_type(%{"claim" => %{}}) do
    {
      :ok,
      %{
        type: :claim
      }
    }
  end

  defp determine_type(%{"set_winners" => %{"winners" => winners}}) do
    {
      :ok,
      %{
        type: :set_winners,
        winners: winners
      }
    }
  end

  defp determine_type(type) do
    Logger.info("league determine_type not found: #{inspect type}")
    {:error, :not_found}
  end

  def add_attributes_to_map(map, logs, type, sender, axion_channel) do
    keys = case type do
      :angel -> [:spent]
      :donation -> [:spent]
      :set_winners -> [:"wasm-axion/league/withdraw_rcpt_reply"]
      :instantiate -> [:"wasm-axion/league/instantiate"]
      _ -> []
    end

    case keys do
      [] -> {:ok, map}
      _ -> Enum.reduce_while(keys, {:ok, map}, fn key, {:ok, current_map} ->
            case Utils.add_attributes_to_map(current_map, logs, key, sender, axion_channel) do
              {:ok, _} = result -> {:cont, result}
              error -> {:halt, error}
            end
          end)
    end
  end

  defp convert_donations_whitelisted_denoms(%{"some" => denoms}) do
    denoms
  end

  defp convert_donations_whitelisted_denoms(_) do
    nil
  end
end
