defmodule PublicSituationMachineTurnZero.Architecture.AtRestBendingableOneTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{AtRestBendingableOne, CardRelationings}
  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2, dot: 2]

  test "the filed FOUR produces unique lattice identities and four two-face cells on B" do
    for chart <- ~w(A B), degrees <- [-90, -30, 0, 30, 90] do
      fold = AtRestBendingableOne.fold(chart, degrees)
      assert length(Enum.uniq_by(fold.vertices, & &1.id)) == 25
      assert length(Enum.uniq_by(fold.edges, & &1.id)) == 40
      assert length(Enum.uniq_by(fold.cells, & &1.id)) == 16
      assert Enum.frequencies_by(fold.cells, & &1.side) == %{fixed: 6, moving: 6, split: 4}
      assert Enum.frequencies_by(fold.vertices, & &1.side) == %{fixed: 10, crease: 5, moving: 10}
      assert length(fold.diagonals.b.vertices) == 5
      assert fold.diagonals.b.hit == :one_shared_crease_no_unique_face_normal
      assert %{standing: :shared_crease, normal: nil} = fold.diagonals.b.control
      assert fold.unit_edge_error < 1.0e-9
      assert fold.inverse_residual < 1.0e-9
      assert fold.received_frame_residual < 1.0e-9
      assert fold.basis_residual < 1.0e-9
      assert fold.exact_return == fold.before
      assert fold.mounted_hinge == nil

      wall = fold.numbered_wall
      assert Enum.map(wall.course, &wall.labels[&1].upper_left) == [5, 6, 2]
      assert Enum.map(wall.course, &wall.labels[&1].lower_left) == [9, 10, 14]
      assert wall.crease_center.local == [1.5, 2.5, 0.0]
      assert wall.direct_crossing.local == [1, 3, 0]
      assert wall.reflection.crossing == "vertex/1/3"
      assert wall.return == Enum.reverse(wall.course)
      assert Enum.frequencies_by(Map.values(wall.edge_owners), &length/1) == %{1 => 16, 2 => 24}
      assert wall.passage.standing == :held
      assert wall.passage.installed_support == nil

      for cell <- Enum.filter(fold.cells, &(&1.side == :split)) do
        assert [%{side: :fixed}, %{side: :moving}] = cell.faces
        assert Enum.all?(cell.faces, & &1.finite)

        assert Enum.all?(cell.shared_crease.vertices, fn vertex ->
                 Enum.all?(cell.faces, &(vertex in &1.ordered_vertices))
               end)

        [a, b] = cell.faces
        assert_in_delta dot(a.normal, b.normal), :math.cos(degrees * :math.pi() / 180), 1.0e-9
      end
    end

    assert AtRestBendingableOne.fold("A", 90.1) == nil
    assert AtRestBendingableOne.fold("other", 0) == nil
  end

  test "signed directions and original membership survive reciprocal folding" do
    a = AtRestBendingableOne.fold("A", 30)
    b = AtRestBendingableOne.fold("B", 30)

    for {x, y} <- Enum.zip(a.vertices, b.vertices) do
      assert x.id == y.id and x.side == y.side
      assert y.point == CardRelationings.point(x.point, "B")
      assert norm(sub(CardRelationings.native_point(y.point, "B"), x.point)) < 1.0e-9
    end

    assert [u, v, w] = a.upper_right.local
    assert_in_delta u, 3.732050807568877, 1.0e-9
    assert_in_delta v, 3.732050807568877, 1.0e-9
    assert_in_delta w, 1.414213562373095, 1.0e-9
  end

  test "the filed references keep Glass, tip remainder, hip elevation, markers and Valve order separate" do
    for chart <- ~w(A B) do
      %{sections: sections, hips: hips, groundward: corners, valve_order: valve} =
        AtRestBendingableOne.references(chart)

      assert_in_delta sections.monitor.extent, 0.020, 1.0e-9
      assert_in_delta sections.glass.extent, 0.009, 1.0e-9
      assert_in_delta sections.tip.groundward_remainder, -0.004142135624, 1.0e-9
      assert_in_delta hips.inclined_v, 0.052168564059, 1.0e-9
      assert_in_delta hips.inclined_normal, 0.031181210702, 1.0e-9
      assert Enum.map(corners, & &1.table.marker) == [2, 1, 4, 3]
      assert Enum.all?(corners, &(&1.table.residual < 1.0e-9 and &1.cloth_attachment == nil))
      assert valve.disposition == :refused_valve_before_rigid_cloth
      assert_in_delta valve.separation, 1.245445291, 1.0e-8
      assert valve.support == nil
    end
  end
end
