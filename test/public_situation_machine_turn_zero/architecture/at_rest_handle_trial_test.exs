defmodule PublicSituationMachineTurnZero.Architecture.AtRestHandleTrialTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestAxleRegarding,
    AtRestGalleryHandle,
    AtRestNeedlePurchases,
    CardRelationings
  }

  test "the +90 and -90 axial sweep preserve G and the ordered original frame in both charts" do
    a = AtRestGalleryHandle.axial_sweep(AtRestAxleRegarding.foot_restinging("A"), "A", 90)
    assert a.center == [3, 1.75, -2.0875]
    assert_in_delta hd(a.current_center), 3.9125, 1.0e-9
    assert_in_delta a.transverse_radius, 0.9125, 1.0e-9
    assert a.origin == [3, 0, -3]
    assert a.six == [[3, 2.4, -3], [3, 8.4, -3]]

    stock = AtRestAxleRegarding.foot_restinging("B")

    for angle <- [-90, -45, 0, 30, 45, 90] do
      b = AtRestGalleryHandle.axial_sweep(stock, "B", angle)

      signed_a =
        AtRestGalleryHandle.axial_sweep(AtRestAxleRegarding.foot_restinging("A"), "A", angle)

      assert [x_axis, y_axis, signed_up] = b.axis
      assert_in_delta x_axis, 0, 1.0e-9
      assert_in_delta y_axis, 0, 1.0e-9
      assert_in_delta signed_up, -1.0, 1.0e-9
      assert b.origin == CardRelationings.point(a.origin, "B")
      assert b.inverse_degrees == -angle
      assert b.return == b.before
      assert b.inverse_residual < 1.0e-9

      for {recovered, original} <- Enum.zip(b.after, signed_a.after),
          {x, y} <- Enum.zip(recovered, CardRelationings.point(original, "B")) do
        assert_in_delta x, y, 1.0e-9
      end

      assert b.material_effect == :none
      assert b.mounted_coupling == nil
    end

    assert is_nil(AtRestGalleryHandle.axial_sweep(stock, "B", 91))
  end

  test "the prepared 60 degree section retains the first hit when the second misses in each chart" do
    for chart <- ~w(A B) do
      section = AtRestNeedlePurchases.prepared_section(chart)
      assert %{contacts: [%{face: "one"}, %{face: "two"}], travel: travel} = section.positive.pair
      assert_in_delta travel, 0.04, 1.0e-9
      assert section.positive.pair.return_order == ["two", "one"]
      assert Enum.map(section.positive.reverse_pair.contacts, & &1.face) == ["two", "one"]
      assert_in_delta section.adverse.second_plane_lateral, 0.514641016151, 1.0e-9
      assert [first, second] = section.adverse.cuts
      assert first.forward.inside and first.reverse.inside
      refute second.forward.inside or second.reverse.inside
      assert_in_delta first.forward.parameter + first.reverse.parameter, 1, 1.0e-9
      assert section.adverse.pair == nil and section.adverse.reverse_pair == nil
      assert section.mounted_receiver == nil
    end
  end
end
