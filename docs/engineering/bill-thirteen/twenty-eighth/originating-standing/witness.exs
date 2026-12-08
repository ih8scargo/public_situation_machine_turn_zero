# Run at eb79639e61619a95a1b619cf81fec75508832ec7 with MIX_ENV=test mix run --no-start.
alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CivicInstrument,
  Computatorium,
  EmbodiedRegarding,
  FurnishingSurface,
  InauguralComingAboard,
  ProjectioningManifold,
  ResponsiveApproach,
  TheatreStanding
}

import ExUnit.Assertions

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [cross: 2, dot: 2, norm: 1, sub: 2, unit: 1]

[door | _] = doors = ResponsiveApproach.source()["doors"]
assert length(doors) == 8
assert door["id"] == InauguralComingAboard.prepared()
assert InauguralComingAboard.pockets(Enum.at(doors, 1)["id"]) == []
[pocket | _] = InauguralComingAboard.pockets(door["id"])

frame = FurnishingSurface.geometry(0)
[c0, c1, _, c3] = frame.upper
[b0, b1, _, b3] = frame.lower
u = sub(c1, c0)
v = sub(c3, c0)
normal = unit(cross(u, v))
assert_in_delta norm(u), 4, 1.0e-9
assert_in_delta norm(v), 4, 1.0e-9
assert_in_delta dot(unit(u), unit(v)), 0, 1.0e-9
assert_in_delta dot(normal, sub(b0, c0)), 0, 1.0e-9
assert_in_delta norm(sub(b1, b0)), 4, 1.0e-9
assert_in_delta norm(sub(b3, b0)), 4, 1.0e-9

body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
pivoted = EmbodiedRegarding.read(18, "monitorPlane", nil, "A")
assert body["sacral"] == pivoted["sacral"]
assert body["eye"]["origin"] != pivoted["eye"]["origin"]

cards = CardMotor.initial()
{:ok, seated, _, _} = InauguralComingAboard.seat(cards)
{:ok, within, _, _} = InauguralComingAboard.within(seated)
{:ok, roomed, _, _} = InauguralComingAboard.elect_rooming(within, %{"door" => door["id"]})

{:ok, lock} =
  InauguralComingAboard.prospect(door["id"], pocket["key"], [0, 0], ResponsiveApproach.initial())

{:ok, confirmed, _, _} = InauguralComingAboard.confirm(roomed, lock)
assert TheatreStanding.current_turn(confirmed) == nil
assert is_nil(FurnishingSurface.ordinary_proposal(confirmed)["draftDigest"])
assert InauguralComingAboard.downward?([300, 100], [300, 150])
refute InauguralComingAboard.downward?([300, 100], [360, 150])

[door_a, door_b, _, door_d | _] = door["points"]

IO.puts(
  Jason.encode!(
    %{
      "body" => Map.take(body, ~w(seat sacral hips eye axis)),
      "pivot18Eye" => pivoted["eye"],
      "measures" => Computatorium.measures(),
      "worldEight" => Computatorium.native_world()["eight"],
      "here" => ProjectioningManifold.reliable()["here"]["center"],
      "cross" => CivicInstrument.source()["cross"]["point"],
      "pairedSquares" => %{"upper" => frame.upper, "lower" => frame.lower, "normal" => normal},
      "preparedDoor" => Map.take(door, ~w(id threshold bearing source points)),
      "doorChartAdjacentEdgeLengths" => [norm(sub(door_b, door_a)), norm(sub(door_d, door_a))],
      "inauguralPocket" => Map.take(pocket, ~w(key footprint center)),
      "ninth" => Computatorium.ninth_join(),
      "table" => TheatreStanding.referent("table"),
      "confirmedWithoutAcquisition" => TheatreStanding.current_turn(confirmed) == nil
    },
    pretty: true
  )
)
