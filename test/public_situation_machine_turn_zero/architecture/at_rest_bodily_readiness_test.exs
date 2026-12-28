defmodule PublicSituationMachineTurnZero.Architecture.AtRestBodilyReadinessTest do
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
      "elevation" => 1.275,
      "direction" => "across"
    }

    %{cards: cards, gallery: CardThreshold.gallery_rotation("ROOMING/02"), params: params}
  end

  test "all three Regardings carry the same prepared .01 without spending it", c do
    assert {:ok, %{readiness: zero}} = read(c, %{"regarding" => "zero"})
    assert zero.ready == ~w(zero within along)

    for mode <- ~w(along within zero within along) do
      assert {:ok, %{readiness: r, material_step: nil}} = read(c, %{"regarding" => mode})
      assert r.mode == mode
      assert Map.delete(r, :mode) == Map.delete(zero, :mode)
      assert r.measure.already_counted == 0.01
      assert r.measure.along_sum == 0.10
      assert r.measure.expenditure == 0
      assert r.road == nil and r.caging.scale == nil
    end

    for adverse <- [
          %{"holding" => "foreign"},
          %{"occasion" => -1},
          %{"operation" => "restep"},
          %{"regarding" => "material-two"}
        ] do
      assert {:error, _} =
               read(c, Map.put(adverse, "regarding", Map.get(adverse, "regarding", "along")))
    end
  end

  test "finite normal stock, signed along-Line travel and pin bounds stay separate in both charts",
       c do
    assert {:ok, %{readiness: a}} = read(c, %{"regarding" => "within"})
    assert {:ok, %{readiness: b}} = read(c, %{"regarding" => "within", "chart" => "B"})
    assert a.thin.stock == 0.01 and a.seam.stock == 0.04
    assert_in_delta a.thin.along, 0.014521239, 1.0e-9
    assert_in_delta a.seam.along, 0.058084957, 1.0e-9
    assert_in_delta a.lower_control.signed_address, 0.546753285, 1.0e-9
    refute a.lower_control.inside
    assert a.lower_control.vertical != a.lower_control.line
    assert a.pin.inside and a.pin.vertical != a.pin.line
    assert b.pin.vertical == CardRelationings.point(a.pin.vertical, "B")
    assert_in_delta b.thin.along, a.thin.along, 1.0e-9
    assert a.controls.parallel == nil
    refute a.controls.grazing.inside
    refute a.controls.outside.inside
    assert a.controls.reversed.parameter < 0
  end

  test "bodily and surveyed residuals follow their independent sources and inverse", c do
    assert {:ok, %{readiness: r}} = read(c, %{"regarding" => "zero"})
    [minus, neutral, plus] = r.body.trials
    assert [minus.pitch, neutral.pitch, plus.pitch] == [-45, 0, 45]
    assert_in_delta r.body.neutral_delta, 0.002476858445, 1.0e-10
    assert_in_delta neutral.minus - 0.08, r.body.neutral_delta, 1.0e-10
    assert_in_delta neutral.plus - 0.10, r.body.neutral_delta, 1.0e-10
    assert minus.crossing.inside
    assert_in_delta minus.rise_excess, 0.002975731389, 1.0e-10
    assert_in_delta r.body.pitch_difference, 0.000498872944, 1.0e-10
    assert Enum.all?(r.body.trials, &(&1.inverse_residual < 1.0e-10))
    assert_in_delta r.rooms.reversal_delta, 15.172915346, 1.0e-9
    assert_in_delta r.rooms.magnitude, 0.011881989418, 1.0e-10
  end

  defp read(c, options),
    do: AtRestDrawbridge.read(c.cards, "owner", "own", c.gallery, Map.merge(c.params, options))
end
