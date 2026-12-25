defmodule PublicSituationMachineTurnZero.Architecture.AtRestConjointDioramaTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestConjointDiorama,
    AtRestQuadrangling,
    AtRestScene,
    CardMotor,
    CardRelationings,
    ProjectioningManifold
  }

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
      assert joined.square_office_binding == nil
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
