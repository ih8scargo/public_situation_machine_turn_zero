# Detached inspection. Acquisition setup from test/cr089_test.exs at 40d32ff2.
import ExUnit.Assertions
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon

alias PublicSituationMachineTurnZero.Architecture.{
  CardRelationings,
  CardMotor,
  FurnishingSurface,
  TheatreStanding,
  AtRestGlass,
  Computatorium
}

cmd = fn cards, op, attrs ->
  {:ok, next} = CardMotor.command(cards, :ft, op, Map.put(attrs, "holding", "test"))
  next
end

alias PublicSituationMachineTurnZero.Architecture.{InauguralComingAboard, ResponsiveApproach}
door = InauguralComingAboard.prepared()
[_, pocket | _] = InauguralComingAboard.pockets(door)

{:ok, prospect} =
  InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

seated =
  Enum.reduce(
    [
      {"inaugural_seat", %{}},
      {"inaugural_within", %{"direction" => 1}},
      {"inaugural_rooming", %{"door" => door}},
      {"inaugural_confirm", %{"lock" => prospect}}
    ],
    CardMotor.initial(),
    fn {op, d}, s -> cmd.(s, op, d) end
  )

source = %{
  "path" => ["garden"],
  "descriptor" => %{"id" => "synthetic", "revision" => "synthetic-file-revision"}
}

draft = fn state, text, n ->
  state
  |> cmd.("ordinary_text", %{
    "draft_source" => source,
    "text" => text,
    "turn" => Integer.to_string(n)
  })
  |> cmd.("ordinary_square", %{"index" => 3})
end

open = fn state ->
  cmd.(state, "surface_open", %{
    "token" => FurnishingSurface.token(state, FurnishingSurface.ordinary_proposal(state))
  })
end

first = seated |> cmd.("ordinary_aboard", %{}) |> draft.("FIRST · synthetic String", 0)

first =
  cmd.(first, "ordinary_regarding", %{
    "occasion" => FurnishingSurface.ordinary_occasion(first),
    "action" => "point",
    "along" => 0,
    "pivot" => 0
  })
  |> open.()

next = draft.(first, "R SECOND · synthetic String", 1)
bearing = TheatreStanding.current_turn(first)["bearing"] - 1.25
proposal = FurnishingSurface.ordinary_proposal(next, bearing)

current =
  cmd.(next, "surface_open", %{
    "token" => FurnishingSurface.token(next, proposal),
    "bearing" => bearing
  })

opened = current
receipt = TheatreStanding.current_turn(opened)

alias PublicSituationMachineTurnZero.Architecture.{
  SameMaterialSource,
  SameMaterialCourse,
  AtRestTableGauge,
  AtRestAxleSection,
  ProjectioningManifold,
  AtRestRegarding
}

%{turn: ^receipt, binding: binding} = SameMaterialSource.read(opened)
section = SameMaterialCourse.selected_faces(opened, receipt, binding.term, 4, 6)

# Check a counterrotated upright boundary, even when the volume is empty.
things =
  Jason.decode!(
    File.read!("docs/architecture/inspectioning/one-working-machine/composition.json")
  )["things"]
  |> Map.new(&{&1["id"], &1})

four = things["quadrangling"]
assert four["anchor"] == [4.5, 4, -2.5]

edges =
  for path <- four["paths"], pair <- Enum.chunk_every(path, 2, 1, :discard), do: Enum.sort(pair)

assert length(Enum.uniq(edges)) == 12
assert [[6.5, 2, -4.5], [6.5, 6, -4.5]] in edges
pivot = [3, 2.4, -3]
rad = :math.pi() / 180

center = fn t ->
  add(
    pivot,
    PublicSituationMachineTurnZero.Workshop.RoomRibbon.rotate(
      sub(four["anchor"], pivot),
      [1, 0, 0],
      t
    )
  )
end

radius = :math.sqrt(2.81)
phase = :math.atan2(0.5, 1.6)
[top, _, bottom, _] = things["table"]["paths"]

for rim <- [top, bottom] do
  [[p, q]] =
    for [p, q] <- Enum.chunk_every(rim, 2, 1, :discard),
        hd(p) < 6.5 and hd(q) > 6.5 and List.last(p) < -2,
        do: [p, q]

  h = add(p, scale(sub(q, p), (6.5 - hd(p)) / (hd(q) - hd(p))))
  t = :math.asin((List.last(h) + 5) / radius) - phase
  assert_in_delta t / rad, 54.367574207, 1.0e-8
  assert 1.6 > List.last(h) + 5
  [x, y, z] = center.(t)
  assert abs(y - Enum.at(h, 1)) < 2
  hit = [x + 2, Enum.at(h, 1), z - 2]

  for side <- ~w(A B) do
    sign = &CardRelationings.point(&1, side)
    assert norm(sub(sign.(h), sign.(hit))) < 1.0e-9
    IO.inspect({:rim, side, t / rad, sign.(hit)})
  end
end

coupon = AtRestAxleSection.read()
contact = fn h -> :math.acos((h - 0.4) / radius) - phase end

for h <- [0.12, 0.16] do
  [_, y, z] = center.(contact.(h))
  assert_in_delta y - 2, h, 1.0e-9
  assert z - 2 >= -3.36 and z - 2 <= -3.10
  IO.inspect({:lower_edge, h, contact.(h) / rad, z - 2})
end

v = Enum.sum(for [[x, y, z], [u, w, h]] <- coupon.floor, do: (u - x) * (w - y) * (h - z))
assert_in_delta v, 0.020288, 1.0e-10
assert_in_delta coupon.bore / 2 - coupon.width / :math.sqrt(2), 0.0151471862576, 1.0e-10

IO.inspect(
  {:section, section.bounds, Enum.min(Enum.map(section.near ++ section.far, &hd/1)) - 6.5}
)

r = SameMaterialCourse.read(opened, "A", binding.token, 4)
glass = AtRestGlass.read(opened)
assert section.bounds == [3, 9] and section.inverse < 1.0e-9
assert Enum.min(Enum.map(section.near ++ section.far, &hd/1)) > 8.36292
assert is_nil(SameMaterialCourse.selected_faces(opened, receipt, "wrong", 4, 6))

assert is_nil(
         SameMaterialCourse.selected_faces(
           opened,
           TheatreStanding.current_turn(first),
           binding.term,
           4,
           6
         )
       )

assert is_nil(SameMaterialCourse.read(opened, "A", "stale", 4))
assert is_nil(SameMaterialSource.read(seated))
assert is_nil(receipt["reciprocalSuccession"]["opticalPurchase"])
assert is_nil(r.pinning) and is_nil(r.sleeve)
assert glass.light["aperture"]["parameter"] == 0
refute glass.light["aperture"]["inside"]
assert glass.light["receiving"]["inside"]

for chart <- ~w(A B) do
  sign = &CardRelationings.point(&1, chart)
  vector = fn d -> sub(sign.(d), sign.([0, 0, 0])) end
  read = SameMaterialCourse.read(opened, chart, binding.token, 4)
  assert read.receiver.identity.turn == 2
  assert read.receiver.identity.draft_revision == binding.term
  assert is_nil(read.directed.mounted)
  assert read.receiver.inverse < 1.0e-9
  assert read.receiver.forward.inside and read.receiver.forward.parameter > 0
  assert read.receiver.backward.inside and read.receiver.backward.parameter < 0
  arc = AtRestGlass.paired_arcs(opened, chart).acquired

  assert arc.turn == 2 and arc.term == binding.term and
           arc.material == read.receiver.identity.material

  assert arc.registration == binding.road["registration"]

  for f <- AtRestRegarding.standings(chart) do
    assert is_nil(
             ProjectioningManifold.incidence(
               f.signed,
               sign.(Computatorium.registration().optics.finished_table),
               vector.([0, 1, 0])
             )
           )
  end

  for {name, o, d} <- [
        {:eye, glass.eye.from, glass.eye.direction},
        {:light, glass.light["origin"], glass.light["direction"]}
      ] do
    shoot = fn vertices ->
      ProjectioningManifold.incidence(Enum.map(vertices, sign), sign.(o), vector.(d))
    end

    one = shoot.(glass.one["corners"])
    two = shoot.(glass.two["corners"])
    pane = shoot.(AtRestGlass.regarding_framing("A").native_boundary)
    hit = shoot.(r.receiver.native)
    assert one.inside == (name == :eye)
    assert two.inside == (name == :light)
    refute pane.inside or hit.inside
    assert pane.parameter > 0
    assert hit.parameter > 0 == (name == :light)
    IO.inspect({chart, name, pane.uv, hit.uv, hit.parameter})

    if name == :light do
      [_, a, b, _] = Enum.map(r.receiver.native, sign)
      # Nearest infinite forward ray / finite receiving edge, check both parameters.
      e = unit(sub(b, a))
      ray = vector.(d)
      dir = unit(sub(ray, scale(e, dot(e, ray))))
      delta = sub(a, sign.(o))
      t = dot(delta, dir) / dot(ray, dir)
      closest = add(sign.(o), scale(ray, t))
      v = dot(sub(closest, a), e)
      assert v > 0 and v < norm(sub(b, a)) and t > 0
      gap = sub(closest, add(a, scale(e, v)))
      assert abs(dot(gap, ray)) < 1.0e-9
      # Separating direction for the entire rectangle.
      for corner <- Enum.map(r.receiver.native, sign),
          do: assert(dot(gap, sub(corner, a)) < 1.0e-9)

      assert_in_delta (hd(hit.uv) - 1) * 4, 0.0139887718074, 1.0e-9

      IO.inspect(
        {:closest, chart, t, v, norm(gap),
         norm(sub(sign.(glass.light["receiving"]["point"]), sign.(o)))}
      )
    end
  end
end

assert is_nil(AtRestTableGauge.treadmill_course(opened, "foreign", "forward"))

for direction <- ~w(forward reverse) do
  course = AtRestTableGauge.treadmill_course(opened, "test", direction)
  assert course.source.turn == 2 and course.source.authored_revision == binding.term
  assert course.source.road_revision == binding.road["registration"]
  assert course.filed_section_comparison["contacts"] == []
  assert is_nil(course.seat_back_comparison.station_binding)
  a = if direction == "forward", do: course.settings.working, else: -course.settings.working
  t = course.tick_seconds

  request = %{
    "distance" => course.drive.distance + a * t * t / 2,
    "velocity" => a * t,
    "reverse" => course.drive.reverse
  }

  tick = AtRestTableGauge.treadmill_tick(course, request)

  assert is_nil(
           AtRestTableGauge.treadmill_tick(course, %{
             request
             | "reverse" => not course.drive.reverse
           })
         )

  assert is_nil(AtRestTableGauge.treadmill_tick(course, %{request | "velocity" => 0}))
  assert tick.road_point.on_segment and tick.road_point.inverse_residual < 1.0e-9
  assert is_nil(tick.station_arrival)

  IO.inspect(
    {direction, tick.road_point.segment_parameter, tick.displacement_components.ordered,
     course.filed_section_comparison["nearest"].residual}
  )
end

assert TheatreStanding.current_turn(opened) == receipt

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestSeamAccounts,
  AtRestRestep,
  CagingPassage,
  CollarRegistration,
  TraversalingPurchase
}

assert section.bounds == [3, 9]
assert_in_delta Enum.min(Enum.map(section.near ++ section.far, &hd/1)) - 6.5, 1.862920046, 1.0e-9
rest = AtRestRestep.read(opened, "test", nil)
registration = rest.acquired.reservation["registration"]
assert byte_size(registration) == 64 and registration == binding.road["registration"]
turns = TraversalingPurchase.course(opened)["turns"]

for side <- ~w(A B) do
  recv = AtRestRegarding.receiver(rest.acquired, side)
  read = fn receiver -> AtRestSeamAccounts.local_roots(side, 2, rest, receiver) end
  roots = read.(recv)
  assert roots.optics.local_plane == "retained local receipt plane"
  assert is_nil(roots.optics.common_forward_light)
  assert is_nil(roots.receiving.accepted_interval)
  assert is_nil(roots.road_and_gauge.realized_arrival)

  for field <- ~w(draft_revision turn address pocket material)a do
    wrong = put_in(recv, [:identity, field], "other")
    assert is_nil(read.(wrong).optics.local_plane)
  end

  assert is_nil(
           read.(Map.put(recv, :chart, if(side == "A", do: "B", else: "A"))).optics.local_plane
         )

  assert is_nil(AtRestSeamAccounts.local_roots(side, 1, rest, recv).optics.local_plane)

  assert is_nil(
           read.(SameMaterialCourse.read(opened, side, binding.token, 4).receiver).optics.local_plane
         )

  # Set EARLINE_ORIGINAL=1 only for the historical adverse run on 4332ba19.
  registered = fn value ->
    changed = put_in(rest, [:acquired, :reservation, "registration"], value)
    AtRestSeamAccounts.local_roots(side, 2, changed, recv).road_and_gauge.local_road_registered
  end

  corners =
    if System.get_env("EARLINE_ORIGINAL") == "1" do
      refute roots.road_and_gauge.local_road_registered
      assert registered.(%{})
      roots.center_and_up.ordered_axle
    else
      assert roots.road_and_gauge.local_road_registered

      for value <- [%{}, nil, "", String.duplicate("x", 64), String.upcase(registration)],
          do: refute(registered.(value))

      # Local syntax alone cannot authenticate a source.
      assert registered.(String.duplicate("0", 64))

      assert roots.center_and_up.up_axle_order ==
               Enum.reverse(roots.center_and_up.lower_axle_order)

      roots.center_and_up.lower_axle_order
    end

  sense = fn [a, b, _, d] ->
    dot(unit(cross(sub(b, a), sub(d, a))), roots.center_and_up.signed_up)
  end

  assert_in_delta sense.(corners), -1, 1.0e-9
  assert_in_delta sense.(Enum.reverse(corners)), 1, 1.0e-9
  c = CagingPassage.read(opened, side).authored
  assert c.count == 27 and length(c.adjacency) == 26 and is_nil(c.mounted_stitches)
  assert Enum.map(c.three_nines.groups, &length(&1.internal)) == [8, 8, 8]
  assert Enum.map(c.three_nines.bridges, & &1.addresses) == [[9, 10], [18, 19]]
  collar = CollarRegistration.acquired(turns, receipt, side)
  [p, q] = collar["ytTowardYt"]
  assert sub(q, p) == if(side == "A", do: [0, 6, 0], else: [0, 0, -6])
  assert is_nil(collar["valve"]["matchedAttachment"])

  IO.inspect(
    {side, sub(q, p), sense.(corners), registration, roots.road_and_gauge.local_road_registered}
  )
end
