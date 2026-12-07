defmodule PublicSituationMachineTurnZeroWeb.DioramaCourseView do
  use PublicSituationMachineTurnZeroWeb, :html

  alias PublicSituationMachineTurnZero.Architecture.{CardMotor, CardThreshold, ResponsiveApproach}

  alias PublicSituationMachineTurnZeroWeb.{
    CardMotorView,
    ClaspedPassageView,
    ContinuityView,
    TraversalingPurchaseView
  }

  attr :state, :map, required: true
  attr :responsive, :map, required: true
  attr :folder, :map, required: true
  attr :side, :string, required: true
  attr :reading, :string, default: nil
  attr :cabinet, :map, default: nil
  attr :turn_index, :integer, default: nil
  attr :objection, :any, default: nil
  attr :filing, :map, required: true
  attr :region, :atom, values: [:perch, :consoling, :groundward], required: true

  def controls(assigns) do
    assigns =
      assign(assigns,
        read: CardMotor.view(assigns.state, assigns.side),
        room: assigns.responsive.locality,
        rooming: assigns.state["rooming"],
        piece: CardMotor.rooming_piece(assigns.state),
        track: CardMotor.groundward_track(assigns.state, assigns.folder),
        selected_door:
          Enum.find(ResponsiveApproach.doors(assigns.responsive), fn door ->
            door["id"] == assigns.responsive.locality
          end),
        cylinder: ResponsiveApproach.source()["cylinder"],
        questions: CardThreshold.questions(),
        naming_form: to_form(%{"name" => ""}, as: :rooming),
        material_form: to_form(%{"text" => ""}, as: :inscription)
      )

    ~H"""
    <div :if={@region == :perch} class="diorama-heading" data-diorama-controls>
      <div>
        <span class="diorama-kicker">{if(@room,
          do: "STANDING FROM WITHIN · PRETEND",
          else: "GO ALONG WITH THE COB"
        )}</span>
        <strong id="diorama-standing" data-location={@room || "gallery"}>
          {if(@room, do: @room, else: "ROUNDABOUT Gallery")}
        </strong>
        <span :if={@state["developed_pretend"]} id="diorama-developed-standing">Developed PRETEND</span>
        <span :if={@room == "ROOMING/01" && @rooming} id="diorama-room-name">{@rooming["name"]}</span>
      </div>
      <div class="diorama-actions">
        <button
          :if={@room}
          id="diorama-return"
          type="button"
          phx-click="responsive-control"
          phx-value-operation="return"
          aria-label="Return to ROUNDABOUT Gallery"
        >
          <.icon name="hero-arrow-uturn-left" class="size-4" /> Return
        </button>
        <button
          id="diorama-cards"
          type="button"
          phx-click="diorama-reading"
          phx-value-office="cards"
          aria-expanded={to_string(@reading == "cards")}
          data-thing={@read.card["address"]}
        >Card · {@read.card["title"]}</button>
        <button
          :if={@state["developed_pretend"] == true}
          id="diorama-theatre"
          type="button"
          phx-click="diorama-reading"
          phx-value-office="theatre"
          aria-expanded={to_string(@reading == "theatre")}
        >Surfacing Table</button>
        <button
          :if={@state["developed_pretend"] == true}
          id="diorama-clasped"
          type="button"
          phx-click="diorama-reading"
          phx-value-office="clasped"
          aria-expanded={to_string(@reading == "clasped")}
        >CLASPED passage</button>
        <button
          id="diorama-purchase"
          type="button"
          phx-click="diorama-reading"
          phx-value-office="purchase"
          aria-expanded={to_string(@reading == "purchase")}
          data-thing="re-stepping-motor"
        >RE-STEP</button>
      </div>
    </div>

    <section
      :if={@region == :perch && is_nil(@reading)}
      class="shellhouse-perch-regarding"
      data-diorama-controls
    >
      <ContinuityView.stage_gauge :if={@responsive.table_tilt > 0} cards={@state} side={@side} />
      <div :if={!@room} class="diorama-gallery-controls">
        <div class="diorama-actions" aria-label="ROUNDABOUT Regarding">
          <button
            id="diorama-round-left"
            type="button"
            phx-click="responsive-control"
            phx-value-operation="regard-toward-xt"
            aria-label="Regard TOWARD XT"
          ><.icon name="hero-arrow-left" class="size-4" /></button>
          <button
            id="diorama-round-right"
            type="button"
            phx-click="responsive-control"
            phx-value-operation="regard-toward-yt"
            aria-label="Regard TOWARD YT"
          ><.icon name="hero-arrow-right" class="size-4" /></button>
          <button
            id="diorama-near"
            type="button"
            phx-click="responsive-control"
            phx-value-operation="near"
          >Draw near</button>
        </div>
        <span>Move the Cross Handle or elect a Door.</span>
      </div>
    </section>

    <section :if={@region == :groundward} class="shellhouse-groundward-filing" data-diorama-controls>
      <div class="diorama-actions">
        <button
          :if={PublicSituationMachineTurnZero.Grounding.Cabinet.enabled?()}
          id="diorama-cabinet"
          type="button"
          phx-click="diorama-reading"
          phx-value-office="cabinet"
          data-thing="groundward-file"
          aria-expanded={to_string(@reading == "cabinet")}
        >Groundward File</button>
      </div>

      <div
        :if={@room == "ROOMING/01" && is_nil(@reading)}
        id="diorama-furnishing"
        class="diorama-furnishing"
      >
        <div
          :if={@piece}
          id="diorama-table-material"
          data-source={@piece["source"]}
          data-material={@piece["id"]}
        >
          <span>UP UPON the Table</span>
          <p>{@piece["text"]}</p>
        </div>
        <p
          :if={@piece && @piece["furnishing"]}
          id="diorama-furnishing-course"
          data-via={@piece["furnishing"]["via"]}
          data-turn={@piece["furnishing"]["turn"]}
        >
          HERE Square · OUT-Reading-Menting · Groundward TOWARD Situationing Stage · Prospective PRETEND
        </p>
        <div
          :if={@side == "A"}
          id="diorama-cob-exchange"
          class="diorama-cob-exchange"
          data-affordment="responsive-cob"
        >
          <.icon name="hero-chat-bubble-oval-left" class="size-4" />
          <div>
            <.form :if={!@rooming} for={@naming_form} id="diorama-naming" phx-submit="diorama-rooming">
              <label for="rooming_name">{@questions["rooming"]}</label>
              <div class="diorama-form-row">
                <.input
                  field={@naming_form[:name]}
                  type="text"
                  maxlength="480"
                  required
                  autocomplete="off"
                />
                <button type="submit">Name ROOMING</button>
              </div>
            </.form>
            <.form
              :if={@rooming}
              for={@material_form}
              id="diorama-fashioning"
              data-office="Groundward Fashioning Surface"
              phx-submit="diorama-fashion"
            >
              <label for="inscription_text">Groundward Fashioning · {@questions["pocketing"]}</label>
              <div class="diorama-form-row">
                <.input
                  field={@material_form[:text]}
                  type="textarea"
                  rows="2"
                  maxlength="4096"
                  required
                />
                <button type="submit">Fashion</button>
              </div>
            </.form>
          </div>
        </div>
      </div>

      <div :if={@room} class="diorama-actions diorama-room-actions">
        <button
          id="diorama-groundward"
          type="button"
          phx-click="diorama-reading"
          phx-value-office="track"
        >
          <.icon name="hero-arrow-down" class="size-4" /> Groundward
        </button>
        <button
          id="diorama-door-comparison"
          type="button"
          phx-click="diorama-reading"
          phx-value-office="door"
        >
          Regard Door and Landinging
        </button>
      </div>
      <p :if={@objection} class="diorama-objection" role="status">{@objection}</p>
    </section>

    <section
      :if={
        (@region == :consoling && @reading in ["cards", "door", "surfaces", "purchase", "clasped"]) ||
          (@region == :groundward && @reading in ["track", "cabinet"])
      }
      id="diorama-reading"
      class="diorama-reading"
      data-office={@reading}
      data-diorama-controls
    >
      <header>
        <span class="diorama-kicker">OUT-Reading-Menting</span>
        <button
          id="diorama-reading-close"
          type="button"
          phx-click="diorama-reading"
          phx-value-office="close"
          aria-label="Return to this Regarding"
        >
          <.icon name="hero-x-mark" class="size-4" />
        </button>
      </header>

      <ClaspedPassageView.reading
        :if={@reading == "clasped" && @state["developed_pretend"] == true}
        state={@state}
        side={@side}
        objection={@objection}
      />

      <TraversalingPurchaseView.regarding
        :if={@reading == "purchase"}
        state={@state}
        side={@side}
        objection={@objection}
      />

      <div :if={@reading == "cards"} id="diorama-card-reading" data-face={@read.card["id"]}>
        <h2>{@read.card["title"]}</h2>
        <p>{@read.card["office"]} · {@read.card["address"]}</p>
        <CardMotorView.panel
          state={@state}
          side={@side}
          folder={@folder}
          filing={@filing}
          objection={@objection}
          diorama={true}
        />
        <details id="diorama-understage" phx-mounted={JS.ignore_attributes("open")}>
          <summary>Pull down the UNDERSTAGE Rail Line</summary>
          <ContinuityView.rail
            cards={@state}
            side={@side}
            index={@turn_index}
          />
        </details>
      </div>

      <div
        :if={@reading == "door" && @selected_door}
        id="diorama-door-reading"
        data-source={@selected_door["source"]}
      >
        <h2>Door {String.slice(@selected_door["id"], -2, 2)} and its Landinging</h2>
        <p>FROM OUT OF THE GROUND FROM HERE</p>
        <p>
          Same native jamb, signed bearing and threshold. The lit Landinging retains its earlier source address.
        </p>
        <p>PRETEND arrival · Occupied passage HELD</p>
      </div>

      <div :if={@reading == "track"} id="diorama-ground-reading">
        <h2>DOWN UNDER · Groundward</h2>
        <p :if={!@track}>No authored String at this ROOMING yet.</p>
        <details :if={@track} id="diorama-dirt-track" data-occasion={@track.occasion}>
          <summary>Regard the fashioned String’s Dirt Track</summary>
          <dl>
            <dt>FROM File · GROUNDING EN-STANDING-MENTING</dt><dd>{@track.from}</dd>
            <dt>TOWARD File · authored PRETEND String</dt><dd>{@track.toward}</dd>
            <dt>Originating HERE HERE</dt><dd>{Enum.join(@track.place, ", ")}</dd>
            <dt>Source and registered occasion</dt><dd>
              {@track.source["entry"] || @track.source["path"]} · {@track.occasion}
            </dd>
            <dt>interim Head</dt><dd>{@track.head}</dd>
            <dt>interim interim Tail</dt><dd>{@track.tail} · prospective Reservationing</dd>
          </dl>
        </details>
      </div>

      <div :if={@reading == "cabinet"} id="diorama-groundward-cabinet">
        <h2>Groundward File</h2>
        <p :if={@objection} role="status">{@objection}</p>
        <div :if={@cabinet} id="diorama-cabinet-register" data-register={@cabinet.register}>
          <p>{@cabinet.folder}</p>
          <div :if={@side == "A"} class="diorama-actions">
            <button
              :if={@piece && !@piece["ordinaryTable"]}
              id="diorama-preserve-string"
              type="button"
              phx-click="diorama-cabinet"
              phx-value-action="preserve"
              phx-value-reference={@piece["id"]}
            >Preserve exact String</button>
            <button
              id="diorama-consent"
              type="button"
              phx-click="diorama-cabinet"
              phx-value-action="consent"
              aria-pressed={to_string(@cabinet.consent)}
            >Consent to private Regarding</button>
            <button
              id="diorama-reciprocal-holding"
              type="button"
              phx-click="diorama-cabinet"
              phx-value-action="ground"
              phx-value-scope={@cabinet.receiver}
            >Regard {@cabinet.receiver} Holding</button>
          </div>
          <ContinuityView.desk desk={@cabinet.desk} />
          <section id="mouthing-correspondencing" aria-label="Observationing Harbor Correspondencing">
            <details
              :for={offer <- @cabinet.mouthing}
              open={outing_open?(@cabinet[:outing], offer.file["reference"])}
              id={"mouthing-file-" <> offer.file["reference"] <> "-" <> offer.toward}
              data-reference={offer.file["reference"]}
              data-holding={offer.file["holding"]}
              data-toward={offer.toward}
              data-gauge={Jason.encode!(offer.gauge && offer.gauge[@side])}
              data-orientation={Jason.encode!(offer.orientation[@side])}
              data-digest={offer.file["digest"]}
            >
              <summary>FOR CORRESPONDENCING · {offer.direction} · TURN {offer.file["turn"]}</summary>
              <dl>
                <dt>Groundward Standings</dt>
                <dd>{offer.file["holding"]} TOWARD {offer.toward}</dd>
                <dt>File Relationing</dt><dd>{offer.origin} → {offer.filing}</dd>
              </dl>
              <pre>{offer.text}</pre>
              <button
                :if={@side == "A" && offer.direction == "TOWARD HERE" && offer.gauge}
                id={"regard-horn-" <> offer.file["reference"]}
                type="button"
                phx-click="card-motor"
                phx-value-operation="elect_horn_tunneling"
                phx-value-reference={offer.file["reference"]}
              >Regard this incoming Horn FOR TUNNELING</button>
              <div :if={offer.direction == "TOWARD HERE"} class="diorama-actions">
                <button
                  type="button"
                  phx-click="diorama-cabinet"
                  phx-value-action="outing"
                  phx-value-reference={offer.file["reference"]}
                >Regard the registered section</button>
                <%= case {offer.file["reference"], @cabinet[:outing]} do %>
                  <% {reference, {reference, {:error, refusal}}} -> %>
                    <p id="outing-projection-refusal" role="status">{refusal}</p>
                  <% {reference, {reference, {:ok, projection}}} -> %>
                    <div id="outing-projection-reading" data-reading={Jason.encode!(projection)}>
                      <p>OUTING AMONG WITH Projectioning · Face {projection["face"]}</p>
                      <button
                        :for={
                          {direction, label} <- [
                            {"left", "Regard toward XT"},
                            {"right", "Regard toward YT"}
                          ]
                        }
                        type="button"
                        phx-click="diorama-cabinet"
                        phx-value-action="outing"
                        phx-value-reference={reference}
                        phx-value-regarding={direction}
                      >{label}</button>
                      <svg
                        viewBox="-1 -1 2 2"
                        class="w-full max-w-48"
                        aria-label="THE OUTING AMONG WITH PROJECTIONING TOWARD ITS STANDING, STANDING OUTWARD FROM HERE IN ITS TRANSVERSE BEARING FOR REGARDING FOR THIS ONE CONSTITUTIONING HUMAN."
                      >
                        <polygon
                          :if={projection["cap"]["visible"]}
                          id="outing-visible-cap"
                          points={projected_points(projection["cap"]["vertices"])}
                          class="outing-cap"
                        />
                        <polyline
                          :if={
                            projection["mark"] &&
                              Enum.all?(projection["mark"]["readback"], & &1["visible"])
                          }
                          id="outing-oriented-mark"
                          data-letter={projection["mark"]["letter"]}
                          points={projected_points(projection["mark"]["readback"])}
                          class="outing-mark"
                        />
                        <g
                          :for={{office, %{"projection" => [x, y]}} <- projection["toes"]}
                          aria-label={office <> " Toe"}
                        >
                          <circle cx={x} cy={-y} r="0.025" fill="currentColor" />
                          <text x={x} y={-y - 0.05} font-size="0.085">{office} Toe</text>
                        </g>
                      </svg>
                      <p :if={Enum.all?(projection["points"], &(!&1["visible"]))}>
                        The selected face is outside the visible receiver section.
                      </p>
                    </div>
                  <% _ -> %>
                <% end %>
              </div>
              <details
                :for={entry <- offer.traversaling}
                id={"horn-traversaling-#{offer.file["reference"]}-#{entry["turn"]}"}
                data-horn-return={Jason.encode!(entry["senderRegarding"])}
              >
                <summary>Receiving COB · YT TOWARD YT · TURN {entry["turn"]}</summary>
                <p>
                  Furnishing Tail FROM {Jason.encode!(hd(entry["senderRegarding"]["ytTowardYt"]))}
                </p>
                <p>Reciprocal COB path {Jason.encode!(entry["senderRegarding"]["alongYt"])}</p>
              </details>
              <%= if offer.gauge do %>
                <h3>
                  THIS ONE OSCILLATIONING AIRINESS GAUGE FROM THE MOUTHING OF THIS ONE OBSERVATIONING HARBOR FROM HERE
                </h3>
                <dl>
                  <dt>Tongue</dt>
                  <dd>
                    SIX chord {Float.round(offer.gauge[@side]["tongue"]["chord"], 9)} · developed {Float.round(
                      offer.gauge[@side]["tongue"]["developed"],
                      9
                    )}
                  </dd>
                  <dt>SEVENTH sampled remainder</dt>
                  <dd>{Float.round(offer.gauge[@side]["segmentation"]["available"], 9)}</dd>
                  <dt>Horn-to-Tongue station residual</dt>
                  <dd>{Float.round(offer.gauge[@side]["stationResidual"], 9)}</dd>
                </dl>
              <% else %>
                <p>Gauge curvature awaits a nonzero registered chord on this pathway.</p>
              <% end %>
            </details>
          </section>
          <p :if={@cabinet.files == []}>This Holding has no registered material files.</p>
          <details
            :for={file <- @cabinet.files}
            id={"diorama-cabinet-file-" <> file.entry["reference"]}
            data-reference={file.entry["reference"]}
            data-digest={file.entry["digest"]}
            data-turn={file.entry["turn"]}
            data-status={file.status}
            data-received-at={file.entry["receivedAt"]}
            data-horn-tail={Jason.encode!(get_in(file.material, ["tail", "hornAddress"]))}
          >
            <summary>{file.entry["material"]} · {file.status}</summary>
            <dl>
              <dt>POINTER TO THE POINTER</dt><dd>{file.entry["reference"]}</dd>
              <dt>Actual folder</dt><dd>{file.entry["directory"]}</dd>
              <dt>Actual file</dt><dd>{file.entry["file"]}</dd>
              <dt>Originating Holding / TURN</dt><dd>
                {file.entry["holding"]} / {file.entry["turn"]}
              </dd>
              <dt :if={file.material}>Via</dt><dd :if={file.material}>{file.material["via"]}</dd>
              <dt :if={file.material}>Dirt Track</dt><dd :if={file.material}>
                {file.material["dirt"]["from"]} → {file.material["dirt"]["toward"]}
              </dd>
            </dl>
            <pre :if={file.material && file.material["text"] != "G"}>{file.material["text"]}</pre>
            <svg
              :if={file.material && file.material["text"] == "G"}
              viewBox="0 0 64 48"
              class="h-12 w-16"
              role="img"
              aria-label="Authored letter G"
              data-material={file.entry["material"]}
              data-orientation={Jason.encode!(file.entry["orientation"] || %{"face" => "A"})}
            >
              <text x="22" y="37" font-size="36" fill="currentColor">G</text>
            </svg>
            <p :if={file.entry["receivedAt"]}>{file.entry["seam"]}</p>
            <button
              :if={
                @side == "A" && @cabinet.ready && !file.entry["receivedAt"] &&
                  file.status == :verified && file.entry["turn"] > 0
              }
              id={"diorama-horn-" <> file.entry["reference"]}
              type="button"
              phx-click="diorama-cabinet"
              phx-value-action="horn"
              phx-value-reference={file.entry["reference"]}
            >Sound the RESOUNDING HORN</button>
          </details>
        </div>
      </div>

      <div :if={@reading == "surfaces"}>
        <h2>{if(@room, do: @room, else: "ROUNDABOUT Gallery")}</h2>
        <p>HERE · PRESENT Standing</p>
        <p>
          Stage Apron · Groundward filing {if(@track, do: "holds a PRETEND String", else: "ready")}
        </p>
      </div>
    </section>
    """
  end

  defp outing_open?({reference, _}, reference), do: true
  defp outing_open?(_, _), do: false

  defp projected_points(readings) do
    Enum.map_join(readings, " ", fn %{"projection" => [x, y]} -> "#{x},#{-y}" end)
  end
end
