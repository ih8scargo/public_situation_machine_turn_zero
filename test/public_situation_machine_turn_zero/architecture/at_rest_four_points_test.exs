defmodule PublicSituationMachineTurnZero.Architecture.AtRestFourPointsTest do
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
       AtRestConjoint.read(cards, sources, chart, groundward, HelicalNext.reference(), context).tupleship.four_points}
    end)
  end

  test "resolves independently of Screen interception and preserves adverses", %{
    "A" => a,
    "B" => b
  } do
    u = a.upper.cases
    assert u.thing.resolve.result == :resolved
    assert u.thing.resolve.residual < 1.0e-9
    refute u.thing.resolve.point == u.screen.resolve.point
    assert Enum.all?(u.thing.screen, &(&1.result == :hit))
    assert u.five.resolve.result == :resolved
    assert Enum.all?(u.five.screen, &(&1.result == :miss and &1.margin < 0))
    assert u.parallel.resolve.result == :parallel
    assert Enum.all?(u.parallel.screen, &(&1.result == :hit))
    assert u.skew.resolve.result == :skew
    assert u.behind.resolve.result == :behind
    assert u.withheld.resolve.result == :unknown
    assert Enum.all?(u.outside.screen, &(&1.result == :miss and &1.margin < 0))
    assert_in_delta u.displaced.target_residual, 0.25, 1.0e-9

    for {{_, forward}, {_, reciprocal}} <- Enum.zip(Enum.sort(u), Enum.sort(b.upper.cases)) do
      assert forward.resolve.result == reciprocal.resolve.result

      if forward.resolve.point do
        assert Enum.all?(
                 Enum.zip(
                   CardRelationings.point(forward.resolve.point, "B"),
                   reciprocal.resolve.point
                 ),
                 fn {x, y} -> abs(x - y) < 1.0e-9 end
               )
      end
    end
  end

  test "retains alternatives, genuine holds, and both Motor faces", %{"A" => a} do
    assert length(a.candidates.eyes_hips) == 4
    assert length(a.candidates.head_eye) == 4
    assert Enum.at(a.candidates.head_eye, 1).kind == :endpoint
    assert a.upper.measured_bilateral == nil
    assert a.reciprocal_election == nil
    assert a.conditions.rule == nil
    assert a.conditions.executive_effect == nil
    assert length(a.motor) == 10
    assert hd(a.motor).predecessor == nil and List.last(a.motor).successor == nil
    assert Enum.all?(a.motor, &(Map.keys(&1.faces) == ["A", "B"] and &1.mounted_wedging == nil))
    assert a.register.retired == []
    assert Enum.any?(a.register.rows, &(&1.result == :miss and &1.margin == -0.025))

    assert Enum.any?(
             a.register.rows,
             &(&1.result == :not_due and &1.joint == "Human-directed Light return")
           )

    assert_in_delta a.cob.cross.out, 0.5, 1.0e-9
    assert_in_delta a.cob.model.out, 4.5, 1.0e-9
    assert_in_delta a.cob.keyboard.gain, 0.12474278756555962, 1.0e-12
  end
end
