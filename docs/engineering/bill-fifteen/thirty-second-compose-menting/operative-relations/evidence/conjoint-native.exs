alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  ClaspedSections,
  Computatorium,
  FurnishingSurface,
  ResponsiveApproach,
  TheatreStanding,
  TransverseRegarding
}

alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon

{:ok, cards} =
  CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{
    "holding" => "detached-conjoint-commissioning"
  })

{:ok, cards} = CardMotor.command(cards, :ft, "ordinary_text", %{"text" => "T", "turn" => "0"})
proposal = FurnishingSurface.ordinary_proposal(cards)
initial = ResponsiveApproach.initial()
reference = Computatorium.reference()

stations =
  for station <- [0, 1, -1] do
    approach = ResponsiveApproach.command(initial, "bar-regarding", %{"station" => to_string(station)})
    a = TransverseRegarding.read(reference, approach, proposal, "A")
    b = TransverseRegarding.read(reference, approach, proposal, "B")

    residual =
      Enum.zip_with(a["inner"], b["inner"], fn x, y ->
        MaterialRibbon.norm(MaterialRibbon.sub(x, CardRelationings.native_point(y, "B")))
      end)
      |> Enum.max()

    %{
      station: station,
      fold: a["foldDegrees"],
      grip: a["grip"],
      finiteOutlineA: a["inner"],
      finiteOutlineB: b["inner"],
      signedNormal: a["signedNormal"],
      chartInverseResidual: residual
    }
  end

moved = ResponsiveApproach.command(initial, "bar-regarding", %{"station" => "1"})
rejected = ResponsiveApproach.command(moved, "bar-regarding", %{"station" => "6"})
returned = ResponsiveApproach.command(moved, "return", %{})
true = rejected == moved
true = returned == initial
nil = TheatreStanding.current_turn(cards)
nil = cards["piece"]
valve = ClaspedSections.valve()

IO.puts(Jason.encode!(%{
  executable: "6f4f58e541c0603d24b8876c6a07c5875802837a",
  stations: stations,
  testedReturn: returned == initial,
  invalidStationHolds: rejected == moved,
  authoredRevision: proposal["draftDigest"],
  material: cards["piece"],
  acquiredTurn: TheatreStanding.current_turn(cards),
  valve: Map.take(valve, [:references, :lower, :upper, :lead_intersection, :station_section,
    :native_pan, :relieved_pan, :native_margin, :relieved_margin, :flap, :route, :installed_actuation])
}, pretty: true))
