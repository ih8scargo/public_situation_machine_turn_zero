alias PublicSituationMachineTurnZero.Architecture.{
  CardThreshold,
  ConstitutionalAlignment,
  EmbodiedRegarding
}

pocket = hd(CardThreshold.source()["pockets"])

read =
  for chart <- ["A", "B"], into: %{} do
    scope = ConstitutionalAlignment.read_turn(nil, nil, chart)
    aimed = EmbodiedRegarding.receiving(pocket, [0, 0], 0, chart)
    true = aimed["directedReceiving"]
    false = aimed["monitorThrough"]

    {chart,
     %{
       return: Map.take(scope, ~w(turn nativePin xtToXt xtTowardYt)),
       receiving:
         Map.take(
           aimed,
           ~w(target eye projection directedReceiving monitorThrough monitorObstruction)
         )
     }}
  end

IO.puts(Jason.encode!(read, pretty: true))
