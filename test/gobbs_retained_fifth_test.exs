defmodule PublicSituationMachineTurnZero.GobbsRetainedFifthTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AcquiredTail,
    AtRestWall,
    AtRestRestep,
    AtRestScene,
    AtRestTableGauge,
    SituatedCamera,
    CardMotor,
    CardRelationings,
    FurnishingSurface,
    HeadTailRegistration,
    InauguralComingAboard,
    ResponsiveApproach,
    RetainedFifth,
    TheatreStanding
  }

  @holding "retained-fifth"
  @source %{
    "path" => ["synthetic"],
    "descriptor" => %{"id" => "one-file", "revision" => "file-rev"}
  }

  setup_all do
    door = InauguralComingAboard.prepared()
    [_, pocket] = InauguralComingAboard.pockets(door)

    {:ok, lock} =
      InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

    ready =
      CardMotor.initial()
      |> command("inaugural_seat")
      |> command("inaugural_within", %{"direction" => 1})
      |> command("inaugural_rooming", %{"door" => door})
      |> command("inaugural_confirm", %{"lock" => lock})
      |> command("ordinary_aboard")

    first = ready |> draft("First synthetic File", 0) |> open()
    needle = command(first, "appoint_needle_from", %{"preceding" => 1})
    drafted = draft(needle, "Later File · retained opening", 1)

    %{ready: ready, first: first, draft: drafted, held: open(drafted), pivot: point(drafted, 30)}
  end

  test "exact elected Cross is checked against the ordinary writer and carries its next reference",
       s do
    blank = AtRestRestep.read(s.ready, @holding, nil)
    assert is_map(FurnishingSurface.ordinary_proposal(s.ready)["plane"])
    assert is_nil(blank.prepared)
    assert is_nil(blank.elected_line)
    assert is_nil(blank.acquired)
    assert {:error, _} = AtRestRestep.lock(nil, s.ready, @holding)

    prepared = AtRestRestep.read(s.draft, @holding, nil)
    assert prepared.prepared.preceding == 1
    assert prepared.prepared.preceding_corners == prepared.acquired.signed_corners
    assert is_nil(prepared.elected_line)
    plan = FurnishingSurface.ordinary_proposal(s.draft)
    elected = AtRestRestep.cross_election(plan)

    request = %{
      "holding" => @holding,
      "token" => FurnishingSurface.token(s.draft, plan),
      "expected_elected_line" => elected
    }

    moved =
      update_in(elected, ["plane", "corners", Access.at(0), Access.at(1)], &(&1 + 1.0e-12))

    for wrong <- [
          moved,
          Map.update!(elected, "from", &(&1 - 1)),
          Map.put(elected, "address", [0, 1])
        ] do
      assert {:error, "The exact elected Cross Line" <> _} =
               CardMotor.command(s.draft, :ft, "surface_open", %{
                 request
                 | "expected_elected_line" => wrong
               })
    end

    assert {:ok, filed} = CardMotor.command(s.draft, :ft, "surface_open", request)
    assert TheatreStanding.current_turn(filed)["plane"] == elected["plane"]
    acquired = AtRestRestep.read(filed, @holding, nil).acquired
    assert acquired.turn == 2
    assert acquired.signed_corners == prepared.prepared.signed_corners
  end

  test "embodying preserves the native signed body, finite section and Lily Pad source order",
       s do
    alias PublicSituationMachineTurnZero.Architecture.AtRestEmbodying

    witness = AtRestEmbodying.read(s.draft)
    a = witness.charts["A"]
    b = witness.charts["B"]
    assert a.seat == [3, 1, -3]
    assert_in_delta Enum.at(a.sacral, 2), -3.175, 1.0e-12
    assert a.unit_diagonal.endpoints == [[3, 0, -2], a.seat]
    assert_in_delta a.unit_diagonal.length, :math.sqrt(2), 1.0e-12
    assert b.sacral == CardRelationings.point(a.sacral, "B")
    assert b.sacral_to_monitor.inverse_residual < 1.0e-12
    assert a.eye_light |> Enum.uniq() |> length() == 2
    assert Enum.map(a.hands, & &1.office) == ["XT", "YT"]
    assert Enum.all?(a.hands, &(&1.index != &1.thumb))
    assert Enum.map(a.planes, & &1.index) == [-1, 0, 1]
    assert Enum.at(a.planes, 1).depth == 0
    assert Enum.at(a.planes, 2).depth == witness.half_depth
    assert witness.body_mount == nil
    assert witness.footprint_mount == nil
    assert witness.lily.mapping == nil

    for {left, right} <- Enum.zip(a.planes, b.planes) do
      assert Enum.map(left.corners, &CardRelationings.point(&1, "B")) == right.corners
      assert left.bounds == [[0, 1], [0, 1]]
    end

    assert Enum.map(witness.lily.intervals, & &1.addresses) == [[12, 24], [36, 48]]
    assert Enum.map(witness.lily.intervals, & &1.reverse_addresses) == [[24, 12], [48, 36]]

    assert AtRestEmbodying.read(%{"pocket" => %{"key" => "unregistered"}}).charts["A"].planes ==
             []
  end

  test "center ZERO keeps every original boundary address and rejects foreign domains" do
    alias PublicSituationMachineTurnZero.Architecture.AtRestOutreading

    for count <- [10, 12, 16, 24], index <- 0..count do
      boundary = AtRestOutreading.boundary(count, index)
      assert boundary.zero == div(count, 2)
      assert boundary.signed == index - boundary.zero
      assert AtRestOutreading.boundary_return(count, boundary.signed) == boundary
    end

    for count <- [10, 12, 16, 24] do
      assert AtRestOutreading.boundary(count, -1) == nil
      assert AtRestOutreading.boundary(count, count + 1) == nil
      assert AtRestOutreading.boundary_return(count, -div(count, 2) - 1) == nil
      assert AtRestOutreading.boundary_return(count, div(count, 2) + 1) == nil
    end

    assert AtRestOutreading.boundary(25, 12) == nil
    assert AtRestOutreading.boundary(12, 6.0) == nil
  end

  test "Outreading retains the bodily datum, distinct U addresses and reciprocal finite chords" do
    alias PublicSituationMachineTurnZero.Architecture.{AtRestOutreading, HelicalNext}
    helix = HelicalNext.reference()
    reading = AtRestOutreading.read(helix)
    assert reading.lettering.appointed_reference == [18, 25]
    assert reading.lettering.bodily_reference == [3, 4]
    assert reading.lettering.pretend.mark == nil
    assert reading.lettering.actual.appointed.id == "inscription-letter-13"
    assert reading.lettering.actual.finite_line == nil
    assert reading.termini.shared_endpoint == nil
    assert reading.charts["A"].fixed_seat == helix.seat

    assert reading.lettering.actual.contrary.id == "inscription-letter-5"
    assert Enum.map(reading.charts["B"].pretend_returns, & &1.id) == ["inscription-letter-13"]

    for {a, b} <- Enum.zip(reading.charts["A"].coil, reading.charts["B"].coil) do
      assert b.point == CardRelationings.point(a.point, "B")
      assert a.return_residual < 1.0e-12
      assert b.return_residual < 1.0e-12
      assert a.filed.return_address == a.address
      assert b.filed.return_address == b.address
      assert b.filed.inverse_residual < 1.0e-12
      assert a.reverse == Enum.map(a.direction, &(-&1))
      assert_in_delta a.return_weight + a.weight, 1, 1.0e-12
    end

    assert hd(reading.charts["A"].coil).point == hd(helix.stations).point
    assert List.last(reading.charts["A"].coil).point == List.last(helix.stations).point
    assert Enum.at(reading.charts["A"].coil, 8).degrees == 180
    assert Enum.at(reading.charts["A"].coil, 15).filed.sample == 6
    assert Enum.at(reading.charts["A"].coil, 17).filed.sample == 90
    assert_in_delta Enum.at(reading.charts["A"].coil, 17).filed.chord_gap, 0.114180701, 1.0e-8

    for %{from: from, toward: toward, forward: forward, reverse: reverse} <-
          reading.charts["B"].pretend_returns do
      refute from == toward
      assert reverse == Enum.map(forward, &(-&1))
    end

    assert AtRestOutreading.interpolate(helix, -0.5, "A") == nil
    assert AtRestOutreading.interpolate(helix, 16.5, "A") == nil
    assert AtRestOutreading.interpolate(helix, 8, "foreign") == nil
  end

  test "the adjoining registered planes preserve their signed faces and separate rays", s do
    alias PublicSituationMachineTurnZero.Architecture.{AtRestPlanes, NinthPerch}
    planes = AtRestPlanes.read(s.draft, NinthPerch.read())

    for {a, b} <- Enum.zip(planes.charts["A"], planes.charts["B"]), a.frame do
      assert b.frame.corners == Enum.map(a.frame.corners, &CardRelationings.point(&1, "B"))
      assert b.frame.inverse_residual < 1.0e-12
      refute a.rays.eye.origin == a.rays.light.origin

      for ray <- Map.values(a.rays), ray.hit && ray.reverse do
        assert_in_delta ray.hit.parameter, -ray.reverse.parameter, 1.0e-10
      end
    end

    assert hd(planes.charts["A"]).next.forward.translation != [0, 0, 0]
    assert List.last(planes.charts["A"]).frame == nil
  end

  test "NINTH reads invariant Table marks and the exact inverse alongside the authored File", s do
    assert {:ok, read} =
             AtRestTableGauge.table_reference(s.draft, "table-center", "table-support-1")

    assert {:ok, back} =
             AtRestTableGauge.table_reference(s.draft, "table-support-1", "table-center")

    assert read.marks == AtRestTableGauge.table_marks()
    assert read.marks == back.marks
    assert read.authored_file == @source["descriptor"]
    assert read.preceding_turn == 1
    assert read.inscription_binding == nil
    file = %{descriptor: @source["descriptor"], path: @source["path"]}
    alongside = AtRestTableGauge.alongside_authorship(s.draft, @holding, file, read)
    assert alongside.from == read.from and alongside.toward == read.toward
    assert alongside.term.revision == FurnishingSurface.read(s.draft)["authoredMarks"]["revision"]

    assert alongside.slate.centers["B"] ==
             CardRelationings.point(alongside.slate.centers["A"], "B")

    assert is_nil(AtRestTableGauge.alongside_authorship(s.draft, "foreign", file, read))
    stale = put_in(s.draft, ~w(furnishing_surface text), "Changed outside the accepted TERM")
    assert is_nil(AtRestTableGauge.alongside_authorship(stale, @holding, file, read))
    assert read.mounted_gauge == nil
    assert read.inverse_residual < 1.0e-12
    assert read.versus_return == back.offset
    assert read.charts["A"].from == [6, 3.02, -2]
    assert read.charts["B"].from == CardRelationings.point(read.charts["A"].from, "B")
    assert Enum.all?(~w(A B), &(read.charts[&1].toward == back.charts[&1].from))
    assert {:error, _} = AtRestTableGauge.table_reference(s.draft, "unsupported", "table-center")
  end

  test "seated WEDGING follows only the ordered same-Holding receipt", s do
    for {cards, index} <- [{s.first, 1}, {s.held, 2}] do
      w = AtRestRestep.read(cards, @holding, nil, 7).wedging
      assert w.binding.phase == "filed" and w.cob.turn == index
      assert w.binding.seated == 1 and w.binding.confirmation == 4
      assert w.inverse < 1.0e-12 and w.cubicle.ordered_error < 1.0e-12
      assert w.charts["A"].second == Enum.take(w.charts["A"].corners, 2)
      assert length(w.comparison) == 2
      assert Enum.all?(w.support, fn {_, value} -> is_nil(value) end)
      assert Enum.all?(w.cubicle.purchases, &is_nil(&1.signed_endpoints))
      assert w.reference != AtRestRestep.read(cards, @holding, nil, 8).wedging.reference
      refute AtRestRestep.read(cards, "other", nil, 7).wedging

      stale =
        update_in(
          cards,
          [
            "traversaling_purchase",
            "turns",
            Access.at(-1),
            "reciprocalSuccession",
            "firstXt",
            "occasion"
          ],
          fn _ -> -1 end
        )

      refute AtRestRestep.read(stale, @holding, nil, 7).wedging
    end
  end

  test "Pointing clamps to the filed shaft in either chart and refuses a changed receiver", s do
    alias PublicSituationMachineTurnZero.Architecture.SeatedWedging
    w = AtRestRestep.read(s.held, @holding, nil, 7).wedging

    for chart <- ~w(A B) do
      project = &CardRelationings.point(&1, chart)

      source = %{
        holding: @holding,
        turn: 2,
        file: %{"id" => w.binding.file},
        receiver_revision: 7,
        needle_occasion: 8
      }

      shaft = %{
        shaft: Enum.map([[0, 0, 0], [1, 0, 0]], project),
        cage_anchor: project.([4, 4, 0]),
        cage: "N",
        crossing: nil,
        inverse_residual: 0
      }

      elected = %{
        mark: %{"identity" => "second"},
        source: source,
        chart: chart,
        cage_face: "N",
        shaft_comparison: shaft
      }

      result = SeatedWedging.pointing(elected, w)
      assert result.parameter == 1.0 and result.nearest == project.([1, 0, 0])
      assert_in_delta result.gap, 5, 1.0e-12
      assert result.inverse < 1.0e-12
      assert result.ordered_xt_stock == w.comparison
      assert [seat, table] = result.prepared_stock_contacts
      assert seat.stock == "cb:seat" and seat.top_face_gap_at_entry < 0
      assert table.stock == "cb:table" and is_nil(table.permitted_bearing)
      refute result.load || result.support || result.consequential_turn
      refute SeatedWedging.pointing(put_in(elected.source.receiver_revision, 8), w)
      refute SeatedWedging.pointing(put_in(elected.source.holding, "other"), w)

      from = project.([3, 1.0, -3])
      toward = project.([3, 1.08, -3])

      finite =
        elected
        |> put_in([:shaft_comparison, :shaft], [from, toward])
        |> put_in([:shaft_comparison, :interval], %{
          minimum: %{shaft: from, cage: project.([4, 3.0, 0])}
        })
        |> SeatedWedging.pointing(w)

      assert finite.pan_underside.standing == :intersection
      assert_in_delta finite.pan_underside.parameter, 0.5, 1.0e-12
      assert_in_delta finite.oag_minimum.up_by, -1.0, 1.0e-12
      assert_in_delta finite.oag_minimum.out_by, 3 * :math.sqrt(2), 1.0e-12
      assert_in_delta finite.oag_minimum.physical_length, :math.sqrt(14), 1.0e-12
      assert finite.oag_minimum.inverse_residual < 1.0e-12
      refute finite.support || finite.load || finite.consequential_turn

      outside =
        put_in(elected.shaft_comparison.shaft, Enum.map([[1, 1.0, -3], [1, 1.08, -3]], project))
        |> SeatedWedging.pointing(w)

      assert outside.pan_underside.standing == :miss
      assert_in_delta outside.pan_underside.parameter, 0.5, 1.0e-12
    end
  end

  test "the two filed Card rails resolve the same Table stock throughout the clipped span" do
    alias PublicSituationMachineTurnZero.Architecture.AtRestRecursive
    rows = AtRestRecursive.card_intervals()
    assert length(rows) == 10

    for {row, i} <- Enum.with_index(rows), chart <- ~w(A B) do
      face = row[chart]
      assert face.id == CardMotor.face(i, chart)["id"]
      assert length(face.path) == 9
      assert face.interval.bounds == [i, i + 1]
      assert face.interval.inverse < 1.0e-12
      assert is_nil(face.interval.support) and is_nil(face.interval.passage)
      if i > 0, do: assert(hd(face.path) == List.last(Enum.at(rows, i - 1)[chart].path))
      if i != 5, do: assert(face.interval.spans == [])
    end

    assert_in_delta hd(Enum.at(rows, 3)["A"].interval.cuts).at, 3.777468, 1.0e-6
    row = Enum.at(rows, 5)

    for chart <- ~w(A B) do
      assert [%{stock: "cb:seat", bounds: [0, exit], begins_inside: true} = seat] =
               hd(rows)[chart].interval.contacts

      assert_in_delta exit, 0.101470579, 1.0e-9
      assert_in_delta seat.top_face_gap_at_entry, -0.034920680, 1.0e-9
      assert is_nil(seat.permitted_bearing)

      assert [%{stock: "cb:table", bounds: [entry, leave], permitted_bearing: nil}] =
               row[chart].interval.contacts

      assert_in_delta entry, 5.361329380, 1.0e-9
      assert_in_delta leave, 5.680500325, 1.0e-9
    end

    for {a, b} <-
          Enum.zip(
            AtRestRecursive.prepared_stock_contacts("A"),
            AtRestRecursive.prepared_stock_contacts("B")
          ) do
      assert a.bounds == b.bounds
      assert a.top_face_gap_at_entry == b.top_face_gap_at_entry
      assert Enum.map(a.limits, &CardRelationings.point(&1, "B")) == b.limits
    end

    for chart <- ~w(A B) do
      [a, b] = row[chart].interval.spans
      assert a.stock and b.stock
      assert [lo, 5.5] = a.bounds
      assert [5.5, hi] = b.bounds
      assert_in_delta lo, 5.4628, 1.0e-6
      assert_in_delta hi, 5.579030, 1.0e-6
      assert a.bore_margin > 0.72 and b.bore_margin > 0.72
      assert a.rim_margin > 0.41 and b.rim_margin > 0.41
    end

    for {a, b} <- Enum.zip(row["A"].interval.cuts, row["B"].interval.cuts) do
      assert CardRelationings.point(a.point, "B") == b.point
    end
  end

  test "mobile comparison inherits only the current local occurrence", s do
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})

    for cards <- [s.first, s.held] do
      wall = AtRestWall.bind(%{}, cards, sources, @holding)
      assert wall.cob.turn == current(cards)["index"]
      assert wall.cob.pin == receipt(cards)["pinning"]
      assert_in_delta wall.cob.net.hit.parameter, -4.929110, 1.0e-6
      refute wall.cob.net.hit.inside
      assert is_nil(wall.cob.net.mounted)
      assert wall.cob.phase.carried == current(cards)["deformation"]["fraction"]
      assert is_nil(AtRestWall.bind(%{}, cards, sources, "foreign").cob)

      stale =
        update_in(cards, ["traversaling_purchase", "turns", Access.at(-1)], fn turn ->
          put_in(turn, ~w(reciprocalSuccession tailLink current), "stale")
        end)

      assert is_nil(AtRestWall.bind(%{}, stale, sources, @holding).cob)
      assert is_nil(wall.facet_assignment)

      for side <- ~w(A B), n <- 0..9 do
        assert Enum.at(wall.cards, n).charts[side] == CardMotor.face(n, side)["id"]
      end

      tamp = SituatedCamera.tamping_reference(cards, sources, @holding)
      assert {:ok, "tamp"} = SituatedCamera.tamping_step(tamp, "square", "away")
      assert {:ok, "square"} = SituatedCamera.tamping_step(tamp, "tamp", "toward")
      assert {:error, _} = SituatedCamera.tamping_step(tamp, "tamp", "away")

      for side <- ~w(A B), name <- ~w(tamp square) do
        assert length(wall.tamping[name]) == 4
        assert is_map(SituatedCamera.tamping_comparison(tamp, name, side))
      end
    end
  end

  test "inaugural receipt uses the signed origin and the same Needle is sufficient for held advance",
       s do
    first = receipt(s.first)
    held = receipt(s.held)
    assert first["fifth"]["phase"] == "confirmed"
    assert first["fifth"]["purchase"]["inaugural"] == first["firstXt"]["origin"]
    assert first["fifth"]["purchase"]["fromHead"] == nil
    assert first["needleFrom"] == nil
    assert held["fifth"]["phase"] == "retained"
    assert held["fifth"]["purchase"] == first["fifth"]["purchase"]
    assert held["fifth"]["purchase"]["four"] == current(s.first)["plane"]["corners"]
    assert length(held["fifth"]["purchase"]["cloth"]) == 4
    assert held["fifth"]["purchase"]["fifthPoint"] == nil
    assert held["fifth"]["fromHead"] == Map.put(first["authoredHead"], "turn", 1)
    assert held["fifth"]["stitching"]["head"] == held["authoredHead"]
    assert held["fifth"]["stitching"]["receiving"]["chart"] == "B"
    assert held["fifth"]["stitching"]["receiving"]["predecessor"] == 1
    assert held["fifth"]["stitching"]["needleFrom"] == held["needleFrom"]["occasion"]
    assert held["revision"] != first["revision"]
    assert held["headTail"]["tail"] == first["headTail"]["tail"]
    assert held["fifth"]["pinning"] == first["headTail"]["tail"]["point"]

    third = s.held |> draft("Third File · same opening", 2) |> open()
    third_receipt = receipt(third)
    assert third_receipt["fifth"]["purchase"] == held["fifth"]["purchase"]
    assert third_receipt["fifth"]["fromHead"] == Map.put(held["authoredHead"], "turn", 2)
    assert third_receipt["pinning"] == held["pinning"]
  end

  test "A and B RE-REFERENCING reads the signed purchase without a new TURN", s do
    a = RetainedFifth.read(s.held, current(s.held), "A")
    b = RetainedFifth.read(s.held, current(s.held), "B")

    for key <- ~w(four cloth xtTowardYt ytTowardYt twoTowardThree) do
      assert b.purchase[key] == Enum.map(a.purchase[key], &CardRelationings.point(&1, "B"))
    end

    assert b.tail == CardRelationings.point(a.tail, "B")
    assert a.purchase["pointingable"]["source"] == b.purchase["pointingable"]["source"]
    assert a.purchase["pointingable"]["extent"] == b.purchase["pointingable"]["extent"]

    for side <- ~w(A B) do
      referenced = command(s.held, "re_reference", %{"face" => side})
      assert current(referenced) == current(s.held)
      assert referenced["piece"] == s.held["piece"]
      [reference | _] = referenced["events"]
      assert reference["operation"] == "re_reference"
      assert reference["reading"]["fifth"]["opening"] == 1
      returned = command(referenced, "return_reference", %{"face" => side})
      assert current(returned) == current(s.held)
      assert returned["views"][side] == s.held["views"][side]
    end
  end

  test "a pivot stays prospective through Return or stale confirmation, then establishes an opening only on capture",
       s do
    plan = FurnishingSurface.ordinary_proposal(s.pivot)
    prospective = RetainedFifth.prospective(s.pivot, plan)
    token = FurnishingSurface.token(s.pivot, plan)

    assert prospective["phase"] == "prospective"
    assert prospective["fromHead"] == Map.put(receipt(s.first)["authoredHead"], "turn", 1)
    assert prospective["regarding"]["pivot"] == 30
    assert current(s.pivot) == current(s.first)

    cancelled = regard(s.pivot, %{"action" => "return"})
    assert current(cancelled) == current(s.first)

    assert RetainedFifth.prospective(cancelled, FurnishingSurface.ordinary_proposal(cancelled)) ==
             nil

    assert {:error, _} =
             CardMotor.command(cancelled, :ft, "surface_open", %{
               "holding" => @holding,
               "token" => token
             })

    assert {:error, _} =
             CardMotor.command(s.pivot, :ft, "surface_open", %{
               "holding" => @holding,
               "token" => token,
               "framing" => "whole"
             })

    confirmed = open(s.pivot)
    purchase = receipt(confirmed)["fifth"]["purchase"]
    assert receipt(confirmed)["fifth"]["phase"] == "confirmed"
    assert purchase["opening"] == 2
    assert purchase["four"] == prospective["four"]
    assert purchase["regarding"] == prospective["regarding"]
    assert purchase["fromHead"] == prospective["fromHead"]
    assert receipt(confirmed)["pinning"] == receipt(s.first)["headTail"]["tail"]["point"]

    continued = confirmed |> draft("Third File · elected opening", 2) |> open()
    assert receipt(continued)["fifth"]["phase"] == "retained"
    assert receipt(continued)["fifth"]["purchase"] == purchase
    assert receipt(continued)["fifth"]["tail"] == purchase["openingTail"]

    for chart <- ~w(A B) do
      assert %{current: frame, previous: previous} = AcquiredTail.read(continued, chart)
      assert frame.here == previous.here
      [start | _] = receipt(continued)["road"]["path"]
      assert frame.departure == CardRelationings.point(start, chart)
    end
  end

  test "a borrowed same-coordinate Head is withheld by the signed receipt", s do
    substitute =
      update_in(s.held, ["traversaling_purchase", "turns", Access.at(-1)], fn turn ->
        put_in(turn, ~w(reciprocalSuccession fifth fromHead identity), "foreign Head")
      end)

    assert current(substitute)["plane"] == current(s.held)["plane"]
    refute AcquiredTail.intact?(substitute)
    refute RetainedFifth.read(substitute, current(substitute), "A")
  end

  test "an addressed opening retains the whole Tail and files the changed Road direction", s do
    elected =
      regard(s.draft, %{
        "action" => "point",
        "along" => 0,
        "pivot" => 9,
        "address" => [-0.125, -0.25]
      })
      |> open()

    before = receipt(elected)
    drafted = draft(elected, "Road terminal at the held addressed receiver", 2)
    later = open(drafted)
    after_open = receipt(later)
    old_tail = before["headTail"]["tail"]
    road_tail = get_in(after_open, ~w(headTail roadTerminal tail))

    assert current(later)["address"] == [-0.125, -0.25]
    assert after_open["fifth"]["phase"] == "retained"
    assert after_open["fifth"]["purchase"] == before["fifth"]["purchase"]
    assert after_open["headTail"]["tail"] == old_tail
    assert after_open["pinning"] == old_tail["point"]
    assert road_tail["point"] == old_tail["point"]
    refute road_tail["direction"] == old_tail["direction"]
    refute road_tail["from"] == old_tail["from"]

    persisted = Jason.decode!(Jason.encode!(current(elected)))
    proposal = FurnishingSurface.ordinary_proposal(drafted)
    road = FurnishingSurface.road_registration(proposal)
    readback = HeadTailRegistration.read(proposal, road, persisted)

    assert %{"contact" => %{point: _point}} = before["headTail"]["receiving"]["finite"]
    assert readback["receiving"]["finite"] == before["headTail"]["receiving"]["finite"]
  end

  test "a historical opening keeps its original receipt and can supply its exact signed purchase",
       s do
    historical =
      update_in(s.first, ["traversaling_purchase", "turns", Access.at(-1)], fn turn ->
        receipt = Map.delete(turn["reciprocalSuccession"], "fifth")
        Map.put(turn, "reciprocalSuccession", AcquiredTail.bind(nil, turn, receipt))
      end)

    assert AcquiredTail.intact?(historical)
    refute RetainedFifth.read(historical, current(historical), "A")

    after_upgrade = historical |> draft("Fresh after the historical receipt", 1) |> open()
    assert receipt(after_upgrade)["fifth"]["phase"] == "retained"
    assert receipt(after_upgrade)["fifth"]["purchase"] == receipt(s.first)["fifth"]["purchase"]

    assert hd(after_upgrade["traversaling_purchase"]["turns"]) == current(historical)
  end

  test "paired Bar preview preserves the signed draft and applies one native pose per edge", s do
    alias PublicSituationMachineTurnZero.Architecture.{
      AtRestScene,
      AtRestOnOn,
      Computatorium,
      TransverseRegarding
    }

    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    {:ok, state} = AtRestOnOn.begin(s.draft, sources, @holding, 7)
    [left, right] = state.instrument.bar.endpoints

    contacts = fn l, r ->
      [
        %{"id" => 11, "point" => left, "delta" => l},
        %{"id" => 22, "point" => right, "delta" => r}
      ]
    end

    data = %{
      "source" => state.instrument.bar.source,
      "token" => state.token,
      "side" => "A",
      "contacts" => contacts.(0, 0)
    }

    preview = fn patch ->
      AtRestOnOn.preview_pair(state, 7, s.draft, @holding, Map.merge(data, patch))
    end

    pose = fn delta ->
      TransverseRegarding.move_section(
        Computatorium.reference(),
        %{state.approach | bar_scan: state.approach.bar_scan + delta},
        state.subject.receiver["corners"]
      ).points
    end

    assert state.prepared_seam == Computatorium.reference().seam

    assert {:error, _} =
             AtRestOnOn.preview_pair(
               Map.delete(state, :prepared_seam),
               7,
               s.draft,
               @holding,
               data
             )

    for side <- ~w(A B),
        {l, r} <- [{0, 0}, {1, 1}, {-1, -1}, {-2, -2}, {1, -1}, {1, 2}, {0, 1}, {-1, 0}] do
      assert {:ok, ^state, %{pair: pair}} =
               preview.(%{"side" => side, "contacts" => contacts.(l, r)})

      assert pair.receiver_revision == 7
      assert is_nil(pair.registration.cuts) == (l != r)
      assert is_nil(pair.directed) == (l != r)

      if pair.directed do
        field = pair.directed.charts[side].from_field
        back = pair.directed.charts[side].toward_field
        assert field.from == back.toward and field.toward == back.from
        assert_in_delta field.incidence + back.incidence, 0, 1.0e-12
        assert is_nil(pair.directed.purchase)
      end

      assert pair.registration.residual < 1.0e-12
      assert pair.registration.common == pair.station + (l + r) / 2
      assert pair.registration.differential == (r - l) / 2
      assert is_nil(pair.registration.width) and is_nil(pair.registration.station_arrival)
      assert pair.subject.revision == state.subject.revision
      assert pair.side == side
      assert pair.wedging.binding.receiver_revision == 7
      assert Enum.map(pair.wedging.contacts, & &1.id) == [11, 22]
      assert is_nil(pair.wedging.stock_contact) and is_nil(pair.wedging.receipt)
      assert pair.common - pair.differential == l and pair.common + pair.differential == r
      assert pair.subject.pocket == state.subject.pocket
      assert pair.prior == pose.(0)
      [a, _, _, d] = pose.(l)
      [_, b, c, _] = pose.(r)
      assert pair.corners == [a, b, c, d]
    end

    [a, b] = contacts.(1, 1)

    for patch <- [
          %{"contacts" => [a]},
          %{"contacts" => [a, %{b | "id" => 11}]},
          %{"contacts" => [b, a]},
          %{"contacts" => [a, %{b | "point" => left}]},
          %{"contacts" => [%{a | "point" => [0, 0, 0]}, b]},
          %{"contacts" => contacts.(6, 0)},
          %{"contacts" => contacts.(0, -6)},
          %{"source" => "foreign"},
          %{"token" => "old"},
          %{"side" => "other"}
        ] do
      assert {:error, _} = preview.(patch)
    end

    assert {:error, _} = AtRestOnOn.preview_pair(state, 8, s.draft, @holding, data)
    assert {:error, _} = AtRestOnOn.preview_pair(state, 7, s.draft, "other", data)
    assert {:error, _} = AtRestOnOn.preview_pair(state, 7, s.held, @holding, data)

    assert {:error, _} =
             AtRestOnOn.preview_pair(%{state | closure: %{}}, 7, s.draft, @holding, data)

    assert {:ok, moved, _} =
             AtRestOnOn.operate(
               state,
               7,
               Map.merge(data, %{"operation" => "move", "point" => left, "station" => 1})
             )

    assert {:error, _} = AtRestOnOn.preview_pair(moved, 7, s.draft, @holding, data)

    assert {:ok, ^moved, %{pair: %{station: 1}}} =
             AtRestOnOn.preview_pair(moved, 7, s.draft, @holding, %{data | "token" => moved.token})
  end

  test "a later purchase takes the prior terminal without replacing the filed section", s do
    alias PublicSituationMachineTurnZero.Architecture.AtRestStringing
    before = :erlang.term_to_binary(s.first)
    first = AtRestStringing.returned_section(s.first, @holding)
    assert first
    assert first == AtRestStringing.returned_section(s.draft, @holding)
    assert first == AtRestStringing.returned_section(s.pivot, @holding)
    assert first.section["sourceInterval"] == [0, 0.04]
    assert [0, length] = first.section["developedInterval"]
    assert_in_delta length, 0.14368450284954332, 1.0e-12
    assert first.charts["A"].filed_return == current(s.first)["return"]
    refute first.charts["A"].filed_return == first.charts["A"].terminal
    assert first.file["revision"] == "file-rev"

    sources =
      Map.new(PublicSituationMachineTurnZero.Architecture.AtRestScene.read().things, &{&1.id, &1})

    material = AtRestStringing.read(s.draft, sources, @holding)
    assert material.acquired.revision == first.revision
    refute material.draft_revision == first.revision
    assert first.head == receipt(s.first)["authoredHead"]["identity"]
    refute first.next_origin || first.next_toe || first.landing_receipt || first.debit
    next = AtRestStringing.returned_section(s.held, @holding)
    assert next.predecessor && next.occurrence != first.occurrence
    assert next.inherited_occurrence == first.occurrence
    assert first.charts["A"].basis == current(s.first)["plane"]["basis"]
    refute first.charts["A"].trailing == first.charts["A"].section_end

    for chart <- ~w(A B) do
      assert first.charts[chart].direction ==
               receipt(s.first)["headTail"]["tail"]["charts"][chart]["direction"]
    end

    assert next.section == first.section
    assert next.revision != first.revision
    assert next.opening == first.opening

    for chart <- ~w(A B) do
      assert next.charts[chart].inherited_from == first.charts[chart].terminal

      assert [first.charts[chart].leading, first.charts[chart].trailing] ==
               List.last(HeadTailRegistration.acquired(current(s.first), chart).faces_and_toes)
    end

    assert hd(s.held["traversaling_purchase"]["turns"]) == current(s.first)
    assert before == :erlang.term_to_binary(s.first)
  end

  test "foreign, stale, substituted or reversed returns yield no purchase reference", s do
    alias PublicSituationMachineTurnZero.Architecture.AtRestStringing
    refute AtRestStringing.returned_section(s.first, "foreign")
    path = ["traversaling_purchase", "turns", Access.at(-1)]
    r = path ++ ["reciprocalSuccession"]

    for {key, change} <- [
          {path ++ ["return"], fn _ -> [0, 0, 0] end},
          {r ++ ~w(ribbonSection holding), fn _ -> "foreign" end},
          {r ++ ~w(ribbonSection revision), fn _ -> "stale" end},
          {r ++ ~w(ribbonSection sourcePurchase), &Enum.reverse/1},
          {r ++ ~w(headTail tail direction), fn v -> Enum.map(v, &(-&1)) end},
          {r ++ ~w(road path), &Enum.reverse/1},
          {r ++ ~w(headTail carrier nativeToes), &Enum.reverse/1},
          {r ++ ~w(authoredMarks marks), &Enum.reverse/1},
          {r ++ ~w(authoredMarks source descriptor revision), fn _ -> "stale" end},
          {r ++ ~w(tailLink current), fn _ -> "stale" end}
        ] do
      refute AtRestStringing.returned_section(update_in(s.first, key, change), @holding)
    end

    changed =
      put_in(
        s.held,
        ["traversaling_purchase", "turns", Access.at(0), "reciprocalSuccession", "revision"],
        "different"
      )

    refute AtRestStringing.returned_section(changed, @holding)
  end

  test "one Wall carries distinct calibrated TURNs and ordered projections", s do
    alias PublicSituationMachineTurnZero.Architecture.AtRestStringing
    first = AtRestStringing.returned_section(s.first, @holding)
    second = AtRestStringing.returned_section(s.held, @holding)
    a = first.wall_calibration
    b = second.wall_calibration
    assert a.receiver && a.receiver == b.receiver
    assert_in_delta a.receiver.zero_plane_depth, -2.242, 0.001
    assert a.receiver.door == s.first["inaugural_coming_aboard"]["evidence"]["door"]

    for side <- ~w(A B) do
      face = a.receiver.charts[side]
      purchase = RetainedFifth.read(s.first, current(s.first), side).purchase
      assert face.aperture == purchase["four"]
      assert face.registration["transported"] == purchase["cloth"]
      assert face.tail == purchase["openingTail"]
      assert face.lines["xtTowardYt"] == purchase["xtTowardYt"]
      assert face.lines["ytToXt"] == Enum.reverse(face.lines["xtTowardYt"])
      assert List.last(face.lines["xtTowardYt"]) != hd(face.lines["ytTowardYt"])
      assert hd(face.lines["ytTowardYt"]) == face.tail
      assert face.registration["inverseResidual"] < 1.0e-9
    end

    for key <- [
          :cup_placement,
          :elected_receiver,
          :rear_frame,
          :resounding,
          :unbuttoning,
          :material_acceptance
        ],
        do: assert(Map.fetch!(a.receiver, key) == nil)

    changed = put_in(s.first, ~w(inaugural_coming_aboard evidence door), "foreign")
    refute AtRestStringing.returned_section(changed, @holding).wall_calibration.receiver
    assert a.wall == b.wall
    assert b.preceding == a.index
    assert b.index == [2, second.pocket, second.address]
    assert a.opened_at == b.opened_at and b.opened_at == 1
    assert b.charts == a.charts
    assert b.calibration == a.calibration
    assert b.seven["humanFraction"] == nil
    assert b.seven["particular"] == nil
    assert_in_delta b.seven["remaining"], b.developed - b.chord, 1.0e-12
    assert [known, nil, nil] = Enum.map(a.wall["legs"], & &1["knownExtent"])
    assert_in_delta known, 4 * :math.sqrt(2), 1.0e-12
    assert a.wall["alignment"] == nil
    refute a.charts["A"].card == a.charts["B"].card

    for chart <- ~w(A B) do
      signed = b.charts[chart]
      point = &CardRelationings.point(&1, chart)
      assert signed.path == Enum.map(CardMotor.source()["wall"]["path"], point)

      assert [signed.projected_leading, signed.projected_trailing] ==
               Enum.map(receipt(s.held)["headTail"]["carrier"]["projectedToes"], point)

      assert signed.zero == point.([3, 0, -2])
      assert signed.sacral == point.(current(s.held)["sacral"])
    end

    for {key, value} <- [
          {~w(anchored preceding), nil},
          {~w(anchored seven remaining), -1},
          {~w(anchored fromFace), "B"},
          {~w(groundwardZero), [0, 0, 0]},
          {~w(sacral), [0, 0, 0]}
        ] do
      changed = put_in(s.held, ["traversaling_purchase", "turns", Access.at(-1)] ++ key, value)
      refute AtRestStringing.returned_section(changed, @holding).wall_calibration
    end

    refute AtRestStringing.wall_election(s.held, @holding)
  end

  test "a prospective Theatre Wall requires the exact election and both Lanterning Bugs" do
    alias PublicSituationMachineTurnZero.Architecture.{AtRestStringing, CardThreshold}
    [first, second] = CardThreshold.source()["pockets"]

    setup =
      CardMotor.initial()
      |> Map.put("developed_pretend", true)
      |> command("originate_rooming", %{"name" => "PRETEND", "door" => "ROOMING/01"})
      |> command("take_seat")

    prior =
      for {p, i} <- Enum.with_index([first, second, first, second, first, second, first]),
          reduce: setup do
        c ->
          c
          |> command("puff_seat")
          |> command("elect_pocket", %{"id" => p["key"]})
          |> command("open_pocket", %{"id" => p["key"], "preceding" => i})
      end

    made =
      prior
      |> command("puff_seat")
      |> command("fashion", %{"text" => "G · continuing at SEVEN", "door" => "ROOMING/01"})

    pending =
      made
      |> command("regard_posture", %{"posture" => "CLASPING"})
      |> command("stage_clasped", %{"id" => made["piece"]["id"]})
      |> command("theatre_elect", %{"u" => "0.12", "v" => "-0.08", "index" => 2})

    refute AtRestStringing.wall_election(pending, @holding)
    poised = command(pending, "theatre_rule", %{"condition" => "seated", "effect" => "footing"})

    assert %{from: 7, fraction: 0.5, address: [0.12, -0.08], acquired: false} =
             e = AtRestStringing.wall_election(poised, @holding)

    assert e.origin["B"] == CardRelationings.point(e.origin["A"], "B")
    assert current(poised) == current(prior)
    refute AtRestStringing.wall_election(poised, "foreign")

    for {key, value} <- [
          {~w(theatre_standing election preceding), nil},
          {~w(views A interpolation), 0.75},
          {~w(pocket_reference address), [0, 0]}
        ] do
      refute AtRestStringing.wall_election(put_in(poised, key, value), @holding)
    end
  end

  test "reuse stays inside one prospective Road and preserves both Toe orders", s do
    alias PublicSituationMachineTurnZero.Architecture.RibbonSection

    for c <- [s.draft, s.pivot] do
      proposal = FurnishingSurface.ordinary_proposal(c)
      road = FurnishingSurface.road_registration(proposal)
      prior = current(c)
      {record, section} = HeadTailRegistration.read_with_section(proposal, road, prior)
      assert record === HeadTailRegistration.read(proposal, road, prior)
      assert section === RibbonSection.section(road)
      assert record["carrier"]["identity"] == RibbonSection.identity(road)

      for {key, face} <- [{"nativeToes", "native"}, {"projectedToes", "projection"}] do
        assert record["carrier"][key] == Enum.map(~w(leadingToe trailingToe), &section[face][&1])
      end
    end
  end

  test "confirmed FROM WITHIN address resolves to its filed numeric pair only with its event" do
    alias PublicSituationMachineTurnZero.Architecture.AtRestStringing
    door = InauguralComingAboard.prepared()
    [first, _] = InauguralComingAboard.pockets(door)

    {:ok, lock} =
      InauguralComingAboard.prospect(door, first["key"], [0, 0], ResponsiveApproach.initial())

    ready =
      CardMotor.initial()
      |> command("inaugural_seat")
      |> command("inaugural_within", %{"direction" => 1})
      |> command("inaugural_rooming", %{"door" => door})
      |> command("inaugural_confirm", %{"lock" => lock})
      |> command("ordinary_aboard")

    data =
      Map.merge(InauguralComingAboard.successor_candidate(ready), %{
        "address" => [0, 0],
        "placement" => "from-within"
      })

    {:ok, next} = InauguralComingAboard.successor_prospect(ready, data)

    cards =
      ready
      |> command("inaugural_successor", %{
        "lock" => next,
        "face" => "A",
        "expected_sequence" => ready["sequence"],
        "expected_holding" => @holding
      })
      |> draft("Successor File", 0)
      |> open()

    reading = AtRestStringing.returned_section(cards, @holding)
    assert reading.wall_calibration.receiver.confirmation == ready["sequence"] + 1
    assert reading.pocket == next["source"]
    altered = put_in(cards, ~w(inaugural_coming_aboard successor address), [0, 1])
    refute AtRestStringing.returned_section(altered, @holding).wall_calibration.receiver
  end

  test "elect a finite origin only in the current Holding without inferring Monitor depth", s do
    alias PublicSituationMachineTurnZero.Architecture.{AtRestSeatBack, AtRestScene, Computatorium}

    import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
      only: [add: 2, scale: 2, norm: 1, sub: 2]

    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    cards = s.first
    seat = AtRestSeatBack.read(cards, sources)
    assert is_nil(seat.reference)
    [a, b] = seat.receivers
    refute a.native_receipt
    assert b.native_receipt

    for receiver <- [a, b] do
      assert {:ok, %{reference: ref}} =
               AtRestSeatBack.elect(cards, sources, @holding, receiver.key)

      assert ref.pocket == receiver.key

      assert ref.source ==
               if(receiver.native_receipt, do: "locative address", else: "prepared center")

      refute ref.acquired or ref.mounted

      for {unit, six, range} <- [{"ft", "6", ""}, {"m", "3", "0.5"}] do
        assert {:ok, reading} =
                 AtRestSeatBack.measure(ref, %{"unit" => unit, "six" => six, "range" => range})

        assert reading.plane == (range == "")
        assert reading.half * 2 == reading.six
        assert reading.eight == reading.six * 4 / 3

        for side <- ~w(A B) do
          pose = reading.charts[side]
          assert_in_delta norm(pose.room), reading.range, 1.0e-9
          assert pose.residual < 1.0e-9
          assert norm(sub(pose.inverse, reading.charts["A"].native)) < 1.0e-9
          cup = ref.charts[side].cup_reference
          assert cup.placement == nil
          assert cup.seat == CardRelationings.point([3, 1, -3], side)
          assert cup.cup == CardRelationings.point([3, 1.81, -3.69], side)
          refute cup.hit && cup.hit.inside && cup.hit.parameter >= 0 && cup.hit.parameter <= 1
        end
      end

      for {unit, six, range} <- [
            {"", "6", ""},
            {"m", "0", ""},
            {"ft", "1e309", ""},
            {"ft", "1e-310", ""},
            {"m", "6", "1e-30"},
            {"yd", "6", "-1"},
            {"m", "6", "999"},
            {"m", "6", "0"}
          ] do
        assert {:error, _} =
                 AtRestSeatBack.measure(ref, %{"unit" => unit, "six" => six, "range" => range})
      end

      assert is_nil(ref.monitor_depth)
      %{across: x, up: y, out: z} = Computatorium.axes()

      restored =
        seat.from_here
        |> add(scale(x, ref.across))
        |> add(scale(y, ref.up_by))
        |> add(scale(z, ref.out_by))

      assert norm(sub(restored, receiver.target)) < 1.0e-9

      for side <- ~w(A B) do
        c = ref.charts[side]
        assert c.origin == CardRelationings.point(receiver.target, side)
        assert c.eye["receiving"]["inside"]
        assert norm(sub(c.inverse, receiver.target)) < 1.0e-9
        on_ray = fn range -> add(c.eye["origin"], scale(c.eye["direction"], range)) end
        assert norm(sub(on_ray.(c.eye_range), c.origin)) < 1.0e-9
        assert norm(sub(on_ray.(c.eye_range / 2), c.origin)) > 0.1
      end

      assert {:error, _} = AtRestSeatBack.elect(cards, sources, "foreign", receiver.key)
    end

    assert {:error, _} = AtRestSeatBack.elect(cards, sources, @holding, "unregistered")
    stale = put_in(cards, ~w(inaugural_coming_aboard evidence address), [999, 999])
    assert {:error, _} = AtRestSeatBack.elect(stale, sources, @holding, b.key)
    assert seat == AtRestSeatBack.read(cards, sources)
  end

  defp current(cards), do: TheatreStanding.current_turn(cards)
  defp receipt(cards), do: current(cards)["reciprocalSuccession"]

  defp draft(cards, text, preceding) do
    cards
    |> command("ordinary_text", %{
      "text" => text,
      "turn" => to_string(preceding),
      "draft_source" => @source
    })
    |> command("ordinary_square", %{"index" => 3})
  end

  defp point(cards, degrees),
    do: regard(cards, %{"action" => "point", "along" => 0, "pivot" => degrees})

  defp regard(cards, data),
    do:
      command(
        cards,
        "ordinary_regarding",
        Map.put(data, "occasion", FurnishingSurface.ordinary_occasion(cards))
      )

  defp open(cards) do
    plan = FurnishingSurface.ordinary_proposal(cards)
    command(cards, "surface_open", %{"token" => FurnishingSurface.token(cards, plan)})
  end

  defp command(cards, operation, data \\ %{}) do
    assert {:ok, next} =
             CardMotor.command(cards, :ft, operation, Map.put(data, "holding", @holding))

    next
  end
end
