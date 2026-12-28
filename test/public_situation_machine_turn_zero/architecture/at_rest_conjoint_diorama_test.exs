defmodule PublicSituationMachineTurnZero.Architecture.AtRestConjointDioramaTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestConjointDiorama,
    AtRestQuadrangling,
    AtRestScene,
    CardMotor,
    CardRelationings,
    CardThreshold,
    ProjectioningManifold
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
