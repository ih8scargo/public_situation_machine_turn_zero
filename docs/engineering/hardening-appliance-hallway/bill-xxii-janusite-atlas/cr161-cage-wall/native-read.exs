# Pure native geometry and isolated Card state. Does not start the Repo or a live writer.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestClosure,
  AtRestRestep,
  CardMotor,
  CardRelationings,
  CardThreshold,
  CivicInstrument,
  EmbodiedRegarding,
  FurnishingSurface,
  HeadTailRegistration,
  InscriptionResolution,
  NinthPerch,
  OperativeStringing,
  ProjectioningManifold,
  ReciprocalOptics,
  ResponsiveApproach,
  TheatreStanding,
  TransverseCircuit
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2]

{ref, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(ref)
true = build == "edab6bbe7c0249dbfe8ddeff48ec433657b7b58a"
signed = &CardRelationings.point(&1, "B")
vector = fn [x, y, z] -> [x, z, -y] end
inverted = &CardRelationings.native_point(&1, "B")

length_of = fn p ->
  p
  |> Enum.chunk_every(2, 1, :discard)
  |> Enum.map(fn [a, b] -> norm(sub(a, b)) end)
  |> Enum.sum()
end

mid = fn points -> scale(Enum.reduce(points, &add/2), 1 / length(points)) end

# Independent authored occurrences in disposable maps, including a 27-grapheme control.
initial = CardMotor.initial()

cmd = fn cards, op, args, holding ->
  {:ok, next} = CardMotor.command(cards, :ft, op, Map.put(args, "holding", holding))
  next
end

fixtures =
  for {label, holding, chart, pivot, text} <- [
        {"owner A", "cr161-cage-synthetic-a", "A", 0, "THE PUBLIC SITUATIONMACHINE"},
        {"owner B", "cr161-cage-synthetic-b", "B", 12, "THE PUBLICSITUATION MACHINE"}
      ],
      into: %{} do
    ready =
      initial
      |> cmd.("ordinary_aboard", %{}, holding)
      |> cmd.("ordinary_text", %{"text" => text, "turn" => "0"}, holding)
      |> cmd.("ordinary_square", %{"index" => 3}, holding)

    presented =
      cmd.(
        ready,
        "ordinary_regarding",
        %{
          "action" => "point",
          "along" => 0,
          "pivot" => pivot,
          "address" => [0, 0],
          "occasion" => FurnishingSurface.ordinary_occasion(ready)
        },
        holding
      )

    returned =
      cmd.(
        presented,
        "ordinary_regarding",
        %{"action" => "return", "occasion" => FurnishingSurface.ordinary_occasion(presented)},
        holding
      )

    true = TheatreStanding.current_turn(returned) == nil and ready["piece"] == returned["piece"]
    plan = FurnishingSurface.ordinary_proposal(returned)
    true = plan["draftDigest"] == FurnishingSurface.ordinary_proposal(ready)["draftDigest"]
    road = FurnishingSurface.road_registration(plan)

    next =
      cmd.(
        returned,
        "surface_open",
        %{"token" => FurnishingSurface.token(returned, plan)},
        holding
      )

    first = TheatreStanding.current_turn(next)
    true = first["index"] == 1
    first_receipt = first["reciprocalSuccession"]
    true = first_receipt["authoredMarks"]["count"] == 27

    staged =
      next |> cmd.("ordinary_text", %{"text" => text <> " · successor", "turn" => "1"}, holding)

    staged = cmd.(staged, "ordinary_square", %{"index" => 3}, holding)
    successor_plan = FurnishingSurface.ordinary_proposal(staged)

    later =
      cmd.(
        staged,
        "surface_open",
        %{"token" => FurnishingSurface.token(staged, successor_plan)},
        holding
      )

    second = TheatreStanding.current_turn(later)
    true = second["index"] == 2
    second_receipt = second["reciprocalSuccession"]
    true = second_receipt["predecessor"]["material"] == first_receipt["material"]
    road_first = FurnishingSurface.acquired_road(first)
    road_second = FurnishingSurface.acquired_road(second)
    custody = OperativeStringing.budget(first_receipt["stringingCustody"], road_first, :filed)

    true =
      custody == OperativeStringing.budget(first_receipt["stringingCustody"], road_first, :filed)

    {label,
     %{
       chart: chart,
       preview_pivot: pivot,
       returned_turn: 0,
       pocket: plan["pocket"],
       address: plan["address"],
       prepared: %{
         term: plan["draftDigest"],
         source: FurnishingSurface.read(ready)["draftSource"],
         road: Map.take(road, ~w(registration receivingAddress interval developed chord)),
         directions: HeadTailRegistration.read(plan, road, nil)
       },
       first: %{
         turn: 1,
         opening: first["succession"]["tunnel"],
         receipt: first_receipt,
         road: road_first,
         budget: custody
       },
       successor: %{
         turn: 2,
         opening: second["succession"]["tunnel"],
         receipt: Map.take(second_receipt, ~w(predecessor revision authoredMarks headTail)),
         road:
           Map.take(road_second, ~w(registration receivingAddress interval developed chord path))
       }
     }}
  end

# Ordered native Letter domains and their physically unmounted section frames.
native_cages = InscriptionResolution.curved_cages()
true = length(native_cages) == 25

cages =
  for c <- native_cages do
    n = c["native"]
    [first, second | _] = hd(n["faces"])
    from = n["from"]["origin"]
    toward = n["toward"]["origin"]
    [left, right] = n["ribbon"]
    width = Enum.zip_with(left, right, &norm(sub(&1, &2)))

    c
    |> Map.take(~w(id index letter word source interval allocation))
    |> Map.merge(%{
      "native_from" => n["from"],
      "native_toward" => n["toward"],
      "native_leading_toe" => n["leadingToe"],
      "native_trailing_toe" => n["trailingToe"],
      "native_end_rims" => Enum.take(n["faces"], 2),
      "longitudinal_length" => length_of.(n["centerline"]),
      "end_to_end" => norm(sub(toward, from)),
      "eventual_cubical_section_edge" => norm(sub(first, second)),
      "width_interval" => [Enum.min(width), Enum.max(width)],
      "letter_frame_mounted_to_body" => nil
    })
  end

n18 = Enum.at(cages, 17)
m19 = Enum.at(cages, 18)
boundary = n18["native_toward"]["origin"]
true = norm(sub(boundary, m19["native_from"]["origin"])) < 1.0e-12

# Distinct appointed Longhouse Near, literal Near and NINTH clearance faces.
perch = NinthPerch.read()
[near, far] = perch.aperture
wall = TransverseCircuit.longhouse_wall().face
w = wall["center"]
[_wu, wv, wn] = wall["basis"]
two = CivicInstrument.source()["cross"]["paths"] |> hd() |> Enum.take(4)
body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
eye = body["eye"]
light = body["light"]
adapt = fn key, ray -> %{source: key, origin: ray["origin"], direction: ray["direction"]} end

stock_faces =
  ProjectioningManifold.aperture_widths(adapt.("Eye", eye), adapt.("Light", light), "A").faces

literal = stock_faces.near.corners
seam = ProjectioningManifold.reliable()["seam"]
literal_center = mid.(literal)
h = CardThreshold.source()["slate"]["center"]
monitor = mid.(seam)

# Cut both supporting planes and clip the intersection to their ordered finite faces.
window_at_z = fn [a | _] = corners ->
  [_, _, z] = a
  t = (z - Enum.at(w, 2)) / Enum.at(wv, 2)

  if abs(t) <= wall["extent"] / 2 + 1.0e-12 do
    center = add(w, scale(wv, t))
    coord = Enum.at(center, 1)
    y = Enum.map(corners, &Enum.at(&1, 1))
    x = Enum.map(corners, &hd/1)
    low = max(Enum.min(x), hd(w) - 0.45)
    high = min(Enum.max(x), hd(w) + 0.45)
    y_margin = min(coord - Enum.min(y), Enum.max(y) - coord)

    %{
      supporting_line_y: coord,
      signed_y_margin: y_margin,
      x_interval: [low, high],
      finite_common:
        if(y_margin >= -1.0e-12 and high >= low, do: [[low, coord, z], [high, coord, z]])
    }
  end
end

hit = fn corners, origin, direction ->
  ProjectioningManifold.incidence(corners, origin, direction)
end

signed_faces = %{
  "Civic TWO" => two,
  "Longhouse Wall" => wall["corners"],
  "literal Near" => literal,
  "NINTH front" => near,
  "NINTH rear" => far,
  "reliable Monitor" => ProjectioningManifold.reliable()["monitor"]["corners"]
}

inspect_rays = fn chart, pivot ->
  docs = EmbodiedRegarding.read(pivot, "monitorPlane", nil, "A")
  e = docs["eye"]
  l = docs["light"]
  chart_point = if chart == "B", do: signed, else: &Function.identity/1
  chart_dir = if chart == "B", do: vector, else: &Function.identity/1

  rays =
    Map.new(%{"Eye" => e, "Light" => l}, fn {name, ray} ->
      a = Map.new(signed_faces, fn {k, f} -> {k, hit.(f, ray["origin"], ray["direction"])} end)

      b =
        Map.new(signed_faces, fn {k, f} ->
          {k,
           hit.(
             Enum.map(f, chart_point),
             chart_point.(ray["origin"]),
             chart_dir.(ray["direction"])
           )}
        end)

      origin = ray["origin"]
      direction = ray["direction"]
      true = norm(sub(inverted.(signed.(origin)), origin)) < 1.0e-12
      wall_hit = a["Longhouse Wall"]
      %{"point" => p} = %{"point" => wall_hit.point}
      reflect = sub(direction, scale(wn, 2 * dot(direction, wn)))
      closure = hit.(two, p, reflect)
      returned = hit.(two, e["origin"], e["direction"])

      voluntary_return = %{
        from: chart_point.(returned.point),
        toward: chart_point.(e["origin"]),
        direction: chart_dir.(scale(e["direction"], -1)),
        exact_endpoint_inverse: 0,
        transport_bound_to_actual_optics: nil
      }

      {name,
       %{
         origin: chart_point.(origin),
         bearing: chart_dir.(direction),
         native_hits: a,
         signed_hits: b,
         hypothetical_wall_reflection: %{
           wall_hit: wall_hit,
           signed_bearing: chart_dir.(reflect),
           closure_to_two: closure,
           accepted:
             ((wall_hit.inside and wall_hit.parameter > 0 and closure) &&
                closure.inside) and closure.parameter > 0
         },
         viewed_return: voluntary_return
       }}
    end)

  %{chart: chart, pivot: pivot, rays: rays, owner_specific_installed_ray: nil}
end

pose = ResponsiveApproach.initial()
interface_line = %{kind: "line", boundary: seam}

interfaces =
  for chart <- ~w(A B),
      do:
        ReciprocalOptics.read(
          %{
            chart: chart,
            projection: ReciprocalOptics.local(initial, pose),
            rays: ReciprocalOptics.posed_rays(pose)
          },
          interface_line
        )

[ia, ib] = interfaces
common = ReciprocalOptics.interface(ia, ib)
true = common.same_forward_address == false
{:error, _} = AtRestClosure.begin(initial, nil, %{})
true = AtRestRestep.read(initial, nil, nil).acquired == nil

# Interpolate the actual authored Road without consuming another interval.
road_transport =
  Map.new(fixtures, fn {owner, packet} ->
    path = packet.first.road["path"]
    arc = packet.first.road["developed"]
    transported = InscriptionResolution.transport(path, arc, 4)

    material =
      InscriptionResolution.cages(
        transported,
        packet.first.receipt["road"]["receivingFrame"]["basis"]
      )

    columns =
      Enum.map(material, fn c ->
        n = c["native"]
        from = n["from"]["origin"]
        toward = n["toward"]["origin"]

        %{
          id: c["id"],
          from_a: from,
          toward_a: toward,
          from_b: signed.(from),
          toward_b: signed.(toward),
          order: c["interval"],
          return_order: Enum.reverse(c["interval"]),
          normal_b: vector.(List.last(n["from"]["basis"])),
          mounted_receiver: nil
        }
      end)

    {owner,
     %{
       registered_road: packet.first.road["registration"],
       developed: arc,
       intervals: columns,
       signed_y_rise: List.last(path) |> Enum.at(1) |> Kernel.-(Enum.at(hd(path), 1))
     }}
  end)

# The Table-origin straight UP reference is an explicit limited comparison.
table = CardThreshold.source()["tongue"]["cup"]["centers"]["tableSurface"]
table_up = [0, 1, 0]

road_wall_cuts =
  Map.new(fixtures, fn {owner, packet} ->
    phases = [packet.first.road["path"], packet.successor.road["path"]]

    cuts =
      for path <- phases do
        for {[a, b], index} <- path |> Enum.chunk_every(2, 1, :discard) |> Enum.with_index(),
            cut = hit.(wall["corners"], a, sub(b, a)),
            cut.parameter >= 0 and cut.parameter <= 1 do
          %{
            edge: index,
            cut_a: cut,
            cut_b: hit.(Enum.map(wall["corners"], signed), signed.(a), vector.(sub(b, a)))
          }
        end
      end

    {owner, cuts}
  end)

closest_road_light =
  Map.new(fixtures, fn {owner, packet} ->
    readings =
      packet.first.road["path"]
      |> Enum.chunk_every(2, 1, :discard)
      |> Enum.with_index()
      |> Enum.map(fn {edge, index} ->
        %{
          edge: index,
          hit:
            ReciprocalOptics.nearest(
              %{kind: "line", boundary: edge},
              light["origin"],
              light["direction"]
            )
        }
      end)
      |> Enum.filter(&is_map(&1.hit))

    {owner, Enum.min_by(readings, & &1.hit.distance)}
  end)

seat = body["seat"]
body_local_delta = fn p -> sub(p, seat) end

evidence = %{
  executable: build,
  live_writes: 0,
  live_advances: 0,
  fixtures: fixtures,
  letters: %{
    native: cages,
    count: length(cages),
    road_identity: InscriptionResolution.road_identity(),
    distinct_normalized_endpoints: 26,
    n18_m19_boundary: %{native: boundary, phase: 0.72, mounted_to_world: nil},
    authored_control_count: 27,
    road_transport: road_transport,
    slate_native: CardThreshold.source()["slate"],
    upright_physical_passage: nil,
    table_upright_control: %{
      origin_a: table,
      axis_a: table_up,
      origin_b: signed.(table),
      axis_b: vector.(table_up),
      screen_cut: hit.(near, table, table_up),
      wall_cut: hit.(wall["corners"], table, table_up)
    },
    bar_extent_comparison: %{bar_extents: 26, letter_extents: 25, binding: nil},
    ordered_center_transfer: nil,
    cube_edge_independent: 0.04,
    axial_opening: 0.015,
    ribbon_trial: 0.04,
    axial_clearance: 0.015 - 0.04
  },
  wall: %{
    a: wall,
    b: Enum.map(wall["corners"], signed),
    normal_b: vector.(wn),
    surfaces: signed_faces,
    signed_h: h,
    literal_near_center: literal_center,
    literal_near_from_slate: sub(literal_center, h),
    road_wall_cuts: road_wall_cuts,
    nearest_neutral_light_to_filed_road: closest_road_light,
    signed_w: monitor,
    h_minus_w: sub(h, monitor),
    plane_window:
      Map.new(
        Map.take(signed_faces, ["Civic TWO", "literal Near", "NINTH front", "NINTH rear"]),
        fn {label, corners} -> {label, window_at_z.(corners)} end
      ),
    native_assembled_receiver: nil
  },
  two_way: %{
    neutral_a: inspect_rays.("A", 0),
    neutral_same_frame_b: inspect_rays.("B", 0),
    independent_prepared_b: inspect_rays.("B", 12),
    native_interface: common,
    same_frame_readings: Enum.map(interfaces, &Map.take(&1, [:chart, :readings])),
    known_upper: body["eye"]["origin"],
    lower_voicing: hd(hd(CardThreshold.source()["paths"]["c-voice"])),
    native_upper_seam: seam,
    architectural_two: two,
    machine_seam_candidate: %{
      native_a: seam,
      native_b: Enum.map(seam, signed),
      center_a: monitor,
      center_b: signed.(monitor),
      offset_from_seated_model_a: body_local_delta.(monitor),
      eye_off_seam: norm(sub(eye["origin"], monitor)),
      civic_two_hit_off_seam: 0.77
    },
    regard_light_source_identity: nil,
    actual_closing_ray: nil,
    actual_from_within_reclasp: nil
  }
}

IO.puts(Jason.encode!(evidence))
