defmodule PublicSituationMachineTurnZeroWeb.ContinuityView do
  use PublicSituationMachineTurnZeroWeb, :html

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    CardThreshold,
    CivicInstrument,
    RailContinuity
  }

  alias PublicSituationMachineTurnZero.Grounding.Continuity

  attr :read, :map, required: true
  attr :side, :string, required: true

  def seat(assigns) do
    ~H"""
    <details
      id="diorama-seat"
      phx-mounted={JS.ignore_attributes("open")}
      data-seat-taken={to_string(@read["taken"])}
      data-puffed={to_string(@read["puffed"])}
      data-equalized={to_string(@read["equalized"])}
      data-prepared={to_string(@read["prepared"] != nil)}
      data-qualified={@read["qualified"] && @read["qualified"]["turn"]}
    >
      <summary>Traversaling Seat · PUFFING</summary>
      <dl>
        <dt>Seat</dt><dd>{if @read["taken"], do: "Taken", else: "Available"}</dd>
        <dt>PUFFING toward Windbag</dt><dd>
          {if @read["puffed"], do: "Furnished this TURN", else: "Awaiting PUFFING"}
        </dd>
        <dt>Conjoint equalizationing</dt><dd>
          {if @read["equalized"], do: "Computationally prepared", else: "Incomplete"}
        </dd>
        <dt :if={@read["prepared"]}>Motor Wheel</dt><dd :if={@read["prepared"]}>
          ONE extent prepared toward TURN {@read["prepared"]["towardTurn"]}
        </dd>
        <dt :if={@read["qualified"]}>Qualified PRETEND successor</dt><dd :if={@read["qualified"]}>
          TURN {@read["qualified"]["turn"]} · {if @read["qualified"]["needle"],
            do: "SIX toward EIGHT",
            else: "Existing tunnel"}
        </dd>
      </dl>
      <details id="diorama-seat-geometry" phx-mounted={JS.ignore_attributes("open")}>
        <summary>Seat, Windbag and Pan references</summary>
        <dl>
          <dt>Seat · sacral PITTONING</dt><dd>{vector(@read["seat"])} · {vector(@read["sacral"])}</dd>
          <dt>Windbag inlet · outlet trial</dt><dd>
            {Enum.map_join(@read["airCourse"]["windbagPorts"], " → ", &vector/1)}
          </dd>
          <dt>Cushion bounds · retained trial</dt><dd>
            {Enum.map_join(@read["airCourse"]["cushionTrial"], " → ", &vector/1)}
          </dd>
          <dt>Pan margin · station {@read["panRefusal"]["station"]}</dt><dd>
            {@read["panRefusal"]["margin"]}
          </dd>
        </dl>
      </details>
      <div :if={@side == "A"} class="diorama-actions">
        <button
          :if={!@read["taken"]}
          id="diorama-take-seat"
          type="button"
          phx-click="card-motor"
          phx-value-operation="take_seat"
        >Take the Seat</button>
        <button
          :if={!@read["puffed"]}
          id="diorama-puff-seat"
          type="button"
          phx-click="card-motor"
          phx-value-operation="puff_seat"
        >PUFF into the Monitor</button>
      </div>
    </details>
    """
  end

  attr :cards, :map, required: true
  attr :side, :string, required: true
  attr :index, :integer, default: nil

  def rail(assigns) do
    assigns =
      assign(assigns, rail: RailContinuity.read(assigns.cards, assigns.side, assigns.index))

    ~H"""
    <section
      id="diorama-rail"
      data-current-turn={@rail.current}
      data-inspected-turn={@rail.selected && @rail.selected["index"]}
      data-face={@side}
    >
      <h2>UNDERSTAGE PROJECTIONING COMPOSEMENTING RESOURCING ROOM</h2>
      <details phx-mounted={JS.ignore_attributes("open")} id="diorama-turn-shades">
        <summary>Rail Line · Chaining and Stringing</summary>
        <div class="diorama-actions">
          <button
            :for={turn <- @rail.turns}
            id={"diorama-rail-turn-#{turn["index"]}"}
            type="button"
            phx-click="diorama-rail-turn"
            phx-value-index={turn["index"]}
            aria-pressed={to_string(@rail.selected["index"] == turn["index"])}
          >TURN {turn["index"]}</button>
        </div>
        <dl>
          <dt>ZEROETH · Guide Meridian</dt><dd>
            {vector(@rail.zeroeth["from"])} → {vector(@rail.zeroeth["toward"])}
          </dd>
          <dt :if={@rail.placement}>HERE · FROM HERE</dt><dd :if={@rail.placement}>
            {vector(@rail.placement["HERE"])}
          </dd>
          <dt :if={@rail.placement}>THERE · FROM THERE</dt><dd :if={@rail.placement}>
            {vector(@rail.placement["THERE"])}
          </dd>
          <dt :if={@rail.placement}>OVER ACROSS</dt><dd :if={@rail.placement}>
            {vector(@rail.placement["OVER ACROSS"])}
          </dd>
          <dt>HERE SEAM · WEDGING purchase</dt><dd>{vector(@rail.seam)}</dd>
          <dt>Retained PITTONING</dt><dd>{vector(@rail.pittoning)}</dd>
          <dt :if={@rail.chaining}>Chained predecessor</dt><dd :if={@rail.chaining}>
            {Jason.encode!(@rail.chaining["preceding"])}
          </dd>
          <dt :if={@rail.tunnel}>Continuing tunnel</dt><dd :if={@rail.tunnel}>
            First opened through TURN {@rail.tunnel["openedAt"]}
          </dd>
          <dt :if={@rail.needle}>Retained Needle FROM</dt><dd :if={@rail.needle}>
            TURN {@rail.needle["turn"]}
          </dd>
          <dt :if={@rail.string}>String · Head / prospective Tail</dt>
          <dd :if={@rail.string}>
            {@rail.string["head"]} · {vector(get_in(@rail.string, ["furnishing", "tail", "center"]))}
          </dd>
        </dl>
        <p :if={@rail.string}>{@rail.string["text"]}</p>
      </details>
      <details
        :for={{card, index} <- Enum.with_index(@rail.cards)}
        id={"diorama-card-shade-#{index}"}
        class="diorama-card-shade"
        phx-mounted={JS.ignore_attributes("open")}
      >
        <summary>
          <span>{Enum.at(~w(ZERO ONE TWO THREE FOUR FIVE SIX SEVEN EIGHT NINTH), index)}</span>
          <span>{card["title"]}</span>
        </summary>
        <svg class="h-10 w-20" viewBox="35 20 110 120" role="img" aria-label="Registered Card path">
          <polyline
            :for={points <- CivicInstrument.plot(Enum.take(card["paths"], 1), :card)}
            points={CivicInstrument.points(points)}
            fill="none"
            stroke="currentColor"
          />
        </svg>
        <span>{card["office"]}</span>
        <button
          id={"diorama-follow-card-#{index}"}
          type="button"
          phx-click="card-motor"
          phx-value-operation="card"
          phx-value-ordinal={index}
        >Follow the WEDGING</button>
      </details>
    </section>
    """
  end

  attr :cards, :map, required: true
  attr :side, :string, required: true

  def stage_gauge(assigns) do
    rail = RailContinuity.read(assigns.cards, assigns.side)
    current = rail.selected

    pocket =
      Enum.find(
        CardThreshold.source()["pockets"],
        &(&1["key"] != (current && current["aperture"]))
      )

    election = assigns.cards["views"]["A"] || %{}
    approaching = AnchoredProjectioning.preview(current, pocket, [0, 0], election)

    assigns =
      assign(assigns, current: rail.current, approaching: approaching, zeroeth: rail.zeroeth)

    ~H"""
    <div
      id="diorama-stage-gauge"
      data-approaching={hd(@approaching["index"])}
      data-zeroeth={Jason.encode!(@zeroeth)}
      class="diorama-actions"
    >
      <span>Situationing Stage · {if @current, do: "TURN #{@current}", else: "AT REST"} → {hd(
        @approaching["index"]
      )}</span>
      <span>Available {number(@approaching["seven"]["available"])}</span>
      <button
        id="diorama-stage-gauge-reading"
        type="button"
        phx-click="diorama-reading"
        phx-value-office="purchase"
      >Read the Airiness Gauge</button>
    </div>
    """
  end

  defp number(value), do: :erlang.float_to_binary(value * 1.0, decimals: 4)

  attr :desk, :map, required: true

  def desk(assigns) do
    consultation = Continuity.withdrawal(assigns.desk, "THIS ONE MACHINE PIECE")
    assigns = assign(assigns, rehearsal: consultation)

    ~H"""
    <details id="diorama-crew-desk" phx-mounted={JS.ignore_attributes("open")}>
      <summary>Stewardship Crew Desk</summary>
      <dl>
        <dt>Where is my material?</dt><dd>Groundward cabinet · {@desk.scope}</dd>
        <dt>What is available for Return?</dt>
        <dd :for={file <- @desk.files}>
          {file["material"]} · TURN {file["turn"]} · {file["availability"]}
        </dd>
        <dd :if={@desk.files == []}>Awaiting registered files in this Holding</dd>
        <dt>What continued?</dt><dd>
          {length(@desk.events)} recorded operationings · TURN {@desk.turn}
        </dd>
      </dl>
      <a
        :if={@desk.files != []}
        id="diorama-custody-manifest"
        href={"data:application/json;base64," <> Base.encode64(@desk.manifest)}
        download="groundward-manifest.json"
      >Read the custody manifest</a>
      <ol id="diorama-custody-dirt">
        <li
          :for={event <- @desk.events}
          id={"diorama-dirt-#{event["occasion"]}"}
          data-kind={event["kind"]}
          data-turn={event["turn"]}
        >
          {event["kind"]} · {event["operation"]} · TURN {event["turn"]}
          <time datetime={event["civilTime"]}>{event["civilTime"]}</time>
          <span>{event["operatorPosture"]} · {event["authority"]}</span>
        </li>
      </ol>
      <details
        id="diorama-withdrawal-toy-box"
        phx-mounted={JS.ignore_attributes("open")}
        data-actual="false"
      >
        <summary>Toy Box · What if I withdrew my Machine Piece?</summary>
        <p>{@rehearsal.resulting_posture}.</p>
        <p>
          Retained material {Enum.join(@rehearsal.retained, ", ")} · {length(@desk.events)} preserved events.
        </p>
        <p>
          Personal and furnished work custody remain separate. Delegation and subsequent Return require the Holding's own authority.
        </p>
      </details>
    </details>
    """
  end

  defp vector(nil), do: "—"

  defp vector(point),
    do: Enum.map_join(point, ", ", fn n -> :erlang.float_to_binary(n * 1.0, decimals: 4) end)
end
