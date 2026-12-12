defmodule PublicSituationMachineTurnZero.Architecture.OperativeAtRestTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.OperativeAtRest

  test "AT REST preserves readiness without assigning a physical Seat or File engagement" do
    a = OperativeAtRest.seated_groundward(%{}, "rest", "A")
    b = OperativeAtRest.seated_groundward(%{}, "rest", "B")
    assert a.posture == "AT REST"
    assert a.originating == "XT TO XT"
    assert a.taking_the_seat == "XT TOWARD YT FROM HERE"
    assert a.needle == "YT TOWARD YT FROM HERE"
    refute a.seat.taken
    assert a.seat.downward_engagement == nil
    assert a.mixing.mounted_clearance == nil
    assert a.mixing.authorization == "Grounding.ordinary_resources/6"
    assert a.computers.real_real == "THIS ONE REAL REAL TERRESTRIAL COMPUTER FROM HERE"
    Enum.zip_with(b.mixing.axle.inverse, a.mixing.axle.a, &assert_in_delta(&1, &2, 1.0e-12))
  end

  test "signed native Bar and Needle preserve the separate Letter, Snail and PITON offices" do
    stock = OperativeAtRest.prepare("fixture")
    a = OperativeAtRest.basis(stock, "transverse-bar", "A")
    b = OperativeAtRest.basis(stock, "transverse-bar", "B")
    assert a.source == stock.sources["transverse-bar"].source
    assert a.geometry == stock.scene.geometry_revision
    assert a.letter.interval == [0.68, 0.72]
    assert a.letter.frame != a.coil.frame
    assert a.coil.samples == 145
    assert_in_delta a.coil.developed_extent, 8.150282364, 1.0e-9
    assert b.cell.id == "EIGHT/0/0/0"
    assert a.on_on.extent == b.on_on.extent
    assert a.gimbalizing.sacral.a == b.gimbalizing.sacral.a
    assert a.piton.mount == nil
    assert b.needle.mounted_transfer == nil

    for office <- [:from, :through, :toward] do
      Enum.zip_with(a.on_on[office].a, b.on_on[office].inverse, &assert_in_delta(&1, &2, 1.0e-12))
    end
  end
end
