ExUnit.start()

Mox.defmock(Kujira.Coin.Mock, for: AxionInterpreter.Kujira.CoinBehaviour)

Application.put_env(:axion_interpreter, :kujira_coin_module, Kujira.Coin.Mock)