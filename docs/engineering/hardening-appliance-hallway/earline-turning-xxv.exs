# From bdb464b8 in a disposable synthetic CR130 development harness.
course = File.read!("test/browser/cr130_fixture.exs")
[setup, rest] = String.split(course, "true = issuer.owner != approaching.owner", parts: 2)
[through_receipt,_] = String.split(rest, "# Optional inspection of this exact pair", parts: 2)
for reverse <- [false,true] do
  order = if reverse, do: "{issuer,approaching} = {approaching,issuer}", else: ""
  Code.eval_string(setup <> "\n" <> order <> "\ntrue = issuer.owner != approaching.owner\n" <> through_receipt <> ~S"""

  alias PublicSituationMachineTurnZero.Architecture.{CollarRegistration,TraversalingPurchase,CardRelationings}
  a = cards.(issuer)
  t = TheatreStanding.current_turn(a)
  1 = t["index"]
  nil = TheatreStanding.current_turn(cards.(approaching))
  turns = TraversalingPurchase.course(a)["turns"]
  for side <- ["A","B"] do
    collar = CollarRegistration.acquired(turns,t,side)
    1 = collar["openedAt"]
    transfer = collar["cupToCollar"]
    4 = length(transfer["transported"])
    IO.inspect(Map.take(transfer,~w(sailclothSource inverseResidual purchases)),label: side,limit: 16)
    for point <- Map.values(Map.take(TraversalingPurchase.medium(),~w(groundward sacral seat))) do
      restored = CardRelationings.native_point(CardRelationings.point(point,side),side)
      true = Enum.zip(point,restored) |> Enum.all?(fn {x,y} -> abs(x-y)<1.0e-9 end)
    end
  end
  IO.inspect(Map.keys(receipt), label: "receipt")
  IO.inspect(Map.keys(receipt.issuing), label: "issuing")
  IO.inspect(Map.keys(receipt.receiving), label: "receiving")
  IO.puts("independent receiver retained TURN 0")
  """)
end
