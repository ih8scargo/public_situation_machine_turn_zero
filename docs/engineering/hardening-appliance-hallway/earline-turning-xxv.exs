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
    true = transfer["inverseResidual"] < 1.0e-9
    stock = [[2.52,1.81,-3.49],[3.48,1.81,-3.49],[3.48,2.03,-3.49],[2.52,2.03,-3.49]]
    true = transfer["purchases"] == Enum.map(stock,&CardRelationings.point(&1,side))
    IO.inspect(Map.take(transfer,~w(sailclothSource inverseResidual purchases)),label: side,limit: 16)
    for point <- Map.values(Map.take(TraversalingPurchase.medium(),~w(groundward sacral seat))) do
      restored = CardRelationings.native_point(CardRelationings.point(point,side),side)
      true = Enum.zip(point,restored) |> Enum.all?(fn {x,y} -> abs(x-y)<1.0e-9 end)
    end
  end
  alias PublicSituationMachineTurnZero.Architecture.{ReciprocalOptics,ResponsiveApproach}
  1 = receipt.issuing.turn
  0 = receipt.receiving.turn
  nil = receipt.receiving.acquired_tail
  true = receipt.prepared_screen.receiver.corners == receipt.receiving.screen
  for {record,local} <- [{receipt.issuing,a},{receipt.receiving,b_before}] do
    pose = ResponsiveApproach.restore(get_in(local,["native","A"]))
    table = ReciprocalOptics.local(local,pose)
    true = record.seams.table_pivot == CardRelationings.point(table.pivot,record.chart)
    nil = record.seams.sail_cloth.reciprocal_mount
    IO.inspect({record.turn,record.phase,record.chart,table.pivot,record.seams.projected_two.seam,
      record.seams.readings["light"].table}, label: "local seam",limit: 15)
  end
  IO.puts("independent receiver retained TURN 0")
  """)
end
