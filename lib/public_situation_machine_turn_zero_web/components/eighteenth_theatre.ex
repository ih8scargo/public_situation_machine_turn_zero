defmodule PublicSituationMachineTurnZeroWeb.EighteenthTheatre do
  use PublicSituationMachineTurnZeroWeb, :html

  attr :filing, :map, required: true
  attr :build, :string, required: true
  attr :owner, :string, required: true

  def arrival(assigns) do
    key = :crypto.hash(:sha256, assigns.owner) |> Base.url_encode64(padding: false)
    assigns = assign(assigns, :arrival_key, key)

    ~H"""
    <main
      :if={@filing}
      id="direct-arrival"
      class="toy-box-opening direct-arrival"
      data-build={@build}
      data-key={@arrival_key}
      data-registration={@filing["revision"]}
      phx-hook="DirectArrival"
      phx-update="ignore"
    >
      <header>
        <p>PUBLIC-SITUATION-MACHINE-</p>
        <h1>Your Very Own Situationing Dollhouse Theatre From Here</h1>
      </header>
      <div class="toy-box-apparatus">
        <svg
          id="arrival-glass"
          viewBox="0 0 600 600"
          tabindex="0"
          role="group"
          aria-label="Bug-Eyed Glass. Tap to PUFF or draw a circle to stand FROM WITHIN."
        >
          <rect class="toy-box-frame" x="1" y="1" width="598" height="598" rx="9" />
          <circle class="toy-box-outer" cx="300" cy="300" r="284" />
          <g id="arrival-theatre"></g>
          <g
            id="arrival-insignia"
            aria-label="Established THE PUBLIC SITUATION MACHINE lettering curvature"
          >
          </g>
          <g id="arrival-cob"></g>
          <g id="arrival-projection"></g>
          <polyline id="arrival-trace" points="" />
        </svg>
        <p id="arrival-bearing" aria-live="polite">STEADY + STEADY · COB AT REST</p>
        <nav class="arrival-affordments" aria-label="Coming Aboard">
          <button id="arrival-puff" type="button">Tap to PUFF</button>
          <button id="arrival-within" type="button">Stand FROM WITHIN</button>
          <a href="/machine?toy_box=1">Open the Toy Box</a>
        </nav>
        <div id="arrival-holding" hidden></div>
        <div id="arrival-particular" hidden>
          <button :for={file <- @filing["materials"]} type="button" data-arrival-file={file["id"]}>
            {file["title"]}
          </button>
          <button id="arrival-reciprocal" type="button">Regard OVER ACROSS</button>
        </div>
        <details id="arrival-registration">
          <summary>Medium STEADY + STEADY · OUT-Reading-Menting</summary>
          <dl id="arrival-registration-reading"></dl>
        </details>
      </div>
    </main>
    <p :if={!@filing} role="alert">The registered Groundward Filing is unavailable.</p>
    """
  end

  attr :filing, :map, required: true
  attr :build, :string, required: true

  attr :card_events, :boolean, default: false
  attr :return_to, :string, default: nil
  attr :circular_to, :string, default: nil

  attr :inscription, :string, default: "PULL THE TAB TO STAND OPEN THE TOY BOX FROM HERE."

  def opening(assigns) do
    ~H"""
    <main
      :if={@filing}
      id="toy-box-opening"
      class="toy-box-opening"
      data-build={@build}
      data-registration={@filing["revision"]}
      data-standing="closed"
      data-card-events={if @card_events, do: "true"}
      phx-hook="ToyBoxOpening"
      phx-mounted={JS.ignore_attributes(~w(data-standing data-medium data-receiving data-gap))}
      phx-update="ignore"
    >
      <header>
        <p>PUBLIC-SITUATION-MACHINE-</p>
        <h1>Your Very Own Situationing Dollhouse Theatre From Here</h1>
        <a :if={@return_to} href={@return_to}>Return to Coming Aboard</a>
        <a :if={@circular_to} href={@circular_to}>Earlier circular Toy Box Inspectioning</a>
      </header>
      <div class="toy-box-apparatus">
        <div id="toy-box-aperture" class="toy-box-aperture">
          <svg
            viewBox="0 0 600 600"
            aria-label="The centered Projectioning Cross and FOUR CUBICAL"
            role="img"
          >
            <rect class="toy-box-frame" x="1" y="1" width="598" height="598" rx="9" />
            <circle class="toy-box-outer" cx="300" cy="300" r="285" />
            <path class="toy-box-cross" d="M15 300H585 M300 15V585" />
            <g id="toy-box-four"></g>
            <g id="toy-box-seam"></g>
          </svg>
        </div>
        <svg id="toy-box-passage" class="toy-box-passage" aria-hidden="true" hidden>
          <g id="toy-box-projection"></g>
        </svg>
        <button
          id="toy-box-tab"
          type="button"
          class="toy-box-tab"
          aria-describedby="toy-box-invitation"
          aria-label={@inscription}
          aria-controls="toy-box-ground"
          aria-expanded="false"
        >
          <svg viewBox="0 0 88 88" aria-hidden="true">
            <rect x="2" y="2" width="84" height="84" rx="3" />
            <circle cx="44" cy="44" r="18" />
          </svg>
        </button>
        <p id="toy-box-invitation">{@inscription}</p>
        <section id="toy-box-ground" class="toy-box-ground" aria-labelledby="toy-box-folder" hidden>
          <h2 id="toy-box-folder">GROUNDING EN-STANDING-MENTING</h2>
          <p id="toy-box-receiving">HERE Square · introductory Holding</p>
          <button id="toy-box-return" type="button">Return to the closed Toy Box</button>
        </section>
        <output id="toy-box-notice" class="sr-only" aria-live="polite"></output>
      </div>
    </main>
    <p :if={!@filing} role="alert">The registered Groundward Filing is unavailable.</p>
    """
  end

  attr :filing, :map, required: true
  attr :state, :map, required: true
  attr :build, :string, required: true
  attr :role, :atom, required: true

  def appliance(%{filing: nil} = assigns) do
    ~H"""
    <main class="eighteenth">
      <h1>Your Very Own Situationing Dollhouse Theatre From Here</h1>
      <p id="eighteenth-filing-unavailable" role="alert">
        The registered Groundward Filing is unavailable. Recover the exact private fixture.
      </p>
    </main>
    """
  end

  def appliance(assigns) do
    assigns = assign(assigns, view: if(assigns.role == :tf, do: "B", else: "A"))

    ~H"""
    <main
      id="eighteenth-machine"
      class="eighteenth"
      phx-hook="EighteenthTheatre"
      phx-update="ignore"
      data-build={@build}
      data-role={@role}
      data-filing={Jason.encode!(@filing)}
      data-standing={Jason.encode!(@state)}
    >
      <a class="eighteenth-skip" href="#eighteenth-aperture">Skip to the aperture</a>
      <header class="eighteenth-header">
        <div>
          <p class="eighteenth-wordmark">PUBLIC-SITUATION-MACHINE-</p>
          <h1>Your Very Own Situationing Dollhouse Theatre From Here</h1>
        </div>
        <div class="eighteenth-custody">
          <a
            id="eighteenth-reciprocal"
            href={if @role == :tf, do: "/machine", else: "/machine/tf"}
          >
            {if @role == :tf, do: "Regard from HERE · A", else: "Regard OVER ACROSS · B"}
            <.icon name="hero-arrow-up-right" class="size-4" />
          </a>
          <details>
            <summary>Private read-only · View {@view}</summary>
            <p>Human Furnishing · inaugural PRETEND</p>
            <code>{@build}</code>
            <p>
              <a href="https://github.com/ih8scargo/public_situation_machine_turn_zero/pull/19">
                Seventeenth F · historical custody
              </a>
            </p>
          </details>
        </div>
      </header>

      <section class="eighteenth-stage" aria-labelledby="eighteenth-stage-title">
        <h2 id="eighteenth-stage-title" class="sr-only">The centered Bug-Eyed CROSS</h2>
        <output id="eighteenth-stage-status" class="sr-only">Centered · NINTH PERCH</output>
        <div id="eighteenth-square" class="eighteenth-square">
          <svg
            id="eighteenth-aperture"
            viewBox="0 0 600 600"
            role="group"
            tabindex="0"
            aria-labelledby="eighteenth-aperture-title"
          >
            <title id="eighteenth-aperture-title">Centered Bug-Eyed Regarding toward NINTH</title>
            <defs>
              <clipPath id="eighteenth-lens">
                <circle cx="300" cy="296" r="254" />
              </clipPath>
              <radialGradient id="eighteenth-depth">
                <stop offset="0" stop-color="#243d41" />
                <stop offset="1" stop-color="#112528" />
              </radialGradient>
            </defs>
            <rect
              x="2"
              y="2"
              width="596"
              height="596"
              rx="8"
              fill="url(#eighteenth-depth)"
              class="eighteenth-cross-frame"
            />
            <circle cx="300" cy="296" r="254" fill="#173134" />
            <circle cx="300" cy="296" r="254" class="eighteenth-rim" />
            <g id="eighteenth-model" clip-path="url(#eighteenth-lens)"></g>
          </svg>
          <button
            id="eighteenth-pull"
            class="eighteenth-pull"
            type="button"
            data-stage-operation="fold"
            data-direction="down"
            aria-label="Pull down the Stage Apron"
          >
            <.icon name="hero-chevron-down" class="size-4" /> Pull the Apron
          </button>
          <div id="eighteenth-apron-folds" class="eighteenth-apron-folds" hidden>
            <button
              type="button"
              id="eighteenth-fold-up"
              data-stage-operation="fold"
              data-direction="up"
            >Fold UP</button>
            <button
              type="button"
              id="eighteenth-refold"
              data-stage-operation="fold"
              data-direction="folded"
            >Re-fold</button>
            <button type="button" id="eighteenth-return" data-stage-operation="return">Return to NINTH</button>
          </div>
          <button
            type="button"
            id="eighteenth-board"
            class="eighteenth-board"
            data-stage-operation="puff"
          >
            Stand FROM WITHIN
          </button>
          <button
            type="button"
            id="eighteenth-cob-surface"
            class="eighteenth-cob-surface"
            aria-controls="eighteenth-perch"
            aria-expanded="false"
          >
            Furnish the NINTH PERCH
          </button>
          <details
            class="eighteenth-readout"
            id="eighteenth-situated"
            aria-labelledby="eighteenth-local-title"
          >
            <summary id="eighteenth-local-title" aria-label="Read the elected Thing">
              NINTH PERCH
            </summary>
            <div class="eighteenth-inscription">
              <div id="eighteenth-local"></div>
              <div id="eighteenth-furnished" hidden></div>
            </div>
          </details>
          <section
            class="eighteenth-flat"
            id="eighteenth-perch"
            aria-labelledby="eighteenth-flat-title"
            hidden
          >
            <div class="eighteenth-flat-head">
              <div>
                <h2 id="eighteenth-flat-title">NINTH PERCH</h2>
                <p id="eighteenth-perch-course" class="eighteenth-perch-course">
                  ZERO · WEDGING · TWO Cross
                </p>
              </div>
              <div id="eighteenth-adjacent" class="eighteenth-actions">
                <button type="button" id="eighteenth-globular">Return to globular COB</button>
                <span id="eighteenth-flat-address">HERE · 09</span>
              </div>
            </div>
            <div class="eighteenth-courses" id="eighteenth-configurations">
              <%= for course <- ["here", "across"] do %>
                <div class="eighteenth-course">
                  <h3>
                    {if course == "here", do: "FOR HERE", else: "OVER ACROSS TOWARD LANDINGING"}
                  </h3>
                  <div class="eighteenth-config-row">
                    <%= for cell <- Enum.filter(@filing["configuration"], &(&1["course"] == course)) do %>
                      <button
                        type="button"
                        id={"eighteenth-" <> course <> "-" <> to_string(cell["ordinal"])}
                        data-stage-operation="configuration"
                        data-course={course}
                        data-ordinal={cell["ordinal"]}
                        data-origin={cell["register"]}
                        data-span={cell["span"]}
                        title={cell["title"]}
                        aria-label={"#{cell["ordinal"]} · #{cell["title"]}"}
                      >
                        {cell["ordinal"]}
                      </button>
                    <% end %>
                  </div>
                </div>
              <% end %>
            </div>
            <svg
              id="eighteenth-flat-sheet"
              class="eighteenth-flat-plot"
              viewBox="0 0 340 132"
              aria-label="Live corresponding Flat Presentationing"
              role="img"
            >
              <g id="eighteenth-flat-model"></g>
            </svg>
            <output id="eighteenth-flat-bearing"></output>
            <details id="eighteenth-file-drawer" class="eighteenth-file-drawer">
              <summary>Groundward Files</summary>
              <div class="eighteenth-file-strip" aria-label="Groundward File Files">
                <%= for file <- @filing["materials"] do %>
                  <button
                    id={"eighteenth-file-" <> Path.rootname(file["filename"])}
                    type="button"
                    data-stage-operation="point"
                    data-id={file["id"]}
                  >
                    <.icon name="hero-document" class="size-4" /> {file["title"]}
                  </button>
                <% end %>
              </div>
            </details>
          </section>

          <details id="eighteenth-viewer" class="eighteenth-viewer">
            <summary>ROUNDABOUT Regarding</summary>
            <div id="eighteenth-camera" class="eighteenth-camera" aria-label="Independent Regarding">
            </div>
            <nav id="eighteenth-labels" aria-label="Situated Inscriptionings">
              <button type="button" data-label-mode="OFF">OFF</button>
              <button type="button" data-label-mode="HOVER" aria-pressed="true">HOVER</button>
              <button type="button" data-label-mode="ALL">ALL</button>
            </nav>
          </details>
        </div>
        <output id="eighteenth-notice" class="sr-only" aria-live="polite">Point to a Thing to read its Standing.</output>
      </section>
    </main>
    """
  end
end
