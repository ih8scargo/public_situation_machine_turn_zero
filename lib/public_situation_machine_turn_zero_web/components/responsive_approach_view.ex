defmodule PublicSituationMachineTurnZeroWeb.ResponsiveApproachView do
  use PublicSituationMachineTurnZeroWeb, :html

  alias PublicSituationMachineTurnZero.Architecture.Bearingings
  alias PublicSituationMachineTurnZero.Architecture.ConstitutionalAlignment
  alias PublicSituationMachineTurnZero.Architecture.CardRelationings
  alias PublicSituationMachineTurnZero.Architecture.CivicInstrument, as: Civic
  alias PublicSituationMachineTurnZero.Architecture.ResponsiveApproach, as: Approach

  attr :state, :map, required: true
  attr :identity, :map, required: true
  attr :specimen, :map, required: true
  attr :diorama, :boolean, default: false
  attr :side, :string, default: "A"
  attr :groundward, :boolean, default: false
  attr :track, :boolean, default: false
  attr :cob_receiving, :boolean, default: false

  def stage(assigns) do
    state = assigns.state
    doors = Approach.door_readbacks(state)
    {cob, paths} = Approach.cob(state, assigns.identity["cob"], assigns.diorama)
    floor = Approach.perimeter(state)

    sectors =
      if state.locality do
        [floor]
      else
        floor
        |> Enum.chunk_every(2, 1, :discard)
        |> Enum.map(fn [a, b] -> [Approach.origin(state), a, b, Approach.origin(state)] end)
      end

    room = if assigns.diorama, do: Approach.rooming_section(state)

    presented_table =
      if room || (assigns.diorama && state.table_tilt > 0),
        do: Approach.table_section(state, room)

    assigns =
      assign(assigns,
        doors: doors,
        cob: cob,
        meridians: paths,
        sectors: sectors,
        referent: Approach.source(),
        floor: floor,
        cross: Civic.source()["cross"],
        room: room,
        presented_table: presented_table,
        door_regarding:
          if(assigns.diorama, do: ConstitutionalAlignment.door_regarding(state, assigns.side)),
        guide: Bearingings.zeroeth(assigns.side),
        reciprocal_table:
          presented_table &&
            Enum.map(presented_table.path, &CardRelationings.point(&1, assigns.side))
      )

    ~H"""
    <g
      id="responsive-stage"
      data-yaw={@state.yaw}
      data-table-tilt={@state.table_tilt}
      data-distance={@state.distance}
      data-phase={@state.phase}
      data-locality={@state.locality || "gallery"}
      data-selected={@state.selected}
      data-material-authority="held"
    >
      <g
        :if={@room}
        id="diorama-room"
        data-room={@state.locality}
        data-threshold={Jason.encode!(@room.threshold)}
        data-scope="PRETEND"
      >
        <polygon
          class="diorama-room-floor"
          points={Civic.points(Approach.project(@room.floor, @state))}
        />
        <polygon
          :for={side <- @room.sides}
          class="diorama-room-wall"
          points={Civic.points(Approach.project(side, @state))}
        />
        <% [[lx, ly]] = Approach.project([@room.landinging], @state) %>
        <ellipse id="diorama-landinging" cx={lx} cy={ly} rx="18" ry="6" class="diorama-landinging" />
        <polyline
          :if={@groundward}
          class="diorama-floor-bearing"
          points={Civic.points(Approach.project([@room.landinging, @room.threshold], @state))}
        />
        <polyline
          :if={@track}
          id="diorama-track-stitch"
          class="diorama-track-stitch"
          points={
            Civic.points(
              Approach.project([@room.table_point, @room.landinging, @room.threshold], @state)
            )
          }
        />
      </g>
      <polyline
        :for={{sector, index} <- Enum.with_index(@sectors)}
        class="civic-wedging"
        data-sector={index}
        data-world={Jason.encode!(sector)}
        points={Civic.points(Approach.project(sector, @state))}
      />
      <g
        :for={door <- @doors}
        data-responsive-door={door.id}
        data-jamb={Jason.encode!(door.jamb)}
        data-angle={door.angle}
        data-bearing={Jason.encode!(door.bearing)}
        data-operation={door_operation(@state, door.id, @diorama)}
        data-ground={Jason.encode!(Approach.door_ground(door, @state))}
        data-world={Jason.encode!(door.points)}
        role="button"
        tabindex="0"
        aria-label={door_name(door.id)}
        aria-pressed={to_string(@state.selected == door.id)}
        phx-keydown="responsive-control"
        phx-key="Enter"
        phx-value-operation={door_operation(@state, door.id, @diorama)}
        phx-value-id={door.id}
      >
        <polygon
          points={Civic.points(Approach.project(door.points, @state))}
          class={["responsive-leaf", @state.selected == door.id && "selected"]}
        />
        <% [[x, y] | _] = Approach.project([Enum.at(door.points, 2)], @state) %>
        <text x={x - 8} y={y + 15} class="responsive-door-number">{door_number(door.id)}</text>
        <circle
          :if={@diorama && is_nil(@state.locality)}
          class="responsive-door-election"
          data-responsive-elect={door.id}
          cx={x}
          cy={y}
          r="8"
        >
          <title>Regard this Door · Space</title>
        </circle>
        <polyline
          :if={Approach.receive_path(door, @state)}
          data-reciprocal-door={door.id}
          points={Civic.points(Approach.project(Approach.receive_path(door, @state), @state))}
          class="responsive-reciprocal"
        />
      </g>
      <g
        :if={@door_regarding}
        id="centered-door-regarding"
        data-registration={Jason.encode!(@door_regarding)}
        aria-label="Centered Regarding of the elected field-side Door"
      >
        <polyline
          :for={square <- @door_regarding["squares"]}
          points={Civic.points(square)}
          class="centered-door-square"
        />
        <polyline
          :for={wedging <- @door_regarding["wedgings"]}
          points={Civic.points(wedging)}
          class="centered-door-wedging"
        />
        <polygon points={Civic.points(@door_regarding["doorOutline"])} class="centered-door-outline" />
      </g>
      <g
        :if={@state.pointer && !@diorama}
        id="responsive-over-across"
        data-material={@specimen["id"]}
        data-term={@specimen["term"]}
        data-turn={@specimen["turn"]}
        data-source={@specimen["source"]["revision"]}
        data-native-origin={Jason.encode!(@specimen["plane"]["center"])}
      >
        <polyline
          :for={shape <- @specimen["strokes"]}
          class="responsive-reciprocal"
          points={Civic.points(Approach.project(shape, @state))}
        />
        <polyline
          class="responsive-reciprocal"
          points={
            Civic.points(Approach.project([@specimen["plane"]["center"], @state.pointer.tip], @state))
          }
        />
      </g>
      <g
        :if={!@state.locality && !@diorama}
        id="responsive-cylinder"
        data-responsive-door="lower-door"
        data-operation={Approach.next_operation(@state, "lower-door")}
        tabindex="0"
        role="button"
        aria-label="Regard the Cylinder locality"
        phx-keydown="responsive-control"
        phx-key="Enter"
        phx-value-id="lower-door"
        phx-value-operation={Approach.next_operation(@state, "lower-door")}
      >
        <% [[x, y]] = Approach.project([@referent["cylinder"]["threshold"]], @state) %>
        <circle cx={x} cy={y} r="8" class="responsive-cylinder" />
        <text x={x + 13} y={y} class="responsive-door-number">Cylinder</text>
      </g>
      <g
        :if={@presented_table}
        id="diorama-table"
        data-world={Jason.encode!(@presented_table.path)}
        data-placement={Jason.encode!(@presented_table.point)}
        data-chart={Jason.encode!(@reciprocal_table)}
        data-axis={Jason.encode!(@guide["axis"])}
      >
        <polygon
          class="diorama-tabletop"
          points={Civic.points(Approach.project(@presented_table.path, @state))}
        />
        <% [[tx, ty]] = Approach.project([@presented_table.point], @state) %>
        <text x={tx} y={ty + 4} text-anchor="middle" class="diorama-table-title">Table</text>
      </g>
      <g
        id="responsive-cross"
        data-center={Jason.encode!(@cross["point"])}
        data-zeroeth={Jason.encode!(@guide)}
        data-handle-frame={if @diorama, do: "fixed aperture", else: nil}
        data-elected-bearing={@state.yaw}
        data-world={Jason.encode!(@cross["paths"])}
      >
        <polyline
          :if={@state.pointer}
          id="responsive-ray"
          data-origin={if @diorama, do: Jason.encode!(@cross["point"])}
          points={
            Civic.points(
              if @diorama,
                do: [[300, 303] | Approach.project([Approach.cob_base(@state, true)], @state)],
                else: Approach.ray(@state)
            )
          }
          class="responsive-reciprocal"
        />
        <% native = @cross["paths"] |> List.last() |> hd() %>
        <% [hx, hy] = Civic.cross_paths() |> List.last() |> hd() %>
        <circle
          id="responsive-handle"
          data-cross-handle="true"
          data-position={Jason.encode!(native)}
          cx={hx}
          cy={hy}
          r="18"
          class="responsive-handle"
          tabindex="0"
          role="button"
          aria-label="Sweep the Projectioning Cross Handle"
        />
        <polyline
          :for={points <- Civic.cross_paths()}
          class="toy-box-cross"
          points={Civic.points(points)}
        />
      </g>
      <path
        :if={@cob_receiving}
        class="diorama-cob-line"
        d={"M #{hd(@cob)} #{List.last(@cob)} Q #{hd(@cob)} 440 120 485"}
      />
      <g
        id="responsive-cob"
        data-world={Jason.encode!(Approach.cob_base(@state, @diorama))}
        data-standing={if @diorama && @state.pointer, do: Jason.encode!(@state.pointer.cob)}
        data-receiving={@cob_receiving && "true"}
        data-represents={@referent["table"]["id"]}
        data-table-locality={Jason.encode!(@referent["table"]["point"])}
        tabindex="0"
        role="button"
        aria-label="COB · Consoling and Stage Apron"
        phx-keydown={
          if !@cob_receiving, do: if(@diorama, do: "diorama-reading", else: "responsive-control")
        }
        phx-key="Enter"
        phx-value-office={if @diorama, do: "surfaces"}
        phx-value-operation="consoles"
      >
        <polyline :for={points <- @meridians} class="arrival-meridian" points={Civic.points(points)} />
        <circle cx={hd(@cob)} cy={List.last(@cob)} r="13" fill="transparent" />
      </g>
      <polyline
        :if={@state.pointer}
        id="responsive-finite-pointing"
        data-world={Jason.encode!([@state.pointer.cob, @state.pointer.tip])}
        data-extent={@state.pointer.extent}
        points={Civic.points(Approach.project([@state.pointer.cob, @state.pointer.tip], @state))}
        class="arrival-stringing"
      />
    </g>
    """
  end

  defp door_operation(%{locality: nil}, _id, true), do: "arrive"
  defp door_operation(state, id, _), do: Approach.next_operation(state, id)

  attr :state, :map, required: true
  attr :standing, :string, default: nil
  attr :apron_reading, :string, default: nil

  def extents(assigns) do
    assigns = assign(assigns, screens: Approach.source()["screens"])

    ~H"""
    <div id="responsive-surfaces" data-apron={to_string(@state.apron)}>
      <svg
        id="responsive-apron"
        data-responsive-square="apron"
        viewBox="0 0 600 600"
        tabindex="0"
        role="button"
        phx-click="responsive-control"
        phx-value-operation="apron"
        phx-keydown="responsive-control"
        phx-key="Enter"
        aria-label="Tilt the Stage Apron"
        data-hinge={Jason.encode!(@screens["hinge"])}
      >
        <rect x="1" y="1" width="598" height="598" rx="9" class="toy-box-frame" />
        <text x="300" y="53" text-anchor="middle" class="responsive-extent-title">Stage Apron</text>
        <text
          :if={@apron_reading}
          id="diorama-apron-standing"
          x="300"
          y="90"
          text-anchor="middle"
          class="responsive-door-number"
        >
          {@apron_reading}
        </text>
        <g data-side-chart={Jason.encode!(@screens["basis"])} data-cabinet-side={@screens["side"]}>
          <polyline
            :for={points <- Approach.cabinet()}
            points={Civic.points(points)}
            class="responsive-cabinet"
          />
        </g>
        <polyline
          :for={
            points <-
              Approach.square(
                [
                  @screens["perch"],
                  @screens["hinge"],
                  loop(if @state.apron, do: @screens["down"], else: @screens["apron"])
                ],
                :apron
              )
          }
          points={Civic.points(points)}
          class="toy-box-cross"
        />
      </svg>
      <svg
        id="responsive-consoling"
        data-responsive-square="consoling"
        viewBox="0 0 600 600"
        role="img"
        aria-label="Consoling surface of the same COB"
        data-locality={@state.locality || "gallery"}
      >
        <rect x="1" y="1" width="598" height="598" rx="9" class="toy-box-frame" />
        <text x="300" y="53" text-anchor="middle" class="responsive-extent-title">
          Consoling · HERE
        </text>
        <text
          :if={@standing}
          id="diorama-here-standing"
          x="300"
          y="90"
          text-anchor="middle"
          class="responsive-door-number"
        >
          {@standing}
        </text>
        <polyline
          :for={points <- Approach.square([loop(@screens["perch"]), @screens["here"]], :consoling)}
          points={Civic.points(points)}
          class="toy-box-cross"
        />
        <polyline
          :if={@state.pointer}
          points={
            Civic.points(hd(Approach.square([[@screens["seating"], @state.pointer.tip]], :consoling)))
          }
          class="responsive-reciprocal"
        />
      </svg>
    </div>
    """
  end

  attr :state, :map, required: true

  def readback(assigns) do
    assigns =
      assign(assigns,
        doors: Approach.door_readbacks(assigns.state),
        tamping: Approach.tamping(assigns.state)
      )

    ~H"""
    <div
      id="responsive-reading"
      data-phase={@state.phase}
      data-bearing={@state.yaw}
      data-distance={@state.distance}
      data-locality={@state.locality || "gallery"}
    >
      <p>
        {@state.phase} · {@state.locality || "ROUNDABOUT Gallery"} · {number(@state.yaw)}° · Regarding scale {number(
          @state.distance
        )}
      </p>
      <p
        id="responsive-tamping"
        data-degrees={@tamping.degrees}
        data-ray={Jason.encode!(@tamping.reading)}
        data-transverse={Jason.encode!(@tamping.transverse)}
      >
        Handle at the lower Cross endpoint · TAMPING {@tamping.degrees}° · {@state.phase}
      </p>
      <p :if={@state.lock} id="responsive-lock" data-locked={@state.lock.id}>
        CLASPING · {@state.lock.id} · HERE HERE registration {Jason.encode!(@state.lock.locality)} · {Jason.encode!(
          @state.lock.bearing
        )}
      </p>
      <p :if={@state.pointer}>
        Finite Pointing-able Thing · {number(@state.pointer.extent)} World extent · reciprocal Regarding TOWARD HERE
      </p>
      <p :for={door <- @doors} :if={@state.pointer} data-response={door.id} data-angle={door.angle}>
        {door_name(door.id)} · {number(door.angle)}° · fitted joint YELLOW
      </p>
      <details id="responsive-alternatives" phx-update="ignore">
        <summary>Equivalent Regarding controls</summary>
        <button
          :for={
            {id, label} <- [
              {"left", "Turn left"},
              {"right", "Turn right"},
              {"near", "Draw TOWARD"},
              {"away", "Withdraw AWAY"},
              {"return", "Return to Reference"},
              {"consoles", "Stage Apron and Consoling"}
            ]
          }
          id={"responsive-" <> id}
          type="button"
          phx-click="responsive-control"
          phx-value-operation={id}
        >{label}</button>
      </details>
    </div>
    """
  end

  defp loop(points), do: points ++ [hd(points)]
  defp door_number("ROOMING/" <> number), do: number
  defp door_number(_), do: "Cylinder"
  defp door_name("ROOMING/" <> number), do: "Door " <> number
  defp door_name(_), do: "Cylinder Door"
  defp number(value), do: :erlang.float_to_binary(value * 1.0, decimals: 3)
end
