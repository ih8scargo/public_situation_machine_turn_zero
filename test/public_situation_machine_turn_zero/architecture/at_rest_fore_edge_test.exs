defmodule PublicSituationMachineTurnZero.Architecture.AtRestForeEdgeTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestCenterRegarding,
    AtRestForeEdge,
    CardRelationings,
    HelicalNext
  }

  test "both signed Fore Edge returns, wrong sign and actual stock/Valve refusal" do
    a = AtRestForeEdge.read("A", scope(), face("A"))

    for chart <- ~w(A B) do
      read = AtRestForeEdge.read(chart, scope(), face(chart))
      assert read.stock.fore_edge.turn == 0
      assert read.stock.fore_edge.forward == signed(a.stock.fore_edge.forward, chart)
      assert read.stock.fore_edge.reciprocal == Enum.reverse(read.stock.fore_edge.forward)
      assert read.stock.faces.upper.normal != read.stock.faces.axial_top.normal
      assert [%{parameter: 0.94, point: point}] = read.stock.xt_to_xt.hits
      assert point == CardRelationings.point([3.0, 0.0, -2.94], chart)
      assert read.stock.xt_to_xt.finite_face.disposition == :boundary_not_interior
      assert [u, v] = read.stock.xt_to_xt.finite_face.incidence.uv
      assert_in_delta u, 0.5, 1.0e-9
      assert_in_delta v, 0.0, 1.0e-9
      assert read.stock.yt_to_xt.axle_intersections == []
      assert_in_delta read.stock.yt_to_xt.axial_gap, 1.46, 1.0e-9
      assert length(read.stock.yt_to_xt.straight_trial.occupied_hits) > 0
      assert read.projection.out_reading.return == read.projection.original
      assert read.projection.out_reading.effect == :none
      assert read.projection.inverse_residual < 1.0e-9
      assert_in_delta Enum.at(read.historical_r58.axial_cuts, 1).forward, 8 / 27, 1.0e-9
      assert_in_delta read.historical_r58.transverse_comparison.gap, 0.06, 1.0e-9
      assert_in_delta read.historical_r58.pan["nativeStation24"]["margin"], -0.15, 1.0e-9
      refute read.historical_r58.actual_course_authorized
      assert read.screen.out_reading.return == [read.screen.own_center]
      assert_in_delta read.screen.unit_remainder, 1 - 1 / :math.sqrt(2), 1.0e-9
      assert read.screen.actual_left_offset == nil

      for {id, angle} <- [{read.stock.fore_edge.id, -90}, {"wrong-edge", 90}] do
        refusal = AtRestForeEdge.project(read.stock, chart, scope(), id, angle)
        assert refusal.after == nil
        assert refusal.return == read.stock.fore_edge.forward
        assert refusal.effect == :none
      end
    end
  end

  test "U13 and N18/M19 use the placed chord address from the Bunting producer" do
    reference = HelicalNext.reference()

    for chart <- ~w(A B) do
      read = AtRestCenterRegarding.caging_return(reference, chart)
      assert read.dense_points == 145
      assert read.u13.purchase == 0.5
      assert read.u13.prepared_next.index == 2
      assert read.u13.prepared_next.dense_sample == 72
      assert read.u13.centerline_residual < 1.0e-12
      assert read.n18.leading.dense_segment == [97, 98]
      assert read.n18.trailing.dense_segment == [103, 104]
      assert read.n18.trailing.point == read.n18.m19.point
      assert read.n18.actual_finite_opening == nil
      [flat, original] = read.compression_at_u13
      assert flat.original_source_required_for_inverse
      assert flat.current != flat.original
      assert flat.return == flat.original
      assert original.return == original.original
      assert Enum.all?(original.signed_delta, &(abs(&1) < 1.0e-12))
    end
  end

  defp scope, do: %{screen: "retained", receiving_turn: 0}

  defp face(chart) do
    %{
      center: CardRelationings.point([0, 0, 0], chart),
      corners: signed([[-1, -1, 0], [1, -1, 0], [1, 1, 0], [-1, 1, 0]], chart),
      basis:
        Enum.map(
          [[1, 0, 0], [0, 1, 0], [0, 0, 1]],
          &PublicSituationMachineTurnZero.Architecture.ClaspedSections.vector(&1, chart)
        )
    }
  end

  defp signed(points, chart), do: Enum.map(points, &CardRelationings.point(&1, chart))
end
