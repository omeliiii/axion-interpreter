defmodule LeaguesTest do
  use ExUnit.Case
  import Mox

  alias AxionInterpreter.Protocol.Utils
  alias AxionInterpreter.Protocol.Axion.League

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

    test "set-winner", context do
      expect(Kujira.Coin.Mock, :parse_coins, 5, fn _, _ ->
        context[:kujira_return]
      end)

      map = %{attributes: %{winners: ["kujira1k3g54c2sc7g9mgzuzaukm9pvuzcjqy92nk9wse", "kujira1cyyzpxplxdzkeea7kwsydadg87357qnaww84dg", "kujira18s5lynnmx37hq4wlrw9gdn68sg2uxp5r39mjh5"]}}
      {:ok, %{attributes: attributes}} = League.add_attributes_to_map(map, context[:logs], :set_winners, nil, nil)

      assert Map.has_key?(attributes, :effective_prize)
    end

    test "test problem 1", context do
      expect(Kujira.Coin.Mock, :parse_coins, 5, fn _, _ ->
        context[:kujira_return]
      end)

      norm_tx = %{attributes: %{}, protocol: %{protocol_name: "Axion.League", contract_address: "kujira1zyn4t2rjqjp90hktmjfhaqfv6e4c0tnxcfyp0dagrt2jw8jjwm6q3xv65n", contract_name: "LEAGUE 2", den: nil, num: nil}, msg: %{"set_winners" => %{"winners" => ["kujira1k3g54c2sc7g9mgzuzaukm9pvuzcjqy92nk9wse"]}}, fee: nil, height: "34", tx_hash: "0F0EE47F45D97178F879F1F1C1DD07DF6F2F04563662964C62440384AF116458", logs: [%{attributes: [%{index: true, value: "/cosmwasm.wasm.v1.MsgExecuteContract", key: "action"}, %{index: true, value: "kujira1k3g54c2sc7g9mgzuzaukm9pvuzcjqy92nk9wse", key: "sender"}, %{index: true, value: "wasm", key: "module"}, %{index: true, value: "0", key: "msg_index"}], type: "message"}, %{attributes: [%{index: true, value: "kujira1zyn4t2rjqjp90hktmjfhaqfv6e4c0tnxcfyp0dagrt2jw8jjwm6q3xv65n", key: "_contract_address"}, %{index: true, value: "0", key: "msg_index"}], type: "execute"}, %{attributes: [%{index: true, value: "kujira1zyn4t2rjqjp90hktmjfhaqfv6e4c0tnxcfyp0dagrt2jw8jjwm6q3xv65n", key: "_contract_address"}, %{index: true, value: "kujira1k3g54c2sc7g9mgzuzaukm9pvuzcjqy92nk9wse", key: "sender"}, %{index: true, value: "0", key: "msg_index"}], type: "wasm-axion/league/set_winners"}, %{attributes: [%{index: true, value: "100000000factory/kujira148uazmy6ny8dxrpcfmu0c3zla0mczk7eg0t0z9cg6rzt5875s7dqe4qhcl/urcpt", key: "amount"}, %{index: true, value: "kujira1zyn4t2rjqjp90hktmjfhaqfv6e4c0tnxcfyp0dagrt2jw8jjwm6q3xv65n", key: "spender"}, %{index: true, value: "0", key: "msg_index"}], type: "coin_spent"}, %{attributes: [%{index: true, value: "100000000factory/kujira148uazmy6ny8dxrpcfmu0c3zla0mczk7eg0t0z9cg6rzt5875s7dqe4qhcl/urcpt", key: "amount"}, %{index: true, value: "kujira1r4s3sxdnxevqkk8ns3x2yezrpm3az5c4yk9vuy60rr72ehm25k7s3ptxeg", key: "receiver"}, %{index: true, value: "0", key: "msg_index"}], type: "coin_received"}, %{attributes: [%{index: true, value: "100000000factory/kujira148uazmy6ny8dxrpcfmu0c3zla0mczk7eg0t0z9cg6rzt5875s7dqe4qhcl/urcpt", key: "amount"}, %{index: true, value: "kujira1r4s3sxdnxevqkk8ns3x2yezrpm3az5c4yk9vuy60rr72ehm25k7s3ptxeg", key: "recipient"}, %{index: true, value: "kujira1zyn4t2rjqjp90hktmjfhaqfv6e4c0tnxcfyp0dagrt2jw8jjwm6q3xv65n", key: "sender"}, %{index: true, value: "0", key: "msg_index"}], type: "transfer"}, %{attributes: [%{index: true, value: "kujira1r4s3sxdnxevqkk8ns3x2yezrpm3az5c4yk9vuy60rr72ehm25k7s3ptxeg", key: "_contract_address"}, %{index: true, value: "0", key: "msg_index"}], type: "execute"}, %{attributes: [%{index: true, value: "100000000factory/kujira148uazmy6ny8dxrpcfmu0c3zla0mczk7eg0t0z9cg6rzt5875s7dqe4qhcl/urcpt", key: "amount"}, %{index: true, value: "kujira1r4s3sxdnxevqkk8ns3x2yezrpm3az5c4yk9vuy60rr72ehm25k7s3ptxeg", key: "spender"}, %{index: true, value: "0", key: "msg_index"}], type: "coin_spent"}, %{attributes: [%{index: true, value: "100000000factory/kujira148uazmy6ny8dxrpcfmu0c3zla0mczk7eg0t0z9cg6rzt5875s7dqe4qhcl/urcpt", key: "amount"}, %{index: true, value: "kujira148uazmy6ny8dxrpcfmu0c3zla0mczk7eg0t0z9cg6rzt5875s7dqe4qhcl", key: "receiver"}, %{index: true, value: "0", key: "msg_index"}], type: "coin_received"}, %{attributes: [%{index: true, value: "100000000factory/kujira148uazmy6ny8dxrpcfmu0c3zla0mczk7eg0t0z9cg6rzt5875s7dqe4qhcl/urcpt", key: "amount"}, %{index: true, value: "kujira148uazmy6ny8dxrpcfmu0c3zla0mczk7eg0t0z9cg6rzt5875s7dqe4qhcl", key: "recipient"}, %{index: true, value: "kujira1r4s3sxdnxevqkk8ns3x2yezrpm3az5c4yk9vuy60rr72ehm25k7s3ptxeg", key: "sender"}, %{index: true, value: "0", key: "msg_index"}], type: "transfer"}, %{attributes: [%{index: true, value: "kujira148uazmy6ny8dxrpcfmu0c3zla0mczk7eg0t0z9cg6rzt5875s7dqe4qhcl", key: "_contract_address"}, %{index: true, value: "0", key: "msg_index"}], type: "execute"}, %{attributes: [%{index: true, value: "kujira148uazmy6ny8dxrpcfmu0c3zla0mczk7eg0t0z9cg6rzt5875s7dqe4qhcl", key: "_contract_address"}, %{index: true, value: "100000000", key: "amount"}, %{index: true, value: "factory/kujira1k3g54c2sc7g9mgzuzaukm9pvuzcjqy92nk9wse/uusdc", key: "denom"}, %{index: true, value: "kujira1r4s3sxdnxevqkk8ns3x2yezrpm3az5c4yk9vuy60rr72ehm25k7s3ptxeg", key: "depositor"}, %{index: true, value: "kujira1r4s3sxdnxevqkk8ns3x2yezrpm3az5c4yk9vuy60rr72ehm25k7s3ptxeg", key: "destination"}, %{index: true, value: "0", key: "msg_index"}], type: "wasm-ghost/withdraw"}, %{attributes: [%{index: true, value: "100000000factory/kujira148uazmy6ny8dxrpcfmu0c3zla0mczk7eg0t0z9cg6rzt5875s7dqe4qhcl/urcpt", key: "amount"}, %{index: true, value: "kujira148uazmy6ny8dxrpcfmu0c3zla0mczk7eg0t0z9cg6rzt5875s7dqe4qhcl", key: "spender"}, %{index: true, value: "0", key: "msg_index"}], type: "coin_spent"}, %{attributes: [%{index: true, value: "100000000factory/kujira148uazmy6ny8dxrpcfmu0c3zla0mczk7eg0t0z9cg6rzt5875s7dqe4qhcl/urcpt", key: "amount"}, %{index: true, value: "kujira18afpdapfxxlvxcf95a3rd6p0fsw37mnfryqg30", key: "receiver"}, %{index: true, value: "0", key: "msg_index"}], type: "coin_received"}, %{attributes: [%{index: true, value: "100000000factory/kujira148uazmy6ny8dxrpcfmu0c3zla0mczk7eg0t0z9cg6rzt5875s7dqe4qhcl/urcpt", key: "amount"}, %{index: true, value: "kujira18afpdapfxxlvxcf95a3rd6p0fsw37mnfryqg30", key: "recipient"}, %{index: true, value: "kujira148uazmy6ny8dxrpcfmu0c3zla0mczk7eg0t0z9cg6rzt5875s7dqe4qhcl", key: "sender"}, %{index: true, value: "0", key: "msg_index"}], type: "transfer"}, %{attributes: [%{index: true, value: "100000000factory/kujira148uazmy6ny8dxrpcfmu0c3zla0mczk7eg0t0z9cg6rzt5875s7dqe4qhcl/urcpt", key: "amount"}, %{index: true, value: "kujira18afpdapfxxlvxcf95a3rd6p0fsw37mnfryqg30", key: "spender"}, %{index: true, value: "0", key: "msg_index"}], type: "coin_spent"}, %{attributes: [%{index: true, value: "100000000factory/kujira148uazmy6ny8dxrpcfmu0c3zla0mczk7eg0t0z9cg6rzt5875s7dqe4qhcl/urcpt", key: "amount"}, %{index: true, value: "kujira18afpdapfxxlvxcf95a3rd6p0fsw37mnfryqg30", key: "burner"}, %{index: true, value: "0", key: "msg_index"}], type: "burn"}, %{attributes: [%{index: true, value: "100000000factory/kujira148uazmy6ny8dxrpcfmu0c3zla0mczk7eg0t0z9cg6rzt5875s7dqe4qhcl/urcpt", key: "amount"}, %{index: true, value: "kujira148uazmy6ny8dxrpcfmu0c3zla0mczk7eg0t0z9cg6rzt5875s7dqe4qhcl", key: "burn_from_address"}, %{index: true, value: "0", key: "msg_index"}], type: "burn"}, %{attributes: [%{index: true, value: "100000000factory/kujira1k3g54c2sc7g9mgzuzaukm9pvuzcjqy92nk9wse/uusdc", key: "amount"}, %{index: true, value: "kujira148uazmy6ny8dxrpcfmu0c3zla0mczk7eg0t0z9cg6rzt5875s7dqe4qhcl", key: "spender"}, %{index: true, value: "0", key: "msg_index"}], type: "coin_spent"}, %{attributes: [%{index: true, value: "100000000factory/kujira1k3g54c2sc7g9mgzuzaukm9pvuzcjqy92nk9wse/uusdc", key: "amount"}, %{index: true, value: "kujira1r4s3sxdnxevqkk8ns3x2yezrpm3az5c4yk9vuy60rr72ehm25k7s3ptxeg", key: "receiver"}, %{index: true, value: "0", key: "msg_index"}], type: "coin_received"}, %{attributes: [%{index: true, value: "100000000factory/kujira1k3g54c2sc7g9mgzuzaukm9pvuzcjqy92nk9wse/uusdc", key: "amount"}, %{index: true, value: "kujira1r4s3sxdnxevqkk8ns3x2yezrpm3az5c4yk9vuy60rr72ehm25k7s3ptxeg", key: "recipient"}, %{index: true, value: "kujira148uazmy6ny8dxrpcfmu0c3zla0mczk7eg0t0z9cg6rzt5875s7dqe4qhcl", key: "sender"}, %{index: true, value: "0", key: "msg_index"}], type: "transfer"}, %{attributes: [%{index: true, value: "kujira1r4s3sxdnxevqkk8ns3x2yezrpm3az5c4yk9vuy60rr72ehm25k7s3ptxeg", key: "_contract_address"}, %{index: true, value: "0", key: "msg_index"}], type: "execute"}, %{attributes: [%{index: true, value: "100000000factory/kujira1k3g54c2sc7g9mgzuzaukm9pvuzcjqy92nk9wse/uusdc", key: "amount"}, %{index: true, value: "kujira1r4s3sxdnxevqkk8ns3x2yezrpm3az5c4yk9vuy60rr72ehm25k7s3ptxeg", key: "spender"}, %{index: true, value: "0", key: "msg_index"}], type: "coin_spent"}, %{attributes: [%{index: true, value: "100000000factory/kujira1k3g54c2sc7g9mgzuzaukm9pvuzcjqy92nk9wse/uusdc", key: "amount"}, %{index: true, value: "kujira1zyn4t2rjqjp90hktmjfhaqfv6e4c0tnxcfyp0dagrt2jw8jjwm6q3xv65n", key: "receiver"}, %{index: true, value: "0", key: "msg_index"}], type: "coin_received"}, %{attributes: [%{index: true, value: "100000000factory/kujira1k3g54c2sc7g9mgzuzaukm9pvuzcjqy92nk9wse/uusdc", key: "amount"}, %{index: true, value: "kujira1zyn4t2rjqjp90hktmjfhaqfv6e4c0tnxcfyp0dagrt2jw8jjwm6q3xv65n", key: "recipient"}, %{index: true, value: "kujira1r4s3sxdnxevqkk8ns3x2yezrpm3az5c4yk9vuy60rr72ehm25k7s3ptxeg", key: "sender"}, %{index: true, value: "0", key: "msg_index"}], type: "transfer"}, %{attributes: [%{index: true, value: "kujira1zyn4t2rjqjp90hktmjfhaqfv6e4c0tnxcfyp0dagrt2jw8jjwm6q3xv65n", key: "_contract_address"}, %{index: true, value: "0", key: "msg_index"}], type: "execute"}, %{attributes: [%{index: true, value: "kujira1zyn4t2rjqjp90hktmjfhaqfv6e4c0tnxcfyp0dagrt2jw8jjwm6q3xv65n", key: "_contract_address"}, %{index: true, value: "0", key: "base_prize"}, %{index: true, value: "0", key: "msg_index"}], type: "wasm-axion/league/withdraw_rcpt_reply"}], sender: "kujira1k3g54c2sc7g9mgzuzaukm9pvuzcjqy92nk9wse", contract: "kujira1zyn4t2rjqjp90hktmjfhaqfv6e4c0tnxcfyp0dagrt2jw8jjwm6q3xv65n", msg_index: 0}
      res = League.parse_tx(nil, norm_tx)
    end
  end
end