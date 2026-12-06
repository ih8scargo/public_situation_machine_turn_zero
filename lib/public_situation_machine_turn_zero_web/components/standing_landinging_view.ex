defmodule PublicSituationMachineTurnZeroWeb.StandingLandingingView do
  use PublicSituationMachineTurnZeroWeb, :html

  alias PublicSituationMachineTurnZero.Architecture.CivicInstrument
  alias PublicSituationMachineTurnZeroWeb.CardMotorView

  attr :model, :map, required: true
  attr :face, :string, required: true
  attr :at_rest, :boolean, required: true
  attr :selected, :integer, required: true
  attr :turn, :integer, required: true
  attr :text, :string, required: true
  attr :posture, :string, required: true

  def geometry(assigns) do
    ~H"""
    <g
      id="constitutional-middle"
      data-configuration={Jason.encode!(@model.evidence)}
      data-face={@face}
      data-turn={@turn}
    >
      <title>THIS ONE STANDINGING LANDINGING FROM HERE</title>
      <defs>
        <radialGradient id="central-glow">
          <stop stop-color="#547c87" stop-opacity=".15" />
          <stop offset="1" stop-color="#162a35" stop-opacity="0" />
        </radialGradient>
        <linearGradient id="waistband-wash" x2="1" y2="1">
          <stop stop-color="#d4a460" stop-opacity=".27" />
          <stop offset="1" stop-color="#d4a460" stop-opacity=".025" />
        </linearGradient>
      </defs>
      <polyline id="landinging-post" points={points(@model.post)} class="central-post" />
      <polyline :if={@at_rest} points={points(@model.globe_support)} class="central-spine" />
      <path class="central-spine-shadow" d={line(@model.spine)} />
      <polyline id="standing-landinging-spine" class="central-spine" points={points(@model.spine)} />
      <polygon id="anchored-circle" points={points(@model.circle)} class="central-circle" />
      <polygon :for={hip <- @model.hips} points={points(hip)} class="central-hip" />
      <g
        id="shellhouse-waistband-geometry"
        data-material-turn={@turn}
        data-segmentation="NINTH"
        aria-label="Waistband WEDGING · FOUR Squares"
      >
        <g id="sheet-waistband">
          <polygon
            :for={panel <- @model.waistband}
            id={"waistband-surface-#{panel.index}"}
            data-waistband-square={panel.index + 1}
            points={points(panel.outline)}
            data-constitutional-control
            phx-click={if(@face == "A", do: "shellhouse-square")}
            phx-value-index={panel.index}
            class={["central-panel", "panel-#{panel.index}", panel.index == @selected && "elected"]}
          />
          <g :for={joint <- @model.wedges} data-posture={joint.office}>
            <polyline :for={edge <- joint.edges} points={points(edge)} class="central-panel-join" />
          </g>
        </g>
      </g>
      <polygon id="landinging-here-wedge" class="central-wedge" points={points(@model.wedge)} />
      <polyline id="landinging-here-square" class="central-here" points={points(@model.here)} />
      <polyline id="centered-approach" class="central-approach" points={points(@model.leading)} />
      <polyline :if={@model.acquired} points={points(@model.acquired)} class="central-acquired" />
      <polygon id="rooming-one-floor" class="central-room-floor" points={points(@model.floor)} />
      <polygon id="approaching-rooming-one" points={points(@model.door)} class="central-door" />
      <g :if={@face == "A"} transform={at(@model.rooming)} class="central-rooming-sign">
        <text x="12" y="23">ROOMING ONE</text>
        <text x="12" y="37">GALLERY DOOR ONE</text>
      </g>
      <g id="approaching-pocketing-one" transform={at(@model.pocket)} class="central-pocket">
        <circle r="8" />
        <circle r="2.5" />
        <text :if={@face == "A"} x="19" y="-5">POCKETING ONE</text>
        <text :if={@face == "A"} x="19" y="9">
          <tspan>THIS NEXT APPROACHING</tspan><tspan x="19" dy="11">LANDINGING</tspan>
        </text>
      </g>
      <g
        id="groundward-landinging"
        data-world={Jason.encode!(@model.evidence.grounding)}
        transform={at(@model.origin)}
        class="central-ground"
      >
        <circle r="6" /><path d="M-16 4H16" />
        <text x="-12" y="28" text-anchor="end">Groundward Landinging</text>
        <text x="-12" y="41" text-anchor="end" class="constitutional-office">{@posture}</text>
      </g>
      <g
        id="constitutional-cross"
        transform={at(@model.cross)}
        class="central-cross"
        data-constitutional-control
        role={if(@face == "A" && !@at_rest, do: "button")}
        tabindex={if(@face == "A" && !@at_rest, do: "0")}
        aria-label="Projectioning Cross · FOUR"
        phx-click={if(@face == "A" && !@at_rest, do: "shellhouse-square")}
        phx-keydown={if(@face == "A" && !@at_rest, do: "shellhouse-square")}
        phx-key="Enter"
        phx-value-index="3"
      >
        <circle r="11" />
        <path d="M-17 0H17M0 -17V17" />
        <text :if={@face == "A"} x="17" y="-22">Projectioning Cross</text>
      </g>
      <g
        id={if(@at_rest, do: "flat-writing-origin", else: "ordinary-projection")}
        data-writing={Jason.encode!(@model.writing_reference)}
        data-standing={if(@text != "", do: "prospective", else: "registered-pretend")}
        transform={at(@model.writing)}
        class="central-writing"
      >
        <circle r="4" />
        <title>{@text}</title>
        <text :if={@face == "A"} x="-9" y="12" text-anchor="end">FROM HERE</text>
      </g>
      <g
        :if={@model.holding}
        id="over-across-standing"
        transform={at(@model.table)}
        class="central-table"
      >
        <path d="M-14 1H14" />
        <text :if={@face == "A"} x="-12" y="-11" text-anchor="end">UP UPON the Table</text>
      </g>
      <g
        :for={panel <- @model.waistband}
        id={"sheet-globe-panel-#{panel.index}"}
        class={["central-election", "panel-#{panel.index}"]}
        transform={at(panel.mark)}
        tabindex={if(@face == "A", do: "0")}
        role={if(@face == "A", do: "button")}
        aria-label={panel.name}
        aria-pressed={if(@face == "A", do: to_string(panel.index == @selected))}
        data-constitutional-control
        data-world={Jason.encode!(panel.signed)}
        data-joining-source={panel.source}
        phx-click={if(@face == "A", do: "shellhouse-square")}
        phx-keydown={if(@face == "A", do: "shellhouse-square")}
        phx-key="Enter"
        phx-value-index={panel.index}
      >
        <circle r="11" /><text y="3.5" text-anchor="middle">{panel.index + 1}</text>
      </g>
      <g :if={@face == "B"} class="central-reciprocal-callouts">
        <polyline points={points([@model.cross, [326, 160], [349, 160]])} />
        <text x="354" y="164">Projectioning Cross</text>
        <polyline points={points([@model.pocket, [347, 211], [371, 211]])} />
        <text x="376" y="215">POCKETING ONE</text>
        <text x="376" y="227" class="secondary-callout">THIS NEXT APPROACHING LANDINGING</text>
        <polyline points={points([@model.rooming, [126, 185], [50, 185]])} />
        <text x="50" y="173">ROOMING ONE</text>
        <text x="50" y="201" class="secondary-callout">GALLERY DOOR ONE</text>
        <polyline :if={@model.holding} points={points([@model.table, [126, 345], [53, 345]])} />
        <text :if={@model.holding} x="53" y="358">UP UPON the Table</text>
      </g>
      <g :if={@at_rest} id="civic-rest" class="central-arrival">
        <g transform={at(@model.globe)}>
          <g id="civic-rest-cob" class="central-globe">
            <circle r="23" />
            <ellipse rx="12" ry="23" />
            <ellipse rx="23" ry="10" />
            <polyline points="-21,9 -10,9 0,-6 9,-6 21,-12" />
          </g>
        </g>
        <g transform={at(@model.globe)} class="central-inscription">
          <g transform="translate(-19 -11) rotate(-58) scale(.51) translate(-303 -96)">
            <CardMotorView.inscription caption="THE PUBLIC SITUATION MACHINE" />
          </g>
        </g>
      </g>
      <g
        :if={!@at_rest}
        id="responsive-handle"
        transform={at(@model.center)}
        data-cross-handle
        role="button"
        tabindex="0"
        aria-label="Regard around the held center"
        class="central-regarding"
      >
        <circle r="13" />
        <path d="M-6 0H6M-6 0L-3 -3M6 0L3 3" />
      </g>
    </g>
    """
  end

  defp points(list), do: CivicInstrument.points(list)
  defp line(list), do: "M" <> Enum.map_join(list, "L", &Enum.join(&1, ","))
  defp at([x, y]), do: "translate(#{x} #{y})"
end
