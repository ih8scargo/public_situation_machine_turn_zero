# Independent inspection only, 40d32ff2. No Repo, service, second Motor or write.
import ExUnit.Assertions

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [norm: 1, sub: 2, add: 2, scale: 2]

alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  TheatreStanding,
  TraversalingPurchase,
  Computatorium
}

m = CardMotor.initial()

alias PublicSituationMachineTurnZero.Architecture.{
  InauguralComingAboard,
  ResponsiveApproach,
  HelicalNext,
  AtRestGlass
}

cmd = fn s, r, k, d ->
  assert {:ok, t} = CardMotor.command(s, r, k, d)
  assert t["sequence"] == s["sequence"] + 1
  assert hd(t["events"])["consequential"] == false
  t
end

for {role, side, other, label} <- [{:ft, "A", "B", "here"}, {:tf, "B", "A", "across"}] do
  sign = &CardRelationings.point(&1, side)
  from = CardMotor.view(m, side).from
  assert from.seat == TraversalingPurchase.medium()["seat"]
  assert from.purchase == TraversalingPurchase.medium()["sacral"]
  refute from.eye == CardMotor.view(m, other).from.eye

  for i <- 0..8 do
    l = CardMotor.face(i, side)["paths"]
    r = CardMotor.face(i + 1, side)["paths"]
    assert List.last(l) == Enum.at(r, 5)

    for {p, q} <- Enum.take(Enum.zip(l, r), 5) do
      assert List.last(p) == hd(q)
      assert sign.(List.last(p)) == sign.(hd(q))
    end
  end

  for order <- [0..9, 9..0//-1] do
    finish =
      Enum.reduce(order, m, fn n, s ->
        c = cmd.(s, role, "card", %{"ordinal" => n})
        v = CardMotor.view(c, side)
        card = v.card
        assert card["id"] == "eighteenth:configuration/#{label}/#{n}"
        assert hd(c["events"])["reference"] == card["id"]
        assert v.counterpart["returnTo"] == card["id"]
        assert card["returnTo"] == v.counterpart["id"]
        assert card["paths"] == v.counterpart["paths"]
        assert card["boundary"] == [n, n + 1]
        assert v.previous == if(n > 0, do: CardMotor.face(n - 1, side), else: nil)
        assert v.from == from and v.authority == "HELD"
        assert v.cob.upon == hd(hd(card["paths"]))
        assert_in_delta norm(sub(v.cob.upon, v.cob.toward)), 0.5, 1.0e-9
        assert_in_delta card["profile"]["width"], 0.12, 1.0e-9
        assert_in_delta card["profile"]["thickness"], 0.02, 1.0e-9

        for point <- Enum.concat(card["paths"]) do
          assert norm(sub(point, CardRelationings.native_point(sign.(point), side))) < 1.0e-9
        end

        refute v.cob.upon == v.from.seat

        if n < 9 do
          next = cmd.(c, role, "next", %{})
          assert hd(next["events"])["reading"]["fromFace"] == card["id"]
          assert next["ordinal"] == n + 1
        else
          assert {:error, _} = CardMotor.command(c, role, "next", %{})
        end

        looked = cmd.(c, role, "regard", %{"delta" => 15})
        assert looked["views"][other] == c["views"][other]
        assert CardMotor.view(looked, side).regarding.bearing != v.regarding.bearing
        restored = cmd.(looked, role, "return", %{})
        assert restored["ordinal"] == n
        assert restored["views"] == c["views"]
        assert CardMotor.cob_paths(CardMotor.view(restored, side)) == CardMotor.cob_paths(v)
        assert is_nil(TheatreStanding.current_turn(restored))
        assert restored["piece"] == m["piece"] and restored["reservation"] == m["reservation"]
        assert {:error, _} = CardMotor.command(c, role, "card", %{"ordinal" => 10})
        assert {:error, _} = CardMotor.command(c, role, "acquire", %{})
        available = CardRelationings.available(n, side, nil)
        assert "fashion" in available == (side == "A" and n in [0, 2, 3, 5])
        assert "file" in available == (side == "A" and n == 9)
        restored
      end)

    IO.inspect({side, order, finish["sequence"], finish["ordinal"]})
  end
end

alias PublicSituationMachineTurnZero.Architecture.{AtRestRestep, FurnishingSurface}
door = InauguralComingAboard.prepared()
[first | _] = InauguralComingAboard.pockets(door)

{:ok, lock} =
  InauguralComingAboard.prospect(door, first["key"], [0, 0], ResponsiveApproach.initial())

for dir <- [-1, 1] do
  circle =
    for n <- 0..12,
        do: [
          275 + 80 * :math.cos(n * :math.pi() / 6),
          272 + dir * 80 * :math.sin(n * :math.pi() / 6)
        ]

  assert InauguralComingAboard.signed_swirl(circle, [275, 272]) == dir

  locked =
    Enum.reduce(
      [
        {"inaugural_seat", %{}},
        {"inaugural_within", %{"direction" => dir}},
        {"inaugural_rooming", %{"door" => door}},
        {"inaugural_confirm", %{"lock" => lock}}
      ],
      m,
      fn {op, d}, s -> cmd.(s, :ft, op, Map.put(d, "holding", "personal")) end
    )

  assert is_nil(TheatreStanding.current_turn(locked))
  assert {:error, _} = CardMotor.command(m, :tf, "inaugural_seat", %{"holding" => "personal"})

  IO.inspect(
    {:approach, dir, locked["ordinal"], locked["sequence"],
     locked["inaugural_coming_aboard"]["holding"]}
  )
end

assert AtRestRestep.upper_sweep?([300, 60], [302, 120])
refute AtRestRestep.upper_sweep?([302, 120], [300, 60])

assert {:error, _} =
         AtRestRestep.sweep(nil, m, nil, nil, %{
           "face" => "A",
           "from" => [300, 60],
           "toward" => [302, 120]
         })

# Separately elected native computational receipt.
pilot = cmd.(m, :ft, "ordinary_aboard", %{"holding" => "personal"})

{:ok, draft} =
  CardMotor.command(pilot, :ft, "ordinary_text", %{"text" => "Seat witness", "turn" => "0"})

assert draft["sequence"] == pilot["sequence"]
{:ok, ready} = CardMotor.command(draft, :ft, "ordinary_square", %{"index" => 3})
key = FurnishingSurface.token(ready, FurnishingSurface.ordinary_proposal(ready))
step = %{"token" => key, "holding" => "personal"}
{:ok, opened} = CardMotor.command(ready, :ft, "surface_open", step)
receipt = TheatreStanding.current_turn(opened)
assert receipt["index"] == 1
assert {:error, _} = CardMotor.command(opened, :ft, "surface_open", step)
IO.inspect({:elected, opened["sequence"], receipt["reciprocalSuccession"]["revision"]})

for role <- [:ft, :tf], order <- [0..9, 9..0//-1] do
  side = CardMotor.side(role)

  Enum.reduce(order, opened, fn n, s ->
    here = cmd.(s, role, "card", %{"ordinal" => n})
    assert CardMotor.view(here, side).account["turn"] == here["sequence"]
    seen = cmd.(here, role, "history", %{"index" => pilot["sequence"]})
    assert CardMotor.view(seen, side).card["ordinal"] == pilot["ordinal"]
    assert {:error, _} = CardMotor.command(here, role, "history", %{"index" => -1})
    restored = cmd.(seen, role, "return", %{})
    assert restored["ordinal"] == n
    assert TheatreStanding.current_turn(restored) == receipt
    assert restored["reservation"] == opened["reservation"]
    assert restored["piece"] == opened["piece"]
    assert restored["views"] == opened["views"]
    restored
  end)
end

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  EncompassingCards,
  VolumetricStanding,
  AtRestAxleSection
}

things = Map.new(AtRestScene.read().things, &{&1.id, &1})

for chart <- ~w(A B), order <- [0..9, 9..0//-1], n <- order do
  card = CardMotor.face(n, chart)

  current = %{
    revision: "bfbf11bb",
    geometry_revision: 1,
    scope: "personal",
    owner_scope: "fixture-" <> chart,
    turn: 1,
    draft_digest: receipt["reciprocalSuccession"]["revision"],
    receiver_revision: ["personal", 1, opened["sequence"]],
    generation: 1
  }

  p =
    Map.new(current, fn {k, v} -> {to_string(k), v} end)
    |> Map.merge(%{
      "ordinal" => n,
      "chart" => chart,
      "source" => card["id"],
      "mode" => "thing",
      "elected" => true
    })

  read = fn params -> EncompassingCards.read(params, current, things) end
  assert {:ok, r} = read.(p)
  assert {:ok, ^r} = read.(%{p | "mode" => "pretending"})
  seat = r.shared_seat
  sign = &CardRelationings.point(&1, chart)
  assert seat.seat == sign.(CardRelationings.source()["seat"])
  assert seat.sacral == sign.(TraversalingPurchase.medium()["sacral"])
  assert seat.table == sign.(Computatorium.registration().optics.finished_table)
  assert seat.perch == sign.(CardMotor.native_subject(CardMotor.face(9, chart))["point"])

  assert seat.hips ==
           Map.new(TraversalingPurchase.medium()["hips"], fn {k, v} -> {k, sign.(v)} end)

  assert seat.turn == 1 and seat.material_delta == 0 and is_nil(seat.supported_join)
  assert seat.signed_up == if(chart == "A", do: [0, 1, 0], else: [0, 0, -1])
  assert seat.from == r.direction.from and seat.toward == r.direction.toward
  assert_in_delta r.measuring.spatial, 0.6, 1.0e-9
  assert_in_delta r.measuring.projected, 0.4914912265734, 1.0e-9

  for {adj, i, endpoint} <- [{seat.previous, n - 1, seat.from}, {seat.next, n + 1, seat.toward}] do
    if i in 0..9 do
      assert adj.id == CardMotor.face(i, chart)["id"]
      assert adj.endpoint_gap == 0 and adj.point == endpoint
    else
      assert is_nil(adj)
    end
  end

  if n == 0 and order.first == 0,
    do: IO.inspect({chart, seat.perch, seat.table, seat.seat, seat.sacral})

  assert r.card == card["id"] and r.native_return_to == card["returnTo"]

  for {x, y} <- Enum.zip(r.measuring.native.path, hd(card["paths"])),
      do: assert(norm(sub(x, y)) < 1.0e-9)

  for {k, v, cause} <- [
        {"elected", false, :missing_election},
        {"owner_scope", "other", :foreign_owner},
        {"scope", "work", :foreign_receiver},
        {"generation", 0, :stale_receiver},
        {"turn", 0, :stale_turn},
        {"draft_digest", "other", :stale_draft},
        {"source", card["returnTo"], :wrong_source}
      ] do
    assert {:error, ^cause} = read.(Map.put(p, k, v))
  end

  assert {:ok, ^r} = read.(p)

  if chart == "A" and order.first == 0,
    do:
      IO.inspect({n, r.thing, r.measuring.spatial, r.measuring.projected, r.measuring.developed})
end

# Center and UP, two distinct entry references.
opt = Computatorium.registration().optics
assert add(opt.structural_table, [0, 1, 0]) == [6, 4, -2]
assert opt.finished_table == [6, 3.02, -2]
assert opt.invariant_camera == [6, 6, -2]
ss = VolumetricStanding.read(m, FurnishingSurface.ordinary_proposal(m), nil)["stringing"]
ax = ss["axialPresentation"]
assert ax["referenceRayThroughBore"]
assert ax["crossing"]["localA"] == [3, 2.4, -1]
assert ax["crossing"]["encompassingXZ"] == [4.5, -2.5]
assert Enum.at(ax["cobThrough"]["a"], 1) == [6, 4, -2]
assert is_nil(ax["embodiedToAxialTransform"]) and is_nil(ax["fittedAssembly"])
assert is_nil(ss["materialStanding"])
assert is_nil(AtRestGlass.paired_arcs(m, "A").acquired)

for side <- ~w(A B) do
  chart = HelicalNext.regarding(HelicalNext.reference(), side)
  assert length(chart.stations) == 17 and is_nil(chart.gauge_station_binding)
  assert is_nil(chart.opening.mounted_boundary)

  for station <- chart.stations do
    assert station.degrees == station.index * 45
    assert norm(sub(station.point.a, station.point.inverse)) < 1.0e-9
  end

  up = if side == "A", do: [0, 0.125, 0], else: [0, 0, -0.125]
  assert norm(sub(chart.station_step.up, up)) < 1.0e-9
end

# Conditional whole lower face, counterrotated to keep native UP.
stock = Computatorium.native_world()["stock"]
coupon = AtRestAxleSection.read()
assert coupon.stock == stock["cb:square-axle"]
assert_in_delta (coupon.bore - coupon.width) / 2, 0.04, 1.0e-10
assert coupon.inverse_residual < 1.0e-9
assert coupon.stock["bounds"] == [[2.94, 0, -3.06], [3.06, 0.94, -2.94]]
assert stock["cb:seat-back"]["bounds"] == [[2.65, 1.1, -3.4], [3.35, 1.75, -3.34]]

things =
  Jason.decode!(
    File.read!("docs/architecture/inspectioning/one-working-machine/composition.json")
  )["things"]

four = Enum.find(things, &(&1["id"] == "quadrangling"))
pivot = [3, 2.4, -3]
assert sub(four["anchor"], pivot) == [1.5, 1.6, 0.5]
corners = Enum.uniq(Enum.concat(four["paths"]))
assert length(corners) == 8
assert Enum.all?(corners, fn c -> Enum.map(sub(c, four["anchor"]), &abs/1) == [2, 2, 2] end)
radius = :math.sqrt(2.81)
assert -5 + radius < -3.06 and -5 + radius < -2.90
assert -1 + 0.5 > -2.94
contact = fn h -> :math.acos((h - 0.4) / radius) - :math.atan2(0.5, 1.6) end

for height <- [1.75, 0.94, 0.16, 0.12, 0] do
  angle = contact.(height)

  center =
    add(
      pivot,
      PublicSituationMachineTurnZero.Workshop.RoomRibbon.rotate(
        sub(four["anchor"], pivot),
        [1, 0, 0],
        angle
      )
    )

  assert_in_delta Enum.at(center, 1) - 2, height, 1.0e-10
  assert abs(List.last(center) + 3.34) < 2
  IO.inspect({height, angle * 180 / :math.pi(), center})
end

assert_in_delta 16 - coupon.width * coupon.width, 15.9856, 1.0e-10

assert_in_delta norm(sub(add(opt.structural_table, scale([0, 1, 0], 1)), opt.finished_table)),
                0.98,
                1.0e-10

# One pivot at a time. Display compression acts only on projected offsets.
for {role, side} <- [{:ft, "A"}, {:tf, "B"}] do
  v = CardMotor.view(m, side)
  ray = cmd.(m, role, "regard", %{"delta" => 15})
  seat = cmd.(m, role, "waist", %{"delta" => 90})
  assert CardMotor.view(seat, side).regarding.bearing == v.regarding.bearing
  assert CardMotor.view(ray, side).optics["waist"] == v.optics["waist"]
  assert CardMotor.view(seat, side).from == v.from
  assert CardMotor.view(ray, side).from == v.from
  assert is_nil(TheatreStanding.current_turn(seat))
  assert is_nil(TheatreStanding.current_turn(ray))
  path = Enum.map(HelicalNext.reference().stations, & &1.point)
  projected = CardMotor.project(path, side, v)
  distant = cmd.(m, role, "distance", %{"delta" => 0.25})
  smaller = CardMotor.project(path, side, CardMotor.view(distant, side))

  for {[x, y], [u, w]} <- Enum.zip(projected, smaller) do
    assert_in_delta u - 300, 0.8 * (x - 300), 1.0e-9
    assert_in_delta w - 320, 0.8 * (y - 320), 1.0e-9
  end

  assert CardMotor.cob_paths(v) == CardMotor.cob_paths(CardMotor.view(distant, side))
  assert is_nil(TheatreStanding.current_turn(distant))
end
