defmodule PublicSituationMachineTurnZeroWeb.UpstandingView do
  use PublicSituationMachineTurnZeroWeb, :html

  alias PublicSituationMachineTurnZero.Grounding.SteeringAccount

  attr :reading, :map, required: true

  def controls(assigns) do
    form = to_form(%{"extent" => get_in(assigns.reading, ["gauge", "entered"])}, as: :gauge)
    assigns = assign(assigns, :form, form)

    ~H"""
    <section
      :if={@reading["active"] || @reading["refusal"]}
      id="ordinary-upstanding-controls"
      class="ordinary-upstanding-controls"
      aria-label="Reciprocal taking-hold"
    >
      <p :if={@reading["refusal"]} id="ordinary-upstanding-refusal" role="status">
        {@reading["refusal"]}
      </p>
      <div :if={@reading["active"]}>
        <p id="ordinary-crossing-disposition" role="status">
          {@reading["crossing"]["qualification"]}
        </p>
        <div class="diorama-actions">
          <button
            :for={face <- ["A", "B"]}
            id={"upstanding-view-#{face}"}
            type="button"
            phx-click="upstanding"
            phx-value-action="face"
            phx-value-face={face}
            aria-pressed={to_string(@reading["face"] == face)}
          >View {face}</button>
          <button
            id="upstanding-return"
            type="button"
            phx-click="upstanding"
            phx-value-action="return"
          >
            Return from PINNING
          </button>
          <button
            id="upstanding-interpolate"
            type="button"
            phx-click="upstanding"
            phx-value-action="interpolate"
            phx-value-sample={if(@reading["interpolation"], do: "native", else: "midpoint")}
            aria-pressed={to_string(@reading["interpolation"] != nil)}
          >{if @reading["interpolation"],
            do: "Return to acquired view",
            else: "Regard SEVENTH midpoint"}</button>
          <button
            id="upstanding-elect-wedging"
            type="button"
            phx-click="upstanding"
            phx-value-action="elect"
            phx-value-wedging="SEVEN"
            aria-pressed={to_string(@reading["gauge"] != nil)}
          >Elect SEVEN WEDGING</button>
        </div>
        <.form
          :if={@reading["gauge"]}
          for={@form}
          id="ordinary-out-by"
          phx-submit="upstanding-gauge"
        >
          <.input field={@form[:extent]} type="text" inputmode="decimal" label="OUT BY THIS MUCH" />
          <p id="ordinary-gauge-bounds">
            0 to {@reading["gauge"]["available"]} native extent
          </p>
          <button id="ordinary-gauge-apply" type="submit">Furnish extent</button>
        </.form>
      </div>
    </section>
    """
  end

  attr :reading, :map, required: true
  attr :model, :map, required: true

  def geometry(assigns) do
    ~H"""
    <g id="ordinary-upstanding" data-reading={Jason.encode!(@reading)} data-face={@reading["face"]}>
      <g :if={@reading["active"]} class="fifth-reciprocal" aria-label={@reading["orientation"]}>
        <polyline id="upstanding-table" points={points(@model.table)} />
        <polygon id="upstanding-crossing" points={points(@model.crossing)} />
        <polygon
          :for={{face, index} <- Enum.with_index(@model.material)}
          id={"upstanding-material-cap-#{index}"}
          points={points(face)}
        />
        <circle :for={[x, y] <- @model.toes} cx={x} cy={y} r="2.5" />
        <polygon
          :if={@model.cob}
          id="civic-square-cob"
          data-cob={@model.cob_identity}
          data-morphology="square"
          data-regarding="En-Vizionizing"
          points={points(@model.cob)}
        />
        <polyline :if={@model.path != []} id="ordinary-cob-traversaling" points={points(@model.path)} />
      </g>
      <circle
        id="ordinary-over-across-pinning"
        cx={hd(@model.pin)}
        cy={List.last(@model.pin)}
        r="11"
        role="button"
        tabindex="0"
        aria-label="Take hold of PINNING OVER ACROSS"
        aria-pressed={to_string(@reading["active"])}
        data-upstanding-grip={@reading["token"]}
      >
        <title>Take hold of PINNING OVER ACROSS</title>
      </circle>
    </g>
    """
  end

  attr :account, :any, default: nil
  attr :contemporary, :boolean, default: false

  def steering(assigns) do
    registry = Map.fetch!(SteeringAccount.registries(), SteeringAccount.contemporary_schema())

    assigns =
      assign(assigns,
        form: to_form(%{"location" => "primary"}, as: :steering),
        contemporary_offices: [registry.resources, registry.relations, registry.standing]
      )

    ~H"""
    <details id="steering-groundward" class="ordinary-upstanding-controls" open={@account != nil}>
      <summary>Groundward · Steering AT REST</summary>
      <button type="button" id="steering-read" phx-click="steering-snapshot">
        Read this locality
      </button>
      <button
        :if={@contemporary}
        type="button"
        id="steering-read-contemporary"
        phx-click="steering-snapshot"
        phx-value-format="contemporary"
      >
        Read the contemporary Groundward offices
      </button>
      <%= case @account do %>
        <% {:snapshot, {:ok, files}} -> %>
          <div id="steering-account">
            <details :for={{office, csv} <- Enum.sort(files)} id={"steering-" <> office}>
              <summary>{office}.csv</summary>
              <a
                id={"steering-download-" <> office}
                href={"data:text/csv;base64," <> Base.encode64(csv)}
                download={office <> ".csv"}
              >Download</a>
              <pre class="overflow-x-auto">{csv}</pre>
            </details>
          </div>
        <% {:return, {:ok, standing}} -> %>
          <p id="steering-return" data-standing={Jason.encode!(standing)} role="status">
            Exact Steering Standing recovered · TURN {standing["identity"]["turn"]}
          </p>
          <p
            :if={Enum.any?(standing["unavailableSensoryResources"] || [])}
            id="steering-optional-resources"
          >
            Optional sensory resources unavailable · {Enum.join(
              standing["unavailableSensoryResources"],
              " · "
            )}
          </p>
        <% {_, {:error, reason}} -> %>
          <p id="steering-refusal" role="status">{reason}</p>
        <% nil -> %>
      <% end %>
      <.form for={@form} id="steering-furnish" phx-submit="steering-restore">
        <.input
          field={@form[:location]}
          type="select"
          label="Resource locality"
          options={[{"Primary", "primary"}, {"Alternate", "alternate"}]}
        />
        <.input
          :for={office <- [:furnishments, :relationings, :standing]}
          field={@form[office]}
          type="textarea"
          label={Atom.to_string(office) <> ".csv"}
        />
        <button id="steering-submit" type="submit">Furnish for exact Return</button>
      </.form>
      <details :if={@contemporary} id="steering-contemporary-return">
        <summary>Return through the contemporary Groundward offices</summary>
        <.form for={@form} id="steering-furnish-contemporary" phx-submit="steering-restore">
          <.input
            id="steering_contemporary_location"
            field={@form[:location]}
            type="select"
            label="Resource locality"
            options={[{"Primary", "primary"}, {"Alternate", "alternate"}]}
          />
          <.input
            :for={office <- @contemporary_offices}
            field={@form[office]}
            type="textarea"
            label={office <> ".csv"}
          />
          <button id="steering-submit-contemporary" type="submit">Furnish for exact Return</button>
        </.form>
      </details>
    </details>
    """
  end

  defp points(list), do: PublicSituationMachineTurnZero.Architecture.CivicInstrument.points(list)
end
