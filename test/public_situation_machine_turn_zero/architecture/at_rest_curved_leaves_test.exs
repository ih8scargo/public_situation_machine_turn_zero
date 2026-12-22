defmodule PublicSituationMachineTurnZero.Architecture.AtRestCurvedLeavesTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestConjoint,
    AtRestScene,
    BoundedStageOne,
    CardMotor,
    CardRelationings,
    HelicalNext
  }

  setup_all do
    scene = AtRestScene.read()
    sources = Map.new(scene.things, &{&1.id, &1})
    cards = CardMotor.initial()

    context =
      BoundedStageOne.context(
        String.duplicate("0", 40),
        scene.geometry_revision,
        "test",
        %{turn: 0},
        cards
      )

    groundward = %{folder: nil, file: nil, acquired_file: nil}

    Map.new(["A", "B"], fn chart ->
      {chart,
       AtRestConjoint.read(cards, sources, chart, groundward, HelicalNext.reference(), context).tupleship.curved_leaves}
    end)
  end

  test "taper opens in each appointed direction and signs the same fixed world", %{
    "A" => a,
    "B" => b
  } do
    for leaf <- [:issuing, :returning] do
      left = a.hands.directed[leaf]
      right = b.hands.directed[leaf]
      assert hd(left.stations).width < List.last(left.stations).width
      assert left.developed_sampled > left.chord
      assert_in_delta left.developed_sampled, right.developed_sampled, 1.0e-10

      for {s, t} <- Enum.zip(left.stations, right.stations) do
        compare_points(CardRelationings.point(s.center, "B"), t.center)

        for {p, q} <- Enum.zip(s.section, t.section),
            do: compare_points(CardRelationings.point(p, "B"), q)
      end
    end

    assert a.references.seat.point == [3, 1, -3]
    assert a.references.slit.corners != a.references.slate.corners
    assert List.last(a.hands.directed.returning.stations).center |> Enum.at(2) < -3
    assert a.physical_transfer == nil
    assert a.physical_twist == nil
  end

  test "distinguishes finite sampled fit, reversal, reflection and inherited miss", %{"A" => a} do
    for leaf <- [:issuing, :returning] do
      directed = a.hands.directed[leaf]
      reflected = a.hands.reflected[leaf]
      assert length(directed.finite.slit.center) == 1
      assert hd(directed.finite.slit.center).inside
      assert directed.finite.slit.sampled_edge_clearance > 0
      forward = hd(directed.finite.slit.center)
      reverse = hd(directed.reverse_finite.slit.center)
      assert_in_delta forward.signed, -reverse.signed, 1.0e-10
      Enum.zip_with(forward.uv, reverse.uv, fn x, y -> assert_in_delta x, y, 1.0e-10 end)
      refute hd(reflected.finite.slit.center).point == forward.point
    end

    assert hd(a.hands.directed.issuing.finite.slate.center).inside
    assert a.hands.directed.issuing.finite.slate.sampled_edge_clearance == nil
    assert a.hands.directed.issuing.finite.cage.center == []
    assert a.hands.directed.issuing.finite.screen.center == []
    refute a.comparison.center_upright.cage.inside
    assert_in_delta a.comparison.stock.full_edge_excess, 0.025, 1.0e-10
    assert a.comparison.occupied_cap == nil
    assert hd(a.hands.directed.issuing.slate_chord).inside

    for side <- [:front, :rear] do
      [hit] = a.comparison.voicing_seat_back[side]
      assert hit.inside
      assert hit.parameter > 0 and hit.parameter < 1
    end
  end

  defp compare_points(first, second) do
    Enum.zip_with(first, second, fn x, y -> assert_in_delta x, y, 1.0e-10 end)
  end
end
