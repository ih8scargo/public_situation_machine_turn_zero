# Detached synthetic probe. Fixture adapted from Gobbs b3f8ada3, witness.exs.
import ExUnit.Assertions
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon

alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  EmbodiedRegarding,
  InauguralComingAboard,
  ResponsiveApproach,
  FurnishingSurface,
  TheatreStanding,
  SameMaterialSource,
  SameMaterialCourse,
  HelicalNext,
  NinthPerch,
  TraversalingPurchase,
  Computatorium,
  RoundaboutRegarding,
  ProjectioningManifold
}

make_course = fn holding, third_turn ->
  command = fn cards, operation, params ->
    {:ok, next} = CardMotor.command(cards, :ft, operation, Map.put(params, "holding", holding))
    next
  end

  door = InauguralComingAboard.prepared()
  [_, pocket | _] = InauguralComingAboard.pockets(door)

  {:ok, prospect} =
    InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

  seated =
    CardMotor.initial()
    |> command.("inaugural_seat", %{})
    |> command.("inaugural_within", %{"direction" => 1})
    |> command.("inaugural_rooming", %{"door" => door})
    |> command.("inaugural_confirm", %{"lock" => prospect})
    |> command.("ordinary_aboard", %{})

  file = %{
    "path" => ["garden"],
    "descriptor" => %{"id" => "fixture-" <> holding, "revision" => "fixture-revision"}
  }

  draft = fn cards, index ->
    cards
    |> command.("ordinary_text", %{
      "draft_source" => file,
      "text" => "R origin #{holding} · #{index}",
      "turn" => to_string(index)
    })
    |> command.("ordinary_square", %{"index" => 3})
  end

  open = fn cards, attrs ->
    plan = FurnishingSurface.ordinary_proposal(cards, attrs["bearing"])
    command.(cards, "surface_open", Map.put(attrs, "token", FurnishingSurface.token(cards, plan)))
  end

  prepared = draft.(seated, 0)

  pointed =
    command.(prepared, "ordinary_regarding", %{
      "occasion" => FurnishingSurface.ordinary_occasion(prepared),
      "action" => "point",
      "along" => 0,
      "pivot" => 0
    })

  first = open.(pointed, %{})
  second = first |> draft.(1) |> open.(%{})
  inspected = command.(second, "inspect_whole_framing", %{})

  observe = fn current, op, args ->
    from = get_in(current, ["native", "A"])
    toward = ResponsiveApproach.command(from, op, args)

    command.(current, "observe", %{
      "thing" => "Responsive Gallery · " <> op,
      "reading" => %{"from" => from, "toward" => toward}
    })
  end

  third =
    inspected
    |> observe.("return", %{})
    |> observe.("arrive", %{"id" => door})
    |> draft.(2)

  bearing = TheatreStanding.current_turn(second)["bearing"] + third_turn
  plan = FurnishingSurface.ordinary_proposal(third, bearing)
  token = FurnishingSurface.token(third, plan)

  {:error, _} =
    CardMotor.command(third, :ft, "surface_open", %{
      "token" => token,
      "bearing" => bearing,
      "framing" => "whole",
      "holding" => "foreign"
    })

  current = open.(third, %{"bearing" => bearing, "framing" => "whole"})

  {:error, _} =
    CardMotor.command(current, :ft, "surface_open", %{
      "token" => token,
      "bearing" => bearing,
      "framing" => "whole",
      "holding" => holding
    })

  next = draft.(current, 3)
  prepared_next = FurnishingSurface.ordinary_proposal(next)
  true = prepared_next["from"] == TheatreStanding.current_turn(current)["index"]
  true = TheatreStanding.current_turn(next) == TheatreStanding.current_turn(current)
  {current, next}
end

a = make_course.("fixture-A", -1.25)
b = make_course.("fixture-B", -2.5)

for {{current, next}, {other, foreign_next}} <- [{a, b}, {b, a}] do
  turn = TheatreStanding.current_turn(current)
  owner = turn["ship"]
  %{binding: local} = SameMaterialSource.read(current)
  %{binding: foreign} = SameMaterialSource.read(other)
  refute local.term == foreign.term
  assert is_nil(SameMaterialCourse.read(current, "B", foreign.token, 3))

  for base <- [current, next], along <- [-1, 0], degrees <- [0, 45, 90] do
    params = %{
      "action" => "point",
      "along" => along,
      "pivot" => degrees,
      "holding" => owner,
      "occasion" => FurnishingSurface.ordinary_occasion(base)
    }

    {:ok, pointed} = CardMotor.command(base, :ft, "ordinary_regarding", params)
    plan = FurnishingSurface.ordinary_proposal(pointed)
    prospect = FurnishingSurface.read(pointed)["prospect"]

    IO.inspect(
      {owner, base == current, along, degrees, plan["bearing"], plan["apertureOffice"],
       FurnishingSurface.ordinary_ready?(pointed, plan), prospect["optical"]["monitorThrough"]}
    )

    assert TheatreStanding.current_turn(pointed) == turn
    assert {:error, _} = CardMotor.command(pointed, :ft, "ordinary_regarding", params)

    assert {:error, _} =
             CardMotor.command(base, :ft, "ordinary_regarding", %{
               params
               | "occasion" => FurnishingSurface.ordinary_occasion(foreign_next)
             })

    ret = %{
      "action" => "return",
      "occasion" => FurnishingSurface.ordinary_occasion(pointed),
      "holding" => owner
    }

    {:ok, back} = CardMotor.command(pointed, :ft, "ordinary_regarding", ret)
    assert is_nil(FurnishingSurface.read(back)["prospect"])
    assert TheatreStanding.current_turn(back) == turn

    assert plan["pocket"] ==
             Enum.at(InauguralComingAboard.pockets("ROOMING/01"), along + 1)["key"]

    if degrees == 90,
      do:
        assert_in_delta(
          plan["bearing"],
          if(along == 0, do: 50.304485530, else: 49.902656109),
          1.0e-9
        )

    assert plan["from"] == 3 and prospect["turn"] == 3
    assert prospect["revision"] == plan["draftDigest"]
    assert prospect["optical"]["directedReceiving"]
    refute prospect["optical"]["monitorThrough"]
    assert FurnishingSurface.ordinary_ready?(pointed, plan) == (base == next and along == 0)
    assert is_nil(InauguralComingAboard.successor_candidate(pointed))

    for bad <- [
          %{params | "pivot" => -1},
          %{params | "pivot" => 91},
          %{params | "along" => 1},
          Map.put(params, "address", [2, 0]),
          Map.delete(params, "occasion")
        ] do
      assert {:error, _} = CardMotor.command(base, :ft, "ordinary_regarding", bad)
    end

    tok = FurnishingSurface.token(pointed, plan)
    req = %{"holding" => owner, "token" => tok}

    assert {:error, _} =
             CardMotor.command(pointed, :ft, "surface_open", %{req | "holding" => "other"})

    assert {:error, _} = CardMotor.command(back, :ft, "surface_open", req)

    if base == current or along == -1 do
      assert {:error, _} = CardMotor.command(pointed, :ft, "surface_open", req)
    end

    if base == current and degrees == 90 do
      state = fn cards, op, attrs ->
        {:ok, c} = CardMotor.command(cards, :ft, op, Map.put(attrs, "holding", owner))
        c
      end

      staged =
        pointed
        |> state.("ordinary_text", %{
          "draft_source" => FurnishingSurface.read(next)["draftSource"],
          "text" => "new local source " <> owner,
          "turn" => "3"
        })
        |> state.("ordinary_square", %{"index" => 3})

      ready = FurnishingSurface.ordinary_proposal(staged)
      assert TheatreStanding.current_turn(staged) == turn
      assert {:error, _} = CardMotor.command(staged, :ft, "surface_open", req)
      fresh = FurnishingSurface.token(staged, ready)

      result =
        CardMotor.command(staged, :ft, "surface_open", %{"token" => fresh, "holding" => owner})

      assert FurnishingSurface.ordinary_ready?(staged, ready)
      {:ok, advanced} = result
      t4 = TheatreStanding.current_turn(advanced)
      assert t4["index"] == 4 and t4["ship"] == owner and t4["aperture"] == plan["pocket"]
      assert t4["plane"] == ready["plane"] and t4["bearing"] == plan["bearing"]

      assert Enum.take(advanced["traversaling_purchase"]["turns"], 3) ==
               current["traversaling_purchase"]["turns"]

      assert is_nil(SameMaterialSource.read(advanced)) == (along == -1)

      assert {:error, _} =
               CardMotor.command(advanced, :ft, "surface_open", %{
                 "token" => fresh,
                 "holding" => owner
               })

      again = FurnishingSurface.ordinary_proposal(advanced)

      assert again["from"] == 4 and again["apertureOffice"] == "retained" and
               again["plane"] == t4["plane"]

      assert t4["reciprocalSuccession"]["revision"] == ready["draftDigest"]

      IO.inspect(
        {:next, again["from"], again["apertureOffice"], again["bearing"], t4["plane"]["center"],
         t4["reciprocalSuccession"]["revision"] == ready["draftDigest"]}
      )

      missing =
        pointed
        |> state.("ordinary_text", %{"text" => "new unbound local probe", "turn" => "3"})
        |> state.("ordinary_square", %{"index" => 3})

      mp = FurnishingSurface.ordinary_proposal(missing)
      assert is_nil(FurnishingSurface.read(missing)["draftSource"])

      {:ok, blank} =
        CardMotor.command(missing, :ft, "surface_open", %{
          "token" => FurnishingSurface.token(missing, mp),
          "holding" => owner
        })

      assert TheatreStanding.current_turn(blank)["index"] == 4
      assert is_nil(SameMaterialSource.read(blank))
    end
  end
end

ref = HelicalNext.reference()
alias PublicSituationMachineTurnZero.Architecture.NeedleMixingRegarding
near = fn v, w -> assert norm(sub(v, w)) < 1.0e-9 end

rot = fn p, o, k, degrees ->
  d = sub(p, o)
  t = degrees * :math.pi() / 180
  c = :math.cos(t)
  add(o, add(scale(k, (1 - c) * dot(k, d)), add(scale(d, c), scale(cross(k, d), :math.sin(t)))))
end

medium = TraversalingPurchase.medium()
axis = medium["gimbalizing"]["axis"]
s = medium["sacral"]
near.(axis, [0, -1, 0])
near.(s, [3, 1.10, -3.175])
assert length(ref.stations) == 17
assert is_nil(ref.mounted_wheel)
assert is_nil(ref.gauge_station_binding)
assert is_nil(ref.opening.mounted_boundary)
assert length(ResponsiveApproach.source()["doors"]) == 8
assert length(InauguralComingAboard.pockets("ROOMING/01")) == 2
assert InauguralComingAboard.pockets("ROOMING/04") == []
assert is_nil(ResponsiveApproach.rooming("ROOMING/14"))
base = ResponsiveApproach.initial()
table = ResponsiveApproach.table_section(base, nil)
near.(table.point, [6, 3.02, -2])
near.(table.axis, [1, 0, 0])
seam = ProjectioningManifold.reliable()["seam"]
mid = scale(add(hd(seam), List.last(seam)), 0.5)
near.(mid, [3, 2.4, -1])
down = NinthPerch.read().optics.upper_inherited
refute down.through
out = Computatorium.axes().out
near.(out, unit([0, 1, 1]))
near.(unit(sub(down.toward, down.from)), unit([0, -1, 1]))
assert abs(dot(out, unit(sub(down.toward, down.from)))) < 1.0e-9

for side <- ~w(A B) do
  p = &CardRelationings.point(&1, side)
  v = &sub(p.(&1), p.([0, 0, 0]))
  basis = NeedleMixingRegarding.terminal_orientation(side)
  assert basis.angular_interchange == :refused
  assert basis.over_across.degrees == 135 and basis.roll.degrees == 180
  near.(basis.over_across.bearing, v.(unit([-1, 1, 0])))

  for {x, y} <- Enum.zip(basis.roll.start, basis.roll.toward) do
    near.(rot.(x, [0, 0, 0], List.last(basis.roll.start), 180), y)
  end

  for angle <- [0, 45, 90, 180] do
    body = EmbodiedRegarding.read(angle, "monitorPlane", nil, side)
    eye = p.([3, 1.63, -3])
    near.(body["eye"]["origin"], rot.(eye, p.(s), v.(axis), angle))
    near.(rot.(body["eye"]["origin"], p.(s), v.(axis), -angle), eye)
  end

  rail = RoundaboutRegarding.read(ref.roundabout, side)

  assert is_nil(rail.junction.finite_entry) and is_nil(rail.junction.support) and
           is_nil(rail.occupation.roller_feet)

  near.(rail.junction.signed_offset, v.([10.1, 1.96, 0.38]))
  pivot = p.([3, 0, -3])
  rise = v.([0, 0.125, 0])

  for [a, b] <- Enum.chunk_every(ref.stations, 2, 1, :discard) do
    assert b.degrees - a.degrees == 45
    near.(add(rot.(p.(a.point), pivot, v.([0, 1, 0]), 45), rise), p.(b.point))
    near.(rot.(sub(p.(b.point), rise), pivot, v.([0, 1, 0]), -45), p.(a.point))
  end

  near.(sub(p.(List.last(ref.stations).point), p.(hd(ref.stations).point)), scale(rise, 16))
  k = v.(table.axis)
  near.(rot.(p.([5, 2.4, -5]), p.(mid), k, -90), p.([5, -1.6, -1]))

  for angle <- [45, 90] do
    tipped = ResponsiveApproach.command(base, "tip-table", %{"delta" => angle})
    assert ResponsiveApproach.command(tipped, "tip-table", %{"delta" => -angle}) == base

    for {x, y} <- Enum.zip(table.path, ResponsiveApproach.table_section(tipped, nil).path) do
      near.(rot.(p.(x), p.(table.point), k, angle), p.(y))
      near.(rot.(p.(y), p.(table.point), k, -angle), p.(x))
    end
  end

  # Adverse composition only. Equal opposite angles on separate lines.
  for x <- Enum.map([s, mid, table.point | table.path], p) do
    y = rot.(rot.(x, p.(mid), k, -90), p.(table.point), k, 90)
    other = rot.(rot.(x, p.(table.point), k, 90), p.(mid), k, -90)
    near.(sub(other, x), v.([0, -1.62, 0.38]))
    assert_in_delta norm(sub(y, other)), 2.353210573, 1.0e-9
    near.(sub(y, x), v.([0, -0.38, -1.62]))
    near.(rot.(rot.(y, p.(table.point), k, -90), p.(mid), k, 90), x)
  end

  IO.inspect({side, rail.junction.signed_offset, v.([0, -0.38, -1.62])})
end

IO.inspect(
  {:room, ResponsiveApproach.rooming("ROOMING/01")["table"],
   ResponsiveApproach.rooming("ROOMING/04")["bearing"]}
)

IO.inspect(
  {:radius, Enum.min_max(Enum.map(table.path, &norm(sub(&1, table.point)))), length(table.path)}
)

IO.inspect({:rim, Enum.take(table.path, 2)})
# A sphere around the pivot bounds each rim chord at every angle.
room =
  ResponsiveApproach.command(base, "arrive", %{"id" => "ROOMING/01"})
  |> ResponsiveApproach.rooming_section()

for {name, r} <- [world: nil, room01: room] do
  tab = ResponsiveApproach.table_section(base, r)
  [x, _, _] = tab.point
  nearest = [max(1, min(5, x)), 2.4, -1]
  distance = norm(sub(nearest, tab.point))
  radius = Enum.max(Enum.map(tab.path, &norm(sub(&1, tab.point))))
  assert_in_delta radius, 1.5, 1.0e-9
  assert distance > radius
  IO.inspect({name, distance, radius, distance - radius})
end
