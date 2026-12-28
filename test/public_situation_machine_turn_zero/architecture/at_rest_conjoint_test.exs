defmodule PublicSituationMachineTurnZero.Architecture.AtRestConjointTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestConjoint,
    AtRestScene,
    BoundedStageOne,
    CardMotor,
    CardRelationings,
    FurnishingSurface,
    HelicalNext,
    NinthPerch,
    TheatreStanding
  }

  @holding "disposable signed Groundward Holding"

  test "the prepared double passage retains the same Door and separate signed phase addresses" do
    a = AtRestConjoint.roundabout_passage("A")
    b = AtRestConjoint.roundabout_passage("B")
    assert a.door == b.door
    assert a.door == "gallery-door:1"
    assert a.course == b.course
    assert a.central_corridor_clear && b.central_corridor_clear
    assert a.four_point_furnishing == nil
    assert a.material_receipt == nil

    assert Enum.map(a.phases, & &1.source) == ~w(double-outward double-around double-return)
    [outward, around, returning] = a.phases
    assert outward.toward == around.from
    assert around.toward == returning.from
    assert outward.inside != []
    assert returning.inside != []

    for {left, right} <- Enum.zip(a.phases, b.phases) do
      assert left.source == right.source
      assert CardRelationings.point(left.from, "B") == right.from
      assert Enum.map(left.inside, &CardRelationings.point(&1, "B")) == right.inside
    end
  end

  test "ordinary NINTH reuses native geometry without releasing the registered refusals" do
    cards = CardMotor.initial()
    a = read(cards, "A")
    b = read(cards, "B")

    assert %{opened: false, return: "PENDING UN-BUTTONING"} = a.phase.pending
    assert_in_delta a.phase.pan_margin, -0.15, 1.0e-12
    assert a.computing.real_real.point == nil
    assert a.workshop.course.endpoint_gap == 0
    assert a.workshop.course.loop_collision
    refute a.workshop.course.attached
    assert a.workshop.offset.terminal_four == nil
    assert a.workshop.offset.projection.scope == :projection_only
    [four, three] = a.workshop.offset.events
    assert_in_delta four.parameter_degrees, 90, 1.0e-10
    assert_in_delta four.reference_gap, 0.4, 1.0e-10
    assert_in_delta three.parameter_degrees, 270, 1.0e-10
    assert_in_delta three.reference_gap, 0.6, 1.0e-10
    assert Enum.map(a.workshop.passage.incidence, &length(&1.inside_opening)) == [4, 0, 4]
    assert a.workshop.passage.quadranglementing.appointed_four_points == nil
    assert a.workshop.passage.acquired == nil

    assert b.computing.real_pretend.point.signed ==
             CardRelationings.point(a.computing.real_pretend.point.native, "B")

    assert a.sections == read(cards, "A").sections

    for {chart, expected} <- [{"A", a}, {"B", b}] do
      assert read(cards, chart, true) == expected
    end

    Enum.zip(a.sections, b.sections)
    |> Enum.each(fn {here, across} ->
      assert here.id == across.id

      Enum.zip(here.geometry, across.geometry)
      |> Enum.each(fn {native, reciprocal} ->
        assert native.points == reciprocal.points
        assert reciprocal.signed == Enum.map(native.points, &CardRelationings.point(&1, "B"))
      end)
    end)

    assert Enum.find(a.held, &(&1.office == "Fourth Leg and Foot-Restinging")).evidence.contacts
           |> Enum.all?(&is_nil(&1.contact))
  end

  test "the whole Motor reads separate support, provenance and succession without electing a joint" do
    cards = CardMotor.initial()
    a = read(cards, "A").motor_course
    b = read(cards, "B").motor_course

    assert a.chart == "A" and b.chart == "B"
    assert a.mounting == nil and b.mounting == nil

    assert Enum.map(a.interfaces, & &1.relation) == [
             "Signed geometry",
             "Differentiated reference",
             "Physical support",
             "Signed transmission",
             "Physical support",
             "Provenance",
             "Lawful succession"
           ]

    [tip_a, zero_a, body_a, transmission_a, ground_a, filing_a, turn_a] = a.interfaces
    [tip_b, zero_b, body_b, transmission_b, ground_b, filing_b, turn_b] = b.interfaces
    assert Enum.all?(a.interfaces ++ b.interfaces, &is_nil(&1.fitted_joint))
    assert tip_a.reference.center == [15, 3, 0]
    assert tip_b.reference.center == CardRelationings.point(tip_a.reference.center, "B")

    assert %{passage: passage_a} = tip_a.reference.workshop_projection
    assert %{passage: passage_b} = tip_b.reference.workshop_projection
    assert passage_a.id == "inscription-letter-13"
    assert_in_delta passage_a.forward.parameter, 0.6, 1.0e-12
    assert_in_delta passage_a.reverse.parameter, 0.4, 1.0e-12
    assert passage_a.forward.signed > 0 and passage_a.reverse.signed < 0
    assert passage_a.return_toward_here == [[15.0, 3.0, 0.0], [15, 3, -3]]

    assert passage_b.return_toward_here ==
             Enum.map(passage_a.return_toward_here, &CardRelationings.point(&1, "B"))

    assert tip_a.reference.actual_return.finite_line == nil

    assert Enum.all?(tip_a.reference.faces ++ tip_b.reference.faces, fn face ->
             is_nil(face.mounted_receiver) and
               Enum.all?(face.candidates, &is_nil(&1.resolutioning))
           end)

    assert zero_a.reference.upper != zero_a.reference.lower
    assert zero_b.reference.lower == CardRelationings.point(zero_a.reference.lower, "B")
    assert zero_a.reference.comparison == zero_b.reference.comparison
    assert Enum.count(body_a.reference.probe.support_edge_margins, &(&1 < 0)) == 2

    assert body_a.reference.probe.support_edge_margins ==
             body_b.reference.probe.support_edge_margins

    assert body_a.reference.probe.actual_contact == nil
    assert body_b.reference.probe.actual_contact == nil

    assert transmission_a.reference.trial_reverse ==
             Enum.reverse(transmission_a.reference.trial_forward)

    assert transmission_b.reference.inverse_residual < 1.0e-12
    assert transmission_a.reference.xt.mounted_joint == nil
    assert ground_a.reference.world_zero == [3, 0, -2]
    assert ground_a.reference.foot == [3, 0, -3]

    assert ground_b.reference.world_zero ==
             CardRelationings.point(ground_a.reference.world_zero, "B")

    assert ground_b.reference.foot == CardRelationings.point(ground_a.reference.foot, "B")
    assert filing_a.reference == filing_b.reference
    refute Map.has_key?(filing_a.reference, :point)
    assert turn_a.reference == turn_b.reference
    assert turn_a.reference.entering_turn == 0
    assert turn_a.reference.filed_succession == %{}
    assert a == read(cards, "A").motor_course
  end

  test "finite SEAM keeps the calibrated stock, both cube conventions and the authorized Folder preview distinct" do
    cards = CardMotor.initial()
    folder = %{"id" => "authorized-root", "label" => "Grounding Folder"}
    groundward = %{folder: folder, file: nil, comparison: %{descriptor: %{"id" => "unrelated"}}}
    a = read(cards, "A", false, groundward).seam_regarding
    b = read(cards, "B", false, groundward).seam_regarding
    assert Enum.map(a.plates, & &1.id) == Enum.to_list(1..16)
    assert a.mounted == nil and b.mounted == nil
    assert Enum.at(read(cards, "A").seam_regarding.plates, 2).evidence.square == nil

    square_a = Enum.at(a.plates, 2).evidence.square
    square_b = Enum.at(b.plates, 2).evidence.square
    assert square_a.descriptor == folder
    assert square_a.actual_descriptor_point == nil
    assert square_a.actual_support == nil
    assert_in_delta square_a.edge, 3 / :math.sqrt(2), 1.0e-12
    assert square_a.forward == [0, 0, 1]
    assert square_a.reverse == [0, 0, -1]

    assert square_b.corners
           |> Enum.zip(square_a.corners)
           |> Enum.all?(fn {b, a} ->
             Enum.zip_with(b, CardRelationings.point(a, "B"), fn x, y -> abs(x - y) end)
             |> Enum.max() < 1.0e-12
           end)

    assert square_b.inverse_residual < 1.0e-12

    stock = Enum.at(a.plates, 4).evidence
    assert_in_delta List.last(stock.monitor.dimensions), 0.02, 1.0e-12
    assert_in_delta List.last(stock.glass.dimensions), 0.009, 1.0e-12

    for {view, [small, large]} <- [
          {a, Enum.at(a.plates, 6).evidence.cubes},
          {b, Enum.at(b.plates, 6).evidence.cubes}
        ] do
      assert Enum.at(view.plates, 6).evidence.dimensional_election == nil
      assert small.edge == 0.04 and large.edge == 0.08
      assert length(small.faces) == 6 and length(small.vertices) == 8 and small.edges == 12
      assert Enum.uniq(Enum.map(small.faces, & &1.normal)) |> length() == 6
      assert small.inverse_residual < 1.0e-12 and large.inverse_residual < 1.0e-12
      assert_in_delta small.depth.signed_gap, 0.005, 1.0e-12
      assert small.depth.axial_overlap == 0 and small.depth.mounted_clearance == nil
      assert_in_delta large.depth.axial_overlap, 0.009, 1.0e-12
    end
  end

  test "N│E OAG preserves both azimuth conventions, vertical NIL and the transported signed Bar" do
    cards = CardMotor.initial()
    a = read(cards, "A").oag_regarding
    b = read(cards, "B").oag_regarding

    assert Enum.map(a.studies, & &1.id) == ~w(A B C D E F G H)
    assert a.physical_alignment == nil and b.physical_alignment == nil

    [letters, polar_a, bar_a | _] = Enum.map(a.studies, & &1.evidence)
    [_, polar_b, bar_b | _] = Enum.map(b.studies, & &1.evidence)
    assert %{n: 13, e: 14, added_u: 17, spatial_binding: nil} = letters.n_e
    assert Enum.map(polar_a.controls, & &1.bearing.native_azimuth) == [0, 270, 90, 180, nil]
    assert Enum.map(polar_a.controls, & &1.bearing.preview_azimuth) == [90, 0, 180, 270, nil]
    assert Enum.map(polar_b.controls, & &1.bearing.native_azimuth) == [0, 270, 90, 180, nil]
    assert polar_b.basis.north == [0, -1, 0]
    assert polar_b.basis.up == [0, 0, -1]
    assert polar_a.right_hand_test == 90 and polar_b.right_hand_test == 90
    assert bar_a.bar.limit == 5 and bar_a.bar.station == 0
    assert_in_delta bar_a.bar.course.extent, 2.4, 1.0e-12
    assert bar_a.bar.inverse_residual < 1.0e-12
    assert Enum.map(bar_a.courses, & &1.id) == ~w(xt-to-xt xt-toward-yt yt-toward-yt)

    in_bar =
      for %{station: station, within_bar_extent: true} <- bar_a.bar.grip_stations, do: station

    assert in_bar == Enum.to_list(-3..3)
    road = Enum.at(a.studies, 3).evidence.ordinary_road
    assert_in_delta road.chord.forward.native_azimuth, 39.289406863, 1.0e-9
    assert_in_delta road.chord.forward.elevation, -27.172941147, 1.0e-9
    assert_in_delta road.neutral_bar_nearest.residual, 1.176308200, 1.0e-9
    assert road.e14_binding == nil

    for {left, right} <- Enum.zip(bar_a.courses, bar_b.courses) do
      assert right.id == left.id
      assert right.actual_support == nil and left.actual_support == nil
      assert right.inverse == Enum.reverse(right.endpoints)
      assert right.inverse_residual < 1.0e-12
      assert_in_delta right.forward.elevation, left.forward.elevation, 1.0e-12
      assert_in_delta left.forward.elevation, -left.reverse.elevation, 1.0e-12

      if left.forward.native_azimuth do
        assert_in_delta left.forward.native_azimuth, right.forward.native_azimuth, 1.0e-12

        assert_in_delta abs(left.forward.native_azimuth - left.reverse.native_azimuth),
                        180,
                        1.0e-12
      else
        assert right.forward.native_azimuth == nil
      end
    end
  end

  test "surveyed Gallery and appointed Handle preserve actual Door bearings, two body references and finite refusal" do
    a = read(CardMotor.initial(), "A").tupleship.gallery_handle
    b = read(CardMotor.initial(), "B").tupleship.gallery_handle
    assert Enum.map(a.gallery.surveyed, & &1.id) == Enum.map(1..8, &"ROOMING/0#{&1}")
    assert length(a.gallery.legacy.wedges) == 8
    assert a.gallery.legacy_to_survey_transform == nil

    for {forward, reciprocal} <- Enum.zip(a.gallery.surveyed, b.gallery.surveyed) do
      assert_in_delta forward.eye_to_first, 1.5, 1.0e-9
      assert_in_delta forward.eye_to_threshold, 3, 1.0e-9
      assert forward.outward == Enum.reverse(forward.reciprocal)
      assert reciprocal.threshold == CardRelationings.point(forward.threshold, "B")
      assert reciprocal.native_inverse_residual < 1.0e-9
      assert forward.nearest_opposite.mismatch_degrees > 0
    end

    assert a.bodies.a.screen_local == a.bodies.b.screen_inverse
    assert a.bodies.a.presented_landmarks["eye"] == a.bodies.b.presented_landmarks["eye"]
    assert a.bodies.a.presented_landmarks["Lhip"] != a.bodies.b.presented_landmarks["Lhip"]
    assert a.bodies.supported_world_join == nil
    assert_in_delta a.handle.ordered_line.length, 6, 1.0e-9
    assert a.handle.issuing_yt.from == a.handle.ordered_line.toward
    assert a.handle.retained_yt.from != a.handle.issuing_yt.from
    assert a.handle.section == nil
    assert_in_delta a.rays.numerical_two.front.forward.parameter, 2, 1.0e-9
    refute a.rays.numerical_two.front.forward.inside
    assert a.rays.elected_closure == nil
  end

  test "the two invariant allocations stay fixed during apparent and displaced OAG readings" do
    for chart <- ["A", "B"] do
      read = read(CardMotor.initial(), chart).tupleship.five_seven
      assert read.authored.current_draft == nil
      assert read.authored.retained == nil

      for pair <- [read.oag.here, read.oag.over_across] do
        assert_in_delta pair.invariant, 1.5, 1.0e-9

        for {trial, value} <- Enum.zip(pair.trials, [1.25, 1.5, 1.75]) do
          assert_in_delta trial.apparent, value, 1.0e-9
          assert trial.inverse_residual < 1.0e-9
        end
      end

      assert_in_delta read.oag.displaced_control.wrong_fixed_origin_residual, 0.25, 1.0e-9
      assert read.oag.displaced_control.matching_origin_residual < 1.0e-9
      assert read.diameter.both_views[chart].vanishing_toward.finite == nil

      assert read.diameter.both_views[chart].return ==
               Enum.reverse(read.diameter.both_views[chart].endpoints)

      assert_in_delta read.territories.seven.three_toward_four.up,
                      -read.territories.seven.four_toward_three.up,
                      1.0e-9
    end
  end

  test "the reciprocal Gallery uses one fixed plan, both originating courses and one ordered Letter" do
    a = read(CardMotor.initial(), "A").tupleship.reciprocal_gallery
    b = read(CardMotor.initial(), "B").tupleship.reciprocal_gallery
    assert a.order == ["B", "A"]
    assert a.viewing_positions == b.viewing_positions
    assert length(a.viewing_positions) == 4

    for chart <- ["A", "B"] do
      assert a.views[chart].label == b.views[chart].label

      for {first, next} <- Enum.zip(a.views[chart].doors, b.views[chart].doors) do
        assert first.id == next.id

        for {expected, actual} <- Enum.zip(first.from_here, next.from_here) do
          for {x, y} <- Enum.zip(expected, actual), do: assert_in_delta(x, y, 1.0e-9)
        end
      end
    end

    assert a.local.turn == 0
    assert a.local.filed_tail == nil
    assert a.letter.id == "inscription-letter-18"
    assert a.letter.applied_roll == nil
    left = a.letter.charts["A"]
    right = a.letter.charts["B"]
    assert right.marked_edge == Enum.map(left.marked_edge, &CardRelationings.point(&1, "B"))
    assert_in_delta left.handedness, right.handedness, 1.0e-9
    assert left.detached_rolls["90"].marked_edge != left.detached_rolls["-90"].marked_edge

    for view <- a.views |> Map.values() do
      assert length(view.doors) == 8

      assert Enum.map(view.doors, &length(&1.reception.native_prospects)) == [
               2,
               0,
               0,
               0,
               0,
               0,
               0,
               0
             ]

      for door <- view.doors do
        assert door.from_here == Enum.reverse(door.toward_here)
        assert door.roundabout.intersection.inside
        assert_in_delta List.last(door.extent_order), 4.6, 1.0e-9
        assert door.roundabout.return_degrees == -door.roundabout.signed_degrees
        assert door.reception.cross_owner_acceptance == nil

        if door.reception.native_prospects == [] do
          assert {:error,
                  "This surveyed Door has no directed receiver for ordinary inaugural ROOMING."} =
                   PublicSituationMachineTurnZero.Architecture.AtRestNativeIII.operate(
                     nil,
                     CardMotor.initial(),
                     nil,
                     %{"action" => "door"},
                     door.id
                   )
        end
      end
    end
  end

  test "the appointed TWO and Longhouse office keep measured seams and finite faces distinct" do
    a = read(CardMotor.initial(), "A").tupleship.cage_ray
    b = read(CardMotor.initial(), "B").tupleship.cage_ray
    assert a.ray.appointed_closure == "architectural TWO"
    assert a.ray.neutral_two_cut.inside
    assert_in_delta a.ray.neutral_seam_distance, 0.77, 1.0e-9
    assert_in_delta b.ray.neutral_seam_distance, 0.77, 1.0e-9
    refute a.longhouse.ninth_near.eye_cut.inside
    assert a.longhouse.ninth_near.light_cut.parameter == 0
    assert a.longhouse.wall.center != a.longhouse.literal_near.center
    assert a.longhouse.wall_to_near.supported_transform == nil
    assert a.longhouse.monitor_center == [3.0, 2.4, -1.0]
    assert_in_delta Enum.at(a.longhouse.here_from_monitor, 2), -0.035, 1.0e-9
    assert Enum.at(a.ray.courses, 1).trial_two_on_return
    assert_in_delta Enum.at(a.ray.courses, 1).trial_seam_distance, 0.77, 1.0e-9

    assert b.longhouse.wall.corners ==
             Enum.map(a.longhouse.wall.corners, &CardRelationings.point(&1, "B"))

    assert a.cage.retained_letter_count == 25
    assert a.cage.mounted_entry_exit == nil

    for {from, over} <- Enum.zip(a.ray.courses, b.ray.courses) do
      assert from.toward_here == Enum.reverse(from.from_here)
      assert over.toward_here == Enum.map(from.toward_here, &CardRelationings.point(&1, "B"))
      assert from.bound_light_leg == nil
    end

    assert a.ray.optical_closure == nil
    assert a.ray.mechanical_reclasping == nil
    assert a.road.material_debit == nil
  end

  test "reciprocal RE-SEATING preserves body-local geometry and leaves the purchase unfiled" do
    cards = CardMotor.initial()
    a = read(cards, "A").tupleship.reseating_purchase
    b = read(cards, "B").tupleship.reseating_purchase
    assert a.acquired == nil
    assert b.acquired == nil
    assert a.prepared.budget.phase == :prepared
    assert a.prepared.section.signed_degrees == b.prepared.section.signed_degrees
    assert a.prepared.section.signed_degrees == -a.prepared.section.reversed_degrees

    assert a.prepared.section.toes |> Enum.map(&CardRelationings.point(&1, "B")) ==
             b.prepared.section.toes

    assert Enum.zip_with(a.body.local_screen_offset, b.body.local_screen_offset, &abs(&1 - &2))
           |> Enum.max() < 1.0e-9

    assert a.body.same_apparatus_comparison.restored_screen_offset == a.body.local_screen_offset
    assert a.body.same_apparatus_comparison.installed_pose == nil
    assert a.prepared.budget.stringing.paid_out == nil
    assert a.prepared.budget.chaining.used == nil

    assert CardRelationings.point(a.prepared.section.finite["contact"].point, "B") ==
             b.prepared.section.finite["contact"].point

    refute a.advances_on_regard or b.advances_on_regard
  end

  test "Clasped Purchase is read only at its filed opening or from the explicitly carried successor" do
    source = PublicSituationMachineTurnZero.Architecture.AtRestReseatingPurchase

    purchase =
      PublicSituationMachineTurnZero.Architecture.ClaspedSections.receiving_purchase(%{
        "index" => 3,
        "bearing" => 0,
        "plane" => %{"basis" => [[0.633237790, 0, -0.773957299]]}
      })

    cards = %{
      "clasped_passage" => [
        %{
          "standing" => "PROVISIONALLY PINNED",
          "aperture" => %{"index" => 4},
          "receivingPurchase" => purchase,
          "purchaseTaken" => false
        }
      ]
    }

    assert source.clasped_purchase(cards, %{"index" => 3}, "A") == nil
    assert source.clasped_purchase(cards, %{"index" => 5}, "A") == nil
    a = source.clasped_purchase(cards, %{"index" => 4}, "A")
    b = source.clasped_purchase(%{}, %{"index" => 5, "claspedPurchaseFrom" => purchase}, "B")
    assert [a.turn, b.turn] == [4, 5]
    refute a.taken
    assert b.taken
    assert a.chart["signedDegrees"] == -a.reverse_degrees
    assert_in_delta a.chart["signedDegrees"], b.chart["signedDegrees"], 1.0e-10
    assert a.through_fit == nil
  end

  test "NINTH Crossing pins the appointed PRETEND continuation and preserves the native terminal" do
    a = read(CardMotor.initial(), "A").tupleship.ninth_crossing
    b = read(CardMotor.initial(), "B").tupleship.ninth_crossing
    assert a.pinning.p == a.pinning.standing_from.toward
    assert a.pinning.p == a.pinning.return.from
    assert a.pinning.p == a.pinning.pretend_continuation.from
    assert a.pinning.native_continuation.from != a.pinning.p
    assert a.pinning.native_endpoint_residual > 0
    assert b.pinning.p == CardRelationings.point(a.pinning.p, "B")
    assert b.pinning.native_a == a.pinning.p
    assert a.pinning.mounted_joint == nil
    assert a.allocations.here.toward == a.allocations.over_across.from
    assert_in_delta a.allocations.here.length, 1.5, 1.0e-9
    assert_in_delta a.allocations.over_across.length, 1.5, 1.0e-9
    assert a.one.direction == [0, 1, 0]
    assert length(a.aperture.near) == 4
    assert a.aperture.area > 0
    assert a.aperture.axial_depth > 0
    assert_in_delta a.body.offset.length, :math.sqrt(2), 1.0e-9
    assert a.retained == nil
  end

  test "transverse SEAM keeps the appointed half-span, prepared rotations and finite Ribbon separate" do
    a = read(CardMotor.initial(), "A").tupleship.transverse
    b = read(CardMotor.initial(), "B").tupleship.transverse
    assert a.across.elected_half.radius == 2
    assert a.across.span == 4
    assert a.across.outward.points == Enum.reverse(a.across.reciprocal.points)

    assert Enum.map(a.across.outward.points, &CardRelationings.point(&1, "B")) ==
             b.across.outward.points

    assert_in_delta hd(a.across.monitor.extents), 2.4, 1.0e-9
    assert a.rotary.sides.left.angle == -24
    assert a.rotary.sides.right.angle == 24
    assert a.rotary.sides.left.entering == a.rotary.sides.right.entering
    assert a.rotary.sides.left.inverse_residual < 1.0e-9
    assert a.rotary.sides.right.inverse_residual < 1.0e-9
    assert a.rotary.mounted_axes_and_degrees_of_freedom == nil
    assert length(a.through.sections) == 49
    assert a.through.forward == Enum.reverse(a.through.reciprocal)
    assert length(a.through.eighth_half_sections) == 5
    assert Enum.all?(a.through.eighth_half_sections, &(&1.boundary != []))
    assert_in_delta a.through.shortfall, 0.025, 1.0e-9
    assert a.through.seventh_receiver == nil
    historical = a.through.historical_seventh_cut
    assert historical.occurrence["turn"] == 2
    assert historical.forward.inside and historical.reciprocal.inside
    assert_in_delta historical.forward.parameter + historical.reciprocal.parameter, 1, 1.0e-9
    assert_in_delta hd(historical.stock_margin), 0.018391337, 1.0e-9
    assert historical.supported_passage == nil
    assert a.through.occupied_sweep == nil
    refute a.motor_advanced
  end

  test "AKIMBO retains the ordered native triangle and one-sided reversible comparisons" do
    a = read(CardMotor.initial(), "A").tupleship.akimbo
    b = read(CardMotor.initial(), "B").tupleship.akimbo

    assert a.body.order == ["L", "S", "R"]
    assert a.body.points |> Enum.map(&CardRelationings.point(&1, "B")) == b.body.points
    assert_in_delta a.body.area, 0.020427080677, 1.0e-10
    assert_in_delta Enum.at(a.body.left_minus_right, 1), 0, 1.0e-10
    assert_in_delta Enum.at(a.body.left_minus_right, 2), -0.060776862, 1.0e-9
    assert_in_delta a.tamping.extent, 1, 1.0e-10
    assert a.correspondence.forward.from == a.correspondence.reciprocal.toward
    assert a.correspondence.forward.toward == a.correspondence.reciprocal.from
    assert a.elections.left.stations == [1, 0]
    assert a.elections.right.stations == [0, 1]
    assert a.elections.left.common == a.elections.right.common
    assert a.elections.left.differential == -a.elections.right.differential
    assert a.body.installed_pose == nil
    assert a.holding.coupling == nil
    refute a.advancement.allowed_from_this_view

    for trial <- Map.values(a.elections) ++ Map.values(b.elections) do
      assert trial.corner_error > 0
      assert trial.finite_cut == nil
      assert trial.operative_receipt == nil
      assert trial.inverse_residual < 1.0e-9
    end
  end

  test "Every Plane reconciles the signed inventory and refuses unmeasured Rail and body fit" do
    a = read(CardMotor.initial(), "A").tupleship.planes
    b = read(CardMotor.initial(), "B").tupleship.planes

    assert Enum.sum(Map.values(a.census)) == length(a.rows)
    assert map_size(a.census) == 12
    assert Enum.all?(Map.values(a.census), &(&1 > 0))
    assert a.census["cubical"] == 6
    assert a.census["cage"] == 50
    assert a.census["bunting"] == 25
    assert a.frame.actual_body_pose == nil
    assert a.registration.inverse_residual < 1.0e-9
    assert [x, depth, rise] = a.registration.ground_to_here.translation
    assert x == 0
    assert_in_delta depth, -0.9125, 1.0e-9
    assert_in_delta rise, 1.75, 1.0e-9
    assert_in_delta a.registration.rotation_degrees_about_u, 149.133190549, 0.001

    for id <- [
          "grounded-HERE",
          "constitutional:HERE",
          "cb:monitor/face/1",
          "pane:rear-seat-comparison"
        ] do
      plane = Enum.find(a.rows, &(&1.id == id))
      inverse = Enum.find(b.rows, &(&1.id == id))
      assert Enum.zip_with(plane.origin, inverse.native_a, &abs(&1 - &2)) |> Enum.max() < 1.0e-9
      assert is_binary(plane.exception.needed)
    end

    assert a.rail.sample_count == 169

    assert Enum.map(a.rail.candidates, & &1.id) == [
             "rail-0-10",
             "rail-10-20",
             "rail-20-30",
             "rail-30-40"
           ]

    assert Enum.all?(
             a.rail.candidates,
             &(&1.ground_corner_gap.gap > 0 && &1.occupied_sweep == nil)
           )

    assert a.rail.full.reverse == Enum.reverse(a.rail.full.path)
    refute a.rail.full.reference_closed
    assert a.occupied_sweep == nil
    assert_in_delta a.interpolation.corner_radius, 2 * :math.sqrt(2), 1.0e-9
    assert_in_delta a.interpolation.repeated_plan.plan_residual, 0, 1.0e-9
    assert_in_delta a.interpolation.repeated_plan.signed_height, -1, 1.0e-9
    assert a.interpolation.elected_interpolation == nil
    refute a.motor_advanced or b.motor_advanced
  end

  test "appointed .04 CUBICAL keeps the reciprocal cut, Collar and authorized Groundward separate" do
    cards = CardMotor.initial()

    groundward = %{
      folder: %{"id" => "synthetic-root", "label" => "Synthetic Groundward"},
      file: nil
    }

    a = read(cards, "A", false, groundward).tupleship.cubical
    b = read(cards, "B", false, groundward).tupleship.cubical

    assert a.cubical.edge == 0.04
    assert_in_delta a.cubical.area, 0.0016, 1.0e-12
    assert_in_delta a.cubical.volume, 0.000064, 1.0e-12
    assert length(a.cubical.faces) == 6
    assert length(a.cubical.vertices) == 8
    assert a.cubical.edge_count == 12
    assert a.cubical.inverse_residual < 1.0e-10
    assert b.cubical.inverse_residual < 1.0e-10

    for {point, signed} <- Enum.zip(a.cubical.vertices, b.cubical.vertices) do
      assert CardRelationings.point(point, "B")
             |> Enum.zip_with(signed, &abs(&1 - &2))
             |> Enum.max() < 1.0e-10
    end

    for row <- a.comparisons ++ b.comparisons do
      assert row.forward.through and row.reverse.through
      refute row.swapped_order.through
      refute row.offset_trial.through
      assert row.wrong_bearing == nil
      assert_in_delta row.forward.span, 0.04, 1.0e-10
      assert_in_delta row.reverse.span, 0.04, 1.0e-10
    end

    assert a.controls.off_center.hit.inside
    refute a.controls.groundward_margin.hit.inside
    assert_in_delta a.controls.groundward_margin.x_margin, -0.05, 1.0e-10
    assert_in_delta a.stock.full_edge_excess, 0.025, 1.0e-10
    assert a.stock.half_edge_sensitivity.edge == 0.08
    assert a.collar.inverse_residual < 1.0e-10
    assert a.collar.common_cubical_waist == nil
    assert Enum.map(a.wings, & &1.differential) == [0, 1, -1]
    assert length(a.crossing.squares) == 4
    assert length(a.crossing.positions) == 17
    assert a.crossing.intervals == 16
    assert a.segmentationing.reverse == Enum.reverse(a.segmentationing.from_under)
    assert a.groundward.folder["id"] == "synthetic-root"
    assert a.groundward.folder_world_point == nil
    assert a.groundward.file == nil
    assert a.groundward.computer.point == nil
    assert a.segmentationing.bound_course == nil
    refute a.motor_advanced or b.motor_advanced
  end

  test "center read transports separate seated and Groundward zeros and all Bunting intervals" do
    cards = CardMotor.initial()
    a = read(cards, "A").tupleship.center
    b = read(cards, "B").tupleship.center

    assert a.frames.machine.origin == [3, 0, -3]
    assert a.frames.seated.origin == [3, 1.63, -3]
    assert CardRelationings.point(a.frames.machine.origin, "B") == b.frames.machine.origin
    assert CardRelationings.point(a.frames.seated.origin, "B") == b.frames.seated.origin
    assert a.frames.seated.local_zero == a.frames.machine.local_zero
    assert a.frames.seated_in_machine == [0, 0, 1.63]
    assert a.frames.machine_in_seated == [0, 0, -1.63]
    assert a.frames.seated.human_appointed_frame == nil
    assert a.frames.actual_mounted_center == nil
    assert a.controls.center.forward_finite
    refute a.controls.off_center.forward_finite
    assert a.controls.eye == nil

    station = Enum.at(a.paired.stations, 1)
    assert station.native_sample == 84
    assert station.over == Enum.reverse(station.under)
    assert CardRelationings.point(station.target, "B") == Enum.at(b.paired.stations, 1).target
    assert station.eye_path == Enum.reverse(station.reciprocal_eye_path)
    assert a.paired.rate_residual < 1.0e-12
    assert_in_delta a.coil.placed_curvature, 0.659242326, 1.0e-9
    assert_in_delta a.coil.projected_curvature, 2 / 3, 1.0e-9
    assert abs(a.coil.split_residual) < 1.0e-12
    assert a.coil.underfold_control.reason == :occupied_common_aperture_contact
    refute a.motor_advanced
    assert a.bound_door == nil

    assert Enum.map(a.bunting.letters, & &1.letter) |> Enum.join() == "THEPUBLICSITUATIONMACHINE"
    assert Enum.map(Enum.chunk_by(a.bunting.letters, & &1.word), &length/1) == [3, 6, 9, 7]

    assert Enum.map(a.bunting.letters, & &1.interval) ==
             Enum.map(b.bunting.letters, & &1.interval)

    assert Enum.all?(a.bunting.letters, &(length(&1.samples) == 9))
    assert a.bunting.upward == 13
    assert a.bunting.return == [18, 19]
    assert a.bunting.seam_residual < 1.0e-12
    assert a.bunting.authored_file_binding == nil
  end

  test "ordinary TupleShip binds prepared Cards, independent ZERO and indexed source Regard" do
    {:ok, cards} =
      CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{"holding" => @holding})

    {:ok, owner_a} =
      CardMotor.command(cards, :ft, "ordinary_text", %{
        "text" => "Synthetic A String",
        "turn" => "0"
      })

    {:ok, owner_b} =
      CardMotor.command(cards, :ft, "ordinary_text", %{
        "text" => "Synthetic B String",
        "turn" => "0"
      })

    a = read(owner_a, "A").tupleship
    b = read(owner_a, "B").tupleship
    other = read(owner_b, "A").tupleship

    assert a.state.build == "fixture"
    assert a.state.turn == b.state.turn and a.state.card == b.state.card
    assert a.state.draft.revision == b.state.draft.revision
    refute a.state.draft.revision == other.state.draft.revision
    refute Map.has_key?(a.state.draft, :text)
    assert a.pathway.share == nil and a.pathway.separately_consented_return == nil
    assert a.caging.glyph_intervals == 25
    assert Enum.map(a.caging.glyphs, & &1["id"]) == Enum.map(b.caging.glyphs, & &1["id"])
    assert Enum.all?(a.caging.glyphs, &(length(&1["boundary"]) >= 4))
    assert CardRelationings.point(a.zeros.lower, "B") == b.zeros.lower
    assert CardRelationings.point(a.zeros.upper, "B") == b.zeros.upper

    assert Enum.map(a.cards, & &1.ordinal) == Enum.to_list(0..9)
    assert Enum.map(a.cards, & &1.counterpart) == Enum.map(b.cards, & &1.face)
    assert Enum.map(a.elevator.fixed_eye.stations |> Enum.take(2), & &1.sample) == [96, 84]
    assert length(a.elevator.stations) == 145
    assert Enum.at(a.elevator.stations, 96).index == 96
    assert Enum.at(a.elevator.stations, 97).index == 97
    assert a.elevator.paired_door == nil
    assert a.gallery.address == "gallery-door:1"
    assert length(a.gallery.surveyed_doors) == 8
    assert Enum.at(a.gallery.surveyed_doors, 3).id == "ROOMING/04"

    [strip | _] = a.ribbon.sections
    assert strip.open_strip.along == ["snail:coil/0", "snail:coil/1"]
    assert a.ribbon.side_order.inside == Enum.reverse(a.ribbon.side_order.outside)
    assert strip.open_strip.normal == Enum.map(strip.open_strip.inverse_normal, &(-&1))
    assert a.ribbon.fitted_crystal_ball == nil
    assert a.gallery.flats.retained.dimensions == b.gallery.flats.retained.dimensions
    assert a.gallery.flats.inverse_residual < 1.0e-9
    assert a.gallery.flats.bound_authored_content == nil
    assert a == read(owner_a, "A").tupleship
  end

  test "FOUR, rear PANE and adjacent Copper Tunnel comparisons preserve one finite source" do
    cards = CardMotor.initial()
    a = read(cards, "A").axle_regarding
    b = read(cards, "B").axle_regarding

    [four, axle, pane, seat, coil, balance, adjoining, exercise] =
      Enum.map(a.studies, & &1.evidence)

    assert length(b.studies) == 8
    assert four.horizontal_dimensions == [4.0, 4.0]
    assert four.six_horizontal_dimensions == [6.0, 6.0]
    assert four.forward == [0, 4, 0]
    assert four.seated_ceiling == nil
    assert four.candidate_to_protected_six == 2
    assert Enum.map(four.four, &CardRelationings.point(&1, "B")) == hd(b.studies).evidence.four
    assert_in_delta axle.yt_to_xt.axial_gap, 1.46, 1.0e-10
    assert axle.yt_to_xt.axle_intersections == []
    assert axle.mounted_passage == nil
    assert_in_delta pane.signed_aperture_to_rear, -2.305, 1.0e-10
    assert pane.incidence.monitor.eye.forward_finite
    refute pane.incidence.candidate.eye.forward_finite
    assert pane.candidate.stock == nil and seat.actual_seat_cup == nil
    assert coil.station_count == 145
    assert_in_delta coil.frame.curvature, 0.659242326, 1.0e-9
    assert_in_delta coil.signed_winding_turns, -1.5, 1.0e-10
    assert coil.copper_tunnel.native_profile.purchases == 6

    assert_in_delta coil.copper_tunnel.native_profile.analytic_developed_length,
                    8.150282364,
                    1.0e-8

    assert coil.copper_tunnel.standing =~ "Recovered inherited Tunnel"
    assert coil.copper_tunnel.exact_pin_plate == nil
    refute coil.copper_tunnel.registry_mutation
    assert balance.inward_balance == [0.0, 0.0, 0.0]
    assert balance.ideal_vanishing.finite_endpoint == nil
    assert Enum.map(adjoining.states, & &1.station) == [96, 97]

    assert Enum.all?(
             adjoining.states,
             &(abs(&1.balance_residual) < 1.0e-10 && &1.point == &1.shared_endpoint)
           )

    assert adjoining.payout == nil and exercise.continuity.entering_turn == 0
    assert not a.motor_turned and not b.motor_turned
  end

  test "Registrationing and FIFTH comparisons keep both owners and the finite material holds separate" do
    cards = CardMotor.initial()
    a = read(cards, "A").fifth_regarding
    b = read(cards, "B").fifth_regarding
    assert a.synthetic and b.synthetic
    assert a.share == nil and b.share == nil
    refute a.motor_turned
    assert Enum.map(a.studies, & &1.id) == ~w(01 02 03 04 05 06 07 08)

    [entrance, registration, reciprocal, incidence, cup, fifth, footing, _] =
      Enum.map(a.studies, & &1.evidence)

    assert Enum.uniq_by(entrance.standing, & &1.cob) |> length() == 2
    assert entrance.offered_regard == nil and entrance.received_regard == nil
    refute registration.confirmed
    refute registration.published
    assert registration.terrestrial_position == nil and registration.terrestrial_transform == nil
    assert reciprocal.current_consent == nil and reciprocal.return_receipt == nil
    assert length(incidence.surfaces) == 4
    assert incidence.eye.origin != incidence.voicing.origin
    assert incidence.eye.origin != incidence.light.origin
    assert incidence.clearance == nil and incidence.supported_wedging == nil

    assert Enum.all?(incidence.surfaces, fn surface ->
             Enum.all?(surface.hits, fn {_, hit} ->
               hit == nil or
                 (hit.inverse_residual < 1.0e-12 and hit.parameter == -hit.reverse_parameter)
             end)
           end)

    assert cup.physical_cup_receiver == nil
    assert length(fifth.surrounding_four) == 4
    assert fifth.reference.inverse_residual < 1.0e-12
    assert fifth.actual_fifth == nil and fifth.actual_support == nil
    assert footing.reference_curvature > 0 and footing.material_curvature_binding == nil

    other = Enum.at(b.studies, 1).evidence
    assert other.signed_position == CardRelationings.point(registration.local_position, "B")
    assert other.position_residual < 1.0e-12 and other.heading_residual < 1.0e-12

    assert Enum.at(b.studies, 5).evidence.reference.toward ==
             CardRelationings.point(fifth.reference.toward, "B")

    assert_in_delta Enum.at(b.studies, 6).evidence.reference_curvature,
                    footing.reference_curvature,
                    1.0e-12

    assert a == read(cards, "A").fifth_regarding
  end

  test "signed Collar, material receipt and purchase belong to the entered acquired TURN through A-B-A" do
    {:ok, seated} =
      CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{"holding" => @holding})

    first = issue(seated, "THIS ONE MACHINE FOUR EVERY ONE", 0, 0)
    current = TheatreStanding.current_turn(first)
    second = issue(first, "THIS ONE MACHINE FOR EVERY ONE", 1, current["bearing"] - 1.25)

    a = read(second, "A")
    b = read(second, "B")
    returned = read(second, "A")
    assert a == returned
    assert a == read(second, "A", true)
    assert b == read(second, "B", true)
    assert a.material.identity["turn"] == 2
    assert a.material.identity == b.material.identity
    assert a.material.material_receipt == b.material.material_receipt
    assert a.material.native_bearing == b.material.native_bearing
    cloth_a = a.collar["cupToCollar"]
    cloth_b = b.collar["cupToCollar"]
    assert_in_delta cloth_a["signedDegrees"], cloth_b["signedDegrees"], 1.0e-10
    assert length(cloth_a["transported"]) == 4

    Enum.zip(cloth_a["transported"], cloth_b["transported"])
    |> Enum.each(fn {point, reciprocal} ->
      Enum.zip(CardRelationings.point(point, "B"), reciprocal)
      |> Enum.each(fn {expected, actual} -> assert_in_delta expected, actual, 1.0e-10 end)
    end)

    assert a.collar["valve"]["matchedAttachment"] == nil

    assert a.collar["valve"]["nativeThrough"]["collarPlane"]["finite"] == false or
             a.collar["valve"]["nativeThrough"]["collarPlane"]["parameter"] == nil

    assert {:error, _} = HelicalNext.onward(second)
  end

  test "ordinary conjoint read keeps the five appointed comparisons signed and their receivers held" do
    cards = CardMotor.initial()
    a = read(cards, "A").tupleship.five_seven.five_relationings
    b = read(cards, "B").tupleship.five_seven.five_relationings

    assert a.hip.seat == [3, 1, -3]
    assert b.hip.seat == CardRelationings.point(a.hip.seat, "B")

    for {left, right} <- Enum.zip(a.hip.trials, b.hip.trials) do
      expected = Enum.map(left.out_reading.after, &CardRelationings.point(&1, "B"))

      for {point, signed} <- Enum.zip(expected, right.out_reading.after),
          {coordinate, reciprocal} <- Enum.zip(point, signed),
          do: assert_in_delta(coordinate, reciprocal, 1.0e-9)

      for trial <- [left, right],
          {before, returned} <- Enum.zip(trial.out_reading.before, trial.returned),
          {coordinate, inverse} <- Enum.zip(before, returned),
          do: assert_in_delta(coordinate, inverse, 1.0e-9)

      assert_in_delta left.relative_height, right.relative_height, 1.0e-9
      assert_in_delta left.relative_height, -left.pitch / 45 * 0.042975731, 1.0e-9
      assert left.physical_turn == nil and right.physical_turn == nil
    end

    assert Enum.map(a.framing.rows, & &1.station) == Enum.to_list(24..28)
    assert Enum.map(a.framing.rows, & &1.ordinate) == [1.205, 1.305, 1.405, 1.505, 1.605]
    assert a.framing.axis == "Y" and b.framing.axis == "Z"

    for {left, right} <- Enum.zip(a.framing.rows, b.framing.rows) do
      assert_in_delta right.ordinate, 0.4 - left.ordinate, 1.0e-9
      refute left.ordinate == Enum.at(left.native, 1)
    end

    for reading <- [a, b] do
      assert reading.framing.committed_extent == nil

      assert Enum.map(reading.recupping.intervals, &Float.round(&1.extent, 2)) == [
               0.06,
               0.04,
               0.06
             ]

      refute reading.recupping.native_station_24["occupiedPassageAvailable"]
      assert reading.recupping.matched_attachment == nil
      assert reading.recupping.mounted_opening == nil
      assert length(reading.recupping.transfer["purchases"]) == 4
      assert reading.recupping.transfer["inverseResidual"] < 1.0e-9
      assert reading.faces.names == ~w(NEAR REAR REAR NEAR)
      assert reading.faces.centered == reading.faces.exact_return
      refute reading.faces.face_origin == reading.faces.centered
      assert reading.faces.mounted_joint == nil
      assert reading.faces.first_missing == :owner_local_elected_face_assignment
    end
  end

  defp read(cards, chart, reuse \\ false, groundward \\ %{folder: nil, file: nil}) do
    scene = AtRestScene.read()
    sources = Map.new(scene.things, &{&1.id, &1})
    turn = get_in(TheatreStanding.current_turn(cards), ["index"]) || 0

    context =
      BoundedStageOne.context("fixture", scene.geometry_revision, @holding, %{turn: turn}, cards)

    basis = HelicalNext.reference()

    basis =
      if reuse do
        Map.put(
          basis,
          :conjoint_references,
          AtRestConjoint.reference_reads(basis.roundabout, NinthPerch.read())
        )
      else
        basis
      end

    AtRestConjoint.read(
      cards,
      sources,
      chart,
      groundward,
      basis,
      context
    )
  end

  defp issue(cards, text, turn, bearing) do
    {:ok, typed} =
      CardMotor.command(cards, :ft, "ordinary_text", %{"text" => text, "turn" => to_string(turn)})

    {:ok, table} = CardMotor.command(typed, :ft, "ordinary_square", %{"index" => 3})
    proposal = FurnishingSurface.ordinary_proposal(table, bearing)

    data = %{
      "holding" => @holding,
      "bearing" => proposal["bearing"],
      "token" => FurnishingSurface.token(table, proposal)
    }

    assert {:error, _} = CardMotor.command(table, :tf, "surface_open", data)
    {:ok, issued} = CardMotor.command(table, :ft, "surface_open", data)
    issued
  end
end
