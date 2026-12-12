alias PublicSituationMachineTurnZero.Architecture.{
  ApplianceShell,
  AtRestScene,
  CageCensus,
  CardMotor,
  CardRelationings,
  CivicInstrument,
  Computatorium,
  EmbodiedRegarding,
  FurnishingSurface,
  ProjectioningManifold,
  ResponsiveApproach,
  TransverseRegarding,
  UpstandingRegarding,
  VolumetricStanding
}

alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V
alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

[atlas, terminal] = Enum.map(System.argv(), &(File.read!(&1) |> Jason.decode!()))
quad = Enum.find(atlas["things"], &(&1["id"] == "quadrangling"))
wall = terminal["tunnel"]["wall"]["pinned"]
wall_face = Enum.map(wall["corners"], & &1["a"])
scene = AtRestScene.read()
shell = ApplianceShell.read(scene)
eight = Computatorium.native_world()["eight"]
[six_lo, six_hi] = Computatorium.native_world()["six"]

[fl, fr, fur, ful] =
  Enum.max_by(quad["faces"], fn polygon -> polygon |> hd() |> Enum.at(1) end, fn ->
    raise "Missing atlas FOUR"
  end)

# Order by native +X / -Z chart, with no dependence on display mirroring.
quad_roof =
  [fl, fr, fur, ful]
  |> Enum.sort_by(fn [x, _, z] -> {-z, x} end)
  |> then(fn [ll, lr, ul, ur] -> [ll, lr, ur, ul] end)

true = Enum.all?(quad_roof, &(Enum.at(&1, 1) == 6))
[lo_x, _, lo_z] = six_lo
[hi_x, roof, hi_z] = six_hi
outer = [[lo_x, roof, hi_z], [hi_x, roof, hi_z], [hi_x, roof, lo_z], [lo_x, roof, lo_z]]
to_b = &CardRelationings.point(&1, "B")
to_a = &CardRelationings.native_point(&1, "B")
round_trip = fn p -> V.norm(V.sub(p, to_a.(to_b.(p)))) end

cells = CageCensus.inventory()
eye = shell.wedging_needle.optics.eye.a
aperture = shell.perch.aperture

courses =
  Enum.zip([["lower-left", "lower-right", "upper-right", "upper-left"], outer, quad_roof])
  |> Enum.map(fn {label, from, toward} ->
    [x, y, z] = toward

    roof_face =
      Enum.find_value(cells, fn c ->
        [cx, cy, cz] = c["center"]

        if cx >= 2.5 and cx <= 6.5 and cz >= -4.5 and cz <= -0.5 and
             abs(cx - x) == 0.5 and cy == y - 0.5 and abs(cz - z) == 0.5,
           do: Enum.find(c["faces"], &String.ends_with?(&1["id"], "/face/Y/1"))
      end)

    delta = V.sub(toward, from)
    true = abs(V.norm(delta) - :math.sqrt(2)) < 1.0e-12
    true = max(round_trip.(from), round_trip.(toward)) < 1.0e-12
    hit = ProjectioningManifold.incidence(wall_face, from, delta)
    reverse = ProjectioningManifold.incidence(wall_face, toward, V.scale(delta, -1))
    false = hit.inside
    false = reverse.inside
    true = abs(hit.parameter + reverse.parameter - 1) < 1.0e-12

    depth_hits = Enum.map(aperture, &ProjectioningManifold.incidence(&1, eye, V.sub(toward, eye)))
    false = Enum.all?(depth_hits, &(&1.inside and &1.parameter > 0 and &1.parameter < 1))

    %{
      label: label,
      six_anchor_a: from,
      four_roof_a: toward,
      six_anchor_b: to_b.(from),
      four_roof_b: to_b.(toward),
      delta_a: delta,
      delta_b: V.sub(to_b.(toward), to_b.(from)),
      reciprocal_delta_a: V.scale(delta, -1),
      length: V.norm(delta),
      face: roof_face["id"],
      reciprocal_face: roof_face["opposite"],
      native_interface: roof_face["interface"],
      pinned_wall_forward: hit,
      pinned_wall_reverse: reverse,
      lower_ninth_fixed_eye: depth_hits
    }
  end)

body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
[left, right] = Computatorium.reference().seam
mid = V.scale(V.add(left, right), 0.5)
n = CivicInstrument.source()["registration"]["monitor"]["normal"]
center = V.add(body["sacral"], V.scale(n, V.dot(V.sub(mid, body["sacral"]), n)))
u = V.unit(V.sub(right, left))
up = Computatorium.axes().up
radius = V.norm(V.sub(right, left)) / 2

points =
  for i <- 0..64 do
    angle = 2 * :math.pi() * i / 64

    point =
      V.add(
        center,
        V.add(V.scale(u, radius * :math.cos(angle)), V.scale(up, radius * :math.sin(angle)))
      )

    true = round_trip.(point) < 1.0e-12
    point
  end

land = VolumetricStanding.registration()["landinging"]
seat = shell.things["seat"]
turn = ResponsiveApproach.initial()
{left_command, left_args} = ResponsiveApproach.control("left", %{})
{right_command, right_args} = ResponsiveApproach.control("right", %{})
left_read = ResponsiveApproach.command(turn, left_command, left_args)
right_read = ResponsiveApproach.command(turn, right_command, right_args)
returned = ResponsiveApproach.command(right_read, left_command, left_args)
true = returned.yaw == turn.yaw
true = returned.locality == turn.locality

d135 = V.unit([-1, 1, 0])
d135_b = V.sub(to_b.(V.add(center, d135)), to_b.(center))
tail_axis = V.unit([1, 1, 1])
true = abs(V.dot(d135, tail_axis)) < 1.0e-12
rolled = RoomRibbon.rotate(d135, tail_axis, :math.pi())
true = V.norm(V.add(d135, rolled)) < 1.0e-12

fixture =
  Enum.reduce(
    [
      {"ordinary_aboard", %{}},
      {"ordinary_text", %{"text" => "G", "turn" => "0"}},
      {"ordinary_square", %{"index" => 3}}
    ],
    CardMotor.initial(),
    fn {op, data}, cards ->
      {:ok, next} = CardMotor.command(cards, :ft, op, Map.put(data, "holding", "test"))
      next
    end
  )

proposal = FurnishingSurface.ordinary_proposal(fixture)

{:ok, acquired_fixture} =
  CardMotor.command(fixture, :ft, "surface_open", %{
    "holding" => "test",
    "token" => FurnishingSurface.token(fixture, proposal)
  })

oag =
  UpstandingRegarding.source(
    acquired_fixture,
    ResponsiveApproach.restore(acquired_fixture["native"]["A"])
  )

gauge_start = UpstandingRegarding.initial()
baseline = UpstandingRegarding.read(oag, gauge_start)
%{refusal: stale} = UpstandingRegarding.apply(oag, gauge_start, "grip", %{"token" => "older"})
true = is_binary(stale)
grip = UpstandingRegarding.apply(oag, gauge_start, "grip", %{"token" => oag["token"]})
elected = UpstandingRegarding.apply(oag, grip, "elect", %{"wedging" => "SEVEN"})
limit = UpstandingRegarding.read(oag, elected)["gauge"]["available"]
true = limit > 0

measure = fn state, amount ->
  UpstandingRegarding.apply(oag, state, "gauge", %{"extent" => Float.to_string(amount)})
end

zero_gauge = UpstandingRegarding.read(oag, measure.(elected, 0.0))["gauge"]
measured = measure.(elected, limit / 2)
gauge_b = UpstandingRegarding.read(oag, measured)

gauge_a =
  UpstandingRegarding.read(
    oag,
    UpstandingRegarding.apply(oag, measured, "face", %{"face" => "A"})
  )

true = gauge_b["identity"] == baseline["identity"]
true = gauge_a["identity"] == baseline["identity"]
true = gauge_a["gauge"]["cobPath"] != zero_gauge["cobPath"]

true =
  Enum.zip_with(gauge_b["gauge"]["enVizionizing"], gauge_a["gauge"]["cobPath"], fn b, a ->
    V.norm(V.sub(a, to_a.(b))) < 1.0e-12
  end)
  |> Enum.all?()

denied = measure.(measured, -1.0)
true = is_binary(denied.refusal) and denied.value == measured.value
restored = UpstandingRegarding.read(oag, UpstandingRegarding.apply(oag, denied, "return", %{}))
true = restored["identity"] == baseline["identity"] and restored["table"] == baseline["table"]
nil = restored["gauge"]

ref = Computatorium.reference()
from_hold = ResponsiveApproach.command(turn, "curvature-lock", %{"reference" => "from"})
^from_hold = ResponsiveApproach.command(from_hold, "bar-regarding", %{"station" => "6"})

bar_reads =
  for station <- [-5, 0, 5] do
    pose =
      ResponsiveApproach.command(from_hold, "bar-regarding", %{"station" => to_string(station)})

    a = TransverseRegarding.locked_curve(ref, pose, proposal, "A")
    b = TransverseRegarding.locked_curve(ref, pose, proposal, "B")
    true = a.held == hd(a.approaching) and b.held == hd(b.approaching)

    true =
      a.approaching == Enum.reverse(a.returning) and b.approaching == Enum.reverse(b.returning)

    true =
      Enum.zip_with(a.approaching, b.approaching, fn p, q ->
        V.norm(V.sub(p, to_a.(q))) < 1.0e-12
      end)
      |> Enum.all?()

    %{
      station: station,
      fold: a.degrees,
      axis_a: a.axis,
      axis_b: b.axis,
      from_a: a.held,
      from_b: b.held,
      end_a: List.last(a.approaching),
      end_b: List.last(b.approaching)
    }
  end

result = %{
  source: %{
    native: scene.geometry_revision,
    roof: quad["id"],
    wall: wall["source"],
    directed_tunnel_source: shell.line.source
  },
  geometry: %{
    eight_bounds: eight,
    six_bounds: [six_lo, six_hi],
    four_roof_order: quad_roof,
    constitutional_four: shell.crossing["here"],
    signed_offsets: courses
  },
  glass_side_circle: %{
    source: "StandingLandinging.read/5 · held SEAM projected sacral center",
    center: center,
    center_b: to_b.(center),
    radius: radius,
    points_a: points,
    normal_a: n,
    normal_b: V.sub(to_b.(V.add(center, n)), to_b.(center))
  },
  six_rings: Map.take(land, ~w(base top diameter axisA axisB inverseResidual)),
  seat: %{source: seat.source, origin: seat.origin, shapes: seat.shapes},
  oag: %{
    source: baseline["identity"],
    bar_seventh: bar_reads,
    exact_return: true,
    stale_refusal: stale,
    negative_refusal: denied.refusal,
    gauge_a: gauge_a["gauge"],
    gauge_b: gauge_b["gauge"],
    actual_material_passage: false
  },
  independent_indexing: %{
    rail: shell.line.rail,
    theatre: shell.line.stations,
    ordinary_yaw: [left_read.yaw, turn.yaw, right_read.yaw],
    returned_yaw: returned.yaw,
    source_locality: returned.locality
  },
  angle_controls: %{
    signed_xt_up_trial_a: d135,
    signed_xt_up_trial_b: d135_b,
    terminal_roll_tangent: tail_axis,
    terminal_roll_transverse: rolled,
    seat_curve_assigned: false
  }
}

IO.puts(Jason.encode!(result))
