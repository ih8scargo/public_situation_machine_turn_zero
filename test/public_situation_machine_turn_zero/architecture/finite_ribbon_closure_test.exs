defmodule PublicSituationMachineTurnZero.Architecture.FiniteRibbonClosureTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    FiniteRibbonClosure,
    FurnishingSurface,
    ResponsiveApproach,
    StandingLandinging,
    UpstandingRegarding
  }

  test "a native quarter comparison cannot qualify an unmounted Ribbon passage" do
    prepared = read(CardMotor.initial())
    assert prepared["standing"] == "prepared"
    assert prepared["section"]["authoredHead"] == nil

    held =
      CardMotor.initial()
      |> command("ordinary_aboard")
      |> command("ordinary_text", %{"text" => "G", "turn" => "0"})
      |> command("ordinary_square", %{"index" => 3})

    held_reading = read(held)
    assert held_reading["standing"] == "held for material Fashioning"

    acquired =
      command(held, "surface_open", %{
        "token" => FurnishingSurface.token(held, FurnishingSurface.ordinary_proposal(held))
      })

    report = read(acquired)
    assert report["identity"]["turn"] == 1
    assert_in_delta report["section"]["width"], 0.36, 1.0e-9
    assert report["section"]["thickness"] == nil
    assert report["firstUnclosed"] == "P1"
    refute report["closed"]

    assert Enum.map(report["rows"], & &1["id"]) == ~w(P1 P2 P3 P4 P5 P6 P7 P8)
    assert Enum.all?(report["rows"], &(&1["disposition"] == "open"))

    p3 = station(report, "P3")
    comparison = p3["approachingPinning"]
    assert comparison["actualMount"] == nil
    assert %{inside: true, parameter: t, uv: [u, v]} = comparison["incidence"]
    assert_in_delta t, 1.0, 1.0e-9
    assert_in_delta u, 0.5, 1.0e-9
    assert_in_delta v, 0.5, 1.0e-9
    assert p3["inverseResidual"] < 1.0e-9
    refute p3["acquiredTerminal"]["point"] == comparison["toward"]
    refute p3["eye"]["origin"] == p3["projection"]["origin"]

    assert station(report, "P4")["tongue"]["mountedHeight"] == nil
    assert station(report, "P8")["receipt"]["turn"] == 1
    assert station(report, "P8")["addedRotation"] == nil

    assert {:error, stale} = FiniteRibbonClosure.probe(report, held_reading["token"], "P4")
    assert stale =~ "stale"

    assert {:ok, %{"id" => "P8", "disposition" => "open"}} =
             FiniteRibbonClosure.probe(report, report["token"], "P8")
  end

  defp command(cards, operation, params \\ %{}) do
    assert {:ok, next} =
             CardMotor.command(cards, :ft, operation, Map.put(params, "holding", "test"))

    next
  end

  defp read(cards) do
    approach =
      cards
      |> get_in(["native", "A"])
      |> ResponsiveApproach.restore()
      |> Map.put(:fifth_regarding, UpstandingRegarding.initial())
      |> Map.put(:finite_closure, true)

    StandingLandinging.read(cards, approach, FurnishingSurface.ordinary_proposal(cards), "A").finite_closure
  end

  defp station(reading, id), do: Enum.find(reading["rows"], &(&1["id"] == id))["measurements"]
end
