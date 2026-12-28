defmodule PublicSituationMachineTurnZero.Architecture.AtRestSeatContactTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestGroundwardReciprocal,
    AtRestStandingGeometry
  }

  test "signed contacts preserve neutral finite areas and adverse pitch without a load or mount" do
    a = AtRestStandingGeometry.read("A", nil).seat_contact
    b = AtRestStandingGeometry.read("B", nil).seat_contact

    for side <- ~w(L R) do
      assert_in_delta a.patches[side].finite_contact_area, 0.0144, 1.0e-12
      assert_in_delta b.patches[side].finite_contact_area, 0.0144, 1.0e-12
      assert Enum.all?(b.patches[side].corner_pan_reads, & &1.inside)
      assert a.patches[side].supported_occurrence == nil

      for {original, returned} <-
            Enum.zip(a.patches[side].corners, b.patches[side].native_inverse) do
        assert_close(original, returned)
      end
    end

    assert_in_delta a.dimensions.center_spacing, 0.35, 1.0e-12
    assert_in_delta a.dimensions.inner_gap, 0.23, 1.0e-12
    assert_in_delta a.dimensions.outer_span, 0.47, 1.0e-12
    assert_close(a.dimensions.pan_lateral_margins, [0.115, 0.115])
    assert a.contact_pressure == nil
    assert a.load == nil
    assert b.independently_filed_b == nil

    assert Enum.sort(Enum.map(b.pitch, & &1.patches["L"].classification)) ==
             [:below_plane, :coplanar, :separated]

    [negative, neutral, positive] = b.pitch
    assert negative.yt_minus_xt > 0
    assert neutral.yt_minus_xt == 0
    assert positive.yt_minus_xt < 0

    for pose <- b.pitch ++ b.yaw, {side, view} <- pose.patches do
      for {original, returned} <- Enum.zip(a.patches[side].corners, view.native_inverse) do
        assert_close(original, returned)
      end
    end
  end

  test "prepared U13 and archived trials preserve their independent datum and missing joints" do
    b = AtRestStandingGeometry.read("B", nil).seat_contact
    assert b.prepared.stable_id == "inscription-letter-13"
    assert b.prepared.display == 14
    assert b.prepared.maximum.degrees == 720
    assert_in_delta b.prepared.maximum.elevation, 2, 1.0e-12
    assert b.prepared.fifth_point == nil
    assert b.prepared.highest_installed == nil
    assert b.prepared.fitted_tenth == nil
    assert b.wm.mounted_axis == nil
    assert Enum.map(b.prepared.prepared_heights, & &1.degrees) == [0, 360, 720]
    assert_close(Enum.map(b.prepared.prepared_heights, & &1.elevation), [0, 1, 2])
    assert Enum.all?(b.prepared.lower_corner_trials, fn {_, trial} -> length(trial) == 4 end)
    assert length(b.segments) == 15
    assert Enum.all?(b.segments, &(&1.length > 0 and &1.radius > 0))

    assert_close(
      Enum.map(Enum.filter(b.segments, &String.ends_with?(&1.id, "thigh")), & &1.length),
      [0.52, 0.52]
    )

    assert_close(b.thighs.trial, [0.541299916, 0.501840276])
    assert_in_delta b.hands["grip to held Needle"].margin, 0.012101585, 1.0e-9
    assert b.hands["grip to held Needle"].contact == nil
    assert Enum.all?(b.head, &(map_size(&1.references) == 7))
  end

  test "opposite Eye-height trial enters four finite Doors while /05 still lacks a receiver" do
    plan = AtRestGroundwardReciprocal.survey([3, 1.63, -3])
    trials = Enum.map(plan.doors, &AtRestGroundwardReciprocal.door_height_trial(plan, &1.door))

    expected = [
      -0.259684,
      0.292519,
      0.122880,
      -0.187553,
      0.338959,
      -0.284101,
      -0.620923,
      0.146613
    ]

    for {trial, margin} <- Enum.zip(trials, expected), {_chart, read} <- trial.charts do
      assert_in_delta read.jamb_margin, margin, 1.0e-6
      assert read.residual < 1.0e-12
      assert trial.independent_receiver == nil
    end

    assert Enum.map(Enum.filter(trials, & &1.finite_entry), & &1.door) ==
             ~w(ROOMING/02 ROOMING/03 ROOMING/05 ROOMING/08)

    assert hd(trials).opening == "rooming:pretend/01/pocketing/01"
    assert Enum.at(trials, 4).opening == nil

    scissors =
      plan
      |> AtRestGroundwardReciprocal.roomings()
      |> Map.fetch!(:adjustments)
      |> AtRestGroundwardReciprocal.scissoring()

    assert_in_delta scissors.tangent, 16 / 59, 1.0e-12
    assert_in_delta scissors.zero_at, 1.54875, 1.0e-12
    assert scissors.actual_pointing_issuer == nil
  end

  defp assert_close(actual, expected) do
    assert length(actual) == length(expected)
    for {a, b} <- Enum.zip(actual, expected), do: assert_in_delta(a, b, 1.0e-9)
  end
end
