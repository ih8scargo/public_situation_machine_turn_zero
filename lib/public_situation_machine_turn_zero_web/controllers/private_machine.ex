defmodule PublicSituationMachineTurnZeroWeb.PrivateMachine do
  use PublicSituationMachineTurnZeroWeb, :controller

  alias PublicSituationMachineTurnZero.Architecture.{Composition, EighteenthFiling}
  alias PublicSituationMachineTurnZero.Repo

  def status(conn, _params) do
    case fixture(conn) do
      {:ok, _snapshot} ->
        text(conn, "PSM private appliance " <> get_session(conn, :appliance_build))

      _ ->
        conn
        |> put_status(:service_unavailable)
        |> text("The registered Machine fixture is unavailable.")
    end
  end

  defp fixture(conn) do
    case get_session(conn, :appliance_presentation) do
      "thirtieth-at-rest" -> Ecto.Adapters.SQL.query(Repo, "SELECT 1", [], timeout: 2_000)
      "eighteenth" -> EighteenthFiling.fetch()
      _ -> Composition.fetch()
    end
  end
end
