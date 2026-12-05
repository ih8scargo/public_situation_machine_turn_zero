defmodule PublicSituationMachineTurnZeroWeb.ClaspedPassageView do
  use PublicSituationMachineTurnZeroWeb, :html

  alias PublicSituationMachineTurnZero.Architecture.{
    ClaspedPassage,
    ClaspedSections,
    SeatEqualization,
    TraversalingPurchase
  }

  attr :state, :map, required: true
  attr :side, :string, required: true
  attr :objection, :any, default: nil

  def reading(assigns) do
    state = assigns.state
    side = assigns.side
    turn = TraversalingPurchase.current(TraversalingPurchase.course(state))
    records = ClaspedPassage.records(state)
    active = ClaspedPassage.active(state)
    current = Enum.find(state["versions"], &(get_in(&1, ["furnishing", "turn"]) == turn["index"]))
    pockets = ClaspedPassage.elected_pockets(state)

    assigns =
      assign(assigns,
        active: active,
        material: current,
        records: records,
        versions: state["versions"],
        turn: turn,
        seats: SeatEqualization.read(state),
        posture: get_in(state, ["views", "A", "posture"]),
        pocket: List.first(pockets),
        course: ClaspedSections.course(side),
        valve: ClaspedSections.valve(),
        footing: ClaspedSections.footing(),
        table: ClaspedSections.table(side),
        orientation: ClaspedSections.orientation(side),
        return_reading: ClaspedSections.return_reading(turn, side)
      )

    ~H"""
    <div
      id="diorama-clasped-course"
      data-face={@side}
      data-turn={@turn["index"]}
      data-clasping={to_string(@posture == "CLASPING")}
      data-material={@active && @active["material"]}
      data-standing={@active && @active["standing"]}
    >
      <h2>THIS ONE CLASPED MACHINE</h2>
      <p>TURN {@turn["index"]} · View {@side} · {@seats["standing"]}</p>
      <p>
        {if @seats["prepared"], do: "ONE Motor extent prepared", else: "Motor at rest"} · Actual consequential Operationing HELD
      </p>
      <p :if={@objection} role="status" id="clasped-objection">{@objection}</p>
      <div :if={@side == "A"} class="diorama-actions">
        <button
          id="clasped-posture"
          type="button"
          phx-click="card-motor"
          phx-value-operation="regard_posture"
          phx-value-posture={if(@posture == "CLASPING", do: "UN-CLASPING", else: "CLASPING")}
          aria-pressed={to_string(@posture == "CLASPING")}
        >{if @posture == "CLASPING", do: "UN-CLASP", else: "CLASP"}</button>
        <button
          :if={@material && !@active && !Enum.any?(@records, &(&1["material"] == @material["id"]))}
          id="clasped-stage-material"
          type="button"
          phx-click="card-motor"
          phx-value-operation="stage_clasped"
          phx-value-id={@material["id"]}
        >Stage this exact String</button>
        <button
          id="clasped-seat"
          type="button"
          phx-click="card-motor"
          phx-value-operation={if(@seats["taken"], do: "leave_seat", else: "take_seat")}
        >{if @seats["taken"], do: "Leave the Seat", else: "Take the Seat"}</button>
        <button
          :if={!@seats["puffed"]}
          id="clasped-puff"
          type="button"
          phx-click="card-motor"
          phx-value-operation="puff_seat"
        >Furnish PUFFING</button>
        <button
          :if={@active && @pocket && get_in(@state, ["pocket", "key"]) != @pocket["key"]}
          id="clasped-elect"
          type="button"
          phx-click="card-motor"
          phx-value-operation="elect_pocket"
          phx-value-id={@pocket["key"]}
        >Elect the next Pocketing</button>
        <button
          :if={@active && @active["receivingPurchase"] && !@active["purchaseTaken"]}
          id="clasped-take-purchase"
          type="button"
          phx-click="card-motor"
          phx-value-operation="take_receiving_purchase"
          phx-value-id={@active["material"]}
        >COB takes up the receiving Purchase Angle</button>
        <button
          :if={@active && @pocket && get_in(@state, ["pocket", "key"]) == @pocket["key"]}
          id="clasped-step"
          type="button"
          phx-click="card-motor"
          phx-value-operation="open_pocket"
          phx-value-id={@pocket["key"]}
          phx-value-preceding={@turn["index"]}
        >{if @active["standing"] == "STAGING FOR STANDING",
          do: "Open · provisional PRETEND PINNING",
          else: "Second RE-STEP · RE-ZIPPER"}</button>
      </div>

      <p :if={@side == "A" && !@material && !@active}>
        Fashion a new String in ROOMING/01 for this TURN.
      </p>

      <details id="clasped-material" open phx-mounted={JS.ignore_attributes("open")}>
        <summary>Exact material · STAGING, PINNING and RE-ZIPPERING</summary>
        <article
          :for={record <- @records}
          id={"clasped-record-" <> Integer.to_string(record["from"])}
          data-phase={record["standing"]}
          data-material={record["material"]}
          data-digest={record["digest"]}
        >
          <h3>{record["material"]} · {record["standing"]}</h3>
          <p class="clasped-inscription">
            {Enum.find_value(@versions, &if(&1["id"] == record["material"], do: &1["text"]))}
          </p>
          <dl>
            <dt>Head · interim Tail · authored extent</dt>
            <dd>{record["head"]} · {record["tail"]} · {record["graphemes"]} graphemes</dd>
            <dt>THROUGH centre AT REST</dt>
            <dd>{coordinates(ClaspedSections.point(record["frame"]["center"], @side))}</dd>
            <dt>XT TOWARD YT · {record["frame"]["extent"]} × {record["frame"]["extent"]}</dt>
            <dd>
              {coordinates(ClaspedSections.point(record["frame"]["xt"], @side))} → {coordinates(
                ClaspedSections.point(record["frame"]["yt"], @side)
              )}
            </dd>
            <dt :if={record["aperture"]}>Opened aperture</dt>
            <dd :if={record["aperture"]}>
              TURN {record["aperture"]["index"]} · {record["aperture"]["aperture"]}
            </dd>
            <dt :if={record["interimInterimTail"]}>interim interim Tail · provisional PIN</dt>
            <dd :if={record["interimInterimTail"]}>
              {coordinates(ClaspedSections.point(record["interimInterimTail"]["point"], @side))} · opening-local {coordinates(
                record["interimInterimTail"]["apertureLocal"]
              )} · {metric(record["interimInterimTail"]["distanceFromApertureCenter"])} from aperture centre
            </dd>
            <dt :if={record["confirmation"]}>Second qualified RE-STEP · RE-ZIPPERING</dt>
            <dd :if={record["confirmation"]}>TURN {record["confirmation"]["turn"]} · PIN retained</dd>
            <dt :if={record["receivingPurchase"]}>Receiving FROM HERE · Purchase Angle</dt>
            <dd
              :if={purchase = get_in(record, ["receivingPurchase", "charts", @side])}
              class="clasped-receiving-purchase"
              data-adopted={to_string(record["purchaseTaken"])}
              data-angle={metric(purchase["signedDegrees"])}
            >
              From TURN {record["receivingPurchase"]["preceding"]} · signed turn {metric(
                purchase["signedDegrees"]
              )}° · {coordinates(purchase["fromHERE"])} → {coordinates(purchase["toward"])} · {if record[
                                                                                                    "purchaseTaken"
                                                                                                  ],
                                                                                                  do:
                                                                                                    "COB took up this PRETEND purchase",
                                                                                                  else:
                                                                                                    "Available to the COB"}
            </dd>
          </dl>
        </article>
        <p>Finite securing and receipt remain HELD.</p>
        <p>
          CUBICAL reservation · Globular intake uses individual letters. Registered material volume,
          occupied volume and remaining capacity are YELLOW until the source carrier is fitted.
        </p>
      </details>

      <details id="clasped-valve" phx-mounted={JS.ignore_attributes("open")}>
        <summary>Groundward Selectioning Valve · four section charts</summary>
        <p>
          The upper Gallery Floor passage is appointed OPEN TOWARD LONGHOUSE.
          Lower closure Y={metric(@valve.lower)} · Pan underside Y={metric(@valve.upper)}.
        </p>
        <p>
          Native Pan refusal {metric(@valve.native_margin)} · separate .30 × .30 relieved-Pan
          upper-course trial +{metric(@valve.relieved_margin)}. The lower closure occupies its own office.
        </p>
        <div class="clasped-charts">
          <figure :for={
            {mode, label} <- [
              {"above", "Above"},
              {"side", "Side"},
              {"below", "DOWN UNDER"},
              {"station", "Station 24"}
            ]
          }>
            <figcaption>{label} · {@side}</figcaption>
            <svg viewBox="-0.43 -0.41 0.86 0.82" role="img" aria-label={label <> " Valve section"}>
              <path d="M-.42 0H.42 M0-.4V.4" class="clasped-axis" />
              <polygon
                class="clasped-closure"
                points={footprint(mode, @side, @valve.lead_intersection)}
              />
              <polygon
                class="clasped-profile"
                points={footprint(mode, @side, @valve.station_section)}
              />
              <circle
                :for={
                  {name, native} <-
                    Enum.sort(Map.delete(@valve.references, "Gallery Floor (native trial)"))
                }
                cx={hd(ClaspedSections.footprint(mode, @side, [native]) |> hd())}
                cy={List.last(ClaspedSections.footprint(mode, @side, [native]) |> hd())}
                r="0.012"
              >
                <title>{name}</title>
              </circle>
            </svg>
          </figure>
        </div>
        <dl>
          <%= for {name, native} <- Enum.sort(@valve.references) do %>
            <dt>{name}</dt>
            <dd>{coordinates(ClaspedSections.point(native, @side))}</dd>
          <% end %>
        </dl>
        <p>
          Gold traces the historical swept lead at the appointed lower height.
          Blue traces that lead at Pan underside. Tongue linkage, finite lower seat and seals remain YELLOW.
        </p>
      </details>

      <details id="clasped-relay" phx-mounted={JS.ignore_attributes("open")}>
        <summary>Finite sections · from Framing to the Table receiver</summary>
        <p>
          {@course.profile["id"]} · {metric(@course.profile["width"])} × {metric(
            @course.profile["thickness"]
          )} · {@course.qualification}
        </p>
        <p>
          Bridge-first comparison clears the checked Pan and axle bounds. The native receiver
          and comparative receiver differ by {metric(@course.bridge_receiver_difference)}.
        </p>
        <p>
          Little ROUNDING Footing · signed one-tenth residual {metric(@footing.residual)}.
          /12 edge +{metric(@footing.edge)} · support plane straddle {coordinates(@footing.loaded)}.
        </p>
        <details :for={{section, i} <- Enum.with_index(@course.sections)} id={"clasped-section-#{i}"}>
          <summary>{section.id} · {coordinates(section.center)}</summary>
          <p>ONWARD {coordinates(section.onward)} · UP {coordinates(section.up)}</p>
          <p>{Enum.map_join(section.vertices, " · ", &coordinates/1)}</p>
        </details>
        <p>Table TOES · {@course.leading_toe} → {@course.trailing_toe}</p>
        <p id="clasped-table">
          Native Table Y={metric(@table.underside)}…{metric(@table.top)}, bore radius {metric(
            @table.bore
          )}. Rim contact residual {metric(@table.contact)}. Final section
          remains {metric(@table.bore_exclusion)} outside bore. THROUGH remains YELLOW.
          COB UP {metric(@table.cob_up)}. Gallery native levels {metric(@table.levels["longhouse"])} and {metric(
            @table.levels["roundabout"]
          )} retain signed chart offset {metric(@table.levels["fromLonghouse"])}.
        </p>
      </details>

      <details id="clasped-rotation" phx-mounted={JS.ignore_attributes("open")}>
        <summary>SIX return · N18 → M19 · material orientation</summary>
        <p>
          XT begins on the Human’s LEFT. YT stands TOWARD OVER ACROSS FROM THERE.
          ZEROETH signed axes {coordinates(@return_reading.zero["axis"])} and {coordinates(
            @return_reading.opposite
          )} furnish reciprocal Vanishing Points.
        </p>
        <p id="clasped-reference">
          U13 · SIX returns through the original HERE centre {coordinates(
            @return_reading.exact_return
          )}. {@return_reading.reserved}. SIX and EIGHT AT REST.
        </p>
        <p>
          Native 25-letter inscription {@return_reading.letters}.
          Curved-source N→M displacement {coordinates(@return_reading.displacement)}.
          This source chart retains its independent scale.
        </p>
        <p :if={@return_reading.arc}>
          SEVEN · available {metric(@return_reading.arc["available"])} · particular {metric(
            @return_reading.arc["particular"] || 0
          )} · reciprocal residual {metric(@return_reading.arc["reciprocalResidual"])}.
        </p>
        <p>
          N→M stands through Projectioning and interpolationing. The transported mechanical half-twist trials remain historical.
          Table trial margins · upright +{metric(@table.upright)} · twisted {metric(@table.twisted)} · raised +{metric(
            @table.raised_twist
          )}.
        </p>
        <details :for={comparison <- @orientation} id={"clasped-twist-#{comparison.hand}"}>
          <summary>G marker · {comparison.hand * 180}° transported comparison</summary>
          <p>
            Identity-overlay trial margin {metric(comparison.margin)} · historical handedness comparison
          </p>
          <article :for={frame <- comparison.frames}>
            <p>
              {frame.purchase} · roll {metric(frame.roll)}° · leading Toe {coordinates(
                frame.leading_toe
              )} · trailing Toe {coordinates(frame.trailing_toe)}
            </p>
            <p>
              Carried UP {coordinates(frame.up)} · DOWN {coordinates(frame.down)} · unrolled UP {coordinates(
                frame.stationary_up
              )}
            </p>
          </article>
        </details>
      </details>

      <details id="clasped-seat-actuation">
        <summary>Seat standing, delegation and actuation</summary>
        <p>
          Available and Human-occupied standings have separate Motor readings. Explicitly delegated
          Standing requires its own registered Human grant. Delegated Standing issues no bodily load.
        </p>
        <p>
          Taking the Seat and PUFFING prepare one successor. Departure leaves the exact material,
          files and TURN history available. Mechanical loading, airflow, and Valve actuation remain YELLOW.
        </p>
      </details>
    </div>
    """
  end

  defp coordinates(values), do: "(" <> Enum.map_join(values, ", ", &metric/1) <> ")"
  defp metric(number), do: :erlang.float_to_binary(number * 1.0, decimals: 6)

  defp footprint(mode, side, vertices) do
    mode
    |> ClaspedSections.footprint(side, vertices)
    |> Enum.map_join(" ", &Enum.map_join(&1, ",", fn value -> metric(value) end))
  end
end
