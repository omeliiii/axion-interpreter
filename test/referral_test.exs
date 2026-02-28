defmodule ReferralTest do
  use ExUnit.Case
  import Mox

  alias AxionInterpreter.Protocol.Axion.Referral

  setup_all do
    tx_event = %{msg: %{"gen_code" => %{"code" => "0FFWIFRNXO"}}, logs: "_", sender: "kujira1k3g54c2sc7g9mgzuzaukm9pvuzcjqy92nk9wse", contract: "kujira1ahfs0qavwnadmte9pk2wr3r9409uyqa4nrf2nrv0wegp4pjdrdhqx55e9r", tx_hash: "BFBC9AE20E01731FB188010F99DAD330834619DA8E6E31ED8CB1EDEF6E5E34D2", attributes: %{}}

    {:ok, tx_event: tx_event}
  end

  describe "Transaction expansion" do
    test "decode referral event", context do
      correct_response = %{attributes: %{type: :gen_code, referral_code: "0FFWIFRNXO"}, msg: %{"gen_code" => %{"code" => "0FFWIFRNXO"}}, logs: "_", sender: "kujira1k3g54c2sc7g9mgzuzaukm9pvuzcjqy92nk9wse", contract: "kujira1ahfs0qavwnadmte9pk2wr3r9409uyqa4nrf2nrv0wegp4pjdrdhqx55e9r", tx_hash: "BFBC9AE20E01731FB188010F99DAD330834619DA8E6E31ED8CB1EDEF6E5E34D2"}
      with {:ok, result} <- Referral.parse_tx(0, context[:tx_event]) do
        assert result == correct_response
      else
        err -> flunk("Err: #{inspect err}")
      end
    end
  end

end
