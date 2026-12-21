defmodule PublicSituationMachineTurnZero.Architecture.HelicalNextTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestNativeIII,
    AtRestSensory,
    AtRestOnOn,
    AtRestScene,
    AtRestSeatBack,
    AtRestSuccessor,
    CageCensus,
    CardMotor,
    CardRelationings,
    FurnishingSurface,
    HelicalNext,
    InauguralComingAboard,
    ResponsiveApproach,
    RoundaboutRegarding,
    SituatedCamera,
    TheatreStanding,
    TunnelingReference
  }

  test "prepared NEXT carries signed station recurrence and the fixed seated Eye" do
    reference = HelicalNext.reference()
    a = HelicalNext.regarding(reference, "A")
    b = HelicalNext.regarding(reference, "B")

    for {measured, expected} <- [
          {a.next_pitch, [0, 1, 0]},
          {b.next_pitch, [0, 0, -1]},
          {a.station_step.up, [0, 0.125, 0]},
          {b.station_step.up, [0, 0, -0.125]}
        ] do
      Enum.zip_with(measured, expected, &assert_in_delta(&1, &2, 1.0e-12))
    end

    assert a.courses.spatial.count == 145
    assert a.courses.spatial.indices == [0, 144]
    assert a.courses.spatial.degrees == 540
    assert a.courses.spatial.winding == [0, 96]
    assert a.courses.prepared.count == length(a.stations)
    assert a.courses.historical_nav.count == 169
    refute a.courses.historical_nav.mounted_here
    assert a.opening.mounted_boundary == nil
    assert a.gauge_station_binding == nil
    assert a.fixed_eye.a == b.fixed_eye.a
    assert a.independent_light.a == b.independent_light.a

    for {source, recovered} <- Enum.zip(a.stations, b.stations) do
      assert source.degrees == source.index * 45
      assert source.ordinal == rem(source.index, 8)

      Enum.zip_with(source.point.a, recovered.point.inverse, &assert_in_delta(&1, &2, 1.0e-12))
    end

    for {origin, next} <- Enum.zip(a.stations, Enum.drop(a.stations, 8)) do
      assert origin.ordinal == next.ordinal

      Enum.zip_with(origin.point.a, next.point.a, &Kernel.-(&2, &1))
      |> Enum.zip_with(a.next_pitch, &assert_in_delta(&1, &2, 1.0e-12))
    end
  end

  test "a locative successor keeps the exact first occasion, draft, holding and TURN" do
    first = first_pocketing()

    {:ok, authored} =
      CardMotor.command(first, :ft, "ordinary_text", %{
        "text" => "One signed draft",
        "turn" => "0"
      })

    candidate = InauguralComingAboard.successor_candidate(authored)

    {:ok, lock} =
      InauguralComingAboard.successor_prospect(
        authored,
        Map.merge(candidate, %{
          "address" => [0, 0],
          "placement" => "from-within"
        })
      )

    assert_in_delta hd(lock["through"]["offsetA"]), 1.337425367, 1.0e-9

    request = %{
      "holding" => "personal",
      "face" => "A",
      "lock" => lock,
      "expected_sequence" => authored["sequence"]
    }

    for adverse <- [
          %{request | "holding" => "work"},
          %{request | "face" => "B"},
          %{request | "expected_sequence" => authored["sequence"] - 1},
          put_in(request, ["lock", "predecessor", "occasion"], 0),
          put_in(request, ["lock", "authoredRevision"], "other"),
          put_in(request, ["lock", "receiver", "doorSource"], "substitute"),
          put_in(request, ["lock", "source"], candidate["predecessor"]["pocket"]),
          put_in(request, ["lock", "door"], "ROOMING/02"),
          put_in(request, ["lock", "address"], [8, 8]),
          put_in(request, ["lock", "placement"], "alongside")
        ] do
      assert {:error, _} = CardMotor.command(authored, :ft, "inaugural_successor", adverse)
    end

    assert {:error, _} = CardMotor.command(authored, :tf, "inaugural_successor", request)
    assert {:ok, next} = CardMotor.command(authored, :ft, "inaugural_successor", request)
    assert next["pocket"]["key"] == candidate["source"]
    assert FurnishingSurface.read(next) == FurnishingSurface.read(authored)
    assert TheatreStanding.current_turn(next) == nil

    earlier = AtRestNativeIII.read(authored, AtRestNativeIII.initial())
    later = AtRestNativeIII.read(next, AtRestNativeIII.initial())
    assert earlier.receipt == later.receipt
    assert later.successor_receipt["predecessor"] == candidate["predecessor"]
    assert later.successor_receipt["materialReceipt"] == nil
    refute later.successor
    assert earlier.successor_boundary == nil
    assert later.successor_boundary.source == candidate["source"]
    assert later.successor_boundary.occasion == later.successor_receipt["occasion"]
    assert later.successor_boundary.address === lock["address"]

    assert {:error, why} =
             InauguralComingAboard.successor_prospect(next, %{
               "door" => candidate["door"],
               "source" => "rooming:pretend/01/pocketing/03",
               "address" => [0, 0],
               "placement" => "from-within"
             })

    assert why == later.successor_boundary.why
    assert {:error, _} = CardMotor.command(next, :ft, "inaugural_successor", request)
  end

  test "the exact off-center successor appears in Framing, Seat-back and the directed finite comparison" do
    {:ok, first} =
      CardMotor.command(first_pocketing(), :ft, "ordinary_text", %{
        "text" => "The same authored draft and Head",
        "turn" => "0"
      })

    candidate = InauguralComingAboard.successor_candidate(first)

    {:ok, lock} =
      InauguralComingAboard.successor_prospect(
        first,
        Map.merge(candidate, %{"address" => [0.03, -0.02], "placement" => "from-within"})
      )

    assert {:ok, next} =
             CardMotor.command(first, :ft, "inaugural_successor", %{
               "holding" => "personal",
               "face" => "A",
               "lock" => lock,
               "expected_sequence" => first["sequence"]
             })

    receipts = AtRestNativeIII.locative_receipts(next)
    assert [0.03, -0.02] == receipts.successor["address"]

    assert [true, true] ==
             Enum.map(AtRestSuccessor.read(next, "personal").pockets, & &1.native_receipt)

    seat = AtRestSeatBack.read(next, sources())
    assert seat.pocket == candidate["source"]
    assert Enum.map(seat.receivers, & &1.address) == [[0, 0], [0.03, -0.02]]

    a = TunnelingReference.read(receipts, "A")
    b = TunnelingReference.read(receipts, "B")
    assert Enum.map(a.through, &CardRelationings.point(&1, "B")) == b.through
    assert_in_delta a.entry.center_forward.parameter, 1.5, 1.0e-9
    assert_in_delta a.exit.center_forward.parameter, 3.228035085, 1.0e-9

    for comparison <- [a.entry, a.exit] do
      assert comparison.elected_ray.inside
      assert_in_delta comparison.elected_ray.parameter, 1.0, 1.0e-9
      assert comparison.center_reverse.parameter < 0
      refute comparison.exterior.inside
    end

    assert a.contrary.directed_receivers == []
    assert a.occupied == nil

    sources = sources()
    assert {:ok, before} = AtRestOnOn.begin(first, sources, "personal", :first)
    assert {:ok, after_successor} = AtRestOnOn.begin(next, sources, "personal", :successor)
    assert before.subject.head == after_successor.subject.head
    assert before.subject.tail == after_successor.subject.tail
    assert before.subject.section == after_successor.subject.section

    assert {:ok, _, %{reading: pivot}} =
             AtRestOnOn.operate(after_successor, :successor, %{
               "operation" => "move",
               "source" => after_successor.instrument.bar.source,
               "point" => after_successor.instrument.bar.center,
               "station" => 1,
               "side" => "A",
               "token" => after_successor.token
             })

    assert pivot.succeeding_projection.source == candidate["source"]
    assert pivot.succeeding_projection.finite
    assert pivot.succeeding_projection.mounted == false
  end

  test "terminal YT reads identical bounded numeric addresses and preserves the filed representation" do
    for {filed, elected} <- [
          {[0, 0], [0.0, 0.0]},
          {[0.0, 0.0], [0, 0]},
          {[0, 0.0], [0.0, 0]},
          {[0.25, -0.25], [0.25, -0.25]}
        ] do
      first = first_pocketing()
      candidate = InauguralComingAboard.successor_candidate(first)

      assert {:ok, lock} =
               InauguralComingAboard.successor_prospect(
                 first,
                 Map.merge(candidate, %{"address" => filed, "placement" => "from-within"})
               )

      assert {:ok, next} =
               CardMotor.command(first, :ft, "inaugural_successor", %{
                 "holding" => "personal",
                 "face" => "A",
                 "lock" => lock,
                 "expected_sequence" => first["sequence"]
               })

      %{"point" => [x, y, z] = terminal, "pocketBasis" => basis} = lock["receiver"]["reference"]
      line = [terminal, [x, y + 6, z]]

      road = %{
        "receivingAddress" => [candidate["source"], elected],
        "receivingFrame" => %{"basis" => basis}
      }

      comparison = InauguralComingAboard.terminal_succession(next, "personal", road, line)
      assert comparison.standing == "registered locative comparison"
      assert comparison.address === filed
      assert comparison.locative_revision == lock["authoredRevision"]
      assert comparison.material_receipt == nil
      assert comparison.charts["A"].toward == terminal

      assert comparison.charts["B"].return ==
               Enum.map(comparison.charts["A"].return, &CardRelationings.point(&1, "B"))

      for wrong <- [
            [hd(filed) + 0.000000000001, List.last(filed)],
            ["0", 0],
            [0],
            [0, 0, 0],
            {0, 0},
            [false, 0],
            [8, 8],
            nil
          ] do
        mismatch = Map.put(road, "receivingAddress", [candidate["source"], wrong])

        assert %{standing: "receiver mismatch"} =
                 InauguralComingAboard.terminal_succession(next, "personal", mismatch, line)
      end

      mismatch = Map.put(road, "receivingAddress", [candidate["predecessor"]["pocket"], elected])

      assert %{standing: "receiver mismatch"} =
               InauguralComingAboard.terminal_succession(next, "personal", mismatch, line)

      assert %{standing: "receiver mismatch"} =
               InauguralComingAboard.terminal_succession(next, "personal", road, [
                 [x + 0.001, y, z],
                 [x + 0.001, y + 6, z]
               ])

      for invalid <- [
            put_in(next, ["inaugural_coming_aboard", "phase"], "within"),
            put_in(next, ["inaugural_coming_aboard", "successor", "authoredRevision"], "foreign")
          ] do
        assert %{standing: "unregistered"} =
                 InauguralComingAboard.terminal_succession(invalid, "personal", road, line)
      end

      assert %{standing: "unregistered"} =
               InauguralComingAboard.terminal_succession(next, "foreign", road, line)

      assert lock == get_in(next, ["inaugural_coming_aboard", "successor"])
      assert TheatreStanding.current_turn(next) == nil
    end
  end

  test "ON-ON carries the one authored extent through both charts and returns to the exact station" do
    {:ok, cards} =
      CardMotor.command(first_pocketing(), :ft, "ordinary_text", %{
        "text" => "An authored finite section through the native Table",
        "turn" => "0"
      })

    sources = sources()
    assert {:ok, state} = AtRestOnOn.begin(cards, sources, "personal", :current)
    assert {:error, _} = AtRestOnOn.begin(cards, sources, "foreign", :current)
    assert {:error, _} = reciprocal(state, :current, "B")
    bar = state.instrument.bar

    params = %{
      "operation" => "move",
      "side" => "A",
      "source" => bar.source,
      "point" => bar.center,
      "station" => 1,
      "token" => state.token
    }

    assert {:ok, drawn, %{reading: a}} = AtRestOnOn.operate(state, :current, params)
    assert {:ok, opposite, %{reading: b}} = reciprocal(drawn, :current, "B")
    assert {:error, _} = reciprocal(opposite, :current, "B")
    assert {:error, _} = reciprocal(opposite, :stale, "A")
    assert {:error, _} = AtRestOnOn.operate(opposite, :current, %{params | "side" => "B"})

    assert a.section == b.section
    assert a.head == b.head
    assert a.tail == b.tail
    assert b.purchase_side == "A"
    assert a.optics.eye.incidence.inside
    refute b.optics.light.incidence.inside
    assert Enum.map(a.section, &CardRelationings.point(&1, "B")) == b.chart_section

    assert {:ok, from_b, %{reading: moved}} =
             AtRestOnOn.operate(opposite, :current, %{
               params
               | "station" => 2,
                 "side" => "B",
                 "token" => opposite.token
             })

    assert moved.section != b.section
    assert moved.subject == b.subject
    assert moved.head == a.head
    assert moved.tail == a.tail

    assert {:ok, ^from_b, %{sound: measure}} =
             AtRestOnOn.sound(from_b, :current, %{"token" => from_b.token})

    assert_in_delta measure["ratio"],
                    measure["chord"] / (measure["chord"] + measure["entered"]),
                    1.0e-9

    assert measure["source"] == moved.subject.source
    assert {:error, _} = AtRestOnOn.sound(from_b, :current, %{"token" => opposite.token})

    assert moved.return_residual < 1.0e-10

    assert {:ok, back, %{reading: restored}} = reciprocal(from_b, :current, "A")
    assert restored.section == moved.section

    assert {:ok, cleared, %{returned: true}} =
             AtRestOnOn.operate(back, :current, %{"operation" => "return", "token" => back.token})

    assert cleared.approach == state.prior
    assert cleared.contact == nil
    assert cleared.regarding_side == nil
  end

  defp reciprocal(state, revision, side) do
    AtRestOnOn.operate(state, revision, %{
      "token" => state.token,
      "operation" => "reciprocal",
      "side" => side
    })
  end

  test "ordinary Table lift retains the current receipt and refuses stale or off-plane proposals" do
    cards = first_pocketing()
    census = CageCensus.summary()
    cell = CageCensus.resolve("EIGHT/0/0/0")
    assert {:error, _} = AtRestSensory.table(cards, "foreign", :current, census, cell)
    assert {:ok, table} = AtRestSensory.table(cards, "personal", :current, census, cell)
    assert [_, _, _, _] = table["native"]
    assert_in_delta table["table"]["contourLength"], 16, 1.0e-9

    request = %{
      "token" => table["token"],
      "point" => "0",
      "x" => 0.25,
      "y" => -0.25,
      "depth" => 0
    }

    assert {:ok, lifted} = AtRestSensory.lift(table, request)
    assert lifted["towardLocal"] == [0.25, -0.25, 0]
    assert lifted["acquisition"] == "refused"
    assert {:error, _} = AtRestSensory.lift(table, %{request | "token" => "earlier"})
    assert {:error, _} = AtRestSensory.lift(table, %{request | "depth" => 0.01})
    assert {:error, _} = AtRestSensory.lift(table, %{request | "x" => 9})

    assert AtRestNativeIII.locative_receipts(cards).first.holding == "personal"
    assert {:error, refusal} = HelicalNext.onward(cards)
    assert refusal =~ "acquired source"
    a = RoundaboutRegarding.read(HelicalNext.reference().roundabout, "A")
    b = RoundaboutRegarding.read(HelicalNext.reference().roundabout, "B")
    Enum.zip_with(a.junction.signed_offset, [10.1, 1.96, 0.38], &assert_in_delta(&1, &2, 1.0e-9))
    Enum.zip_with(b.junction.signed_offset, [10.1, 0.38, -1.96], &assert_in_delta(&1, &2, 1.0e-9))
    assert a.junction.support == nil
  end

  test "TAMPING carries the native bounded push, reciprocal chart and pull with the authored source held" do
    {:ok, cards} =
      CardMotor.command(first_pocketing(), :ft, "ordinary_text", %{
        "text" => "The same authored Thing through TAMPING",
        "turn" => "0"
      })

    reference = SituatedCamera.tamping_reference(cards, sources(), "personal")
    assert reference.out_is_away
    square = SituatedCamera.tamping_comparison(reference, "square", "A")
    assert {:ok, "tamp"} = SituatedCamera.tamping_step(reference, "square", "away")
    assert {:error, _} = SituatedCamera.tamping_step(reference, "tamp", "away")
    assert {:error, _} = SituatedCamera.tamping_step(reference, "square", "toward")
    a = SituatedCamera.tamping_comparison(reference, "tamp", "A")
    b = SituatedCamera.tamping_comparison(reference, "tamp", "B")
    assert a.center == [3, 2.263044102343151, -1.2291377518489586]
    assert_in_delta a.interval.extent, 1, 1.0e-12
    assert a.held_here == square.held_here
    assert b.held_here == CardRelationings.point(a.held_here, "B")
    assert b.center == CardRelationings.point(a.center, "B")
    assert a.regarding.origin_a == b.regarding.origin_a
    assert a.projectioning.origin_a == b.projectioning.origin_a
    assert square.projectioning.crossing == a.projectioning.crossing
    assert b.joint == nil
    assert a.authored.head == b.authored.head
    assert a.authored.tail == square.authored.tail
    assert {:ok, "square"} = SituatedCamera.tamping_step(reference, "tamp", "toward")
    assert square == SituatedCamera.tamping_comparison(reference, "square", "A")
  end

  defp sources, do: Map.new(AtRestScene.read().things, &{&1.id, &1})

  defp first_pocketing do
    door = InauguralComingAboard.prepared()
    [first | _] = InauguralComingAboard.pockets(door)

    {:ok, prospect} =
      InauguralComingAboard.prospect(door, first["key"], [0, 0], ResponsiveApproach.initial())

    for {operation, params} <- [
          {"inaugural_seat", %{}},
          {"inaugural_within", %{"direction" => 1}},
          {"inaugural_rooming", %{"door" => door}},
          {"inaugural_confirm", %{"lock" => prospect}}
        ],
        reduce: CardMotor.initial() do
      cards ->
        {:ok, next} =
          CardMotor.command(cards, :ft, operation, Map.put(params, "holding", "personal"))

        next
    end
  end
end
