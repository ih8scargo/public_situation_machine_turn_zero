defmodule PublicSituationMachineTurnZeroWeb.TheatreStandingView do
  use PublicSituationMachineTurnZeroWeb, :html

  alias PublicSituationMachineTurnZeroWeb.{ConjointDioramaView, SheetAugmentationView}

  alias PublicSituationMachineTurnZero.Architecture.{ClaspedPassage, TheatreStanding}

  attr :model, :map, required: true

  def stage(assigns) do
    ~H"""
    <g
      id="continuing-theatre"
      data-face={@model.face}
      data-nav={@model.chapter}
      data-turn={@model.turn}
      data-alignment={Jason.encode!(@model.alignment)}
      aria-label="The continuing Situationing Dollhouse Theatre"
    >
      <defs>
        <marker
          id="theatre-here-arrow"
          viewBox="0 0 10 10"
          refX="9"
          refY="5"
          markerWidth="5"
          markerHeight="5"
          orient="auto"
        >
          <path d="M 0 0 L 10 5 L 0 10 z" fill="#e9b879" />
        </marker>
      </defs>
      <circle cx="300" cy="300" r="300" fill="#0d181c" />
      <polyline
        :for={path <- @model.geometry}
        points={path_points(path.points, @model.face)}
        data-office={path.office}
        data-material={
          if path.office in ["material-wedging", "roundabout-material"] && @model.conjoint,
            do: get_in(@model.conjoint, [:history, :piece, "id"])
        }
        marker-end={if(path.office == "ground-arrow", do: "url(#theatre-here-arrow)")}
      />
      <polyline
        id="theatre-navigation-chain"
        points={path_points(Enum.map(@model.chain, & &1["point"]), @model.face)}
      />
      <polyline
        :if={!@model.conjoint}
        id="theatre-regarding-ray"
        points={path_points(@model.regarding_ray, @model.face)}
      />
      <polyline
        :if={@model.reading_ray}
        id="theatre-out-reading-ray"
        points={path_points(@model.reading_ray, @model.face)}
      />
      <g
        :for={{station, i} <- Enum.with_index(@model.chain)}
        id={"theatre-station-" <> station["id"]}
        data-point={Jason.encode!(station["point"])}
        data-provisional={to_string(station["provisional"])}
        transform={position(station["point"], @model.face)}
      >
        <circle
          r={if(i == @model.chapter, do: 6, else: 3)}
          class={if(station["provisional"], do: "provisional")}
        />
        <text :if={station["id"] != "upward"} x="10" y="-7">
          {if(i == 0, do: "Crossing", else: i)}
        </text>
        <title>{station["title"]} · {station["source"]}</title>
      </g>
      <text
        :for={{label, point} <- @model.labels}
        class="theatre-thing-label"
        transform={position(point, @model.face)}
        x="7"
        y="13"
      >
        {label}
      </text>
      <g
        id="theatre-cob"
        transform={position(@model.cob, @model.face)}
        data-point={Jason.encode!(@model.cob)}
      >
        <circle r="12" />
        <path d="M -9,0 H 9 M 0,-9 V 9" />
        <text x="16" y="5">COB</text>
      </g>
    </g>
    """
  end

  attr :model, :map, required: true
  attr :state, :map, required: true
  attr :side, :string, required: true
  attr :primary, :boolean, default: true
  attr :objection, :any, default: nil

  def controls(assigns) do
    model = assigns.model
    state = assigns.state
    active = ClaspedPassage.active(state)
    fresh = Enum.find(state["versions"], &(get_in(&1, ["furnishing", "turn"]) == model.turn))
    address = if model.publication, do: model.publication.election["address"], else: [0, 0]

    assigns =
      assign(assigns,
        active: active,
        fresh: fresh,
        staged?:
          fresh && Enum.any?(ClaspedPassage.records(state), &(&1["material"] == fresh["id"])),
        wall_form:
          to_form(%{"u" => hd(address), "v" => List.last(address), "index" => "2"}, as: :wall),
        logic_form: to_form(%{"condition" => "seated", "effect" => "footing"}, as: :logic)
      )

    ~H"""
    <section id="theatre-standing-controls" data-diorama-controls>
      <div class="theatre-controls-head">
        <div>
          <span class="diorama-kicker">TURN {@model.turn} · {if @side == "A",
            do: "Appointed Regarding",
            else: "Reciprocal Bearing"} · Developed PRETEND</span>
          <h2>Surfacing Table</h2>
        </div>
        <div class="diorama-actions" aria-label="Navigationing Chaining">
          <button
            id="theatre-nav-back"
            type="button"
            phx-click="card-motor"
            phx-value-operation="theatre_nav"
            phx-value-delta="-1"
            disabled={@model.chapter == 0}
            aria-label="NAV-STEP back through the COB"
          >
            <.icon name="hero-arrow-left" class="size-4" />
          </button>
          <button
            id="theatre-nav-next"
            type="button"
            phx-click="card-motor"
            phx-value-operation="theatre_nav"
            phx-value-delta="1"
            disabled={@model.chapter == length(@model.chain) - 1}
            aria-label="NAV-STEP onward through the COB"
          >
            <.icon name="hero-arrow-right" class="size-4" />
          </button>
        </div>
      </div>
      <button
        id="diorama-reading-close"
        type="button"
        phx-click="diorama-reading"
        phx-value-office="close"
        aria-label="Return to ROUNDABOUT"
        class="theatre-close"
      >
        <.icon name="hero-x-mark" class="size-4" />
      </button>
      <p id="theatre-nav-read">{Enum.at(@model.chain, @model.chapter)["title"]}</p>
      <p id="theatre-wobbling" data-standing={@model.wobbling}>
        Wobbling {@model.wobbling} · presently FROM TURN {@model.turn}
      </p>
      <div class="diorama-actions" aria-label="Regarding the same Surfacing">
        <button
          :for={
            {id, label} <- [
              {"table", "Table"},
              {"standing", "Hold UP"},
              {"tail", "Regard THROUGH the Tail"}
            ]
          }
          id={"theatre-present-" <> id}
          type="button"
          phx-click="card-motor"
          phx-value-operation="theatre_present"
          phx-value-office={id}
          aria-pressed={to_string(@model.presentation == id)}
        >{label}</button>
      </div>
      <p :if={@objection} role="status" id="theatre-objection">{@objection}</p>

      <ConjointDioramaView.standing
        :if={@model.conjoint}
        model={@model.conjoint}
        furnishing={@model.furnishing}
        side={@side}
        active={@active}
        primary={@primary}
        publication={@model.publication}
        next={@model.next}
        turn={@model.turn}
      />

      <details id="theatre-instrument" phx-mounted={JS.ignore_attributes("open")}>
        <summary>Marks UP ON the Surfacing</summary>
        <p>
          THIS ONE SURFACING TABLE STANDING HERE FOR STANDING UP FROM HERE, THROUGHBY WHICH THIS ONE COB FROM HERE STANDS UP FROM HERE BY ONE, THROUGHBY STANDING OUT FROM HERE BY ONE.
        </p>
        <dl class="theatre-readings">
          <%= for {label, coordinate} <- Enum.sort(@model.marks) do %>
            <dt>{label}</dt><dd>{vector(coordinate)}</dd>
          <% end %>
          <dt>HERE line</dt><dd>{vector(@model.axis["from"])} → {vector(@model.axis["toward"])}</dd>
          <dt>Crossing UP FROM Table</dt>
          <dd id="theatre-initial-crossing">
            {metric(@model.crossing.rise)} extent · {vector(@model.crossing.from_table)}
          </dd>
          <dt>Perch upon NINE · finite bar</dt><dd>
            {metric(@model.bar_extent)} extents · ordered stock in the Diorama
          </dd>
        </dl>
      </details>

      <SheetAugmentationView.instrument
        :if={@model.turn >= 9}
        state={@state}
        side={if(@primary, do: "A", else: "B")}
      />

      <details id="theatre-reference" phx-mounted={JS.ignore_attributes("open")}>
        <summary>LOCKING and RE-Referencing</summary>
        <div class="diorama-actions">
          <button
            :for={subject <- TheatreStanding.subjects()}
            id={"theatre-lock-" <> subject}
            type="button"
            phx-click="card-motor"
            phx-value-operation="theatre_lock"
            phx-value-id={subject}
            aria-pressed={to_string((@model.locked && @model.locked["thing"] == subject) || false)}
          >
            {String.capitalize(subject)}
          </button>
          <button
            :if={@model.locked}
            id="theatre-unlock"
            type="button"
            phx-click="card-motor"
            phx-value-operation="theatre_unlock"
          >Release reference</button>
        </div>
        <p :if={@model.locked} id="theatre-locked" data-reference={@model.locked["thing"]}>
          Locked {@model.locked["thing"]} · TURN {@model.locked["turn"]} · {vector(
            @model.locked["point"]
          )}
        </p>
        <dl :if={@model.locked} class="theatre-readings">
          <%= for {subject, delta} <- Enum.sort(@model.subjects) do %>
            <dt>{subject}</dt><dd>{vector(delta)}</dd>
          <% end %>
        </dl>
      </details>

      <details id="theatre-groundward" phx-mounted={JS.ignore_attributes("open")}>
        <summary>Groundward Folder · Seat · Airiness Gauge</summary>
        <p>THIS ONE TERRESTRIAL COMPUTER FROM HERE · signed active Folder</p>
        <p
          :if={@model.material.registered}
          id="theatre-groundward-file"
          data-material={@model.material.registered["id"]}
        >
          File {@model.material.registered["id"]} · authored TURN {@model.material.registered[
            "furnishing"
          ]["turn"]}
        </p>
        <p>REAL PRETEND TERRESTRIAL COMPUTER · Groundward segmented Folder</p>
        <p>PRETEND PRETEND TERRESTRIAL COMPUTER · reciprocal WEDGING comparison</p>
        <figure class="theatre-ground-plan">
          <svg
            viewBox="-1 -1 2 2"
            role="img"
            aria-label="Copper segmentationing through the Groundward Folder, seen from above"
          >
            <polyline
              :for={ring <- @model.ground_plan.rings}
              points={ground_points(ring, @model.ground_plan.center)}
              class="folder-ring"
            />
            <polyline
              points={ground_points(@model.ground_plan.wire, @model.ground_plan.center)}
              class="folder-wire"
            />
          </svg>
          <figcaption>
            Groundward Folder from above · copper reference through sacral PITTONING
          </figcaption>
        </figure>
        <p id="theatre-groundward-extent">
          FROM (0,0) THROUGH (0,1) · horizontal {metric(
            @model.grounding["roomingCell"]["horizontalExtent"]
          )} · HERE to Table {metric(@model.grounding["hereToTable"])}.
        </p>
        <p>
          Sacral PITTONING {vector(@model.grounding["pittoning"])} · Seat {vector(
            @model.grounding["seat"]
          )}.
        </p>
        <p>
          Seat {@model.gauge.seat["standing"]} · {if @model.gauge.seat["prepared"],
            do: "ONE prepared Motor extent",
            else: "Motor at rest"}.
          Expressly delegated Monitorship has no registered grant here.
        </p>
        <p id="theatre-gauge">
          Oscillationing Airiness Gauge · projected SEVEN {metric(
            @model.gauge.projection["particular"] || 0
          )} ·
          pressure, oscillation and finite transmission YELLOW.
        </p>
      </details>

      <details id="theatre-wall" phx-mounted={JS.ignore_attributes("open")}>
        <summary>Wall election · Lanterning Bugs · qualified RE-STEP</summary>
        <.form :if={@primary} for={@wall_form} id="theatre-wall-form" phx-submit="theatre-wall">
          <div class="theatre-form-grid">
            <.input field={@wall_form[:u]} type="number" label="Signed U" step="any" required />
            <.input field={@wall_form[:v]} type="number" label="Signed V" step="any" required />
            <.input
              field={@wall_form[:index]}
              type="select"
              label="SEVEN"
              options={[{"AT REST", "0"}, {"¼", "1"}, {"½", "2"}, {"¾", "3"}, {"Full", "4"}]}
            />
          </div>
          <button type="submit">Furnish this HERE HERE</button>
        </.form>
        <p
          :if={@model.publication}
          id="theatre-wall-election"
          data-address={Jason.encode!(@model.publication.election["address"])}
          data-needle={Jason.encode!(@model.publication.plane["needle"])}
        >
          Signed HERE HERE {vector(@model.publication.plane["center"])} ·
          SEVEN {metric(@model.publication.election["fraction"])}
        </p>
        <.form
          :if={@primary && @model.publication}
          for={@logic_form}
          id="theatre-logic-form"
          phx-submit="theatre-logic"
        >
          <div class="theatre-form-grid">
            <.input
              field={@logic_form[:condition]}
              type="select"
              label="IF · Lanterning Bug"
              options={[
                {"Exact String held and Seat prepared", "seated"},
                {"COB took up the receiving Purchase Angle", "purchase"}
              ]}
            />
            <.input
              field={@logic_form[:effect]}
              type="select"
              label="THEN · Lanterning Bug"
              options={[
                {"Regard the receiving Footing", "footing"},
                {"Regard the return from the retained PIN", "return"}
              ]}
            />
          </div>
          <button type="submit">Register IF–THEN</button>
        </.form>
        <p :if={@model.rule} id="theatre-rule" data-ready={to_string(@model.rule["ready"])}>
          {case @model.rule["result"] do
            "footing" -> "The receiving Footing is available FOR Regarding."
            "return" -> "The retained PIN and returning line are available FOR Regarding."
            _ -> "Awaiting the elected IF condition."
          end}
        </p>
        <div :if={@primary && !@model.conjoint} class="diorama-actions">
          <button
            :if={@fresh && !@active && !@staged?}
            id="theatre-stage"
            type="button"
            phx-click="card-motor"
            phx-value-operation="stage_clasped"
            phx-value-id={@fresh["id"]}
          >Stage this exact String</button>
          <button
            :if={!@model.gauge.seat["taken"]}
            id="theatre-take-seat"
            type="button"
            phx-click="card-motor"
            phx-value-operation="take_seat"
          >Take the Seat</button>
          <button
            :if={@model.gauge.seat["taken"]}
            id="theatre-leave-seat"
            type="button"
            phx-click="card-motor"
            phx-value-operation="leave_seat"
          >Leave the Seat</button>
          <button
            :if={!@model.gauge.seat["puffed"]}
            id="theatre-puff"
            type="button"
            phx-click="card-motor"
            phx-value-operation="puff_seat"
          >Furnish PUFFING</button>
          <button
            :if={@active && @active["receivingPurchase"] && !@active["purchaseTaken"]}
            id="theatre-receive"
            type="button"
            phx-click="card-motor"
            phx-value-operation="take_receiving_purchase"
            phx-value-id={@active["material"]}
          >COB takes up the receiving Purchase Angle</button>
          <button
            :if={@model.publication && @active}
            id="theatre-re-step"
            type="button"
            phx-click="card-motor"
            phx-value-operation="open_pocket"
            phx-value-id={@model.next["key"]}
            phx-value-preceding={@model.turn}
          >
            {if @active["standing"] == "PROVISIONALLY PINNED",
              do: "Confirm and RE-ZIPPER",
              else: "PRETEND RE-STEP"}
          </button>
        </div>
      </details>

      <details
        :if={@model.elections != []}
        id="theatre-retained-elections"
        phx-mounted={JS.ignore_attributes("open")}
      >
        <summary>Retained HERE HERE · qualified TURNs</summary>
        <dl class="theatre-readings">
          <%= for election <- @model.elections do %>
            <dt>TURN {election.turn} · FROM TURN {election.exact["from"]}</dt>
            <dd
              id={"theatre-election-turn-#{election.turn}"}
              data-address={Jason.encode!(election.exact["address"])}
              data-fraction={election.exact["fraction"]}
            >
              AT {vector(election.exact["address"])} · SEVEN {metric(election.exact["fraction"])} ·
              received {vector(election.receiving)} · Footing {vector(election.footing)} ·
              IF {election.condition} · THEN {election.effect}
            </dd>
          <% end %>
        </dl>
      </details>
      <details id="theatre-footing" phx-mounted={JS.ignore_attributes("open")}>
        <summary>FROM NINTH · Footings through the fold · receiving purchase</summary>
        <p id="theatre-five">
          Signed FROM NINTH {vector(@model.correspondence.ninth)} · AWAY FROM TWO TOWARD ZERO · structural FIVE {vector(
            @model.correspondence.five
          )} · THREE {@model.correspondence.three} · FOUR {@model.correspondence.four}.
          SEVEN {metric(@model.correspondence.seven["particular"] || 0)} · reciprocal residual {metric(
            @model.correspondence.seven["reciprocalResidual"]
          )}. SIX and EIGHT AT REST.
        </p>
        <dl class="theatre-readings">
          <%= for {name, footing} <- Enum.sort(@model.fold.sections), footing do %>
            <dt>{name} Footing · {footing["section"]}</dt><dd>{vector(footing["receiving"])}</dd>
          <% end %>
          <dt :if={@model.fold.pin}>Preceding YT PIN</dt>
          <dd :if={@model.fold.pin}>{vector(@model.fold.pin.point)} · TURN {@model.fold.pin.turn}</dd>
          <dt>YT axle · finite comparison</dt><dd>
            {Enum.map_join(@model.fold.axle, " → ", &vector/1)}
          </dd>
          <dt :if={@model.fold.pin_to_axle}>PIN to native axle end</dt>
          <dd :if={@model.fold.pin_to_axle}>
            {metric(@model.fold.pin_to_axle)} extents · coupling YELLOW
          </dd>
          <dt>One-tenth /12 plane comparison</dt><dd>
            {vector(@model.fold.stock)} · loaded fit YELLOW
          </dd>
        </dl>
        <p :if={@model.purchase} id="theatre-purchase">
          THIS ONE PURCHASE ANGLE FOR THIS ONE TURN · {metric(
            get_in(@model.purchase, ["charts", @side, "signedDegrees"])
          )}° ·
          from TURN {@model.purchase["preceding"]}.
        </p>
      </details>
      <details id="theatre-material-reader" phx-mounted={JS.ignore_attributes("open")}>
        <summary>Stringing · FROM DOWN UNDER · ROUNDABOUT</summary>
        <p id="theatre-material-standing">
          {(@model.material.held && @model.material.held["standing"]) ||
            "Material available FOR Regarding"}
        </p>
        <p :if={@model.material.registered}>{@model.material.registered["text"]}</p>
        <p>
          Station 24 {metric(@model.valve.native)} · lower closure {metric(@model.valve.lower)} ·
          Pan underside {metric(@model.valve.upper)}. Upper ROUNDABOUT passage appointed OPEN.
          Bridge-first receiver difference {metric(@model.valve.bridge_difference)}.
          Aligned Bridge to native Door centre {metric(@model.valve.bridge_to_door)} extents.
        </p>
        <p>
          Table support, bore passage, loaded contact and finite securing retain separate evidence in CLASPED passage.
        </p>
      </details>
    </section>
    """
  end

  defp position(point, face) do
    {x, y} = TheatreStanding.screen(point, face)
    "translate(#{x} #{y})"
  end

  defp path_points(points, face) do
    Enum.map_join(points, " ", fn p ->
      {x, y} = TheatreStanding.screen(p, face)
      "#{x},#{y}"
    end)
  end

  defp ground_points(points, [cx, _, cz]) do
    Enum.map_join(points, " ", fn [x, _, z] -> "#{x - cx},#{z - cz}" end)
  end

  defp vector(values), do: "(" <> Enum.map_join(values, ", ", &metric/1) <> ")"
  defp metric(value), do: :erlang.float_to_binary(value * 1.0, decimals: 6)
end
