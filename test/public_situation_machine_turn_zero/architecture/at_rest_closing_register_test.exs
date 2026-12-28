defmodule PublicSituationMachineTurnZero.Architecture.AtRestClosingRegisterTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRoomingSurvey,
    AtRestStandingGeometry,
    CardRelationings,
    CardThreshold,
    ResponsiveApproach
  }

  test "the native Post, candidate shared face and ceiling line retain their separate inverse" do
    a = AtRestStandingGeometry.read("A", nil).closing_register
    b = AtRestStandingGeometry.read("B", nil).closing_register

    assert a.floor.common_floor_center == [3, 0, 0]
    assert a.floor.length == 12
    assert Enum.map(a.floor.threes, &Enum.at(&1, 2)) == [-6, -3, 0, 3, 6]

    assert Enum.map(a.floor.one_and_a_halves, &Enum.at(&1, 2)) == [
             -6,
             -4.5,
             -3,
             -1.5,
             0,
             1.5,
             3,
             4.5,
             6
           ]

    assert a.post.forward == [[3, 0, -3], [3, 6, -3]]
    assert a.post.over_across_mate == nil
    assert a.post.bottom_post_comparison.ordered_physical_edges == nil
    assert a.post.folder_world_point == nil
    assert length(a.floor.candidate_edges) == 4
    assert Enum.all?(a.floor.candidate_edges, &(&1.supported_post == nil))
    assert a.ceiling.proposed_fifth_point == [3, 1.75, 0]
    assert_close(b.ceiling.proposed_fifth_point, [6, 5.02, -1.35])
    assert_close(b.ceiling.native_inverse, a.ceiling.proposed_fifth_point)
    assert b.ceiling.actual_returning_light == nil
    assert b.ceiling.actual_receiver == nil
    assert_in_delta a.ceiling.slope_from_native_z, 0.04, 1.0e-12
    assert_in_delta a.ceiling.near_monitor_reference.signed_elevation_shortfall, 0.04, 1.0e-12

    for read <- [a, b] do
      [rear, front] = read.ceiling.glass
      refute rear.cut.inside
      refute front.cut.inside
      assert_in_delta rear.shortfall, 0.041360, 1.0e-12
      assert_in_delta front.shortfall, 0.041000, 1.0e-12
      assert rear.original_reference_residual < 1.0e-12
      assert front.original_reference_residual < 1.0e-12
    end

    assert a.measures.owner_bound_correspondence == nil
  end

  test "the eight supported readings undo local displacement before parent rotation" do
    rows =
      Enum.map(ResponsiveApproach.source()["doors"], fn %{"id" => door} ->
        door |> CardThreshold.gallery_rotation() |> AtRestRoomingSurvey.read()
      end)

    for row <- rows do
      assert row.charts["A"].inverse_residual < 1.0e-12
      assert row.charts["B"].inverse_residual < 1.0e-12

      assert_in_delta row.charts["A"].wrong_order_residual,
                      row.charts["B"].wrong_order_residual,
                      1.0e-12

      assert_close(
        CardRelationings.native_point(row.charts["B"].wrong_order_inverse, "B"),
        row.charts["A"].wrong_order_inverse
      )
    end

    one = Enum.find(rows, &(&1.door == "ROOMING/01"))
    five = Enum.find(rows, &(&1.door == "ROOMING/05"))
    assert one.opening.receiver == "rooming:pretend/01/pocketing/01"
    assert five.opening == nil
    assert five.door_height_trial.finite_entry
    assert five.charts["A"].wrong_order_residual > 0
  end

  defp assert_close(actual, expected) do
    assert length(actual) == length(expected)
    for {a, b} <- Enum.zip(actual, expected), do: assert_in_delta(a, b, 1.0e-12)
  end
end
