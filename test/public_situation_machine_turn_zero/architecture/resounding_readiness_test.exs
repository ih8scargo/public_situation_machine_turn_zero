defmodule PublicSituationMachineTurnZero.Architecture.ResoundingReadinessTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    ProjectioningLaw,
    ResoundingReadiness
  }

  test "the filed reference remains available before ordered cards exist" do
    reading = ResoundingReadiness.read(%{})
    assert reading.cloth.disposition == "filed source comparison"
    assert reading.cloth.receiving == nil
    assert reading.continuity == nil
    refute reading.twist.applied
  end

  test "AT REST reads the registered pivot, separate extents and four Cloth purchases" do
    reading = ResoundingReadiness.read(CardMotor.initial())

    assert reading.bar.middle == %{
             id: "inscription-letter-13",
             glyph: "U",
             index: 13,
             interval: [0.48, 0.52]
           }

    assert reading.bar.extents.bar_extents == 26
    assert reading.bar.extents.letter_extents == 25
    assert reading.bar.extents.ordered_signed_measure == nil
    assert reading.bar.opening.address == [18, 19]
    assert reading.bar.mounting == nil
    assert reading.cloth.disposition == "prepared comparison"
    assert length(reading.cloth.receiving["purchases"]) == 4
    assert reading.cloth.receiving["inverseResidual"] < 1.0e-9
    assert reading.cloth.fitted_support == nil
    assert_in_delta reading.cloth.seat_pan_margin, -0.15, 1.0e-9
    assert reading.continuity == nil
    assert reading.twist.degrees == 180
    assert reading.twist.receiving_axis == nil
    refute reading.twist.applied
    assert reading.twist.supported_cup == nil
    assert {:error, refusal} = ProjectioningLaw.horn_release(%{}, %{"already_rolled" => true})
    assert refusal =~ "duplicate roll"
  end
end
