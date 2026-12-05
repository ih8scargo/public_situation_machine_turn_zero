defmodule PublicSituationMachineTurnZeroWeb.TraversalingPurchaseView do
  use PublicSituationMachineTurnZeroWeb, :html

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    CardThreshold,
    CivicInstrument,
    ProjectioningManifold,
    TraversalingPurchase
  }

  attr :state, :map, required: true
  attr :side, :string, required: true
  attr :objection, :string, default: nil

  def regarding(assigns) do
    assigns = reference(assigns)

    ~H"""
    <div id="diorama-purchase-reading" data-turn={@index} data-zero={Jason.encode!(@medium["zero"])}>
      <h2>Projectioning manifold</h2>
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
        >Steer Regarding</button>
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
      <div
        :if={@turn && @selection && @side == "A" && @turn["aperture"] == @selection["key"]}
        class="diorama-actions"
      >
        <button
          id="diorama-appoint-needle"
          type="button"
          phx-click="card-motor"
          phx-value-operation="appoint_needle_from"
          phx-value-preceding={@index}
        >Register Needle FROM</button>
      </div>
      <output :if={@objection} role="status">{@objection}</output>
      <p :if={@side == "A" && !@state["rooming"]}>Stand FROM a named ROOMING to elect a Pocketing.</p>

      <details id="diorama-purchase-records">
        <summary>Geometry and custody</summary>
        <details
          :if={@turn}
          id="diorama-walking"
          data-from-turn={@turn["preceding"]}
          data-footing={@turn["footingSource"]}
        >
          <summary>UP UPON THIS ONE LITTLE ROUNDING FOOTING</summary>
          <dl>
            <dt>Projected Standing · PRETEND</dt><dd>{coordinates(@turn["projectedFooting"])}</dd>
            <dt>Elected Bearing</dt><dd>{@turn["bearing"] || 0}° from the Guide</dd>
            <dt>Particular SEVEN</dt><dd>
              {@turn["deformation"]["fraction"]} of the source comparison
            </dd>
            <dt>Signed ONE-TENTH</dt><dd>
              .90 → ONE · projected receiver / .94 → 1.04 · Groundward axle and Pan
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
          <summary>MEDIUM CASE · MEDIUM SHOE · STEADY PLUS STEADY</summary>
          <dl>
            <dt>ZERO · Groundward · Seat · sacral datum</dt><dd>
              {coordinates(@medium["zero"])} · {coordinates(@medium["groundward"])} · {coordinates(
                @medium["seat"]
              )} · {coordinates(@medium["sacral"])}
            </dd>
            <dt>Eye and Projectioning Thing</dt><dd>
              {coordinates(@medium["eye"])} · {coordinates(@medium["projectioning"])}
            </dd>
            <dt>Sacroiliac Needle purchase · hip splaying</dt><dd>
              {coordinates(@medium["hips"]["left"])} / {coordinates(@medium["hips"]["right"])}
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
              {@optical["particular"]["source"]} · {coordinates(@optical["particular"]["common"])}
            </dd>
            <dt>Eye and Projectioning</dt><dd>
              Three separate paths · dashed sections extend behind their origins · finite fitted transfer HELD
            </dd>
            <dt>Near Pane, Eye / Main / Pretend</dt>
            <dd>
              {Enum.map_join(
                ["regarding", "projectioning", "pretendProjectioning"],
                " / ",
                fn office ->
                  incidence = @optical["particular"][office]["planes"]["nearPlane"]

                  coordinates(incidence["point"]) <> " " <> incidence["standing"]
                end
              )}
            </dd>
            <dt>Receiving AT</dt><dd>
              {coordinates(@optical["receivingAT"])} in the elected Pocketing
            </dd>
            <dt>Prospective Tail PINNING</dt><dd>
              {coordinates(@optical["tail"]["center"])} · {@optical["tail"]["width"]} · {@optical[
                "tail"
              ]["source"]}
            </dd>
            <dt>COB UP FROM the Table</dt><dd>
              {coordinates(@optical["cob"]["upFrom"])} · OUT FROM {coordinates(
                @optical["cob"]["outFrom"]
              )}
            </dd>
            <dt>Needle FROM</dt><dd>
              {if @needle,
                do: "TURN #{@needle["turn"]} · #{coordinates(@needle["reference"])}",
                else: "Awaiting FROM Registrationing"}
            </dd>
            <dt>Particular ray TOWARD</dt><dd>
              {coordinates(@optical["particular"]["needleFollows"])}
            </dd>
          </dl>
        </details>

        <details id="diorama-here-seam">
          <summary>HERE SEAM · folding and prospective PINNING</summary>
          <p>
            The reliable FOUR and Monitor meet at the same ordered edge. The historical inclined FOUR
            extends 0.733052389 beyond its sacral chord. Actual securing remains HELD.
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
    preceding = turn && (turn["precedingPlane"] || ProjectioningManifold.reliable()["here"])
    current = turn && ProjectioningManifold.inherited_plane(turn)
    prospective = optical["prospectivePlane"]
    sections = optical["sections"]
    needle = assigns.needle
    [shaft_from, shaft_toward] = assigns.medium["needle"]

    paths = [
      {"here", close(optical["framing"]["corners"])},
      {"monitor", close(optical["framing"]["projected"])},
      {"here-seam", optical["pinning"]},
      {"tail-pinning", optical["tail"]["edge"]},
      {"staging", close(assigns.seam["reliable"]["staging"]["corners"])},
      {"groundward-human",
       [
         assigns.medium["groundward"],
         assigns.medium["seat"],
         assigns.medium["sacral"],
         assigns.medium["eye"]
       ]},
      {"needle-mount", [shaft_from, shaft_toward]}
    ]

    paths = if needle, do: paths ++ [{"needle", [shaft_toward, needle["reference"]]}], else: paths

    paths =
      paths ++
        Enum.flat_map(~w(regarding projectioning pretendProjectioning), fn office ->
          ray = material[office]
          forward = {office, [ray["origin"], material["common"]]}

          behind =
            ray["planes"]
            |> Map.values()
            |> Enum.filter(&(&1["point"] && &1["parameter"] < 0))
            |> Enum.min_by(& &1["parameter"], fn -> nil end)

          if behind,
            do: [forward, {office <> "-backward", [behind["point"], ray["origin"]]}],
            else: [forward]
        end)

    paths =
      if turn do
        paths ++
          [
            {"preceding-plane", close(preceding["corners"])},
            {"current-plane", close(current["corners"])},
            {"walking", [turn["projectedFooting"], turn["origin"], turn["precedingOrigin"]]},
            {"material-toward-here", [turn["origin"], turn["precedingOrigin"]]},
            {"seventh", close(turn["deformation"]["carried"])}
          ]
      else
        paths
      end

    paths =
      if prospective,
        do: paths ++ [{"prospective-plane", close(prospective["corners"])}],
        else: paths

    profiles =
      for index <- 0..3,
          do: {"wedging-profile", Enum.map(sections, &Enum.at(&1["corners"], index))}

    read = CardMotor.view(assigns.state, assigns.side)
    marks = markers(assigns.medium, optical, turn)
    world_paths = paths ++ profiles
    extents = Enum.flat_map(world_paths, &elem(&1, 1)) ++ Enum.map(marks, &elem(&1, 1))

    assigns =
      assign(assigns,
        paths: world_paths,
        sections: sections,
        marks: marks,
        fit: course_fit(extents, assigns.side, read),
        read: read
      )

    ~H"""
    <g
      id="diorama-purchase-geometry"
      role="img"
      aria-label="Projectioning manifold, reliable framing, material and ray correspondence"
      data-wedging={Jason.encode!(@optical["wedging"])}
      data-target={Jason.encode!(@optical["particular"]["common"])}
      data-target-source={@optical["particular"]["source"]}
      data-needle-from={if @needle, do: Jason.encode!(@needle["reference"])}
      data-needle-chart={
        if @needle, do: Jason.encode!(CardRelationings.point(@needle["reference"], @side))
      }
      data-tail-width={@optical["tail"]["width"]}
    >
      <defs>
        <marker
          id="diorama-course-arrow"
          markerWidth="5"
          markerHeight="5"
          refX="4"
          refY="2.5"
          orient="auto"
        >
          <path d="M 0 0 L 5 2.5 L 0 5 Z" fill="#ffe6ac" />
        </marker>
      </defs>
      <g class="diorama-manifold-layout">
        <g transform={@fit} id="diorama-manifold-drawing">
          <polyline
            :for={{office, path} <- @paths}
            data-purchase-office={office}
            marker-end={if office == "material-toward-here", do: "url(#diorama-course-arrow)"}
            points={points(path, @side, @read)}
          >
            <title>{office}</title>
          </polyline>
          <polyline
            :for={section <- @sections}
            data-purchase-office="wedging-square"
            data-extent={section["extent"]}
            points={points(close(section["corners"]), @side, @read)}
          />
          <circle
            :for={{office, point} <- @marks}
            data-purchase-point={office}
            cx={hd(screen(point, @side, @read))}
            cy={List.last(screen(point, @side, @read))}
            r="4"
          >
            <title>{office}</title>
          </circle>
        </g>
      </g>
      <g class="diorama-manifold-key" aria-hidden="true">
        <text x="23" y="101" data-key="regarding">Eye · Regarding</text>
        <text x="23" y="119" data-key="projectioning">Main light</text>
        <text x="23" y="137" data-key="pretendProjectioning">Pretend light</text>
        <text x="23" y="155" data-key="reference">Dashed light · behind origin</text>
        <text x="23" y="173" data-key="human">Groundward Human · Seat</text>
        <text x="354" y="101" data-key="reference">FOUR · Monitor · HERE SEAM</text>
        <text :if={@turn} x="354" y="119" data-key="preceding-plane">Preceding plane</text>
        <text :if={@turn} x="354" y="137" data-key="current-plane">Current plane · Footing</text>
        <text :if={@optical["prospectivePlane"]} x="354" y="155" data-key="prospective-plane">
          Prospective plane
        </text>
        <text x="354" y="173" data-key="reference">45° STAGING</text>
      </g>
    </g>
    """
  end

  defp markers(medium, optical, turn) do
    points = [
      {"Seat", medium["seat"]},
      {"Eye", medium["eye"]},
      {"Main source", optical["particular"]["projectioning"]["origin"]},
      {"Pretend source", optical["particular"]["pretendProjectioning"]["origin"]},
      {"Material target", optical["particular"]["common"]}
    ]

    if turn, do: points ++ [{"Projected Footing", turn["projectedFooting"]}], else: points
  end

  defp course_fit(extents, side, read) do
    projected =
      Enum.map(extents, &CardRelationings.point(&1, side)) |> CardMotor.project(side, read)

    {left, right} = projected |> Enum.map(&hd/1) |> Enum.min_max()
    {top, bottom} = projected |> Enum.map(&List.last/1) |> Enum.min_max()
    scale = min(480 / max(right - left, 1), 154 / max(bottom - top, 1))
    dx = 300 - (left + right) / 2 * scale
    dy = 266 - (top + bottom) / 2 * scale
    "translate(#{dx} #{dy}) scale(#{scale})"
  end

  defp screen(point, side, read),
    do: CardMotor.project([CardRelationings.point(point, side)], side, read) |> hd()

  defp reference(assigns) do
    pockets = CardThreshold.source()["pockets"]
    selection = assigns.state["pocket"]
    address = get_in(assigns.state, ["pocket_reference", "address"]) || [0, 0]
    course = TraversalingPurchase.course(assigns.state)

    assign(assigns,
      medium: TraversalingPurchase.medium(),
      optical: TraversalingPurchase.correspondence(selection, address, assigns.state),
      needle: assigns.state["needle_from"],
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

  defp coordinates(nil), do: "—"

  defp coordinates(values),
    do: Enum.map_join(values, ", ", &:erlang.float_to_binary(&1 * 1.0, decimals: 3))
end
