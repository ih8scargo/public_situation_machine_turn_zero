defmodule PublicSituationMachineTurnZero.Architecture.AtRestHalfPassagewayTest do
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
      "station" => 27,
      "operation" => "read",
      "passage" => true,
      "passage_side" => "across"
    }

    %{cards: cards, gallery: CardThreshold.gallery_rotation("ROOMING/02"), params: params}
  end

  test "retains both curved halves and their separate seated parent", c do
    assert {:ok, %{passage: r}} = read(c, %{})
    assert r.source_joint_retained
    assert r.inherited.developed == 0.5
    assert r.entering.developed == 0.5
    assert r.shared == List.last(r.inherited.path)
    assert r.shared == hd(r.entering.path)
    assert r.first_stock.state == :start_inside
    assert r.road_receipt == nil
    assert r.supported_side == nil
    assert_in_delta r.chord, 0.987027265, 1.0e-9
    assert_in_delta r.joint_distance, 2.495083627, 1.0e-9
    assert List.last(r.return) == r.original
  end

  test "ONE starts at the detached terminal and preserves inverse and signed finite controls",
       c do
    for side <- ~w(here across) do
      assert {:ok, %{passage: a}} = read(c, %{"passage_side" => side})
      assert {:ok, %{passage: b}} = read(c, %{"passage_side" => side, "chart" => "B"})
      assert a.succeeding.side == side
      assert a.succeeding.positive.allowed
      refute a.succeeding.wrong_side.allowed
      refute a.succeeding.fixed_origin.allowed
      assert b.succeeding.origin == CardRelationings.point(a.succeeding.origin, "B")
      assert a.succeeding.receiver == nil
      assert_in_delta a.succeeding.positive.parameter, 1.0, 1.0e-9
      Enum.zip_with(a.succeeding.inverse_parent, a.original, &assert_in_delta(&1, &2, 1.0e-9))
      assert_in_delta a.cloth.fixed_shortfall, 0.152552086, 1.0e-9
    end
  end

  test "refuses transfer, changed parent and unsupported side", c do
    for adverse <- [
          %{"operation" => "transfer"},
          %{"holding" => "foreign"},
          %{"occasion" => -1},
          %{"passage_side" => "unknown"}
        ] do
      assert {:error, _} = read(c, adverse)
    end

    assert {:ok, %{passage: nil, material_step: nil}} =
             read(c, %{"operation" => "back", "passage" => false})
  end

  defp read(c, options),
    do: AtRestDrawbridge.read(c.cards, "owner", "own", c.gallery, Map.merge(c.params, options))
end
