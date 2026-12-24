defmodule PublicSituationMachineTurnZero.Architecture.AtRestNinthResolutionTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{AtRestNinthResolution, ClaspedSections}

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [scale: 2, unit: 1]

  test "signed 45 degree comparison follows the ordered frame in both charts" do
    for chart <- ~w(A B) do
      up = ClaspedSections.vector([0, 1, 0], chart)
      axis = ClaspedSections.vector([0, 0, 1], chart)
      course = ClaspedSections.vector(unit([-1, 1, 0]), chart)
      wrong_quadrant = ClaspedSections.vector(unit([1, 1, 0]), chart)

      assert_in_delta AtRestNinthResolution.angular_comparison(up, course, axis).signed_degrees,
                      45,
                      1.0e-9

      assert_in_delta AtRestNinthResolution.angular_comparison(up, wrong_quadrant, axis).signed_degrees,
                      -45,
                      1.0e-9

      reverse = AtRestNinthResolution.angular_comparison(scale(up, -1), scale(course, -1), axis)
      assert_in_delta reverse.signed_degrees, 45, 1.0e-9
    end
  end

  test "projected 45 degrees does not imply a full 45 degree course" do
    angle = AtRestNinthResolution.angular_comparison([0, 1, 0], unit([-1, 1, 1]), [0, 0, 1])
    assert_in_delta angle.signed_degrees, 45, 1.0e-9
    assert angle.full_degrees > 45
    assert angle.axial_component > 0

    assert %{signed_degrees: nil, full_degrees: 90.0} =
             AtRestNinthResolution.angular_comparison([0, 1, 0], [0, 0, 1], [0, 0, 1])
  end
end
