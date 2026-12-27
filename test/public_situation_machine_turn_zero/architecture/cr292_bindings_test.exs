defmodule PublicSituationMachineTurnZero.Architecture.CR292BindingsTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestAxleRegarding,
    AtRestCenterThrough,
    AtRestObservationaryNetting,
    AtRestScene,
    AtRestTableGauge,
    CardRelationings,
    ClaspedSections,
    ProjectioningManifold,
    SeventhPivot,
    ThereHereRegard
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [dot: 2, norm: 1, scale: 2, sub: 2]

  test "the filed inclined Square and the ordered SIXTH and SEVENTH return in both charts" do
    crossing = Enum.find(AtRestScene.read().things, &(&1.id == "projectioning-crossing"))

    for chart <- ~w(A B) do
      square = ProjectioningManifold.crossing_regard(crossing, chart).common_square_binding
      assert square.center == CardRelationings.point([3, 1.75, -2.0875], chart)
      assert Enum.all?(square.boundary, fn [a, b] -> abs(norm(sub(a, b)) - 4) < 1.0e-9 end)
      assert Enum.all?(square.diagonals, &(abs(&1 - 4 * :math.sqrt(2)) < 1.0e-9))
      assert square.inverse_residual < 1.0e-9
      assert {:ok, _} = Jason.encode(square)
      refute square.installed_crossing

      seam = SeventhPivot.seam_reference(chart)
      joint = seam.common_point
      assert joint.id == "cb:yt-pipe/station/24"
      assert joint.azimuth == 270
      assert joint == List.last(seam.sixth.stations)
      assert joint == hd(seam.seventh.stations)
      assert joint == hd(seam.sixth.inverse)
      assert joint == List.last(seam.seventh.inverse)
      assert abs(dot(seam.native_up, seam.purchase.comparison_direction)) < 1.0e-9
      refute seam.mounted_common_point
    end
  end

  test "the ONE projection fixes the filed FOOT origin, reverses the bearing and holds installed scale" do
    for chart <- ~w(A B) do
      up = ClaspedSections.vector([0, 1, 0], chart)
      read = AtRestCenterThrough.maximum_offset(chart, up)
      [zero, intermediate, diagonal] = read.comparison
      assert read.pivot.office == "XT ZERO"
      assert read.pivot.axle == "YT"
      assert read.appointment.maximum == "ONE"
      xt = AtRestAxleRegarding.foot_restinging(chart).xt_to_xt
      assert read.pivot.fixed_xt_zero.point == hd(xt.path)
      assert read.pivot.fixed_xt_zero.path == xt.path
      assert read.pivot.fixed_xt_zero.return == xt.return
      assert read.pivot.fixed_xt_zero.source == xt.source
      refute read.pivot.point
      refute read.installed_metric
      refute read.limiting_reference.parameter
      assert zero.direction == up
      assert intermediate.remainder > zero.remainder
      assert diagonal.remainder > intermediate.remainder
      assert_in_delta diagonal.up, diagonal.out, 1.0e-9
      assert_in_delta read.conditional.extent, 0.3221825406947978, 1.0e-12
      assert_in_delta read.conditional.components_at_45 + read.conditional.extent, 1.1, 1.0e-12
      assert read.foot.return == Enum.reverse(read.foot.unit_comparison)
      assert norm(sub(diagonal.direction, read.foot.direction)) < 1.0e-9
      assert diagonal.reciprocal.direction == scale(diagonal.direction, -1)
      assert norm(sub(read.foot.native_return |> hd(), [3, 3.3, -1])) < 1.0e-9
    end
  end

  test "a realized same-source tick gets a reciprocal finite comparison and leaves arrival held" do
    scope = %{
      source: %{holding: "fixture", turn: 1, authored_revision: "term", road_revision: "road"},
      drive: %{distance: 0, reverse: false},
      course: %{length: 2},
      first_stop: 2,
      road_pose: %{origin: [8, 0, 8], tangent: [1, 0, 0]},
      road_segment: [[8, 0, 8], [10, 0, 8]],
      gauge_pose: %{seat_back: AtRestTableGauge.gauge().stock}
    }

    distance = 0.9 * :math.pow(1 / 120, 2) / 2
    drive = %{"distance" => distance, "velocity" => 0.9 / 120, "reverse" => false}
    assert AtRestTableGauge.treadmill_tick(scope, %{drive | "distance" => 0}) == nil
    tick = AtRestTableGauge.treadmill_tick(scope, drive)
    binding = tick.station_binding
    assert binding.source == scope.source
    assert binding.phase == :realized_tick
    assert binding.forward.from == binding.inverse.toward
    assert binding.forward.toward == binding.inverse.from
    assert_in_delta binding.charts["A"].distance, binding.charts["B"].distance, 1.0e-9
    refute binding.finite_crossing
    refute tick.station_arrival
  end

  test "the native E keeps authored identity and a locative receipt separate from mounting" do
    receipt = %{
      "phase" => "locative PRETEND",
      "identity" => %{"file" => "fixture", "term" => "E-term", "turn" => 0},
      "reference" => "existing-elected-detent",
      "authored_e" => %{"mark" => "E", "address" => 1, "identity" => "E-source"}
    }

    for chart <- ~w(A B) do
      e = ThereHereRegard.detent_reference(chart)
      assert e.mark == "E"
      assert e.inverse == Enum.reverse(e.forward)
      assert_in_delta e.appointed_seam_reference.developed, 2 - :math.sqrt(2), 1.0e-12

      registered = AtRestObservationaryNetting.locative_detent(receipt, chart)
      assert registered.receipt == "existing-elected-detent"
      assert registered.authored_e["identity"] == "E-source"
      assert registered.source["turn"] == 0
      refute registered.mounted_receiver

      assert AtRestObservationaryNetting.locative_detent(%{receipt | "phase" => "preview"}, chart) ==
               nil
    end
  end
end
