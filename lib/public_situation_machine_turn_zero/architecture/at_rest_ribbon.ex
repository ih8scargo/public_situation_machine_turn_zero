defmodule PublicSituationMachineTurnZero.Architecture.AtRestRibbon do
  @moduledoc "Prospective RIBBON and T Regarding in the confirmed inaugural Pocketing."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    FurnishingSurface,
    TheatreStanding
  }

  @source Path.expand("../../../priv/at_rest/ribbon_comparison.json", __DIR__)
  @external_resource @source
  @comparison @source |> File.read!() |> Jason.decode!()
  @pocket "rooming:pretend/01/pocketing/01"

  def comparison, do: @comparison

  def available?(cards) do
    case cards["inaugural_coming_aboard"] do
      %{"phase" => "confirmed", "evidence" => %{"pocket" => @pocket, "address" => [u, v]}}
      when u == 0 and v == 0 ->
        is_nil(cards["piece"]) and is_nil(TheatreStanding.current_turn(cards))

      _ ->
        false
    end
  end

  def prepare(cards) do
    with {:ok, prospect, road} <- registered_prospect(cards) do
      {:ok,
       %{
         source: road["identity"],
         road: road["registration"],
         draft: prospect["draftDigest"],
         pocket: prospect["pocket"],
         address: prospect["address"],
         receiver: prospect["plane"]["center"],
         bearing: prospect["bearing"],
         turn: 0
       }}
    end
  end

  def registered_prospect(cards) do
    point = %{
      "action" => "point",
      "along" => 0,
      "pivot" => 25,
      "address" => [0, 0],
      "occasion" => FurnishingSurface.ordinary_occasion(cards)
    }

    # Copy the confirmed Motor for this prospect. The Groundward command path
    # alone can save a draft or advance the Holding.
    if available?(cards) do
      with {:ok, regarded} <- CardMotor.command(cards, :ft, "ordinary_regarding", point),
           {:ok, authored} <-
             CardMotor.command(regarded, :ft, "ordinary_text", %{"text" => "T", "turn" => "0"}),
           {:ok, elected} <- CardMotor.command(authored, :ft, "ordinary_square", %{"index" => 3}),
           %{"pocket" => @pocket, "plane" => %{"center" => center}} = prospect <-
             FurnishingSurface.ordinary_proposal(elected),
           %{"registration" => registration} = road <-
             FurnishingSurface.road_registration(prospect),
           true <- FurnishingSurface.ordinary_ready?(elected, prospect),
           true <- registration == @comparison["road"]["registration"],
           true <- same_point?(center, @comparison["two"]["centerOfFront"]) do
        {:ok, prospect, road}
      else
        _ -> {:error, "The prepared T and RIBBON comparison have no common signed receiver here."}
      end
    else
      {:error, "Confirm ROOMING 1 · Pocketing 1 at its center and recover the empty TURN 0."}
    end
  end

  defp same_point?(point, reference) do
    Enum.zip(point, reference) |> Enum.all?(fn {value, limit} -> abs(value - limit) < 1.0e-9 end)
  end
end
