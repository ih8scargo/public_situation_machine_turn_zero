defmodule PublicSituationMachineTurnZeroWeb.SoundingView do
  use PublicSituationMachineTurnZeroWeb, :html

  attr :reading, :map, required: true
  attr :operable, :boolean, required: true

  def account(assigns) do
    profile = assigns.reading["profile"]

    values =
      if profile, do: %{"hz" => profile["hz"], "level" => profile["level"] * 100}, else: %{}

    assigns =
      assign(assigns,
        profile: to_form(values, as: :sensory),
        vector: to_form(%{"point" => "0", "depth" => "0"}, as: :sensory)
      )

    ~H"""
    <section id="sounding-alongside" class="ordinary-upstanding-controls grid gap-4">
      <details id="sounding-controls" phx-mounted={JS.ignore_attributes("open")}>
        <summary>Sounding through SEVEN</summary>
        <div
          id="seventh-sounding"
          class="mt-3 flex flex-wrap items-center gap-2"
          phx-hook="SeventhSounding"
          phx-update="ignore"
          phx-mounted={
            JS.ignore_attributes([
              "data-audio",
              "data-nodes",
              "data-frequencies",
              "data-rendered-profile"
            ])
          }
          data-operable={to_string(@operable)}
          data-reading={Jason.encode!(Map.take(@reading, ~w(token profile sounding)))}
        >
          <button id="sounding-enable" type="button" disabled={!@operable}>Enable browser audio</button>
          <button id="sounding-mute" type="button" aria-pressed="false">Mute</button>
          <output id="sounding-playback" role="status">Quiet</output>
        </div>
        <.form
          :if={@operable}
          for={@profile}
          id="sounding-profile"
          class="grid items-end gap-3 sm:grid-cols-[1fr_1fr_auto]"
          phx-submit="sounding-affordance"
        >
          <input type="hidden" name="action" value="profile" />
          <input type="hidden" name="token" value={@reading["token"]} />
          <.input
            field={@profile[:hz]}
            id="sounding-hertz"
            type="number"
            label="SIX reference (Hz)"
            min="80"
            max="880"
            required
          />
          <.input
            field={@profile[:level]}
            id="sounding-level"
            type="number"
            label="Level (0–10)"
            min="0"
            max="10"
            required
          />
          <button type="submit">Appoint tone</button>
        </.form>
        <div :if={@operable} class="flex flex-wrap gap-2">
          <button
            :for={lock <- ["from", "toward"]}
            id={"sounding-lock-" <> lock}
            type="button"
            phx-click="responsive-control"
            phx-value-operation="curvature-lock"
            phx-value-reference={lock}
          >{String.upcase(lock)} lock</button>
          <button
            :for={
              {id, label} <- [
                {"bar", "Elect Bar FOR Sounding"},
                {"gauge", "Elect Gauge FOR Sounding"}
              ]
            }
            id={"sounding-elect-" <> id}
            type="button"
            phx-click="sounding-affordance"
            phx-value-action="sound"
            phx-value-token={@reading["token"]}
            phx-value-source={id}
          >{label}</button>
          <button
            id="sounding-release"
            type="button"
            phx-click="sounding-affordance"
            phx-value-action="release"
          >Release Sounding</button>
        </div>
        <dl>
          <div :for={{id, comparison} <- Enum.sort(@reading["sounding"]["mappings"])} :if={comparison}>
            <dt>{if(id == "bar", do: "Bar", else: "Acquired Gauge")} · inverse length</dt>
            <dd>
              SIX {Float.round(comparison["chord"] * 1.0, 6)} · prospective ratio {Float.round(
                comparison["ratio"],
                6
              )}
            </dd>
          </div>
        </dl>
      </details>
      <details id="table-plane-controls" phx-mounted={JS.ignore_attributes("open")}>
        <summary>Table plane and Jacket</summary>
        <div
          id="seventh-table-plane"
          phx-hook="TablePlaneRegarding"
          phx-update="ignore"
          phx-mounted={
            JS.ignore_attributes([
              "data-projects",
              "data-native-length",
              "data-intersections",
              "data-drawn-points",
              "data-hit",
              "data-shimmer-seed",
              "data-shimmer-sample"
            ])
          }
          data-reading={Jason.encode!(Map.take(@reading, ~w(token table vector shimmer jacket)))}
          data-operable={to_string(@operable)}
        >
          <canvas
            id="table-regarding-canvas"
            width="420"
            height="300"
            class="mx-auto block max-w-full touch-manipulation"
            aria-label="Registered Table plane contour and Jacket stitch comparisons"
          ></canvas>
          <output id="table-plane-status" role="status">Table chart preview</output>
        </div>
        <p>
          Elect a contour vertex, then a proposed point. Mounted Table Fashioning requires a registered target.
        </p>
        <button
          id="cage-still"
          type="button"
          phx-click="sounding-affordance"
          phx-value-action="still"
          aria-pressed={to_string(@reading["shimmer"]["still"])}
        >Still Regarding</button>
        <.form
          :if={@operable}
          for={@vector}
          id="table-vector-proposal"
          class="grid items-end gap-3 sm:grid-cols-3"
          phx-submit="sounding-affordance"
        >
          <input type="hidden" name="action" value="vector" />
          <input type="hidden" name="token" value={@reading["token"]} />
          <input type="hidden" name="sensory[depth]" value="0" />
          <.input
            field={@vector[:point]}
            id="table-vector-point"
            type="select"
            label="Contour vertex"
            options={Enum.map(0..3, &{"Vertex #{&1 + 1}", &1})}
          />
          <.input
            field={@vector[:x]}
            id="table-vector-x"
            type="number"
            label="Local U"
            min="-4"
            max="4"
            step="any"
            required
          />
          <.input
            field={@vector[:y]}
            id="table-vector-y"
            type="number"
            label="Local V"
            min="-4"
            max="4"
            step="any"
            required
          />
          <div class="flex flex-wrap gap-2 sm:col-span-3">
            <button type="submit">Propose at the Table</button>
            <button
              id="table-vector-cancel"
              type="button"
              phx-click="sounding-affordance"
              phx-value-action="cancel-vector"
            >Cancel proposal</button>
          </div>
        </.form>
        <ul id="jacket-stitches">
          <li
            :for={
              stitch <- @reading["jacket"]["acquired"] ++ List.wrap(@reading["jacket"]["prospect"])
            }
            data-stitch={stitch["id"]}
          >
            TURN {stitch["turn"]} · {stitch["disposition"]}
            <button
              :if={@operable && @reading["context"]["draftDigest"]}
              id={"sounding-attend-" <> to_string(stitch["turn"])}
              type="button"
              phx-click="sounding-attention"
              phx-value-target={stitch["id"]}
              phx-value-revision={@reading["context"]["draftDigest"]}
            >Direct Lanterning</button>
          </li>
        </ul>
        <p :if={@reading["lanterning"]["attention"]} id="sounding-lantern-target">
          Lanterning · TURN {@reading["lanterning"]["attention"]["selected"]["target"]["turn"]}
        </p>
      </details>
      <p
        :if={@reading["last"]}
        id="sounding-disposition"
        role="status"
        data-office={@reading["last"]["office"]}
        data-status={@reading["last"]["status"]}
      >
        {@reading["last"]["office"]} · {@reading["last"]["status"]} {@reading["last"]["refusal"]}
      </p>
      <p :if={@reading["vector"]} id="table-prospective-standing">
        Prospective comparison · {@reading["vector"]["refusal"]}
      </p>
    </section>
    """
  end
end
