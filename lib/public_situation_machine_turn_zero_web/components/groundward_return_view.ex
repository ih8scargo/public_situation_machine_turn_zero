defmodule PublicSituationMachineTurnZeroWeb.GroundwardReturnView do
  use PublicSituationMachineTurnZeroWeb, :html

  alias PublicSituationMachineTurnZero.Architecture.{
    CivicInstrument,
    ResponsiveApproach,
    TheatreStanding
  }

  def reference do
    landing = TheatreStanding.groundward_landing()
    cylinder = ResponsiveApproach.source()["cylinder"]
    viewing = ResponsiveApproach.initial()

    %{
      address: landing["registeredAddress"],
      world: landing["point"],
      cylinder: cylinder["threshold"],
      approach: ResponsiveApproach.project([landing["point"], cylinder["threshold"]], viewing),
      paths: Enum.map(landing["paths"], &ResponsiveApproach.project(&1, viewing))
    }
  end

  attr :reference, :map, required: true
  attr :recovered, :boolean, required: true

  def landing(assigns) do
    ~H"""
    <g
      id="groundward-landinging"
      data-world={Jason.encode!(@reference.world)}
      data-source={@reference.address}
      data-reading={if(@recovered, do: "groundward-holding", else: "groundward-landinging")}
      aria-hidden="true"
    >
      <polyline :for={path <- @reference.paths} points={CivicInstrument.points(path)} />
      <polyline
        class="groundward-projected-approach"
        points={CivicInstrument.points(@reference.approach)}
      />
      <% [x, y] = hd(@reference.approach) %>
      <text class="groundward-projected-reading" x={x} y={y + 31} text-anchor="middle">
        {if @recovered, do: "Groundward Holding", else: "Groundward Landinging"}
      </text>
    </g>
    """
  end

  attr :reference, :map, required: true
  attr :name, :string, default: nil
  attr :folder, :map, default: nil
  attr :error, :string, default: nil
  attr :identity, :atom, default: nil

  def surface(assigns) do
    assigns = assign(assigns, form: to_form(%{"name" => "", "password" => ""}, as: :profile))

    ~H"""
    <details
      id="steward-profile"
      class="groundward-return"
      open={is_binary(@error) || @identity == :return_required}
      phx-hook="GroundwardReturn"
      phx-mounted={JS.ignore_attributes("open")}
      data-diorama-controls
      data-ground={Jason.encode!(@reference.world)}
      data-cylinder={Jason.encode!(@reference.cylinder)}
    >
      <summary id="groundward-return" aria-controls="groundward-return-surface">
        <span>Groundward Return</span>
        <small :if={@name && @folder} id="groundward-recovered">Signed Holding recovered</small>
      </summary>
      <section id="groundward-return-surface" aria-labelledby="groundward-return-title">
        <div class="groundward-return-title">
          <h2 id="groundward-return-title">Co-Stewarding Profile</h2>
          <button
            id="groundward-return-close"
            type="button"
            aria-label="Close Groundward Return"
            phx-click={close_surface()}
          >
            <.icon name="hero-x-mark" class="size-4" />
          </button>
        </div>
        <p :if={@error} id="groundward-return-objection" role="alert">{@error}</p>
        <p :if={@identity == :return_required} id="groundward-identity-expired" role="status">
          This private session has expired or is no longer recognized. Authenticate to Return.
        </p>
        <p :if={@identity == :fresh} id="groundward-identity-fresh">
          Fresh arrival · Groundward Holding awaits appointment.
        </p>
        <p :if={@identity == :session_holding} id="groundward-identity-held">
          Signed Holding in this session.
        </p>
        <div :if={@name} id="steward-authenticated">
          <p>{@name} · {if @folder, do: "Signed Holding recovered", else: "Authenticated"}</p>
          <.form id="steward-relinquish" for={@form} action="/machine/profile">
            <button type="submit" name="profile[action]" value="relinquish">Relinquish this session</button>
          </.form>
        </div>
        <.form :if={!@name} id="steward-credentials" for={@form} action="/machine/profile">
          <div class="groundward-return-fields">
            <.input
              field={@form[:name]}
              type="text"
              label="Private profile name"
              autocomplete="username"
              required
              maxlength="40"
            />
            <.input
              field={@form[:password]}
              type="password"
              label="Passphrase"
              autocomplete="current-password"
              required
              maxlength="256"
            />
          </div>
          <div class="groundward-return-actions">
            <button type="submit" name="profile[action]" value="return">Authenticate and Return</button>
            <button :if={@folder} type="submit" name="profile[action]" value="appoint">
              Appoint profile for this Holding
            </button>
          </div>
        </.form>
      </section>
    </details>
    """
  end

  defp close_surface do
    JS.remove_attribute("open", to: "#steward-profile")
    |> JS.focus(to: "#groundward-return")
  end
end
