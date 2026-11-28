defmodule PublicSituationMachineTurnZero.Floatationing.Commissioning90544 do
  @moduledoc "The retained, read-only 90544 engineering comparisons for the Diorama at Rest."

  @source Path.expand("../../../priv/floatationing/commissioning-90544.json", __DIR__)
  @external_resource @source

  @encoded File.read!(@source)
  @witness Jason.decode!(@encoded)

  def encoded, do: @encoded
  def witness, do: @witness
end
