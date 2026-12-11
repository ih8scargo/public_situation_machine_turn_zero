defmodule PublicSituationMachineTurnZeroWeb.CoStewardingProfileController do
  use PublicSituationMachineTurnZeroWeb, :controller

  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

  def update(conn, %{
        "profile" => %{"action" => "appoint", "name" => name, "password" => password}
      }) do
    renew(
      conn,
      CoStewardingProfile.claim(
        get_session(conn, :tenth_machine_owner),
        name,
        password,
        return_options(conn)
      )
    )
  end

  def update(conn, %{"profile" => %{"action" => "return", "name" => name, "password" => password}}) do
    renew(conn, CoStewardingProfile.authenticate(name, password, return_options(conn)))
  end

  def update(conn, %{"profile" => %{"action" => "relinquish"}}) do
    CoStewardingProfile.relinquish(get_session(conn, :steward_entrance))

    conn
    |> configure_session(renew: true)
    |> clear_session()
    |> redirect(to: "/machine")
  end

  def update(conn, _), do: renew(conn, {:error, :invalid_credentials})

  defp return_options(conn),
    do: [preserve_standing: get_session(conn, :appliance_presentation) == "thirtieth-at-rest"]

  defp renew(conn, {:ok, entrance}) do
    conn
    |> configure_session(renew: true)
    |> clear_session()
    |> put_session(:steward_entrance, entrance)
    |> redirect(to: "/machine")
  end

  defp renew(conn, {:error, _}) do
    conn
    |> put_flash(
      :groundward_profile,
      "The private profile could not be opened. Check the name and passphrase."
    )
    |> redirect(to: "/machine")
  end
end
