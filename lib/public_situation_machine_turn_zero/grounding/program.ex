defmodule PublicSituationMachineTurnZero.Grounding.Program do
  @moduledoc false

  @turns 1..6

  def turns, do: @turns

  def observe(%{"start" => start, "increment" => increment, "unit" => unit}, turn)
      when is_integer(start) and is_integer(increment) and turn in @turns do
    %{"turn" => turn, "value" => start + increment * (turn - 1), "unit" => unit}
  end
end
