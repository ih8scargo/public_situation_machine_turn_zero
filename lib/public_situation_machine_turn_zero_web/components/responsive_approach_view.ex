defmodule PublicSituationMachineTurnZeroWeb.ResponsiveApproachView do
  use PublicSituationMachineTurnZeroWeb, :html

  alias PublicSituationMachineTurnZero.Architecture.CivicInstrument, as: Civic
  alias PublicSituationMachineTurnZero.Architecture.ResponsiveApproach, as: Approach

  attr :state, :map, required: true
  attr :identity, :map, required: true
  attr :specimen, :map, required: true

  def stage(assigns) do
    state = assigns.state
    doors = Approach.door_readbacks(state)
    {cob, paths} = Approach.cob(state, assigns.identity["cob"])
    floor = Approach.perimeter(state)

    sectors =
      if state.locality do
        [floor]
      else
        floor
        |> Enum.chunk_every(2, 1, :discard)
        |> Enum.map(fn [a, b] -> [Approach.origin(state), a, b, Approach.origin(state)] end)
      end

    assigns =
      assign(assigns,
        doors: doors,
        cob: cob,
        meridians: paths,
        sectors: sectors,
        referent: Approach.source(),
        floor: floor,
        cross: Civic.source()["cross"]
      )

    ~H"""
    <g
      id="responsive-stage"
      data-yaw={@state.yaw}
      data-distance={@state.distance}
      data-phase={@state.phase}
      data-locality={@state.locality || "gallery"}
      data-selected={@state.selected}
      data-material-authority="held"
    >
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
        data-operation={Approach.next_operation(@state, door.id)}
        data-ground={Jason.encode!(Approach.door_ground(door, @state))}
        data-world={Jason.encode!(door.points)}
        role="button"
        tabindex="0"
        aria-label={door_name(door.id)}
        aria-pressed={to_string(@state.selected == door.id)}
        phx-keydown="responsive-control"
        phx-key="Enter"
        phx-value-operation={Approach.next_operation(@state, door.id)}
        phx-value-id={door.id}
      >
        <polygon
          points={Civic.points(Approach.project(door.points, @state))}
          class={["responsive-leaf", @state.selected == door.id && "selected"]}
        />
        <% [[x, y] | _] = Approach.project([Enum.at(door.points, 2)], @state) %>
        <text x={x - 8} y={y + 15} class="responsive-door-number">{door_number(door.id)}</text>
        <polyline
          :if={Approach.receive_path(door, @state)}
          data-reciprocal-door={door.id}
          points={Civic.points(Approach.project(Approach.receive_path(door, @state), @state))}
          class="responsive-reciprocal"
        />
      </g>
      <g
        :if={@state.pointer}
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
        :if={!@state.locality}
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
        id="responsive-cross"
        data-center={Jason.encode!(@cross["point"])}
        data-world={Jason.encode!(@cross["paths"])}
      >
        <polyline
          :if={@state.pointer}
          id="responsive-ray"
          points={Civic.points(Approach.ray(@state))}
          class="responsive-reciprocal"
        />
        <% [native, screen] = [
          @cross["paths"] |> List.last() |> hd(),
          Civic.cross_paths() |> List.last() |> hd()
        ] %>
        <circle
          id="responsive-handle"
          data-cross-handle="true"
          data-position={Jason.encode!(native)}
          cx={hd(screen)}
          cy={List.last(screen)}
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
      <g
        id="responsive-cob"
        data-represents={@referent["table"]["id"]}
        data-table-locality={Jason.encode!(@referent["table"]["point"])}
        tabindex="0"
        role="button"
        aria-label="COB · Consoling and Stage Apron"
        phx-keydown="responsive-control"
        phx-key="Enter"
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

  attr :state, :map, required: true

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
