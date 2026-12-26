defmodule PublicSituationMachineTurnZero.Architecture.AuthoredPlacementTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AuthoredMarkAddresses,
    AuthoredPlacement,
    CardRelationings,
    FurnishingSurface
  }

  test "an explicit ZERO is retained on the second equal occurrence and never filled in for absence" do
    {cards, plan, [first, second]} = source()
    assert %{stamp: stamp, original: nil} = AuthoredPlacement.draft(cards, plan)
    request = %{"placement_stamp" => stamp, "mark" => second["identity"], "local" => [0, 0, 0]}
    assert {:ok, original} = AuthoredPlacement.elect(cards, plan, request)
    assert original["local"] == [0, 0, 0]
    assert original["point"] == plan["plane"]["center"]
    assert original["mark"] == second
    retained = put_in(cards, ["furnishing_surface", "originalPlacement"], original)
    assert %{original: ^original} = AuthoredPlacement.draft(retained, plan)
    assert {:ok, ^original} = AuthoredPlacement.elect(retained, plan, request)

    assert {:error, _} =
             AuthoredPlacement.elect(retained, plan, %{request | "mark" => first["identity"]})

    changed = put_in(plan, ["authoringFrame", "optical"], %{"pivot" => 10})
    assert %{original: nil} = AuthoredPlacement.draft(retained, changed)
    assert {:error, _} = AuthoredPlacement.elect(retained, changed, request)
  end

  test "an off-center signed local point inverts in both charts and retains a private datum" do
    {cards, plan, [_, mark]} = source()
    %{stamp: stamp} = AuthoredPlacement.draft(cards, plan)

    request = %{
      "placement_stamp" => stamp,
      "mark" => mark["identity"],
      "local" => [0.25, -0.5, 0]
    }

    assert {:ok, original} = AuthoredPlacement.elect(cards, plan, request)
    assert original["point"] == [3.25, 1.5, -1]
    assert {:error, _} = AuthoredPlacement.elect(cards, plan, %{request | "local" => [1, 0, 0]})

    assert {:error, _} =
             AuthoredPlacement.elect(cards, plan, %{request | "local" => [0, 0, 0.125]})

    binding = AuthoredPlacement.original_reference(original)

    for chart <- ~w(A B) do
      assert %{point: point, datum: datum, inverse_residual: residual} =
               view = AuthoredPlacement.reference(original, binding, chart)

      assert point == CardRelationings.point(original["point"], chart)
      assert datum.reference == original["datum"]
      assert residual < 1.0e-9
      refute Map.has_key?(view, :frame) or Map.has_key?(view, :firstTouch)
      assert AuthoredPlacement.reference(original, "other-grant", chart) == nil
    end
  end

  defp source do
    text = "AA"
    revision = FurnishingSurface.digest(text)
    region = %{"holding" => "personal", "turn" => 0, "pocket" => "pocket", "predecessor" => nil}

    plane = %{
      "center" => [3, 2, -1],
      "basis" => [[1, 0, 0], [0, 1, 0], [0, 0, 1]],
      "corners" => [[2, 1, -1], [4, 1, -1], [4, 3, -1], [2, 3, -1]]
    }

    frame = %{
      "region" => region,
      "revision" => revision,
      "address" => [0, 0],
      "bearing" => 0,
      "optical" => nil,
      "plane" => Map.take(plane, ~w(center basis))
    }

    ledger = AuthoredMarkAddresses.revise(text, nil, region, nil)

    cards = %{
      "sequence" => 4,
      "furnishing_surface" => %{"text" => text, "authoredMarks" => ledger}
    }

    {cards, %{"authoringFrame" => frame, "plane" => plane}, ledger["marks"]}
  end
end
