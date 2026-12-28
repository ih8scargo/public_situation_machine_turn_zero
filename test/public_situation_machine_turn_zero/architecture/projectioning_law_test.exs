defmodule PublicSituationMachineTurnZero.Architecture.ProjectioningLawTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestHarbor,
    AtRestOutreading,
    AtRestScene,
    BoundedStageOne,
    CardMotor,
    CardRelationings,
    ConditionalCorrespondencing,
    HelicalNext,
    InscriptionResolution,
    ProjectioningLaw,
    ProjectioningLawU13,
    RoundaboutRegarding,
    SeventhReference
  }

  test "the available Cage and signed phase observations keep integrated qualification closed" do
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    phase = BoundedStageOne.phase_registration(sources)
    law = ProjectioningLaw.read(phase)
    assert law.catalogue.inscription == "THE PUBLIC SITUATION MACHINE"
    assert length(law.catalogue.letters) == 25

    assert [
             %{id: "inscription-letter-18", glyph: "N", interval: [0.68, 0.72]},
             %{id: "inscription-letter-19", glyph: "M", interval: [0.72, 0.76]}
           ] = Enum.slice(law.catalogue.letters, 17, 2)

    assert_in_delta phase.margin, -0.15, 1.0e-9
    assert phase.closed_eye.a.hit.inside
    refute phase.closed_light.a.hit.inside
    refute phase.closed_light.b.hit.inside
    assert law.opening.phase.moving_pan_polygon == nil

    assert {:error, [bar, opening, half_turn, gallery, u13]} =
             ProjectioningLaw.require_integrated(law)

    assert bar =~ "26-to-25"
    assert opening =~ "forward"
    assert half_turn =~ "ASSENT"
    assert gallery =~ "Cage-to-Gallery"
    assert u13 =~ "Mounted U13 maximum UP height"

    assert {:ok, %{id: "inscription-letter-13"}} = ProjectioningLaw.workshop_projection(law, "A")
    assert {:error, [_]} = ProjectioningLaw.workshop_projection(law, "C")

    letters = InscriptionResolution.letters()
    [first, second | remaining] = letters

    for changed <- [
          Enum.drop(letters, 3),
          [second, first | remaining],
          [first, first | remaining],
          put_in(letters, [Access.at(17), "samples", Access.at(-1), "purchase"], 17.5)
        ] do
      assert {:error, [refusal]} =
               phase |> ProjectioningLaw.read(changed) |> ProjectioningLaw.require_integrated()

      assert refusal =~ "ordered native 25-letter"

      assert {:error, [^refusal]} =
               phase
               |> ProjectioningLaw.read(changed)
               |> ProjectioningLaw.workshop_projection("A")
    end
  end

  test "the 26/25 center trial retains every civic and displayed boundary with no installed measure" do
    registered = InscriptionResolution.letters()
    catalogue = ProjectioningLaw.catalogue(registered)
    extent = ProjectioningLaw.extent_correspondence(catalogue)
    trial = extent.comparison
    assert trial.original == "inscription-letter-13"
    assert trial.letter_center / extent.letter_extents == trial.bar_center / extent.bar_extents
    assert trial.end_halves == [[0, 0.5], [25.5, 26]]
    assert trial.offset == 0.5
    assert extent.ordered_signed_measure == nil

    for %{"id" => id, "index" => civic} <- registered do
      address = trial.addresses[id]
      assert address.civic_ordinal == civic
      assert address.displayed_ordinal == civic + 1
      assert address.letter_boundaries == [civic - 1, civic]

      assert Enum.map(address.trial_bar_boundaries, &(&1 - trial.offset)) ==
               address.letter_boundaries
    end

    changed = List.update_at(registered, 12, &Map.put(&1, "samples", []))
    refused = changed |> ProjectioningLaw.catalogue() |> ProjectioningLaw.extent_correspondence()
    assert refused.comparison == nil
    assert refused.ordered_signed_measure == nil
  end

  test "prepared dial repeats bearing with signed elevation in both charts" do
    coil = HelicalNext.reference()

    for chart <- ["A", "B"] do
      stations = Enum.map(0..16, &HelicalNext.regarding_station(coil, chart, &1))
      assert Enum.map(stations, & &1.station.degrees) == Enum.map(0..16, &(&1 * 45))
      [start, first_turn, second_turn] = Enum.map([0, 8, 16], &Enum.at(stations, &1))
      assert Enum.map([start, first_turn, second_turn], & &1.station.ordinal) == [0, 0, 0]
      assert Enum.map([start, first_turn, second_turn], & &1.station.winding) == [0, 1, 2]
      assert start.signed_elevation == 0
      assert second_turn.signed_elevation > first_turn.signed_elevation
      assert_in_delta second_turn.signed_elevation, 2 * first_turn.signed_elevation, 1.0e-12
      assert HelicalNext.regarding_station(coil, chart, 17) == nil
    end
  end

  test "U13 keeps appointed CENTER, two tines, signed Bearing and distinct source Return" do
    letters = InscriptionResolution.letters()
    law = ProjectioningLaw.read(%{opened_yt_toward_yt: nil}, letters)
    u = law.u13
    assert u.id == "inscription-letter-13"
    assert u.normalized_center == 0.5
    assert u.contrary.id == "inscription-letter-5"
    assert u.center == [15, 3, 0]
    assert u.zeroeth.direction == [0, 0, 1]
    assert u.historical_froms == [3, 8, 13, 18, 23]
    assert length(u.slices) == 25
    assert u.locking.direction == [-3, 3, 0]
    assert u.locking.remainder == 45
    assert u.locking.incidence == :coplanar_arrival_at_U13_not_transverse_passage
    assert u.actual_return.finite_line == nil
    assert u.civic_cage.allocation == List.duplicate([-0.5, 0.5], 3)
    refute u.civic_cage.leading_toe == u.civic_cage.trailing_toe
    assert u.civic_cage.material_receipt == nil
    assert u.historical_return.forward_cut.inside
    assert_in_delta u.historical_return.forward_cut.parameter, 0.6, 1.0e-12
    assert_in_delta u.historical_return.reverse_cut.parameter, 0.4, 1.0e-12
    assert u.maximum_projectioning_height == nil
    assert u.workshop_highest["index"] == 9
    assert u.stitching.performed == nil
    assert u.stitching.airplane_receiver == nil
    assert Enum.map(u.native_stock, & &1.id) == ~w(room:outer-u room:inner-u room:within-u)

    assert Enum.map(u.stitching.letters, &Enum.map(&1.toes, fn toe -> toe.id end)) ==
             List.duplicate(["leading", "trailing"], 4)

    for chart <- ["A", "B"] do
      signed = u.charts[chart]
      assert signed.center == CardRelationings.point(u.center, chart)
      assert signed.historical_return == Enum.reverse(signed.historical_inverse)
      assert signed.inverse_residual < 1.0e-12
      assert length(signed.tines) == 2
      assert Enum.at(signed.slices, 12).point == signed.center
    end

    for held <- [
          %{u | id: u.contrary.id},
          %{u | cage_center: u.contrary.cage_center},
          %{u | center: [15, 4, 0]},
          %{u | tines: [hd(u.tines)]},
          %{u | native_tines: []},
          %{u | enclosure: []},
          %{u | tines: [hd(u.tines), hd(u.tines)]},
          put_in(u.zeroeth.direction, [0, 0, -1]),
          put_in(u.historical_return.line, [[15, 3, 0], [15, 3, 2]]),
          put_in(u.actual_return.finite_line, u.historical_return.line),
          %{u | maximum_projectioning_height: 3}
        ] do
      refute ProjectioningLawU13.registered?(held)
      assert {:error, [refusal]} = ProjectioningLaw.require_integrated(%{law | u13: held})
      assert refusal =~ "U13"
      assert {:error, [^refusal]} = ProjectioningLaw.workshop_projection(%{law | u13: held}, "A")
    end

    displaced = put_in(letters, [Access.at(12), "samples", Access.at(4), "point"], [3, 3, 3])
    assert %{refusal: refusal} = ProjectioningLaw.u13(displaced)
    assert refusal =~ "U13 CENTER"

    changed_edge = put_in(letters, [Access.at(12), "samples", Access.at(0), "point"], [4, 5, 6])
    assert %{letters: [_ | _]} = ProjectioningLaw.catalogue(changed_edge)
    assert %{refusal: edge_refusal} = ProjectioningLaw.u13(changed_edge)
    assert edge_refusal =~ "U13 CENTER"

    relabelled = put_in(letters, [Access.at(12), "word"], "PUBLIC")
    assert %{letters: [_ | _]} = ProjectioningLaw.catalogue(relabelled)
    assert %{refusal: word_refusal} = ProjectioningLaw.u13(relabelled)
    assert word_refusal =~ "U13 CENTER"
  end

  test "catalogue identity preserves its office while altered native geometry refuses registration" do
    phase = %{opened_yt_toward_yt: nil}
    letters = InscriptionResolution.letters()
    assert ProjectioningLaw.catalogue(letters).geometry == %{standing: "REGISTERED", refused: []}

    for {index, field, value} <- [
          {4, "tangent", [0, 0, -1]},
          {17, "point", [3, 3, 3]},
          {18, "left", [0, 0, 0]}
        ] do
      changed = put_in(letters, [Access.at(index), "samples", Access.at(0), field], value)
      id = "inscription-letter-#{index + 1}"
      law = ProjectioningLaw.read(phase, changed)

      assert length(law.catalogue.letters) == 25
      assert law.catalogue.geometry == %{standing: "REFUSED", refused: [id]}
      assert {:error, [refusal]} = ProjectioningLaw.require_integrated(law)
      assert refusal =~ id
      assert {:error, [^refusal]} = ProjectioningLaw.workshop_projection(law, "B")
    end
  end

  test "four ordered native squares reciprocate without electing the proposed Resolutionings" do
    a = AtRestOutreading.face_references("A")
    b = AtRestOutreading.face_references("B")

    assert Enum.map(a, & &1.id) ==
             ~w(grounded-HERE constitutional:HERE monitor-FOUR-projected-HERE field-side)

    for {here, across} <- Enum.zip(a, b) do
      assert here.id == across.id
      assert across.origin == CardRelationings.point(here.origin, "B")
      assert across.boundary == Enum.map(here.boundary, &CardRelationings.point(&1, "B"))
      assert here.mounted_receiver == nil
      assert across.mounted_receiver == nil

      for {left, right} <- Enum.zip(here.candidates, across.candidates) do
        assert left.boundary_index == right.boundary_index
        assert right.point == CardRelationings.point(left.point, "B")
        assert left.resolutioning == nil
        assert right.resolutioning == nil
        assert left.residual < 1.0e-12
        assert right.residual < 1.0e-12

        Enum.zip_with(left.local, right.local, fn x, y -> assert_in_delta x, y, 1.0e-12 end)
      end
    end
  end

  test "historical CENTER offsets reciprocate without binding a finite receiver" do
    u13 = ProjectioningLaw.u13(InscriptionResolution.letters())
    source = CardRelationings.source()["squares"]
    a = AtRestOutreading.face_references("A", u13)
    b = AtRestOutreading.face_references("B", u13)

    for {left, right} <- Enum.zip(a, b) do
      assert left.historical_center.point == [15, 3, 0]
      assert right.historical_center.point == [18, 5.02, -2.6]
      assert left.historical_center.bearing == [0, 0, 1]
      assert right.historical_center.bearing == [0, 1, 0]
      assert left.center_comparison.residual < 1.0e-12
      assert right.center_comparison.residual < 1.0e-12
      assert left.mounting_refusal =~ "one owner-local finite receiver"

      for {corner_a, corner_b} <- Enum.zip(left.candidates, right.candidates) do
        assert corner_a.boundary_index == corner_b.boundary_index
        assert corner_a.receiver == nil and corner_b.receiver == nil
        assert corner_a.resolutioning == nil and corner_b.resolutioning == nil

        for corner <- [corner_a, corner_b] do
          comparison = corner.center_comparison
          assert comparison.residual < 1.0e-12
          assert comparison.reverse == Enum.map(comparison.forward, &(-&1))
          assert comparison.face_reverse == Enum.map(comparison.face_forward, &(-&1))
        end

        [x, y, z] = corner_a.center_comparison.forward
        expected = [x, z, -y]

        Enum.zip_with(expected, corner_b.center_comparison.forward, fn x, y ->
          assert_in_delta x, y, 1.0e-12
        end)

        Enum.zip_with(
          corner_a.center_comparison.face_forward,
          corner_b.center_comparison.face_forward,
          fn x, y ->
            assert_in_delta x, y, 1.0e-12
          end
        )
      end
    end

    placed = List.last(a)
    crossing = List.last(source)["sourceBoundary"]
    candidate_points = Enum.map(placed.candidates, & &1.point)
    assert candidate_points == Enum.take(List.last(source)["boundary"], 4)
    assert candidate_points != Enum.take(crossing, 4)
    refute Enum.at(candidate_points, 1) == Enum.at(candidate_points, 3)

    assert Enum.all?(AtRestOutreading.face_references("A", %{refusal: "held"}), fn square ->
             square.historical_center == nil and square.center_comparison == nil
           end)
  end

  test "source inscriptions distinguish centered Letter, crossing, spaces and fourth word" do
    [for_read, four_read] = SeventhReference.inscription_references()
    ancestry = SeventhReference.inscription_ancestry()

    assert ancestry["centering"] == ["THEPUBLICSIT", "U", "ATIONMACHINE"]
    assert for_read["centering"] == ["THISONEMACHI", "N", "EFOREVERYONE"]
    assert four_read["centering"] == ["THISONEMACHIN", "", "EFOUREVERYONE"]
    assert for_read["letters"] == 25
    assert four_read["letters"] == 26
    assert for_read["spaces"] == four_read["spaces"] and four_read["spaces"] == 5

    assert Enum.at(for_read["wordAddresses"], 3) == %{
             "word" => "FOR",
             "ordinal" => 4,
             "letters" => [15, 17]
           }

    assert Enum.at(four_read["wordAddresses"], 3) == %{
             "word" => "FOUR",
             "ordinal" => 4,
             "letters" => [15, 18]
           }

    assert for_read["geometry"] == nil
    assert four_read["geometry"] == nil
  end

  test "both U13 tines reciprocate and native finite HERE remains distinct from the mounting and LOCKING" do
    u = ProjectioningLaw.u13(InscriptionResolution.letters())
    a = u.charts["A"].mounting
    b = u.charts["B"].mounting

    assert a.receiver.forward.endpoints == [[3, 2.4, -1], [3, 2.4, -3]]

    assert b.receiver.forward.endpoints ==
             Enum.map(a.receiver.forward.endpoints, &CardRelationings.point(&1, "B"))

    for chart <- [a, b] do
      receiver = chart.receiver
      assert receiver.center_uv == [0.5, 0.5]
      assert receiver.seam_uv == [0.5, 0.0]
      assert receiver.extent == [4.0, 4.0]
      assert receiver.signed_local == [0.0, 2.0]
      assert receiver.inverse_local == [0.0, -2.0]
      assert_in_delta receiver.angle, 90, 1.0e-12
      assert receiver.incidence == 0
      assert receiver.forward.reciprocal == Enum.reverse(receiver.forward.endpoints)
      assert chart.guide_ray.hit == nil
      assert_in_delta chart.guide_ray.separation_from_here, 2, 1.0e-12
      assert chart.history.fixed_bearing.hit == nil
      assert_in_delta chart.history.fixed_bearing.separation, 3, 1.0e-12
      assert_in_delta chart.history.waypoint.forward_cut.parameter, 1, 1.0e-12
      assert_in_delta chart.history.waypoint.reciprocal_cut.parameter, 0, 1.0e-12
      assert chart.history.waypoint.forward_cut.inside
      assert chart.history.waypoint.reverse == Enum.reverse(chart.history.waypoint.forward)
      assert_in_delta chart.locking.angle, 135, 1.0e-12
      assert_in_delta chart.locking.return_angle, -45, 1.0e-12
      assert chart.locking.reciprocal_line == Enum.reverse(chart.locking.line)
      assert chart.locking.operative == nil
      assert chart.placement.mounted == nil
      assert chart.actual_return.finite_line == nil
      assert_in_delta chart.placement.determinant, 1, 1.0e-12

      assert Enum.map(chart.placement.tines, & &1.office) == [
               "left UPSTANDING",
               "right UPSTANDING"
             ]

      for tine <- chart.placement.tines do
        assert tine.placement_residual < 1.0e-12
        assert tine.inverse_residual < 1.0e-12
        assert tine.segment.reciprocal == Enum.reverse(tine.endpoints)
      end
    end
  end

  test "Harbor and Gauge Regarding keep the positive signed read and the actual block" do
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    harbor = AtRestHarbor.read(sources)
    phase = BoundedStageOne.phase_registration(sources)
    result = ProjectioningLaw.harbor_mouthing(harbor, phase, CardMotor.initial())
    assert result.gauge.title == "THIS ONE OSCILLATIONING AIRINESS GAUGE"
    assert result.authority == "50413a6d8308522dba4876ce8d1e9ddd88879d1f"

    for face <- ["A", "B"] do
      sign = result.charts[face]
      assert sign.regarding.available
      assert_in_delta sign.regarding.finite_four.forward_parameter, 1.0, 1.0e-12
      assert sign.regarding.finite_four.exterior_uv |> hd() > 1
      assert sign.regarding.inverse_residual < 1.0e-12
      assert sign.passage.standing == "REFUSED"
      [entry, exit] = sign.passage.interval
      assert_in_delta entry, 0.18367346938775564, 1.0e-12
      assert_in_delta exit, 0.30612244897959245, 1.0e-12
      assert sign.passage.extent > 0
      assert_in_delta sign.passage.seat_pan_margin, -0.15, 1.0e-9
      refute sign.passage.closed_light.inside
      assert sign.passage.opened_polygon == nil
    end

    assert Enum.map(result.charts["A"].passage.signed_block, &CardRelationings.point(&1, "B")) ==
             result.charts["B"].passage.signed_block
  end

  test "the elected Horn uses the signed Ribbon trial and the surveyed column with release held" do
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    phase = BoundedStageOne.phase_registration(sources)
    trials = ProjectioningLaw.horn_trials()
    cards = CardMotor.initial()
    selected = %{"ship" => "approaching", "hand" => -1, "receiver" => phase.receiver}
    assert {:ok, a} = ProjectioningLaw.horn_regarding(trials, phase, cards, "A", selected)

    assert {:ok, b} =
             ProjectioningLaw.horn_regarding(trials, phase, cards, "B", %{selected | "hand" => 1})

    assert a.steering_column.endpoints == [[3, 1.5, -2.48], [3, 1.5, -2.36]]

    assert Enum.map(a.steering_column.endpoints, &CardRelationings.point(&1, "B")) ==
             b.steering_column.endpoints

    assert Enum.map(a.receiving.prepared_face, &CardRelationings.point(&1, "B")) ==
             b.receiving.prepared_face

    assert a.ribbon.appointed_hand == nil
    assert a.steering_column.signed_ribbon_to_column == nil

    for {actual, expected} <- [
          {Enum.take_every(a.ribbon.trace, 4), [0, -90, -180]},
          {Enum.take_every(b.ribbon.trace, 4), [0, 90, 180]}
        ] do
      Enum.zip_with(actual, expected, &assert_in_delta(&1.degrees, &2, 1.0e-9))
    end

    refute Enum.at(a.ribbon.trace, 4).normal == Enum.at(b.ribbon.trace, 4).normal

    own = %{selected | "ship" => "own"}

    assert {:ok, %{ribbon: nil, receiving: %{own_ship_reference: "ZERO,ZERO"}}} =
             ProjectioningLaw.horn_regarding(trials, phase, cards, "A", own)

    assert {:error, "The same Letter refuses a duplicate roll."} =
             ProjectioningLaw.horn_release(phase, Map.put(selected, "already_rolled", true))

    assert {:error, "The Horn refuses the wrong receiving locality."} =
             ProjectioningLaw.horn_release(phase, %{selected | "receiver" => "ROOMING/02"})

    assert {:error, hand} = ProjectioningLaw.horn_release(phase, %{selected | "hand" => 0})
    assert hand =~ "unregistered hand"
    assert {:error, refusal} = ProjectioningLaw.horn_release(phase, selected)
    assert refusal =~ "assenting"
  end

  test "the Horn reads the exact pending Return without qualifying an early release" do
    cards = CardMotor.initial()
    pocket = "rooming:pretend/01/pocketing/02"

    story = %{
      phase: "prepared",
      chart: "A",
      term: "term",
      turn: 2,
      pocket: pocket,
      address: [0, 0],
      order: "order",
      road: "road"
    }

    lock = %{
      token: "lock",
      pending_buttoning: %{
        "frame" => "frame",
        "pending" => "pending",
        "election" => "election",
        "pin" => "pin"
      },
      prepared: %{
        draft_revision: story.term,
        preceding: story.turn,
        pocket: pocket,
        address: story.address,
        documented_source: %{"descriptor" => %{"id" => "file", "revision" => "revision"}},
        head: %{"source" => "head"},
        tail: %{"source" => "tail"}
      }
    }

    assert {:ok, reading} = ConditionalCorrespondencing.pending_return(story, lock, "lock", cards)
    assert reading.pocket == pocket
    assert reading.file["revision"] == "revision"
    assert reading.cupping.requested
    assert reading.cupping.twist.applied == false
    assert reading.ear.prepared.cup == [3, 1.81, -3.69]
    assert reading.ear.retained == []
    assert reading.ear.oag == nil
    assert reading.ear.qualified_resounding == nil
    assert reading.ear.operative_tone == nil
    assert reading.ear.observationing_bell == nil
    assert reading.direction == "Sail Cloth FROM BEHIND standing TOWARD"
    assert reading.released == false
    assert reading.out_reading == nil

    assert {:error, "The Lanterning Bugs have not qualified this UN-BUTTONING."} =
             CardMotor.command(cards, :ft, "ordinary_unbutton", %{
               "turn" => "2",
               "digest" => "term"
             })

    earlier_rule =
      put_in(cards, ["theatre_standing"], %{
        "ordinary_rule" => %{"revision" => "earlier", "antecedent" => 1, "count" => 2}
      })

    assert {:ok, %{lanterning: nil}} =
             ConditionalCorrespondencing.pending_return(story, lock, "lock", earlier_rule)

    for {corrupt_story, corrupt_lock, token} <- [
          {story, lock, "old"},
          {%{story | chart: "B"}, lock, "lock"},
          {%{story | phase: "acquired"}, lock, "lock"},
          {%{story | term: "changed"}, lock, "lock"},
          {%{story | turn: 3}, lock, "lock"},
          {%{story | pocket: "other"}, lock, "lock"},
          {%{story | address: [1, 0]}, lock, "lock"},
          {story, %{lock | pending_buttoning: nil}, "lock"},
          {story, put_in(lock, [:prepared, :documented_source], nil), "lock"}
        ] do
      assert {:error, _} =
               ConditionalCorrespondencing.pending_return(
                 corrupt_story,
                 corrupt_lock,
                 token,
                 cards
               )
    end
  end

  test "World coil and historical Rail rows recover separate signed course measures" do
    reference = HelicalNext.reference().roundabout
    a = RoundaboutRegarding.read(reference, "A")
    b = RoundaboutRegarding.read(reference, "B")
    assert a.quarters == [0, 24, 48, 72, 96, 120, 144]
    assert length(a.stations) == 145
    station = Enum.at(a.stations, 96)
    assert station.degrees == 360
    assert_in_delta station.axial_a, -1, 1.0e-12
    assert_in_delta station.developed, 5.433521576, 1.0e-9
    assert_in_delta station.chord, 1, 1.0e-12
    assert Enum.at(b.stations, 96).regarded == CardRelationings.point(station.a, "B")
    assert a.rail.count == 169
    [_, at_24, _, _, at_96] = a.rail.stations
    assert at_24.a == [4, 1.43, -2.62]
    assert at_96.a == [7.4, 0.71, -4.52]
    assert station.a != at_96.a
    assert a.next_landing.receiving == nil

    rows =
      "docs/architecture/inspectioning/machine-atlas/third/rail-source.json"
      |> File.read!()
      |> Jason.decode!()
      |> Map.fetch!("samples")

    assert %{refusal: _} = RoundaboutRegarding.register_rail(Enum.reverse(rows), reference.seat)

    reflected = update_in(rows, [Access.at(96), "source", Access.at(0)], &(-&1))
    assert %{refusal: _} = RoundaboutRegarding.register_rail(reflected, reference.seat)
  end

  test "SIX resolves only a finite unique reciprocal contact inside Landinging" do
    screen = [[3, 1, -2], [5, 1, -2], [5, 3, -2], [3, 3, -2]]
    rail = [[4, 2, -3], [4, 2, -1]]
    assert {:ok, forward} = ProjectioningLaw.six_local_projection(rail, screen, "A")
    signed = fn vertices -> Enum.map(vertices, &CardRelationings.point(&1, "B")) end

    assert {:ok, reverse} =
             ProjectioningLaw.six_local_projection(signed.(rail), signed.(screen), "B")

    assert_in_delta forward.hit.parameter + reverse.hit.parameter, 1, 1.0e-12
    assert_in_delta forward.hit.signed + reverse.hit.signed, 0, 1.0e-12
    assert forward.radial_clearance > 0

    for bad <- [
          [[4, 2, -3], [4, 2, -3]],
          [[4, 2, -3], [4.2, 2, -3]],
          [[4, 2, -4], [4, 2, -3]],
          [[6, 2, -3], [6, 2, -1]],
          [[4, 2, -3], [4, 2, -1], [4, 2, -3]]
        ] do
      assert {:error, _} = ProjectioningLaw.six_local_projection(bad, screen, "A")
    end
  end
end
