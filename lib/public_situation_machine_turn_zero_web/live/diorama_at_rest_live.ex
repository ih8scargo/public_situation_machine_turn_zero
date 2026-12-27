defmodule PublicSituationMachineTurnZeroWeb.DioramaAtRestLive do
  use PublicSituationMachineTurnZeroWeb, :live_view

  alias PublicSituationMachineTurnZero.Floatationing.{
    CageRegarding,
    Commissioning90544,
    Diorama,
    DimensionalRegarding,
    Storybooking,
    StorybookingStaging
  }

  alias PublicSituationMachineTurnZero.Workshop.{GeometryExploration, Lanterning}
  alias PublicSituationMachineTurnZeroWeb.ClothespinPanel

  @impl true
  def mount(%{"regard" => "dimension"}, %{"storybooking_id" => _}, socket) do
    world = Diorama.build()

    {:ok,
     assign(socket,
       page_title: "Dimensional Diorama",
       dimensional: DimensionalRegarding.read(world),
       build:
         Application.get_env(:public_situation_machine_turn_zero, :private_machine, [])[:build]
     )}
  end

  def mount(_params, %{"storybooking_id" => browser_id}, socket) do
    world = Diorama.build()
    registration = Storybooking.registration(world, Commissioning90544.witness())
    story = Storybooking.new(registration, StorybookingStaging.fetch(browser_id))

    {:ok,
     assign(socket,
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
  def handle_event(
        "ninth-pivot-reference",
        %{"action" => "cage-regard"} = params,
        %{assigns: %{dimensional: %{caging: caging}}} = socket
      ) do
    {:reply, %{cage: CageRegarding.read(params, caging)}, socket}
  end

  def handle_event("ninth-pivot-reference", %{"action" => "cage-regard"}, socket) do
    {:reply, %{cage: %{status: :unavailable}}, socket}
  end

  def handle_event("storybooking", _, %{assigns: %{dimensional: _}} = socket) do
    {:reply, %{status: :held, reason: "Dimensional Regarding · no Storybooking operation."},
     socket}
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
  def render(%{dimensional: _} = assigns) do
    ~H"""
    <Layouts.app flash={@flash} active_locality={:appliance} show_navigation={false}>
      <.dimensional_view dimensional={@dimensional} build={@build} ninth={false} />
    </Layouts.app>
    """
  end

  def render(assigns), do: workshop(assigns)

  attr :dimensional, :map, required: true
  attr :build, :any, required: true
  attr :ninth, :boolean, required: true

  def dimensional_view(assigns) do
    ~H"""
    <section
      id="diorama-dimensional"
      class="diorama dimensional"
      phx-hook="DioramaAtRest"
      phx-update="ignore"
      data-dimensional={Jason.encode!(@dimensional)}
      data-build={@build}
    >
      <header class="dimensional-heading">
        <div>
          <a :if={!@ninth} href="/workshop/diorama-at-rest">Diorama at Rest</a>
          <button
            :if={@ninth}
            type="button"
            id="return-ninth-diorama"
            phx-click="return-ninth-diorama"
          >
            Return to prior NINTH
          </button>
          <h1 tabindex="-1" phx-mounted={if @ninth, do: JS.focus()}>Dimensional Diorama</h1>
          <p>Resurfacing Table · Projectioning Crossing · RE-STEPPING Wall</p>
        </div>
        <strong>AT REST YELLOW</strong>
      </header>
      <ClothespinPanel.toy_box :if={!@ninth} id="dimensional-clothespin" />
      <div class="dimensional-grid">
        <section class="dimensional-stage" aria-labelledby="dimensional-view-title">
          <div class="dimensional-bar">
            <h2 id="dimensional-view-title">Resurfacing Table</h2>
            <div class="diorama-controls" aria-label="View">
              <button type="button" data-view="overview" aria-pressed="true">Overview</button>
              <button type="button" data-view="above" aria-pressed="false">Above</button>
              <button type="button" data-view="across" aria-pressed="false">Over across</button>
              <button type="button" data-view="section" aria-pressed="false">Through · section</button>
              <button type="button" data-view="under" aria-pressed="false">Down under</button>
            </div>
          </div>
          <div class="dimensional-canvas">
            <canvas data-world aria-label="Dimensional native stock and source paths" role="img"></canvas>
            <div class="dimensional-key" aria-hidden="true">
              <span class="key-table">Table stock</span>
              <span class="key-pivot">Pivot</span>
              <span class="key-datum">Source reference</span>
            </div>
          </div>
          <p data-view-note>
            Table and bore in the fixed native World. All stock views use the same geometry.
          </p>
          <p data-render-error role="status" hidden>
            Rendering is unavailable. The source dimensions and signed readings remain available.
          </p>
        </section>
        <aside class="dimensional-controls" aria-label="Dimensional source controls">
          <section>
            <h2>Regard</h2>
            <div class="dimensional-localities" aria-label="Source group">
              <button type="button" data-layer="table" aria-pressed="true">Table and Platform</button>
              <button type="button" data-layer="route" aria-pressed="false">COB and coiling course</button>
              <button type="button" data-layer="wall" aria-pressed="false">Wall stock</button>
              <button type="button" data-layer="footings" aria-pressed="false">Footing trials</button>
              <button type="button" data-layer="throughing" aria-pressed="false">Paired Throughing section</button>
              <button type="button" data-layer="gallery" aria-pressed="false">ROUNDABOUT Gallery · Floorings and Line</button>
              <button type="button" data-layer="glass" aria-pressed="false">Glass incidence and reciprocal Furnishing</button>
              <button type="button" data-layer="survey" aria-pressed="false">Eight surveyed ROOMING bearings</button>
              <button type="button" data-layer="cage" aria-pressed="false">EIGHT · Cage Regard</button>
            </div>
          </section>
          <section data-cage-panel hidden>
            <h2>EIGHT · directed face</h2>
            <p data-cage-census></p>
            <div class="dimensional-fields">
              <label>Native cage <select data-cage-address></select></label>
              <label>
                Directed face
                <select data-cage-face>
                  <option :for={suffix <- ~w(X/-1 X/1 Y/-1 Y/1 Z/-1 Z/1)} value={suffix}>
                    {suffix}
                  </option>
                </select>
              </label>
              <label>
                Signed chart
                <select data-cage-chart><option>A</option><option>B</option></select>
              </label>
            </div>
            <div class="diorama-controls">
              <button type="button" data-cage-reciprocal>Regard reciprocal face</button>
              <button type="button" data-cage-groundward>Groundward · FROM DOWN UNDER</button>
              <button type="button" data-survey-from-cage>Illuminate ROOMING/01 THROUGH-ALONG</button>
              <button type="button" data-cage-leave>Return to prior Regard</button>
            </div>
            <p data-cage-status role="status"></p>
            <p data-cage-seat></p>
            <details data-cage-detail hidden>
              <summary>Groundward source and registration</summary>
              <p :if={@ninth}>
                <a href="https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/9910ffced5644fe7c517187286181fb9440d2f43/docs/architecture/constitutional-operationings/seventh-constitutional-succession.md#L32">
                  Filed EIGHTH / NINTH Inscriptioning
                </a>
                relates the inspected geometry and the Flat readback of the same source.
                The signed attachment to this selected underside face remains held.
              </p>
              <blockquote :if={@ninth}>
                THE COB STANDS UP OVER ACROSS FROM THERE TOWARD HERE, FROM MY REGARDING FROM HERE OVER ACROSS TOWARD THERE.
              </blockquote>
              <p data-cage-source></p>
              <p data-cage-signed></p>
              <p data-cage-post></p>
              <p data-cage-held></p>
              <ul>
                <li :for={row <- @dimensional.caging.summary["officeAppointments"]}>
                  {row["office"]} · {row["source"]}
                </li>
              </ul>
              <div :if={@ninth} data-cage-appointment>
                <button type="button" data-cage-appointment-preview>Regard candidate appointment</button>
                <section data-cage-appointment-panel hidden aria-label="Directed face appointment">
                  <p data-cage-appointment-status role="status"></p>
                  <p data-cage-appointment-source></p>
                  <button type="button" data-cage-appointment-open disabled>Elect read of appointed issued File</button>
                  <button type="button" data-cage-appointment-decline>Decline · return to face</button>
                  <div data-cage-appointment-file hidden>
                    <p data-cage-appointment-file-read></p>
                    <button type="button" data-cage-appointment-return>Return from issued File</button>
                  </div>
                </section>
              </div>
              <button type="button" data-cage-return>Return to selected face</button>
            </details>
          </section>
          <section data-gallery-panel hidden aria-label="ROUNDABOUT Gallery">
            <h2>ROUNDABOUT Gallery</h2>
            <div class="dimensional-fields">
              <label>
                Flooring
                <select data-gallery-level>
                  <option :for={level <- @dimensional.gallery_flooring.levels} value={level.level}>
                    {level.id} · {level.status}
                  </option>
                </select>
              </label>
              <label>
                ROOMING address
                <select data-gallery-room>
                  <option
                    :for={{room, index} <- Enum.with_index(@dimensional.gallery_flooring.rooms)}
                    value={index}
                  >
                    {room.id}
                  </option>
                </select>
              </label>
              <label>
                Signed chart
                <select data-gallery-chart><option>A</option><option>B</option></select>
              </label>
            </div>
            <div class="diorama-controls">
              <button type="button" data-gallery-up>UP through Floorings</button>
              <button type="button" data-gallery-down>DOWN through Floorings</button>
              <button type="button" data-gallery-inward>INWARD through Particularizing</button>
              <button type="button" data-gallery-outward>OUTWARD through Particularizing</button>
              <button type="button" data-gallery-leave>Return to prior Regard</button>
            </div>
            <p data-gallery-reading role="status"></p>
            <details>
              <summary>Signed Gallery, survey Door and Flooring source</summary>
              <p data-gallery-source></p>
            </details>
            <a href="/this-tuple-ship-field">Public Tuple Ship Field Exchange</a>
            <section :if={@ninth} data-gallery-own hidden aria-label="Own Line Placementing">
              <h3>Own HERE · Line Placementing</h3>
              <label>
                Source Line
                <select data-gallery-kind>
                  <option value="door">Surveyed Door jamb</option>
                  <option value="road">Own acquired Road</option>
                </select>
              </label>
              <button type="button" data-gallery-authorize>Regard my authorized Line</button>
              <p data-gallery-authority role="status"></p>
              <div data-gallery-quill hidden>
                <label>
                  Own Noticingmenting <textarea data-gallery-text maxlength="240" rows="3"></textarea>
                </label>
                <p>Own HERE only · this session’s PRETEND Placementing.</p>
                <button type="button" data-gallery-place>ELECT own Placementing</button>
                <button type="button" data-gallery-decline>Decline draft</button>
                <button type="button" data-gallery-inquire disabled>Inquire through this Line</button>
                <p data-gallery-question role="status"></p>
                <p data-gallery-placement></p>
              </div>
              <details data-gallery-grocery hidden>
                <summary>Food and Grocery Furnishing 0.1</summary>
                <label data-gallery-grocery-cartridge-choice hidden>
                  Recipe source
                  <select data-gallery-grocery-cartridge>
                    <option value="">My authored Line</option>
                  </select>
                </label>
                <button type="button" data-gallery-grocery-own-read>Read grocery Line</button>
                <div data-gallery-grocery-own-controls hidden>
                  <label>Authored recipe <select data-gallery-grocery-recipe></select></label>
                  <button type="button" data-gallery-grocery-prepare>Elect one preparation</button>
                  <label>Provision ingredient <select data-gallery-grocery-ingredient></select></label>
                  <label>
                    Own observed amount
                    <input
                      data-gallery-grocery-amount
                      type="number"
                      inputmode="numeric"
                      min="0"
                      max="1000000"
                      step="1"
                    />
                  </label>
                  <label>
                    Unit
                    <select data-gallery-grocery-unit>
                      <option value="g">g</option>
                      <option value="mg">mg</option>
                      <option value="kg">kg</option>
                    </select>
                  </label>
                  <button type="button" data-gallery-grocery-preview>Preview own provision</button>
                  <div data-gallery-grocery-draft hidden>
                    <p data-gallery-grocery-change role="status"></p>
                    <button type="button" data-gallery-grocery-elect>Quill and elect own provision</button>
                    <button type="button" data-gallery-grocery-decline>Decline provision</button>
                  </div>
                </div>
                <label>
                  Prepared PRETEND appointments
                  <select data-gallery-grocery-configuration>
                    <option value="initial">A · initial provisions</option>
                    <option value="revised">A · revised tomato provision</option>
                    <option value="independent">B · independent provisions</option>
                  </select>
                </label>
                <button type="button" data-gallery-grocery-read>Regard grocery OUT-Reading-Menting</button>
                <button type="button" data-gallery-grocery-return>Return from grocery Regard</button>
                <p data-gallery-grocery-status role="status"></p>
                <ul data-gallery-grocery-rows></ul>
              </details>
              <details data-gallery-geo hidden>
                <summary>Geographical Bearinging 0.1 · PRETEND</summary>
                <button type="button" data-gallery-geo-read>Read my geographical appointments</button>
                <div data-gallery-geo-controls hidden>
                  <label>
                    Manual PRETEND region for my COB
                    <select data-gallery-geo-region>
                      <option value="">Choose a region</option>
                      <option value="synthetic-coast">Demonstration coast</option>
                      <option value="synthetic-inland">Demonstration inland</option>
                    </select>
                  </label>
                  <button type="button" data-gallery-geo-appoint-region>Appoint my region</button>
                  <button type="button" data-gallery-geo-withdraw-region>Withdraw my region</button>
                  <button type="button" data-gallery-geo-regard>Regard visiting the public demonstration garden</button>
                  <button type="button" data-gallery-geo-withdraw-regard>Withdraw garden Regard</button>
                  <button type="button" data-gallery-geo-return>Return from geographical Regard</button>
                </div>
                <p data-gallery-geo-status role="status"></p>
              </details>
              <details data-gallery-durable>
                <summary>Quilling Stitching Needle · own Pocketing</summary>
                <button type="button" data-gallery-durable-read>Read my retained Line</button>
                <p data-gallery-durable-status role="status"></p>
                <div data-gallery-durable-controls hidden>
                  <label>
                    Own Noticingmenting <textarea data-gallery-durable-text maxlength="240" rows="3"></textarea>
                  </label>
                  <div class="diorama-controls">
                    <button type="button" data-gallery-durable-place>Quill and place WITHIN my Pocketing</button>
                    <button type="button" data-gallery-durable-decline>Decline draft</button>
                  </div>
                  <p data-gallery-durable-placement></p>
                  <div class="diorama-controls">
                    <label>
                      Own Conditioning
                      <select data-gallery-durable-setting>
                        <option value="quiet">Quiet waiting</option>
                        <option value="inquire_on_request">Inquire on request</option>
                      </select>
                    </label>
                    <button type="button" data-gallery-durable-condition disabled>Elect own Conditioning</button>
                    <button type="button" data-gallery-durable-lantern disabled>Lantern only HERE</button>
                    <button type="button" data-gallery-durable-propose disabled>Retain a common Revisioning proposal</button>
                    <button type="button" data-gallery-durable-inquire disabled>Inquire through this placement</button>
                  </div>
                  <p data-gallery-durable-state></p>
                  <p data-gallery-durable-question role="status"></p>
                  <details>
                    <summary>Earlier own placements on this Line</summary>
                    <ol data-gallery-durable-history></ol>
                  </details>
                </div>
              </details>
            </section>
          </section>
          <section data-glass-panel hidden>
            <h2>Finite Glass incidence</h2>
            <div class="dimensional-fields">
              <label>Signed chart
              <select data-glass-chart><option>A</option><option>B</option></select></label>
            </div>
            <div class="diorama-controls">
              <button type="button" data-glass-trial aria-pressed="false">Elect separately aimed PRETEND Ray FOR Regarding</button>
              <button type="button" data-glass-reverse aria-pressed="false">Reciprocal Regard</button>
              <button type="button" data-glass-leave>Return to prior Regard</button>
            </div>
            <p data-glass-reading role="status"></p>
            <p>
              Amber · {@dimensional.glass_incidence.inscriptions.projectioning}<br />
              Cyan · {@dimensional.glass_incidence.inscriptions.eye_bar}
            </p>
            <details data-five-pocketing-panel>
              <summary>TWO Glass panes · FOUR Squares · FIVE WITHIN Pocketing</summary>
              <div class="dimensional-fields">
                <label>Regard
                <select data-five-pocketing-view>
                  <option value="along">Along both directed courses</option>
                  <option value="section">Across the between-pane section</option>
                </select></label>
                <label>Finite Square
                <select data-five-pocketing-square>
                  <option value="G-IN">ONE · Groundward INLET</option>
                  <option value="F-OUT">TWO · Fieldside OUTLET</option>
                  <option value="F-IN">THREE · Fieldside INLET</option>
                  <option value="G-OUT">FOUR · Groundward OUTLET</option>
                </select></label>
              </div>
              <div
                class="five-pocketing-diagram"
                data-five-pocketing-diagram
                aria-label="Normalized two-pane section"
              >
                <span>Groundward pane</span><strong>FIVE · CENTER</strong><span>Fieldside pane</span>
                <button type="button" data-five-square="G-IN">G-IN</button><span>TOWARD Fieldside →</span><button
                  type="button"
                  data-five-square="F-OUT"
                >F-OUT</button>
                <button type="button" data-five-square="G-OUT">G-OUT</button><span>← TOWARD Groundward</span><button
                  type="button"
                  data-five-square="F-IN"
                >F-IN</button>
              </div>
              <p data-five-pocketing-reading role="status"></p>
              <details>
                <summary>Ordered boundaries, signed basis and source</summary>
                <p data-five-pocketing-source></p>
              </details>
              <div class="dimensional-fields">
                <label>Particular Point
                <select data-five-pocketing-point>
                  <option value="center">CENTER</option>
                  <option value="fieldward_pair">Mid-region on the G-IN → F-OUT course</option>
                </select></label>
                <label>HALF FOR HERE <select data-five-pocketing-here disabled></select></label>
                <label>HALF FOR OVER ACROSS <select data-five-pocketing-across disabled></select></label>
              </div>
              <div class="diorama-controls">
                <button type="button" data-five-pocketing-lock>Elect normalized PRETEND lock</button>
                <button type="button" data-five-pocketing-decline>Decline · Return to Readying</button>
              </div>
              <p data-five-pocketing-comparison role="status"></p>
              <section
                :if={@ninth}
                data-five-pocketing-own
                aria-label="Own COB WITHIN the first Pocketing"
              >
                <button type="button" data-five-pocketing-regard>Read my first Pocketing</button>
                <button type="button" data-five-pocketing-preview disabled>Elect own WITHIN preview</button>
                <button type="button" data-five-pocketing-twist disabled>
                  Elect B58 CENTER half-turn PRETEND
                </button>
                <p data-five-pocketing-owner role="status"></p>
                <p data-five-pocketing-twist-reading role="status"></p>
              </section>
            </details>
            <details data-glass-bend-panel>
              <summary>PRETEND Purchasing Point at FIVE</summary>
              <div class="dimensional-fields">
                <label>Turning locality <select data-glass-bend-candidate></select></label>
                <label>HALF FOR HERE <select data-glass-bend-here disabled></select></label>
                <label>HALF FOR OVER ACROSS <select data-glass-bend-across disabled></select></label>
              </div>
              <div class="diorama-controls">
                <button type="button" data-glass-bend-lock>Elect PRETEND FIVE lock</button>
                <button type="button" data-glass-bend-release disabled>Release PRETEND lock</button>
              </div>
              <p data-glass-bend-point role="status"></p>
              <p data-glass-bend-lengths></p>
            </details>
            <details data-glass-glyph-panel>
              <summary>Readying FOR Human Fashioning</summary>
              <label>
                Stringing office
                <select data-glass-glyph class="cr262-glyph">
                  <option value="O">O · letter O</option>
                  <option value="0">0 · numeral ZERO</option>
                  <option value="+">+ · PLUS</option>
                  <option value="I">I · letter I</option>
                </select>
              </label>
              <label>
                Registrationing comparison
                <select data-glass-glyph-check>
                  <option value="nominal">Prepared reference</option>
                  <option value="raised">O height +.01</option>
                  <option value="lateral_miss">I lateral offset .061</option>
                  <option value="backwards">I reversed UP</option>
                </select>
              </label>
              <div class="diorama-controls">
                <button type="button" data-glass-glyph-preview>Preview the selected office</button>
                <button type="button" data-glass-glyph-return>Decline · Return to Readying</button>
              </div>
              <p data-glass-glyph-reading role="status"></p>
            </details>
            <details>
              <summary>Signed Glass source and THROUGH-ALONG</summary>
              <p data-glass-evidence></p>
              <label>
                Directed course
                <select data-glass-course>
                  <option value="light">Filed Light</option>
                  <option value="filed_eye">Filed Eye</option>
                  <option value="aimed">Separately aimed PRETEND Ray</option>
                </select>
              </label>
              <label>Regard an intermediate cell <select data-glass-course-segment></select></label>
              <p data-glass-course-status></p>
              <ol data-glass-cells></ol>
            </details>
            <details :if={@ninth} data-furnishing>
              <summary>Reciprocal Furnishing and FOUR Squares</summary>
              <button type="button" data-furnishing-read>Regard current authorized Furnishing</button>
              <dl data-furnishing-reading aria-live="polite"></dl>
            </details>
          </section>
          <section data-survey-panel hidden aria-label="Surveyed bearings and THROUGH-ALONG">
            <h2>Surveyed ROOMING bearings</h2>
            <div class="dimensional-fields">
              <label>
                Bearing
                <select data-survey-bearing>
                  <option :for={row <- @dimensional.survey.bearings} value={row.id}>{row.id}</option>
                </select>
              </label>
              <label>Signed chart
              <select data-survey-chart><option>A</option><option>B</option></select></label>
              <label>
                Virtual camera tilt
                <select data-survey-tilt>
                  <option value="0">Horizontal</option><option value="15">UP 15°</option><option value="-15">
                    DOWN 15°
                  </option>
                </select>
              </label>
            </div>
            <div class="diorama-controls">
              <button type="button" data-survey-reverse aria-pressed="false">Reciprocal Regard</button>
              <button type="button" data-survey-course aria-pressed="false">Illuminate ROOMING/01 THROUGH-ALONG</button>
              <button type="button" data-survey-leave>Return to prior Regard</button>
            </div>
            <p data-survey-reading role="status"></p>
            <section data-survey-course-panel hidden aria-label="Ordered native course">
              <label>Regard a cell <select data-survey-segment></select></label>
              <p data-survey-segment-reading></p>
              <ol data-survey-ledger></ol>
            </section>
            <details data-survey-source>
              <summary>Groundward survey and finite aperture</summary>
              <p data-survey-evidence></p>
            </details>
          </section>
          <details data-quadrangling>
            <summary>Conjoint AT-REST Diorama · Quadrangling and NINTH</summary>
            <div class="dimensional-fields">
              <label>
                Comparison
                <select data-quadrangling-view>
                  <option value="conjoint">Conjoint · both Tuple Ships</option>
                  <option value="flat">Flat FOUR</option>
                  <option value="raised">UP TWO · straight ascending B</option>
                  <option value="cube">TWO cube</option>
                </select>
              </label>
              <label>
                Signed chart
                <select data-quadrangling-chart><option>A</option><option>B</option></select>
              </label>
              <label>
                Native Square corner
                <select data-quadrangling-corner>
                  <option value="">Choose a corner</option>
                </select>
              </label>
              <label data-conjoint-owner-field>
                Tuple Ship
                <select data-conjoint-owner>
                  <option value="receiving">Receiving owner</option>
                  <option value="reciprocal">Reciprocal owner</option>
                </select>
              </label>
              <label data-conjoint-point-field>
                Observationing FIVE address
                <select data-conjoint-point disabled><option value="">Choose an address</option></select>
              </label>
              <button data-quadrangling-return type="button" disabled>Return from NINTH</button>
            </div>
            <canvas
              data-quadrangling-diagram
              width="256"
              height="144"
              class="max-w-full"
              aria-label="One Crossing, signed FOUR plan, HALF comparisons and available receiving geometry"
              role="img"
            ></canvas>
            <div data-conjoint-read class="my-2">
              <h3>Toe Stitchings and HALF Lines</h3>
              <ul data-conjoint-toes class="list-disc pl-4"></ul>
              <output data-conjoint-detail class="block whitespace-pre-line" aria-live="polite"></output>
            </div>
            <output data-quadrangling-read aria-live="polite" class="block whitespace-pre-line"></output>
          </details>
          <section data-throughing-panel hidden>
            <h2>Paired Throughing section</h2>
            <div class="dimensional-fields">
              <label>Subject
              <select data-through-subject>
                <option value="point">Interior point</option>
                <option value="lower">Lower contact · XXVI</option>
                <option value="upper">Upper contact · XXV</option>
                <option value="optical">Finite optical diagonal</option>
              </select></label>
              <label>Optical direction
              <select data-through-direction>
                <option value="forward">Forward</option>
                <option value="reverse">Reciprocal</option>
              </select></label>
            </div>
            <output data-throughing aria-live="polite"></output>
          </section>
          <section>
            <h2>Table stock</h2>
            <dl class="dimensional-dimensions">
              <div>
                <dt>Outer radius</dt><dd data-table="radius"></dd>
              </div>
              <div>
                <dt>Bore radius</dt><dd data-table="bore"></dd>
              </div>
              <div>
                <dt>Thickness</dt><dd data-table="thickness"></dd>
              </div>
              <div>
                <dt>Stock limits</dt><dd data-table="limits"></dd>
              </div>
            </dl>
            <p>Pivot occupies the bore region. Through-passage remains held.</p>
          </section>
          <section>
            <h2>Signed RE-Referencing</h2>
            <div class="dimensional-fields">
              <label>From <select data-from></select></label>
              <label>Toward <select data-toward></select></label>
              <label>Chart
              <select data-chart><option>A</option><option>B</option></select></label>
            </div>
            <button type="button" data-reference>Regard this relation</button>
            <button type="button" data-return disabled>Return</button>
            <output data-signed aria-live="polite"></output>
          </section>
        </aside>
      </div>
      <section class="dimensional-contact-proof" data-contact-proof hidden>
        <h2>Paired contact frames</h2>
        <canvas
          data-contacts
          width="1200"
          height="675"
          role="img"
          aria-label="Same-scale sections of the lower and upper pivot contact"
        ></canvas>
        <div class="diorama-controls" aria-label="Contact frames">
          <button type="button" data-contact-frame="lower">Regard lower contact</button>
          <button type="button" data-contact-frame="upper">Regard upper contact</button>
          <button type="button" data-contact-play>Play silent paired preview</button>
          <button type="button" data-contact-stop disabled>Pause preview</button>
          <button type="button" data-contact-return disabled>Return from contact</button>
        </div>
        <output data-contact-status role="status"></output>
      </section>
      <details :if={@ninth} class="dimensional-contact-proof" data-restep-framing>
        <summary>RE-STEPPING Framing and discrete TURN</summary>
        <p>Use Signed RE-Referencing to change chart and Return.</p>
        <pre data-framing-current style="white-space:pre-wrap;overflow-wrap:anywhere"></pre>
        <div data-framing-turns>
          <h3>Owner-local COB TURN registrations</h3>
          <details :for={turn <- 0..2} data-framing-cell={turn}>
            <summary></summary>
            <button type="button" data-framing-regard={turn}>Regard this frame in the scene</button>
            <pre style="white-space:pre-wrap;overflow-wrap:anywhere"></pre>
          </details>
          <button type="button" data-framing-compare>Compare with current frame</button>
          <button type="button" data-framing-return>Return from Framing scene</button>
        </div>
        <pre data-framing-fold style="white-space:pre-wrap;overflow-wrap:anywhere"></pre>
        <h3>Archived Storybook Framing</h3>
        <canvas
          data-framing-story
          width="640"
          height="270"
          role="img"
          aria-label="Separate archived current and approaching signed faces and their local axes"
        ></canvas>
        <pre data-framing-archived style="white-space:pre-wrap;overflow-wrap:anywhere"></pre>
      </details>
      <details :if={@ninth} class="dimensional-contact-proof" data-eighth-panel>
        <summary>PIVOTING · EIGHTH</summary>
        <div class="diorama-controls">
          <button type="button" data-eighth-lock>LOCK the selected EIGHTH facet</button>
          <label>Detached orbit angle
          <input type="number" min="-90" max="90" step="any" value="0" data-eighth-angle /></label>
          <label>Fixed-Eye Bearing angle
          <input type="number" min="-90" max="90" step="any" value="0" data-eighth-aim /></label>
          <button type="button" data-eighth-regard>Apply signed Regarding</button>
          <button type="button" data-eighth-near>Nearer</button>
          <button type="button" data-eighth-far>Farther</button>
          <button type="button" data-eighth-section aria-pressed="false">Section</button>
          <button type="button" data-eighth-reciprocal>Regard reciprocal Bearing</button>
          <button type="button" data-eighth-return>Return from PIVOTING</button>
        </div>
        <p data-eighth-status role="status"></p>
        <pre data-eighth-reading style="white-space:pre-wrap;overflow-wrap:anywhere"></pre>
      </details>
      <details :if={@ninth} class="dimensional-contact-proof" data-zero-i-panel>
        <summary>0–I through the WHAT FOR UPON WHAT FOR Bar</summary>
        <div data-zero-i-reading></div>
        <div class="diorama-controls">
          <button type="button" data-zero-i-regard>Regard 0–I and the Near/Far apertures</button>
          <button type="button" data-zero-i-return>Return from 0–I</button>
        </div>
      </details>
      <section :if={@ninth} class="dimensional-contact-proof" data-five-comparison></section>
      <div class="dimensional-below">
        <section>
          <h2>Three .04 Platform offices</h2>
          <dl>
            <dt>WITHIN</dt><dd>Named enclosure and bounds still require a native match.</dd>
            <dt>OVER ACROSS</dt><dd>
              Signed endpoints on the appointed face still require a native match.
            </dd>
            <dt>FROM DOWN UNDER</dt><dd>
              Signed offset, face normal and support still require a native match.
            </dd>
          </dl>
          <p data-aperture></p>
        </section>
        <section>
          <h2>24 initial Stationings</h2>
          <p>
            Eight EIGHT³ corners and three inward source addresses each. These are finite coordinate references for Regarding.
          </p>
          <label>Source station <select data-station></select></label>
          <output data-station-reading aria-live="polite"></output>
        </section>
        <section>
          <h2>SLEEPERING POTIONING</h2>
          <p>
            Prepared visual comparison of the two appointed Footing lights and the Bell indicator.
          </p>
          <div class="dimensional-lights" data-phase="before">
            <span class="bug" aria-hidden="true"></span><span class="bug" aria-hidden="true"></span>
            <span class="bell">Bell · visual</span>
          </div>
          <div class="diorama-controls">
            <button type="button" data-condition="before" aria-pressed="true">Before</button>
            <button type="button" data-condition="conditioned" aria-pressed="false">Conditioned</button>
            <button type="button" data-condition="return" disabled>Return</button>
          </div>
          <output data-condition-status aria-live="polite"></output>
          <p>
            Native light and Ear Cupping/Bell binding remain held. Authorized source, presence, access and receipts carry.
          </p>
        </section>
      </div>
    </section>
    """
  end

  defp workshop(assigns) do
    assigns = assign(assigns, :lanterning, Lanterning.registry())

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
        data-lanterning={Jason.encode!(@lanterning)}
      >
        <header class="diorama-heading">
          <p class="diorama-overline">Engineering Hall · Storybooking</p>
          <h1>Diorama at Rest</h1>
          <a href="/workshop/diorama-at-rest?regard=dimension">Dimensional Regarding</a>
          <p>Standing FROM ZERO <span aria-hidden="true">·</span> Regarding only</p>
        </header>

        <ClothespinPanel.toy_box id="workshop-clothespin" />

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
                  <button
                    id="diorama-glass-reference"
                    type="button"
                    data-aperture="glass-reference"
                    disabled
                  >Regard registered Glass face</button>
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
                  <button
                    id="diorama-lanterns"
                    type="button"
                    data-aperture="lanterns"
                    aria-controls="diorama-lanterning-appointments"
                    aria-expanded="false"
                  >
                    Lanterning · {Lanterning.appointment(Lanterning.inaugural())["label"]}
                  </button>
                  <div
                    id="diorama-lanterning-appointments"
                    class="diorama-controls"
                    role="group"
                    aria-label="RE-Appoint Lanterning FROM HERE"
                    hidden
                  >
                    <button
                      :for={{label, count} <- Lanterning.choices()}
                      id={"diorama-lanterning-#{count}"}
                      type="button"
                      data-lantern-count={count}
                      aria-pressed={to_string(count == Lanterning.inaugural())}
                    >
                      {label}
                    </button>
                  </div>
                  <output id="diorama-footholding" aria-live="polite">
                    {Lanterning.inscription(Lanterning.inaugural())}
                  </output>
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
end
