defmodule PublicSituationMachineTurnZero.Architecture.AtRestGaugeStationingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{AtRestGaugeStationing, CardRelationings}

  @input %{
    registration: "accepted-hailing",
    screen: "retained-screen",
    term: "elected-material-term",
    road: "exact-road",
    selected_section: %{authored_extent: [3, 10]}
  }

  test "the two charts retain exact axial sources, the stock refusal and the separate finite Monitor section" do
    for chart <- ~w(A B) do
      read = AtRestGaugeStationing.read(chart, @input)
      axial = read.axial
      wall = axial.wall
      assert abs(wall.axial_gap - 1.46) < 1.0e-9
      assert abs(axial.above_pan - 1.30) < 1.0e-9
      assert abs(axial.partition_sum - wall.axial_gap) < 1.0e-9
      assert Enum.map(axial.landing.intervals, &Float.round(&1.extent, 2)) == [0.06, 0.04, 0.06]
      assert wall.inverse == Enum.reverse(wall.course)
      assert wall.axle_intersections == []
      assert [%{point: top}] = wall.straight_trial.occupied_hits
      assert top == List.last(wall.occupied.axis)

      assert abs(
               Enum.at(CardRelationings.native_point(wall.straight_trial.endpoint, chart), 1) -
                 0.90
             ) <
               1.0e-9

      assert wall.fixed_post != wall.occupied.axis
      assert abs(wall.bore.side_clearance - 0.04) < 1.0e-9
      assert wall.developed_same_source == nil
      assert read.footing_tongue.inverse_residual < 1.0e-9
      assert read.footing_tongue.fitted_support == nil
      assert abs(read.monitor_entry.signed_gap - 0.005) < 1.0e-9
      assert abs(read.monitor_entry.opaque_overlap - 0.020) < 1.0e-9
      assert read.monitor_entry.fitted_entry == nil
    end
  end

  test "the two recorded Stationings and independent Bellows slices retain their own extent and signed inverse" do
    a = AtRestGaugeStationing.read("A", @input)
    b = AtRestGaugeStationing.read("B", @input)
    assert a.reference == b.reference
    assert a.current.extent == [3, 10]

    assert a.reference !=
             AtRestGaugeStationing.read("A", %{@input | term: "other-authoring"}).reference

    for {native, signed} <- Enum.zip(a.stationings.stations, b.stationings.stations) do
      assert native.address == signed.address
      assert Enum.map(native.vertices, &CardRelationings.point(&1, "B")) == signed.vertices
      assert Enum.zip_with(signed.onward, signed.opposite_normal, &Kernel.+/2) == [0.0, 0.0, 0.0]
    end

    assert Enum.map(a.stationings.stations, & &1.address) == [
             "/route/ribbon/27",
             "/route/ribbon/28"
           ]

    assert Enum.map(a.bellows.slices, & &1.id) == ["snail:coil/27", "snail:coil/28"]
    assert a.mixing.addresses == ["/route/ribbon/15", "/route/ribbon/16", "/route/ribbon/17"]
    assert Enum.map(a.mixing.segment_extents, &Float.round(&1, 2)) == [0.27, 0.28]
    assert abs(a.mixing.developed - 0.55) < 1.0e-9
    assert a.mixing.installed_actuation == nil
    assert List.first(a.stationings.stations).center != List.first(a.bellows.slices).center
    assert a.stationings.reciprocal == Enum.reverse(a.stationings.forward)
    assert abs(a.stationings.extent - 1.218007167) < 1.0e-9
    assert abs(a.stationings.inclination + 5.434391838) < 1.0e-9

    assert abs(a.stationings.native_elevation_change - b.stationings.native_elevation_change) <
             1.0e-9

    for read <- [a, b] do
      control = read.stationings.finite_face_comparison
      assert control.forward.from == control.reciprocal.toward
      assert control.forward.toward == control.reciprocal.from
      refute control.forward.crosses_both
      refute control.reciprocal.crosses_both
      assert Enum.all?(read.stationings.control, &(&1.inverse_residual < 1.0e-9))
      assert read.stationings.station_binding.phase == :registered_reference
      assert read.stationings.station_binding.endpoints == read.stationings.forward
      assert read.stationings.station_binding.reciprocal == read.stationings.reciprocal
      refute read.stationings.station_binding.installed
      assert read.bellows.station_transform == nil
      assert read.station_arrival == nil
    end
  end
end
