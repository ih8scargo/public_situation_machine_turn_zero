defmodule PublicSituationMachineTurnZero.CR143FramingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AcquiredTail,
    AtRestOnOn,
    AtRestScene,
    AtRestSuccessor,
    CardMotor,
    ClosingFraming,
    ConjointDiorama,
    ConstitutionalAlignment,
    FurnishingSurface,
    InauguralComingAboard,
    OrdinaryFraming,
    ResponsiveApproach,
    TheatreStanding
  }

  # Reproduce the public /02 Card Motor branch in Bill CR-142, 65998ed2.
  setup_all do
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
      Enum.reduce(
        [
          {"inaugural_seat", %{}},
          {"inaugural_within", %{"direction" => 1}},
          {"inaugural_rooming", %{"door" => door}},
          {"inaugural_confirm", %{"lock" => prospect}}
        ],
        CardMotor.initial(),
        fn {operation, data}, cards -> command.(cards, operation, data) end
      )

    file = %{
      "path" => ["garden"],
      "descriptor" => %{"id" => "synthetic", "revision" => "synthetic-file-revision"}
    }

    draft = fn cards, text, index ->
      cards
      |> command.("ordinary_text", %{
        "draft_source" => file,
        "text" => text,
        "turn" => Integer.to_string(index)
      })
      |> command.("ordinary_square", %{"index" => 3})
    end

    first_stage =
      seated |> command.("ordinary_aboard", %{}) |> draft.("FIRST · synthetic String", 0)

    first_stage =
      command.(first_stage, "ordinary_regarding", %{
        "occasion" => FurnishingSurface.ordinary_occasion(first_stage),
        "action" => "point",
        "along" => 0,
        "pivot" => 0
      })

    first_proposal = FurnishingSurface.ordinary_proposal(first_stage)

    first =
      command.(first_stage, "surface_open", %{
        "token" => FurnishingSurface.token(first_stage, first_proposal)
      })

    pending = draft.(first, "R SECOND · synthetic String", 1)
    p = FurnishingSurface.ordinary_proposal(pending)
    s = command.(pending, "surface_open", %{"token" => FurnishingSurface.token(pending, p)})

    observe = fn s, op, params ->
      old = get_in(s, ["native", "A"])
      next = ResponsiveApproach.command(old, op, params)

      command.(s, "observe", %{
        "thing" => "Responsive Gallery · " <> op,
        "reading" => %{"from" => old, "toward" => next}
      })
    end

    inspected = command.(s, "inspect_whole_framing", %{})
    exit = observe.(inspected, "return", %{})
    ready = observe.(exit, "arrive", %{"id" => "ROOMING/01"})

    file = %{
      "path" => ["garden"],
      "descriptor" => %{"id" => "synthetic", "revision" => "synthetic-file-revision"}
    }

    third =
      ready
      |> command.("ordinary_text", %{
        "draft_source" => file,
        "text" => "THIRD · synthetic String",
        "turn" => "2"
      })
      |> command.("ordinary_square", %{"index" => 3})

    bearing = TheatreStanding.current_turn(s)["bearing"] - 1.25
    p = FurnishingSurface.ordinary_proposal(third, bearing)

    data = %{
      "token" => FurnishingSurface.token(third, p),
      "bearing" => bearing,
      "framing" => "whole"
    }

    whole = command.(third, "surface_open", data)
    ordinary = command.(third, "surface_open", Map.delete(data, "framing"))
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})

    %{
      whole: whole,
      ordinary: ordinary,
      first: first,
      paired: s,
      ready: ready,
      third: third,
      inspected: inspected,
      exit: exit,
      sources: sources,
      data: Map.put(data, "holding", "test")
    }
  end

  defp turn(cards), do: TheatreStanding.current_turn(cards)
  defp frame(cards, h), do: ConjointDiorama.framing(cards, h)

  defp replace(cards, wrapper),
    do: update_in(cards, ["traversaling_purchase", "turns", Access.at(-1)], wrapper)

  test "only the elected whole event advances the signed Floor", s do
    for h <- ~w(A B) do
      start = frame(s.paired, h)
      assert start.completed == []

      for c <- [s.first, s.inspected, s.exit, s.ready, s.third, s.ordinary] do
        assert frame(c, h).floor == start.floor
      end

      next = frame(s.whole, h)
      assert next.floor == start.ceiling
      assert next.ceiling == ClosingFraming.read(h)["nextApproachingCeiling"]
      assert [%{turn: 3}] = next.completed
      assert frame(Jason.decode!(Jason.encode!(s.whole)), h) == next
      assert ConstitutionalAlignment.read(s.whole, h)["discreteFraming"]["floor"] == next.floor
      assert frame(s.whole["traversaling_purchase"]["turns"], h).completed == []
    end

    actual = AtRestSuccessor.read(s.whole, "test")
    refute actual.acquired

    assert actual.computational_framing == %{
             "standing" => "acquired",
             "receipt" => nil,
             "actualAcquired" => false
           }

    assert AtRestSuccessor.read(s.whole, "other").frame.completed == []
    assert AtRestSuccessor.read(s.whole, "other").computational_framing == %{}

    assert turn(s.whole)["reciprocalSuccession"]["tailLink"] ==
             turn(s.ordinary)["reciprocalSuccession"]["tailLink"]

    borrowed = replace(s.ordinary, &Map.put(&1, "wholeFraming", turn(s.whole)["wholeFraming"]))
    assert AcquiredTail.intact?(borrowed)

    for h <- ~w(A B) do
      assert frame(borrowed, h).completed == []
      refute ConstitutionalAlignment.read(borrowed, h)["discreteFraming"]["acquired"]
    end
  end

  test "substituted records, order, predecessor, signed pose, election and boundary fail closed",
       s do
    c = s.whole
    whole = turn(c)["wholeFraming"]
    [a, b] = whole["footingEvidence"]

    altered =
      for replacement <- [
            Map.delete(whole, "revision"),
            %{whole | "footingEvidence" => [a]},
            %{whole | "footingEvidence" => [a, a]},
            %{whole | "footingEvidence" => [b, a]},
            %{whole | "terminal" => [0, 0, 0]},
            %{whole | "turn" => 2},
            %{whole | "actualAcquired" => true},
            %{whole | "receipt" => "other"},
            %{whole | "door" => "ROOMING/02"},
            %{whole | "floor" => [0, 0, 0]},
            %{whole | "ceiling" => [0, 0, 0]},
            %{whole | "entryOccasion" => 12},
            put_in(whole, ["revision", "holding"], "other"),
            put_in(whole, ["tunnel", "openedAt"], 2)
          ],
          do: replace(c, &Map.put(&1, "wholeFraming", replacement))

    for bad <-
          altered ++
            [
              put_in(c, ["versions", Access.at(2), "text"], "different"),
              put_in(c, ["versions", Access.at(1), "ordinaryPlane", "center"], [0, 0, 0]),
              put_in(c, ["traversaling_purchase", "ship"], "other"),
              put_in(c, ["events", Access.at(2), "thing"], "other"),
              put_in(c, ["events", Access.at(3), "side"], "B"),
              put_in(c, ["events", Access.at(4), "reading", "source"], "other"),
              put_in(c, ["events", Access.at(5), "reading", "reciprocalSuccession"], nil),
              put_in(c, ["events", Access.at(7), "reference"], "other"),
              Map.put(c, "events", s.ordinary["events"])
            ],
        h <- ~w(A B),
        do: assert(frame(bad, h).completed == [])

    for c <- [
          s.first,
          s.paired,
          s.inspected,
          s.exit,
          put_in(s.third, ["ordinary_framing", "footingEvidence"], [b, a])
        ] do
      assert {:error, _} = OrdinaryFraming.admit(c, "whole")
      assert {:error, _} = CardMotor.command(c, :ft, "surface_open", s.data)
    end
  end

  test "both lawful neighbours retain the elected source without physical acquisition", s do
    {:ok, on} = AtRestOnOn.begin(s.third, s.sources, "test", 1)

    {:ok, moved, _} =
      AtRestOnOn.operate(on, 1, %{
        "operation" => "move",
        "station" => 1,
        "source" => on.instrument.bar.source,
        "point" => on.instrument.bar.center,
        "side" => "A",
        "token" => on.token
      })

    call = fn state, action, value ->
      AtRestOnOn.closure(state, 1, s.third, "test", %{
        "token" => state.token,
        "action" => action,
        "value" => value
      })
    end

    {:ok, opened, _} = call.(moved, "begin", nil)
    assert {:error, _} = call.(opened, "arrange", "other")

    for relation <- ~w(within alongside), which <- ~w(first second) do
      {:ok, chosen, _} = call.(opened, "arrange", relation)
      {:ok, fitted, %{closure: out}} = call.(chosen, "fit", which)
      seq = out.sequence
      assert seq.arrangement == relation
      refute seq.standing.address == seq.incoming.address
      assert seq.trial_neighbour.translation_clear == (relation == "alongside")
      assert Enum.all?(seq.sweep.bore_margins, &(&1 > 0))
      assert is_nil(seq.trial_neighbour.installed_clear)
      assert is_nil(seq.receipt)
      assert {:error, _} = call.(fitted, "entry", nil)
    end
  end
end
