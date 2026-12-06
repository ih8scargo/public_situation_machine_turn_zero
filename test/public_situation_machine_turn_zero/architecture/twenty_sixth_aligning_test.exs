defmodule PublicSituationMachineTurnZero.Architecture.TwentySixthAligningTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    CardThreshold,
    EmbodiedRegarding,
    FurnishingSurface,
    InscriptionResolution,
    ProjectioningManifold,
    TheatreStanding
  }

  test "the two rays meet a finite directed receiver in its independent chart" do
    reliable = ProjectioningManifold.reliable()
    assert reliable["here"]["extent"] == 4
    assert reliable["monitor"]["extent"] == 4
    assert Enum.take(reliable["here"]["corners"], 2) == reliable["seam"]
    assert Enum.take(reliable["monitor"]["corners"], 2) == reliable["seam"]

    for pocket <- CardThreshold.source()["pockets"], u <- [-0.2, 0, 0.2], v <- [-0.2, 0.2] do
      a = EmbodiedRegarding.receiving(pocket, [u, v], 9, "A")
      b = EmbodiedRegarding.receiving(pocket, [u, v], 9, "B")

      assert a["directedReceiving"]
      refute a["monitorThrough"]
      assert a["eye"]["origin"] != a["projection"]["origin"]
      assert a["invariantCamera"] == [6, 6, -2]
      assert b["target"] == CardRelationings.point(a["target"], "B")
      assert a["includedAngle"] == b["includedAngle"]

      for ray <- [a["eye"], a["projection"]] do
        assert_in_delta ray["receiving"]["parameter"], 1, 1.0e-9
        assert ray["receiving"]["signed"] < 0
      end
    end
  end

  test "dated Regardings survive separately and only the exact qualified election acquires" do
    {:ok, cards} =
      CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{"holding" => "synthetic"})

    {:ok, cards} =
      FurnishingSurface.ordinary_draft(cards, %{"text" => "Synthetic Road", "turn" => "0"})

    move = %{"action" => "point", "along" => 0, "pivot" => 9, "address" => [0.2, 0.1]}
    old = Map.put(move, "occasion", FurnishingSurface.ordinary_occasion(cards))

    assert {:error, _} =
             regard(cards, %{
               "action" => "point",
               "along" => 0,
               "pivot" => 9,
               "address" => [0.5, 0]
             })

    assert {:ok, appointed} = regard(cards, move)
    assert {:error, _} = CardMotor.command(appointed, :ft, "ordinary_regarding", old)
    assert {:error, _} = CardMotor.command(cards, :tf, "ordinary_regarding", old)
    assert TheatreStanding.current_turn(appointed) == nil

    assert {:ok, first} = regard(appointed, %{"action" => "freeze", "slot" => "five"})
    assert {:ok, moved} = regard(first, %{move | "along" => 1})
    assert {:ok, second} = regard(moved, %{"action" => "freeze", "slot" => "two"})
    assert {:ok, together} = regard(second, %{"action" => "clasp"})
    proposal = FurnishingSurface.ordinary_proposal(together)
    assert [five, two] = proposal["regardingClasp"]
    assert five["office"] == "FROM FIVE TOWARD FOUR AT THREE"
    assert two["office"] == "FROM TWO TOWARD THREE AT FOUR"
    refute five["pocket"] == two["pocket"]

    assert {:ok, returned} = regard(together, %{"action" => "return"})
    refute FurnishingSurface.ordinary_proposal(returned)["opticalPurchase"]
    refute TheatreStanding.current_turn(returned)

    assert FurnishingSurface.read(returned)["regardings"] ==
             FurnishingSurface.read(together)["regardings"]

    assert {:ok, elected} =
             CardMotor.command(together, :ft, "ordinary_square", %{"index" => 3})

    final = FurnishingSurface.ordinary_proposal(elected)
    election = %{"holding" => "synthetic", "token" => FurnishingSurface.token(elected, final)}
    assert {:ok, acquired} = CardMotor.command(elected, :ft, "surface_open", election)

    assert %{"index" => 1, "bearing" => bearing, "reciprocalSuccession" => receipt} =
             TheatreStanding.current_turn(acquired)

    assert bearing == final["opticalPurchase"]["bearing"]
    assert receipt["opticalPurchase"] == final["opticalPurchase"]
    assert receipt["regardingClasp"] == [five, two]
    assert receipt["fashioningInterval"]["fraction"] == 0.125
    assert {:error, _} = CardMotor.command(acquired, :ft, "surface_open", election)
  end

  test "finer Inscriptioning keeps the same intervals and endpoints ALONG THROUGH" do
    path = [[0, 0, 0], [1, 0, 0], [1, 2, 0]]
    coarse = InscriptionResolution.transport(path, 3, 2)
    fine = InscriptionResolution.transport(path, 3, 8)

    assert Enum.frequencies_by(fine, & &1["word"]) == %{
             "THE" => 3,
             "PUBLIC" => 6,
             "SITUATION" => 9,
             "MACHINE" => 7
           }

    for {a, b} <- Enum.zip(coarse, fine) do
      assert Map.take(a, ~w(id interval relations)) == Map.take(b, ~w(id interval relations))
      assert hd(a["samples"]) == hd(b["samples"])
      assert List.last(a["samples"]) == List.last(b["samples"])
    end
  end

  defp regard(cards, data) do
    request = Map.put(data, "occasion", FurnishingSurface.ordinary_occasion(cards))
    CardMotor.command(cards, :ft, "ordinary_regarding", request)
  end
end
