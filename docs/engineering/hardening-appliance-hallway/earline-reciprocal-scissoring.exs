# Detached inspection only. MIX_ENV=test mix run --no-start /absolute/path/to/this/file
import ExUnit.Assertions
alias PublicSituationMachineTurnZero.Workshop.{RoomToyBox, OneCubicalDoorway, RoomRibbon}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestGlass,
  CardMotor,
  CardRelationings,
  ConjointZero,
  HelicalNext,
  NinthPerch,
  TraversalingPurchase,
  Computatorium
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [sub: 2, add: 2, norm: 1, dot: 2, cross: 2]

cards = CardMotor.initial()
basis = HelicalNext.reference()
medium = TraversalingPurchase.medium()
perch = NinthPerch.read()
world = Computatorium.native_world()
g = AtRestGlass.paired_arcs(cards, "A")
z = ConjointZero.regard(medium, basis, perch, %{folder: %{"id" => "personal"}}, nil, "A")

glass = AtRestGlass.read(cards)
assert glass.eye.from == z.upper.native_eye
assert glass.eye.one.point == glass.one["center"]
assert glass.eye.one.inside and glass.eye.monitor.inside
refute glass.eye.direct_two.inside
assert glass.light["origin"] == z.paired_extent.lantern_reference_origin
refute glass.light["aperture"]["inside"]
assert is_nil(z.upper.mounted_ray_origin)
assert is_nil(z.paired_extent.mounted_lanterning)
assert z.paired_extent.max_rate_residual < 1.0e-9
assert length(z.paired_extent.stations) == 17
assert is_nil(g.acquired) and is_nil(g.local_frame)
assert g.pocketing.reservations == %{here: 0.01, over_across: 0.01}
assert 2 * OneCubicalDoorway.unit_half_extent() == 1
assert CardRelationings.continuing()["pivot"]["upper"]["axis"] == [1, 0, 0]
assert {:ok, tilt} = CardMotor.command(cards, :ft, "cross", %{"delta" => 45})
piece = fn c -> Map.new(CardRelationings.piece(c["views"]["A"])) end
assert Map.drop(piece.(cards), ["piece-upper"]) == Map.drop(piece.(tilt), ["piece-upper"])
refute piece.(cards)["piece-upper"] == piece.(tilt)["piece-upper"]
assert cards["views"]["B"] == tilt["views"]["B"]
assert AtRestGlass.read(tilt).eye == glass.eye
assert AtRestGlass.read(tilt).light == glass.light
assert {:ok, back} = CardMotor.command(tilt, :ft, "cross", %{"delta" => -45})
assert piece.(back) == piece.(cards)
assert back["sequence"] > cards["sequence"]

IO.inspect(
  {:glass_one_and_ninth, glass.one["center"], AtRestGlass.origin(world), glass.eye.direct_two.uv}
)

for chart <- ~w(A B) do
  p = &CardRelationings.point(&1, chart)
  s = ConjointZero.regard(medium, basis, perch, %{folder: %{"id" => "personal"}}, nil, chart)

  for pt <- [
        z.lower.bodily.left_hip,
        z.lower.bodily.right_hip,
        z.lower.bodily.sacral,
        z.upper.native_eye,
        glass.one["center"],
        glass.light["origin"]
      ] do
    assert norm(sub(CardRelationings.native_point(p.(pt), chart), pt)) < 1.0e-9
  end

  assert s.lower.bodily.sacral == p.(z.lower.bodily.sacral)
  assert s.upper.native_eye == p.(glass.eye.from)
  assert s.paired_extent.lantern_reference_origin == p.(glass.light["origin"])

  IO.inspect(
    {chart, s.upper.native_eye, p.(glass.one["center"]), s.paired_extent.lantern_reference_origin}
  )

  a = AtRestGlass.paired_arcs(cards, chart)
  assert a.reference.inverse_residual < 1.0e-9
  r = a.reference.points
  t = a.excursion.points
  assert length(r) == 5 and hd(r) == hd(t) and List.last(r) == List.last(t)
  # Independent endpoint-adjacent probes. Never write the acquired arc.
  angle = fn v, w -> :math.atan2(norm(cross(v, w)), dot(v, w)) * 180 / :math.pi() end

  results =
    for i <- [0, 1], j <- [0, 1] do
      q =
        for {x, k} <- Enum.with_index(r),
            do: if((k == 1 and i == 1) or (k == 3 and j == 1), do: Enum.at(t, k), else: x)

      [u, v, w, y, h] = q

      turns =
        Enum.chunk_every(q, 3, 1, :discard)
        |> Enum.map(fn [l, m, n] -> angle.(sub(m, l), sub(n, m)) end)

      length_q =
        Enum.chunk_every(q, 2, 1, :discard)
        |> Enum.map(fn [l, m] -> norm(sub(l, m)) end)
        |> Enum.sum()

      assert_in_delta norm(sub(v, Enum.at(r, 1))), i * 0.0375, 1.0e-10
      assert_in_delta norm(sub(y, Enum.at(r, 3))), j * 0.0375, 1.0e-10
      assert [u, w, h] == Enum.take_every(r, 2)
      {length_q, turns}
    end

  IO.inspect({chart, results})
  assert a.reference.points == AtRestGlass.paired_arcs(cards, chart).reference.points
  assert_in_delta a.excursion.developed, 1.0254795281634, 1.0e-10
end

initial = RoomToyBox.new()
assert {:ok, d} = RoomToyBox.change(initial, 0, {:door, 90})
assert d.travel == 0
assert {:ok, v} = RoomToyBox.change(d, 1, {:travel, 1})
assert v.door == 90
assert {:error, :stale} = RoomToyBox.change(v, 0, {:door, 0})
assert {:error, :preceding_hold_required} = RoomToyBox.change(v, 2, {:pin, 2})
assert {:error, _} = RoomToyBox.change(v, 2, {:travel, 1.01})
assert {:ok, k} = RoomToyBox.change(v, 2, {:door, 0})
assert {:ok, l} = RoomToyBox.change(k, 3, {:travel, 0})
assert RoomToyBox.geometry_inputs(l) == RoomToyBox.geometry_inputs(initial)
assert Enum.all?(l.events, &(&1.acquired_delta == 0 and &1.scope == :prospective_rehearsal))

four =
  Jason.decode!(
    File.read!("docs/architecture/inspectioning/one-working-machine/composition.json")
  )["things"]
  |> Enum.find(&(&1["id"] == "quadrangling"))

corners = Enum.uniq(Enum.concat(four["paths"]))
center = four["anchor"]
assert center == [4.5, 4, -2.5] and length(corners) == 8
assert Enum.all?(corners, fn c -> Enum.map(sub(c, center), &abs/1) == [2.0, 2.0, 2.0] end)
pivot = [3, 2.4, -3]
rad = :math.pi() / 180

for deg <- 0..90 do
  spin = fn pt -> add(pivot, RoomRibbon.rotate(sub(pt, pivot), [1, 0, 0], deg * rad)) end
  carried = spin.(center)

  upright =
    for c <- corners,
        do: add(carried, RoomRibbon.rotate(sub(spin.(c), carried), [1, 0, 0], -deg * rad))

  bottom = fn pts -> Enum.min(Enum.map(pts, &Enum.at(&1, 1))) end

  assert_in_delta bottom.(upright),
                  0.4 + 1.6 * :math.cos(deg * rad) - 0.5 * :math.sin(deg * rad),
                  1.0e-9

  assert_in_delta bottom.(Enum.map(corners, spin)),
                  2.4 - 0.4 * :math.cos(deg * rad) - 2.5 * :math.sin(deg * rad),
                  1.0e-9
end

contact = (:math.acos(-0.4 / :math.sqrt(2.81)) - :math.atan2(0.5, 1.6)) / rad
assert_in_delta contact, 86.45108099665, 1.0e-9
IO.inspect({:upright_first_contact, contact})

# Separate in-memory elected computational control, never persisted.
alias PublicSituationMachineTurnZero.Architecture.{
  FurnishingSurface,
  TheatreStanding,
  ResoundingReadiness,
  CollarRegistration
}

assert is_nil(TheatreStanding.current_turn(back))

cmd = fn state, action, data ->
  {:ok, result} = CardMotor.command(state, :ft, action, Map.put(data, "holding", "personal"))
  result
end

aboard = cmd.(cards, "ordinary_aboard", %{})

[one, two] =
  Enum.scan(0..1, aboard, fn n, c ->
    draft = cmd.(c, "ordinary_text", %{"turn" => to_string(n), "text" => "G #{n}"})
    prepared = cmd.(draft, "ordinary_square", %{"index" => 3})
    key = FurnishingSurface.token(prepared, FurnishingSurface.ordinary_proposal(prepared))
    step = %{"token" => key, "holding" => "personal"}

    assert {:error, _} =
             CardMotor.command(prepared, :ft, "surface_open", %{step | "token" => "stale"})

    if n == 1,
      do:
        assert(
          {:error, _} =
            CardMotor.command(prepared, :ft, "surface_open", %{step | "holding" => "work"})
        )

    opened = cmd.(prepared, "surface_open", step)
    assert {:error, _} = CardMotor.command(opened, :ft, "surface_open", step)
    assert TheatreStanding.current_turn(opened)["index"] == n + 1
    opened
  end)

turns = TraversalingPurchase.course(two)["turns"]
assert turns == Enum.map([one, two], &TheatreStanding.current_turn/1)
cup = ResoundingReadiness.cupping(two, 2)
assert ResoundingReadiness.cupping(two, 1).retained == []
assert is_nil(cup.qualified_resounding) and is_nil(cup.operative_tone)
IO.inspect({:retained, Enum.map(cup.retained, &{&1.turn, &1.opened_at, &1.bearing})})

for turn <- turns do
  collar = CollarRegistration.acquired(turns, turn, "A")

  IO.inspect(
    {turn["index"], collar["openedAt"], collar["ytTowardYt"],
     turn["reciprocalSuccession"]["headTail"]["acquisition"],
     turn["reciprocalSuccession"]["revision"]}
  )
end

assert Enum.map(cup.retained, & &1.turn) == [1, 2]
assert length(Enum.uniq_by(turns, & &1["reciprocalSuccession"]["revision"])) == 2

for side <- ~w(A B) do
  [a, b] =
    for turn <- turns do
      assert turn["reciprocalSuccession"]["headTail"]["acquisition"] == "qualified computational"
      [origin, tip] = CollarRegistration.acquired(turns, turn, side)["ytTowardYt"]

      assert norm(sub(sub(tip, origin), if(side == "A", do: [0, 6, 0], else: [0, 0, -6]))) <
               1.0e-9

      [origin, tip]
    end

  assert a == b
end

# Re-express the same six-unit directed reference, without moving any stock.
alias PublicSituationMachineTurnZero.Architecture.AtRestRegarding

for chart <- ~w(A B) do
  [a, b] = CollarRegistration.acquired(turns, hd(turns), chart)["xtTowardYt"]
  d = sub(b, a)
  assert_in_delta norm(d), 6, 1.0e-9
  assert_in_delta dot(d, sub(a, b)), -36, 1.0e-9
  assert_in_delta dot(d, d), 36, 1.0e-9

  for face <- AtRestRegarding.standings(chart) do
    f = face.from
    t = face.toward
    assert f.hit.inside and t.hit.inside
    assert norm(sub(f.hit.point, t.hit.point)) < 1.0e-9

    assert norm(add(sub(f.signed_focus, f.signed_eye), sub(t.signed_focus, t.signed_eye))) <
             1.0e-9

    assert Enum.all?(face.correspondence, &(&1.inverse < 1.0e-9))
    IO.inspect({chart, face.id, face.width, face.height, face.diagonal})
  end
end

for turn <- turns do
  rec = turn["reciprocalSuccession"]
  marks = rec["authoredMarks"]
  assert marks["count"] == 3 and is_nil(marks["extentPerMark"])
  assert marks["revision"] == rec["revision"]
  assert length(Enum.uniq_by(marks["marks"], & &1["identity"])) == 3

  halves =
    for mark <- marks["marks"],
        side <- [:here, :across],
        do: {mark["identity"], side, OneCubicalDoorway.unit_half_extent()}

  assert Enum.sum(Enum.map(halves, &elem(&1, 2))) == 3
  assert map_size(Enum.group_by(halves, &elem(&1, 0))) == 3
  [tip, previous | _] = Enum.reverse(rec["road"]["path"])
  assert rec["headTail"]["tail"]["point"] == tip
  assert rec["headTail"]["tail"]["from"] == previous

  IO.inspect(
    {turn["index"], marks["road"]["developed"],
     Enum.map(marks["marks"], &String.slice(&1["identity"], 0, 8))}
  )
end

# bfbf11bb Head trial. Compute signed yaw directly from the retained landmarks.
alias PublicSituationMachineTurnZero.Workshop.{HeadRegard, RoomFromHere}
s0 = RoomFromHere.new()
ref = HeadRegard.read(s0.head_regard)
body = Jason.decode!(File.read!(ref.source))
[[xl, yl, zl], [xr, yr, zr]] = world["stock"]["cb:glass"]["bounds"]
mid = (zl + zr) / 2
assert is_nil(ref.pretend_relay.toybox_transform)
assert {:error, :stale} = RoomFromHere.change(s0, 1, {:head_regard, "A", "push"})
assert {:error, _} = RoomFromHere.change(s0, 0, {:head_regard, "C", "push"})

assert {:error, :neutral_pivots_required_for_head} =
         RoomFromHere.change(%{s0 | seat_angle: 1}, 0, {:head_regard, "A", "push"})

act = fn state, side, op ->
  {:ok, n} = RoomFromHere.change(state, state.revision, {:head_regard, side, op})
  assert List.last(n.events).acquired_delta == 0

  assert Map.drop(state, [:head_regard, :events, :revision]) ==
           Map.drop(n, [:head_regard, :events, :revision])

  n
end

move = fn s, side, count ->
  Enum.reduce(List.duplicate(if(count < 0, do: "pull", else: "push"), abs(count)), s, fn op,
                                                                                         state ->
    act.(state, side, op)
  end)
end

for i <- -2..2, j <- -2..2 do
  trial = s0 |> move.("A", i) |> move.("B", j)
  other = s0 |> move.("B", j) |> move.("A", i)
  assert trial.head_regard == other.head_regard
  result = HeadRegard.read(trial.head_regard)

  assert Map.drop(result, [:sides, :forward_ray_angle]) ==
           Map.drop(ref, [:sides, :forward_ray_angle])

  assert_in_delta result.forward_ray_angle, 180 - 7.5 * abs(i - j), 1.0e-9

  for {side, k, sense, field} <- [{"A", i, 1, "landmarks"}, {"B", j, -1, "reciprocalLandmarks"}] do
    r = Enum.find(result.sides, &(&1.chart == side))
    neck = body[field]["neck"]
    [x, y, z0] = neck
    phi = k * 7.5 * rad
    ray = [sense * :math.sin(phi), 0, sense * :math.cos(phi)]

    eye =
      add(
        [x, y + 0.13, z0],
        PublicSituationMachineTurnZero.Workshop.MaterialRibbon.scale(ray, 0.055)
      )

    p = &CardRelationings.point(&1, side)
    assert norm(sub(p.(eye), r.eye)) < 1.0e-9
    assert norm(sub(r.signed_direction, sub(p.(add(eye, ray)), p.(eye)))) < 1.0e-9
    assert r.lower == p.(body[field]["hip"])
    assert r.pivot == p.(neck)
    t = (mid - List.last(eye)) / List.last(ray)
    hit = add(eye, PublicSituationMachineTurnZero.Workshop.MaterialRibbon.scale(ray, t))
    assert norm(sub(p.(hit), r.incidence.point)) < 1.0e-9
    assert r.incidence.forward == t > 0

    assert r.incidence.inside ==
             (hd(hit) >= xl and hd(hit) <= xr and Enum.at(hit, 1) >= yl and Enum.at(hit, 1) <= yr)

    refute r.incidence.inside and r.incidence.forward

    if abs(k) == 2 do
      op = if k > 0, do: "push", else: "pull"

      assert {:error, :outside_head_regard} =
               RoomFromHere.change(trial, trial.revision, {:head_regard, side, op})
    end
  end

  restored = trial |> act.("A", "return") |> act.("B", "return")
  assert HeadRegard.read(restored.head_regard) == ref
end

IO.inspect({:head_grid, 25, ref.glass, ref.light, Enum.map(ref.sides, & &1.incidence)})
