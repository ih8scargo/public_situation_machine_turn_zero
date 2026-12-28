defmodule PublicSituationMachineTurnZero.Architecture.AtRestStandingGeometryTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestStandingGeometry,
    CardRelationings
  }

  test "shared body and stock keep signed points, inverse and ordered normals" do
    a = AtRestStandingGeometry.read("A", nil)
    b = AtRestStandingGeometry.read("B", nil)
    assert a.body.representation == :native_a
    assert b.body.representation == :signed_shared_geometry
    assert b.body.independently_filed_b == nil

    assert %{
             segments: 15,
             endpoint_instances: 30,
             unique_exact_coordinates: 20,
             historical_twenty_nine_association: nil
           } = a.body.inventory

    assert Enum.map(b.body.hip_pitch, & &1.pitch) == [-45, 0, 45]
    assert b.body.hip_pitch |> hd() |> Map.fetch!(:axis) == [1, 0, 0]
    assert Enum.map(b.body.yaw, & &1["degrees"]) == [-45, 0, 45]

    for {native, signed} <- Enum.zip(a.body.points, b.body.points) do
      assert native.id == signed.id
      assert signed.signed == CardRelationings.point(native.native, "B")
      assert signed.inverse_residual < 1.0e-12
    end

    assert hd(a.native_stock.seat_back.faces).basis.normal == [0, 0, 1]
    [nx, ny, nz] = hd(b.native_stock.seat_back.faces).basis.normal
    assert_in_delta nx, 0, 1.0e-12
    assert_in_delta ny, 1, 1.0e-12
    assert_in_delta nz, 0, 1.0e-12
    assert a.five.finished == [6, 3.02, -2]
    assert b.five.finished == CardRelationings.point(a.five.finished, "B")
    assert a.five.bore == 0.32
  end

  test "a finite Glass cut and adverse ray do not qualify the mounted TWO–FIVE–TENTH" do
    for chart <- ["A", "B"] do
      read = AtRestStandingGeometry.read(chart, nil)
      far = Enum.find(read.two.faces, &(&1.name == "Far Glass"))
      assert far.aimed.on_segment
      refute far.horizontal.inside
      assert_in_delta far.aimed.parameter + far.reverse.parameter, 1, 1.0e-12
      assert read.two.inverse == Enum.reverse(read.two.forward)
      assert read.two.mounted == nil
      assert read.five.mounted == nil
      assert read.tenth.fitted_corners == nil
    end
  end
end
