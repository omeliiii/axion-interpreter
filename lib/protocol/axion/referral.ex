defmodule AxionInterpreter.Protocol.Axion.Referral do
  @moduledoc """
  Interpreter for kujira Axion Referral protocol
  """

  require Logger

  alias AxionInterpreter.Protocol
  alias AxionInterpreter.Protocol.Utils

  @behaviour Protocol.Behaviour

  @impl Protocol.Behaviour
  def parse_tx(_, normalized_tx = %{msg: msg, logs: _, sender: sender, contract: _contract, tx_hash: tx_hash}) do
    Logger.info("Parsing transaction for Axion Referral Execute Contract")

    with {:ok, %{type: type, referral_code: referral_code} = attributes} <- determine_type(msg),
         referral_tx <- Map.update!(normalized_tx, :attributes, &Map.merge(&1, %{type: type, referral_code: referral_code})) do
      Logger.debug("Axion Referral Transaction execute parsed: #{inspect(referral_tx)}")
      {:ok, referral_tx}
    else
      {:error, reason} -> {:error, "Cannot parse Axion Referral transaction execute with reason: #{inspect reason}"}
      err -> {:error, "Cannot parse Axion Referral transaction execute with error: #{inspect err}"}
    end
  end

  @impl Protocol.Behaviour
  def parse_tx(_, normalized_tx = %{msg: msg, logs: logs, sender: sender, tx_hash: tx_hash, label: label}) do
    Logger.info("Parsing transaction for Axion Referral Instantiate Contract")

    with referral_program_id <- Utils.find_value_by_key(logs, "_contract_address"),
         referral_tx <- Map.update!(normalized_tx, :attributes, &Map.merge(&1, %{type: :instantiate, referral_program_id: referral_program_id, name: label})) do
      Logger.debug("Axion Referral Transaction instantiate parsed: #{inspect(referral_tx)}")
      {:ok, referral_tx}
    else
      err -> {:error, "Cannot parse Axion Referral transaction instantiate with error: #{inspect err}"}
    end
  end

  defp determine_type(%{"gen_code" => %{"code" => code}}) do
    {
      :ok,
      %{
        type: :gen_code,
        referral_code: code
      }
    }
  end

  defp determine_type(%{"claim_rewards" => %{}}) do
    {
      :ok,
      %{
        type: :claim_rewards,
        referral_code: nil
      }
    }
  end

  defp determine_type(type) do
    Logger.info("referral determine_type not found: #{inspect type}")
    {:error, :not_found}
  end
end