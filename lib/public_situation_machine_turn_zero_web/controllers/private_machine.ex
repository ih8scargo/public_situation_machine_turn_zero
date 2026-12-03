defmodule PublicSituationMachineTurnZeroWeb.PrivateMachine do
  use PublicSituationMachineTurnZeroWeb, :controller

  alias PublicSituationMachineTurnZero.Architecture.Composition

  def status(conn, _params) do
    case Composition.fetch() do
      {:ok, _snapshot} ->
        text(conn, "PSM private appliance " <> get_session(conn, :appliance_build))

      _ ->
        conn
        |> put_status(:service_unavailable)
        |> text("The registered Machine fixture is unavailable.")
    end
  end
end
