defmodule PublicSituationMachineTurnZero.Architecture.AtRestRoundaboutGalleryTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{AtRestGalleryCourse, CardRelationings}

  setup_all do
    %{gallery: AtRestGalleryCourse.read(%{})}
  end

  test "centered partners differ from the finite seated and Table courses", %{gallery: gallery} do
    a = gallery.charts["A"].roundabout.courses
    b = gallery.charts["B"].roundabout.courses
    assert a["ROOMING/02"].opposite == "ROOMING/06"
    assert a["ROOMING/02"].flanks == ~w(ROOMING/05 ROOMING/07)
    assert a["ROOMING/02"].centered == 0

    [exit, _cup, _collar | cloth] = List.last(b["ROOMING/08"].courses).seated.cloth_depths
    assert_in_delta exit, 0.177450062, 1.0e-8
    assert Enum.all?(cloth, &(&1 < 0))
    assert b["ROOMING/02"].extended == CardRelationings.point(a["ROOMING/02"].extended, "B")

    [one, two] = a["ROOMING/02"].courses
    assert one.seated.visible == 5
    assert two.seated.visible == 0
    assert two.table.visible == 5
    assert a["ROOMING/03"].courses |> List.last() |> get_in([:seated, :visible]) == 2

    assert [%{stock: "cb:monitor", interval: [near, rear], faces: [entry, exit]}] =
             hd(two.seated.samples).cuts

    assert near < rear
    assert entry.distance < exit.distance
    assert Enum.all?(a["ROOMING/05"].courses, &(&1.seated.visible == 0))
    assert [%{stock: "cb:seat-back"}] = hd(hd(a["ROOMING/05"].courses).seated.samples).cuts
  end

  test "detached signed folds and transverse readings keep the original hinge", %{
    gallery: gallery
  } do
    m = gallery.charts["A"].roundabout.fold
    [lower, upper] = m.division
    [eight, residue] = m.eight_division
    assert_in_delta m.width, 2.40, 1.0e-9
    assert_in_delta lower, 1.17, 1.0e-9
    assert_in_delta upper, 1.23, 1.0e-9
    assert_in_delta m.two_gap, 0.09, 1.0e-9
    assert_in_delta m.adverse_depth, -0.132574507, 1.0e-9
    assert_in_delta eight, 1.73, 1.0e-9
    assert_in_delta residue, 0.67, 1.0e-9
    assert m.eight_transverse_depth < 0
    [four_depth, split_depth, five_depth] = m.eight_course_depths
    assert four_depth > 0
    assert_in_delta split_depth, 0, 1.0e-9
    assert five_depth < 0
    assert m.joined_wall == nil

    Enum.zip_with(m.original, m.returned, fn original, returned ->
      Enum.zip_with(original, returned, &assert_in_delta(&1, &2, 1.0e-9))
    end)
  end

  test "the Collar midpoint and all four reversals retain the finite Valve miss", %{
    gallery: gallery
  } do
    %{collar: a, stations: stations, letters: letters} = gallery.charts["A"].roundabout
    b = gallery.charts["B"].roundabout.collar
    assert a.arithmetic_midpoint == 1.275
    assert a.midpoint_residual == 0
    assert_in_delta a.exit_rise, 0.15, 1.0e-9
    assert_in_delta a.comparison["planeSeparation"], -0.490233987, 1.0e-9
    assert_in_delta a.comparison["finiteParallel"]["signedLateralExcess"], 1.343373037, 1.0e-9
    assert_in_delta a.comparison["finiteParallel"]["signedVerticalExcess"], -0.085, 1.0e-9
    assert_in_delta a.length_shortfall, 1.152552086, 1.0e-9
    assert b.comparison["standing"] == "parallel-miss"
    assert b.comparison["support"] == nil
    assert length(a.ordered) == 4
    assert a.inverse_residual < 1.0e-9
    assert Enum.map(stations, & &1.sample) == [48, 45, 42, 39, 36]
    assert Enum.map(stations, & &1.letter) == ~w(C9 I8 I8 L7 L7)
    assert Enum.all?(stations, &is_nil(&1.detent))
    assert length(letters) == 25
  end
end
