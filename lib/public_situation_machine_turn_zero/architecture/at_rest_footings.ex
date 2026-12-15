defmodule PublicSituationMachineTurnZero.Architecture.AtRestFootings do
  @moduledoc "Two prepared Footing references, their ordered native course and Lanterning."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    ClaspedPassage,
    FurnishingSurface,
    SeventhStaging,
    TheatreMotor
  }

  alias PublicSituationMachineTurnZero.Workshop.{
    GeometryExploration,
    Lanterning,
    RoomFromHere,
    SnailBody
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  @trials_path Path.expand("../../../priv/grounding/twentieth/cr026-footing-trials.json", __DIR__)
  @external_resource @trials_path
  @filed_trials @trials_path |> File.read!() |> Jason.decode!()

  def read(cards) do
    [first, second] = trials = Enum.map([1, 2], &GeometryExploration.coil/1)
    arc = SnailBody.reference_arc()
    ruler = RoomFromHere.staircase()
    current = TheatreMotor.stationary_rule(cards)

    clasped =
      !is_nil(ClaspedPassage.active(cards)) || !is_nil(SeventhStaging.current(cards)) ||
        !is_nil(FurnishingSurface.read(cards)["clasp"])

    %{
      source: arc.version,
      filed_trials: Enum.map(@filed_trials["sections"], &signed_trial/1),
      signed_intervals: Enum.map([{12, 24}, {36, 48}], &signed_interval(arc.samples, &1)),
      native:
        Enum.with_index(arc.samples, fn sample, index -> Map.put(sample, :index, index) end),
      reverse: ruler.references,
      intervals:
        Enum.map(
          ruler.wedges,
          &Map.take(&1, [:id, :source_endpoints, :chord_midpoint, :half_chord])
        ),
      footings:
        Enum.zip_with(trials, [12, 24], fn trial, address ->
          %{
            id: "#{arc.version}/#{address}",
            station: address,
            native: Enum.at(arc.samples, address),
            trial:
              Map.take(trial, [
                :id,
                :frame,
                :entrance,
                :points,
                :minimum_center_height,
                :width,
                :thickness,
                :material_length
              ])
              |> Map.put(:entry_sections, Enum.take(trial.sections, 2)),
            aperture: hd(trial.sections).corners,
            extent: 3,
            lanterns: Lanterning.footing_lights(),
            awake: false,
            acquired: false
          }
        end),
      extent: %{footing: 3, framing: 6, alternatives: [3, 12]},
      interference: GeometryExploration.interference(first, second),
      appointments: Map.new(1..3, &{&1, Lanterning.appointment(&1)}),
      native_clasped: clasped,
      native_presence: current && Map.take(current, ~w(status presence entry materialCourse)),
      descent: arc.length
    }
  end

  defp signed_interval(samples, {first, last}) do
    from = Enum.at(samples, first)
    toward = Enum.at(samples, last)

    %{
      first: first,
      last: last,
      from: from,
      toward: toward,
      developed: toward.address - from.address,
      chord: norm(sub(toward.point, from.point))
    }
  end

  defp signed_trial(trial) do
    residual =
      Enum.zip_with(trial["corners_A"], trial["corners_B"], fn a, b ->
        max(
          norm(sub(CardRelationings.point(a, "B"), b)),
          norm(sub(CardRelationings.native_point(b, "B"), a))
        )
      end)
      |> Enum.max()

    Map.merge(trial, %{"filing" => @filed_trials["source"], "inverse_residual" => residual})
  end
end
