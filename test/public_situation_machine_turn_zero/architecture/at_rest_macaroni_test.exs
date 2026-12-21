defmodule PublicSituationMachineTurnZero.Architecture.AtRestMacaroniTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRecursive,
    AtRestScene,
    CardMotor,
    CardRelationings,
    ClaspedSections
  }

  test "the filed Bellows sections transport in order without moving the distinct Seat and civic tube" do
    read = atlas().macaroni
    a = read.charts["A"]
    b = read.charts["B"]

    assert a.seat == [3, 1, -3]
    assert a.axle == [[3.0, 0, -3.0], [3.0, 0.94, -3.0]]
    assert_in_delta read.axle_post_miss, 0.175, 1.0e-12
    assert_in_delta read.emergence_gap, 0.045, 1.0e-12
    assert_in_delta read.glass_gap, 0.01, 1.0e-12
    assert_in_delta read.separate_course_gap, 0.968877445308, 1.0e-12
    assert_in_delta read.civic["developed"], 26.827700172403553, 1.0e-12
    assert_in_delta read.bend.measured_radius, 0.90, 1.0e-12
    assert_in_delta read.bend.curvature, 1 / 0.9, 1.0e-12
    assert_in_delta read.bend.analytic_developed, 0.565486677646, 1.0e-12
    assert_in_delta read.bend.polyline_developed, 0.564453701645, 1.0e-12
    assert_in_delta read.bend.chord, 0.556230589875, 1.0e-12
    assert_in_delta read.bend.inner_radius, 0.59, 1.0e-12
    assert Enum.map(a.frames, & &1.angle) == [0, 12, 24, 36]

    for {fa, fb} <- Enum.zip(a.frames, b.frames) do
      assert_in_delta fa.determinant, 1.0, 1.0e-12
      assert_in_delta fa.roll, 0, 1.0e-12
      assert fa.inverse_residual < 1.0e-12
      assert fa.radius_residual < 1.0e-12
      assert fa.source_corner_residual < 1.0e-12
      assert fb.inverse_residual < 1.0e-12
      assert fb.basis == Enum.map(fa.basis, &ClaspedSections.vector(&1, "B"))
      assert fb.corners == Enum.map(fa.corners, &CardRelationings.point(&1, "B"))
    end

    assert a.bellows_return == Enum.reverse(a.bellows)
    assert a.candidate_return == Enum.reverse(a.candidate)
    assert b.bellows_return == Enum.map(a.bellows_return, &CardRelationings.point(&1, "B"))
    assert b.candidate_return == Enum.map(a.candidate_return, &CardRelationings.point(&1, "B"))
    assert is_nil(read.mounting)
  end

  test "the distinct rays, Glass cuts, hinge and Digiting comparisons retain their finite limits" do
    read = atlas().macaroni
    a = read.charts["A"]
    b = read.charts["B"]

    assert is_nil(read.election)
    assert is_nil(a.target)
    assert %{state: "finite face", signed: -1.0, parameter: 2.0} = a.eye.hit
    assert a.light.hit.state == "rim or outside"
    assert a.reciprocal_monitor.state == "rim or outside"
    assert a.reciprocal_monitor.signed > 0
    assert_in_delta a.light.hit.signed, -0.9080294011088863, 1.0e-12
    assert_in_delta a.eye_to_light, 2.0, 1.0e-12
    assert_in_delta a.eye_to_reciprocal, 0.77, 1.0e-12
    assert b.eye.hit.point == CardRelationings.point(a.eye.hit.point, "B")
    assert b.eye.hit.uv == a.eye.hit.uv
    assert_in_delta b.light.hit.signed, a.light.hit.signed, 1.0e-12
    assert length(a.sampled_glass_cuts) == 10
    assert length(b.sampled_glass_cuts) == 10
    assert length(a.sampled_monitor_cuts) == 10
    assert length(b.sampled_monitor_cuts) == 10
    assert a.w == [3, 2.4, -1]
    assert_in_delta Enum.at(a.four_c, 1), 0.4, 1.0e-12
    assert Enum.map(a.sampled_glass_cuts, & &1.trace) == [0, 0, 1, 1, 2, 2, 3, 3, 4, 4]
    assert Enum.all?(a.sampled_glass_cuts, &(&1.segment == 0))

    assert is_nil(a.hinge.supported_next)
    assert a.hinge.planes.inclined.return == Enum.reverse(a.hinge.planes.inclined.points)
    assert Enum.sum(Enum.map(a.digiting.hands, & &1.candidate_digits)) == 10
    assert_in_delta a.digiting.anchor_separation, 0.35, 1.0e-12

    for hand <- a.digiting.hands do
      assert_in_delta hand.slate_normal_distance, 1.483, 1.0e-12
      assert_in_delta hand.pointer_shortfall, 0.983, 1.0e-12
      assert is_nil(hand.contact)
    end

    assert is_nil(a.digiting.mapping)
    assert is_nil(a.digiting.holding)
  end

  defp atlas do
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    AtRestRecursive.atlas(sources, CardMotor.initial())
  end
end
