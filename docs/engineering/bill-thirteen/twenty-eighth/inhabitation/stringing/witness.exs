# Run on the exact d4c0654 Gobs checkout with MIX_ENV=test mix run --no-start.
import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  AnchoredProjectioning,
  CardMotor,
  CardRelationings,
  CivicInstrument,
  ClaspedSections,
  Computatorium,
  FurnishingSurface,
  RibbonSection,
  SheetAugmentation,
  TheatreStanding,
  TwoArrows
}

alias PublicSituationMachineTurnZero.Workshop.{RoomRibbon, SnailBody}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, sub: 2, dot: 2, cross: 2, norm: 1, scale: 2, unit: 1]

epsilon = 1.0e-9
back = &CardRelationings.native_point(&1, "B")
view_b = &CardRelationings.point(&1, "B")

a = SheetAugmentation.waistband("A")
b = SheetAugmentation.waistband("B")

connectors =
  Enum.zip_with(a.wedges, b.wedges, fn left, right ->
    lengths =
      Enum.zip_with(left["edges"], right["edges"], fn [p, q], [r, s] ->
        assert norm(sub(p, back.(r))) < epsilon
        assert norm(sub(q, back.(s))) < epsilon
        norm(sub(q, p))
      end)

    assert Enum.max(lengths) - Enum.min(lengths) < epsilon

    %{
      from: left["from"],
      toward: left["toward"],
      historical_office: left["office"],
      lengths: lengths,
      representative: hd(lengths)
    }
  end)

chain = Enum.sum(Enum.map(connectors, & &1.representative))
assert_in_delta chain, 7.803240442, epsilon

command = fn cards, op, data ->
  CardMotor.command(cards, :ft, op, Map.put(data, "holding", "stringing-synthetic"))
end

{:ok, seated} = command.(CardMotor.initial(), "ordinary_aboard", %{})
{:ok, drafted} = command.(seated, "ordinary_text", %{"text" => "G", "turn" => "0"})
{:ok, elected} = command.(drafted, "ordinary_square", %{"index" => 3})
proposal = FurnishingSurface.ordinary_proposal(elected)
road = FurnishingSurface.road_registration(proposal)
token = FurnishingSurface.token(elected, proposal)
{:ok, acquired} = command.(elected, "surface_open", %{"token" => token})
assert {:error, _} = command.(acquired, "surface_open", %{"token" => token})
turn = TheatreStanding.current_turn(acquired)
assert turn["index"] == 1
registered = FurnishingSurface.acquired_road(turn)
assert registered["registration"] == road["registration"]

# Use the same addressed Road with a deliberately elected half-variance presentation.
# This probes a candidate budget, with fixture amounts rather than native TURN debits.
path = Enum.dedup(registered["path"])
total = registered["developed"]
chart = AnchoredProjectioning.lettering_chart(path, 0.5)
[_, local_v, _] = registered["fromFrame"]["basis"]
yt = scale(local_v, -1)
origin = hd(path)
at = fn s -> path |> SnailBody.prefix(s) |> List.last() end
project = fn s -> AnchoredProjectioning.lettering_point(at.(s), s / total, chart) end

issue = fn budget, reserved, issued, next_from, next_toward ->
  cond do
    abs(next_from - issued) > epsilon -> {:error, :stale_or_overlapping_source}
    next_toward <= next_from -> {:error, :reversed_or_empty}
    next_toward > budget - reserved + epsilon -> {:error, :over_budget}
    next_toward > total + epsilon -> {:error, :unavailable_source}
    true -> {:ok, budget - reserved - next_toward}
  end
end

budget = 1.5
held = 0.1
boundaries = [0.0, 0.4, 0.75, 1.0]
assert issue.(budget, held, 0.4, 0.39, 0.75) == {:error, :stale_or_overlapping_source}
assert issue.(budget, held, 0.4, 0.4, 0.4) == {:error, :reversed_or_empty}
assert issue.(budget, held, 1.0, 1.0, 1.41) == {:error, :over_budget}

readings =
  Enum.zip(boundaries, tl(boundaries))
  |> Enum.map(fn {from, toward} ->
    {:ok, available} = issue.(budget, held, from, from, toward)
    p = project.(from)
    q = project.(toward)
    p_b = view_b.(p)
    q_b = view_b.(q)
    assert norm(sub(q, back.(q_b))) < epsilon
    assert norm(sub(p, back.(p_b))) < epsilon
    assert_in_delta toward + held + available, budget, epsilon

    %{
      source_interval: [from, toward],
      developed_issued: toward - from,
      total_issued: toward,
      held: held,
      available: available,
      from_a: p,
      toward_a: q,
      from_b: p_b,
      toward_b: q_b,
      preceding_yt: dot(sub(p, origin), yt),
      resolved_yt: dot(sub(q, origin), yt),
      yt_increment: dot(sub(q, p), yt),
      native_chord: norm(sub(at.(toward), at.(from)))
    }
  end)

[one, two, three] = readings
assert one.toward_a == two.from_a && two.toward_a == three.from_a
assert_in_delta Enum.sum(Enum.map(readings, & &1.developed_issued)), 1.0, epsilon
assert_in_delta three.available, 0.4, epsilon

held_tail = TwoArrows.held(turn)
pin = get_in(turn, ["reciprocalSuccession", "twoArrows", "result", "registeredPinning"])
closure = TwoArrows.closing_read(FurnishingSurface.ordinary_proposal(acquired), held_tail)
assert is_nil(closure["end"])
assert norm(cross(sub(pin, held_tail["origin"]), held_tail["direction"])) < epsilon

# A residual roll probe measures only in an aligned tangent plane. Establishing
# the real appointed target in that frame is a separate Engineering dependency.
cage = RibbonSection.section(registered)
native = cage["native"]
projected = cage["projection"]
[native_t, native_u, _] = native["from"]["basis"]
[projected_t, projected_u, _] = projected["from"]["basis"]

transport = fn t, u, toward ->
  axis = cross(t, toward)

  if norm(axis) > epsilon do
    RoomRibbon.rotate(u, unit(axis), :math.atan2(norm(axis), dot(t, toward)))
  else
    assert dot(t, toward) > 0.0
    u
  end
end

signed = fn t, prior, target ->
  :math.atan2(dot(t, cross(prior, target)), dot(prior, target))
end

installed = transport.(native_t, native_u, projected_t)
elected_delta = signed.(projected_t, installed, projected_u)

angle_cases =
  for degrees <- [0, 90, -90, 180] do
    target = RoomRibbon.rotate(projected_u, projected_t, degrees * :math.pi() / 180)
    delta = signed.(projected_t, projected_u, target)
    rotated = RoomRibbon.rotate(projected_u, projected_t, delta)
    inverse = RoomRibbon.rotate(rotated, projected_t, -delta)
    assert norm(sub(rotated, target)) < epsilon
    assert norm(sub(inverse, projected_u)) < epsilon

    %{
      target_degrees: degrees,
      residual_degrees: delta * 180 / :math.pi(),
      normal: cross(projected_t, rotated),
      inverse_residual: norm(sub(inverse, projected_u))
    }
  end

native_toes = [native["leadingToe"], native["trailingToe"]]
assert Enum.all?(native_toes, fn point -> norm(sub(point, back.(view_b.(point)))) < epsilon end)

# THREE THROUGH THREE. Signed course stations, with an independent OUT witness.
valve = ClaspedSections.valve()

route =
  Jason.decode!(
    File.read!("docs/architecture/inspectioning/one-working-machine/operating-witness.json")
  )["route"]["ribbon"]

stations =
  Enum.map(valve.route.addresses, fn address ->
    index = address |> String.split("/") |> List.last() |> String.to_integer()
    Enum.at(route, index)["point"]
  end)

[from_station, middle_station, last_station] = stations
mixing_steps = [sub(middle_station, from_station), sub(last_station, middle_station)]
assert_in_delta norm(hd(mixing_steps)), 0.27, epsilon
assert_in_delta norm(List.last(mixing_steps)), 0.28, epsilon
station_b = Enum.map(stations, view_b)

Enum.zip(stations, station_b)
|> Enum.each(fn {point, target} -> assert norm(sub(point, back.(target))) < epsilon end)

assert_in_delta dot(sub(last_station, from_station), valve.route.direction), 0.55, epsilon
station_fraction = norm(hd(mixing_steps)) / norm(sub(last_station, from_station))
refute abs(station_fraction - 0.5) < epsilon

cob_datums = Computatorium.ordinary_road_measures(registered).cob
cob_origin = List.last(cob_datums.rise)
illustrative_out = add(cob_origin, scale(Computatorium.axes().out, 3))
assert_in_delta norm(sub(illustrative_out, cob_origin)), 3, epsilon
assert norm(sub(illustrative_out, back.(view_b.(illustrative_out)))) < epsilon
assert is_nil(valve.installed_actuation)

IO.puts(
  Jason.encode!(
    %{
      three_through_three: %{
        stations_a: stations,
        stations_b: station_b,
        source: valve.route.addresses,
        signed_deltas_a: mixing_steps,
        signed_deltas_b: [
          sub(Enum.at(station_b, 1), hd(station_b)),
          sub(List.last(station_b), Enum.at(station_b, 1))
        ],
        station_fraction: station_fraction,
        pan_interval: valve.interval,
        station_24_margin: valve.native_margin,
        crossing: CivicInstrument.source()["cross"]["point"],
        native_cob_datums: cob_datums,
        proposed_out_comparison: %{
          from_a: cob_origin,
          toward_a: illustrative_out,
          from_b: view_b.(cob_origin),
          toward_b: view_b.(illustrative_out),
          extent: 3
        }
      },
      source: "d4c065464fc494e1a7265e148e2301e5892a4ec0",
      at_rest: %{connectors: connectors, sum: chain, difference_to_detached_nine: 9 - chain},
      registered_road:
        Map.take(registered, ~w(registration identity developed chord fraction interval)),
      successive: %{
        appointed_pocketing_allowance: budget,
        fixture_held: held,
        source_yt_axis: yt,
        signed_projection: chart,
        readings: readings
      },
      calibration_comparators:
        Enum.map([0, -0.25, 0.25], &AnchoredProjectioning.calibrationing([0, &1, 0])),
      return: %{
        turn: turn["index"],
        pinning: pin,
        held_tail: held_tail,
        subsequent_closure: closure
      },
      orientation: %{
        native_basis: native["from"]["basis"],
        projected_basis: projected["from"]["basis"],
        native_toes: native_toes,
        presented_toes: [projected["leadingToe"], projected["trailingToe"]],
        interpolated_across_residual_degrees: elected_delta * 180 / :math.pi(),
        controlled_target_cases: angle_cases
      }
    },
    pretty: true
  )
)
