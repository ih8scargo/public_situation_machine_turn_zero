defmodule PublicSituationMachineTurnZero.Architecture.AtRestDrawbridgeTest do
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

    packet = %{
      "holding" => "own",
      "occasion" => touch["occasion"],
      "chart" => "A",
      "station" => 26,
      "operation" => "preview",
      "elevation" => 1.275,
      "direction" => "across"
    }

    %{
      cards: cards,
      packet: packet,
      gallery: CardThreshold.gallery_rotation("ROOMING/02"),
      touch: touch
    }
  end

  test "owner-local comparators preserve the marks, Station and inaugural supports", c do
    assert {:ok, a} = read(c, %{})
    assert a.occasion == c.touch["occasion"]
    assert a.actual == nil
    assert a.authored_i == nil
    assert a.seat == [3, 1, -3]
    assert a.bar == [3, 2.4, -1]
    assert a.station.sample == 42
    assert a.station.plan_bearing == -67.5
    assert a.station.detent == nil
    assert a.table.spans == [1, 1, 1]
    assert {:ok, reversed} = read(c, %{"direction" => "here"})
    assert reversed.signed_delta.directed == -a.signed_delta.directed
    assert {:ok, b} = read(c, %{"chart" => "B"})
    assert b.preview == CardRelationings.point(a.preview, "B")
    assert b.signed_delta.vector == [0, 0, -a.signed_delta.up]
    assert a.material_step == nil
  end

  test "both terminal choices, outside refusals, stale scope and exact re-clasp", c do
    for elevation <- [1.17, 1.23, 1.275, 1.30, 1.32] do
      assert {:ok, %{choice: %{elevation: ^elevation}}} = read(c, %{"elevation" => elevation})
    end

    assert {:error, "Below 1.17" <> _} = read(c, %{"elevation" => 1.16})
    assert {:error, "Above 1.32" <> _} = read(c, %{"elevation" => 1.33})
    assert {:error, _} = read(c, %{"occasion" => c.touch["occasion"] + 1})
    assert {:error, _} = read(c, %{"holding" => "foreign"})
    assert {:ok, original} = read(c, %{"operation" => "read"})

    for op <- ~w(withhold re-clasp back) do
      assert {:ok, ^original} = read(c, %{"operation" => op})
    end
  end

  test "four filed Glass rays and an isolated YT preview leave both HALF offices distinct", c do
    assert {:ok, comparison} = read(c, %{"elevation" => 1.32})
    assert [0, 12, 24, 36] == Enum.map(comparison.bellows, & &1.degrees)
    [xt, here, across, yt] = comparison.bellows
    assert Enum.all?([xt, here, across], &is_nil(&1.preview))
    assert yt.preview != yt.original
    assert [near, rear] = yt.preview
    assert near.incidence.signed < 0
    assert rear.incidence.signed > 0
    assert Enum.all?(comparison.bellows, &(&1.original == &1.returned))

    assert [
             %{face: "NEAR", incidence: %{inside: true}},
             %{face: "REAR", incidence: %{inside: true}}
           ] = yt.preview

    assert comparison.halves.prepared_one == 1
    assert_in_delta comparison.halves.chord, :math.sqrt(0.5), 1.0e-9
    assert_in_delta comparison.halves.curved_comparison.developed, 0.565486678, 1.0e-9
    assert comparison.halves.road == nil
    assert comparison.halves.entered_half == nil
  end

  defp read(c, options),
    do: AtRestDrawbridge.read(c.cards, "owner", "own", c.gallery, Map.merge(c.packet, options))
end
