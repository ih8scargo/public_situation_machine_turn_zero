defmodule PublicSituationMachineTurnZero.Architecture.ApplianceShellTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    ApplianceShell,
    AtRestScene,
    CageCensus,
    CardRelationings,
    SeatEqualization,
    TraversalingPurchase
  }

  test "the four Regardings share the complete native census and carry separate geometry" do
    shell = ApplianceShell.read(AtRestScene.read())

    assert Map.keys(shell.cards) |> Enum.sort() == ~w(0 1 3 6)
    assert shell.addresses == 512
    assert Enum.map(shell.cells, & &1["id"]) == CageCensus.address_ids()
    assert map_size(shell.phases) == 1344 + 384
    assert shell.theatre.cutaway.pitch == 45
    assert shell.crossing["seam"] == shell.apron.passage
    assert length(shell.land["ringsA"]) == 2
    assert shell.land["diameter"] == 6
    refute shell.land["bounds"] == shell.theatre.bounds
    assert shell.cards["1"].primary == ~w(seat seated-human)
    assert "table" in shell.cards["1"].secondary
    assert "reciprocal-five" in shell.cards["6"].secondary
    assert shell.things["reciprocal-five"].registration.direct_miss.through == false
    assert shell.reciprocal.from == shell.perch.origin
    assert shell.reciprocal.away != shell.reciprocal.toward
    assert shell.reciprocal.residual < 1.0e-12
    assert shell.line.extent == 2 * shell.line.radius
  end

  test "read-only reciprocal localities retain the native addresses and independent rays" do
    shell = ApplianceShell.read(AtRestScene.read())
    source = shell.wedging_needle
    %{center: center, finite: finite, two: two} = source.localities

    assert shell.cards["6"].title == "Standinging Landinging"
    assert center.point.a == shell.perch.origin
    assert center.eye.closed_ninth.inside
    refute center.eye.monitor.inside
    assert finite.source == two.source
    assert finite.address == [-0.5, -0.5]
    assert two.address == [-1, -1, 0]
    assert_in_delta source.distances.finite, 0.180277564, 1.0e-9
    assert_in_delta source.distances.full_two, :math.sqrt(2), 1.0e-12

    for locality <- [center, finite, two, source.pocket_center] do
      assert locality.point.b == CardRelationings.point(locality.point.a, "B")
      assert_in_delta locality.eye.monitor.parameter + locality.eye.reverse.parameter, 1, 1.0e-12
      refute match?(%{inside: true}, locality.light.monitor)
    end

    assert_in_delta source.pocket_center.eye.monitor.parameter, 2.1055808005, 1.0e-9
    assert_in_delta two.eye.monitor.parameter, 11.3701363228, 1.0e-9
    assert source.pocket_center.light.monitor.parameter == 0.0
    assert source.wedging.seam == [[1, 2.4, -1], [5, 2.4, -1]]
    for [_, y, _] <- source.wedging.waist_seam, do: assert_in_delta(y, 1.1, 1.0e-12)
    assert_in_delta source.wedging.lip_discrepancy, 0.733052389, 1.0e-9
    assert is_nil(source.wedging.actual_pinning)
  end

  test "the Seat PRETEND course retains shaft, tie, refused stock and ordered continuation" do
    %{needle: needle} = ApplianceShell.read(AtRestScene.read()).wedging_needle
    assert needle.shaft == TraversalingPurchase.medium()["needle"]
    assert needle.root.a == [3, 0, -3]
    assert needle.seat.a == [3, 1, -3]
    assert hd(needle.tie) == needle.root.a
    assert List.last(needle.tie) == hd(needle.route)
    assert needle.addresses == Enum.map(15..17, &"/route/ribbon/#{&1}")
    assert needle.pan == SeatEqualization.read(%{})["airCourse"]["seatPan"]
    assert needle.blocked == [[3.18, 1.04, -3.02], [3.18, 1.1, -3.02]]
    assert List.last(needle.route) == hd(needle.blocked)
    assert hd(needle.continuation) == List.last(needle.blocked)
    refute needle.station["occupiedPassageAvailable"]
    assert_in_delta needle.station["margin"], -0.15, 1.0e-12
  end
end
