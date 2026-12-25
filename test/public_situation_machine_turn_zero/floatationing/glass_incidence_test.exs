defmodule PublicSituationMachineTurnZero.Floatationing.GlassIncidenceTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.CardRelationings
  alias PublicSituationMachineTurnZero.Floatationing.GlassIncidence

  test "retained forward Light and separately aimed Ray meet the same finite Glass comparison" do
    reading = GlassIncidence.read()
    assert reading.face == "cb:glass/face/0"
    assert reading.projectioning.cut.inside and reading.aimed_i.cut.inside
    assert_in_delta reading.projectioning.cut.parameter, 0.9780645161290322, 1.0e-9
    assert_in_delta reading.aimed_i.cut.parameter, 1.0, 1.0e-9
    assert reading.filed_residual < 1.0e-9 and reading.trial_residual < 1.0e-9
    assert reading.parallel_miss
    assert reading.stop["id"] == "cb:monitor/face/0"
    assert reading.stop["t"] > reading.projectioning.cut.parameter
    refute reading.receives

    assert reading.inscriptions.eye_bar == "THIS ONE EYE BAR FOR REGARDING"
    assert reading.eye_bar.id == "transverse-bar"
    assert length(reading.eye_bar.endpoints) == 2
    refute reading.eye_bar.mounted
    refute reading.filed_eye.finite_glass_hit
    refute reading.filed_eye.meeting

    for chart <- ["A", "B"], arm <- [:aimed_i, :projectioning] do
      signed = reading.charts[chart][arm]
      native = CardRelationings.native_point(signed.cut, chart)
      assert Enum.zip_with(native, reading[arm].cut.point, &abs(&1 - &2)) |> Enum.max() < 1.0e-9
      assert signed.reverse == Enum.map(signed.direction, &(-&1))
    end
  end
end
