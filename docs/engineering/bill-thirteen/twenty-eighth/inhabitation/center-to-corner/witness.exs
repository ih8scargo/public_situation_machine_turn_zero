# Run on exact d4c0654 with MIX_ENV=test mix run --no-start.
import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  CardThreshold,
  CivicInstrument,
  Computatorium,
  FurnishingSurface,
  OriginatingStanding,
  ProjectioningManifold,
  ResponsiveApproach,
  RibbonSection,
  TheatreStanding,
  TwoArrows,
  UpstandingRegarding
}

alias PublicSituationMachineTurnZero.Workshop.{RoomRibbon, SnailBody}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, sub: 2, scale: 2, cross: 2, dot: 2, norm: 1, unit: 1]

epsilon = 1.0e-9
chart_b = &CardRelationings.point(&1, "B")
inverse_b = &CardRelationings.native_point(&1, "B")
crossing = CivicInstrument.source()["cross"]["point"]
originating = OriginatingStanding.read()
eye = get_in(originating, ["charts", "A", "landmarks", "seatedEye"])
head = RibbonSection.head(crossing, eye)
mouth = Enum.take(head["opening"], 4)
center = head["openingCenter"]
assert norm(sub(center, head["toe"])) < epsilon
assert norm(sub(center, crossing)) > epsilon

# The existing Paper chart does not draw this mouth. Apply its exact projection
# to the four points as a comparison, with the Canvas center suppressed.
paper = fn point ->
  [x, y, z] = sub(chart_b.(point), chart_b.(crossing))
  [35 * (x + 0.42 * z), -35 * (y + 0.54 * z) + 32]
end

[center_x, center_y] = paper.(center)
[a, b, _, d] = mouth
u = unit(sub(b, a))
v = unit(sub(d, a))
basis = [u, v, cross(u, v)]

corners =
  Enum.with_index(mouth, fn point, index ->
    reciprocal = chart_b.(point)
    assert norm(sub(point, inverse_b.(reciprocal))) < epsilon
    [x, y] = paper.(point)

    %{
      index: index,
      a: point,
      b: reciprocal,
      uv_depth: CardThreshold.chart(point, a, basis),
      paper: [x, y],
      paper_lower_right: x > center_x && y > center_y
    }
  end)

[candidate] = Enum.filter(corners, & &1.paper_lower_right)
assert candidate.index == 1

# In an upright mouth-local correspondence, orient the lower source edge
# toward positive B-X. This alternative identifies the neighboring corner.
upright = Enum.max_by(Enum.take(corners, 2), &hd(&1.b))
assert upright.index == 0
assert norm(sub(candidate.a, upright.a)) > 0.29

misses =
  for face <- ["A", "B"], office <- ["outComparison", "reciprocalComparison"] do
    signed = &CardRelationings.point(&1, face)
    [from, toward] = originating["pointing"][office]

    hit =
      ProjectioningManifold.incidence(
        Enum.map(mouth, signed),
        signed.(from),
        sub(signed.(toward), signed.(from))
      )

    assert hit && !hit.inside && abs(hit.parameter) > 1
    %{face: face, office: office, hit: hit}
  end

# Compare the same guarded synthetic acquisition used in the preceding report.
command = fn cards, op, data ->
  CardMotor.command(cards, :ft, op, Map.put(data, "holding", "stringing-synthetic"))
end

{:ok, seated} = command.(CardMotor.initial(), "ordinary_aboard", %{})
{:ok, drafted} = command.(seated, "ordinary_text", %{"text" => "G", "turn" => "0"})
{:ok, elected} = command.(drafted, "ordinary_square", %{"index" => 3})
proposal = FurnishingSurface.ordinary_proposal(elected)
token = FurnishingSurface.token(elected, proposal)
{:ok, acquired} = command.(elected, "surface_open", %{"token" => token})
turn = TheatreStanding.current_turn(acquired)
road = FurnishingSurface.acquired_road(turn)
held = TwoArrows.held(turn)
closure = TwoArrows.closing_read(FurnishingSurface.ordinary_proposal(acquired), held)
assert is_nil(closure["end"]) && is_nil(closure["comparativeEnd"])
assert closure["comparison"]["A"]["refusal"] == closure["comparison"]["B"]["refusal"]
closing = closure["line"]
line_vector = sub(closing["toward"], closing["from"])
line_mid = add(closing["from"], scale(line_vector, 0.5))
assert norm(cross(sub(line_mid, held["origin"]), held["direction"])) < epsilon
[issued_from, issued_toward] = road["interval"]
issued_mid_address = (issued_from + issued_toward) * 0.5
issued_mid = road["path"] |> Enum.dedup() |> SnailBody.prefix(issued_mid_address) |> List.last()
issued_mid_to_line = norm(cross(sub(issued_mid, held["origin"]), held["direction"]))
assert issued_mid_to_line > epsilon

# Check ordinary PIVOT/Pocketing election while retaining the acquired receipt.
point = %{
  "occasion" => FurnishingSurface.ordinary_occasion(acquired),
  "action" => "point",
  "along" => 1,
  "pivot" => 30,
  "address" => [0, 0]
}

{:ok, pivoted} = FurnishingSurface.ordinary_regarding(acquired, point)
assert TheatreStanding.current_turn(pivoted) == turn
next = FurnishingSurface.ordinary_proposal(pivoted)
refute next["pocket"] == proposal["pocket"]

assert {:error, _} =
         FurnishingSurface.ordinary_regarding(pivoted, %{point | "occasion" => "stale"})

# Native analytic helix, normalized to a complete revolution in the same chart.
helix_speed = :math.sqrt((0.85 * 3 * :math.pi()) ** 2 + 1.5 ** 2)
start = 0.0
finish = 1.0 / 12
orbit = 2.0 / 3
assert_in_delta helix_speed * finish, helix_speed * orbit / 8, epsilon
assert_in_delta finish * 3 * :math.pi(), :math.pi() / 4, epsilon

# Detached non-uniform control r(theta)=1+theta/pi, with a signed +Y angular
# axis in its own analytic chart. Primitive integrates sqrt(r^2 + (dr/dtheta)^2).
k = 1 / :math.pi()

primitive = fn theta ->
  r = 1 + k * theta
  (r * :math.sqrt(r * r + k * k) + k * k * :math.asinh(r / k)) / (2 * k)
end

spiral_interval = primitive.(:math.pi() / 4) - primitive.(0)
spiral_orbit = primitive.(2 * :math.pi()) - primitive.(0)
refute abs(spiral_interval - spiral_orbit / 8) < epsilon
framing = Computatorium.ordinary_road_measures(road).opening
assert framing.degrees == 90

# Use the exact currently connected Gauge producer and both signed views.
gauge_source = UpstandingRegarding.source(acquired, ResponsiveApproach.initial())
initial = UpstandingRegarding.initial()

gripped =
  UpstandingRegarding.apply(gauge_source, initial, "grip", %{"token" => gauge_source["token"]})

elected_gauge = UpstandingRegarding.apply(gauge_source, gripped, "elect", %{"wedging" => "SEVEN"})
preview = UpstandingRegarding.read(gauge_source, elected_gauge)["gauge"]
entered = preview["available"] / 2

b_gauge =
  UpstandingRegarding.apply(gauge_source, elected_gauge, "gauge", %{
    "extent" => Float.to_string(entered)
  })

refute b_gauge.refusal
b_read = UpstandingRegarding.read(gauge_source, b_gauge)["gauge"]
a_gauge = UpstandingRegarding.apply(gauge_source, b_gauge, "face", %{"face" => "A"})
a_read = UpstandingRegarding.read(gauge_source, a_gauge)["gauge"]

Enum.zip(a_read["enVizionizing"], b_read["enVizionizing"])
|> Enum.each(fn {a_point, b_point} ->
  assert norm(sub(a_point, inverse_b.(b_point))) < epsilon
end)

assert UpstandingRegarding.apply(gauge_source, a_gauge, "gauge", %{"extent" => "-1"}).refusal
assert UpstandingRegarding.apply(gauge_source, a_gauge, "gauge", %{"extent" => "3"}).refusal
assert UpstandingRegarding.apply(gauge_source, a_gauge, "return", %{}).active == nil
assert TheatreStanding.current_turn(acquired) == turn

# Read both directed historical alternatives, and transport the same archived
# asymmetric G through each sample. This is an orientation witness, not a Horn receipt.
root = "docs/architecture/inspectioning/one-working-machine/"
archive = Jason.decode!(File.read!(root <> "return-interval.json"))
composition = Jason.decode!(File.read!(root <> "composition.json"))
marked = Enum.find(composition["things"], &(&1["id"] == "letter-g"))

local_mark =
  Enum.map(hd(marked["paths"]), fn point ->
    CardThreshold.chart(point, marked["frame"]["origin"], marked["frame"]["axes"])
  end)

histories =
  Enum.map(archive["candidates"], fn candidate ->
    samples =
      for index <- [0, 4, 8] do
        sample = Enum.at(candidate["frames"], index)
        tangent = sample["tangent"]
        across = sample["across"]
        normal = cross(tangent, across)
        origin = sample["point"]
        mark = Enum.map(local_mark, &CardThreshold.resolve(&1, origin, [tangent, across, normal]))
        restored = RoomRibbon.rotate(across, tangent, -sample["roll"])
        assert norm(sub(restored, sample["base"])) < epsilon

        %{
          purchase: sample["purchase"],
          roll_degrees: sample["roll"] * 180 / :math.pi(),
          origin: origin,
          tangent: tangent,
          across: across,
          normal: normal,
          marker_first: hd(mark),
          marker_first_b: chart_b.(hd(mark)),
          inverse_residual: norm(sub(hd(mark), inverse_b.(chart_b.(hd(mark)))))
        }
      end

    %{hand: candidate["hand"], samples: samples}
  end)

[positive, negative] = histories
assert norm(sub(List.last(positive.samples).across, List.last(negative.samples).across)) < epsilon

marker_separation =
  norm(sub(Enum.at(positive.samples, 1).marker_first, Enum.at(negative.samples, 1).marker_first))

assert marker_separation > epsilon

IO.puts(
  Jason.encode!(
    %{
      baseline: "d4c065464fc494e1a7265e148e2301e5892a4ec0",
      cage: %{
        source: head["cageSource"],
        center_a: center,
        center_b: chart_b.(center),
        crossing_a: crossing,
        crossing_b: chart_b.(crossing),
        center_to_crossing: norm(sub(center, crossing)),
        head_toe_offset: head["toeOffset"],
        corners: corners,
        candidate: candidate,
        upright: upright,
        signed_center_to_corner: sub(candidate.a, center),
        signed_crossing_to_corner: sub(candidate.a, crossing),
        cross_to_corner_yt_in_prior_comparison: dot(sub(candidate.a, crossing), [0, 0, 1]),
        cross_to_corner_out: dot(sub(candidate.a, crossing), Computatorium.axes().out),
        misses: misses
      },
      succession: %{
        turn: turn["index"],
        held: held,
        after_pivot_turn: TheatreStanding.current_turn(pivoted)["index"],
        first_pocket: proposal["pocket"],
        elected_pocket: next["pocket"],
        prospective_head: TwoArrows.head(next, turn),
        collinear_closure: closure,
        closing_straight_extent: norm(line_vector),
        closing_comparator_midpoint_a: line_mid,
        closing_comparator_midpoint_b: chart_b.(line_mid),
        current_road_interval: road["interval"],
        current_road_issued_mid_address: issued_mid_address,
        current_road_issued_mid_a: issued_mid,
        current_road_issued_mid_to_closing_line: issued_mid_to_line
      },
      angular: %{
        native_road: Map.take(road, ~w(identity registration developed chord interval fraction)),
        helix: %{
          parameters: [start, finish],
          points: [SnailBody.arc_point(start), SnailBody.arc_point(finish)],
          angle: 45,
          developed: helix_speed * finish,
          orbit: helix_speed * orbit,
          archive_course: helix_speed
        },
        non_uniform: %{
          parameters: [0, :math.pi() / 4],
          developed: spiral_interval,
          full: spiral_orbit,
          incorrect_fraction: spiral_orbit / 8
        },
        framing: framing
      },
      oag: %{
        reference: gauge_source["identity"],
        entered: entered,
        available: preview["available"],
        a: a_read,
        b: b_read,
        unchanged_turn: turn["index"]
      },
      twist: %{
        source: archive["source"],
        appointment: archive["twist"],
        alternatives: histories,
        interior_marker_separation: marker_separation,
        endpoints_orientation_difference:
          norm(sub(List.last(positive.samples).across, List.last(negative.samples).across))
      }
    },
    pretty: true
  )
)
