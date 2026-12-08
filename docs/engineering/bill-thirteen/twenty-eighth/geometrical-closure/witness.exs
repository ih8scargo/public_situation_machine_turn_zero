# Run against exact b7626d3 with MIX_ENV=test mix run --no-start.
import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  FurnishingSurface,
  TheatreStanding
}

hold = "bill-regional-inspection"

command = fn state, name, args ->
  CardMotor.command(state, :ft, name, Map.put(args, "holding", hold))
end

regard = fn state, args ->
  command.(
    state,
    "ordinary_regarding",
    Map.put(args, "occasion", FurnishingSurface.ordinary_occasion(state))
  )
end

text = fn state, body -> command.(state, "ordinary_text", %{"text" => body, "turn" => "0"}) end

read = fn state ->
  proposal = FurnishingSurface.ordinary_proposal(state)
  FurnishingSurface.ordinary_resolution(proposal, FurnishingSurface.road_registration(proposal))
end

point = %{"action" => "point", "along" => 0, "pivot" => 25, "address" => [0, 0]}

{:ok, seated} = command.(CardMotor.initial(), "ordinary_aboard", %{})
{:ok, one} = regard.(seated, point)
{:ok, authored} = text.(one, "G")
{:ok, bent} = regard.(authored, %{"action" => "interpolate", "index" => 2})
{:ok, returned} = regard.(bent, %{"action" => "interpolate", "index" => 4})
{:ok, two} = regard.(bent, %{point | "along" => 1, "pivot" => 35, "address" => [0.15, 0]})
assert read.(bent)["differentiatedAxle"]
assert read.(returned)["variance"]["coincident"]
refute read.(returned)["differentiatedAxle"]
assert FurnishingSurface.read(returned)["text"] == "G"
refute read.(two)["authoringFrame"]
assert read.(two)["variance"]["coincident"]
assert {:error, _} = regard.(two, %{"action" => "interpolate", "index" => 2})
assert is_nil(TheatreStanding.current_turn(two))

open = fn state ->
  {:ok, four} = command.(state, "ordinary_square", %{"index" => 3})
  proposal = FurnishingSurface.ordinary_proposal(four)
  token = FurnishingSurface.token(four, proposal)
  result = command.(four, "surface_open", %{"token" => token})

  observed =
    case result do
      {:ok, cards} ->
        turn = TheatreStanding.current_turn(cards)
        receipt = turn["reciprocalSuccession"]

        %{
          status: "acquired",
          turn: turn["index"],
          aperture: turn["aperture"],
          material: receipt["material"],
          revision: receipt["revision"],
          text: cards["piece"]["text"]
        }

      {:error, reason} ->
        %{status: "refused", reason: reason}
    end

  %{
    authoring_frame_present: is_map(proposal["authoringFrame"]),
    native_ready: FurnishingSurface.ordinary_ready?(four, proposal),
    pocket: proposal["pocket"],
    acquired: observed
  }
end

{:ok, fresh_two} = text.(two, "GS")
{:ok, resent} = text.(two, "G")
{:ok, whitespace_only} = text.(two, "G ")
old_open = open.(two)
fresh_open = open.(fresh_two)
resent_open = open.(resent)
whitespace_open = open.(whitespace_only)

for result <- [old_open, resent_open, whitespace_open] do
  assert result.authoring_frame_present == false
  assert result.native_ready == false
  assert result.acquired.status == "refused"
end

assert %{authoring_frame_present: true, acquired: %{status: "acquired", text: "GS"}} =
         fresh_open

alias PublicSituationMachineTurnZero.Architecture.{
  CageCensus,
  CardRelationings,
  CardThreshold,
  Computatorium,
  EmbodiedRegarding,
  HarborMouthing,
  ProjectioningManifold,
  ResponsiveApproach,
  TransverseRegarding,
  TraversalingPurchase,
  VolumetricStanding
}

alias PublicSituationMachineTurnZero.Workshop.{ComingAboardAppliance, SnailBody}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

near = fn p, q -> assert norm(sub(p, q)) < 1.0e-9 end
b = &CardRelationings.point(&1, "B")
a = &CardRelationings.native_point(&1, "B")
vector_b = fn v -> sub(b.(v), b.([0, 0, 0])) end

sign = fn p ->
  near.(a.(b.(p)), p)
  %{a: p, b: b.(p)}
end

# Independent consumer inputs, checked against the native signed read.
ref = Computatorium.reference()
body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
proposed = FurnishingSurface.ordinary_proposal(one)
optics = proposed["opticalPurchase"]

swept =
  for station <- [-5, 0, 5] do
    posture = %{ResponsiveApproach.initial() | bar_scan: station}
    band = TransverseRegarding.waistband(ref, posture, proposed)
    first_view = TransverseRegarding.prospective_incidence(band, posture, proposed, body, "A")
    reciprocal = TransverseRegarding.prospective_incidence(band, posture, proposed, body, "B")
    assert reciprocal["foldDegrees"] == -first_view["foldDegrees"]
    assert is_nil(first_view["seatedCeiling"])
    assert is_nil(first_view["netting"]["evaluatedTerm"])
    assert is_nil(first_view["netting"]["mountedReceiver"])

    assert_in_delta dot(first_view["tamping"]["reading"], first_view["tamping"]["transverse"]),
                    0,
                    1.0e-9

    for {pa, pb} <- Enum.zip(first_view["planes"], reciprocal["planes"]) do
      Enum.zip(pa["corners"], pb["corners"]) |> Enum.each(fn {x, y} -> near.(a.(y), x) end)

      for {key, source} <- [{"eye", optics["eye"]}, {"projection", optics["projection"]}] do
        hit =
          ProjectioningManifold.incidence(pa["corners"], source["origin"], source["direction"])

        actual = pa["rays"][key]

        if hit do
          assert actual["illuminated"] == (hit.inside && hit.parameter > 1.0e-9)
          near.(a.(pb["rays"][key]["point"]), actual["point"])
        else
          assert is_nil(actual)
        end
      end
    end

    %{station: station, grip: band.grip, a: first_view, b: reciprocal}
  end

all_faces = CageCensus.inventory() |> Enum.flat_map(& &1["faces"])
groups = Enum.group_by(all_faces, & &1["interface"])
pairs = Enum.filter(groups, fn {_, faces} -> length(faces) == 2 end)
boundary = Enum.filter(groups, fn {_, faces} -> length(faces) == 1 end)
assert length(all_faces) == 3072 && length(pairs) == 1344 && length(boundary) == 384
assert Enum.all?(all_faces, &(is_nil(&1["office"]) && is_nil(&1["stitch"])))

read_pair = fn {id, [left, right]} ->
  assert left["opposite"] == right["id"] && right["opposite"] == left["id"]
  near.(left["origin"], right["origin"])
  near.(List.last(left["basis"]), scale(List.last(right["basis"]), -1))
  query = [0.25, -0.125, 0]
  p = CardThreshold.resolve(query, left["origin"], left["basis"])
  local = CardThreshold.chart(p, right["origin"], right["basis"])
  near.(local, [0.25, 0.125, 0])
  near.(CardThreshold.resolve(local, right["origin"], right["basis"]), p)
  assert MapSet.new(left["corners"]) == MapSet.new(right["corners"])
  %{interface: id, from: left["id"], toward: right["id"], point: sign.(p), local: [query, local]}
end

transport = pairs |> Enum.sort_by(&elem(&1, 0)) |> Enum.map(read_pair)

# Conditional neutral screen aperture only. These edges provide a comparison,
# and the source does not identify them as the constitutional THERE bounds.
seat = TraversalingPurchase.medium()["seat"]
[p, q, r, s] = FurnishingSurface.geometry(0).upper
edge_left = [p, s]
edge_right = [q, r]
projected_center = [3, 1.10, -1]
vector_from_eye = fn x -> sub([x, 1.63, -1], body["eye"]["origin"]) end
l = vector_from_eye.(1)
r_dir = vector_from_eye.(5)
angle = :math.acos(dot(unit(l), unit(r_dir))) * 180 / :math.pi()
assert_in_delta angle, 90, 1.0e-9
front = sign.([3, 5.10, -1])

atlas_file = "docs/architecture/inspectioning/machine-atlas/third/measurements.json"
atlas = atlas_file |> File.read!() |> Jason.decode!()
wheel = atlas["assembly"]["wheel"]
wheel_axis = atlas["assembly"]["wheelTrialAxis"]
volumes = VolumetricStanding.registration()
[axle_base, axle_top] = volumes["axial"]["stock"]
axle_axis = unit(sub(axle_top, axle_base))
shaft_normal = unit(cross(wheel_axis, axle_axis))
shaft_gap = abs(dot(sub(wheel, axle_base), shaft_normal))
assert abs(dot(wheel_axis, axle_axis)) < 1.0e-9
assert_in_delta shaft_gap, 0, 1.0e-9
[_, y, _] = wheel
meeting = [hd(wheel), y, List.last(axle_base)]
assert_in_delta norm(cross(sub(meeting, axle_base), axle_axis)), 0, 1.0e-9
assert dot(sub(meeting, wheel), wheel_axis) < 0
{mouth_src, _, mouth} = HarborMouthing.inlet_mark()

legacy = ComingAboardAppliance.new()

config = fn count, extent ->
  ComingAboardAppliance.operate(legacy, "configure", %{
    "config" => %{"bugs" => to_string(count), "restep" => to_string(extent)}
  })
end

grid =
  for lamp <- [3, 6, 12], extent <- [4, 6, 8] do
    # Probe the legacy two fields using the proposed values directly. The old
    # handler's first input names voluntary count and rejects this convention.
    attempted = config.(lamp, extent)
    assert attempted != legacy == (lamp == 3 and extent == 6)

    %{
      reference_stationing: lamp,
      contraption_extent: extent,
      legacy_projection: if(attempted == legacy, do: "unchanged", else: "voluntary THREE only"),
      occupied: nil
    }
  end

assert config.(1, 12).restep == 12
assert config.(1, 4) == legacy && config.(1, 8) == legacy

helix = SnailBody.reference_arc()
assert length(helix.samples) == 145
first = hd(helix.samples)
last = List.last(helix.samples)
foot_phase_sample = Enum.at(helix.samples, 12)
framing_phase_sample = Enum.at(helix.samples, 24)
assert_in_delta foot_phase_sample.address, helix.length / 12, 1.0e-9

IO.puts(
  Jason.encode!(
    %{
      native: "b7626d36a3605f56e293aa49ecbb50a5939eebc4",
      custody: %{
        old: old_open,
        resent: resent_open,
        whitespace: whitespace_open,
        fresh: fresh_open,
        zero_delta: read.(returned)["variance"]["deltaA"],
        zero_preserved_text: FurnishingSurface.read(returned)["text"]
      },
      responsive: swept,
      cage: %{
        census: CageCensus.summary(),
        verified_pairs: length(transport),
        representative: hd(transport)
      },
      enclosure: %{
        seat: sign.(seat),
        prepared_screen: sign.(projected_center),
        upright_lower: FurnishingSurface.geometry(0).lower,
        upright_upper: [p, q, r, s],
        proposed_forward_ceiling_reference: front,
        rear: nil,
        comparison_front_edges: [edge_left, edge_right],
        eye_section_angle_degrees: angle,
        bound_sources: nil
      },
      connectioning: %{
        hub: sign.(wheel),
        trial_axis_a: wheel_axis,
        trial_axis_b: vector_b.(wheel_axis),
        axle: [sign.(axle_base), sign.(axle_top)],
        infinite_line_gap: shaft_gap,
        comparison_meeting: sign.(meeting),
        wheel_signed_parameter: dot(sub(meeting, wheel), wheel_axis),
        mounted: nil,
        mouth: sign.(mouth),
        mouth_source: mouth_src,
        bowl_reference: volumes["axial"]
      },
      choices: %{
        legacy: %{voluntary: legacy.bugs, restep_field: legacy.restep, lamp_reference: nil},
        candidate_grid: grid
      },
      helix: %{
        first: first,
        last: last,
        sample_12: foot_phase_sample,
        sample_24: framing_phase_sample,
        sample_count: length(helix.samples),
        length: helix.length
      }
    },
    pretty: true
  )
)
