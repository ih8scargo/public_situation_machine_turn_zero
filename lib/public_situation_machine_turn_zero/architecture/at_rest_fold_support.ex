defmodule PublicSituationMachineTurnZero.Architecture.AtRestFoldSupport do
  @moduledoc "Normalized OUT-to-UP contact coverage. Material load transfer is independently held."

  @doc "Check coverage of the handover, independently of a qualified contact or load law."
  def handover([0, last_out], [first_up, 1])
      when is_number(last_out) and last_out >= 0 and last_out <= 1 and
             is_number(first_up) and first_up >= 0 and first_up <= 1 do
    %{
      coverage: if(first_up > last_out, do: "unsupported interval", else: "continuous interval"),
      last_out: last_out,
      first_up: first_up,
      gap: max(0, first_up - last_out),
      reverse: %{last_up: 1 - first_up, first_out: 1 - last_out},
      load_transfer: nil
    }
  end

  def handover(_, _), do: nil

  def read do
    %{
      source: "Projectioning-er · CR-255 · EACH B58 and the OUT-to-UP handover",
      phase: "Detached normalized comparison",
      adverse: handover([0, 0.45], [0.55, 1]),
      touching: handover([0, 0.5], [0.5, 1]),
      actual: nil,
      reverse_order: ["UP", "OUT"],
      first_missing:
        "Mounted OUT and independently registered UP with finite, continuous support."
    }
  end
end
