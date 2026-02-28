defmodule UtilsTest do
  use ExUnit.Case
  import Mox

  alias AxionInterpreter.Protocol.Utils

  @sender "123456789"

  setup_all do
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

  test "get attribute value from attributes" do
    attributes = [%{"key" => "mykey", value: "myvalue"}]
    assert Utils.get_attribute_value(attributes, "mykey") == "myvalue"
  end

  describe "add attributes to map" do
    setup do
      logs = [
        %{
          "type" => "coin_spent",
          "attributes" => [
            %{
              "key" => "spender",
              "value" => @sender
            },
            %{
              "key" => "amount",
              "value" => 10
            }
          ]
        },
        %{
          "type" => "coin_received",
          "attributes" => [
            %{
              "key" => "receiver",
              "value" => @sender
            },
            %{
              "key" => "amount",
              "value" => 10
            }
          ]
        },
        %{
          "type" => "transfer",
          "attributes" => [
            %{
              "key" => "recipient",
              "value" => "kujira1x97ay4eq7uv7hh59ytdxm3lsz567yz9wrwn74gq7dsspuapqvjtq03tajj"
            },
            %{
              "key" => "amount",
              "value" => 10
            }
          ]
        },
        %{
          "type" => "wasm-axion/league/withdraw_rcpt_reply",
          "attributes" => [
            %{
              "key" => "base_prize",
              "value" => 0
            }
          ]
        }
      ]

      {:ok, logs: logs}
    end

    test "spent", context do
      expect(Kujira.Coin.Mock, :parse_coins, 5, fn _, _ ->
        context[:kujira_return]
      end)

      map = %{attributes: %{}}
      {:ok, %{attributes: attributes}} = Utils.add_attributes_to_map(map, context[:logs], :spent, @sender, nil)

      assert Map.has_key?(attributes, :spent)
    end

    test "received", context do
      expect(Kujira.Coin.Mock, :parse_coins, 5, fn _, _ ->
        context[:kujira_return]
      end)

      map = %{attributes: %{}}
      {:ok, %{attributes: attributes}} = Utils.add_attributes_to_map(map, context[:logs], :received, @sender, nil)

      assert Map.has_key?(attributes, :received)
    end

    test "commission", context do
      expect(Kujira.Coin.Mock, :parse_coins, 5, fn _, _ ->
        context[:kujira_return]
      end)

      map = %{attributes: %{}}
      {:ok, %{attributes: attributes}} = Utils.add_attributes_to_map(map, context[:logs], :commission, nil, nil)

      assert Map.has_key?(attributes, :commission)
    end

    test "set-winner", context do
      expect(Kujira.Coin.Mock, :parse_coins, 5, fn _, _ ->
        context[:kujira_return]
      end)

      map = %{attributes: %{winners: ["kujira1k3g54c2sc7g9mgzuzaukm9pvuzcjqy92nk9wse", "kujira1cyyzpxplxdzkeea7kwsydadg87357qnaww84dg", "kujira18s5lynnmx37hq4wlrw9gdn68sg2uxp5r39mjh5"]}}
      {:ok, %{attributes: attributes}} = Utils.add_attributes_to_map(map, context[:logs], :"wasm-axion/league/withdraw_rcpt_reply", nil, nil)

      assert Map.has_key?(attributes, :effective_prize)
    end
  end

  test "error BadMap first FIN transaction", context do
    expect(Kujira.Coin.Mock, :parse_coins, 5, fn _, _ ->
      context[:kujira_return]
    end)

    map = %{attributes: %{type: :swap, received: [%{decimals: 6, name: "Testnet USK", symbol: "USK", amount: 18972910, denom: "factory/kujira1r85reqy6h0lu02vyz0hnzhv5whsns55gdt4w0d7ft87utzk7u0wqr4ssll/uusk", png: "https://raw.githubusercontent.com/cosmos/chain-registry/master/kujira/images/usk.png", svg: nil}], tx_hash: "23DF7E854636DF8A53F31038FD6395827D528CB550DBBD2A82030D32391A7C6D", price: nil, spent: [%{decimals: 6, name: "Kujira", symbol: "KUJI", amount: 10000000, denom: "ukuji", png: "https://raw.githubusercontent.com/cosmos/chain-registry/master/kujira/images/kuji.png", svg: "https://raw.githubusercontent.com/cosmos/chain-registry/master/kujira/images/kuji.svg"}], order_idxs: nil}, protocol: %{num: "KUJI", den: "USK", contract_address: "kujira1wl003xxwqltxpg5pkre0rl605e406ktmq5gnv0ngyjamq69mc2kqm06ey6", protocol_name: "Fin", contract_name: "KUJI-USK"}, msg: %{"swap" => %{}}, logs: [%{attributes: [%{index: false, value: "/cosmwasm.wasm.v1.MsgExecuteContract", key: "action"}, %{index: false, value: "kujira1m8wtlqw90vyz5qpv3z7p2nqr28320r33xz6jng", key: "sender"}, %{index: false, value: "wasm", key: "module"}, %{index: false, value: "0", key: "msg_index"}], type: "message"}, %{attributes: [%{index: false, value: "kujira1m8wtlqw90vyz5qpv3z7p2nqr28320r33xz6jng", key: "spender"}, %{index: false, value: "10000000ukuji", key: "amount"}, %{index: false, value: "0", key: "msg_index"}], type: "coin_spent"}, %{attributes: [%{index: false, value: "kujira1wl003xxwqltxpg5pkre0rl605e406ktmq5gnv0ngyjamq69mc2kqm06ey6", key: "receiver"}, %{index: false, value: "10000000ukuji", key: "amount"}, %{index: false, value: "0", key: "msg_index"}], type: "coin_received"}, %{attributes: [%{index: false, value: "kujira1wl003xxwqltxpg5pkre0rl605e406ktmq5gnv0ngyjamq69mc2kqm06ey6", key: "recipient"}, %{index: false, value: "kujira1m8wtlqw90vyz5qpv3z7p2nqr28320r33xz6jng", key: "sender"}, %{index: false, value: "10000000ukuji", key: "amount"}, %{index: false, value: "0", key: "msg_index"}], type: "transfer"}, %{attributes: [%{index: false, value: "kujira1wl003xxwqltxpg5pkre0rl605e406ktmq5gnv0ngyjamq69mc2kqm06ey6", key: "_contract_address"}, %{index: false, value: "0", key: "msg_index"}], type: "execute"}, %{attributes: [%{index: false, value: "kujira1wl003xxwqltxpg5pkre0rl605e406ktmq5gnv0ngyjamq69mc2kqm06ey6", key: "_contract_address"}, %{index: false, value: "swap", key: "action"}, %{index: false, value: "kujira1wl003xxwqltxpg5pkre0rl605e406ktmq5gnv0ngyjamq69mc2kqm06ey6", key: "market"}, %{index: false, value: "10000000", key: "offer_amount"}, %{index: false, value: "ukuji", key: "offer_denom"}, %{index: false, value: "0", key: "msg_index"}], type: "wasm"}, %{attributes: [%{index: false, value: "kujira1wl003xxwqltxpg5pkre0rl605e406ktmq5gnv0ngyjamq69mc2kqm06ey6", key: "_contract_address"}, %{index: false, value: "kujira1wl003xxwqltxpg5pkre0rl605e406ktmq5gnv0ngyjamq69mc2kqm06ey6", key: "market"}, %{index: false, value: "9999999", key: "base_amount"}, %{index: false, value: "19030000", key: "quote_amount"}, %{index: false, value: "sell", key: "type"}, %{index: false, value: "0", key: "msg_index"}], type: "wasm-trade"}, %{attributes: [%{index: false, value: "kujira1wl003xxwqltxpg5pkre0rl605e406ktmq5gnv0ngyjamq69mc2kqm06ey6", key: "spender"}, %{index: false, value: "18972910factory/kujira1r85reqy6h0lu02vyz0hnzhv5whsns55gdt4w0d7ft87utzk7u0wqr4ssll/uusk", key: "amount"}, %{index: false, value: "0", key: "msg_index"}], type: "coin_spent"}, %{attributes: [%{index: false, value: "kujira1m8wtlqw90vyz5qpv3z7p2nqr28320r33xz6jng", key: "receiver"}, %{index: false, value: "18972910factory/kujira1r85reqy6h0lu02vyz0hnzhv5whsns55gdt4w0d7ft87utzk7u0wqr4ssll/uusk", key: "amount"}, %{index: false, value: "0", key: "msg_index"}], type: "coin_received"}, %{attributes: [%{index: false, value: "kujira1m8wtlqw90vyz5qpv3z7p2nqr28320r33xz6jng", key: "recipient"}, %{index: false, value: "kujira1wl003xxwqltxpg5pkre0rl605e406ktmq5gnv0ngyjamq69mc2kqm06ey6", key: "sender"}, %{index: false, value: "18972910factory/kujira1r85reqy6h0lu02vyz0hnzhv5whsns55gdt4w0d7ft87utzk7u0wqr4ssll/uusk", key: "amount"}, %{index: false, value: "0", key: "msg_index"}], type: "transfer"}, %{attributes: [%{index: false, value: "kujira1wl003xxwqltxpg5pkre0rl605e406ktmq5gnv0ngyjamq69mc2kqm06ey6", key: "spender"}, %{index: false, value: "57090factory/kujira1r85reqy6h0lu02vyz0hnzhv5whsns55gdt4w0d7ft87utzk7u0wqr4ssll/uusk", key: "amount"}, %{index: false, value: "0", key: "msg_index"}], type: "coin_spent"}, %{attributes: [%{index: false, value: "kujira17xpfvakm2amg962yls6f84z3kell8c5lp3pcxh", key: "receiver"}, %{index: false, value: "57090factory/kujira1r85reqy6h0lu02vyz0hnzhv5whsns55gdt4w0d7ft87utzk7u0wqr4ssll/uusk", key: "amount"}, %{index: false, value: "0", key: "msg_index"}], type: "coin_received"}, %{attributes: [%{index: false, value: "kujira17xpfvakm2amg962yls6f84z3kell8c5lp3pcxh", key: "recipient"}, %{index: false, value: "kujira1wl003xxwqltxpg5pkre0rl605e406ktmq5gnv0ngyjamq69mc2kqm06ey6", key: "sender"}, %{index: false, value: "57090factory/kujira1r85reqy6h0lu02vyz0hnzhv5whsns55gdt4w0d7ft87utzk7u0wqr4ssll/uusk", key: "amount"}, %{index: false, value: "0", key: "msg_index"}], type: "transfer"}], height: "34358302", msg_index: 0, sender: "kujira1m8wtlqw90vyz5qpv3z7p2nqr28320r33xz6jng", fee: [%{decimals: 6, name: "Kujira", symbol: "KUJI", amount: 1973, denom: "ukuji", png: "https://raw.githubusercontent.com/cosmos/chain-registry/master/kujira/images/kuji.png", svg: "https://raw.githubusercontent.com/cosmos/chain-registry/master/kujira/images/kuji.svg"}], contract: "kujira1wl003xxwqltxpg5pkre0rl605e406ktmq5gnv0ngyjamq69mc2kqm06ey6", tx_hash: "23DF7E854636DF8A53F31038FD6395827D528CB550DBBD2A82030D32391A7C6D"}
    logs = [%{attributes: [%{index: false, value: "/cosmwasm.wasm.v1.MsgExecuteContract", key: "action"}, %{index: false, value: "kujira1m8wtlqw90vyz5qpv3z7p2nqr28320r33xz6jng", key: "sender"}, %{index: false, value: "wasm", key: "module"}, %{index: false, value: "0", key: "msg_index"}], type: "message"}, %{attributes: [%{index: false, value: "kujira1m8wtlqw90vyz5qpv3z7p2nqr28320r33xz6jng", key: "spender"}, %{index: false, value: "10000000ukuji", key: "amount"}, %{index: false, value: "0", key: "msg_index"}], type: "coin_spent"}, %{attributes: [%{index: false, value: "kujira1wl003xxwqltxpg5pkre0rl605e406ktmq5gnv0ngyjamq69mc2kqm06ey6", key: "receiver"}, %{index: false, value: "10000000ukuji", key: "amount"}, %{index: false, value: "0", key: "msg_index"}], type: "coin_received"}, %{attributes: [%{index: false, value: "kujira1wl003xxwqltxpg5pkre0rl605e406ktmq5gnv0ngyjamq69mc2kqm06ey6", key: "recipient"}, %{index: false, value: "kujira1m8wtlqw90vyz5qpv3z7p2nqr28320r33xz6jng", key: "sender"}, %{index: false, value: "10000000ukuji", key: "amount"}, %{index: false, value: "0", key: "msg_index"}], type: "transfer"}, %{attributes: [%{index: false, value: "kujira1wl003xxwqltxpg5pkre0rl605e406ktmq5gnv0ngyjamq69mc2kqm06ey6", key: "_contract_address"}, %{index: false, value: "0", key: "msg_index"}], type: "execute"}, %{attributes: [%{index: false, value: "kujira1wl003xxwqltxpg5pkre0rl605e406ktmq5gnv0ngyjamq69mc2kqm06ey6", key: "_contract_address"}, %{index: false, value: "swap", key: "action"}, %{index: false, value: "kujira1wl003xxwqltxpg5pkre0rl605e406ktmq5gnv0ngyjamq69mc2kqm06ey6", key: "market"}, %{index: false, value: "10000000", key: "offer_amount"}, %{index: false, value: "ukuji", key: "offer_denom"}, %{index: false, value: "0", key: "msg_index"}], type: "wasm"}, %{attributes: [%{index: false, value: "kujira1wl003xxwqltxpg5pkre0rl605e406ktmq5gnv0ngyjamq69mc2kqm06ey6", key: "_contract_address"}, %{index: false, value: "kujira1wl003xxwqltxpg5pkre0rl605e406ktmq5gnv0ngyjamq69mc2kqm06ey6", key: "market"}, %{index: false, value: "9999999", key: "base_amount"}, %{index: false, value: "19030000", key: "quote_amount"}, %{index: false, value: "sell", key: "type"}, %{index: false, value: "0", key: "msg_index"}], type: "wasm-trade"}, %{attributes: [%{index: false, value: "kujira1wl003xxwqltxpg5pkre0rl605e406ktmq5gnv0ngyjamq69mc2kqm06ey6", key: "spender"}, %{index: false, value: "18972910factory/kujira1r85reqy6h0lu02vyz0hnzhv5whsns55gdt4w0d7ft87utzk7u0wqr4ssll/uusk", key: "amount"}, %{index: false, value: "0", key: "msg_index"}], type: "coin_spent"}, %{attributes: [%{index: false, value: "kujira1m8wtlqw90vyz5qpv3z7p2nqr28320r33xz6jng", key: "receiver"}, %{index: false, value: "18972910factory/kujira1r85reqy6h0lu02vyz0hnzhv5whsns55gdt4w0d7ft87utzk7u0wqr4ssll/uusk", key: "amount"}, %{index: false, value: "0", key: "msg_index"}], type: "coin_received"}, %{attributes: [%{index: false, value: "kujira1m8wtlqw90vyz5qpv3z7p2nqr28320r33xz6jng", key: "recipient"}, %{index: false, value: "kujira1wl003xxwqltxpg5pkre0rl605e406ktmq5gnv0ngyjamq69mc2kqm06ey6", key: "sender"}, %{index: false, value: "18972910factory/kujira1r85reqy6h0lu02vyz0hnzhv5whsns55gdt4w0d7ft87utzk7u0wqr4ssll/uusk", key: "amount"}, %{index: false, value: "0", key: "msg_index"}], type: "transfer"}, %{attributes: [%{index: false, value: "kujira1wl003xxwqltxpg5pkre0rl605e406ktmq5gnv0ngyjamq69mc2kqm06ey6", key: "spender"}, %{index: false, value: "57090factory/kujira1r85reqy6h0lu02vyz0hnzhv5whsns55gdt4w0d7ft87utzk7u0wqr4ssll/uusk", key: "amount"}, %{index: false, value: "0", key: "msg_index"}], type: "coin_spent"}, %{attributes: [%{index: false, value: "kujira17xpfvakm2amg962yls6f84z3kell8c5lp3pcxh", key: "receiver"}, %{index: false, value: "57090factory/kujira1r85reqy6h0lu02vyz0hnzhv5whsns55gdt4w0d7ft87utzk7u0wqr4ssll/uusk", key: "amount"}, %{index: false, value: "0", key: "msg_index"}], type: "coin_received"}, %{attributes: [%{index: false, value: "kujira17xpfvakm2amg962yls6f84z3kell8c5lp3pcxh", key: "recipient"}, %{index: false, value: "kujira1wl003xxwqltxpg5pkre0rl605e406ktmq5gnv0ngyjamq69mc2kqm06ey6", key: "sender"}, %{index: false, value: "57090factory/kujira1r85reqy6h0lu02vyz0hnzhv5whsns55gdt4w0d7ft87utzk7u0wqr4ssll/uusk", key: "amount"}, %{index: false, value: "0", key: "msg_index"}], type: "transfer"}]
    test = Utils.add_attributes_to_map(map, logs, :commission, nil, nil)

    assert test != nil
  end
end