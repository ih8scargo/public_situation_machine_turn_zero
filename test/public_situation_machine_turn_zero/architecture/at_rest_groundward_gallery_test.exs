defmodule PublicSituationMachineTurnZero.Architecture.AtRestGroundwardGalleryTest do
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
       AtRestConjoint.read(cards, sources, chart, groundward, HelicalNext.reference(), context).tupleship.groundward_gallery}
    end)
  end

  test "Ground-first and Bellows Post keep their separate source and signed residual", %{
    "A" => a,
    "B" => b
  } do
    assert length(a.wedgings) == 8
    assert a.levels.room_boundary == nil
    assert a.projection.slices |> Enum.map(& &1.index) == [0, 3]

    for {g, signed} <- Enum.zip(a.wedgings, b.wedgings) do
      assert g.mount == nil
      assert g.comparison.post_distance > 0
      assert_in_delta g.comparison.post_distance, signed.comparison.post_distance, 1.0e-9
      assert Enum.map(g.points, &CardRelationings.point(&1, "B")) == signed.points
      assert g.from_table_to_rail == 5
    end

    [x, y, z] = hd(a.projection.post)
    assert_in_delta x, 3.90, 1.0e-9
    assert_in_delta y, 0, 1.0e-9
    assert_in_delta z, -1.035, 1.0e-9
    assert_in_delta hd(a.projection.slices).post_section.margin, -0.59, 1.0e-9
    refute hd(a.projection.post) == a.projection.fifth_drop
    assert a.elevations.quarter == 90
    assert a.elevations.pretend.degrees == 45
    assert_in_delta a.elevations.cubical.degrees, 35.264389683, 1.0e-9
  end

  test "replays the native first offset, differentiates controls, and restores every parent", %{
    "A" => a,
    "B" => b
  } do
    modes = a.offsets.modes
    assert a.offsets.native_station_ids == [0, 2, 4, 6, 8, 10]
    assert_in_delta Enum.at(a.offsets.displacement, 1), 0.25, 1.0e-9
    assert_in_delta Enum.at(b.offsets.displacement, 2), -0.25, 1.0e-9
    assert_in_delta Enum.at(modes.applied.steps, 3).height_from_start, 1, 1.0e-9
    assert_in_delta List.last(modes.zero.steps).height_from_start, 0, 1.0e-9
    assert List.last(modes.applied.steps).after != List.last(modes.displaced_origin.steps).after
    assert hd(modes.lateral_after.steps).after != hd(modes.lateral_before.steps).after

    for {_mode, trace} <- modes, row <- trace.steps, do: assert(row.inverse_residual < 1.0e-9)

    assert a.authority.physical_move == nil
    assert a.authority.new_debit == 0
  end

  test "Lily appointment and Hip centering remain separate from native authority", %{"A" => a} do
    [left, right] = a.lily.lily_points
    assert left.pointing == right.pointing
    assert_in_delta a.lily.opposed_control_dot, -1, 1.0e-9
    assert a.lily.mount == nil
    assert a.hips.measured_difference == nil
    assert a.hips.prepared.difference > 0
    [_, xt, _] = a.hips.centered[:XT]
    [_, yt, _] = a.hips.centered[:YT]
    assert_in_delta yt - xt, a.hips.prepared.difference, 1.0e-9
  end
end
