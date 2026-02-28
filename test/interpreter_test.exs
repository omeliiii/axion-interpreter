defmodule InterpreterTest do
  use ExUnit.Case
  import Mox

  alias AxionInterpreter.Interpreter

  setup_all do
    tx_event_websocket = %{
      TxResult: %{
        tx: "CtMKCugBCiQvY29zbXdhc20ud2FzbS52MS5Nc2dFeGVjdXRlQ29udHJhY3QSvwEKLWt1amlyYTE4ZHZnc3prOXlmMDM3YTduanVzZmdjbXVocXJkdHF3cHZwOGZjNhJBa3VqaXJhMXl1bTR2MHY1bDkyamt4bjh4cG45bWpnN3d1bGRrNzg0Y3RnNDI0dWU4Z3F2ZHA4OHF6bHFyMnFwMmoaS3sicmV0cmFjdF9vcmRlcnMiOnsib3JkZXJfaWR4cyI6WyIxNjg4MDIxIiwiMTY4ODAyMiIsIjE2ODgwMzAiLCIxNjg4MDMxIl19fQqdAgokL2Nvc213YXNtLndhc20udjEuTXNnRXhlY3V0ZUNvbnRyYWN0EvQBCi1rdWppcmExOGR2Z3N6azl5ZjAzN2E3bmp1c2ZnY211aHFyZHRxd3B2cDhmYzYSQWt1amlyYTF5dW00djB2NWw5MmpreG44eHBuOW1qZzd3dWxkazc4NGN0ZzQyNHVlOGdxdmRwODhxemxxcjJxcDJqGiJ7InN1Ym1pdF9vcmRlciI6eyJwcmljZSI6IjguMzUxIn19KlwKTmZhY3Rvcnkva3VqaXJhMXFrMDBoNWF0dXRwc3Y5MDB4MjAycHh4NDJucGpyOXRoZzU4ZG5xcGE3MmYycDdtMmx1YXNlNDQ0YTcvdXVzaxIKMTA1ODEzNDgyNwqdAgokL2Nvc213YXNtLndhc20udjEuTXNnRXhlY3V0ZUNvbnRyYWN0EvQBCi1rdWppcmExOGR2Z3N6azl5ZjAzN2E3bmp1c2ZnY211aHFyZHRxd3B2cDhmYzYSQWt1amlyYTF5dW00djB2NWw5MmpreG44eHBuOW1qZzd3dWxkazc4NGN0ZzQyNHVlOGdxdmRwODhxemxxcjJxcDJqGiJ7InN1Ym1pdF9vcmRlciI6eyJwcmljZSI6IjguMjI2In19KlwKTmZhY3Rvcnkva3VqaXJhMXFrMDBoNWF0dXRwc3Y5MDB4MjAycHh4NDJucGpyOXRoZzU4ZG5xcGE3MmYycDdtMmx1YXNlNDQ0YTcvdXVzaxIKMTc4NTkwNTEyNgqRAgokL2Nvc213YXNtLndhc20udjEuTXNnRXhlY3V0ZUNvbnRyYWN0EugBCi1rdWppcmExOGR2Z3N6azl5ZjAzN2E3bmp1c2ZnY211aHFyZHRxd3B2cDhmYzYSQWt1amlyYTF5dW00djB2NWw5MmpreG44eHBuOW1qZzd3dWxkazc4NGN0ZzQyNHVlOGdxdmRwODhxemxxcjJxcDJqGiJ7InN1Ym1pdF9vcmRlciI6eyJwcmljZSI6IjguNjIxIn19KlAKRGliYy8yNzM5NEZCMDkyRDJFQ0NENTYxMjNDNzRGMzZFNEMxRjkyNjAwMUNFQURBOUNBOTdFQTYyMkIyNUY0MUU1RUIyEgg0NjYwODc1MQqRAgokL2Nvc213YXNtLndhc20udjEuTXNnRXhlY3V0ZUNvbnRyYWN0EugBCi1rdWppcmExOGR2Z3N6azl5ZjAzN2E3bmp1c2ZnY211aHFyZHRxd3B2cDhmYzYSQWt1amlyYTF5dW00djB2NWw5MmpreG44eHBuOW1qZzd3dWxkazc4NGN0ZzQyNHVlOGdxdmRwODhxemxxcjJxcDJqGiJ7InN1Ym1pdF9vcmRlciI6eyJwcmljZSI6IjguNzUyIn19KlAKRGliYy8yNzM5NEZCMDkyRDJFQ0NENTYxMjNDNzRGMzZFNEMxRjkyNjAwMUNFQURBOUNBOTdFQTYyMkIyNUY0MUU1RUIyEgg4MDA4OTU1OBKzAQpSCkYKHy9jb3Ntb3MuY3J5cHRvLnNlY3AyNTZrMS5QdWJLZXkSIwohAoet9zlhc7Lw0jxa5Irq8KFPw6/XsjqB9UjEtPgZfXLIEgQKAggBGIusAhJdClcKTmZhY3Rvcnkva3VqaXJhMXFrMDBoNWF0dXRwc3Y5MDB4MjAycHh4NDJucGpyOXRoZzU4ZG5xcGE3MmYycDdtMmx1YXNlNDQ0YTcvdXVzaxIFMTQ5MzIQwetMGkDWJj/nlg7hqTyQkOtzORd7p3R19UgKwawqkP2CHYKjlDtW57LJ6iCg+4c1ruR7fZepPFYJnTkboyD2pmx8piYW",
        result: %{
          log: "[{\"msg_index\":0,\"events\":[{\"type\":\"wasm\",\"attributes\":[{\"key\":\"order_idx\",\"value\":\"1922210\"}]}, {\"type\":\"message\",\"attributes\":[{\"key\":\"action\",\"value\":\"/cosmwasm.wasm.v1.MsgExecuteContract\"},{\"key\":\"sender\",\"value\":\"kujira18dvgszk9yf037a7njusfgcmuhqrdtqwpvp8fc6\"},{\"key\":\"module\",\"value\":\"wasm\"}]},{\"type\":\"execute\",\"attributes\":[{\"key\":\"_contract_address\",\"value\":\"kujira1yum4v0v5l92jkxn8xpn9mjg7wuldk784ctg424ue8gqvdp88qzlqr2qp2j\"}]},{\"type\":\"wasm\",\"attributes\":[{\"key\":\"_contract_address\",\"value\":\"kujira1yum4v0v5l92jkxn8xpn9mjg7wuldk784ctg424ue8gqvdp88qzlqr2qp2j\"},{\"key\":\"action\",\"value\":\"retract_orders\"},{\"key\":\"market\",\"value\":\"kujira1yum4v0v5l92jkxn8xpn9mjg7wuldk784ctg424ue8gqvdp88qzlqr2qp2j\"}]},{\"type\":\"coin_spent\",\"attributes\":[{\"key\":\"spender\",\"value\":\"kujira18dvgszk9yf037a7njusfgcmuhqrdtqwpvp8fc6\"},{\"key\":\"amount\",\"value\":\"3813207ibc/27394FB092D2ECCD56123C74F36E4C1F926001CEADA9CA97EA622B25F41E5EB2\"}]},{\"type\":\"coin_received\",\"attributes\":[{\"key\":\"receiver\",\"value\":\"kujira18dvgszk9yf037a7njusfgcmuhqrdtqwpvp8fc6\"},{\"key\":\"amount\",\"value\":\"3813207ibc/27394FB092D2ECCD56123C74F36E4C1F926001CEADA9CA97EA622B25F41E5EB2\"}]},{\"type\":\"transfer\",\"attributes\":[{\"key\":\"recipient\",\"value\":\"kujira18dvgszk9yf037a7njusfgcmuhqrdtqwpvp8fc6\"},{\"key\":\"sender\",\"value\":\"kujira1yum4v0v5l92jkxn8xpn9mjg7wuldk784ctg424ue8gqvdp88qzlqr2qp2j\"},{\"key\":\"amount\",\"value\":\"3813207ibc/27394FB092D2ECCD56123C74F36E4C1F926001CEADA9CA97EA622B25F41E5EB2\"}]}]},{\"msg_index\":1,\"events\":[{\"type\":\"wasm\",\"attributes\":[{\"key\":\"order_idx\",\"value\":\"1922210\"}]}, {\"type\":\"message\",\"attributes\":[{\"key\":\"action\",\"value\":\"/cosmwasm.wasm.v1.MsgExecuteContract\"},{\"key\":\"sender\",\"value\":\"kujira18dvgszk9yf037a7njusfgcmuhqrdtqwpvp8fc6\"},{\"key\":\"module\",\"value\":\"wasm\"}]},{\"type\":\"coin_spent\",\"attributes\":[{\"key\":\"spender\",\"value\":\"kujira18dvgszk9yf037a7njusfgcmuhqrdtqwpvp8fc6\"},{\"key\":\"amount\",\"value\":\"3797851ibc/27394FB092D2ECCD56123C74F36E4C1F926001CEADA9CA97EA622B25F41E5EB2\"}]},{\"type\":\"coin_received\",\"attributes\":[{\"key\":\"receiver\",\"value\":\"kujira1yum4v0v5l92jkxn8xpn9mjg7wuldk784ctg424ue8gqvdp88qzlqr2qp2j\"},{\"key\":\"amount\",\"value\":\"3797851ibc/27394FB092D2ECCD56123C74F36E4C1F926001CEADA9CA97EA622B25F41E5EB2\"}]},{\"type\":\"transfer\",\"attributes\":[{\"key\":\"recipient\",\"value\":\"kujira1yum4v0v5l92jkxn8xpn9mjg7wuldk784ctg424ue8gqvdp88qzlqr2qp2j\"},{\"key\":\"sender\",\"value\":\"kujira18dvgszk9yf037a7njusfgcmuhqrdtqwpvp8fc6\"},{\"key\":\"amount\",\"value\":\"3797851ibc/27394FB092D2ECCD56123C74F36E4C1F926001CEADA9CA97EA622B25F41E5EB2\"}]}]},{\"msg_index\":2,\"events\":[{\"type\":\"wasm\",\"attributes\":[{\"key\":\"order_idx\",\"value\":\"1922210\"}]}, {\"type\":\"message\",\"attributes\":[{\"key\":\"action\",\"value\":\"/cosmwasm.wasm.v1.MsgExecuteContract\"},{\"key\":\"sender\",\"value\":\"kujira18dvgszk9yf037a7njusfgcmuhqrdtqwpvp8fc6\"},{\"key\":\"module\",\"value\":\"wasm\"}]},{\"type\":\"coin_spent\",\"attributes\":[{\"key\":\"spender\",\"value\":\"kujira18dvgszk9yf037a7njusfgcmuhqrdtqwpvp8fc6\"},{\"key\":\"amount\",\"value\":\"3797851ibc/27394FB092D2ECCD56123C74F36E4C1F926001CEADA9CA97EA622B25F41E5EB2\"}]},{\"type\":\"coin_received\",\"attributes\":[{\"key\":\"receiver\",\"value\":\"kujira1yum4v0v5l92jkxn8xpn9mjg7wuldk784ctg424ue8gqvdp88qzlqr2qp2j\"},{\"key\":\"amount\",\"value\":\"3797851ibc/27394FB092D2ECCD56123C74F36E4C1F926001CEADA9CA97EA622B25F41E5EB2\"}]},{\"type\":\"transfer\",\"attributes\":[{\"key\":\"recipient\",\"value\":\"kujira1yum4v0v5l92jkxn8xpn9mjg7wuldk784ctg424ue8gqvdp88qzlqr2qp2j\"},{\"key\":\"sender\",\"value\":\"kujira18dvgszk9yf037a7njusfgcmuhqrdtqwpvp8fc6\"},{\"key\":\"amount\",\"value\":\"3797851ibc/27394FB092D2ECCD56123C74F36E4C1F926001CEADA9CA97EA622B25F41E5EB2\"}]}]},{\"msg_index\":3,\"events\":[{\"type\":\"wasm\",\"attributes\":[{\"key\":\"order_idx\",\"value\":\"1922210\"}]}, {\"type\":\"message\",\"attributes\":[{\"key\":\"action\",\"value\":\"/cosmwasm.wasm.v1.MsgExecuteContract\"},{\"key\":\"sender\",\"value\":\"kujira18dvgszk9yf037a7njusfgcmuhqrdtqwpvp8fc6\"},{\"key\":\"module\",\"value\":\"wasm\"}]},{\"type\":\"coin_spent\",\"attributes\":[{\"key\":\"spender\",\"value\":\"kujira18dvgszk9yf037a7njusfgcmuhqrdtqwpvp8fc6\"},{\"key\":\"amount\",\"value\":\"3797851ibc/27394FB092D2ECCD56123C74F36E4C1F926001CEADA9CA97EA622B25F41E5EB2\"}]},{\"type\":\"coin_received\",\"attributes\":[{\"key\":\"receiver\",\"value\":\"kujira1yum4v0v5l92jkxn8xpn9mjg7wuldk784ctg424ue8gqvdp88qzlqr2qp2j\"},{\"key\":\"amount\",\"value\":\"3797851ibc/27394FB092D2ECCD56123C74F36E4C1F926001CEADA9CA97EA622B25F41E5EB2\"}]},{\"type\":\"transfer\",\"attributes\":[{\"key\":\"recipient\",\"value\":\"kujira1yum4v0v5l92jkxn8xpn9mjg7wuldk784ctg424ue8gqvdp88qzlqr2qp2j\"},{\"key\":\"sender\",\"value\":\"kujira18dvgszk9yf037a7njusfgcmuhqrdtqwpvp8fc6\"},{\"key\":\"amount\",\"value\":\"3797851ibc/27394FB092D2ECCD56123C74F36E4C1F926001CEADA9CA97EA622B25F41E5EB2\"}]}]},{\"msg_index\":4,\"events\":[{\"type\":\"wasm\",\"attributes\":[{\"key\":\"order_idx\",\"value\":\"1922210\"}]}, {\"type\":\"message\",\"attributes\":[{\"key\":\"action\",\"value\":\"/cosmwasm.wasm.v1.MsgExecuteContract\"},{\"key\":\"sender\",\"value\":\"kujira18dvgszk9yf037a7njusfgcmuhqrdtqwpvp8fc6\"},{\"key\":\"module\",\"value\":\"wasm\"}]},{\"type\":\"coin_spent\",\"attributes\":[{\"key\":\"spender\",\"value\":\"kujira18dvgszk9yf037a7njusfgcmuhqrdtqwpvp8fc6\"},{\"key\":\"amount\",\"value\":\"3797851ibc/27394FB092D2ECCD56123C74F36E4C1F926001CEADA9CA97EA622B25F41E5EB2\"}]},{\"type\":\"coin_received\",\"attributes\":[{\"key\":\"receiver\",\"value\":\"kujira1yum4v0v5l92jkxn8xpn9mjg7wuldk784ctg424ue8gqvdp88qzlqr2qp2j\"},{\"key\":\"amount\",\"value\":\"3797851ibc/27394FB092D2ECCD56123C74F36E4C1F926001CEADA9CA97EA622B25F41E5EB2\"}]},{\"type\":\"transfer\",\"attributes\":[{\"key\":\"recipient\",\"value\":\"kujira1yum4v0v5l92jkxn8xpn9mjg7wuldk784ctg424ue8gqvdp88qzlqr2qp2j\"},{\"key\":\"sender\",\"value\":\"kujira18dvgszk9yf037a7njusfgcmuhqrdtqwpvp8fc6\"},{\"key\":\"amount\",\"value\":\"3797851ibc/27394FB092D2ECCD56123C74F36E4C1F926001CEADA9CA97EA622B25F41E5EB2\"}]}]}]"
        },
        height: "1"
      }
    }

    tx_event_set_winners = %{
      TxResult: %{
        tx: "Cs4CCssCCiQvY29zbXdhc20ud2FzbS52MS5Nc2dFeGVjdXRlQ29udHJhY3QSogIKLWt1amlyYTFrM2c1NGMyc2M3ZzltZ3p1emF1a205cHZ1emNqcXk5Mm5rOXdzZRJBa3VqaXJhMWNweDhmam11c3hndnh6NHR5d2RtcGxxamZ3MmR0cWgwNThhYW1kcHdoanBlOWxlMDNkOXFoOHcycXkarQF7InNldF93aW5uZXJzIjp7Indpbm5lcnMiOlsia3VqaXJhMWszZzU0YzJzYzdnOW1nenV6YXVrbTlwdnV6Y2pxeTkybms5d3NlIiwia3VqaXJhMWN5eXpweHBseGR6a2VlYTdrd3N5ZGFkZzg3MzU3cW5hd3c4NGRnIiwia3VqaXJhMThzNWx5bm5teDM3aHE0d2xydzlnZG42OHNnMnV4cDVyMzltamg1Il19fRJnClAKRgofL2Nvc21vcy5jcnlwdG8uc2VjcDI1NmsxLlB1YktleRIjCiEC/lpX09xSuT3iHUJlaigzGjn1t6WkGZEvyfzZLw1oLFgSBAoCCAEYNBITCg0KBXVrdWppEgQxMTY0EIPoOBpANkCw2Hi+kI+rojyv7FMoz+958w8dGKaGtKX8odgfe1NcPwCU1tixH4AfVSlVlcaALj420jPm4+ErqvKRB3Gt/g==",
        result: %{
          log: "[{\"msg_index\":0,\"events\":[{\"type\":\"wasm-axion/league/withdraw_rcpt_reply\",\"attributes\":[{\"key\":\"base_prize\",\"value\":\"0\"}]}]}]"
        },
        height: "1"
      }
    }

    tx_event_grpc = %{height: "1", tx: %Google.Protobuf.Any{type_url: "/cosmos.tx.v1beta1.Tx", value: <<10, 214, 1, 10, 211, 1, 10, 36, 47, 99, 111, 115, 109, 119, 97, 115, 109, 46, 119, 97, 115, 109, 46, 118, 49, 46, 77, 115, 103, 69, 120, 101, 99, 117, 116, 101, 67, 111, 110, 116, 114, 97, 99, 116, 18, 170, 1, 10, 45, 107, 117, 106, 105, 114, 97, 49, 97, 109, 102, 50, 55, 107, 107, 107, 53, 108, 99, 112, 52, 53, 52, 48, 100, 48, 54, 55, 50, 107, 119, 54, 113, 109, 112, 97, 102, 117, 48, 51, 109, 122, 109, 100, 114, 56, 18, 65, 107, 117, 106, 105, 114, 97, 49, 56, 118, 52, 55, 110, 113, 109, 104, 118, 101, 106, 120, 51, 118, 99, 52, 57, 56, 112, 97, 110, 116, 103, 56, 118, 114, 52, 51, 53, 120, 97, 48, 114, 116, 54, 120, 48, 109, 54, 107, 122, 104, 112, 54, 121, 117, 113, 109, 99, 112, 56, 115, 52, 120, 56, 106, 50, 99, 26, 35, 123, 34, 115, 117, 98, 109, 105, 116, 95, 111, 114, 100, 101, 114, 34, 58, 123, 34, 112, 114, 105, 99, 101, 34, 58, 34, 48, 46, 48, 56, 54, 57, 34, 125, 125, 42, 17, 10, 5, 117, 107, 117, 106, 105, 18, 8, 53, 51, 56, 56, 48, 48, 48, 48, 18, 105, 10, 82, 10, 70, 10, 31, 47, 99, 111, 115, 109, 111, 115, 46, 99, 114, 121, 112, 116, 111, 46, 115, 101, 99, 112, 50, 53, 54, 107, 49, 46, 80, 117, 98, 75, 101, 121, 18, 35, 10, 33, 3, 133, 240, 39, 158, 30, 182, 100, 187, 132, 226, 180, 126, 220, 75, 30, 109, 232, 36, 76, 144, 177, 78, 248, 183, 82, 198, 168, 144, 19, 232, 75, 16, 18, 4, 10, 2, 8, 1, 24, 241, 186, 1, 18, 19, 10, 13, 10, 5, 117, 107, 117, 106, 105, 18, 4, 53, 48, 48, 48, 16, 160, 194, 30, 26, 64, 84, 151, 6, 117, 112, 208, 142, 6, 145, 40, 246, 215, 7, 135, 69, 223, 123, 101, 39, 97, 152, 250, 185, 164, 222, 132, 98, 114, 86, 70, 55, 63, 83, 89, 206, 157, 46, 32, 200, 93, 109, 95, 134, 46, 65, 110, 41, 152, 108, 31, 212, 194, 69, 113, 250, 117, 125, 175, 208, 52, 93, 186, 98, 139>>, __unknown_fields__: []}, txhash: "669EA11B279DC1979758DA96ACE2495405AC3250E2B2CFFCA37133E1871D4D9A", raw_log: "[{\"msg_index\":0,\"events\":[{\"type\":\"message\",\"attributes\":[{\"key\":\"action\",\"value\":\"/cosmwasm.wasm.v1.MsgExecuteContract\"},{\"key\":\"sender\",\"value\":\"kujira1amf27kkk5lcp4540d0672kw6qmpafu03mzmdr8\"},{\"key\":\"module\",\"value\":\"wasm\"}]},{\"type\":\"coin_spent\",\"attributes\":[{\"key\":\"spender\",\"value\":\"kujira1amf27kkk5lcp4540d0672kw6qmpafu03mzmdr8\"},{\"key\":\"amount\",\"value\":\"53880000ukuji\"}]},{\"type\":\"coin_received\",\"attributes\":[{\"key\":\"receiver\",\"value\":\"kujira18v47nqmhvejx3vc498pantg8vr435xa0rt6x0m6kzhp6yuqmcp8s4x8j2c\"},{\"key\":\"amount\",\"value\":\"53880000ukuji\"}]},{\"type\":\"transfer\",\"attributes\":[{\"key\":\"recipient\",\"value\":\"kujira18v47nqmhvejx3vc498pantg8vr435xa0rt6x0m6kzhp6yuqmcp8s4x8j2c\"},{\"key\":\"sender\",\"value\":\"kujira1amf27kkk5lcp4540d0672kw6qmpafu03mzmdr8\"},{\"key\":\"amount\",\"value\":\"53880000ukuji\"}]},{\"type\":\"execute\",\"attributes\":[{\"key\":\"_contract_address\",\"value\":\"kujira18v47nqmhvejx3vc498pantg8vr435xa0rt6x0m6kzhp6yuqmcp8s4x8j2c\"}]},{\"type\":\"wasm\",\"attributes\":[{\"key\":\"_contract_address\",\"value\":\"kujira18v47nqmhvejx3vc498pantg8vr435xa0rt6x0m6kzhp6yuqmcp8s4x8j2c\"},{\"key\":\"action\",\"value\":\"submit_order\"},{\"key\":\"market\",\"value\":\"kujira18v47nqmhvejx3vc498pantg8vr435xa0rt6x0m6kzhp6yuqmcp8s4x8j2c\"},{\"key\":\"order_idx\",\"value\":\"1922210\"},{\"key\":\"quote_price\",\"value\":\"0.0869\"},{\"key\":\"offer_amount\",\"value\":\"53880000\"},{\"key\":\"offer_denom\",\"value\":\"ukuji\"}]},{\"type\":\"wasm-trade\",\"attributes\":[{\"key\":\"_contract_address\",\"value\":\"kujira18v47nqmhvejx3vc498pantg8vr435xa0rt6x0m6kzhp6yuqmcp8s4x8j2c\"},{\"key\":\"market\",\"value\":\"kujira18v47nqmhvejx3vc498pantg8vr435xa0rt6x0m6kzhp6yuqmcp8s4x8j2c\"},{\"key\":\"base_amount\",\"value\":\"53880000\"},{\"key\":\"quote_amount\",\"value\":\"9369732\"},{\"key\":\"type\",\"value\":\"sell\"}]}]}]"}

    extra_contracts = [%{id: "COMPT-1", name: "Axion.League", contract_name: "LEAGUE 1"}, %{id: "COMPT-2", name: "Axion.League", contract_name: "LEAGUE 2"}, %{id: "kujira1ntjcx5tmclmh2tzvtk0tfum6uan77rfe89kl8c2tw2x9mm69yt5sats76f", name: "Axion.League", contract_name: "Competition2"}, %{id: "kujira1nuxf3h2rfqtern0nj2yhtkp5ckc93k49dl8vlw82lhhvxpnehpcsyjnkf3", name: "Axion.League", contract_name: "Competition4"}, %{id: "kujira14axkmnsz2avyu2rn0hk5l8rw07lfg3f7jdwywah3qljh45f2vrwqmmm4df", name: "Axion.League", contract_name: "Competition1"}, %{id: "kujira1cpx8fjmusxgvxz4tywdmplqjfw2dtqh058aamdpwhjpe9le03d9qh8w2qy", name: "Axion.League", contract_name: "Competition6"}, %{id: "kujira1h79jc5wvjwtcvgkhtshndphfrlx0h4lmvs2cpvn5f46jzhyjzw3slczdgr", name: "Axion.League", contract_name: "Competition3"}, %{id: "kujira1k64qldv62363j5z3v4gth8wqdr57ava6enx42dzr3f02cxusevmqu89uyu", name: "Axion.League", contract_name: "Competition5"}, %{id: "REF-PROG-1", name: "Axion.Referral", contract_name: nil}, %{id: "kujira1ahfs0qavwnadmte9pk2wr3r9409uyqa4nrf2nrv0wegp4pjdrdhqx55e9r", name: "Axion.Referral", contract_name: "REF-PROG"}]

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

    tx_event_instantiate_league = %{TxResult: %{result: %{data: "EncKMC9jb3Ntd2FzbS53YXNtLnYxLk1zZ0luc3RhbnRpYXRlQ29udHJhY3RSZXNwb25zZRJDCkFrdWppcmExMzd3MHdmY2gyZGZtejdqbDJhcDhwY21zd2FzajhrZzA2YXk0ZHRqenc3dHprbjc3dWZ4cXozbjJkOQ==", events: [%{attributes: [%{index: true, value: "", key: "fee"}, %{index: true, value: "kujira1k3g54c2sc7g9mgzuzaukm9pvuzcjqy92nk9wse", key: "fee_payer"}], type: "tx"}, %{attributes: [%{index: true, value: "kujira1k3g54c2sc7g9mgzuzaukm9pvuzcjqy92nk9wse/18", key: "acc_seq"}], type: "tx"}, %{attributes: [%{index: true, value: "PdKfzLbQu6rIuAKZcFWYhHvErTeLNGUEDDrRwvGxfpcRzOKbZulHV592o9R8Ku5UsMuoWdsrI0ConPaNDOowBw==", key: "signature"}], type: "tx"}, %{attributes: [%{index: true, value: "/cosmwasm.wasm.v1.MsgInstantiateContract", key: "action"}, %{index: true, value: "kujira1k3g54c2sc7g9mgzuzaukm9pvuzcjqy92nk9wse", key: "sender"}, %{index: true, value: "wasm", key: "module"}, %{index: true, value: "0", key: "msg_index"}], type: "message"}, %{attributes: [%{index: true, value: "kujira137w0wfch2dfmz7jl2ap8pcmswasj8kg06ay4dtjzw7tzkn77ufxqz3n2d9", key: "_contract_address"}, %{index: true, value: "13", key: "code_id"}, %{index: true, value: "0", key: "msg_index"}], type: "instantiate"}, %{attributes: [%{index: true, value: "kujira137w0wfch2dfmz7jl2ap8pcmswasj8kg06ay4dtjzw7tzkn77ufxqz3n2d9", key: "_contract_address"}, %{index: true, value: "factory/kujira1k3g54c2sc7g9mgzuzaukm9pvuzcjqy92nk9wse/uusdc", key: "ticket_denom"}, %{index: true, value: "factory/kujira148uazmy6ny8dxrpcfmu0c3zla0mczk7eg0t0z9cg6rzt5875s7dqe4qhcl/urcpt", key: "rcpt_denom"}, %{index: true, value: "0", key: "msg_index"}], type: "wasm-axion/league/instantiate"}], gas_wanted: "500000", gas_used: "342763"}, height: "1096", tx: "CrkHCrYHCigvY29zbXdhc20ud2FzbS52MS5Nc2dJbnN0YW50aWF0ZUNvbnRyYWN0EokHCi1rdWppcmExazNnNTRjMnNjN2c5bWd6dXphdWttOXB2dXpjanF5OTJuazl3c2UYDSILbGVhZ3VldGVzdDQqyAZ7Im93bmVyIjoia3VqaXJhMWszZzU0YzJzYzdnOW1nenV6YXVrbTlwdnV6Y2pxeTkybms5d3NlIiwibmFtZSI6ImxlYWd1ZSB0ZXN0IDQiLCJkZXNjcmlwdGlvbiI6InRvZ3lvX2NvbXBldGl0aW9uX3N0YXJ0X3RoaXJ0eW9uZV9taW51dGVzNCIsInByb3RvY29scyI6WyJGaW4iXSwicnVsZXMiOiJ7XCJmaW5cIjoge1wiYWJzb2x1dGVfcHJvZml0X2xvc3NfZmFjdG9yXCI6IDEsIFwicmVsYXRpdmVfcHJvZml0X2xvc3NfZmFjdG9yXCI6IDF9fSIsInN0YXJ0X2F0IjoiMTcyNzc3MTcwMTAwMDAwMDAwMCIsImVuZF9hdCI6IjE3Mjc3NzE3MDIwMDAwMDAwMDAiLCJwYXJ0bmVyc2hpcHMiOlsiTWFudGEiLCJLdWppcmEiXSwiZGlzcGxheV9ydWxlcyI6WyJSdWxlIDEiLCJSdWxlIDIiLCJSdWxlIDMiXSwiY29udHJhY3RzIjp7InZhdWx0Ijoia3VqaXJhMTQ4dWF6bXk2bnk4ZHhycGNmbXUwYzN6bGEwbWN6azdlZzB0MHo5Y2c2cnp0NTg3NXM3ZHFlNHFoY2wiLCJhZGFwdGVyIjoia3VqaXJhMXE4NnF3ZTczdnQzbWs1bWxhNzBoZGxrY3g2bXM0dDJjOTBldDU2czV6dWduenQwMGhyeXNhbTJoOGwiLCJyZWZlcnJhbCI6Imt1amlyYTFkbHg2MG40N3RjMGpjamxoMjA1bWd6NmNjbW50eW1zZHloNzN0bDh2aG1ndzhoc3YzZnJzMnd5dnRxIn0sInRpY2tldF9hbW91bnQiOiIxMDAwMDAwMDAiLCJkaXN0cmlidXRpb24iOnsicmV3YXJkcyI6WyIxLjAwIl0sInByb3RvY29sIjp7ImFkZHJlc3MiOiJrdWppcmExazNnNTRjMnNjN2c5bWd6dXphdWttOXB2dXpjanF5OTJuazl3c2UiLCJmZWUiOiIwLjAwIn0sInJlZmVycmFsX2ZlZSI6IjAuMTAifSwid2hpdGVsaXN0ZWRfZGVub21zIjoiYWxsIn0SWApQCkYKHy9jb3Ntb3MuY3J5cHRvLnNlY3AyNTZrMS5QdWJLZXkSIwohAv5aV9PcUrk94h1CZWooMxo59belpBmRL8n82S8NaCxYEgQKAggBGBISBBCgwh4aQD3Sn8y20LuqyLgCmXBVmIR7xK03izRlBAw60cLxsX6XEczim2bpR1efdqPUfCruVLDLqFnbKyNAqJz2jQzqMAc="}}

    tx_event_instantiate_referral = %{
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

    {:ok, tx_event_websocket: tx_event_websocket, tx_event_grpc: tx_event_grpc, kujira_return: kujira_return, tx_event_set_winners: tx_event_set_winners, extra_contracts: extra_contracts, tx_event_instantiate_referral: tx_event_instantiate_referral, tx_event_instantiate_league: tx_event_instantiate_league}
  end

  test "decode_tx websocket", context do
    stub(Kujira.Coin.Mock, :parse_coins, fn _, _ ->
      context[:kujira_return]
    end)

    {:ok, txs} = Interpreter.decode_tx(context[:tx_event_websocket], nil, nil, nil)

    assert length(txs) == 5
  end

  test "decode_tx instantiate referral", context do
    stub(Kujira.Coin.Mock, :parse_coins, fn _, _ ->
      context[:kujira_return]
    end)

    {:ok, txs} = Interpreter.decode_tx(context[:tx_event_instantiate_referral], nil, nil, %{"Axion.League" => 12, "Axion.Referral" => 11})

    assert length(txs) == 1
  end

  test "decode_tx instantiate league", context do
    stub(Kujira.Coin.Mock, :parse_coins, fn _, _ ->
      context[:kujira_return]
    end)

    {:ok, txs} = Interpreter.decode_tx(context[:tx_event_instantiate_league], nil, nil, %{"Axion.League" => 13, "Axion.Referral" => 12})

    assert length(txs) == 1
  end

  test "decode_tx grpc", context do
    stub(Kujira.Coin.Mock, :parse_coins, fn _, _ ->
      context[:kujira_return]
    end)

    {:ok, txs} = Interpreter.decode_tx(context[:tx_event_set_winners], nil, context[:extra_contracts], nil)

    assert length(txs) == 1
  end
end
