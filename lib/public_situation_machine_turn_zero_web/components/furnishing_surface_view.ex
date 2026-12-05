defmodule PublicSituationMachineTurnZeroWeb.FurnishingSurfaceView do
  use PublicSituationMachineTurnZeroWeb, :html

  alias PublicSituationMachineTurnZero.Architecture.{FurnishingSurface, TheatreStanding}

  attr :model, :map, required: true
  attr :primary, :boolean, required: true

  def table(assigns) do
    m = assigns.model
    s = m.state

    assigns =
      assign(assigns,
        squares: FurnishingSurface.squares(),
        extent_form: to_form(%{"value" => s[m.free]}, as: :extent),
        display: if(s["square"] in [2, 3] && m.preview, do: m.preview.surface, else: m.acquired),
        prospective?: s["square"] in [2, 3] && m.preview != nil,
        geometry: Jason.encode!(%{paths: m.paths, marks: m.marks, camera: m.marks["camera"]})
      )

    ~H"""
    <section
      id="re-surfacing-table"
      class="re-surfacing-table"
      aria-labelledby="surface-heading"
      data-square={@model.state["square"] + 1}
      data-turn={@model.current}
      data-phase={@model.posture}
      data-pair={@model.state["pair"]}
      data-order={@model.state["order"]}
      data-draft-digest={FurnishingSurface.digest(@model.state["text"])}
      data-ninth={Jason.encode!(@model.geometry.upper)}
      data-frame={Jason.encode!(@model.geometry)}
    >
      <h3 id="surface-heading">RE-Surfacing Table · Understage</h3>
      <nav class="surface-squares" aria-label="Grounding Squares">
        <button
          :for={{{ordinal, office, color}, i} <- Enum.with_index(@squares)}
          id={"surface-square-#{i + 1}"}
          type="button"
          style={"--square-color: #{color}"}
          phx-click="card-motor"
          phx-value-operation="surface_square"
          phx-value-index={i}
          aria-pressed={to_string(@model.state["square"] == i)}
          disabled={!@primary}
        >
          <span>{ordinal}</span><small>{office}</small>
        </button>
      </nav>

      <div
        class="surface-reading"
        id="surface-prospect"
        data-prospect={if(@model.preview, do: Jason.encode!(@model.preview.surface))}
        data-acquired={if(@model.acquired, do: Jason.encode!(@model.acquired))}
      >
        <p>
          <%= cond do %>
            <% @model.state["square"] == 3 && @prospective? -> %>
              <strong>FOUR · PRETENDING.</strong> Reciprocal Bearing Regarded FROM FIVE.
            <% @model.state["square"] == 2 -> %>
              <strong>THREE · RE-STEPPING.</strong> Prospective Table and Wall relation.
            <% @model.state["square"] == 1 -> %>
              <strong>TWO · READYINGMENTING.</strong> Fashioning at rest.
            <% true -> %>
              <strong>ONE · CLASPING.</strong> Inherited Standing at rest.
          <% end %>
        </p>
        <div :if={@model.state["square"] == 3 && @primary} class="diorama-actions">
          <button
            id="surface-re-step"
            type="button"
            phx-click="card-motor"
            phx-value-operation="surface_open"
            phx-value-token={@model.token}
            disabled={!@model.ready}
          >PRETEND RE-STEP from FOUR</button>
        </div>
        <p :if={@model.state["square"] in [2, 3] && @model.acquired}>
          <span class="surface-common">COMMON ONWARD</span> · acquired FOUR at TURN {@model.current}.
        </p>
      </div>

      <figure class="surface-preview" aria-label="The same Table, NINTH, Wall and reciprocal Bearing">
        <svg
          id="surface-finite"
          viewBox="100 76 400 400"
          role="img"
          aria-label="Finite signed Table and Wall"
        >
          <polyline
            :for={path <- @model.paths}
            points={points(path.points, @model.face)}
            stroke={path.color}
            data-office={path.office}
            stroke-dasharray={if path.office in ["five-regarding", "receiving", "pinning"], do: "6 4"}
          />
          <g
            :for={{id, at} <- @model.marks}
            data-breakpoint={id}
            transform={position(at, @model.face)}
          >
            <circle r="3" /><title>{id}</title>
          </g>
        </svg>
        <div
          id="surface-three"
          phx-hook="FurnishingSurface"
          phx-update="ignore"
          data-surface={@geometry}
        >
          <canvas aria-label="Three.js view of the registered Surfacings"></canvas>
          <span role="status" class="surface-renderer"></span>
          <button type="button" data-surface-view>Magnify / return to fixed frame</button>
        </div>
      </figure>

      <fieldset :if={@primary} class="surface-coordinate-pair">
        <legend>LOCK two Equalizable coordinates</legend>
        <button
          :for={
            {pair, label} <- [
              {"out-up", "OUT + UP"},
              {"up-across", "UP + ACROSS"},
              {"across-out", "ACROSS + OUT"}
            ]
          }
          id={"surface-lock-" <> pair}
          type="button"
          phx-click="card-motor"
          phx-value-operation="surface_pair"
          phx-value-pair={pair}
          aria-pressed={to_string(@model.state["pair"] == pair)}
        >{label}</button>
      </fieldset>
      <dl class="surface-extents">
        <div :for={axis <- ["out", "up", "across"]} data-axis={axis}>
          <dt>{String.upcase(axis)}</dt>
          <dd data-value={@model.state[axis]}>
            {number(@model.state[axis])} · {if(axis == @model.free, do: "free", else: "locked")}
          </dd>
        </div>
      </dl>
      <.form :if={@primary} id="surface-extent" for={@extent_form} phx-change="surface-extent">
        <input type="hidden" name="extent[axis]" value={@model.free} />
        <input type="hidden" name="extent[pair]" value={@model.state["pair"]} />
        <.input
          field={@extent_form[:value]}
          type="range"
          min="-1"
          max="1"
          step=".05"
          label={"Fashion " <> String.upcase(@model.free) <> " extent"}
          phx-debounce="100"
        />
      </.form>
      <div :if={@primary} class="diorama-actions" aria-label="Ordered particularization">
        <button
          :for={{order, label} <- [{"up-out", "UP, then OUT"}, {"out-up", "OUT, then UP"}]}
          id={"surface-order-" <> order}
          type="button"
          phx-click="card-motor"
          phx-value-operation="surface_order"
          phx-value-order={order}
          aria-pressed={to_string(@model.state["order"] == order)}
        >{label}</button>
      </div>

      <details id="surface-breakpoints" phx-mounted={JS.ignore_attributes("open")}>
        <summary>Crossings, receiving address and BOTH sides of the SEAM</summary>
        <dl class="theatre-readings">
          <%= for {key, label} <- [{"crossing", "Crossing"}, {"projectioning-cross", "Projectioning Cross"},
             {"bar", "SEAM"}, {"camera", "Invariant camera"}, {"aperture", "Aperture"}, {"fifth", "FIFTH"}, {"four", "FOUR"}, {"five", "FIVE"}],
             at = @model.marks[key] do %>
            <dt data-breakpoint={key}>{label}</dt><dd>{vector(at)}</dd>
          <% end %>
        </dl>
        <p :if={@display}>
          Receiving address {vector(@display["address"])}. Signed normal contribution THROUGH SEVEN {number(
            @display["depth"]
          )}.
        </p>
        <div :if={@primary} class="diorama-actions" aria-label="SEVEN interpolationing">
          <button
            :for={
              {step, label} <-
                Enum.with_index(["AT REST", "¼", "½", "¾", "Full"], fn label, i -> {i, label} end)
            }
            id={"surface-seven-#{step}"}
            type="button"
            phx-click="card-motor"
            phx-value-operation="surface_seven"
            phx-value-index={step}
            aria-pressed={to_string(@model.state["step"] == step)}
          >{label}</button>
        </div>
        <div :if={@primary} class="diorama-actions" aria-label="Shared bar pivot">
          <button
            :for={
              {i, label} <- [
                {-1, "Pivot toward HERE"},
                {0, "Return to SEAM"},
                {1, "Pivot OVER ACROSS"}
              ]
            }
            id={"surface-pivot-#{i}"}
            type="button"
            phx-click="card-motor"
            phx-value-operation="surface_pivot"
            phx-value-index={i}
            aria-pressed={to_string(@model.state["pivot"] == i)}
          >{label}</button>
        </div>
      </details>
    </section>
    """
  end

  defp points(pts, face),
    do:
      Enum.map_join(pts, " ", fn p ->
        TheatreStanding.screen(p, face) |> Tuple.to_list() |> Enum.join(",")
      end)

  defp position(point, face), do: "translate(#{points([point], face)})"

  defp number(n), do: :erlang.float_to_binary(n * 1.0, decimals: 4)
  defp vector(p), do: Enum.map_join(p, ", ", &number/1)
end
