defmodule PublicSituationMachineTurnZero.Architecture.AtRestToeCurvatureTest do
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
       AtRestConjoint.read(cards, sources, chart, groundward, HelicalNext.reference(), context).tupleship.toe_curvature}
    end)
  end

  test "holds the addressed material, ordered Toes and separate guide in both frames", %{
    "A" => a,
    "B" => b
  } do
    assert a.shared.cob_same_line and b.shared.cob_same_line
    assert a.shared.physical_rail_join == nil
    assert a.doll.direct_miss.margin < -3
    assert a.cob.mounted_return == nil
    assert Enum.map(a.letters, & &1.glyph) == ~w(R O O M)
    refute Enum.at(a.letters, 1).identity == Enum.at(a.letters, 2).identity

    for {native, reciprocal} <- Enum.zip(a.letters, b.letters) do
      assert native.identity == reciprocal.identity
      assert Enum.map(native.toes, & &1.office) == ~w(leading trailing)
      assert Enum.all?(native.toes, &(&1.rail_edge_residual < 1.0e-9))
      assert native.toe_spacing > 0
      assert native.signed_turn_per_extent == -native.reverse_turn_per_extent
      assert native.without_guide.crown_displacement > 0
      refute native.guide.stitch
      assert native.mounting == nil
      assert Enum.map(native.material, &CardRelationings.point(&1, "B")) == reciprocal.material
      assert native.flat == reciprocal.flat
    end
  end

  test "uses the same fixed Eye for an alternate receiver and detects flat-shape error", %{
    "A" => a,
    "B" => b
  } do
    [r | _] = a.letters
    [reciprocal | _] = b.letters
    assert r.projection.fixed_eye.origin == r.projection.changed_receiver.origin
    refute r.projection.fixed_eye.origin == r.projection.substituted_origin.origin
    assert r.projection.fixed_eye.flat_shape_residual > 0
    assert r.projection.fixed_eye.curvature_residual > 0
    assert r.projection.fixed_eye.registered_material_to_flat == nil

    assert_in_delta r.projection.fixed_eye.curvature_residual,
                    reciprocal.projection.fixed_eye.curvature_residual,
                    1.0e-9
  end
end
