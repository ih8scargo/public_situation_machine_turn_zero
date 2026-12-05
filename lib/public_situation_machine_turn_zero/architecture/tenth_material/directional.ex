defmodule PublicSituationMachineTurnZero.Architecture.TenthMaterial.Directional do
  @moduledoc """
  View A and View B derive their differentiated material readbacks from one row.
  View B has no command, receipt or independently stored material.
  """

  @fields ~w(term turn source material text room pocket revision placement wedging placementing passage contraption)

  def readback(nil), do: nil

  def readback(%{"phase" => phase, "draft" => draft, "standing" => standing} = state) do
    prospective = project(draft, phase)
    qualified = project(standing, "qualified")

    %{
      "direction" => "A→B",
      "revision" => state["revision"],
      "a" => %{"draft" => prospective, "standing" => qualified},
      "b" => %{
        "prospective" => prospective,
        "projectionAvailable" => not is_nil(qualified) or phase == "confirmed",
        "standing" => qualified
      }
    }
  end

  defp project(nil, _phase), do: nil

  defp project(record, phase) do
    record
    |> Map.take(@fields)
    |> Map.put("phase", phase)
    |> Map.put("sourceRevision", get_in(record, ["fieldside", "sourceRevision"]))
  end
end
