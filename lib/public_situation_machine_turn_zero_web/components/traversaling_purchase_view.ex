defmodule PublicSituationMachineTurnZeroWeb.TraversalingPurchaseView do
  use PublicSituationMachineTurnZeroWeb, :html

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    CardThreshold,
    CivicInstrument,
    TraversalingPurchase
  }

  attr :state, :map, required: true
  attr :side, :string, required: true

  def regarding(assigns) do
    assigns = reference(assigns)

    ~H"""
    <div id="diorama-purchase-reading" data-turn={@index} data-zero={Jason.encode!(@medium["zero"])}>
      <h2>Walking UP OVER a Projectioning</h2>
      <p>MEDIUM CASE · MEDIUM SHOE · STEADY PLUS STEADY</p>
      <p>
        ZERO {coordinates(@medium["zero"])} · Seat {coordinates(@medium["seat"])} · sacral datum {coordinates(
          @medium["sacral"]
        )}
      </p>
      <p id="diorama-aperture-turn">
        {if @turn,
          do: "TURN #{@turn["index"]} THROUGH #{@turn["preceding"]}",
          else: "TURN ZERO · Aperture at rest"}
      </p>

      <div :if={@side == "A"} class="diorama-actions" aria-label="Particular purchase and Regarding">
        <button
          id="diorama-purchase-regard"
          type="button"
          phx-click="card-motor"
          phx-value-operation="regard"
          phx-value-delta="15"
        >Pivot Regarding</button>
        <button
          id="diorama-purchase-body"
          type="button"
          phx-click="card-motor"
          phx-value-operation="cross"
          phx-value-delta="45"
        >Pivot ON-ON</button>
        <button
          id="diorama-purchase-interpolate"
          type="button"
          phx-click="card-motor"
          phx-value-operation="interpolate"
          phx-value-index="2"
        >Compare SEVEN halfway</button>
        <button
          id="diorama-purchase-return"
          type="button"
          phx-click="card-motor"
          phx-value-operation="return"
        >Return Regarding</button>
      </div>

      <div
        :if={@side == "A" && @state["rooming"]}
        class="diorama-actions"
        aria-label="Prospective Pocketings"
      >
        <button
          :for={{pocket, i} <- Enum.with_index(@pockets, 1)}
          id={"diorama-purchase-pocket-#{i}"}
          type="button"
          phx-click="card-motor"
          phx-value-operation="elect_pocket"
          phx-value-id={pocket["key"]}
          aria-pressed={to_string((@selection && @selection["key"] == pocket["key"]) || false)}
        >
          Pocketing {i}
        </button>
        <button
          :if={@selection && (!@turn || @turn["aperture"] != @selection["key"])}
          id="diorama-open-aperture"
          type="button"
          phx-click="card-motor"
          phx-value-operation="open_pocket"
          phx-value-id={@selection["key"]}
          phx-value-preceding={@index}
        >Open elected aperture</button>
      </div>
      <p :if={@side == "A" && !@state["rooming"]}>Stand FROM a named ROOMING to elect a Pocketing.</p>

      <details
        :if={@turn}
        id="diorama-walking"
        data-from-turn={@turn["preceding"]}
        data-footing={@turn["footingSource"]}
      >
        <summary>UP UPON THIS ONE LITTLE ROUNDING FOOTING</summary>
        <dl>
          <dt>Projected Standing · PRETEND</dt><dd>{coordinates(@turn["projectedFooting"])}</dd>
          <dt>Particular SEVEN</dt><dd>
            {@turn["hip"]} HIP · {coordinates(@turn["hipPurchase"])} · {@turn["deformation"][
              "fraction"
            ]} of the source comparison
          </dd>
          <dt>Preceding purchase</dt><dd>{coordinates(@turn["precedingOrigin"])}</dd>
          <dt>Offset in preceding purchase</dt><dd>{coordinates(@turn["offsetInPreceding"])}</dd>
          <dt>Reciprocal and Return</dt><dd>
            {coordinates(@turn["reciprocal"])} · {coordinates(@turn["return"])}
          </dd>
          <dt>Source Footing index</dt><dd>
            {@turn["footingIndex"]} · native Pan refusal −0.15 at station 24
          </dd>
        </dl>
      </details>

      <details id="diorama-medium-registration">
        <summary>Medium conjoint Machine Piece</summary>
        <dl>
          <dt>Groundward and Seat</dt><dd>
            {coordinates(@medium["groundward"])} · {coordinates(@medium["seat"])}
          </dd>
          <dt>Eye and Projectioning Thing</dt><dd>
            {coordinates(@medium["eye"])} · {coordinates(@medium["projectioning"])}
          </dd>
          <dt>Native Needle and Sounding Cup</dt><dd>
            {coordinates(hd(@medium["needle"]))} · {coordinates(@medium["soundCup"])}
          </dd>
          <dt>Slate and HERE</dt><dd>
            {coordinates(@medium["slate"]["center"])} · {coordinates(@medium["here"]["center"])}
          </dd>
        </dl>
      </details>

      <details id="diorama-dual-optics">
        <summary>Framing and particular optical correspondence</summary>
        <dl>
          <dt>Ordered framing</dt><dd>HERE FOUR · ordered corners, reciprocal basis and Return</dd>
          <dt>Particular material reference</dt><dd>
            Inherited Eighth C-H-A-I-R · {coordinates(@optical["particular"]["common"])}
          </dd>
          <dt>Eye and Projectioning</dt><dd>
            Distinct plane incidences through the retained WEDGING · fitted transfer YELLOW
          </dd>
          <dt>Near Pane, Eye / Main / Pretend</dt>
          <dd>
            {Enum.map_join(["regarding", "projectioning", "pretendProjectioning"], " / ", fn office ->
              incidence = @optical["particular"][office]["planes"]["nearPlane"]

              coordinates(incidence["point"]) <>
                if(incidence["forward"], do: " forward", else: " behind origin")
            end)}
          </dd>
          <dt>Receiving AT</dt><dd>
            {coordinates(@optical["receivingAT"])} in the elected Pocketing
          </dd>
          <dt>Prospective PINNING AT</dt><dd>{coordinates(@seam["at"])} in HERE · XT TOWARD YT</dd>
          <dt>COB UP FROM the Table</dt><dd>
            {coordinates(@optical["cob"]["upFrom"])} · OUT FROM {coordinates(
              @optical["cob"]["outFrom"]
            )}
          </dd>
          <dt>Needle follows</dt><dd>
            {coordinates(@optical["particular"]["needleFollows"])} · finite engagement YELLOW
          </dd>
        </dl>
      </details>

      <details id="diorama-here-seam">
        <summary>HERE SEAM · folding and prospective PINNING</summary>
        <p>
          HERE meets the Monitor. The compared native lip is displaced by {coordinates(
            @seam["edgeDelta"]
          )}. The 0.733052389 extent is an edge discrepancy. Its absorption interpretation remains open.
        </p>
      </details>

      <details id="diorama-tuple-histories">
        <summary>Two PRETEND courses through a common WEDGING</summary>
        <p :for={course <- @comparison_courses}>
          {course["ship"]} · {Enum.map_join(course["turns"], " → ", fn turn ->
            String.split(turn["aperture"], "/") |> List.last()
          end)}
        </p>
      </details>
    </div>
    """
  end

  attr :state, :map, required: true
  attr :side, :string, required: true

  def geometry(assigns) do
    assigns = reference(assigns)
    optical = assigns.optical
    material = optical["particular"]
    turn = assigns.turn

    paths = [
      {"here", close(optical["framing"]["corners"])},
      {"monitor", close(optical["framing"]["projected"])},
      {"here-seam", optical["pinning"]},
      {"receiving", [optical["cob"]["native"], optical["receiving"]["point"]]},
      {"regarding", [material["regarding"]["origin"], material["common"]]},
      {"projectioning", [material["projectioning"]["origin"], material["common"]]},
      {"needle", [List.last(assigns.medium["needle"]), material["needleFollows"]]}
    ]

    paths =
      if turn,
        do:
          paths ++
            [
              {"walking", [turn["precedingOrigin"], turn["origin"], turn["projectedFooting"]]},
              {"seventh", close(turn["deformation"]["carried"])}
            ],
        else: paths

    assigns = assign(assigns, paths: paths, read: CardMotor.view(assigns.state, assigns.side))

    ~H"""
    <g id="diorama-purchase-geometry" data-wedging={Jason.encode!(@optical["wedging"])}>
      <polyline
        :for={{office, path} <- @paths}
        data-purchase-office={office}
        points={points(path, @side, @read)}
      />
    </g>
    """
  end

  defp reference(assigns) do
    pockets = CardThreshold.source()["pockets"]
    selection = assigns.state["pocket"]
    address = get_in(assigns.state, ["pocket_reference", "address"]) || [0, 0]
    course = TraversalingPurchase.course(assigns.state)

    assign(assigns,
      medium: TraversalingPurchase.medium(),
      optical: TraversalingPurchase.correspondence(selection || hd(pockets), address),
      seam: TraversalingPurchase.seam(),
      pockets: pockets,
      selection: selection,
      turn: TraversalingPurchase.current(course),
      index: TraversalingPurchase.index(course),
      comparison_courses: TraversalingPurchase.comparison_courses()
    )
  end

  defp close(path), do: path ++ [hd(path)]

  defp points(path, side, read) do
    path
    |> Enum.map(&CardRelationings.point(&1, side))
    |> CardMotor.project(side, read)
    |> CivicInstrument.points()
  end

  defp coordinates(values),
    do: Enum.map_join(values, ", ", &:erlang.float_to_binary(&1 * 1.0, decimals: 3))
end
