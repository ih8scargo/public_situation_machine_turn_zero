# Run from d4c065464fc494e1a7265e148e2301e5892a4ec0 with MIX_ENV=test mix run --no-start.
alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  CardThreshold,
  ClaspedSections,
  Computatorium,
  FurnishingSurface,
  OriginatingStanding,
  ProjectioningManifold,
  ResponsiveApproach,
  SeatEqualization,
  TheatreStanding,
  TransverseRegarding,
  TwoArrows
}

alias PublicSituationMachineTurnZero.Workshop.GeometryExploration
import ExUnit.Assertions
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [cross: 2, norm: 1, sub: 2]

distance = fn a, b -> norm(sub(a, b)) end
assert_same = fn a, b -> assert distance.(a, b) < 1.0e-9 end

command = fn cards, op, data ->
  CardMotor.command(cards, :ft, op, Map.put(data, "holding", "conjoint-synthetic"))
end

{:ok, seated} = command.(CardMotor.initial(), "ordinary_aboard", %{})
assert SeatEqualization.read(seated)["taken"]
assert TheatreStanding.current_turn(seated) == nil
{:ok, drafted} = command.(seated, "ordinary_text", %{"text" => "C", "turn" => "0"})
{:ok, elected} = command.(drafted, "ordinary_square", %{"index" => 3})
proposal = FurnishingSurface.ordinary_proposal(elected)
ref = Computatorium.reference()
initial = ResponsiveApproach.initial()

fifth =
  for position <- [-TransverseRegarding.limit(), 0, TransverseRegarding.limit()] do
    state = %{initial | bar_scan: position}
    a = TransverseRegarding.read(ref, state, proposal, "A")
    b = TransverseRegarding.read(ref, state, proposal, "B")

    Enum.zip(a["fromFive"], b["fromFive"])
    |> Enum.each(fn {p, q} -> assert_same.(p, CardRelationings.native_point(q, "B")) end)

    assert a["foldDegrees"] == b["foldDegrees"]
    %{scan: position, fold: a["foldDegrees"], a: a["fromFive"], b: b["fromFive"]}
  end

mouth = hd(CardThreshold.source()["paths"]["c-cage"]) |> Enum.take(4)
pointing = OriginatingStanding.read()["pointing"]

cage =
  for face <- ["A", "B"], office <- ["outComparison", "reciprocalComparison"] do
    chart = &CardRelationings.point(&1, face)
    [origin, end_point] = Enum.map(pointing[office], chart)
    hit = ProjectioningManifold.incidence(Enum.map(mouth, chart), origin, sub(end_point, origin))
    assert hit && !hit.inside && abs(hit.parameter) > 1
    assert_in_delta distance.(origin, end_point), 0.5, 1.0e-9
    %{face: face, office: office, origin: origin, end_point: end_point, hit: hit}
  end

road = FurnishingSurface.road_registration(proposal)
step = Computatorium.ordinary_road_measures(road).re_step
[left, middle, right] = step.points
for p <- [left, right], do: assert_in_delta(distance.(p, middle), 0.5, 1.0e-9)
assert_in_delta distance.(left, right), 1, 1.0e-9
step_b = Enum.map(step.points, &CardRelationings.point(&1, "B"))

Enum.zip(step.points, step_b)
|> Enum.each(fn {p, q} -> assert_same.(p, CardRelationings.native_point(q, "B")) end)

token = FurnishingSurface.token(elected, proposal)
{:ok, acquired} = command.(elected, "surface_open", %{"token" => token})
turn = TheatreStanding.current_turn(acquired)
assert turn["index"] == 1
two_arrows = get_in(turn, ["reciprocalSuccession", "twoArrows"])
assert two_arrows["result"]["turn"] == 1
assert_same.(two_arrows["result"]["registeredPinning"], middle)
assert two_arrows["tail"]["consequence"]["receivingEnd"] == nil
held_tail = TwoArrows.held(turn)
assert_in_delta norm(held_tail["direction"]), 1, 1.0e-9
assert held_tail["mountedSource"] == nil

midpoint_to_held_line =
  norm(cross(sub(middle, held_tail["origin"]), held_tail["direction"]))

assert midpoint_to_held_line < 1.0e-9

assert {:error, _} = command.(acquired, "surface_open", %{"token" => token})

prepare = [
  :encounter,
  :local_receipt,
  :appoint_presence,
  :presence,
  :exit,
  :restomp,
  :state_ready,
  :rezip
]

held =
  Enum.reduce(prepare, GeometryExploration.fixture_new(), fn op, fixture ->
    {:ok, next} = GeometryExploration.fixture(fixture, op)
    next
  end)

refute GeometryExploration.eligible?(held)
assert GeometryExploration.fixture(held, :button_encounter) == {:error, :button_not_eligible}
{:ok, ready} = GeometryExploration.fixture(held, :next_furnished)
assert GeometryExploration.eligible?(ready)
{:ok, encounter} = GeometryExploration.fixture(ready, :button_encounter)
assert encounter.index == 0 && encounter.from == "ZERO"

valve = ClaspedSections.valve()
pan = ClaspedSections.seat_pan(valve.references["Station 24"], "A")
assert_in_delta valve.interval, 0.04, 1.0e-9
assert_in_delta valve.native_margin, -0.15, 1.0e-9
refute pan["nativeStation24"]["occupiedPassageAvailable"]

IO.puts(
  Jason.encode!(
    %{
      source: "d4c065464fc494e1a7265e148e2301e5892a4ec0",
      seating: Map.take(SeatEqualization.read(seated), ~w(taken seat sacral turn)),
      acquired: %{
        turn: turn["index"],
        preceding: turn["preceding"],
        consequence: two_arrows["result"],
        tail: held_tail,
        first_comparator_midpoint_to_held_line: midpoint_to_held_line
      },
      reciprocal: %{
        chart: CardRelationings.source()["chart"],
        native_fifth: TheatreStanding.five_reference(),
        fifth: fifth,
        cage: cage
      },
      mixing: %{route: valve.route, pan: pan, native_pan: valve.native_pan},
      halfway_comparator: %{a: step, b: step_b},
      button_fixture: %{
        without_next_eligible: false,
        with_next_eligible: true,
        encounter_turn: encounter.index,
        encounter_from: encounter.from
      }
    },
    pretty: true
  )
)
