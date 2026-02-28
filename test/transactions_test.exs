defmodule TransactionsTest do
  use ExUnit.Case
  import Mox

  alias AxionInterpreter.Transactions

  setup_all do
    tx_event = %{
      TxResult: %{
        tx: "CtAHCscHCiQvY29zbXdhc20ud2FzbS52MS5Nc2dFeGVjdXRlQ29udHJhY3QSngcKLWt1amlyYTE0cDQ3NG5oeXh1dndjazY2d2d3eHhyZ3I2ZmszZmc3ZnJmN3F4NRJBa3VqaXJhMWF0azh1d3k2emY3dTRyNHF6ZzUydWNnejZmNzRjdWNsdGh6c3JjMDQ5dnluanNyNjJsbnMyZHUzZXkaqQZ7ImxpcXVpZGF0ZXMiOnsibWFudWFsIjp7ImFkZHJlc3NlcyI6WyJrdWppcmExY25weDVzOXU4dzN1enF0ZDcwcDg1aGV0bTBodzNzdnVuZTk4bmgiLCJrdWppcmExZmh6eXZwa2huYXhhdTJsemE5MjQ3NndkdnBqejZqeThrZXVtaHAiLCJrdWppcmExNnAzZmp0M2x6bjQ1Njg0eHFhOHlhY202OGg1ZmV0cDZwN2R6dHYiLCJrdWppcmExcXdlM2Zqa3dtMmVuN3p4dDZhMGZkc3dncjhjbXI3YzMybjNheWciLCJrdWppcmExYXFzOHB0cjcwbW1hbGxxdHl0cjgzdDZmaDcyeGFmNzRtOWc0dmYiLCJrdWppcmExdHR3OHFsdHNqeGQwN2huZGN2bjV4dGw4NGNxaHVtZG1hM3Jra24iLCJrdWppcmExbXZkbGhtMnRzcjI3bjh2bTdrbGpqMGV1cjAzbTNjM3hsdGhkdDIiLCJrdWppcmExNHVnbjAweTNhNnA2aHNqanJxdGN4OXNoZTh1azBoOGdjZHBwbGMiLCJrdWppcmExa3o3ZGxzeWtzdTV0Nng5OWFheTdxNzZjYTN0bHh3azB1ejkzemsiLCJrdWppcmExenBlMmg1eXBjMHoweWY0dnp3eDZ6MHdoM3JnbnFrcDg2dGpnY3AiLCJrdWppcmExamphN2FkZWowZHZ0MGRuN3ZkbXUwNmhwcWw2OXdxemg5eHFkcjMiLCJrdWppcmExcjVnMm5neWp6cTI5eGszY2N3MjMwZmgzNzZ2NWwwMjVlc3o3emMiLCJrdWppcmExZjV1eTdleXQ5bHhncWV6OWdsOWFlNno2YTJyMmt5bnQ0am4yemsiLCJrdWppcmExc3Z5bHN4MjJ6bjNxMzhxOGVnMGt2aGZzam0wd2twNzg3NnJkNWMiLCJrdWppcmExZTg4MnRwbXl4cTVhazJnMGU1dTQ2cHJma2FqNjB4NTY5ZXk5dTUiLCJrdWppcmExbnRmcXNmcGRhOHJ1eWgzMGhnNnFmZzQ2cGYwa2N0NHZyeHhndWUiXX19fRIEYXV0bxKaAQpSCkYKHy9jb3Ntb3MuY3J5cHRvLnNlY3AyNTZrMS5QdWJLZXkSIwohA67upGUBucwi9h9cgFo1guhw2fXfVRmALeCAP/s6DNUoEgQKAggBGI3aBhJECg4KBXVrdWppEgUxMDMwMRCr87gBIi1rdWppcmExZnJ5ejU3MHA5Z3ZjMHh2NGNjdHRrNTM1NnRjMzRycjVzM3d4MGcaQOKhnWjmejXTBc6vLxxsE34BvjOpx6SJ0tGwoXDYIyl+NMVqVpgcLdJloNcOcq1Vgc4ZhnmQYKVXQYDltduoF60=",
        result: %{
          log: "[{\"msg_index\":0,\"events\":[{\"type\":\"message\",\"attributes\":[{\"key\":\"action\",\"value\":\"/cosmwasm.wasm.v1.MsgExecuteContract\"},{\"key\":\"sender\",\"value\":\"kujira18dvgszk9yf037a7njusfgcmuhqrdtqwpvp8fc6\"},{\"key\":\"module\",\"value\":\"wasm\"}]},{\"type\":\"execute\",\"attributes\":[{\"key\":\"_contract_address\",\"value\":\"kujira1yum4v0v5l92jkxn8xpn9mjg7wuldk784ctg424ue8gqvdp88qzlqr2qp2j\"}]},{\"type\":\"wasm\",\"attributes\":[{\"key\":\"_contract_address\",\"value\":\"kujira1yum4v0v5l92jkxn8xpn9mjg7wuldk784ctg424ue8gqvdp88qzlqr2qp2j\"},{\"key\":\"action\",\"value\":\"retract_orders\"},{\"key\":\"market\",\"value\":\"kujira1yum4v0v5l92jkxn8xpn9mjg7wuldk784ctg424ue8gqvdp88qzlqr2qp2j\"}]},{\"type\":\"coin_spent\",\"attributes\":[{\"key\":\"spender\",\"value\":\"kujira1yum4v0v5l92jkxn8xpn9mjg7wuldk784ctg424ue8gqvdp88qzlqr2qp2j\"},{\"key\":\"amount\",\"value\":\"3813207ibc/27394FB092D2ECCD56123C74F36E4C1F926001CEADA9CA97EA622B25F41E5EB2\"}]},{\"type\":\"coin_received\",\"attributes\":[{\"key\":\"receiver\",\"value\":\"kujira18dvgszk9yf037a7njusfgcmuhqrdtqwpvp8fc6\"},{\"key\":\"amount\",\"value\":\"3813207ibc/27394FB092D2ECCD56123C74F36E4C1F926001CEADA9CA97EA622B25F41E5EB2\"}]},{\"type\":\"transfer\",\"attributes\":[{\"key\":\"recipient\",\"value\":\"kujira18dvgszk9yf037a7njusfgcmuhqrdtqwpvp8fc6\"},{\"key\":\"sender\",\"value\":\"kujira1yum4v0v5l92jkxn8xpn9mjg7wuldk784ctg424ue8gqvdp88qzlqr2qp2j\"},{\"key\":\"amount\",\"value\":\"3813207ibc/27394FB092D2ECCD56123C74F36E4C1F926001CEADA9CA97EA622B25F41E5EB2\"}]}]},{\"msg_index\":1,\"events\":[{\"type\":\"message\",\"attributes\":[{\"key\":\"action\",\"value\":\"/cosmwasm.wasm.v1.MsgExecuteContract\"},{\"key\":\"sender\",\"value\":\"kujira18dvgszk9yf037a7njusfgcmuhqrdtqwpvp8fc6\"},{\"key\":\"module\",\"value\":\"wasm\"}]},{\"type\":\"coin_spent\",\"attributes\":[{\"key\":\"spender\",\"value\":\"kujira18dvgszk9yf037a7njusfgcmuhqrdtqwpvp8fc6\"},{\"key\":\"amount\",\"value\":\"3797851ibc/27394FB092D2ECCD56123C74F36E4C1F926001CEADA9CA97EA622B25F41E5EB2\"}]},{\"type\":\"coin_received\",\"attributes\":[{\"key\":\"receiver\",\"value\":\"kujira1yum4v0v5l92jkxn8xpn9mjg7wuldk784ctg424ue8gqvdp88qzlqr2qp2j\"},{\"key\":\"amount\",\"value\":\"3797851ibc/27394FB092D2ECCD56123C74F36E4C1F926001CEADA9CA97EA622B25F41E5EB2\"}]},{\"type\":\"transfer\",\"attributes\":[{\"key\":\"recipient\",\"value\":\"kujira1yum4v0v5l92jkxn8xpn9mjg7wuldk784ctg424ue8gqvdp88qzlqr2qp2j\"},{\"key\":\"sender\",\"value\":\"kujira18dvgszk9yf037a7njusfgcmuhqrdtqwpvp8fc6\"},{\"key\":\"amount\",\"value\":\"3797851ibc/27394FB092D2ECCD56123C74F36E4C1F926001CEADA9CA97EA622B25F41E5EB2\"}]}]}]"
        },
        height: "1"
      }
    }

    tx_event_instantiate = %{
      TxResult: %{
        result: %{
          data: "EncKMC9jb3Ntd2FzbS53YXNtLnYxLk1zZ0luc3RhbnRpYXRlQ29udHJhY3RSZXNwb25zZRJDCkFrdWppcmExNGtoanhzdm1rbG04a2c5N3Zocm41d2MydHozdzU3bmE1c2Vla2UzcW53YXNoZTRweGQzcTVmbms3NQ==",
          events: [
            %{
              attributes: [
                %{index: true, value: "", key: :fee},
                %{index: true, value: "kujira1k3g54c2sc7g9mgzuzaukm9pvuzcjqy92nk9wse", key: :fee_payer}
              ],
              type: :tx
            },
            %{
              attributes: [
                %{index: true, value: "kujira1k3g54c2sc7g9mgzuzaukm9pvuzcjqy92nk9wse/17", key: :acc_seq}
              ],
              type: :tx
            },
            %{
              attributes: [
                %{index: true, value: "QAM54A+wylxLuvOlhdMYetoh/7w/qL4uiJH6t3s2G0knYj2Qh5+7Yih9Xl+Sl86VheL5h8S5ysI6onJO01hhrg==", key: :signature}
              ],
              type: :tx
            },
            %{
              attributes: [
                %{index: true, value: "/cosmwasm.wasm.v1.MsgInstantiateContract", key: :action},
                %{index: true, value: "kujira1k3g54c2sc7g9mgzuzaukm9pvuzcjqy92nk9wse", key: :sender},
                %{index: true, value: "wasm", key: :module},
                %{index: true, value: "0", key: :msg_index}
              ],
              type: :message
            },
            %{
              attributes: [
                %{index: true, value: "kujira14khjxsvmklm8kg97vhrn5wc2tz3w57na5seeke3qnwashe4pxd3q5fnk75", key: :_contract_address},
                %{index: true, value: "11", key: :code_id},
                %{index: true, value: "0", key: :msg_index}
              ],
              type: :instantiate
            }
          ],
          gas_wanted: "200000",
          gas_used: "144035"
        },
        height: "1379",
        tx: "CqkBCqYBCigvY29zbXdhc20ud2FzbS52MS5Nc2dJbnN0YW50aWF0ZUNvbnRyYWN0EnoKLWt1amlyYTFrM2c1NGMyc2M3ZzltZ3p1emF1a205cHZ1emNqcXk5Mm5rOXdzZRgLIgx0ZXN0Y29tcGFjdDIqOXsib3duZXIiOiJrdWppcmExazNnNTRjMnNjN2c5bWd6dXphdWttOXB2dXpjanF5OTJuazl3c2UifRJYClAKRgofL2Nvc21vcy5jcnlwdG8uc2VjcDI1NmsxLlB1YktleRIjCiEC/lpX09xSuT3iHUJlaigzGjn1t6WkGZEvyfzZLw1oLFgSBAoCCAEYERIEEMCaDBpAQAM54A+wylxLuvOlhdMYetoh/7w/qL4uiJH6t3s2G0knYj2Qh5+7Yih9Xl+Sl86VheL5h8S5ysI6onJO01hhrg=="
      }
    }

    {:ok, tx_event: tx_event, tx_event_instantiate: tx_event_instantiate}
  end

  describe "Transaction expansion" do
    test "Expand valid transaction", context do
      with {:ok, expandedtx_event} <- Transactions.expand_transaction(context[:tx_event]),
           %{TxResult: %{tx: tx}} <- expandedtx_event do
        assert match?(%{body: _}, tx)
      else
        _ -> flunk("Failed to expand transaction or unexpected structure in expandedtx_event")
      end
    end

    test "Expand instantiate transaction", context do
      with {:ok, expandedtx_event} <- Transactions.expand_transaction(context[:tx_event_instantiate]),
           %{TxResult: %{tx: tx}} <- expandedtx_event do
        assert match?(%{body: _}, tx)
      else
        _ -> flunk("Failed to expand transaction or unexpected structure in expandedtx_event")
      end
    end

    test "Expand invalid transaction" do
      tx_event = %{someField: "someValue"}

      assert match?({:error, "Invalid transaction event"}, Transactions.expand_transaction(tx_event))
    end
  end

  test "extract tx hash", context do
    %{TxResult: %{tx: tx_base64}} = context[:tx_event]

    case Transactions.get_tx_hash(tx_base64) do
      {:ok, hash} ->
        assert is_binary(hash)
        assert hash == "008A7EEFDD867EAA25BD6EBC76FAF546FB8167189F0D06E7C2FF07CB6E04F78C"

      _ ->
        flunk("Failed to extract hash from transaction")
    end
  end

  describe "transaction normalization" do
    setup do
      kujira_return = {:ok, [%Kujira.Coin{
        token: %Kujira.Token{
          denom: "ukuji",
          trace: nil,
          meta: %Kujira.Token.Meta{
            name: "Kujira",
            decimals: 6,
            symbol: "KUJI",
            coingecko_id: "kujira",
            png: "https://raw.githubusercontent.com/cosmos/chain-registry/master/kujira/images/kuji.png",
            svg: "https://raw.githubusercontent.com/cosmos/chain-registry/master/kujira/images/kuji.svg"
          }
        },
        amount: 100
      }]}

      {:ok, kujira_return: kujira_return}
    end

    test "normalize tx", context do
      expect(Kujira.Coin.Mock, :parse_coins, 5, fn _, _ ->
        context[:kujira_return]
      end)

      %{TxResult: %{tx: tx_base64}} = context[:tx_event]

      with {:ok, expanded_tx_event} <- Transactions.expand_transaction(context[:tx_event]),
           %{TxResult: %{tx: %{body: %{messages: messages}, auth_info: %{fee: %{amount: fee_amounts}}}, result: %{log: log}, height: height}} <- expanded_tx_event,
           {:ok, tx_hash} <- Transactions.get_tx_hash(tx_base64) do
        {:ok, normalized} = Transactions.normalize_tx_event(nil, nil, nil, messages, %{log: log}, tx_hash, fee_amounts, height)

        assert length(normalized) == 1
        assert Enum.all?(normalized, fn normalized_tx -> Map.has_key?(normalized_tx, :sender) end)
      else
        _ -> flunk("Failed to normalize the transaction")
      end
    end

    test "normalize instantiate tx", context do
      expect(Kujira.Coin.Mock, :parse_coins, 5, fn _, _ ->
        context[:kujira_return]
      end)

      with {:ok, expanded_tx_event} <- Transactions.expand_transaction(context[:tx_event_instantiate]),
           %{TxResult: %{tx: %{body: %{messages: messages}, auth_info: %{fee: %{amount: fee_amounts}}}, result: result, height: height}} <- expanded_tx_event,
           {:ok, tx_hash} <- Transactions.get_tx_hash(context[:tx_event_instantiate][:TxResult][:tx]) do

        {:ok, normalized} = Transactions.normalize_tx_event(nil, nil, %{"Axion.League" => 11, "Axion.Referral" => 12}, messages, result, tx_hash, fee_amounts, height)

        assert length(normalized) == 1
        assert Enum.all?(normalized, fn normalized_tx -> Map.has_key?(normalized_tx, :sender) end)
      else
        error -> flunk("Failed to normalize the transaction: #{inspect error}")
      end
    end

    test "normalize tx without protocol", context do
      expect(Kujira.Coin.Mock, :parse_coins, 5, fn _, _ ->
        context[:kujira_return]
      end)

      %{TxResult: %{tx: tx_base64}} = context[:tx_event]

      with {:ok, expanded_tx_event} <- Transactions.expand_transaction(context[:tx_event]),
           %{TxResult: %{tx: %{body: %{messages: _messages}, auth_info: %{fee: %{amount: fee_amounts}}}, result: %{log: log}, height: height}} <- expanded_tx_event,
           {:ok, tx_hash} <- Transactions.get_tx_hash(tx_base64) do
        messages = [%Cosmwasm.Wasm.V1.MsgExecuteContract{sender: "kujira18dvgszk9yf037a7njusfgcmuhqrdtqwpvp8fc6", contract: "none", msg: "{\"retract_orders\":{\"order_idxs\":[\"1688021\",\"1688022\",\"1688030\",\"1688031\"]}}"}]
        {:ok, normalized_tx} = Transactions.normalize_tx_event(nil, nil, nil, messages, %{log: log}, tx_hash, fee_amounts, height)

        protocol = hd(normalized_tx)[:protocol]
        assert protocol[:protocol_name] == "Protocol not supported yet."
        assert protocol[:contract_address] == "none"
      else
        _ -> flunk("Failed to normalize the transaction")
      end
    end

    test "get fees", context do
      expect(Kujira.Coin.Mock, :parse_coins, 1, fn _, _ ->
        context[:kujira_return]
      end)

      with {:ok, expanded_tx_event} <- Transactions.expand_transaction(context[:tx_event]),
           %{TxResult: %{tx: %{auth_info: %{fee: %{amount: fee_amounts}}}}} <- expanded_tx_event do
        [first_fee | _tail] = Transactions.get_fees(nil, fee_amounts)

        assert first_fee[:symbol] == "KUJI"
      end
    end
  end
end
