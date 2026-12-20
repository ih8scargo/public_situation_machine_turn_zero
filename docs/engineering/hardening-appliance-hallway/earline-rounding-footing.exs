# Detached inspection. Acquisition setup from test/cr089_test.exs at 40d32ff2.
import ExUnit.Assertions
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon

alias PublicSituationMachineTurnZero.Architecture.{
  CardRelationings,
  CardMotor,
  FurnishingSurface,
  TheatreStanding,
  CollarRegistration,
  Computatorium
}

make = fn owner, number, address ->
  cmd = fn cards, op, attrs ->
    {:ok, next} = CardMotor.command(cards, :ft, op, Map.put(attrs, "holding", owner))
    next
  end

  alias PublicSituationMachineTurnZero.Architecture.{InauguralComingAboard, ResponsiveApproach}
  door = InauguralComingAboard.prepared()
  pocket = Enum.at(InauguralComingAboard.pockets(door), number - 1)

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

  first = seated |> cmd.("ordinary_aboard", %{}) |> draft.("FIRST · " <> owner, 0)

  pointed =
    cmd.(first, "ordinary_regarding", %{
      "occasion" => FurnishingSurface.ordinary_occasion(first),
      "action" => "point",
      "along" => 0,
      "pivot" => 0
    })

  first = open.(pointed)

  {first, cmd, draft, FurnishingSurface.ordinary_proposal(pointed)}
end

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestFootings,
  AtRestScene,
  TransverseCircuit,
  TransverseRegarding,
  TheatreMotor,
  NinthPerch,
  AtRestHarbor
}

alias PublicSituationMachineTurnZero.Workshop.GeometryExploration
alias PublicSituationMachineTurnZero.Architecture.{TwoArrows, ProjectioningManifold}
scene = AtRestScene.read()

alias PublicSituationMachineTurnZero.Architecture.{
  TerminalBearinging,
  ResponsiveApproach,
  ResoundingReadiness
}

reference = Computatorium.reference()
limit = TransverseRegarding.limit()

IO.inspect(
  {:world, scene.theatre.bounds, scene.theatre.contraption, NinthPerch.origin(), reference.seam,
   limit}
)

near = fn a, b -> assert norm(sub(a, b)) < 1.0e-9 end

for {owner, n} <- [{"alpha", 1}, {"beta", 2}] do
  {first, cmd, draft, pre} = make.(owner, n, [0, 0])
  turn = TheatreStanding.current_turn(first)
  rd = FurnishingSurface.acquired_road(turn)
  assert turn["index"] == 1 and turn["ship"] == owner
  assert rd["registration"] == FurnishingSurface.road_registration(pre)["registration"]
  assert is_nil(TerminalBearinging.read(first))
  assert is_nil(TheatreMotor.material_station_rule(first))

  assert {:error, _} =
           CardMotor.command(first, :ft, "ordinary_unbutton", %{
             "turn" => "1",
             "digest" => turn["reciprocalSuccession"]["revision"]
           })

  assert is_nil(ResoundingReadiness.read(first).cloth.fitted_support)
  assert Enum.all?(AtRestFootings.read(first).footings, &(!&1.acquired and !&1.awake))
  assert_in_delta rd["developed"] / 8, List.last(rd["interval"]), 1.0e-9

  for lock <- ~w(from toward), i <- -limit..limit, side <- ~w(A B) do
    at = %{ResponsiveApproach.initial() | bar_scan: i, curvature_lock: lock}
    c = TransverseRegarding.locked_curve(reference, at, pre, side)
    p = &CardRelationings.point(&1, side)
    assert c.antecedent == 0 and c.revision == turn["reciprocalSuccession"]["revision"]
    assert c.returning == Enum.reverse(c.approaching)
    near.(c.held, p.(if(lock == "toward", do: List.last(rd["path"]), else: hd(rd["path"]))))
    assert_in_delta c.road.source_length, rd["developed"], 1.0e-9
    assert_in_delta c.road.unscrolled, abs(i) / limit * rd["developed"], 1.0e-9
    near.(hd(c.road.path), c.held)

    if abs(i) == limit,
      do:
        near.(
          List.last(c.road.path),
          if(lock == "toward", do: hd(c.approaching), else: List.last(c.approaching))
        )

    if i == 0, do: assert(c.approaching == Enum.map(rd["path"], p))
    moved = TransverseRegarding.move_section(reference, at, rd["path"])
    for {x, y} <- Enum.zip(rd["path"], moved.inverse), do: near.(x, y)
  end

  curve =
    TransverseRegarding.locked_curve(
      reference,
      %{ResponsiveApproach.initial() | bar_scan: limit, curvature_lock: "toward"},
      pre,
      "A"
    )

  IO.inspect(
    {:curve, owner, curve.held, curve.degrees, hd(curve.returning), List.last(curve.returning),
     curve.road.source_length, rd["developed"], rd["interval"],
     turn["reciprocalSuccession"]["condition"]},
    limit: 26
  )

  for mode <- [:same, :changed, :offset] do
    along = if mode == :same, do: 0, else: 3 - 2 * n
    address = if mode == :offset, do: [0.25, -0.25], else: [0, 0]

    params = %{
      "occasion" => FurnishingSurface.ordinary_occasion(first),
      "action" => "point",
      "pivot" => 0,
      "along" => along,
      "address" => address
    }

    preview = cmd.(first, "ordinary_regarding", params)
    staged = draft.(if(mode == :same, do: first, else: preview), owner <> " SECOND", 1)
    bearing = turn["bearing"] - 1.25
    plan = FurnishingSurface.ordinary_proposal(staged, bearing)
    open = %{"token" => FurnishingSurface.token(staged, plan), "bearing" => bearing}
    advanced = cmd.(staged, "surface_open", open)
    next = TheatreStanding.current_turn(advanced)
    join = TerminalBearinging.read(advanced)
    m = join.charts["A"]
    direct = FurnishingSurface.ordinary_proposal(preview)

    assert {:error, _} =
             CardMotor.command(preview, :ft, "surface_open", %{
               "holding" => owner,
               "token" => FurnishingSurface.token(preview, direct)
             })

    held = TwoArrows.held(turn)
    closer = TwoArrows.closing_read(plan, held)
    first_close = TwoArrows.closing_read(pre, TwoArrows.held(nil))
    assert is_nil(first_close["end"]) and is_nil(first_close["comparativeEnd"])
    assert is_nil(held["mountedSource"]) and is_nil(closer["end"])
    marker = fn t -> ProjectioningManifold.projected_footing(t["plane"])["receiving"] end
    marker_shift = sub(marker.(next), marker.(turn))
    near.(first_close["line"]["from"], List.last(rd["path"]))
    near.(first_close["line"]["toward"], hd(rd["path"]))
    assert first_close["line"]["domain"] == [0, 1]

    if mode == :same do
      assert is_nil(closer["comparativeEnd"])
      near.(marker_shift, [0.027437513, 0, -0.005232093])
    else
      near.(closer["comparativeEnd"], m.terminal)
    end

    IO.inspect(
      {:arrow, owner, mode, held["direction"], dot(m.translation, held["direction"]),
       marker_shift, dot(marker_shift, held["direction"]), closer["comparativeEnd"],
       first_close["line"]},
      limit: 34
    )

    for side <- ~w(A B) do
      p = &CardRelationings.point(&1, side)
      vector = &sub(p.(&1), p.([0, 0, 0]))

      for d <- [m.translation, marker_shift] do
        assert_in_delta dot(vector.(d), vector.(held["direction"])),
                        dot(d, held["direction"]),
                        1.0e-9
      end
    end

    rr = FurnishingSurface.acquired_road(next)
    collar = CollarRegistration.acquired(advanced["traversaling_purchase"]["turns"], next, "A")

    IO.inspect(
      {owner, mode, m.signed_degrees, m.translation, m.return_residual, collar["ytTowardYt"],
       rr["developed"], Enum.map(rr["path"], &Enum.at(&1, 1))}
    )

    assert TheatreStanding.current_turn(preview) == turn

    back =
      cmd.(preview, "ordinary_regarding", %{
        "occasion" => FurnishingSurface.ordinary_occasion(preview),
        "action" => "return"
      })

    assert TheatreStanding.current_turn(back) == turn
    assert is_nil(FurnishingSurface.read(back)["prospect"])
    assert {:error, _} = CardMotor.command(back, :ft, "ordinary_regarding", params)

    assert {:error, _} =
             CardMotor.command(staged, :ft, "surface_open", Map.put(open, "holding", "other"))

    assert {:error, _} =
             CardMotor.command(advanced, :ft, "surface_open", Map.put(open, "holding", owner))

    assert next["index"] == 2 and next["preceding"] == 1 and next["ship"] == owner
    assert hd(advanced["traversaling_purchase"]["turns"]) == turn

    assert join.head["revision"] == plan["draftDigest"] and
             join.terminal["revision"] == turn["reciprocalSuccession"]["revision"]

    assert join.road.registration == rr["registration"] and
             join.road.registration != rd["registration"]

    assert is_nil(join.mounted_terminal) and is_nil(join.landing_receipt)
    assert is_nil(TerminalBearinging.between("other", turn, next))
    bad = put_in(next, ["reciprocalSuccession", "predecessor", "material"], "stale")
    assert is_nil(TerminalBearinging.between(owner, turn, bad))
    assert AtRestFootings.read(first).footings == AtRestFootings.read(advanced).footings

    for side <- ~w(A B) do
      p = &CardRelationings.point(&1, side)
      tr = join.charts[side]
      near.(tr.terminal, p.(List.last(rd["path"])))
      near.(tr.head, p.(List.last(rr["path"])))
      assert tr.return_residual < 1.0e-9

      [u, v] =
        CollarRegistration.acquired(advanced["traversaling_purchase"]["turns"], next, side)[
          "ytTowardYt"
        ]

      yt = unit(sub(v, u))
      near.(yt, if(side == "A", do: [0, 1, 0], else: [0, 0, -1]))
      assert_in_delta dot(tr.translation, yt), if(mode == :offset, do: -0.05, else: 0), 1.0e-9

      if mode == :same do
        assert_in_delta tr.signed_degrees, -1.25, 1.0e-9
        near.(tr.translation, [0, 0, 0])
        near.(hd(rr["path"]), hd(rd["path"]))
      else
        near.(p.(hd(rr["path"])), tr.terminal)

        if mode == :changed do
          assert abs(tr.signed_degrees) < 1.0e-9

          assert_in_delta dot(sub(p.(Enum.at(rr["path"], 3)), tr.terminal), yt),
                          if(n == 1, do: 0.301345554329, else: -0.301345554329),
                          1.0e-9
        end
      end
    end
  end
end

perch = NinthPerch.read()
frame = GeometryExploration.frame()
assert frame.actual_footings == [] and frame.minimum_capacity == 2
assert frame.capacity_status == :mechanism_unproved
trial = AtRestFootings.read(CardMotor.initial())
assert length(trial.native) == 145
assert trial.interference.reason == :occupied_common_aperture_contact
assert Enum.map(trial.footings, & &1.station) == [12, 24]

for i <- 1..2 do
  f = GeometryExploration.coil(i)
  assert f.status == :candidate_unacquired
  assert hd(f.points) == List.last(f.points) and hd(f.points) == [3, 3, 0]
  assert_in_delta Enum.min(Enum.map(f.points, &Enum.at(&1, 1))), 3 / :math.pow(2, i), 1.0e-9
  [a, b, c, d] = hd(f.sections).corners
  near.(scale(add(a, c), 0.5), f.entrance)
  near.(scale(add(b, d), 0.5), f.entrance)
  for [x, _, _] <- [a, b, c, d], do: assert_in_delta(x, 3, 1.0e-9)
  assert_in_delta norm(sub(b, a)), 0.16, 1.0e-9
  assert_in_delta norm(sub(d, a)), 0.04, 1.0e-9
  assert abs(dot(sub(b, a), sub(d, a))) < 1.0e-9

  IO.inspect(
    {:coil, i, f.material_length,
     Enum.min(for seg <- f.segments, [_, y, _] <- seg.vertices, do: y)}
  )
end

sources = Map.new(scene.things, &{&1.id, &1})
rail = AtRestHarbor.read(sources).rail

assert rail.gate == "PENDING UN-BUTTONING" and is_nil(rail.acquired_exchange) and
         is_nil(rail.mounted_route)

assert perch.optics.eye.through and not perch.optics.five_control.through

for side <- ~w(A B) do
  p = &CardRelationings.point(&1, side)
  eye = p.(perch.optics.eye.from)

  for target <- [perch.eighth_reference, [8.5, 8, 1.5]] do
    hits =
      for face <- perch.aperture do
        hit = ProjectioningManifold.incidence(Enum.map(face, p), eye, sub(p.(target), eye))
        assert hit.parameter > 0 and hit.parameter < 1
        hit
      end

    assert Enum.all?(hits, & &1.inside) == (target == perch.eighth_reference)
    IO.inspect({side, target, Enum.map(hits, & &1.uv)})
  end

  forward = TransverseCircuit.ordinary(side, "forward").legs
  backward = TransverseCircuit.ordinary(side, "reverse").legs
  assert length(forward) == 5

  for {x, y} <- Enum.zip(forward, Enum.reverse(backward)) do
    assert x.id == y.id and x.source == y.source
    near.(x.from, y.toward)
    near.(y.from, x.toward)
    assert x.inverse_residual < 1.0e-9
  end

  gaps = for [x, y] <- Enum.chunk_every(forward, 2, 1, :discard), do: norm(sub(x.toward, y.from))
  assert Enum.all?(gaps, &(&1 > 2))
  IO.inspect({side, :gaps, gaps})
end

alias PublicSituationMachineTurnZero.Workshop.{HereWedging, RoomFromHere}
stair = RoomFromHere.staircase()
assert stair.footing_count == 0 and stair.acquired_turns == 0
assert is_nil(stair.toybox_transform)
assert length(stair.references) == 9 and length(stair.wedges) == 8

for {r, i} <- Enum.with_index(stair.references) do
  near.(r.origin, Enum.at(trial.native, 144 - 18 * i).point)
  refute r.acquired
end

snail = HereWedging.model().snail
refute snail.fits_six_height
IO.inspect({:snail, snail.height_range, snail.sixth_purchase, trial.descent})

for [lo, hi] <- [scene.theatre.bounds, scene.theatre.contraption] do
  center = scale(add(lo, hi), 0.5)

  for side <- ~w(A B) do
    p = &CardRelationings.point(&1, side)
    near.(scale(add(p.(lo), p.(hi)), 0.5), p.(center))
    IO.inspect({:box, side, p.(center), p.(lo), p.(hi)})
  end
end

heights = for face <- snail.faces, [_, y, _] <- face, do: y
assert Enum.max(heights) > 6
IO.inspect({:finite_section_y, Enum.min_max(heights)})
