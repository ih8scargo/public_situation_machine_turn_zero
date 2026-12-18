defmodule PublicSituationMachineTurnZero.CR143FramingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AcquiredTail,
    AtRestOnOn,
    AtRestScene,
    AtRestSuccessor,
    CardMotor,
    CardRelationings,
    AtRestStorybooking,
    ClosingFraming,
    ConjointDiorama,
    ConstitutionalAlignment,
    FurnishingSurface,
    InauguralComingAboard,
    OrdinaryFraming,
    ProjectioningManifold,
    ResponsiveApproach,
    RoomingFashion,
    TheatreStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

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
      observe: observe,
      draft: draft,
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

  test "a lawful authored Head retains its material predecessor and the reserved Tail", s do
    command = fn cards, operation, attrs ->
      assert {:ok, next} =
               CardMotor.command(cards, :ft, operation, Map.put(attrs, "holding", "test"))

      next
    end

    door = InauguralComingAboard.prepared()
    [first | _] = InauguralComingAboard.pockets(door)

    {:ok, lock} =
      InauguralComingAboard.prospect(door, first["key"], [0, 0], ResponsiveApproach.initial())

    seated =
      CardMotor.initial()
      |> command.("inaugural_seat", %{})
      |> command.("inaugural_within", %{"direction" => 1})
      |> command.("inaugural_rooming", %{"door" => door})
      |> command.("inaugural_confirm", %{"lock" => lock})
      |> command.("ordinary_aboard", %{})

    {:ok, entrance} = RoomingFashion.frame(seated, "test", "synthetic-owner")
    original = get_in(RoomingFashion.read(entrance, %{}, seated), ~w(projectioning reservedZeros))
    binding = InauguralComingAboard.successor_candidate(seated)

    {:ok, successor} =
      InauguralComingAboard.successor_prospect(
        seated,
        Map.merge(binding, %{"address" => [0, 0], "placement" => "from-within"})
      )

    staged =
      seated
      |> command.("inaugural_successor", %{
        "lock" => successor,
        "face" => "A",
        "expected_sequence" => seated["sequence"]
      })
      |> s.draft.("Signed synthetic replacement", 0)

    proposed = FurnishingSurface.ordinary_proposal(staged)

    acquired =
      command.(staged, "surface_open", %{"token" => FurnishingSurface.token(staged, proposed)})

    assert {:ok, frame} = RoomingFashion.frame(acquired, "test", "synthetic-owner")
    zeros = get_in(RoomingFashion.read(frame, %{}, acquired), ~w(projectioning reservedZeros))
    assert zeros["head"]["standing"] == "authored Head adopted"
    assert zeros["head"]["identity"] == original["head"]["identity"]
    assert zeros["head"]["replacement"]["turn"] == 1
    assert zeros["head"]["replacement"]["revision"] == proposed["draftDigest"]
    assert zeros["tail"]["identity"] == original["tail"]["identity"]
    assert zeros["tail"]["standing"] == "reserved"
    assert zeros["tail"]["reference"]["actualPinning"] == nil
  end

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
      assert start.camera == next.camera
      assert next.approaching_floor == next.ceiling
      assert_in_delta norm(sub(next.approaching_ceiling, next.approaching_floor)), 6, 1.0e-9
      assert [%{turn: 3}] = next.completed
      assert frame(Jason.decode!(Jason.encode!(s.whole)), h) == next
      assert ConstitutionalAlignment.read(s.whole, h)["discreteFraming"]["floor"] == next.floor
      assert frame(s.whole["traversaling_purchase"]["turns"], h).completed == []
    end

    actual = AtRestSuccessor.read(s.whole, "test")
    refute actual.acquired
    assert actual.recorded_landing == %{turn: 3, point: [3, 6, -2], physical_receipt: nil}

    ordinary = AtRestSuccessor.read(s.ordinary, "test")
    assert ordinary.recorded_landing == nil
    assert ordinary.next_footings == []
    assert [first, second] = actual.next_footings
    assert first.address != second.address

    for footing <- actual.next_footings do
      assert footing.pocket == turn(s.whole)["aperture"]
      assert footing.receipt == nil

      for {a, b} <- Enum.zip(Enum.concat(footing.a), Enum.concat(footing.b)) do
        assert norm(sub(a, CardRelationings.native_point(b, "B"))) < 1.0e-9
      end
    end

    assert ordinary.frame.floor == [3, 0, -2]

    for successor <- [ordinary, actual] do
      [floor, closing, opening, next] = successor.offices
      assert floor.a.center == successor.frame.floor
      assert closing.a.center == opening.a.center
      assert closing.a.normal == [0, -1, 0]
      assert opening.a.normal == [0, 1, 0]
      assert successor.ceiling.normal == closing.a.normal
      assert successor.opening.normal == opening.a.normal
      assert norm(sub(closing.b.normal, Enum.map(opening.b.normal, &(-&1)))) < 1.0e-9
      assert closing.a.corners == Enum.reverse(opening.a.corners)
      assert next.a.center == successor.frame.approaching_ceiling
    end

    assert actual.computational_framing == %{
             "standing" => "acquired",
             "receipt" => nil,
             "actualAcquired" => false
           }

    assert AtRestSuccessor.read(s.whole, "other").frame.completed == []
    assert AtRestSuccessor.read(s.whole, "other").computational_framing == %{}
    assert AtRestSuccessor.read(s.whole, "other").recorded_landing == nil
    assert AtRestSuccessor.read(s.whole, "other").next_footings == []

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

  test "one source across FIVE, retained SEVENTH and SECOND YT, with reciprocal inverse", s do
    for cards <- [s.first, s.paired, s.whole] do
      a = AtRestStorybooking.cob(cards, "A")
      b = AtRestStorybooking.cob(cards, "B")
      assert a.turn == turn(cards)["index"]
      assert a.preceding + 1 == a.turn
      assert a.opening == if(a.turn == 2, do: 1, else: a.turn)
      assert a.phase == b.phase
      assert a.reference == turn(cards)["plane"]["corners"]
      assert a.seventh == turn(cards)["deformation"]["carried"]
      assert a.following.extents == [1.5, 1.5]
      assert a.stringing == 1.5
      assert a.inverse < 1.0e-9 and b.inverse < 1.0e-9
      assert is_nil(a.release) and is_nil(a.mounting)
      assert is_nil(a.following.debit)

      for key <- ~w(two three pin head tail)a do
        assert b[key] == CardRelationings.point(a[key], "B")
      end

      for key <-
            ~w(seventh reference crossing four second_xt xt_to_xt xt_toward_yt yt_toward_yt rise division)a do
        assert b[key] == Enum.map(a[key], &CardRelationings.point(&1, "B"))
      end

      [x, y] = a.rise
      assert_in_delta norm(sub(y, x)), 1, 1.0e-9
      [x, y, z] = a.division
      assert_in_delta norm(sub(y, x)), 0.5, 1.0e-9
      assert_in_delta norm(sub(z, y)), 0.5, 1.0e-9
      refute a.plane.fifth == a.plane.second_yt
    end

    a = AtRestStorybooking.cob(s.first, "A")
    b = AtRestStorybooking.cob(s.paired, "A")
    assert a.yt_toward_yt == b.yt_toward_yt
    assert a.tail == b.pin
    assert a.seventh == b.seventh

    for change <- [
          &put_in(&1, ~w(reciprocalSuccession material), "borrowed"),
          &put_in(&1, ~w(reciprocalSuccession stringingCustody term), "borrowed"),
          &put_in(&1, ~w(deformation carried), Enum.reverse(&1["deformation"]["carried"])),
          &put_in(&1, ~w(reciprocalSuccession pinning), a.pin)
        ] do
      refute AtRestStorybooking.cob(replace(s.paired, change), "A")
    end
  end

  test "real Table pivot, Pointer, Fashioning and both reversible Footings", s do
    prior = AtRestStorybooking.cob(s.paired, "A")
    pointed = s.observe.(s.ready, "point", %{"x" => 180, "y" => 250})
    pivot = s.observe.(pointed, "tip-table", %{"delta" => 30})
    held = AtRestStorybooking.cob(pivot, "A")
    assert held.following.tip
    assert held.following.degrees == 30
    refute held.following.table == prior.following.table
    assert held.seventh == prior.seventh
    assert held.yt_toward_yt == prior.yt_toward_yt
    assert held.turn == prior.turn
    draft = s.draft.(pivot, "THIRD · synthetic String", 2)
    assert turn(draft) == turn(s.paired)
    assert {:ok, on} = AtRestOnOn.begin(draft, s.sources, "test", 1)

    {:ok, moved, _} =
      AtRestOnOn.operate(on, 1, %{
        "operation" => "move",
        "station" => 1,
        "point" => on.instrument.bar.center,
        "source" => on.instrument.bar.source,
        "side" => "A",
        "token" => on.token
      })

    call = fn state, cards, action, value ->
      AtRestOnOn.closure(state, 1, cards, "test", %{
        "token" => state.token,
        "action" => action,
        "value" => value
      })
    end

    {:ok, opened, _} = call.(moved, draft, "begin", nil)

    for relation <- ~w(within alongside) do
      {:ok, chosen, _} = call.(opened, draft, "arrange", relation)
      {:ok, fitted, %{closure: %{sequence: seq}}} = call.(chosen, draft, "fit", "second")
      assert seq.cob.following == held.following
      assert seq.cob.from == 2
      assert seq.cob.retained.turn == 2
      assert seq.cob.retained.seventh == held.seventh
      assert seq.cob.retained.tail == held.tail
      assert seq.cob.interval == fitted.closure.reservation.interval
      assert {:error, _} = call.(fitted, s.third, "half", nil)
      assert seq.cob.outstanding == (relation == "within")
      assert seq.cob.prior_pocket == seq.cob.toward == (relation == "within")
      assert is_nil(seq.cob.release)

      assert {:error, _} =
               call.(fitted, s.draft.(pivot, "OTHER · synthetic String", 2), "half", nil)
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

    {:ok, opened, %{closure: initial}} = call.(moved, "begin", nil)
    assert {:error, _} = call.(opened, "arrange", "other")

    assert {:error, _} =
             AtRestOnOn.closure(opened, 1, s.third, "other", %{
               "token" => opened.token,
               "action" => "fit",
               "value" => "first"
             })

    assert {:error, _} =
             AtRestOnOn.closure(opened, 1, s.third, "test", %{
               "token" => moved.token,
               "action" => "fit",
               "value" => "first"
             })

    piece = initial.receiving_boundary.support.machine_piece
    assert piece.appointment == "Constitutioning Human Machine Piece"
    assert piece.binding == initial.held
    assert piece.binding.file["revision"] == "synthetic-file-revision"
    assert piece.holding == "test"
    assert piece.ribbon_cap != []
    assert piece.prepared_receiver != []
    assert piece.projection
    assert piece.signed_loaded_purchase == nil
    assert piece.installed_screen == nil
    assert piece.mounted_ray_light_width == nil
    faces = piece.aperture_widths.faces
    assert_in_delta faces.near.width, 1.6, 1.0e-12
    assert_in_delta faces.far.width, 1.6, 1.0e-12
    assert_in_delta faces.monitor_near.width, 2.4, 1.0e-12
    assert_in_delta faces.reliable_four.width, 4.0, 1.0e-12
    assert faces.near.native_depth < faces.far.native_depth
    assert faces.far.native_depth < faces.monitor_near.native_depth
    assert faces.near.source != faces.far.source

    inverse =
      ProjectioningManifold.aperture_widths(
        initial.encompassing.eye,
        initial.encompassing.light,
        "B"
      )

    for office <- Map.keys(faces), ray <- [:eye, :light] do
      assert_in_delta inverse.faces[office].width, faces[office].width, 1.0e-12

      case faces[office].hits[ray] do
        nil ->
          assert inverse.faces[office].hits[ray] == nil

        hit ->
          assert reciprocal = inverse.faces[office].hits[ray]
          assert_in_delta reciprocal.parameter, hit.parameter, 1.0e-12
          assert reciprocal.inside == hit.inside

          assert norm(sub(CardRelationings.native_point(reciprocal.point, "B"), hit.point)) <
                   1.0e-12
      end
    end

    for relation <- ~w(within alongside), which <- ~w(first second) do
      {:ok, chosen, _} = call.(opened, "arrange", relation)
      {:ok, fitted, %{closure: out}} = call.(chosen, "fit", which)
      seq = out.sequence
      assert seq.arrangement == relation
      assert seq.held == initial.held
      assert seq.framing.footings.extent == %{footing: 3, framing: 6, alternatives: [3, 12]}
      assert seq.framing.next_footing.address == seq.incoming.address
      assert seq.framing.next_footing.receipt == nil
      assert seq.pocketing.standing == initial.held.pocket

      case relation do
        "within" ->
          assert seq.pocketing.parent == seq.pocketing.standing
          assert seq.pocketing.approaching == nil

        "alongside" ->
          assert seq.pocketing.parent == nil
          refute seq.pocketing.approaching == seq.pocketing.standing
      end

      refute seq.standing.address == seq.incoming.address
      assert seq.trial_neighbour.translation_clear == (relation == "alongside")
      assert Enum.all?(seq.sweep.bore_margins, &(&1 > 0))
      assert is_nil(seq.trial_neighbour.installed_clear)
      assert is_nil(seq.receipt)
      assert {:error, _} = call.(fitted, "entry", nil)
    end
  end
end
