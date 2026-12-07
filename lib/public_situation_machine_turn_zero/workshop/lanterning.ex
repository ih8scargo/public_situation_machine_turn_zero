defmodule PublicSituationMachineTurnZero.Workshop.Lanterning do
  @moduledoc "The Seventh volunteered Lanterning and Footholding appointments."

  @source Path.expand("../../../priv/floatationing/lanterning.json", __DIR__)
  @external_resource @source
  @registry @source |> File.read!() |> Jason.decode!()

  def registry, do: @registry
  def inaugural, do: @registry["inaugural"]
  def footing_lights, do: @registry["footingLights"]

  def appointment(count), do: Map.fetch!(@registry["options"], to_string(count))
  def inscription(count), do: appointment(count)["inscription"]

  def choices do
    Enum.map(1..3, fn count -> {appointment(count)["label"], count} end)
  end
end
