defmodule PublicSituationMachineTurnZero.Architecture.AtRestCenteredPurchaseTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestDrawbridge,
    CardMotor,
    CardRelationings,
    CardThreshold
  }

  setup_all do
    {:ok, cards} =
      CardMotor.command(CardMotor.initial(), :ft, "inaugural_seat", %{"holding" => "own"})

    touch = get_in(cards, ~w(inaugural_coming_aboard firstTouch))

    params = %{
      "holding" => "own",
      "occasion" => touch["occasion"],
      "chart" => "A",
      "station" => 28,
      "operation" => "preview",
      "elevation" => 1.23,
      "direction" => "across",
      "passage" => true,
      "passage_side" => "across"
    }

    %{cards: cards, gallery: CardThreshold.gallery_rotation("ROOMING/02"), params: params}
  end

  test "anchors both constructions at the same terminal without reversing its bearing", c do
    assert {:ok, p} = read(c, %{})
    r = p.passage.centered
    assert r.center == p.passage.succeeding.origin
    assert hd(r.comparable_forward) == r.center
    assert r.direction == p.passage.terminal_tangent
    assert r.here == hd(r.before.line)
    assert r.across == List.last(r.before.line)
    assert r.inverse == [r.across, r.center, r.here]
    assert r.seated_candidate == [3.5, 1, -3.5]
    assert r.midpoint_residual == 0
    assert_in_delta r.length, 1, 1.0e-9
    Enum.each(r.half_lengths, &assert_in_delta(&1, 0.5, 1.0e-9))
    assert_in_delta r.entering_overlap.here, 0.032629955, 1.0e-9
    assert r.entering_overlap.across == 0
    assert_in_delta r.reverse.bearing_dot, -1, 1.0e-9
  end

  test "finite SEAM, complete pin and both office labels preserve line and Stanchion in A and B",
       c do
    assert {:ok, r} = read(c, %{})
    a = r.passage.centered
    assert {:ok, moved} = read(c, %{"line_office" => "under"})
    after_read = moved.passage.centered
    assert after_read.office == "under"
    assert after_read.before.line == after_read.after.line
    assert Map.delete(after_read, :office) == Map.delete(a, :office)
    assert a.stanchion.before == a.stanchion.after
    assert a.stanchion.before_axis == a.stanchion.after_axis
    assert a.pin.point == [3, 1.23, Enum.at(a.center, 2)]
    assert a.pin.installed == nil
    assert a.seam.thickness == 0.04
    assert [negative, positive] = a.seam.faces
    assert negative.offset == -0.02
    assert positive.offset == 0.02
    assert negative.incidence.inside and positive.incidence.inside
    assert negative.incidence.signed * positive.incidence.signed < 0
    assert {:ok, br} = read(c, %{"chart" => "B", "line_office" => "under"})
    b = br.passage.centered
    assert b.here == CardRelationings.point(a.here, "B")
    assert b.pin.point == CardRelationings.point(a.pin.point, "B")
    assert b.stanchion.before == Enum.map(a.stanchion.before, &CardRelationings.point(&1, "B"))
    assert after_read.supported_receipt == nil
    assert moved.material_step == nil
  end

  test "refuses outside pins, foreign authority and live re-step", c do
    for input <- [
          %{"elevation" => 1.169},
          %{"elevation" => 1.321},
          %{"holding" => "other"},
          %{"occasion" => 300},
          %{"line_office" => "mounted"},
          %{"operation" => "restep"}
        ] do
      assert {:error, _} = read(c, input)
    end

    assert {:ok, %{passage: nil}} = read(c, %{"operation" => "back", "passage" => false})
  end

  defp read(c, options),
    do: AtRestDrawbridge.read(c.cards, "owner", "own", c.gallery, Map.merge(c.params, options))
end
