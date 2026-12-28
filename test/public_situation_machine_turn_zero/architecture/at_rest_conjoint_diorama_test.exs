defmodule PublicSituationMachineTurnZero.Architecture.AtRestConjointDioramaTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestConjointDiorama,
    AtRestGlass,
    AtRestReceivingCourse,
    AtRestQuadrangling,
    AtRestScene,
    AtRestStanchion,
    CardMotor,
    CardRelationings,
    CardThreshold,
    CollarRegistration,
    FurnishingSurface,
    InauguralComingAboard,
    ProjectioningManifold,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [cross: 2, dot: 2, norm: 1, sub: 2]

  test "both roles share one Crossing and carry four held Toe Stitchings and two HALF offices" do
    crossing = AtRestScene.projectioning_crossing()

    for chart <- ~w(A B) do
      manifold = ProjectioningManifold.crossing_regard(crossing, chart)
      geometry = AtRestQuadrangling.comparison(chart)
      joined = AtRestConjointDiorama.read(chart, crossing, manifold.native_squares, geometry, [])

      assert joined.crossing.source == crossing.source
      assert length(joined.crossing.corners) == 4
      assert length(joined.square_offices) == 4
      assert length(joined.native_squares) == 4
      assert joined.square_office_binding == CardRelationings.square_office_binding(chart)
      assert joined.square_office_binding.mounting == nil
      assert joined.square_office_binding.material_effect == :none
      assert joined.purchasing_correspondence == nil
      assert Enum.map(joined.owners, & &1.role) == ~w(receiving reciprocal)

      for ship <- joined.owners do
        assert ship.cob_count == 1
        assert Enum.map(ship.toes, & &1.office) == ["Leading Toe", "Trailing Toe"]
        assert Enum.all?(ship.toes, &(is_nil(&1.point) and is_nil(&1.support)))
        assert Enum.map(ship.halves, & &1.office) == joined.half_offices
        assert Enum.all?(ship.halves, &(is_nil(&1.endpoints) and is_nil(&1.support)))
        assert is_nil(ship.purchasing)
      end
    end
  end

  test "the shared reliable SIX returns from the native Seat without assigning an engagement" do
    seat = TraversalingPurchase.medium()["seat"]
    a = AtRestReceivingCourse.tongue_reference(seat, "A")
    b = AtRestReceivingCourse.tongue_reference(seat, "B")

    assert a.from == hd(a.ordered_path)
    assert a.toward == List.last(a.ordered_path)
    assert a.return_path == Enum.reverse(a.ordered_path)
    assert b.ordered_path == Enum.map(a.ordered_path, &CardRelationings.point(&1, "B"))
    assert b.return_path == Enum.reverse(b.ordered_path)
    assert_in_delta a.developed, b.developed, 1.0e-12
    assert a.inverse_residual < 1.0e-12 and b.inverse_residual < 1.0e-12
    assert a.engagement == nil and b.engagement == nil
    [x, y, z] = seat
    assert AtRestReceivingCourse.tongue_reference([x * 1.0, y, z], "B") == b
    assert AtRestReceivingCourse.tongue_reference([99, 0, 0], "A") == nil
  end

  test "the Gallery extent is bounded by its authored Road and uses its existing projection" do
    original = FurnishingSurface.ordinary_proposal(CardMotor.initial())
    assert {:error, _} = FurnishingSurface.gallery_extent(original, 0.0)
    proposal = Map.put(original, "authoringFrame", %{"revision" => original["draftDigest"]})

    available =
      get_in(FurnishingSurface.road_registration(proposal), ~w(projection seven available))

    amount = available / 3

    assert {:ok, viewed, appointment} = FurnishingSurface.gallery_extent(proposal, amount)
    assert viewed["authoringFrame"] == proposal["authoringFrame"]
    assert viewed["pocket"] == proposal["pocket"]
    assert viewed["address"] == proposal["address"]
    assert appointment.extent == amount
    output = get_in(FurnishingSurface.road_registration(viewed), ~w(projection seven))
    assert_in_delta output["particular"], amount, 1.0e-10
    assert_in_delta output["three"]["projected"], output["four"]["return"], 1.0e-10

    assert {:ok, _, _} = FurnishingSurface.gallery_extent(proposal, available)
    assert {:error, _} = FurnishingSurface.gallery_extent(proposal, available + 0.00001)
    assert {:error, _} = FurnishingSurface.gallery_extent(proposal, -0.01)
  end

  test "the signed finite optical controls distinguish Far Glass and Far Monitor" do
    [a, b] = for chart <- ~w(A B), do: AtRestGlass.screen_incidence(chart)
    [_, far_a, monitor_a, _] = a.faces
    [_, far_b, monitor_b, _] = b.faces

    assert far_a.aimed.on_segment and far_b.aimed.on_segment
    refute far_a.horizontal.on_segment
    refute far_b.horizontal.on_segment
    refute monitor_a.aimed.on_segment
    refute monitor_b.aimed.on_segment
    assert far_a.reverse.on_segment and far_b.reverse.on_segment
    assert_in_delta Enum.at(far_a.offset, 1), -0.009625, 1.0e-12
    assert_in_delta Enum.at(far_b.offset, 2), 0.009625, 1.0e-12
    assert norm(sub(far_b.aimed.point, CardRelationings.point(far_a.aimed.point, "B"))) < 1.0e-12
    assert_in_delta far_a.reverse.parameter + far_a.aimed.parameter, 1.0, 1.0e-12
    assert far_a.physical_clearance == nil
  end

  test "the signed Card Rail retains all nine joints and the separate downward NINTH sightline" do
    a = Enum.map(0..9, &CardMotor.nav_regard(&1, "A"))
    b = Enum.map(0..9, &CardMotor.nav_regard(&1, "B"))

    for course <- [a, b] do
      for [from, toward] <- Enum.chunk_every(course, 2, 1, :discard) do
        assert List.last(from.interval) == hd(toward.interval)
        assert List.last(from.path) == hd(toward.path)
      end

      for card <- course do
        [from, toward] = card.interval
        assert_in_delta toward - from, 0.60, 1.0e-12
        assert card.total == 6
        assert card.cob_course == nil
        assert card.permanent_stock_length == nil
        assert card.anchored_turn_index == nil
      end

      ninth = List.last(course)
      [left, right] = ninth.path
      assert norm(cross(ninth.ninth.direction, sub(left, right))) > 0.1
    end

    for {here, across} <- Enum.zip(a, b) do
      assert across.path == Enum.map(here.path, &CardRelationings.point(&1, "B"))
    end
  end

  test "the filed Valve enters, the transported Collar misses and its projected control is in-plane" do
    [first | _] = InauguralComingAboard.pockets(InauguralComingAboard.prepared())

    plane =
      ProjectioningManifold.receiving(
        first,
        [0, 0],
        0,
        ProjectioningManifold.inherited_plane(nil)
      )

    collar =
      CollarRegistration.prospective(%{"plane" => plane}, %{"nativePin" => [3, 1, -3]}, "A")

    for chart <- ~w(A B) do
      joint = CollarRegistration.ordered_comparison(collar, chart)
      line = joint["lineReturn"]
      assert %{inside: true, parameter: parameter, uv: [u, v]} = joint["valveEntry"]
      assert_in_delta parameter, 0.270, 1.0e-9
      assert_in_delta u, 0.50, 1.0e-9
      assert_in_delta v, 0.50, 1.0e-9
      assert joint["standing"] == "parallel-miss"
      assert_in_delta joint["planeSeparation"], -0.490233987, 1.0e-9
      assert joint["planeSeparation"] == line["reverseDirectionGap"]
      assert joint["planeSeparation"] == -line["oppositeNormalGap"]
      assert_in_delta line["projectedControl"]["planeGap"], 0, 1.0e-12
      assert_in_delta line["projectedControl"]["signedIncidence"], 0, 1.0e-12
      assert line["pretending"]["return"] == Enum.reverse(line["pretending"]["points"])
      assert joint["parameter"] == nil
      assert joint["support"] == nil
      assert line["real"] == nil
    end
  end

  test "the Horse Stanchion regards E, one native Cage and the Table without furnishing a receiver" do
    cards = CardMotor.initial()

    [a, b] =
      for chart <- ~w(A B) do
        card = CardMotor.face(9, chart)
        AtRestStanchion.regard(%{chart: chart, card: card["id"]}, nil, cards, %{}, nil, nil)
      end

    for read <- [a, b] do
      detent = read.detent
      comparison = read.numerical
      assert_in_delta detent.local_trial.toward_e, 2 - :math.sqrt(2), 1.0e-12
      assert_in_delta detent.local_trial.remaining_at_zero, :math.sqrt(2), 1.0e-12
      trial = detent.local_trial

      assert Enum.all?(Enum.zip(trial.local, Enum.reverse(trial.local_inverse)), fn {from, back} ->
               norm(sub(from, back)) < 1.0e-12
             end)

      assert Enum.all?(Enum.zip(trial.directed_tangents, Enum.reverse(trial.inverse_tangents)), fn
               {forward, back} -> abs(dot(forward, back) + 1) < 1.0e-12
             end)

      assert_in_delta detent.local_trial.lower_right_depth, 0.004142135624, 1.0e-12
      assert_in_delta detent.local_trial.halfway_depth, 0.002071067812, 1.0e-12
      assert_in_delta detent.local_trial.fold_degrees, 0.438527193, 1.0e-9
      assert comparison.particularizing_reserve == 0.01
      assert_in_delta comparison.conditional_result, 0.586626756750649, 1.0e-12
      assert_in_delta comparison.difference, 0.000840319123744, 1.0e-12
      assert_in_delta comparison.finite_gap, 1.430028139, 1.0e-9
      assert_in_delta comparison.up_normal_dot, 0.0, 1.0e-12
      assert length(read.letters) == 25
      assert detent.return == Enum.reverse(detent.forward)
      assert Enum.all?(detent.forward, &(&1.residual < 1.0e-12))
      assert Enum.all?(read.table.rows, &(&1.regard.residual < 1.0e-12))
      assert read.material_effect == :none
      assert detent.locative == nil
      assert detent.mounted_receiver == nil
      assert comparison.shared_occurrence == nil
      assert read.cage.recipient == nil
      assert read.table.receiver == nil
    end

    assert b.line == Enum.map(a.line, &CardRelationings.point(&1, "B"))
    assert b.cage.return == Enum.map(a.cage.return, &CardRelationings.point(&1, "B"))
    assert b.table.return == Enum.map(a.table.return, &CardRelationings.point(&1, "B"))

    other = List.last(a.letters)["id"]
    read = AtRestStanchion.regard(%{chart: "A", card: a.card}, nil, cards, %{}, nil, other)
    assert read.cage.office["id"] == other
    assert read.frame == a.frame
    refused = AtRestStanchion.regard(%{chart: "A", card: a.card}, nil, cards, %{}, nil, "unfiled")
    assert is_binary(refused.cage.refusal)
  end

  test "all sixteen signed frames preserve ordered corners, inverses and composition" do
    a = CardRelationings.square_office_binding("A")
    b = CardRelationings.square_office_binding("B")
    ids = ~w(grounded-HERE constitutional:HERE monitor-FOUR-projected-HERE field-side)
    assert Enum.map(a.squares, & &1.id) == ids

    assert Enum.map(a.relations, &{&1.from, &1.toward}) ==
             for(from <- ids, toward <- ids, do: {from, toward})

    assert List.last(a.squares).source_boundary != List.last(a.squares).corners

    for binding <- [a, b] do
      for %{basis: [u, v, normal]} <- binding.squares do
        assert_in_delta dot(cross(u, v), normal), 1.0, 1.0e-12
      end

      for relation <- binding.relations do
        reverse =
          Enum.find(
            binding.relations,
            &(&1.from == relation.toward && &1.toward == relation.from)
          )

        assert relation.inverse == Map.take(reverse, [:from, :toward])
        assert length(relation.corners) == 4

        for {corner, inverse} <- Enum.zip(relation.corners, reverse.corners) do
          assert corner.from == inverse.toward
          assert corner.toward == inverse.from
          assert norm(sub(corner.delta, Enum.map(inverse.delta, &(-&1)))) < 1.0e-12
          assert corner.forward_residual < 1.0e-12 and corner.inverse_residual < 1.0e-12
          if relation.from == relation.toward, do: assert(corner.extent == 0)
        end
      end

      move = fn point, from, toward ->
        local = CardThreshold.chart(point, from.center, from.basis)
        CardThreshold.resolve(local, toward.center, toward.basis)
      end

      for from <- binding.squares, via <- binding.squares, toward <- binding.squares do
        p = CardRelationings.point([3.21, 1.54, -1.98], binding.chart)

        assert norm(sub(move.(move.(p, from, via), via, toward), move.(p, from, toward))) <
                 1.0e-12
      end
    end

    for {left, right} <- Enum.zip(a.relations, b.relations),
        {x, y} <- Enum.zip(left.corners, right.corners) do
      assert norm(sub(CardRelationings.point(x.mapped, "B"), y.mapped)) < 1.0e-12
      assert_in_delta x.extent, y.extent, 1.0e-12
    end

    cf = Enum.find(a.relations, &(&1.from == "constitutional:HERE" && &1.toward == "field-side"))

    for corner <- cf.corners do
      assert norm(sub(corner.delta, [3, 2.1825, -0.2625])) < 1.0e-12
      assert_in_delta corner.extent, 3.719168254, 1.0e-9
    end
  end

  test "the local B58 re-reference maps optical points but holds the material appointment" do
    attachment = %{
      receipt: "existing",
      grant: "approved",
      extent: [1, 2],
      chart: "A",
      recipient: %{
        holding: "recipient",
        term: "local",
        screen: "own",
        turn: 0,
        registration: "occurrence"
      },
      material_contract: %{status: "held"},
      seat: %{native: [3, 1, -3], occasion: 2},
      material_point: nil,
      ordered_vertices: nil,
      seat_transform: nil,
      support: nil,
      first_missing: "Native appointment"
    }

    center = [4, 1, -2]
    corners = [[3, 0, -2], [5, 0, -2], [5, 2, -2], [3, 2, -2]]

    observationing = %{
      receipt: "existing",
      chart: "A",
      receiver: "own",
      registration: "occurrence",
      pointing_origin: %{center: [3, 0, -3]},
      surface: %{center: center, corners: corners, source: "ordinary Harbor", inverse: 0.0},
      targets: [%{id: "center", point: center}]
    }

    five = %{
      receipt: "existing",
      chart: "A",
      screen: "own",
      receiving_turn: 0,
      source: %{reference: "approved", extent: [1, 2]},
      retained_four: %{point: center, corners: corners},
      purchase_section: %{
        observationing_five: observationing,
        zero_i: %{purchasing_surface: %{five_mounting: attachment}}
      }
    }

    cards = CardMotor.initial()
    context = %{holding: "recipient"}
    read = AtRestConjointDiorama.authenticated(cards, context, five)
    assert read["A"].purchasing.corners == corners
    assert read["B"].purchasing.corners == Enum.map(corners, &CardRelationings.point(&1, "B"))
    assert read["B"].purchasing.seat == CardRelationings.point(attachment.seat.native, "B")

    for chart <- ~w(A B) do
      assert read[chart].purchasing.receipt == "existing"
      assert read[chart].purchasing.provenance.term == "local"
      assert read[chart].purchasing.material_point == nil
      assert read[chart].purchasing.support == nil
      assert read[chart].purchasing.material_contract.status == "held"
      [address] = read[chart].purchasing.targets
      assert address.crossing.toward == CardRelationings.point(center, chart)
      assert is_binary(address.crossing.forward.status)
      assert is_binary(address.crossing.reciprocal.status)
      assert read[chart].acquired == nil
    end

    foreign = put_in(five[:purchase_section][:observationing_five][:receipt], "other")
    assert AtRestConjointDiorama.authenticated(cards, context, foreign)["A"].purchasing == nil
  end
end
