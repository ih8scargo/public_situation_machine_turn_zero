defmodule PublicSituationMachineTurnZeroWeb.HistoricalGallery do
  use PublicSituationMachineTurnZeroWeb, :controller

  alias PublicSituationMachineTurnZero.Architecture.HistoricalGallery, as: Specimen

  def show(conn, _params) do
    case Specimen.open() do
      {:ok, location} ->
        redirect(conn, external: location)

      {:error, reason} ->
        conn
        |> put_status(:service_unavailable)
        |> text("Eighth Observationary Netting is source-only here. " <> explanation(reason))
    end
  end

  defp explanation(:archival_source_unavailable),
    do: "The exact witness or its audited bytes are unavailable from this checkout."

  defp explanation(:python_unavailable), do: "The approved local Python transport is unavailable."

  defp explanation(:staging_unavailable),
    do: "The private specimen directory could not be prepared."

  defp explanation(:transport_unavailable),
    do: "The reviewed historical transport could not start."

  defp explanation(:local_service_unavailable), do: "Private Gallery supervision is unavailable."
end
