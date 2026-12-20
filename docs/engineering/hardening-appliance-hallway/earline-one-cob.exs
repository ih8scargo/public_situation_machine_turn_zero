# Detached inspection. Acquisition setup from test/cr089_test.exs at 40d32ff2.
import ExUnit.Assertions
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon

alias PublicSituationMachineTurnZero.Architecture.{
  CardRelationings,
  CardMotor,
  FurnishingSurface,
  TheatreStanding,
  SameMaterialSource,
  AtRestTableGauge,
  CollarRegistration,
  Computatorium
}

make = fn owner, second, delta, address ->
  cmd = fn cards, op, attrs ->
    {:ok, next} = CardMotor.command(cards, :ft, op, Map.put(attrs, "holding", owner))
    next
  end

  alias PublicSituationMachineTurnZero.Architecture.{InauguralComingAboard, ResponsiveApproach}
  door = InauguralComingAboard.prepared()
  [_, pocket | _] = InauguralComingAboard.pockets(door)

  {:ok, prospect} =
    InauguralComingAboard.prospect(door, pocket["key"], address, ResponsiveApproach.initial())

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
    "descriptor" => %{"id" => "synthetic", "revision" => owner}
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

  next = draft.(first, second, 1)
  bearing = TheatreStanding.current_turn(first)["bearing"] + delta
  proposal = FurnishingSurface.ordinary_proposal(next, bearing)

  current =
    cmd.(next, "surface_open", %{
      "token" => FurnishingSurface.token(next, proposal),
      "bearing" => bearing
    })

  opened = current
  receipt = TheatreStanding.current_turn(opened)
  %{binding: binding} = SameMaterialSource.read(opened)
  {opened, receipt, binding, first}
end

a = make.("alpha", "R SECOND · synthetic String", -1.25, [0, 0])
b = make.("beta", "B SECOND · synthetic String", 1.25, [0, 0])
c = make.("gamma", "C SECOND · synthetic String", 1.25, [0.25, -0.25])

alias PublicSituationMachineTurnZero.Architecture.{
  ConjointTurnRegard,
  RetainedFifth,
  ConjointZero,
  HelicalNext,
  NinthPerch,
  TraversalingPurchase
}

z =
  ConjointZero.regard(
    TraversalingPurchase.medium(),
    HelicalNext.reference(),
    NinthPerch.read(),
    %{folder: %{"id" => "personal"}},
    nil,
    "A"
  )

alias PublicSituationMachineTurnZero.Architecture.{
  InscriptionResolution,
  ProjectioningLaw,
  ProjectioningManifold
}

offset = PublicSituationMachineTurnZero.Workshop.ThreeFourStudy.model(0, false, true, 360)

workshop = %{
  id: offset.id,
  material: offset.points,
  source: "ThreeFourStudy.model/4 · v9 · native zero bend"
}

catalogue = ProjectioningLaw.catalogue(InscriptionResolution.letters())
near = fn v, w -> assert norm(sub(v, w)) < 1.0e-9 end
%{left_hip: l, right_hip: r, sacral: s} = z.lower.bodily
near.(s, [3, 1.10, -3.175])
assert_in_delta norm(sub(l, r)), 0.35, 1.0e-9
IO.inspect({:triangle, l, r, s, norm(cross(sub(l, s), sub(r, s))) / 2})
q = :math.sqrt(2)
axes = Computatorium.axes()
near.(axes.out, [0, 1 / q, 1 / q])
# Closed form independent of the producer's determinant computation.
coef = fn [x, y, z] -> [x, y - z, q * z] end

for {{cards, t, binding, first}, {other, _, other_binding, _}} <- [{a, b}, {b, a}, {c, a}] do
  owner = t["ship"]
  road = FurnishingSurface.acquired_road(t)
  path = road["path"]
  ht = t["reciprocalSuccession"]["headTail"]
  tail = ht["tail"]
  head = ht["head"]["projected"]
  prev = FurnishingSurface.acquired_road(TheatreStanding.current_turn(first))
  refute binding.term == other_binding.term
  refute road["registration"] == other_binding.road["registration"]
  assert is_nil(AtRestTableGauge.treadmill_course(other, owner, "forward"))
  assert is_nil(AtRestTableGauge.treadmill_course(cards, owner, "sideways"))
  assert is_nil(AtRestTableGauge.treadmill_course(cards, owner <> "-foreign", "reverse"))

  for bad <- [
        nil,
        %{},
        "x",
        String.upcase(road["registration"]),
        String.duplicate("0", 64),
        prev["registration"],
        other_binding.road["registration"]
      ] do
    wrong =
      put_in(
        cards,
        [
          "traversaling_purchase",
          "turns",
          Access.at(-1),
          "reciprocalSuccession",
          "road",
          "registration"
        ],
        bad
      )

    assert is_nil(SameMaterialSource.read(wrong))

    for dir <- ~w(forward reverse),
        do: assert(is_nil(AtRestTableGauge.treadmill_course(wrong, owner, dir)))
  end

  m = Computatorium.ordinary_road_measures(road)
  [table, cob] = m.cob.rise
  near.(table, [6, 3, -2])
  near.(cob, [6, 4, -2])
  near.(hd(m.cob.prospective), cob)
  assert_in_delta norm(sub(List.last(m.cob.prospective), cob)), 0.5, 1.0e-9
  delta = sub(List.last(path), hd(path))
  [_, up, out] = coef.(delta)

  IO.inspect(
    {owner, t["bearing"], t["address"], delta, coef.(delta), m.cob.prospective, ht["nextTurn"],
     dot(head["direction"], tail["direction"])}
  )

  for side <- ~w(A B) do
    p = &CardRelationings.point(&1, side)
    v = fn [x, y, z] = d -> if side == "A", do: d, else: [x, z, -y] end
    e = v.(axes.across)
    u = v.(axes.up)
    o = v.(axes.out)
    assert_in_delta dot(e, cross(u, o)), 1 / q, 1.0e-9

    for pt <- [s, l, r, table, cob, head["point"], tail["point"] | path] do
      near.(CardRelationings.native_point(p.(pt), side), pt)
      near.(sub(p.(pt), p.([0, 0, 0])), v.(pt))
    end

    solve = fn d ->
      [x, y, z] = coef.(d)
      near.(add(scale(e, x), add(scale(u, y), scale(o, z))), v.(d))
    end

    solve.(delta)
    actual = ConjointTurnRegard.read(cards, side, workshop, catalogue).succession
    assert actual.turn == 2 and actual.revision == binding.term
    assert_in_delta actual.up_by, up, 1.0e-9
    assert_in_delta actual.out_by, out, 1.0e-9
    assert is_nil(actual.oag.arrival)
    f = RetainedFifth.read(cards, t, side)
    [origin, target] = f.purchase["pointingable"]["outComparison"]
    near.(sub(target, origin), scale(o, 0.5))
    collar = CollarRegistration.acquired(cards["traversaling_purchase"]["turns"], t, side)
    [xt, yt] = collar["xtTowardYt"]
    assert [yt, xt] == collar["ytToXt"]
    near.(sub(yt, xt), scale(u, 6))
    [little, there] = collar["ytTowardYt"]
    near.(sub(there, little), scale(u, 6))
    near.(xt, p.(tail["point"]))
    near.(xt, p.(head["toward"]))
    near.(tail["charts"][side]["direction"], v.(tail["direction"]))
    plane = Enum.map(t["plane"]["corners"], p)

    for start <- [head["point"], tail["from"]] do
      toward = sub(xt, p.(start))

      for sign <- [1, -1] do
        hit = ProjectioningManifold.incidence(plane, p.(start), scale(toward, sign))
        assert hit.inside
        assert_in_delta hit.parameter, sign, 1.0e-9
        near.(hit.point, xt)
      end
    end

    for [i, j] <- [[xt, yt], [p.(head["point"]), xt], [p.(tail["from"]), xt]] do
      d = sub(j, i)
      assert norm(d) > 0
      for k <- 0..8, do: near.(add(i, scale(d, k / 8)), sub(j, scale(d, 1 - k / 8)))
    end

    for dir <- ~w(forward reverse) do
      course = AtRestTableGauge.treadmill_course(cards, owner, dir)
      assert course.source.road_revision == road["registration"]
      accel = if dir == "forward", do: course.settings.working, else: -course.settings.working
      dt = course.tick_seconds

      request = %{
        "distance" => course.drive.distance + accel * dt * dt / 2,
        "velocity" => accel * dt,
        "reverse" => course.drive.reverse
      }

      tick = AtRestTableGauge.treadmill_tick(course, request)

      assert is_nil(
               AtRestTableGauge.treadmill_tick(course, %{
                 request
                 | "reverse" => not course.drive.reverse
               })
             )

      assert is_nil(tick.station_arrival)
      [start, finish | _] = if dir == "forward", do: path, else: Enum.reverse(path)
      motion = scale(unit(sub(finish, start)), abs(accel) * dt * dt / 2)
      solve.(motion)
      near.(p.(tick.realized_pose.origin), add(p.(start), v.(motion)))
      c = tick.displacement_components.ordered
      near.([c.across, c.up_by, c.out_by], coef.(motion))
      if side == "A", do: IO.inspect({dir, motion, coef.(motion)})
    end
  end

  assert TheatreStanding.current_turn(cards) == t
end

IO.inspect(Map.take(ProjectioningManifold.reliable()["here"], ["center", "corners"]))
alias PublicSituationMachineTurnZero.Architecture.{AtRestScene, CardThreshold}
IO.inspect(Map.take(CardThreshold.source()["here"], ~w(center basis sacral)))
things = AtRestScene.read().things
two = PublicSituationMachineTurnZero.Architecture.AtRestGlass.read(elem(a, 0)).two
sources = Map.new(things, &{&1.id, &1})
rail = PublicSituationMachineTurnZero.Architecture.AtRestHarbor.read(sources).rail
assert is_nil(rail.acquired_exchange) and is_nil(rail.mounted_route)
assert rail.prepared_front == two["corners"]
cube = rail.prepared_front ++ rail.prepared_back
bounds = fn pts -> Enum.zip_with(pts, &Enum.min_max/1) end

four =
  Jason.decode!(
    File.read!("docs/architecture/inspectioning/one-working-machine/composition.json")
  )["things"]
  |> Enum.find(&(&1["id"] == "quadrangling"))

box = Enum.concat(four["paths"])

for side <- ~w(A B) do
  p = &CardRelationings.point(&1, side)

  limits =
    Enum.zip_with([bounds.(Enum.map(cube, p)), bounds.(Enum.map(box, p))], fn [{l, h}, {lo, hi}] ->
      {lo - l, hi - h}
    end)

  for {lower, upper} <- limits, do: assert(lower <= upper)

  if side == "A" do
    [_, {dy, _}, {_, dz}] = limits
    assert_in_delta dy, 1.37, 1.0e-9
    assert_in_delta dz, -0.4902895651, 1.0e-9
  else
    [_, {_, dy}, {_, dz}] = limits
    assert_in_delta dy, -0.4902895651, 1.0e-9
    assert_in_delta dz, -1.37, 1.0e-9
  end

  IO.inspect({side, bounds.(Enum.map(cube, p)), bounds.(Enum.map(box, p))})
end

for {_, t, _, _} <- [a, b, c] do
  path = FurnishingSurface.acquired_road(t)["path"]

  for axis <- [axes.out, [0, 0, q]] do
    support = fn pts -> Enum.max(Enum.map(pts, &dot(sub(&1, hd(path)), axis))) end
    assert support.(cube) - support.(path) > 1.18
    assert_in_delta support.(path), support.(Enum.reverse(path)), 1.0e-9
    IO.inspect({support.(cube), support.(path), support.(cube) - support.(path)})
  end
end

assert sources["projectioning-crossing"].registration["extent"] == 4
near.(sources["here"].origin, [3, 2.4, -3])
near.(sources["bodily-cob"].origin, [6, 4, -2])
near.(sources["cob"].origin, [3, 6.13, 1.5])
near.(sources["seated-human"].origin, s)
near.(sources["projectioning-crossing"].origin, [3, 1.75, -2.0875])

for {cards, t, binding, _} <- [a, b, c] do
  road = FurnishingSurface.acquired_road(t)
  assert_in_delta road["developed"] / 8, List.last(road["interval"]), 1.0e-9

  wrong =
    put_in(
      cards,
      ["traversaling_purchase", "turns", Access.at(-1), "reciprocalSuccession", "revision"],
      binding.term <> "x"
    )

  assert is_nil(SameMaterialSource.read(wrong))
  assert is_nil(AtRestTableGauge.treadmill_course(wrong, t["ship"], "forward"))
  purchase = PublicSituationMachineTurnZero.Architecture.ClaspedSections.receiving_purchase(t)
  assert is_nil(purchase["throughFit"])
  ca = purchase["charts"]["A"]
  cb = purchase["charts"]["B"]
  assert_in_delta ca["signedDegrees"], cb["signedDegrees"], 1.0e-9

  IO.inspect(
    {:purchase, t["ship"], ca["signedDegrees"], cb["signedDegrees"],
     t["reciprocalSuccession"]["headTail"]["tail"]["precedingBendDegrees"], road["interval"]}
  )
end

# The operating witness names a different TWO than the prepared Harbor rail.
route =
  Jason.decode!(
    File.read!("docs/architecture/inspectioning/one-working-machine/operating-witness.json")
  )["route"]

refute route["actualCourseAuthorized"]
assert is_nil(route["receipt"])
[lo, hi] = route["crossingEnvelope"]
near.(sub(hi, lo), [2, 2, 2])
near.(scale(add(lo, hi), 0.5), route["aperture"])
near.(route["cob"], sources["cob"].origin)
near.(sub(route["cob"], route["aperture"]), scale(axes.out, 2.5 * q))
near.(sub(route["cobAtTable"], route["tableRim"]), axes.up)
near.(sub(route["cobAtTable"], sources["bodily-cob"].origin), [0.9, 0.03, 0])

crossing =
  for x <- [hd(lo), hd(hi)],
      y <- [Enum.at(lo, 1), Enum.at(hi, 1)],
      z <- [List.last(lo), List.last(hi)],
      do: [x, y, z]

for side <- ~w(A B) do
  p = &CardRelationings.point(&1, side)

  limits =
    Enum.zip_with([bounds.(Enum.map(crossing, p)), bounds.(Enum.map(box, p))], fn [
                                                                                    {l, h},
                                                                                    {lo, hi}
                                                                                  ] ->
      {lo - l, hi - h}
    end)

  [{xmin, xmax} | _] = limits
  assert xmin == 0.5 and xmax == 2.5
  IO.inspect({:crossing, side, limits})
end

for {_, t, _, _} <- [a, b, c] do
  road = FurnishingSurface.acquired_road(t)
  path = road["path"]
  chord = norm(sub(List.last(path), hd(path)))
  available = road["developed"] - chord

  for fraction <- [nil, 0, 0.5, 1] do
    check =
      PublicSituationMachineTurnZero.Architecture.AnchoredProjectioning.variance(
        road["developed"],
        chord,
        fraction
      )

    assert check["reciprocalResidual"] < 1.0e-9

    if fraction,
      do: assert_in_delta(check["particular"], fraction * available, 1.0e-9),
      else: assert(is_nil(check["particular"]))
  end

  for axis <- [axes.out, [0, 0, q]] do
    support = fn pts -> Enum.max(Enum.map(pts, &dot(sub(&1, hd(path)), axis))) end
    assert support.(crossing) > support.(path)

    IO.inspect(
      {:beyond, t["ship"], available, support.(crossing), support.(crossing) - support.(path)}
    )
  end
end
