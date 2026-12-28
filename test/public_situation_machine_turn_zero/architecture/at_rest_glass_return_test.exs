defmodule PublicSituationMachineTurnZero.Architecture.AtRestGlassReturnTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestGlassReturn,
    AtRestRoomingSequence,
    CardRelationings
  }

  test "a held Eye Bar misses the raised Glass stock and keeps the forward finite Monitor comparison" do
    a = AtRestGlassReturn.read("A")
    b = AtRestGlassReturn.read("B")
    [fixed, center, off_center, outside] = a.courses

    assert a.appointment == "The Groundward PITTONING File stands FROM HERE."
    assert a.eye_bar.length == 1.3
    assert fixed.first.face == "front Monitor"
    assert fixed.monitor.inside
    assert center.first.face == "NEAR Glass"
    assert off_center.first.face == "NEAR Glass"
    assert outside.monitor == nil
    assert fixed.result.angular_difference > 0
    assert_in_delta fixed.result.mirror_inverse_residual, 0, 1.0e-12
    assert fixed.result.actual_returning_light == nil
    assert List.last(fixed.result.appointed.receivers).obstruction.id == "cb:seat"
    assert a.crisp["E"].emerging_line.id == a.crisp["E"].occurrence["id"]
    assert a.wedges.actual_finger == nil
    assert_in_delta a.wedges.chord, :math.sqrt(0.5), 1.0e-12
    assert hd(b.courses).monitor.point == CardRelationings.point(fixed.monitor.point, "B")
  end

  test "the signed plan retains eight distinct native bearings and the sixteen ordered cells" do
    a = AtRestGlassReturn.plan("A")
    b = AtRestGlassReturn.plan("B")

    assert length(a.cameras) == 8
    assert length(Enum.uniq_by(a.cameras, & &1.bearing)) == 8
    assert Enum.map(a.squares, & &1.number) == Enum.to_list(1..16)
    assert a.horse.mounted == nil
    assert a.horse.reaches_finite_face == false
    assert_in_delta a.inverse_residual, 0, 1.0e-12

    assert Enum.zip(a.cameras, b.cameras)
           |> Enum.all?(fn {one, two} ->
             CardRelationings.point(one.target, "B") == two.target &&
               one.corner.clearance == two.corner.clearance && two.inverse_residual < 1.0e-10
           end)
  end

  test "ALCOVE appointment and actual join have distinct readback" do
    alcove = Enum.find(AtRestRoomingSequence.source_joins().rows, &(&1.id == "ALCOVE"))
    assert alcove.disposition == :appointed_support_held
    assert alcove.registered == false
    assert alcove.raw_value == nil
  end
end
