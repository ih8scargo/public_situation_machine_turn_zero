Code.require_file("../bill-ordered/ordered.exs", __DIR__)

defmodule Bill142.ContinuityTest do
  use ExUnit.Case, async: false
  alias PublicSituationMachineTurnZero.Motor

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    OrdinaryFraming,
    AtRestFootings,
    AcquiredTail,
    EncompassingCards,
    AtRestScene,
    AtRestTableGauge,
    HelicalNext,
    TheatreStanding,
    AtRestSuccessor,
    ClosingFraming,
    FurnishingSurface,
    ResponsiveApproach,
    ConjointDiorama,
    CardRelationings,
    AnchoredProjectioning,
    AtRestRestep
  }

  defp turns(c), do: c["traversaling_purchase"]["turns"]

  defp frame(c, h),
    do:
      ConjointDiorama.framing(turns(c), h)
      |> Map.take([:floor, :ceiling, :completed, :approaching_floor])

  defp turn(c), do: TheatreStanding.current_turn(c)

  defp go(c, role, k, d) do
    {:ok, next} = CardMotor.command(c, role, k, d)
    next
  end

  setup_all do
    {stage, first, pending, fresh, s} = Bill.Ordered.branches()

    command = fn cards, k, data ->
      {:ok, next} = CardMotor.command(cards, :ft, k, Map.put(data, "holding", "test"))
      next
    end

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
      stage: stage,
      first: first,
      pending: pending,
      fresh: fresh,
      retained: s,
      inspected: inspected,
      exit: exit,
      ready: ready,
      third: third,
      data: Map.put(data, "holding", "test"),
      whole: whole,
      ordinary: ordinary,
      sources: sources
    }
  end

  test "laboratory selection and NAV do not write FROM" do
    seated =
      Enum.reduce([:fixture, {:pivot, "LAB-Y"}, :point, :select, :re_seat], Motor.new(), fn op,
                                                                                            m ->
        {:ok, next} = Motor.operate(m, op)
        next
      end)

    {:ok, nav} = Motor.operate(seated, {:nav_step, 1.0})
    assert nav.progress == 5.0 and nav.standing == seated.standing
    assert {:error, _} = Motor.operate(Motor.new(), :re_step)
    {:ok, next} = Motor.operate(nav, :re_step)
    assert next.standing["from"] == nav.selected
  end

  test "all twenty elected paths and return links precede acquisition", s do
    rows = cards(s.sources)

    for {side, role} <- [{"A", :ft}, {"B", :tf}] do
      path = Enum.filter(rows, &(&1.chart == side))
      assert length(path) == 10

      for [l, r] <- Enum.chunk_every(path, 2, 1, :discard) do
        assert l.direction.toward == r.direction.from
        assert l.card == r.account["previous"]
        assert l.account["from"] == r.account["from"]
        refute l.account["toward"] == r.account["from"]
      end

      for x <- path do
        assert x.native_return_to == x.account["reciprocal"]
        assert x.direction.toward == CardRelationings.point(x.account["toward"], side)
        assert x.direction.from == CardRelationings.point(x.head, side)
      end

      held = s.retained
      eight = go(held, role, "card", %{"ordinal" => 8})
      nine = go(eight, role, "next", %{})
      assert hd(nine["events"])["from"] == hd(eight["events"])["toward"]
      refute hd(nine["events"])["consequential"]

      assert {:error, _} =
               CardMotor.command(nine, role, "theatre_nav", %{"holding" => "test", "delta" => 1})

      assert {:error, _} = CardMotor.command(nine, role, "next", %{})
      past = go(nine, role, "history", %{"index" => eight["sequence"]})
      assert CardMotor.view(past, side).card["ordinal"] == 8
      back = go(past, role, "return", %{})
      assert CardMotor.view(back, side).card["ordinal"] == 9
      zero = go(back, role, "card", %{"ordinal" => 0})

      for c <- [eight, nine, past, back, zero] do
        assert turns(c) == turns(held)
        assert AcquiredTail.read(c, side) == AcquiredTail.read(held, side)
      end
    end
  end

  defp cards(sources) do
    current = %{
      revision: "test",
      geometry_revision: 1,
      scope: "local",
      owner_scope: "A",
      turn: 2,
      draft_digest: "synthetic",
      generation: 2,
      receiver_revision: [1, 1]
    }

    for h <- ~w(A B), i <- 0..9 do
      face = CardMotor.face(i, h)

      params =
        Map.new(current, fn {k, v} -> {to_string(k), v} end)
        |> Map.merge(%{
          "chart" => h,
          "source" => face["id"],
          "mode" => "thing",
          "ordinal" => i,
          "elected" => true
        })

      {:ok, x} = EncompassingCards.read(params, current, sources)
      v = CardMotor.view(%{CardMotor.initial() | "ordinal" => i}, h)

      x
      |> Map.take([
        :ordinal,
        :title,
        :chart,
        :card,
        :native_return_to,
        :rail_line,
        :rail_source,
        :historical_object,
        :height_station,
        :thing,
        :anchor,
        :direction,
        :face,
        :office
      ])
      |> Map.merge(%{
        head: v.cob.upon,
        pointer: v.cob.toward,
        account: Map.take(v.account, ~w(previous reciprocal thing bearing from toward)),
        measuring: Map.take(x.measuring, [:plan, :projected, :spatial, :developed])
      })
    end
  end

  test "inspect, exit and RE-SEAT preserve the material until separate whole confirmation", s do
    assert is_nil(turn(s.stage))
    assert turns(s.pending) == turns(s.first)

    for c <- [s.inspected, s.exit, s.ready, s.third] do
      assert turns(c) == turns(s.retained)
    end

    for c <- [s.retained, s.inspected, s.exit, s.fresh] do
      assert {:error, _} = OrdinaryFraming.admit(c, "whole")
    end

    assert {:ok, _} = OrdinaryFraming.admit(s.ready, "whole")

    for {c, d} <- [
          {s.third, Map.put(s.data, "holding", "other")},
          {s.third, Map.put(s.data, "token", "stale")},
          {s.whole, s.data},
          {Map.delete(s.third, "ordinary_framing"), s.data}
        ] do
      assert {:error, _} = CardMotor.command(c, :ft, "surface_open", d)
    end

    for h <- ~w(A B) do
      assert frame(s.ordinary, h) == frame(s.third, h)
      assert frame(s.whole, h).floor == frame(s.third, h).ceiling
      assert frame(s.whole, h).ceiling == ClosingFraming.read(h)["nextApproachingCeiling"]

      for c <- [s.retained, s.fresh, s.whole, s.ordinary] do
        r = AcquiredTail.read(c, h)
        assert r.purchase_from == r.previous.tail and r.pin == r.previous.tail
        assert AcquiredTail.intact?(c)
      end
    end

    assert %{"actualAcquired" => false, "receipt" => nil} = turn(s.whole)["wholeFraming"]
    refute AtRestSuccessor.read(s.whole, "test").acquired
    assert is_nil(AtRestRestep.read(s.third, "foreign", nil).prepared)
  end

  test "Tail integrity and whole framing readback have different scope", s do
    for field <- ~w(material revision pinning) do
      bad =
        update_in(
          s.whole,
          ["traversaling_purchase", "turns", Access.at(-1), "reciprocalSuccession", field],
          fn _ -> nil end
        )

      refute AcquiredTail.intact?(bad)
    end

    # Isolated reader perturbations only. Never submit a changed record.
    for {c, edit} <- [
          {s.whole, &Map.delete(&1, "wholeFraming")},
          {s.ordinary, &Map.put(&1, "wholeFraming", turn(s.whole)["wholeFraming"])}
        ] do
      alt = update_in(c, ["traversaling_purchase", "turns", Access.at(-1)], edit)
      assert AcquiredTail.intact?(alt)
      refute frame(alt, "A").floor == frame(c, "A").floor
    end
  end

  test "the lifted eighth is not a reset or an acquired Footing", s do
    h = HelicalNext.reference()

    for chart <- ~w(A B) do
      view = HelicalNext.regarding(h, chart)

      for i <- 0..8 do
        a = Enum.at(view.stations, i)
        b = Enum.at(view.stations, i + 8)
        assert a.ordinal == b.ordinal and a.index != b.index
        refute a.point == b.point
      end
    end

    for c <- [s.retained, s.whole] do
      assert {:error, _} = HelicalNext.onward(c)
      f = AtRestFootings.read(c)
      assert Enum.map(f.footings, & &1.station) == [12, 24]
      refute Enum.any?(f.footings, &(&1.acquired or &1.awake))
      assert f.interference.reason == :occupied_common_aperture_contact
    end
  end

  alias PublicSituationMachineTurnZero.Architecture.{
    EmbodiedRegarding,
    VisitingTupleShip,
    TraversalingPurchase,
    ConjointZero,
    SeatEqualization,
    CollarRegistration
  }

  defp pose(degrees, h) do
    EmbodiedRegarding.read(degrees, "monitorPlane", nil, h)
    |> Map.take(
      ~w(axis seat sacral hips hipSections hipRegistration eye sacralRay light cross degrees)
    )
  end

  defp collar(c, h) do
    CollarRegistration.acquired(turns(c), turn(c), h)
    |> Map.take(~w(cupToCollar xtToXt xtTowardYt ytTowardYt ytToXt openedAt))
  end

  test "pivoting retains the receipt, seated origin, both filed hips and fixed opening", s do
    c = s.retained
    before = get_in(c, ["native", "A"])
    after_pivot = ResponsiveApproach.command(before, "pivot-human", %{"delta" => 18})
    back = ResponsiveApproach.command(after_pivot, "pivot-human", %{"delta" => -18})
    assert back == before
    viewed = put_in(c, ["native", "A"], after_pivot)
    assert AcquiredTail.intact?(viewed)
    assert turns(viewed) == turns(c)

    for h <- ~w(A B) do
      root = pose(0, h)
      moved = pose(18, h)
      assert root["seat"] == moved["seat"] and root["sacral"] == moved["sacral"]
      for hip <- ~w(left right), do: refute(root["hips"][hip] == moved["hips"][hip])
      refute root["hipRegistration"]["cup"] == moved["hipRegistration"]["cup"]
      assert collar(viewed, h) == collar(c, h)
      x = VisitingTupleShip.regard(viewed, h, turn(c)["plane"], turn(c)["deformation"]["carried"])
      assert x.pivot == 18 and length(x.sections) == 3
      assert Enum.all?(x.sections, &(&1.inverse < 1.0e-12))
      assert collar(c, h)["ytToXt"] == Enum.reverse(collar(c, h)["xtTowardYt"])
    end

    for {owner, index} <- [{"foreign", 2}, {"test", 1}] do
      assert {:error, _} =
               TraversalingPurchase.appoint_needle_from(viewed, %{
                 "holding" => owner,
                 "preceding" => index
               })
    end
  end

  test "a single earlier material cannot inspect the Ceiling and a retained opening cannot raise it",
       s do
    assert {:error, _} = OrdinaryFraming.inspect(s.first, "test")
    assert {:error, _} = OrdinaryFraming.inspect(s.fresh, "test")
    {:ok, qualified} = OrdinaryFraming.admit(s.third, "whole")
    assert Enum.map(qualified["footingEvidence"], & &1["station"]) == [12, 24]
    assert {:error, _} = OrdinaryFraming.acquire(s.retained, turn(s.retained), qualified)

    assert {:error, _} =
             OrdinaryFraming.acquire(
               s.whole,
               turn(s.whole),
               Map.put(qualified, "terminal", [0, 0, 0])
             )
  end

  test "a whole reader must independently check slot count, order and underlying revision", s do
    assert turn(s.whole)["reciprocalSuccession"]["tailLink"] ==
             turn(s.ordinary)["reciprocalSuccession"]["tailLink"]

    record = turn(s.whole)["wholeFraming"]

    for changed <- [
          update_in(record["footingEvidence"], &Enum.reverse/1),
          update_in(record["footingEvidence"], &Enum.take(&1, 1)),
          put_in(record, ["revision", "turn"], 1)
        ] do
      alt =
        put_in(
          s.whole,
          ["traversaling_purchase", "turns", Access.at(-1), "wholeFraming"],
          changed
        )

      assert AcquiredTail.intact?(alt)
      assert frame(alt, "A") == frame(s.whole, "A")
    end
  end

  test "the four named stands accept each upper reference on either eligible reading", s do
    alias PublicSituationMachineTurnZero.Architecture.AtRestDocenting
    h = HelicalNext.reference()
    state = AtRestRestep.read(s.pending, "test", nil)

    read = fn side, id, index ->
      AtRestDocenting.read(s.sources, state, h, id, side, index, s.pending)
    end

    for id <- ~w(ninth-perch working-seam seat groundward-cylinder), i <- 9..16 do
      assert {:ok, x} = read.("A", id, i)
      assert {:ok, y} = read.("B", id, i)
      assert x.station.index == i and y.station.index == i
      assert x.station.ordinal == rem(i, 8)
      assert x.station.point.a == y.station.point.a

      assert y.station.point.inverse ==
               CardRelationings.native_point(y.station.point.regarded, "B")

      assert x.bearing.material.predecessor == 1
      assert y.bearing.material.turn == 1
      assert y.bearing.material.id == turn(s.first)["reciprocalSuccession"]["material"]
      refute x.framing.eye == x.framing.light
      refute x.holds.mounted_transfer || y.holds.mounted_transfer
    end

    assert {:error, _} = read.("A", "ninth-perch", 17)
    assert {:error, _} = read.("A", "six", 12)

    assert {:error, _} =
             AtRestDocenting.read(
               s.sources,
               %{state | acquired: nil},
               h,
               "ninth-perch",
               "B",
               12,
               s.pending
             )

    assert turns(s.pending) == turns(s.first)
  end

  # This branch is only available on Gobbs's later CR-143 reader.
  if Code.ensure_loaded?(PublicSituationMachineTurnZero.Architecture.ContinuityProduction) do
    test "CR-143 event reader separates the real sibling records before any whole claim", s do
      alias PublicSituationMachineTurnZero.Architecture.ContinuityProduction
      # Controlled values matching only the public fields consumed by receipt/3.
      # No real Cabinet, permission or elected owner is created by these maps.
      t = turn(s.whole)
      evt = hd(s.whole["events"])

      base = %{
        "holding" => t["ship"],
        "turn" => 3,
        "material" => t["reciprocalSuccession"]["material"],
        "operationOccasion" => evt["occasion"],
        "face" => "A",
        "origin" => t["origin"],
        "aperture" => t["aperture"],
        "source" => evt["source"]
      }

      move =
        Map.merge(base, %{"kind" => "trajectory", "operation" => "surface_open", "occasion" => 1})

      save =
        Map.merge(base, %{
          "kind" => "custody",
          "operation" => "preserve",
          "occasion" => 2,
          "secureReference" => "synthetic"
        })

      file = Map.merge(base, %{"availability" => "verified", "reference" => "synthetic"})
      desk = %{scope: t["ship"], turn: 3, events: [move, save], files: [file]}

      for c <- [s.whole, s.ordinary] do
        assert %{occasion: 15} = ContinuityProduction.receipt(c, desk, turn(c))

        for bad <- [
              %{desk | scope: "other"},
              %{desk | events: [save, move]},
              %{desk | files: []},
              %{desk | turn: 2}
            ] do
          assert is_nil(ContinuityProduction.receipt(c, bad, turn(c)))
        end
      end

      assert is_nil(ContinuityProduction.receipt(s.ordinary, desk, t))
      assert is_nil(ContinuityProduction.receipt(s.whole, desk, turn(s.ordinary)))
    end
  end

  defp evidence(s) do
    f = AtRestFootings.read(s.whole)
    h = HelicalNext.reference()
    ref = EncompassingCards.reference(s.sources)

    rows =
      for key <- [:first, :retained, :fresh, :inspected, :exit, :ready, :third, :ordinary, :whole],
          into: %{} do
        c = s[key]
        t = turn(c)
        rec = t["reciprocalSuccession"]

        signed =
          for chart <- ~w(A B), into: %{} do
            {chart, %{frame: frame(c, chart), tail: AcquiredTail.read(c, chart)}}
          end

        {key,
         %{
           sequence: c["sequence"],
           ordinal: c["ordinal"],
           stage: (OrdinaryFraming.read(c) || %{})["stage"],
           turn: Map.take(t, ~w(index preceding bearing address aperture wholeFraming)),
           receipt: Map.take(rec, ~w(turn material revision predecessor)),
           signed: signed
         }}
      end

    charts = Map.new(ref.charts, fn {k, v} -> {k, %{tenth: v.tenth, cob: v.furnishing.cob}} end)

    %{
      cards: cards(s.sources),
      course: rows,
      poses: Map.new(~w(A B), fn h -> {h, [pose(0, h), pose(18, h)]} end),
      collars:
        Map.new(~w(A B), fn h ->
          {h, Map.new([:first, :retained, :fresh, :whole], fn k -> {k, collar(s[k], h)} end)}
        end),
      cushion:
        ConjointZero.cushion_probe(
          SeatEqualization.read(s.first)["airCourse"],
          TraversalingPurchase.medium()
        ),
      reference: charts,
      offices: ClosingFraming.offices(),
      footings:
        Map.take(f, [
          :signed_intervals,
          :filed_trials,
          :footings,
          :reverse,
          :intervals,
          :extent,
          :descent,
          :interference
        ]),
      gauge: AtRestTableGauge.gauge(),
      half: AtRestTableGauge.signed_half(),
      variance:
        for(
          x <- [nil, 0, 0.5, 1],
          do:
            AnchoredProjectioning.variance(
              turn(s.first)["anchored"]["developed"],
              turn(s.first)["anchored"]["six"],
              x
            )
        ),
      helix: Map.new(~w(A B), fn chart -> {chart, HelicalNext.regarding(h, chart)} end)
    }
  end

  test "reproduce signed review operands", s do
    path = Path.join(__DIR__, "native.json")
    data = Jason.encode!(evidence(s), pretty: true) <> "\n"
    if System.get_env("BILL142_CAPTURE") == "1", do: File.write!(path, data, [:exclusive])
    assert Jason.decode!(data) == Jason.decode!(File.read!(path))
  end
end
