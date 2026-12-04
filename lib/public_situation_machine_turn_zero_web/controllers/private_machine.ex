defmodule PublicSituationMachineTurnZeroWeb.PrivateMachine do
  use PublicSituationMachineTurnZeroWeb, :controller

  alias PublicSituationMachineTurnZero.Architecture.{Composition, EighteenthFiling}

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
      "eighteenth" -> EighteenthFiling.fetch()
      _ -> Composition.fetch()
    end
  end
end
