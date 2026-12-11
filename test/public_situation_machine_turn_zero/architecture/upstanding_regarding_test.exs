defmodule PublicSituationMachineTurnZero.Architecture.UpstandingRegardingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    FurnishingSurface,
    ResponsiveApproach,
    UpstandingRegarding
  }

  test "taking-hold, Gauge preview, zero, accepted and refused extent, and exact Return" do
    cards =
      Enum.reduce(
        [
          {"ordinary_aboard", %{}},
          {"ordinary_text", %{"text" => "G", "turn" => "0"}},
          {"ordinary_square", %{"index" => 3}}
        ],
        CardMotor.initial(),
        fn {operation, data}, cards ->
          assert {:ok, next} =
                   CardMotor.command(cards, :ft, operation, Map.put(data, "holding", "test"))

          next
        end
      )

    token = FurnishingSurface.token(cards, FurnishingSurface.ordinary_proposal(cards))

    assert {:ok, acquired} =
             CardMotor.command(cards, :ft, "surface_open", %{
               "holding" => "test",
               "token" => token
             })

    approach = ResponsiveApproach.restore(get_in(acquired, ["native", "A"]))
    source = UpstandingRegarding.source(acquired, approach)
    start = UpstandingRegarding.initial()
    baseline = UpstandingRegarding.read(source, start)

    assert %{refusal: refusal} =
             UpstandingRegarding.apply(source, start, "grip", %{"token" => "older"})

    assert refusal =~ "no longer belongs"
    grip = UpstandingRegarding.apply(source, start, "grip", %{"token" => source["token"]})
    reciprocal = UpstandingRegarding.read(source, grip)
    assert reciprocal["face"] == "B"
    assert reciprocal["identity"] == baseline["identity"]
    assert reciprocal["table"]["path"] == baseline["table"]["path"]

    assert reciprocal["table"]["presented"] ==
             Enum.map(baseline["table"]["path"], &CardRelationings.point(&1, "B"))

    assert reciprocal["inverseResidual"] < 1.0e-9

    assert reciprocal["crossing"]["eye"]["origin"] !=
             reciprocal["crossing"]["projection"]["origin"]

    historic = reciprocal["ribbonOrientation"]["historicalG"]
    assert historic["positive"]["marker"] != historic["negative"]["marker"]
    assert List.last(historic["positive"]["sections"])["rollDegrees"] == 180
    assert List.last(historic["negative"]["sections"])["rollDegrees"] == -180

    for {source, inverse} <-
          Enum.zip(historic["reference"]["marker"], historic["reference"]["inverseMarker"]) do
      assert Enum.zip(source, inverse) |> Enum.all?(fn {a, b} -> abs(a - b) < 1.0e-9 end)
    end

    selection = UpstandingRegarding.apply(source, grip, "elect", %{"wedging" => "SEVEN"})
    preview = UpstandingRegarding.read(source, selection)["gauge"]
    assert preview["entered"] == nil
    zero = UpstandingRegarding.apply(source, selection, "gauge", %{"extent" => "0"})
    extent = preview["available"] / 2

    positive =
      UpstandingRegarding.apply(source, zero, "gauge", %{"extent" => Float.to_string(extent)})

    readback = UpstandingRegarding.read(source, positive)["gauge"]
    assert_in_delta readback["particular"]["particular"], extent, 1.0e-9
    refute readback["cobPath"] == UpstandingRegarding.read(source, zero)["gauge"]["cobPath"]
    denied = UpstandingRegarding.apply(source, positive, "gauge", %{"extent" => "-1"})
    assert denied.value == positive.value
    assert denied.refusal =~ "bounds"
    returned = source |> UpstandingRegarding.apply(denied, "return", %{})
    final = UpstandingRegarding.read(source, returned)
    assert final["identity"] == baseline["identity"]
    assert final["table"] == baseline["table"]
    assert final["gauge"] == nil
  end
end
