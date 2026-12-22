alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor, CardRelationings, Computatorium, FurnishingSurface,
  ResponsiveApproach, TheatreStanding, TransverseRegarding
}
alias PublicSituationMachineTurnZero.Workshop.RoomRibbon
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [add: 2, sub: 2, norm: 1]

"93b55e5f68ff60c9950417eb110e2a65b72e90a0" = System.cmd("git", ["rev-parse", "HEAD"]) |> elem(0) |> String.trim()
cards = CardMotor.initial()
proposal = FurnishingSurface.ordinary_proposal(cards)
road = FurnishingSurface.road_registration(proposal)
neutral = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
reference = Computatorium.reference()

measure = fn lock, station, chart ->
  pose = %{neutral | curvature_lock: lock, bar_scan: station}
  reading = TransverseRegarding.locked_curve(reference, pose, proposal, chart)
  grip = TransverseRegarding.read(reference, pose, proposal, chart)["grip"]
  {path, entering} =
    if lock == "toward",
      do: {reading.returning, Enum.reverse(proposal["wedgings"])},
      else: {reading.approaching, proposal["wedgings"]}

  source = Enum.map(entering, &CardRelationings.point(&1["center"], chart))
  inverse = Enum.map(path, fn point ->
    rotate = RoomRibbon.rotate(sub(point, reading.held), reading.axis, -reading.degrees * :math.pi() / 180)
    add(reading.held, rotate)
  end)
  error = Enum.zip_with(source, inverse, &norm(sub(&1, &2))) |> Enum.max()
  true = error < 1.0e-12
  true = abs(reading.road.source_length - reading.road.unscrolled - reading.road.re_rolled) < 1.0e-12
  true = norm(sub(hd(path), reading.held)) < 1.0e-12

  %{
    lock: lock, station: station, angle: reading.degrees,
    held: reading.held, axis: reading.axis, grip: grip,
    path: path, inverse: inverse, source: source, inverseResidual: error,
    road: reading.road
  }
end

gap = fn one, other -> Enum.zip_with(one, other, &norm(sub(&1, &2))) |> Enum.max() end
charts = Map.new(["A", "B"], fn chart ->
  push = Enum.map(0..3, &measure.("from", &1, chart))
  pull = Enum.map(0..3, &measure.("toward", -&1, chart))
  wrong = measure.("from", -3, chart)
  wrong_direction = measure.("toward", 3, chart)
  true = gap.(hd(push).path, Enum.reverse(hd(pull).path)) < 1.0e-12
  true = hd(push).road.unscrolled == 0 and hd(pull).road.unscrolled == 0
  true = List.last(push).angle == 27 and List.last(pull).angle == -27

  {chart, %{
    push: push, pull: pull, wrongEnd: wrong, wrongSign: wrong_direction,
    opposedVsReversedPush: gap.(List.last(pull).path, Enum.reverse(List.last(push).path)),
    opposedVsWrongEnd: gap.(List.last(pull).path, Enum.reverse(wrong.path)),
    opposedVsWrongSign: gap.(List.last(pull).path, wrong_direction.path)
  }}
end)

data = %{
  build: "93b55e5f68ff60c9950417eb110e2a65b72e90a0",
  road: Map.take(road, ~w(identity developed chord fromFrame receivingFrame interval)),
  charts: charts,
  materialTurn: TheatreStanding.current_turn(cards),
  mountedGrip: nil, mountedCage: nil, registeredCobContact: nil
}
[output] = System.argv()
File.write!(output, Jason.encode!(data))
