defmodule PublicSituationMachineTurnZeroWeb.ReciprocalRegistrationView do
  use PublicSituationMachineTurnZeroWeb, :html

  alias PublicSituationMachineTurnZero.Architecture.CivicInstrument
  alias PublicSituationMachineTurnZero.Architecture.ReciprocalRegistration, as: Registration

  attr :state, :map, required: true

  def diorama(assigns) do
    registration = Registration.read(assigns.state)

    assigns =
      assign(assigns,
        registration: registration,
        source: Registration.source(),
        layers: Registration.layers(registration)
      )

    ~H"""
    <section id="reciprocal-registration">
      <button
        id="reciprocal-disclosure"
        type="button"
        phx-click="reciprocal-registration"
        phx-value-operation="toggle"
        aria-controls="reciprocal-correspondence"
        aria-expanded={to_string(@state.open)}
      >
        Regard the two Landingings and the responsive Door
      </button>
      <div
        id="reciprocal-correspondence"
        hidden={!@state.open}
        data-occasion={@registration.occasion}
        data-term={@registration.material["term"]}
        data-turn={@registration.material["turn"]}
        data-material={@registration.material["id"]}
        data-source={@registration.material["sourceRevision"]}
        data-authority={@registration.authority}
      >
        <div class="reciprocal-options" aria-label="Frozen Registrationings">
          <button
            :for={
              {pose, text} <- [
                {"square", "Inherited Square"},
                {"tamp", "TAMP OUT"},
                {"door", "COB and Door"},
                {"through", "Mixing and THROUGHING"},
                {"alongside", "HERE HERE · OVER ACROSS"}
              ]
            }
            type="button"
            phx-click="reciprocal-registration"
            phx-value-operation="pose"
            phx-value-pose={pose}
            aria-pressed={to_string(@registration.occasion == pose)}
          >{text}</button>
          <button type="button" phx-click="reciprocal-registration" phx-value-operation="return">
            Return both Regardings
          </button>
        </div>
        <div :if={@registration.occasion in ["square", "tamp"]} class="reciprocal-options">
          <button
            :for={
              {id, title} <- [
                {"grounded-HERE", "Groundward Plane"},
                {"constitutional:HERE", "Inclined HERE"}
              ]
            }
            type="button"
            phx-click="reciprocal-registration"
            phx-value-operation="plane"
            phx-value-plane={id}
            aria-pressed={to_string(@state.plane == id)}
          >{title}</button>
        </div>
        <div :if={@registration.occasion in ["door", "through"]} class="reciprocal-options">
          <button
            :for={{id, title} <- [{"lower-door", "Cylinder Door"}, {"ROOMING/01", "Gallery Door 01"}]}
            :if={@registration.occasion == "door"}
            type="button"
            phx-click="reciprocal-registration"
            phx-value-operation="door"
            phx-value-id={id}
            aria-pressed={to_string(@state.door == id)}
          >{title}</button>
          <button
            :for={
              {presence, title} <- [
                {"approaching", "Bring the Pointing-able Thing toward the Door"},
                {"withdrawn", "Withdraw the Pointing-able Thing"}
              ]
            }
            type="button"
            phx-click="reciprocal-registration"
            phx-value-operation="presence"
            phx-value-presence={presence}
            aria-pressed={to_string(@registration.presence == presence)}
          >{title}</button>
        </div>
        <div class="reciprocal-views">
          <figure :for={side <- ["A", "B"]} aria-labelledby={"reciprocal-title-" <> side}>
            <figcaption id={"reciprocal-title-" <> side}>
              tuple ship {side} · {if side == "A",
                do: "FROM HERE",
                else: "FROM its own HERE OVER ACROSS"}
            </figcaption>
            <svg
              id={"reciprocal-aperture-" <> side}
              phx-hook="ReciprocalRegarding"
              data-side={side}
              data-yaw={@state.views[side].yaw}
              data-distance={@state.views[side].distance}
              data-origin={coordinates(@source["seats"][side])}
              viewBox="0 0 600 600"
              aria-label={"Drag to Regard from tuple ship " <> side}
              tabindex="0"
            >
              <rect x="1" y="1" width="598" height="598" rx="8" />
              <text x="24" y="38" class="reciprocal-bearing-label">
                {side} · {@registration.occasion}
              </text>
              <g :for={{name, path} <- @layers} data-geometry={name}>
                <% points =
                  Registration.project(path, side, @state.views[side], @registration.occasion) %>
                <polyline :if={length(path) > 1} points={CivicInstrument.points(points)} />
                <circle :if={length(path) == 1} cx={hd(hd(points))} cy={List.last(hd(points))} r="5" />
              </g>
              <text x="24" y="550" class="reciprocal-bearing-label">
                {if side == "A", do: "UPON its own HERE", else: "ALONGSIDE WITH · its own HERE"}
              </text>
            </svg>
            <div class="reciprocal-options">
              <button
                :for={
                  {action, label} <- [
                    {"left", "ROUNDABOUT left"},
                    {"right", "ROUNDABOUT right"},
                    {"near", "Approach"},
                    {"away", "Withdraw"},
                    {"return-view", "Return this Regarding"}
                  ]
                }
                type="button"
                phx-click="reciprocal-registration"
                phx-value-operation={action}
                phx-value-side={side}
              >{label}</button>
            </div>
            <.reading side={side} registration={@registration} source={@source} />
          </figure>
        </div>
      </div>
    </section>
    """
  end

  attr :side, :string, required: true
  attr :registration, :map, required: true
  attr :source, :map, required: true

  def reading(assigns) do
    ~H"""
    <dl id={"reciprocal-reading-" <> @side} class="reciprocal-reading">
      <%= case @registration.occasion do %>
        <% occasion when occasion in ["square", "tamp"] -> %>
          <dt>TAMPING WHERE</dt><dd>{coordinates(@registration.tamping.where)}</dd>
          <dt>Inherited Square U / V</dt>
          <dd>{coordinates(@registration.tamping.u)} / {coordinates(@registration.tamping.v)}</dd>
          <dt>Bow center UP comparison</dt>
          <dd>{coordinates(@registration.bow.center)} → {coordinates(@registration.bow.up)}</dd>
          <dt>Bow retained native middle</dt><dd>{coordinates(@registration.bow.native_mid)}</dd>
        <% occasion when occasion in ["door", "through"] -> %>
          <dt>Point UPON</dt><dd>{coordinates(@registration.point_upon)}</dd>
          <dt>Point TOWARD · native Door face</dt><dd>{coordinates(@registration.point_toward)}</dd>
          <dt>Receiving threshold</dt><dd>{coordinates(@registration.receiving_threshold)}</dd>
          <dt>Pointing-able Thing</dt><dd>{@registration.pointer.extent} World extent</dd>
          <dt>Door · qualified responsive law</dt>
          <dd data-door-angle={@registration.door.angle}>
            {@registration.door.id} · {number(@registration.door.angle)}°
          </dd>
          <dt>Native width / height</dt><dd>
            {number(@registration.door.width)} / {number(@registration.door.height)} World extents
          </dd>
          <%= if occasion == "through" do %>
            <dt>Mixing Region · square axle</dt><dd>Native survey and authored finite THROUGHING</dd>
            <dt>Cylinder comparison half-margin</dt>
            <dd>{number(hd(@source["mixing"]["clearance"]))} World extent</dd>
            <dt>Native Pan</dt><dd>Station 24 · −0.15 World extent · refused</dd>
            <dt>Groundward Selectioning Valve and LOCKINGS</dt>
            <dd>
              Registered valve station {coordinates(@source["mixing"]["valve"]["site"]["point"])}.
              Historical witness · incoming {valve(@source["mixing"]["valve"]["before"]["incoming"])} → {valve(
                @source["mixing"]["valve"]["at"]["incoming"]
              )}.
              Outgoing {valve(@source["mixing"]["valve"]["at"]["outgoing"])}. Consequential operation HELD here.
            </dd>
          <% end %>
        <% "alongside" -> %>
          <dt>Own Groundward Landinging</dt>
          <dd data-originating-landing={@side}>
            {coordinates(
              if @side == "A", do: @registration.landings.a, else: @registration.landings.b
            )}
          </dd>
          <dt>Originating HERE retained</dt><dd>{coordinates(@source["seats"][@side])}</dd>
          <dt>TWO with THREE · FOUR · FIVE</dt>
          <dd>Cross with SEAM · transverse Square · reciprocal Bearing</dd>
          <dt>COB B</dt><dd>Frozen reciprocal RE-STEP, down its own Landinging · PRETEND</dd>
      <% end %>
      <dt>Material source</dt>
      <dd>{@registration.material["term"]} · {@registration.material["turn"]}</dd>
      <dt>Consequential authority</dt><dd>{@registration.authority}</dd>
    </dl>
    """
  end

  defp valve(true), do: "open"
  defp valve(false), do: "closed"

  defp coordinates(point), do: Enum.map_join(point, ", ", &number/1)
  defp number(value), do: :erlang.float_to_binary(value * 1.0, decimals: 3)
end
