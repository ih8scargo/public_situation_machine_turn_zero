defmodule EarlineXXV do
  use ExUnit.Case

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestScene,
    AtRestGlass,
    CardMotor,
    CardRelationings,
    ConjointRegard,
    EncompassingCards,
    HelicalNext
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [sub: 2, norm: 1, cross: 2]

  test "same occasion, two charts, reversible course, every source and stale controls" do
    things = Map.new(AtRestScene.read().things, &{&1.id, &1})

    context = %{
      revision: "xxv",
      geometry_revision: 1,
      scope: "here",
      owner_scope: "owner",
      turn: 2,
      draft_digest: "unchanged",
      generation: 4,
      receiver_revision: [2, 3],
      draft_order: 5
    }

    base = Map.new(context, fn {k, v} -> {Atom.to_string(k), v} end)
    read = &EncompassingCards.read(&1, context, things)

    for {side, other} <- [{"A", "B"}, {"B", "A"}] do
      seats =
        for i <- 0..9 do
          own = CardMotor.face(i, side)["id"]
          reciprocal = CardMotor.face(i, other)["id"]
          refute own == reciprocal

          req =
            Map.merge(base, %{
              "ordinal" => i,
              "source" => own,
              "chart" => side,
              "mode" => "thing",
              "elected" => true,
              "line" => %{"from" => own, "return" => reciprocal}
            })

          assert {:ok, r} = read.(req)

          for {key, value, reason} <- [
                {"owner_scope", "other", :foreign_owner},
                {"generation", 3, :stale_receiver},
                {"turn", 1, :stale_turn},
                {"source", reciprocal, :wrong_source},
                {"chart", "View B", :unregistered_chart},
                {"elected", false, :missing_election},
                {"draft_order", 4, :stale_receiver},
                {"draft_digest", "other", :stale_draft}
              ] do
            assert {:error, ^reason} = read.(Map.put(req, key, value))
          end

          assert {:ok, ^r} = read.(Map.put(req, "mode", "pretending"))
          assert r.shared_seat.turn == 2 and r.shared_seat.material_delta == 0
          assert is_nil(r.shared_seat.supported_join)
          r.shared_seat
        end

      assert is_nil(hd(seats).previous) and is_nil(List.last(seats).next)

      gaps =
        for {[a, b], i} <- Enum.with_index(Enum.chunk_every(seats, 2, 1, :discard)) do
          assert a.next.id == CardMotor.face(i + 1, side)["id"]
          assert b.previous.id == CardMotor.face(i, side)["id"]
          assert_in_delta a.next.endpoint_gap, b.previous.endpoint_gap, 1.0e-9
          a.next.endpoint_gap
        end

      s = hd(seats)
      [l, r] = Map.values(s.hips)
      area = norm(cross(sub(l, s.sacral), sub(r, s.sacral))) / 2
      assert area > 0
      IO.inspect({side, gaps, area, s.table}, label: "chart, adjacent gaps, tripod area, Table")
    end
  end

  test "door is conditioned on final ordinal, reversible Camera does not assert a mount" do
    h = HelicalNext.reference()
    doors = ConjointRegard.doors()
    assert length(doors) == 8

    for d <- doors do
      choice = %{"door" => d.id, "index" => d.index, "source" => d.source, "extent" => ""}
      for i <- 0..9, do: assert(ConjointRegard.valid?(choice, i) == (i == 9))
      refute ConjointRegard.valid?(Map.put(choice, "index", rem(d.index + 1, 8)), 9)

      [a, b] =
        for chart <- ~w(A B) do
          c = ConjointRegard.attach(%{chart: chart}, choice, %{}, h).conjoint.camera
          assert c.opening.inside and is_nil(c.mounted)
          assert_in_delta c.return.yaw, c.yaw, 1.0e-9
          c
        end

      assert norm(sub(a.from, CardRelationings.native_point(b.from, "B"))) < 1.0e-9
      IO.inspect({a.id, a.yaw, a.from, a.prepared.inside})
    end
  end

  test "finite layer controls and current signed Glass stock remain differentiated" do
    [a, b] =
      for side <- ~w(A B) do
        g = AtRestGlass.engagingmenting(CardMotor.initial(), side)
        t = g.archive.through
        assert t.beyond.near.forward and t.beyond.far.forward
        refute t.reverse.near.forward or t.reverse.far.forward
        refute t.outside.near.forward and t.outside.far.forward
        assert is_nil(g.archive.mounted)

        IO.inspect(
          {g.archive.near.id, g.archive.far.id, g.archive.intervening, g.current.stock_depth}
        )

        g.current
      end

    for {p, q} <- Enum.zip(a.front ++ a.back ++ a.receiver, b.front ++ b.back ++ b.receiver) do
      assert norm(sub(p, CardRelationings.native_point(q, "B"))) < 1.0e-9
    end
  end
end

defmodule EarlineXXVStanding do
  use ExUnit.Case

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestDocenting,
    AtRestRestep,
    AtRestScene,
    CardMotor,
    FurnishingSurface,
    HelicalNext,
    InauguralComingAboard,
    ResponsiveApproach,
    TheatreStanding
  }

  test "View B requires acquisition even when the same NINTH Card already has a B chart" do
    # Reuse the staged ordinary fixture in test/cr141_test.exs at 57d3c424.
    holding = "test"

    command = fn cards, operation, attrs ->
      {:ok, next} = CardMotor.command(cards, :ft, operation, Map.put(attrs, "holding", holding))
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

    source = %{
      "path" => ["garden"],
      "descriptor" => %{"id" => "synthetic", "revision" => "synthetic-file-revision"}
    }

    draft = fn cards, wording, turn ->
      cards
      |> command.("ordinary_text", %{
        "draft_source" => source,
        "text" => wording,
        "turn" => Integer.to_string(turn)
      })
      |> command.("ordinary_square", %{"index" => 3})
    end

    staged = draft.(seated, "FIRST · synthetic String", 0)

    staged =
      command.(staged, "ordinary_regarding", %{
        "occasion" => FurnishingSurface.ordinary_occasion(staged),
        "action" => "point",
        "along" => 0,
        "pivot" => 0
      })

    proposal = FurnishingSurface.ordinary_proposal(staged)
    restep = AtRestRestep.read(staged, holding, nil)
    h = HelicalNext.reference()
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})

    stand = fn cards, step, view, index ->
      AtRestDocenting.read(sources, step, h, "ninth-perch", view, index, cards)
    end

    index = hd(h.stations).index

    assert {:error, "Reciprocal View B awaits an actual acquired receipt."} =
             stand.(staged, restep, "B", index)

    assert {:ok, a} = stand.(staged, restep, "A", index)
    assert a.bearing.material.revision == restep.prepared.draft_revision

    assert {:error, _} =
             CardMotor.command(staged, :tf, "ordinary_text", %{
               "draft_source" => source,
               "turn" => "0",
               "text" => "foreign",
               "holding" => holding
             })

    assert {:error, _} =
             CardMotor.command(staged, :ft, "surface_open", %{
               "token" => "stale",
               "holding" => holding
             })

    token = FurnishingSurface.token(staged, proposal)
    first = command.(staged, "surface_open", %{"token" => token})

    assert {:error, _} =
             CardMotor.command(first, :ft, "surface_open", %{
               "token" => token,
               "holding" => holding
             })

    step = AtRestRestep.read(first, holding, nil)
    assert step.acquired.turn == 1

    alias PublicSituationMachineTurnZero.Architecture.{
      ProjectioningManifold,
      ResoundingReadiness,
      CardRelationings
    }

    alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: M
    turn = TheatreStanding.current_turn(first)
    target = turn["plane"]["center"]
    sweep = ProjectioningManifold.wedging(turn["precedingPlane"], target)
    assert hd(sweep) == turn["precedingPlane"]
    assert List.last(sweep)["center"] == target
    assert List.last(sweep)["extent"] == 0

    for section <- sweep, corner <- section["corners"] do
      b = CardRelationings.point(corner, "B")
      assert M.norm(M.sub(corner, CardRelationings.native_point(b, "B"))) < 1.0e-9
    end

    cup = ResoundingReadiness.cupping(first, 1)
    assert cup.prepared.cup
    assert is_nil(cup.oag) and is_nil(cup.operative_tone) and is_nil(cup.qualified_resounding)
    assert ResoundingReadiness.cupping(first, 0).retained == []

    IO.inspect({length(sweep), Enum.map(cup.retained, & &1.bearing)},
      label: "Wedge sections, retained signed Cup"
    )

    for station <- h.stations do
      assert {:ok, b} = stand.(first, step, "B", station.index)
      assert b.bearing.material.revision == a.bearing.material.revision
      assert b.bearing.material.turn == 1
      assert is_nil(b.holds.mounted_transfer)
    end

    IO.inspect(length(h.stations), label: "stations retaining the first revision")
    second = draft.(first, "R SECOND · synthetic String", 1)
    assert TheatreStanding.current_turn(second) == TheatreStanding.current_turn(first)

    assert AtRestRestep.read(second, holding, nil).acquired.draft_revision ==
             a.bearing.material.revision
  end
end
