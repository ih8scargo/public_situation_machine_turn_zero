defmodule PublicSituationMachineTurnZeroWeb.DioramaAtRestLive do
  use PublicSituationMachineTurnZeroWeb, :live_view

  alias PublicSituationMachineTurnZero.Floatationing.{
    Commissioning90544,
    Diorama,
    Storybooking,
    StorybookingStaging
  }

  alias PublicSituationMachineTurnZero.Workshop.GeometryExploration

  @impl true
  def mount(params, session, socket) do
    if socket.assigns.live_action == :index and params["inspection"] != "1" do
      shell =
        if params["presentation"] == "round-zero" do
          %{shell?: true, toy_box?: false}
        else
          world = Diorama.build()

          %{
            shell?: true,
            toy_box?: true,
            toy_box_source:
              Jason.encode!(%{
                eight: world.eight,
                six: world.six,
                seventh: Map.take(world.seventh, [:low_margin, :high_margin]),
                bunting: world.bunting.stations,
                monitor: Enum.find(world.stock, &(&1.id == "cb:monitor")),
                seat: Enum.find(world.stock, &(&1.id == "cb:seat-back")),
                one: List.last(world.fixed.zero_one),
                eye: world.cab.eye,
                seated_circle:
                  Enum.find(GeometryExploration.references(), &(&1.id == "human-circle")).points,
                world: world.digest
              })
          }
        end

      {:ok, assign(socket, Map.put(shell, :page_title, "The Public Situation Machine"))}
    else
      mount_inspection(session, socket)
    end
  end

  defp mount_inspection(%{"storybooking_id" => browser_id}, socket) do
    world = Diorama.build()
    registration = Storybooking.registration(world, Commissioning90544.witness())
    story = Storybooking.new(registration, StorybookingStaging.fetch(browser_id))

    {:ok,
     assign(socket,
       shell?: false,
       page_title: "Diorama at Rest",
       engineering?: socket.assigns.live_action == :engineering,
       world: Jason.encode!(world),
       world_digest: world.digest,
       story: story,
       story_browser: browser_id,
       story_seed: Jason.encode!(%{registration: registration, state: Storybooking.read(story)}),
       slate_form: to_form(%{"text" => ""}, as: :slate),
       comparisons: Commissioning90544.encoded(),
       wedges: world.inspection.wedges,
       groundward:
         Jason.encode!(%{
           revision: GeometryExploration.version(),
           references:
             Enum.filter(
               GeometryExploration.references(),
               &(&1.id in ["HERE", "NEXT", "human-circle"])
             )
         }),
       address: to_form(%{"x" => "5", "y" => "6", "z" => "7"}, as: :address)
     )}
  end

  @impl true
  def handle_event("storybooking", _params, %{assigns: %{shell?: true}} = socket) do
    {:reply, %{status: :error}, socket}
  end

  def handle_event("storybooking", %{"action" => "sync"}, socket) do
    {:reply, %{status: :ok, state: Storybooking.read(socket.assigns.story)}, socket}
  end

  def handle_event("storybooking", %{"action" => action, "revision" => revision} = params, socket) do
    command =
      case {action, params} do
        {"near", %{"source" => id, "point" => point, "source_revision" => source_revision}} ->
          {:near, id, point, source_revision}

        {"crossing", %{"source" => id, "point" => point, "source_revision" => source_revision}} ->
          {:crossing, id, point, source_revision}

        {"hold_slate", %{"source" => id, "source_revision" => source_revision}} ->
          {:hold_slate, id, source_revision}

        {"seal", %{"text" => text}} ->
          {:seal, text, &StorybookingStaging.save(socket.assigns.story_browser, &1, &2)}

        {"cancel", _} ->
          :cancel

        _ ->
          :unavailable
      end

    {status, state} = Storybooking.operate(socket.assigns.story, revision, command)
    {:reply, %{status: status, state: Storybooking.read(state)}, assign(socket, :story, state)}
  end

  def handle_event("storybooking", _, socket) do
    {:reply, %{status: :error, state: Storybooking.read(socket.assigns.story)}, socket}
  end

  @impl true
  def render(%{toy_box?: true} = assigns) do
    ~H"""
    <Layouts.app flash={@flash} active_locality={:appliance} show_navigation={false}>
      <main
        id="toy-box"
        class="appliance-shell toy-box"
        phx-hook="ToyBox"
        phx-update="ignore"
        data-source={@toy_box_source}
        data-opening="closed"
      >
        <section class="appliance-shell__cab" aria-label="Approaching the Machine">
          <div
            id="toy-box-regarding"
            class="toy-box__regarding"
            role="region"
            aria-label="Regarding the Toy Box"
            aria-describedby="toy-box-orbit-help"
            tabindex="-1"
          >
            <canvas id="toy-box-drawing" aria-hidden="true"></canvas>
            <div class="toy-box__pull" id="toy-box-pull">
              <button
                id="toy-box-tab"
                type="button"
                aria-describedby="toy-box-pull-help"
              >
                <span aria-hidden="true">↓</span> PULL TO STAND OPEN THE TOY BOX FROM HERE
              </button>
              <p id="toy-box-pull-help">
                Drag the tab toward you. With the keyboard, press Space, ↓, then Space.
              </p>
            </div>

            <div id="toy-box-open" class="toy-box__open" hidden>
              <h1>YOUR VERY OWN SITUATIONING DOLLHOUSE THEATRE FROM HERE</h1>
              <div class="toy-box__bearing">
                <div>
                  <p id="toy-box-bearing-readback" role="status"></p>
                  <p class="toy-box__drag-hint">
                    Drag to change your Regarding. Point or tap to inspect a piece. With the Theatre focused, press Enter to inspect.
                  </p>
                  <button id="toy-box-compare" type="button" aria-pressed="false">
                    Compare native and Shell geometry
                  </button>
                </div>
                <div
                  role="group"
                  class="toy-box__bearing-returns"
                  aria-label="Return to a Regarding Bearing"
                >
                  <button id="toy-box-ninth" type="button" aria-pressed="true">NINTH</button>
                  <button id="toy-box-bearing" type="button" aria-pressed="false">Seated Regarding</button>
                </div>
              </div>

              <p id="toy-box-inscription" class="toy-box__inscription" aria-hidden="true" hidden>
                <strong id="toy-box-inscription-title"></strong>
                <span id="toy-box-inscription-detail"></span>
              </p>
              <p id="toy-box-locality-status" class="sr-only" role="status"></p>

              <button id="toy-box-here" class="toy-box__locality" type="button" aria-pressed="false">
                <span>THIS HERE SQUARE FROM HERE</span>
                <small id="toy-box-here-action">Regard the Groundward fold ↓</small>
              </button>
              <span id="toy-box-toward" class="toy-box__locality">
                THIS SQUARE STANDING TOWARD HERE FROM THERE
              </span>
              <button
                id="toy-box-puff"
                class="toy-box__locality"
                type="button"
                aria-expanded="false"
                aria-controls="toy-box-puff-note"
              >
                <span>PUFFING Thing</span>
                <small>Prospective locality</small>
              </button>
              <div id="toy-box-puff-note" class="toy-box__puff-note" hidden>
                <p>THIS ONE TRULY BORINGINGING PUFFINGINGING TUNNELING THING</p>
                <p>
                  The upper Square’s seam is one candidate. The camera locality and central aperture remain open for Inspectioning.
                </p>
              </div>

              <button
                id="toy-box-seam"
                class="toy-box__locality"
                type="button"
                aria-expanded="false"
                aria-controls="toy-box-seam-note"
              >
                Monitor plane
              </button>
              <div id="toy-box-seam-note" class="toy-box__seam-note" hidden>
                <p>FOUR THIS SIDE · FOUR OVER ACROSS</p>
                <p>
                  SIX stands AT REST. SEVENTH interpolates FROM and TOWARD, where the Folder File and File File stand in Relationing. EIGHTH furnishes the Snail House extent.
                </p>
                <p>Candidate reference planes · Monitor Z = 0 · Groundward Y = 0.</p>
                <p id="toy-box-orbit-readback"></p>
                <p id="toy-box-floor-readback"></p>
                <p id="toy-box-chart-readback" hidden></p>
              </div>

              <div class="toy-box__cob">
                <button
                  id="toy-box-cob"
                  type="button"
                  aria-label="COB with the Pointing-able Thing. Regard guidance."
                  aria-expanded="false"
                  aria-controls="toy-box-guidance"
                >
                  <.historical_cob />
                  <span>COB</span>
                </button>
                <p id="toy-box-guidance" hidden>
                  Regard the two Squares. The PUFFING Thing stands for Inspectioning at the upper Square.
                </p>
              </div>

              <p class="toy-box__rest">
                <strong>AT REST</strong> · Consequential line paid out <output>0</output>
              </p>
              <div class="appliance-stage__turn" role="group" aria-label="Turn AROUND ABOUT">
                <button id="toy-box-left" type="button" aria-label="Turn AROUND ABOUT left">←</button>
                <span>AROUND ABOUT</span>
                <span id="toy-box-orbit-help" class="sr-only">
                  Drag sideways to turn. Lift the geometry to look DOWN UNDER or pull it down to look UP OVER. Use the arrow keys for the same movements.
                </span>
                <button id="toy-box-right" type="button" aria-label="Turn AROUND ABOUT right">→</button>
              </div>
            </div>
          </div>

          <section class="appliance-apron" aria-labelledby="toy-box-apron">
            <div class="appliance-apron__hinge">
              <h2 id="toy-box-apron">Stage Apron</h2>
              <p id="toy-box-signage" class="toy-box__signage">The Public Situation Machine</p>
              <.link href="/workshop/diorama-at-rest?inspection=1">Inspect RAIL /000
              <span aria-hidden="true">↗</span></.link>
            </div>
          </section>
        </section>
      </main>
    </Layouts.app>
    """
  end

  def render(%{shell?: true} = assigns) do
    ~H"""
    <Layouts.app flash={@flash} active_locality={:appliance} show_navigation={false}>
      <main id="appliance-shell" class="appliance-shell" phx-hook="ApplianceShell" phx-update="ignore">
        <header class="appliance-shell__heading">
          <h1>The Public Situation Machine</h1>
        </header>

        <section class="appliance-shell__cab" aria-label="From within the CAB">
          <div
            id="situationing-stage"
            class="appliance-stage"
            role="region"
            aria-label="Situationing Stage over across"
            aria-describedby="appliance-turn-help"
            tabindex="0"
          >
            <div class="appliance-stage__legend">
              <h2>Situationing Stage</h2>
              <p>OVER ACROSS</p>
            </div>
            <canvas id="appliance-stage-canvas" aria-hidden="true"></canvas>
            <div
              id="appliance-wedgings"
              class="appliance-stage__wedgings"
              aria-label="Proposed Snail House CUBICALs"
            >
              <button
                :for={rooming <- 1..8}
                id={"appliance-wedging-#{rooming}"}
                type="button"
                class="appliance-stage__wedge"
                data-wedging={rooming}
                aria-label={"Select Snail House WEDGING #{rooming}"}
                aria-pressed="false"
              >
                <span class="appliance-stage__purchase" aria-hidden="true"></span>
                <span class="appliance-stage__wedge-reading" aria-hidden="true">ROOMING/{String.pad_leading(
                  to_string(rooming),
                  2,
                  "0"
                )}</span>
              </button>
            </div>

            <div class="appliance-stage__selection" aria-live="polite">
              <p id="appliance-wedging-reading">Eight Snail House CUBICALs · proposed</p>
              <p id="appliance-wedging-effect">Select a WEDGING in the stage to regard its fold.</p>
            </div>

            <div class="appliance-stage__turn" role="group" aria-label="Turn AROUND ABOUT">
              <button id="appliance-turn-left" type="button" aria-label="Turn AROUND ABOUT left">←</button>
              <span>AROUND ABOUT</span>
              <button id="appliance-turn-right" type="button" aria-label="Turn AROUND ABOUT right">→</button>
              <span id="appliance-turn-help" class="sr-only">
                Drag the stage sideways or use the left and right arrow keys to turn around the vertical axis.
              </span>
            </div>
          </div>

          <section class="appliance-apron" aria-labelledby="appliance-apron-title">
            <div class="appliance-apron__hinge">
              <div>
                <p>FROM WITHIN THE CAB</p>
                <h2 id="appliance-apron-title">Stage Apron</h2>
              </div>
              <.link href="/workshop/diorama-at-rest?inspection=1">
                Inspect RAIL /000 <span aria-hidden="true">↗</span>
              </.link>
            </div>
            <div class="appliance-apron__opening">
              <p id="appliance-apron-reading" aria-live="polite" hidden>
                DOWN TOWARD the architecture behind the monitor
              </p>
              <div class="appliance-apron__flap" aria-hidden="true"></div>
              <button
                id="appliance-apron-fold"
                type="button"
                aria-pressed="false"
                aria-controls="appliance-apron-reading"
              >
                <span id="appliance-apron-action">Preview RE-STEP</span>
                <span id="appliance-apron-direction" aria-hidden="true">↓</span>
              </button>
            </div>
          </section>
        </section>
      </main>
    </Layouts.app>
    """
  end

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} active_locality={:appliance} show_navigation={false}>
      <main
        id="diorama-at-rest"
        class="diorama"
        phx-hook="DioramaAtRest"
        phx-update="ignore"
        data-engineering={to_string(@engineering?)}
        data-world={@world}
        data-world-digest={@world_digest}
        data-groundward={@groundward}
        data-comparisons={@comparisons}
        data-storybooking={@story_seed}
      >
        <header class="diorama-heading">
          <.link :if={not @engineering?} href="/workshop/diorama-at-rest">
            Return to The Public Situation Machine
          </.link>
          <p class="diorama-overline">Engineering Hall · Storybooking</p>
          <h1>Diorama at Rest</h1>
          <p>Standing FROM ZERO <span aria-hidden="true">·</span> Regarding only</p>
        </header>

        <nav
          hidden={not @engineering?}
          id="diorama-views"
          class="diorama-controls"
          aria-label="CUBICAL Regarding"
        >
          <button id="diorama-increment-a" type="button" data-increment="a" aria-pressed="true">EIGHT</button>
          <button id="diorama-increment-b" type="button" data-increment="b" aria-pressed="false">SEVENTH &amp; SIX</button>
          <button id="diorama-increment-c" type="button" data-increment="c" aria-pressed="false">Squares &amp; CAB</button>
          <button id="diorama-section" type="button" data-action="section" aria-pressed="false">Section</button>
          <button id="diorama-exterior" type="button" data-bearing="exterior" aria-pressed="true">AROUND ABOUT</button>
          <button id="diorama-ground" type="button" data-bearing="ground" aria-pressed="false">Ground</button>
        </nav>

        <details hidden={not @engineering?} id="diorama-ball" class="diorama-tools diorama-ball">
          <summary>Bug-Eyed Ball FOR Regarding</summary>
          <div class="diorama-controls" aria-label="Bug-Eyed Regarding">
            <button id="diorama-follow" type="button" data-action="follow">Follow the COB</button>
            <button id="diorama-table-trial" type="button" data-action="table-trial">Table purchase</button>
            <div id="diorama-ball-views" class="diorama-controls" hidden>
              <button type="button" id="diorama-concave" data-ball="concave" aria-pressed="false">Concave · alongside COB</button>
              <button type="button" id="diorama-convex" data-ball="convex" aria-pressed="false">Convex · whole body</button>
              <button type="button" id="diorama-monitor" data-ball="monitor" aria-pressed="false">Flat monitor</button>
              <button
                type="button"
                id="diorama-monitor-reciprocal"
                data-ball="monitor-reciprocal"
                aria-pressed="false"
              >Opposed monitor</button>
              <button
                id="diorama-reciprocal-regarding"
                type="button"
                data-action="regard-departure"
                aria-pressed="false"
              >Regard departure</button>
              <button
                id="diorama-regard-human"
                type="button"
                data-action="regard-human"
                aria-pressed="false"
              >Regard seated Human</button>
              <button id="diorama-turn-left" type="button" data-turn="-1">Turn left</button>
              <button id="diorama-turn-right" type="button" data-turn="1">Turn right</button>
              <button type="button" data-action="return">Return Regarding</button>
            </div>
          </div>
          <p id="diorama-ball-reading" role="status">
            In the RAIL LINE, select 001–013 to follow the COB from station 000.
          </p>
          <div
            id="diorama-ball-offices"
            class="diorama-controls"
            aria-label="Operations from within the Ball"
            hidden
          >
            <button type="button" data-office="eight">EIGHT</button>
            <button type="button" data-office="six">SEVENTH &amp; SIX</button>
            <button type="button" data-office="cab">Squares &amp; CAB</button>
            <button type="button" data-office="section">Section</button>
            <button type="button" data-office="around">AROUND ABOUT</button>
            <button type="button" data-office="ground">Ground</button>
          </div>
        </details>

        <section class="diorama-appliance" aria-label="Square aperture">
          <div id="diorama-square" class="diorama-square">
            <canvas
              id="diorama-world"
              tabindex="0"
              aria-describedby={if @engineering?, do: nil, else: "diorama-regarding-help"}
              aria-label="Bug-Eyed Regarding. Enter selects or locks the center source. Plus and minus approach. Left and right turn from a LOCK."
            >
              The addressed source witnesses are available below the Square.
            </canvas>

            <div
              :if={not @engineering?}
              id="diorama-aperture-stations"
              class="diorama-aperture-stations"
            >
              <button id="diorama-course-forward" type="button" data-aperture="forward">THROUGH SEVENTH</button>
              <button id="diorama-course-back" type="button" data-aperture="back">← Reciprocal</button>
              <details id="diorama-station-card">
                <summary>Station · WHAT FOR</summary>
                <p id="diorama-station-purpose"></p>
                <div class="diorama-controls">
                  <button id="diorama-ground-standing" type="button" data-aperture="ground">Ground → ZERO → ONE</button>
                  <button id="diorama-framing" type="button" data-aperture="framing">RE-STEPPING Framing</button>
                  <button id="diorama-near-square" type="button" data-action="near-square">Purchase the near Square</button>
                  <button id="diorama-reference" type="button" data-aperture="reference">CAB reference-only comparison</button>
                  <button id="diorama-rail-reciprocal" type="button" data-aperture="rail-opposed">Reciprocal RAIL Regarding</button>
                  <button id="diorama-opposed" type="button" data-aperture="opposed">Opposed aperture</button>
                  <button id="diorama-crossing" type="button" data-aperture="crossing">Flat ⇄ Crossing</button>
                  <button id="diorama-cut" type="button" data-aperture="section">Section</button>
                  <button id="diorama-table" type="button" data-aperture="table">Table Regarding</button>
                  <button id="diorama-cob" type="button" data-aperture="cob">Follow the COB</button>
                </div>
                <div id="diorama-table-places" class="diorama-controls" hidden>
                  <button
                    :for={height <- 1..3}
                    id={"diorama-table-up-#{height}"}
                    type="button"
                    data-table-height={height}
                  >
                    {height} UP
                  </button>
                </div>
                <div class="diorama-controls">
                  <button id="diorama-coming-within" type="button" data-aperture="entrance">Come FROM WITHIN</button>
                  <button id="diorama-puff" type="button" data-aperture="puff" hidden>First PUFFING</button>
                  <button
                    id="diorama-assistance-preview"
                    type="button"
                    data-aperture="assistance"
                    hidden
                  >Assisted COB Card preview</button>
                  <button id="diorama-lanterns" type="button" data-aperture="lanterns">Lanterning · ONE</button>
                </div>
                <p id="diorama-aperture-reading" aria-live="polite"></p>
              </details>
            </div>
            <div :if={not @engineering?} id="diorama-rail-trace-surface" aria-hidden="true"></div>
            <div
              :if={not @engineering?}
              class="diorama-roundabout"
              aria-label="ROUNDABOUT · eight EIGHTH material references"
            >
              <button
                :for={sector <- 0..7}
                id={"diorama-sector-#{sector}"}
                type="button"
                data-sector={sector}
                aria-label={"EIGHTH sector #{sector} toward #{rem(sector + 1, 8)}"}
                aria-pressed="false"
              >
                {sector}
              </button>
            </div>
            <%= for wedge <- if(@engineering?, do: @wedges, else: []) do %>
              <button
                id={"diorama-wedge-#{wedge.order}"}
                class={["diorama-wedge", "diorama-wedge-#{wedge.order}"]}
                type="button"
                data-wedge={wedge.id}
                aria-pressed="false"
              >
                <span>{wedge.office}</span>
                <small>YELLOW</small>
              </button>
            <% end %>

            <button id="diorama-zero" class="diorama-datum" type="button" data-source="cab-post/zero">ZERO</button>
            <button id="diorama-up" class="diorama-datum" type="button" data-source="fixed:post">+Y UP</button>
            <button
              id="diorama-longhouse"
              class="diorama-datum"
              type="button"
              data-source="guide:longhouse-up-over"
            >LONGHOUSE UP OVER</button>
            <span id="diorama-target" class="diorama-target" aria-hidden="true" hidden></span>
            <button
              id="diorama-purchase-cue"
              class="diorama-datum"
              type="button"
              data-action="purchase-focus"
              hidden
            ></button>
            <span id="diorama-crosshair" class="diorama-crosshair" aria-hidden="true">+</span>
            <div class="diorama-steering">
              <button
                :if={not @engineering?}
                hidden
                id="diorama-detach"
                type="button"
                data-aperture="detach"
                disabled
              >Detach aperture</button>
              <button
                id="diorama-steer"
                type="button"
                aria-label="Turn around the fixed Post. Drag horizontally or use left and right arrows."
              >
                <.icon name="hero-arrows-right-left" class="size-4" />
                <span>Turn AROUND ABOUT</span>
              </button>
              <output id="diorama-angle">0°</output>
            </div>
            <p id="diorama-render-status" class="diorama-render-status" role="status">
              Preparing Regarding…
            </p>
          </div>
          <div class="diorama-controls" id="diorama-purchase" aria-label="Selected Regarding purchase">
            <button
              :if={not @engineering?}
              id="diorama-rail-entry"
              type="button"
              data-locality="flick-to-approach-v2/000"
              title="Enter twice to LOCK. Up and down arrows trace visible neighbouring samples."
            >RAIL entry /000</button>
            <button id="diorama-lock" type="button" data-action="lock" disabled>Regarding LOCK</button>
            <button id="diorama-near" type="button" data-action="near" hidden>{if @engineering?,
              do: "Nearer · wheel here",
              else: "Nearer"}</button>
            <button id="diorama-far" type="button" data-action="far" hidden>Farther</button>
            <button id="diorama-return" type="button" data-action="return" disabled>Return Regarding</button>
          </div>
          <p
            :if={not @engineering?}
            id="diorama-regarding-help"
            class="diorama-regarding-help"
            role="status"
          >
            Choose LOCK reference aperture to approach and turn, or drag XT FROM HERE along the visible RAIL.
          </p>
          <section
            :if={not @engineering?}
            id="round-zero"
            class="round-zero"
            aria-label="Round ZERO Framing"
          >
            <button id="round-zero-open" type="button">Regard Framing and un-sealed joints</button>
            <div id="round-zero-controls" hidden>
              <div class="round-zero-heading">
                <h2 id="round-zero-target">Framing</h2>
                <button id="round-zero-return" type="button">Return to prior Regarding</button>
              </div>
              <div class="round-zero-controls">
                <label for="round-zero-locality">
                  Machine Piece <select id="round-zero-locality"></select>
                </label>
                <label for="round-zero-mode">
                  Regarding
                  <select id="round-zero-mode">
                    <option value="conjoint">Conjoint</option>
                    <option value="section">Section</option>
                    <option value="isolated">Isolated</option>
                  </select>
                </label>
                <label id="round-zero-phase-label" for="round-zero-phase" hidden>
                  Addressed sample <select id="round-zero-phase"></select>
                </label>
              </div>
              <div id="round-zero-body" class="round-zero-controls" hidden>
                <button id="round-zero-body-plane" type="button" aria-pressed="false">Retain body plane</button>
                <button id="round-zero-body-ray" type="button" aria-pressed="false">Retain Regarding ray</button>
              </div>
              <button id="round-zero-reverse" type="button" aria-pressed="false" hidden>Read the edge reciprocally</button>
              <p id="round-zero-comparison" role="status"></p>
              <p id="round-zero-qualification"></p>
              <details>
                <summary>Source custody</summary>
                <p id="round-zero-provenance"></p>
              </details>
            </div>
            <p id="round-zero-reading" role="status"></p>
          </section>
          <div class="diorama-strip">
            <span id="diorama-view-title">AROUND ABOUT</span>
            <span id="diorama-section-note">Open extent</span>
            <span id="diorama-axis-note">Fixed Post · +Y · YELLOW</span>
          </div>
        </section>

        <details
          hidden={not @engineering?}
          id="diorama-90544"
          class="diorama-tools diorama-comparisons"
        >
          <summary>90544 · Body, Lanterning, Gallery and NAV-STEPPING</summary>
          <div class="diorama-controls" aria-label="Body and differentiated sectioning">
            <button type="button" id="diorama-upper" data-body="upper">Upper sweep</button>
            <button type="button" id="diorama-lower" data-body="lower">Lower crest</button>
            <button type="button" id="diorama-td" data-action="td" aria-pressed="false">TD · X = 4.50 · +X half</button>
            <button
              type="button"
              id="diorama-flat-disclosure"
              data-action="disclose"
              aria-pressed="false"
            >Flat ⇄ CUBICAL</button>
          </div>
          <div class="diorama-controls" aria-label="Addressed comparisons">
            <label class="diorama-comparison-field">EIGHTH bearing<select id="diorama-standing"></select></label>
            <label class="diorama-comparison-field">EIGHT partition<select id="diorama-partition"></select></label>
            <button type="button" id="diorama-rotation-back" data-action="rotation-back">← Reciprocal Post</button>
            <button type="button" id="diorama-rotation-next" data-action="rotation-next">Post bearing →</button>
          </div>
          <div class="diorama-controls" aria-label="Lanterning and Gallery comparisons">
            <label class="diorama-comparison-field">TF · Lanterning<select id="diorama-light"></select></label>
            <label class="diorama-comparison-field">Ray<select id="diorama-light-ray" disabled></select></label>
            <label class="diorama-comparison-field">TG · Gallery and Squares<select id="diorama-gallery"></select></label>
            <label class="diorama-comparison-field">Bug comparison<select id="diorama-bug"></select></label>
          </div>
          <div class="diorama-controls" aria-label="Source seam Regarding">
            <label class="diorama-comparison-field">Native seam<select id="diorama-seam"></select></label>
            <button type="button" id="diorama-fore" data-seam-view="fore" disabled>Foreview</button>
            <button type="button" id="diorama-aft" data-seam-view="aft" disabled>Aft view</button>
          </div>
          <div class="diorama-controls" aria-label="Read-only NAV-STEPPING COB">
            <button type="button" id="diorama-nav-eight" data-nav="0" aria-pressed="false">NAV-STEPPING · EIGHTH</button>
            <button type="button" id="diorama-nav-six" data-nav="1" aria-pressed="false">NAV-STEPPING · SIX Y = 5.80</button>
            <button type="button" id="diorama-nav-back" data-action="nav-back" disabled>← NAV Reciprocal</button>
            <button type="button" id="diorama-nav-next" data-action="nav-next" disabled>NAV Forward →</button>
          </div>
        </details>

        <div
          hidden={not @engineering?}
          id="diorama-trace"
          class="diorama-controls diorama-trace"
          aria-label="Addressed RAIL LINE"
        >
          <button id="diorama-rail-back" type="button" data-action="rail-back">← Reciprocal</button>
          <label for="diorama-rail">RAIL LINE station</label>
          <input id="diorama-rail" type="range" min="0" max="168" step="1" value="0" />
          <output id="diorama-station">000</output>
          <button id="diorama-rail-next" type="button" data-action="rail-next">Forward →</button>
        </div>

        <section
          id="diorama-outreading"
          class="diorama-readback"
          aria-label="Contextual OUT-Reading-Menting"
        >
          <div class="diorama-readback-heading">
            <div>
              <p class="diorama-overline">OUT-Reading-Menting</p>
              <h2 id="diorama-readback-title">Choose a source</h2>
              <p id="diorama-anchor">Take a WEDGE or select a surface or trace within the Square.</p>
            </div>
          </div>
          <details id="diorama-cabinet" class="diorama-story" hidden>
            <summary>Open the Cabinet FROM this locality</summary>
            <dl id="diorama-cabinet-fields"></dl>
            <details id="diorama-fieldside" class="diorama-story">
              <summary>Groundward and Fieldside · EN-Furnishing-Menting</summary>
              <div class="diorama-controls">
                <button
                  id="diorama-field-reciprocal"
                  type="button"
                  data-action="field-reciprocal"
                  aria-pressed="false"
                >Reciprocal Fieldside Regarding</button>
                <.link navigate={~p"/workshop/coming-aboard"}>Regard the Toy Box opening rehearsal</.link>
              </div>
              <dl id="diorama-fieldside-fields"></dl>
            </details>
          </details>
          <p id="diorama-notice" class="diorama-notice" role="status"></p>
          <details id="diorama-story-tools" class="diorama-story">
            <summary>Storybooking purchases</summary>
            <div class="diorama-controls">
              <button
                :if={@engineering?}
                id="diorama-near-square"
                type="button"
                data-action="near-square"
              >Regard the near Square</button>
              <button id="diorama-hold-slate" type="button" data-action="hold-slate">Take hold of the Slate</button>
              <button id="diorama-release-purchase" type="button" data-action="cancel-purchase" hidden>{if @engineering?,
                do: "Release purchase",
                else: "RE-SET the Line"}</button>
              <button
                id="diorama-inkwell"
                type="button"
                data-action="inkwell"
                aria-pressed="false"
                disabled
              >Inkwell Regarding</button>
            </div>
            <.form for={@slate_form} id="diorama-slate-form" hidden>
              <.input field={@slate_form[:text]} label="Windbag Keyboard Slate" maxlength="128" />
              <button id="diorama-seal-slate" type="submit">Relinquish the Slate</button>
            </.form>
            <p id="diorama-story-notice" class="diorama-notice" aria-live="polite"></p>
            <div id="diorama-slate-reading" hidden></div>
          </details>
          <div
            id="diorama-hit-choices"
            class="diorama-controls"
            hidden
            aria-label="Admitted hit choices"
          >
          </div>
          <details :if={not @engineering?} id="diorama-aperture-evidence">
            <summary>Signed aperture and operation record</summary>
            <pre id="diorama-aperture-record"></pre>
            <pre id="diorama-roundabout-record"></pre>
          </details>
          <dl id="diorama-readback"></dl>
          <canvas
            id="diorama-bunting"
            width="300"
            height="116"
            role="img"
            aria-label="Ordered Bunting curvature in its source chart"
            hidden
          ></canvas>
          <details id="diorama-record" hidden>
            <summary>Full source record</summary>
            <pre id="diorama-record-text"></pre>
          </details>
        </section>

        <section
          id="diorama-cab-tools"
          class="diorama-tools"
          aria-label="Registered CAB controls"
          hidden
        >
          <div class="diorama-controls">
            <button id="diorama-approach" type="button" data-bearing="approach" aria-pressed="false">Approach CAB</button>
            <button id="diorama-within" type="button" data-bearing="cab" aria-pressed="false">WITHIN THE CAB</button>
            <label for="diorama-cab-case">CAB control</label>
            <select id="diorama-cab-case">
              <option value="cutaway">Registered cutaway · center</option>
              <option value="native">Retained stock · center</option>
              <option value="closed">Closed panel</option>
              <option value="horizontal">Horizontal · below opening</option>
              <option value="bundle">Finite off-axis bundle</option>
            </select>
          </div>
        </section>

        <details hidden={not @engineering?} id="diorama-source-addresses" class="diorama-tools">
          <summary>Addressed witnesses and registered sections</summary>
          <.form for={@address} id="diorama-address-form" class="diorama-controls">
            <.input field={@address[:x]} type="number" label="X index" min="0" max="7" required />
            <.input field={@address[:y]} type="number" label="Y index" min="0" max="7" required />
            <.input field={@address[:z]} type="number" label="Z index" min="0" max="7" required />
            <button id="diorama-find-address" type="submit">Read EIGHT address</button>
          </.form>
          <button id="diorama-copy" type="button" data-action="copy" aria-pressed="false">Compare detached SIX</button>
          <div id="diorama-witnesses"></div>
        </details>

        <footer class="diorama-footer">
          <p>
            <strong>YELLOW</strong>
            Fitted turning axis, rail-to-WEDGE correspondence, PITTONING, mounted CAB and optics, fitted SEVENTH, Square appointments and embodied EIGHTH correspondence THROUGH the poses.
          </p>
          <p>World <code>{String.slice(@world_digest, 0, 12)}</code></p>
        </footer>
      </main>
    </Layouts.app>
    """
  end

  # The October 24 architecture_scene body, gradient, pointer and neutral points.
  defp historical_cob(assigns) do
    ~H"""
    <svg
      id="toy-box-cob-drawing"
      viewBox="-84 -108 168 150"
      aria-hidden="true"
      data-source="1c41a8ef36b46e9f143dfa8f657fc866fb7dc2ac"
    >
      <defs>
        <radialGradient id="toy-box-bobbing-volume" cx="35%" cy="25%">
          <stop stop-color="#808e75" />
          <stop offset=".6" stop-color="#46563f" />
          <stop offset="1" stop-color="#253628" />
        </radialGradient>
      </defs>
      <g class="toy-box__cob-breath">
        <path
          d="M-42 0 Q-26 -35 4 -31 Q33 -28 43 3 Q28 32 -5 30 Q-34 26 -42 0Z"
          fill="url(#toy-box-bobbing-volume)"
          stroke="#2e4030"
          stroke-width="2"
        />
        <path d="M-29 -9 Q0 -33 28 -8" fill="none" stroke="#c3cda760" stroke-width="2" />
      </g>
      <g id="toy-box-pointing">
        <path d="M0 0 L145 -52" stroke="#866743" stroke-width="9" stroke-linecap="round" />
        <path d="M145 -52 L164 -61 L151 -41 Z" fill="#dfcc99" stroke="#715239" stroke-width="2" />
      </g>
      <g fill="#c9b57c" stroke="#46583d" stroke-width="1.5">
        <circle data-point-index="0" cx="-35" cy="-22" r="5" />
        <circle data-point-index="1" cx="35" cy="-22" r="5" />
        <circle data-point-index="2" cx="35" cy="22" r="5" />
        <circle data-point-index="3" cx="-35" cy="22" r="5" />
      </g>
    </svg>
    """
  end
end
