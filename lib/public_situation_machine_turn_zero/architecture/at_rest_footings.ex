defmodule PublicSituationMachineTurnZero.Architecture.AtRestFootings do
  @moduledoc "Two prepared Footing references, their ordered native course and Lanterning."

  alias PublicSituationMachineTurnZero.Architecture.{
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
end
