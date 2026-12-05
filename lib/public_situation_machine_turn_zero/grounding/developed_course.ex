defmodule PublicSituationMachineTurnZero.Grounding.DevelopedCourse do
  @moduledoc "Synthetic occupied succession built through the registered Motor in a disposable Holding."

  alias PublicSituationMachineTurnZero.Architecture.{CardMotor, CardThreshold, ResponsiveApproach}
  alias PublicSituationMachineTurnZero.Grounding.{Cabinet, Continuity}

  def enabled? do
    appliance = Application.get_env(:public_situation_machine_turn_zero, :private_machine, [])
    database = Keyword.get(appliance, :database, "")

    Keyword.get(appliance, :port) == 4340 and
      database == System.get_env("PSM_COMPOSITION_FIXTURE_DB") and
      String.starts_with?(database, "psm_eighteenth_candidate_") and
      System.get_env("PSM_DEVELOPED_PRETEND_COURSE") == "true" and Cabinet.enabled?()
  end

  def furnish(owner, scope, lanes, now) do
    [first, second] = CardThreshold.source()["pockets"]

    personal = [
      {first, "ROOMING/01", "G · the arriving String", ["take_seat", "puff_seat"]},
      {second, "ROOMING/02", "G · the Work Table comparison", ["puff_seat"]},
      {first, "ROOMING/01", "G · the continuing tunnel", ["puff_seat"]}
    ]

    work = [{second, "ROOMING/01", "G · furnished work comparison", ["puff_seat", "take_seat"]}]

    with {:ok, lanes} <-
           furnish_lane(owner, scope, lanes, "PRETEND Longhouse workshop", personal, now) do
      furnish_lane(owner, "work", lanes, "PRETEND furnished work", work, now)
    end
  end

  defp furnish_lane(owner, scope, lanes, name, stations, now) do
    lane =
      lanes[scope]
      |> Map.put("cardMotor", Map.put(CardMotor.initial(), "developed_pretend", true))
      |> motor("originate_rooming", %{"name" => name, "door" => "ROOMING/01"}, now)

    lane =
      stations
      |> Enum.with_index()
      |> Enum.reduce(lane, fn {{pocket, door, text, preparation}, index}, lane ->
        here = ResponsiveApproach.initial()
        there = ResponsiveApproach.command(here, "arrive", %{"id" => door})

        lane =
          motor(
            lane,
            "observe",
            %{
              "thing" => "Responsive Gallery · arrive",
              "reading" => %{"from" => here, "toward" => there}
            },
            now
          )

        lane = Enum.reduce(preparation, lane, &motor(&2, &1, %{}, now))

        lane
        |> motor("elect_pocket", %{"id" => pocket["key"]}, now)
        |> motor("open_pocket", %{"id" => pocket["key"], "preceding" => index}, now)
        |> motor("fashion", %{"text" => text, "door" => "ROOMING/01"}, now)
      end)
      |> motor("puff_seat", %{}, now)

    cards = lane["cardMotor"]
    lanes = Map.put(lanes, scope, lane)

    cards["versions"]
    |> Enum.reverse()
    |> Enum.reduce_while({:ok, lanes}, fn piece, {:ok, current} ->
      case Cabinet.change(owner, scope, current, "preserve", piece["id"]) do
        {:ok, next} ->
          registered = Continuity.cabinet(current, next, scope, "preserve", piece["id"], now)
          {:cont, {:ok, Map.put(next, scope, registered)}}

        error ->
          {:halt, error}
      end
    end)
  end

  defp motor(lane, operation, input, now) do
    data = Map.put(input, "holding", lane["folder"]["id"])
    {:ok, next} = CardMotor.command(lane["cardMotor"], :ft, operation, data)
    Continuity.motor(lane, :ft, operation, next, now)
  end
end
