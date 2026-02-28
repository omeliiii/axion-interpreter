defmodule ProtocolsTest do
  use ExUnit.Case

  require Logger
  alias AxionInterpreter.Protocols

  describe "protocols" do
    test "protocols details from json" do
      {:ok, %{"protocols" => protocols}} = Protocols.protocols_details()
      assert is_list(protocols)
    end

    test "get_protocol_from_msg OK" do
      tx_hash = "CtMKCugBCiQvY29zbXdhc20ud2FzbS52MS5Nc2dFeGVjdXRlQ29udHJhY3QSvwEKLWt1amlyYTE4ZHZnc3prOXlmMDM3YTduanVzZmdjbXVocXJkdHF3cHZwOGZjNhJBa3VqaXJhMXl1bTR2MHY1bDkyamt4bjh4cG45bWpnN3d1bGRrNzg0Y3RnNDI0dWU4Z3F2ZHA4OHF6bHFyMnFwMmoaS3sicmV0cmFjdF9vcmRlcnMiOnsib3JkZXJfaWR4cyI6WyIxNjg4MDIxIiwiMTY4ODAyMiIsIjE2ODgwMzAiLCIxNjg4MDMxIl19fQqdAgokL2Nvc213YXNtLndhc20udjEuTXNnRXhlY3V0ZUNvbnRyYWN0EvQBCi1rdWppcmExOGR2Z3N6azl5ZjAzN2E3bmp1c2ZnY211aHFyZHRxd3B2cDhmYzYSQWt1amlyYTF5dW00djB2NWw5MmpreG44eHBuOW1qZzd3dWxkazc4NGN0ZzQyNHVlOGdxdmRwODhxemxxcjJxcDJqGiJ7InN1Ym1pdF9vcmRlciI6eyJwcmljZSI6IjguMzUxIn19KlwKTmZhY3Rvcnkva3VqaXJhMXFrMDBoNWF0dXRwc3Y5MDB4MjAycHh4NDJucGpyOXRoZzU4ZG5xcGE3MmYycDdtMmx1YXNlNDQ0YTcvdXVzaxIKMTA1ODEzNDgyNwqdAgokL2Nvc213YXNtLndhc20udjEuTXNnRXhlY3V0ZUNvbnRyYWN0EvQBCi1rdWppcmExOGR2Z3N6azl5ZjAzN2E3bmp1c2ZnY211aHFyZHRxd3B2cDhmYzYSQWt1amlyYTF5dW00djB2NWw5MmpreG44eHBuOW1qZzd3dWxkazc4NGN0ZzQyNHVlOGdxdmRwODhxemxxcjJxcDJqGiJ7InN1Ym1pdF9vcmRlciI6eyJwcmljZSI6IjguMjI2In19KlwKTmZhY3Rvcnkva3VqaXJhMXFrMDBoNWF0dXRwc3Y5MDB4MjAycHh4NDJucGpyOXRoZzU4ZG5xcGE3MmYycDdtMmx1YXNlNDQ0YTcvdXVzaxIKMTc4NTkwNTEyNgqRAgokL2Nvc213YXNtLndhc20udjEuTXNnRXhlY3V0ZUNvbnRyYWN0EugBCi1rdWppcmExOGR2Z3N6azl5ZjAzN2E3bmp1c2ZnY211aHFyZHRxd3B2cDhmYzYSQWt1amlyYTF5dW00djB2NWw5MmpreG44eHBuOW1qZzd3dWxkazc4NGN0ZzQyNHVlOGdxdmRwODhxemxxcjJxcDJqGiJ7InN1Ym1pdF9vcmRlciI6eyJwcmljZSI6IjguNjIxIn19KlAKRGliYy8yNzM5NEZCMDkyRDJFQ0NENTYxMjNDNzRGMzZFNEMxRjkyNjAwMUNFQURBOUNBOTdFQTYyMkIyNUY0MUU1RUIyEgg0NjYwODc1MQqRAgokL2Nvc213YXNtLndhc20udjEuTXNnRXhlY3V0ZUNvbnRyYWN0EugBCi1rdWppcmExOGR2Z3N6azl5ZjAzN2E3bmp1c2ZnY211aHFyZHRxd3B2cDhmYzYSQWt1amlyYTF5dW00djB2NWw5MmpreG44eHBuOW1qZzd3dWxkazc4NGN0ZzQyNHVlOGdxdmRwODhxemxxcjJxcDJqGiJ7InN1Ym1pdF9vcmRlciI6eyJwcmljZSI6IjguNzUyIn19KlAKRGliYy8yNzM5NEZCMDkyRDJFQ0NENTYxMjNDNzRGMzZFNEMxRjkyNjAwMUNFQURBOUNBOTdFQTYyMkIyNUY0MUU1RUIyEgg4MDA4OTU1OBKzAQpSCkYKHy9jb3Ntb3MuY3J5cHRvLnNlY3AyNTZrMS5QdWJLZXkSIwohAoet9zlhc7Lw0jxa5Irq8KFPw6/XsjqB9UjEtPgZfXLIEgQKAggBGIusAhJdClcKTmZhY3Rvcnkva3VqaXJhMXFrMDBoNWF0dXRwc3Y5MDB4MjAycHh4NDJucGpyOXRoZzU4ZG5xcGE3MmYycDdtMmx1YXNlNDQ0YTcvdXVzaxIFMTQ5MzIQwetMGkDWJj/nlg7hqTyQkOtzORd7p3R19UgKwawqkP2CHYKjlDtW57LJ6iCg+4c1ruR7fZepPFYJnTkboyD2pmx8piYW"
      {:ok, tx64} = Base.decode64(tx_hash)
      %{body: %{messages: messages}} = Kujira.decode_tx(tx64)

      protocol = Protocols.get_protocol_from_message(hd(messages))

      assert protocol != nil
    end


    test "get_protocol_from_msg with extra protocols OK" do
      axion_league_message = %Cosmwasm.Wasm.V1.MsgExecuteContract{
        sender: "kujira1exampleaddress",
        contract: "kujira1fruj6hxy0k9phezn93s4qhjm5z0fxcesmhk5nrqh7920zvcck8fsd4cdv8",
        msg: "{\"participate\": {}}",
        funds: []
      }

      messages = [axion_league_message]
      extra_contracts = [%{id: "COMPT-1", name: "Axion.League", contract_name: "LEAGUE 1"}, %{id: "COMPT-2", name: "Axion.League", contract_name: "LEAGUE 2"}, %{id: "kujira1fruj6hxy0k9phezn93s4qhjm5z0fxcesmhk5nrqh7920zvcck8fsd4cdv8", name: "Axion.League", contract_name: "Togyo Competition 5"}, %{id: "kujira187wmqg5de3sgrtp567hyycv7ndvdqdrqm58k53s2h5fgvqcv6e7sgpssda", name: "Axion.League", contract_name: "Togyo Competition 6"}, %{id: "kujira1e5glu3x7x6ggawk99m39xl0n4udphkwflzmy3tdyxcym0w20g9esq7cmrl", name: "Axion.League", contract_name: "Togyo Competition 3"}, %{id: "kujira1l8rq9auzywfw2nkgnvxpnjnwntrxjap6ryv305ntmjuhev5am04qyg2y9d", name: "Axion.League", contract_name: "Togyo Competition 4"}]

      protocol = Protocols.get_protocol_from_message(hd(messages), extra_contracts)

      assert protocol != nil
    end


    test "get_protocol_from_msg no protocol" do
      protocol = Protocols.get_protocol_from_message(%Cosmwasm.Wasm.V1.MsgExecuteContract{
        sender: "kujira18dvgszk9yf037a7njusfgcmuhqrdtqwpvp8fc6",
        contract: "none",
        msg: "{\"retract_orders\":{\"order_idxs\":[\"1688021\",\"1688022\",\"1688030\",\"1688031\"]}}",
        funds: [],
        __unknown_fields__: []
      })

      assert protocol != nil
    end

  end

end
