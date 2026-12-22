defmodule PublicSituationMachineTurnZero.Architecture.AtRestAirinessDollTest do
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
       AtRestConjoint.read(cards, sources, chart, groundward, HelicalNext.reference(), context).tupleship.airiness_doll}
    end)
  end

  test "keeps the fixed Seat and expresses the two directed Regards in both charts", %{
    "A" => a,
    "B" => b
  } do
    assert a.seat == [3, 1, -3]
    assert a.down.from == a.perch
    assert a.down.toward == [3, 0, -3]
    assert a.down.support == [a.down.toward, a.seat]
    assert a.down.vertical < 0
    assert a.up.vertical > 0
    assert a.up.from != a.seat and a.up.from != a.perch
    assert a.up.direct_cut.between
    refute a.up.direct_cut.finite
    assert a.up.direct_cut.margin < -3
    assert a.up.mounted_transform == nil
    assert a.seventh.phase == "AT REST" and a.seventh.carried == nil

    for {native, reciprocal} <- [
          {a.seat, b.seat},
          {a.down.toward, b.down.toward},
          {a.up.from, b.up.from},
          {a.up.toward, b.up.toward},
          {a.up.direct_cut.point, b.up.direct_cut.point}
        ] do
      assert CardRelationings.point(native, "B") == reciprocal
    end

    assert a.up.direct_cut.margin == b.up.direct_cut.margin
  end

  test "reuses the 25 matched A04 addresses and preserves the separate FIVE miss", %{
    "A" => a,
    "B" => b
  } do
    assert a.gauge.a04 == b.gauge.a04
    assert Enum.map(a.gauge.a04.addresses, & &1.address) == Enum.to_list(0..24)
    assert Enum.map(a.gauge.a04.comparisons, & &1.delta) == [-0.5, 0.0, 0.5]
    assert Enum.all?(a.gauge.a04.addresses, &(&1.reference == Enum.at(&1.samples, 1)))
    assert a.gauge.road_binding == nil
    assert Enum.all?(a.five.cuts, &(&1.result == :miss and &1.margin < 0))
  end
end
