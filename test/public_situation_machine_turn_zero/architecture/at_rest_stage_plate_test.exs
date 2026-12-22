defmodule PublicSituationMachineTurnZero.Architecture.AtRestStagePlateTest do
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
       AtRestConjoint.read(cards, sources, chart, groundward, HelicalNext.reference(), context).tupleship.stage_plate}
    end)
  end

  test "carries unequal ROOMING bearings and only the existing native Stage prospects", %{
    "A" => a,
    "B" => b
  } do
    assert length(a.stage.doors) == 8
    assert Enum.uniq(Enum.map(a.stage.doors, & &1.sector.span)) |> length() == 8
    assert_in_delta Enum.sum(Enum.map(a.stage.doors, & &1.sector.span)), 360, 1.0e-9
    assert length(hd(a.stage.doors).prospects) == 2
    assert Enum.all?(tl(a.stage.doors), &(&1.prospects == []))

    for {first, reciprocal} <- Enum.zip(a.stage.doors, b.stage.doors) do
      assert first.id == reciprocal.id
      assert first.sector == reciprocal.sector

      assert CardRelationings.point(Enum.at(first.from_here, 2), "B") ==
               Enum.at(reciprocal.from_here, 2)
    end

    assert a.computers.real_real.point == nil
    assert a.computers.real_pretend.point.signed != a.computers.pretend_pretend.point.signed
  end

  test "retains distinct Bearing, aperture, guide and reciprocal Bar dispositions", %{
    "A" => a,
    "B" => b
  } do
    assert a.guide.unsigned_normal_angle == 90
    assert a.guide.historical_comparison_angle > 90
    refute a.opening.eye.finite.inside
    assert a.guide.whole_guide_to_material == nil
    assert a.guide.toe_roll > 1.2
    assert a.guide.existing_doll_miss.margin < -3
    assert length(a.courses.vertical.path) == length(a.courses.lateral.path)
    assert a.courses.vertical.length > a.courses.lateral.length
    assert_in_delta a.courses.vertical.length, b.courses.vertical.length, 1.0e-9
    assert a.reciprocal.ordered == [4, 3, 3, 4]
    assert a.reciprocal.directions_dot > 0.999
    assert a.reciprocal.opposed_dot < -0.999
    assert a.reciprocal.filed_for != a.reciprocal.filed_four
    assert a.reciprocal.actual_binding == nil
  end
end
