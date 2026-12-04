defmodule PublicSituationMachineTurnZeroWeb.CivicInstrumentView do
  use PublicSituationMachineTurnZeroWeb, :html

  alias PublicSituationMachineTurnZero.Architecture.CivicInstrument, as: Civic
  alias PublicSituationMachineTurnZeroWeb.{CardMotorView, ReciprocalRegistrationView}
  alias PublicSituationMachineTurnZeroWeb.ResponsiveApproachView, as: Responsive

  attr :cards, :map, default: nil
  attr :card_side, :string, default: "A"
  attr :card_objection, :any, default: nil
  attr :responsive, :map, default: nil
  attr :reciprocal_registration, :map, default: nil
  attr :owner, :string
  attr :build, :string
  attr :filing, :map
  attr :folder, :map
  attr :inspection, :boolean
  attr :card, :boolean
  attr :regarding, :map

  def appliance(assigns) do
    source = Civic.source()
    custody = :crypto.hash(:sha256, assigns.owner) |> Base.url_encode64(padding: false)

    assigns =
      assign(assigns,
        custody: custody,
        visible_regarding:
          if(assigns.inspection, do: assigns.regarding, else: Civic.regard("reference")),
        source: source,
        identity: source["registration"],
        registered: assigns.filing && assigns.filing["revision"] == source["filing"]
      )

    ~H"""
    <main
      :if={@registered}
      id="civic-instrument"
      class="toy-box-opening civic-instrument"
      data-build={@build}
      data-medium={@identity["id"]}
      data-holding={@folder && @folder["id"]}
      data-standing={if @folder, do: "ready", else: "arrival"}
      data-election={@visible_regarding.election}
    >
      <header>
        <h1>
          {if @cards,
            do: "YOUR VERY OWN COMPUTATORIUM FROM HERE.",
            else: "YOUR VERY OWN SITUATIONING DOLLHOUSE THEATRE FROM HERE"}
        </h1>
      </header>
      <div class="toy-box-apparatus">
        <div
          id="civic-aperture"
          phx-hook="CivicGesture"
          data-responsive={
            @responsive && @folder && (!(@cards && @cards["engaged"]) || @cards["ordinal"] == 9) &&
              "true"
          }
          data-card-active={@cards && @cards["engaged"] && "true"}
          data-custody={@custody}
          data-holding={@folder && @folder["id"]}
          data-election={@regarding.election}
          data-inspection={to_string(@inspection)}
        >
          <svg
            id="civic-glass"
            viewBox="0 0 600 600"
            tabindex="0"
            role="button"
            phx-keydown="civic-puff"
            phx-key="Enter"
            aria-label="Glass · PUFFING"
          >
            <rect class="toy-box-frame" x="1" y="1" width="598" height="598" rx="9" />
            <circle class="toy-box-outer" cx="300" cy="300" r="284" />
            <g
              :if={!@folder && !(@cards && @cards["engaged"])}
              class="civic-bobbining"
              id="civic-rest"
              aria-label="THE PUBLIC SITUATION MACHINE"
            >
              <CardMotorView.inscription :if={@cards} />
              <polyline
                :for={points <- Civic.inscription()}
                :if={!@cards}
                class="arrival-letter"
                points={Civic.points(points)}
              />
              <polyline
                :for={points <- Civic.plot(@identity["cob"]["paths"], :cob)}
                class="arrival-meridian"
                points={Civic.points(points)}
              />
            </g>
            <CardMotorView.geometry
              :if={@cards && @cards["engaged"]}
              state={@cards}
              side={@card_side}
            />
            <Responsive.stage
              :if={
                @folder && @responsive && (!(@cards && @cards["engaged"]) || @cards["ordinal"] == 9)
              }
              state={@responsive}
              identity={@identity}
              specimen={@source["specimen"]}
            />
            <g :if={@folder && !@responsive} id="civic-theatre">
              <g id="civic-cross" data-world={Jason.encode!(@source["cross"]["point"])}>
                <polyline
                  :for={points <- Civic.cross_paths()}
                  class="toy-box-cross"
                  points={Civic.points(points)}
                />
              </g>
              <g :for={section <- @source["wedgings"]} data-wedging={section["id"]}>
                <polyline
                  :for={points <- Civic.plot([section["floor"], section["opening"]], :theatre)}
                  points={Civic.points(points)}
                  class="civic-wedging"
                />
              </g>
            </g>
            <g
              :if={@inspection}
              id="civic-projection"
              data-specimen={@source["specimen"]["id"]}
              data-source={@source["specimen"]["source"]["revision"]}
              data-locality={Jason.encode!(@source["specimen"]["plane"]["center"])}
              data-term={@source["specimen"]["term"]}
              data-turn={@source["specimen"]["turn"]}
              data-ancestry={Enum.join(@source["specimen"]["ancestry"], " → ")}
              data-distance={@regarding.distance}
              data-span={@regarding.optical_span}
            >
              <polyline
                :for={points <- @regarding.paths}
                points={Civic.points(points)}
                class="arrival-stringing"
              />
            </g>
            <g
              :if={@card}
              id="civic-card-geometry"
              data-station={@source["card"]["address"]}
              data-locality={Jason.encode!(@source["card"]["datum"])}
            >
              <rect x="34" y="45" width="114" height="91" rx="4" class="civic-card-frame" />
              <text x="43" y="127" class="civic-card-label">PUFFING · TUBE</text>
              <polyline
                :for={points <- Civic.plot(@source["card"]["paths"], :card)}
                points={Civic.points(points)}
                class="arrival-letter"
              />
            </g>
          </svg>
          <button
            id="civic-reservation"
            type="button"
            phx-click="civic-card"
            aria-expanded={to_string(@card)}
            aria-controls="civic-card"
            aria-label="RAIL LINE Reservationing"
          >
            <span aria-hidden="true">◈</span>
          </button>
        </div>
        <CardMotorView.panel
          :if={@cards}
          state={@cards}
          side={@card_side}
          folder={@folder}
          filing={@filing}
          objection={@card_objection}
        />
        <Responsive.extents
          :if={@folder && @responsive && @responsive.consoles}
          state={@responsive}
        />
        <aside :if={@card} id="civic-card" aria-labelledby="civic-card-title">
          <h2 id="civic-card-title">{@source["card"]["label"]}</h2>
          <p>{@source["card"]["office"]}</p>
          <p>{@source["card"]["address"]} · {coordinates(@source["card"]["datum"])}</p>
          <p>Prospective Wayfinding toward the Horn and Mixing Region.</p>
          <a href={card_source(@source["card"]["source"])}>Exact source</a>
        </aside>
        <ReciprocalRegistrationView.diorama
          :if={@folder && @reciprocal_registration}
          state={@reciprocal_registration}
        />
        <section id="civic-instrument-reading" aria-labelledby="civic-reading-title" hidden={!@folder}>
          <h2 id="civic-reading-title">OUT-Reading-Menting</h2>
          <p id="civic-relation">
            {if @folder,
              do: "Standing FROM WITHIN · ROUNDABOUT readying",
              else: "STEADY + STEADY · COB at rest"}
          </p>
          <Responsive.readback :if={@responsive} state={@responsive} />
          <dl>
            <dt>Sacral PITTONING</dt><dd>{coordinates(@identity["sacral"])}</dd>
            <dt>HIP localities</dt><dd>
              {coordinates(@identity["hips"]["left"])} / {coordinates(@identity["hips"]["right"])}
            </dd>
            <dt>Traversaling Seat / Seat Cup</dt><dd>
              {coordinates(@identity["seat"])} / {coordinates(@source["cup"]["point"])}
            </dd>
            <dt>Back Plane normal / Eye TWO</dt><dd>
              {coordinates(@identity["backComparison"]["normal"])} / {coordinates(@identity["eye"])}
            </dd>
            <dt>Native Monitor and signed offset</dt><dd>
              {coordinates(@identity["monitor"]["stock"])} · {rounded(
                @identity["monitor"]["seatOffset"]
              )} World extents
            </dd>
            <dt>NINTH PERCH / Standinging Landinging</dt><dd>
              {coordinates(@identity["perch"])} / {coordinates(@identity["landinging"])}
            </dd>
            <dt>Stage Apron hinge reference</dt><dd>{coordinates(@identity["apron"]["hinge"])}</dd>
            <dt>Projectioning Cross</dt><dd>
              {coordinates(@source["cross"]["point"])} · FROM HERE TOWARD UP OVER ACROSS
            </dd>
            <dt>Current Regarding distance</dt><dd id="civic-distance">
              {rounded(@visible_regarding.distance)} World extents
            </dd>
            <dt>Elected Bearing / TURN index</dt>
            <dd>
              {if @inspection,
                do: "YT TOWARD YT TOWARD HERE ON HERE AT HERE",
                else: "FROM HERE · medium"} · fixed TURN
            </dd>
            <dt>Monitor angle</dt><dd id="civic-span">
              {rounded(@visible_regarding.angle)}°
            </dd>
            <dt :if={@inspection}>Specimen projected width</dt>
            <dd :if={@inspection} id="civic-specimen-width">
              {rounded(@regarding.optical_span)} projection units
            </dd>
          </dl>
          <p :if={@folder} id="civic-holding">GROUNDING EN-STANDING-MENTING · {@folder["id"]}</p>
          <button
            :if={@folder}
            id="civic-inspection"
            phx-click="civic-inspection"
            type="button"
            aria-expanded={to_string(@inspection)}
          >Inspect the Regarding reference</button>
          <div :if={@inspection} id="civic-comparison">
            <p>Fixed Bookshelf specimen · YT TOWARD YT TOWARD HERE ON HERE AT HERE</p>
            <p id="civic-seat-profile">
              Traversaling Seat Cup profile · {Enum.map_join(
                @source["cup"]["profile"],
                " / ",
                &coordinates/1
              )}.
              Sounding Cup · {coordinates(@source["soundingCup"]["anchor"])}.
            </p>
            <button
              :for={
                {election, title} <- [
                  {"approach", "Approach"},
                  {"withdraw", "Withdraw"},
                  {"reference", "Return to Reference"}
                ]
              }
              id={"civic-" <> election}
              phx-click="civic-distance"
              phx-value-election={election}
              aria-pressed={to_string(@regarding.election == election)}
              type="button"
            >{title}</button>
            <p>
              Illustrative equal-width screens · two feet and ten feet. World-to-feet calibration and physical mounting YELLOW.
            </p>
            <a href="/machine?toy_box=1">Optional Toy Box</a>
          </div>
        </section>
      </div>
      <footer>THE PUBLIC SITUATION MACHINE</footer>
    </main>
    <p :if={!@registered} role="alert">
      The Civic Instrument’s required registration is unavailable.
    </p>
    """
  end

  defp coordinates(points), do: Enum.map_join(points, ", ", &rounded/1)
  defp rounded(value), do: :erlang.float_to_binary(value * 1.0, decimals: 3)

  defp card_source(source),
    do:
      "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/#{source["revision"]}/#{source["path"]}##{source["fragment"]}"
end
