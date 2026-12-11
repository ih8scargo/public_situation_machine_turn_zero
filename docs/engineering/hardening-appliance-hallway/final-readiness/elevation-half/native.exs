alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  CardMotor,
  FurnishingSurface,
  HeadTailRegistration,
  SeventhReference
}

alias PublicSituationMachineTurnZero.Workshop.{OpeningSliceProjection, RoomFromHere, RoomToyBox}
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

initial = CardMotor.initial()
seventh = SeventhReference.registered_zero(initial)
true = seventh["A"].zero.qualified and seventh["B"].zero.qualified
body = RoomToyBox.body_bearing()
proposal = FurnishingSurface.ordinary_proposal(initial)
road = FurnishingSurface.road_registration(proposal)
carrier = HeadTailRegistration.read(proposal, road, nil)["carrier"]
[0.12, 0.36] = carrier["widthRegistrations"]
nil = carrier["thickness"]

things =
  for thing <- AtRestScene.read().things, thing.id in ["seat", "table"] do
    ordinal = if thing.id == "seat", do: 1, else: 3

    cards =
      for face <- ["A", "B"], into: %{} do
        view = CardMotor.view(Map.put(initial, "ordinal", ordinal), face)
        path = hd(view.card["paths"])
        target = Enum.find(path, &(&1 != hd(path)))
        true = abs(norm(sub(view.cob.toward, view.cob.upon)) - 0.5) < 1.0e-12

        {face,
         %{
           id: view.card["id"],
           object: view.card["object"],
           bearing_target: target,
           half: view.cob
         }}
      end

    %{
      id: thing.id,
      source: thing.source,
      origin: thing.origin,
      cards: cards
    }
  end

room = RoomFromHere.model(RoomFromHere.new())
sweep = OpeningSliceProjection.measurements(room)
true = sweep.reservation_sweep_intersections == []
true = sweep.resolved_unit_would_hit_compact_insert
true = sweep.acquired_delta == 0

IO.puts(
  Jason.encode!(
    %{body: body, seventh: seventh, eligible: things, r80_sweep: sweep, carrier: carrier},
    pretty: true
  )
)
