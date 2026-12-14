defmodule PublicSituationMachineTurnZeroWeb.StandingLandingingView do
  use PublicSituationMachineTurnZeroWeb, :html

  alias PublicSituationMachineTurnZero.Architecture.CivicInstrument
  alias PublicSituationMachineTurnZero.Architecture.FurnishingSurface

  attr :model, :map, required: true
  attr :compact, :boolean, default: false
  attr :transverse_operable, :boolean, default: false
  attr :face, :string, required: true
  attr :at_rest, :boolean, required: true
  attr :coming_aboard, :map, default: nil
  attr :selected, :integer, required: true
  attr :turn, :integer, required: true
  attr :text, :string, required: true
  attr :posture, :string, required: true
  attr :common_onward, :boolean, required: true
  attr :frozen_regarding, :string, default: nil
  attr :prospect, :map, default: nil
  attr :occasion, :string, required: true

  def geometry(assigns) do
    preparing = assigns.coming_aboard && assigns.coming_aboard.phase != "confirmed"

    globular =
      if assigns.coming_aboard, do: !assigns.coming_aboard.authored, else: assigns.at_rest

    assigns =
      assign(assigns,
        operating: assigns.face == "A" && is_nil(assigns.frozen_regarding) && !preparing,
        preparing: preparing,
        globular: globular
      )

    ~H"""
    <g
      id="constitutional-middle"
      data-configuration={
        Jason.encode!(
          if @compact,
            do: Map.take(@model.evidence, [:grounding, :central, :bearing, :acquired_road]),
            else: @model.evidence
        )
      }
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
        <clipPath id="ordinary-road-window">
          <polygon points={points(@model.road_aperture)} />
        </clipPath>
      </defs>
      <polyline id="landinging-post" points={points(@model.post)} class="central-post" />
      <polyline :if={@at_rest} points={points(@model.globe_support)} class="central-spine" />
      <path class="central-spine-shadow" d={line(@model.spine)} />
      <polyline id="standing-landinging-spine" class="central-spine" points={points(@model.spine)} />
      <polygon id="anchored-circle" points={points(@model.circle)} class="central-circle" />
      <polyline
        :if={@common_onward}
        id="common-onward-tunnel"
        class="common-onward-tunnel"
        points={points(@model.circle)}
      />
      <polyline
        :if={@prospect || @common_onward}
        id="ordinary-finite-monitor"
        class="central-finite-monitor"
        points={points(@model.monitor)}
        data-monitor-scroll
      />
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
            phx-click={if(@operating, do: "shellhouse-square")}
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
      <g
        :if={@model.prepared_stage}
        id="ordinary-prepared-stage"
        data-reading={Jason.encode!(@model.prepared_stage.reading)}
        class="fifth-prepared-stage"
      >
        <polygon points={points(@model.prepared_stage.stage)} />
        <polygon id="ordinary-prepared-there" points={points(@model.prepared_stage.there)} />
      </g>
      <.transverse :if={@model.transverse} model={@model.transverse} />
      <polyline :if={@model.acquired} points={points(@model.acquired)} class="central-acquired" />
      <polyline
        :for={outline <- @model.frozen_outlines}
        id={"ordinary-frozen-outline-" <> outline.id}
        class="central-frozen-outline"
        points={points(outline.outline)}
        data-selected={to_string(not is_nil(@frozen_regarding))}
      >
        <title>{outline.office}</title>
      </polyline>
      <polygon id="rooming-one-floor" class="central-room-floor" points={points(@model.floor)} />
      <polygon id="approaching-rooming-one" points={points(@model.door)} class="central-door" />
      <g :if={@face == "A" && !@prospect} transform={at(@model.rooming)} class="central-rooming-sign">
        <text x="12" y="23">ROOMING ONE</text>
        <text x="12" y="37">GALLERY DOOR ONE</text>
      </g>
      <g id="approaching-pocketing-one" transform={at(@model.pocket)} class="central-pocket">
        <circle r="8" />
        <circle r="2.5" />
        <text :if={@face == "A" && !@prospect} x="19" y="-5">
          {if @model.pocket_ordinal == 1, do: "POCKETING ONE", else: "POCKETING TWO"}
        </text>
        <text :if={@face == "A" && !@prospect} x="19" y="9">
          <tspan>THIS NEXT APPROACHING</tspan><tspan x="19" dy="11">LANDINGING</tspan>
        </text>
      </g>
      <g :if={@face == "A" && @prospect} class="central-reciprocal-callouts">
        <polyline points={points([@model.pocket, [421, 180], [452, 180]])} />
        <text x="458" y="174">
          {if @model.pocket_ordinal == 1, do: "POCKETING ONE", else: "POCKETING TWO"}
        </text>
        <text x="458" y="190" class="secondary-callout">Projectioning Cross</text>
        <text x="458" y="204" class="secondary-callout">THIS NEXT APPROACHING</text>
        <text x="458" y="216" class="secondary-callout">LANDINGING</text>
        <polyline points={points([@model.rooming, [434, 350], [457, 350]])} />
        <text x="463" y="349">ROOMING ONE</text>
        <text x="463" y="363" class="secondary-callout">GALLERY DOOR ONE</text>
      </g>
      <g :if={@prospect || @common_onward} id="ordinary-paired-rays">
        <polyline id="ordinary-eye-ray" class="central-eye-ray" points={points(@model.eye_ray)} />
        <polyline id="ordinary-light-ray" class="central-light-ray" points={points(@model.light_ray)} />
      </g>
      <polyline
        :if={@common_onward && @model.from_there}
        id="ordinary-material-from-there"
        class="central-from-there"
        points={points(@model.from_there)}
      />
      <polyline
        :for={joint <- @model.road_weave}
        :if={@prospect || @model.evidence.inscription.scope != "closed"}
        id={"road-con-jointing-" <> joint.id}
        class="road-con-jointing"
        points={points(joint.points)}
        data-disposition={joint.disposition}
      />
      <g
        :if={!@at_rest && @model.evidence.inscription.scope in ["letter", "interval"]}
        id="ordinary-road-measures"
        data-measures={Jason.encode!(@model.evidence.road_measures)}
        class="road-measure-lines"
      >
        <polyline :for={{office, line} <- @model.road_measure_lines} points={points(line)}>
          <title>{road_measure_title(office)}</title>
        </polyline>
      </g>
      <g
        :if={!@at_rest && @model.inscription != []}
        id="ordinary-janusite-inscription"
        data-scope={@model.evidence.inscription.scope}
        clip-path="url(#ordinary-road-window)"
      >
        <.road_cage
          :for={cage <- @model.inscription}
          cage={cage}
          inaugural={false}
          detailed={@model.evidence.inscription.scope in ["letter", "interval"]}
        />
      </g>
      <polygon
        :if={!@at_rest && @model.evidence.road_aperture["election"] == "footing"}
        id="ordinary-road-aperture-outline"
        class="road-aperture-outline"
        points={points(@model.road_aperture)}
      />
      <circle
        :if={@prospect}
        id="seam-fashioning-point"
        class="central-seam-fashioning"
        cx={hd(@model.bottom)}
        cy={List.last(@model.bottom)}
        r="4"
      >
        <title>Centered Fashioning THROUGH the TWO TOWARD THREE SEAM</title>
      </circle>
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
        :if={@operating && !@at_rest}
        id="prospective-cross-grip"
        class="central-prospective-grip"
        transform={at(@model.cross)}
        tabindex="0"
        role="button"
        aria-label="Take hold of the Projectioning Cross FOR prospective WEDGING"
        data-occasion={@occasion}
        data-address={Jason.encode!(@model.evidence.optics["address"])}
        data-ordinal={@model.pocket_ordinal}
        data-pivot={@model.evidence.optics["pivot"]}
      >
        <circle cx="-17" cy="15" r="7" />
        <path d="M-21 15h8m-4-4v8" />
      </g>
      <g
        id="constitutional-cross"
        transform={at(@model.cross)}
        class="central-cross"
        data-constitutional-control
        role={if(@operating && !@at_rest, do: "button")}
        tabindex={if(@operating && !@at_rest, do: "0")}
        aria-label="Projectioning Cross · FOUR"
        phx-click={if(@operating && !@at_rest, do: "shellhouse-square")}
        phx-keydown={if(@operating && !@at_rest, do: "shellhouse-square")}
        phx-key="Enter"
        phx-value-index="3"
      >
        <circle r="11" />
        <path d="M-17 0H17M0 -17V17" />
        <text :if={@face == "A" && !@prospect} x="17" y="-22">Projectioning Cross</text>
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
        tabindex={if(@operating, do: "0")}
        role={if(@operating, do: "button")}
        aria-label={panel.name}
        aria-pressed={if(@face == "A", do: to_string(panel.index == @selected))}
        data-constitutional-control
        data-world={Jason.encode!(panel.signed)}
        data-joining-source={panel.source}
        phx-click={if(@operating, do: "shellhouse-square")}
        phx-keydown={if(@operating, do: "shellhouse-square")}
        phx-key="Enter"
        phx-value-index={panel.index}
      >
        <circle r="11" /><text y="3.5" text-anchor="middle">{panel.index + 1}</text>
      </g>
      <g :if={@face == "B"} class="central-reciprocal-callouts">
        <polyline points={points([@model.cross, [326, 160], [349, 160]])} />
        <text x="354" y="164">Projectioning Cross</text>
        <polyline points={points([@model.pocket, [347, 211], [371, 211]])} />
        <text x="376" y="215">
          {if @model.pocket_ordinal == 1, do: "POCKETING ONE", else: "POCKETING TWO"}
        </text>
        <text x="376" y="227" class="secondary-callout">THIS NEXT APPROACHING LANDINGING</text>
        <polyline points={points([@model.rooming, [126, 185], [50, 185]])} />
        <text x="50" y="173">{@model.rooming_id}</text>
        <text x="50" y="201" class="secondary-callout">GALLERY DOOR</text>
        <polyline :if={@model.holding} points={points([@model.table, [126, 345], [53, 345]])} />
        <text :if={@model.holding} x="53" y="358">UP UPON the Table</text>
      </g>
      <polyline
        :if={@model.finite_approach}
        id="finite-crossing-comparison"
        aria-label="Native quarter approaching the Crossing"
        points={points(@model.finite_approach)}
        class="pointer-events-none fill-none stroke-cyan-300 stroke-[2] [stroke-dasharray:3_2]"
      />
      <polyline
        :if={@model.tail_staging}
        id="ordinary-tail-pointing"
        points={points(@model.tail_staging)}
        fill="none"
        stroke="#e8bd79"
        stroke-width="2"
        stroke-dasharray="5 3"
        pointer-events="none"
      >
        <title>Held computational Tail POINTING along the acquired signed YT reference</title>
      </polyline>
      <g id="ordinary-ribbon-section" data-section={Jason.encode!(@model.ribbon_section)}>
        <title>Registered leading section · held and receiving joints</title>
        <polygon
          id="ordinary-head-reservation"
          data-standing={@model.ribbon_section["reservation"]["standing"]}
          points={points(@model.ribbon_head)}
          class="ribbon-head-reservation"
        />
        <polygon
          :for={{cap, index} <- Enum.with_index(@model.ribbon_caps)}
          :if={@coming_aboard && @coming_aboard.authored}
          id={"ordinary-ribbon-cap-#{index + 1}"}
          points={points(cap)}
          class="ribbon-material-cap"
        />
        <polyline
          :if={@coming_aboard && @coming_aboard.authored}
          id="ordinary-ribbon-needle"
          points={points(@model.ribbon_needle)}
          class="ribbon-needle"
        />
      </g>
      <g
        :if={
          @coming_aboard && @coming_aboard.authored &&
            !(@model.upstanding_view && @model.upstanding_view.cob)
        }
        id="civic-square-cob"
        data-cob={@model.cob_identity}
        data-morphology="square"
      >
        <polygon points={points(@model.square_cob)} class="ribbon-square-cob" />
      </g>
      <g :if={@globular} id="civic-rest" class="central-arrival">
        <g transform={at(@model.globe)}>
          <g
            id="civic-rest-cob"
            class={[
              "central-globe",
              @coming_aboard && @coming_aboard.phase == "rest" && "inaugural-bobbing"
            ]}
            data-cob={@model.cob_identity}
            data-morphology="globular"
            data-bobbing={to_string(@coming_aboard != nil && @coming_aboard.phase == "rest")}
          >
            <circle r="23" />
            <ellipse rx="12" ry="23" />
            <ellipse rx="23" ry="10" />
            <polyline points="-21,9 -10,9 0,-6 9,-6 21,-12" />
          </g>
        </g>
        <g transform={at(@model.globe)} class="central-inscription">
          <g transform="translate(-19 -11) rotate(-58) scale(.51) translate(-303 -96)">
            <g id="card-letter-curvature" aria-label="THE PUBLIC SITUATION MACHINE">
              <.road_cage
                :for={cage <- @model.inaugural_inscription}
                cage={cage}
                inaugural={true}
                detailed={false}
              />
            </g>
          </g>
        </g>
      </g>
      <g
        :if={!@at_rest && !@preparing}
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
      <PublicSituationMachineTurnZeroWeb.UpstandingView.geometry
        :if={@model.upstanding}
        reading={@model.upstanding}
        model={@model.upstanding_view}
      />
      <.inaugural_geometry
        :if={@coming_aboard && !@coming_aboard.authored && @face == "A"}
        course={@coming_aboard}
        model={@model.inaugural}
      />
      <.transverse_bar
        :if={@model.transverse}
        model={@model.transverse}
        operable={@transverse_operable}
      />
    </g>
    """
  end

  attr :course, :map, required: true
  attr :model, :map, required: true

  defp inaugural_geometry(assigns) do
    ~H"""
    <g
      id="inaugural-standing"
      data-phase={@course.phase}
      data-rooming={if(@course.rooming, do: @course.rooming["id"])}
      data-rooming-floor={if(@course.rooming, do: Jason.encode!(@course.rooming["floor"]))}
      data-prepared="ROOMING/01 · POCKETING/01"
      data-pocket={if(@course.prospect, do: @course.prospect["pocket"])}
      data-address={if(@course.prospect, do: Jason.encode!(@course.prospect["address"]))}
    >
      <polygon
        :if={@course.phase in ["within", "rooming", "locked"]}
        points={points(@model.floor)}
        class="inaugural-floor"
      />
      <polygon :if={@model.room} points={points(@model.room)} class="inaugural-room-floor" />
      <polyline
        :if={@course.phase == "within"}
        points={points(@model.cylinder)}
        class="inaugural-fold"
      />
      <polyline
        :if={@course.phase == "seated" || @course.phase == "within"}
        id="inaugural-approaching-fold"
        points={points(@model.ready_fold)}
        class="inaugural-fold"
      />
      <g
        :for={door <- @model.doors}
        id={"inaugural-door-" <> String.slice(door.id, -2, 2)}
        data-inaugural-target={if(@course.phase in ["within", "rooming", "locked"], do: "door")}
        data-id={door.id}
        data-bearing={Jason.encode!(door.bearing)}
        data-world={Jason.encode!(door.world)}
        class={["inaugural-door", door.id == @course.door && "elected"]}
        role={if(@course.phase in ["within", "rooming", "locked"], do: "button")}
        tabindex={if(@course.phase in ["within", "rooming", "locked"], do: "0")}
        aria-label={"Gallery Door " <> String.slice(door.id, -2, 2)}
      >
        <polygon points={points(door.path)} />
        <text transform={at(door.at)} y="-9">{String.slice(door.id, -2, 2)}</text>
      </g>
      <g :if={@model.selection} id="inaugural-there-square">
        <polygon
          id="inaugural-there-plane"
          class="inaugural-there"
          points={points(@model.selection.there)}
          data-extent={@model.selection.there_extent}
          data-native-chart={Jason.encode!(@model.selection.chart)}
          data-inaugural-target={if(@course.phase == "rooming", do: "there")}
        />
        <polyline
          id="inaugural-netting"
          points={points(@model.selection.ray)}
          class="inaugural-netting"
        />
        <polygon
          id="inaugural-footing"
          class="inaugural-footing"
          points={points(@model.selection.footing)}
          data-extent={@model.selection.footing_extent}
        />
      </g>
      <g
        :for={option <- @model.options}
        id={"inaugural-pocket-" <> to_string(option.ordinal)}
        data-inaugural-target="pocket"
        data-id={option.id}
        transform={at(option.at)}
        role="button"
        tabindex="0"
        class="inaugural-pocket"
        aria-label={"Pocketing " <> to_string(option.ordinal)}
      >
        <circle r="10" /><text y="4">{option.ordinal}</text>
      </g>
      <g
        :if={@model.selection && @course.phase in ["rooming", "locked"]}
        id="inaugural-lock-cross"
        data-inaugural-target="cross"
        data-extent={@model.selection.footing_extent}
        class={["inaugural-cross", @course.phase == "locked" && "locked"]}
        role="button"
        tabindex="0"
        aria-pressed={to_string(@course.phase == "locked")}
        aria-label="LOCK or UN-LOCK the Projectioning Cross"
      >
        <polyline :for={arm <- @model.selection.cross} points={points(arm)} />
        <circle transform={at(@model.selection.center)} r="10" />
      </g>
      <text x="24" y="522" class="inaugural-instruction" id="inaugural-instruction">
        {if @course.phase == "rooming" && !@course.prospect,
          do: @course.door <> " · Regard another Door or elect a Pocketing",
          else: inaugural_instruction(@course.phase)}
        <tspan :if={@course.phase == "rest"} x="24" dy="18">
          ROOMING ONE · POCKETING ONE prepared
        </tspan>
      </text>
    </g>
    """
  end

  defp inaugural_instruction("rest"), do: "AT REST · Touch to take the Seat"
  defp inaugural_instruction("seated"), do: "PUFFING · Swirl to come FROM WITHIN"

  defp inaugural_instruction("within"),
    do: "FROM WITHIN · Regard ROUNDABOUT or touch a Gallery Door"

  defp inaugural_instruction("rooming"),
    do: "Elect a Pocketing or drag THERE · Touch the Cross to LOCK"

  defp inaugural_instruction("locked"), do: "PRETENDING RE-STEPPING · Swipe down from the Cross"
  defp inaugural_instruction("confirmed"), do: "Pocketing confirmed · FOR IN-Stringing-Menting"

  attr :model, :map, required: true

  defp transverse(assigns) do
    ~H"""
    <g id="ordinary-transverse" data-resolution={Jason.encode!(@model.evidence)}>
      <title>Prospective Waistband</title>
      <text x="24" y="542" class="waistband-reading">
        {if @model.evidence.face == "A", do: "FROM HERE", else: "YT TOWARD YT FROM THERE"}
        <tspan x="24" dy="17">
          SEVENTH · {rounded(@model.evidence.signed_fold)}° fold · OUT + UP held
        </tspan>
      </text>
      <g class="waistband-prospective-geometry">
        <polyline id="ordinary-transverse-seam" class="waistband-seam" points={points(@model.seam)} />
        <polygon
          :for={{square, index} <- Enum.with_index(@model.squares)}
          id={"ordinary-transverse-square-#{index + 1}"}
          class="waistband-reference-square"
          points={points(square)}
        />
        <polygon
          id="ordinary-here-wedging"
          class="waistband-here-wedging"
          points={points(@model.outline)}
        />
        <polyline
          id="ordinary-prospective-arc"
          class="waistband-arc"
          points={points(@model.available)}
        />
        <polyline id="ordinary-issued-arc" class="waistband-issued" points={points(@model.issued)} />
        <g id="ordinary-transverse-crossing" class="waistband-crossing">
          <polyline :for={line <- @model.crossing} points={points(line)} />
          <polyline
            id="ordinary-transverse-projection"
            class="waistband-projection"
            points={points(@model.projection)}
          />
        </g>
      </g>
    </g>
    """
  end

  attr :model, :map, required: true
  attr :operable, :boolean, required: true

  defp transverse_bar(assigns) do
    ~H"""
    <g
      id="ordinary-transverse-bar"
      data-transverse-control={@operable}
      data-seam={Jason.encode!(@model.seam)}
      data-here={Jason.encode!(@model.here_direction)}
      data-station={@model.station}
      data-limit={@model.limit}
      role={if(@operable, do: "slider")}
      tabindex={if(@operable, do: "0")}
      aria-label="Transverse Bar · prospective SEVENTH"
      aria-valuemin={if(@operable, do: -@model.limit)}
      aria-valuemax={if(@operable, do: @model.limit)}
      aria-valuenow={if(@operable, do: @model.station)}
      aria-valuetext={if(@operable, do: "#{@model.station} · OUT and UP held")}
    >
      <polyline class="waistband-bar" points={points(@model.bar)} />
      <polyline :if={@operable} class="waistband-bar-hit" points={points(@model.bar)} />
      <circle transform={at(@model.grip)} class="waistband-bar-grip" r="7" />
      <circle :if={@operable} transform={at(@model.grip)} class="waistband-bar-hit" r="7" />
    </g>
    """
  end

  attr :model, :map, required: true
  attr :proposal, :map, required: true
  attr :cards, :map, required: true
  attr :primary, :boolean, required: true
  attr :common_onward, :boolean, required: true
  attr :objection, :any, default: nil
  attr :frozen_regarding, :string, default: nil

  def alignment(assigns) do
    surface = FurnishingSurface.read(assigns.cards)

    assigns =
      assign(assigns,
        occasion: FurnishingSurface.ordinary_occasion(assigns.cards),
        frozen: Map.take(surface["regardings"] || %{}, ~w(ninth two)),
        clasp: assigns.proposal["regardingClasp"],
        inscription: assigns.model.evidence.inscription,
        resolution: assigns.model.regional_resolution,
        letter_form:
          to_form(%{
            "letter" => to_string(assigns.model.evidence.inscription.selected["index"] - 1)
          }),
        letters: CivicInstrument.caged_inscription(),
        optical: assigns.model.evidence.optics
      )

    ~H"""
    <section
      id="ordinary-aligning"
      class="ordinary-aligning"
      data-occasion={@occasion}
      data-optics={Jason.encode!(@optical)}
      data-fashioning={Jason.encode!(@model.evidence.fashioning)}
      data-aperture={Jason.encode!(@model.evidence.aperture)}
      data-clasp={Jason.encode!(@clasp)}
      data-relation={Jason.encode!(@model.evidence.relation)}
      data-fitment={Jason.encode!(@proposal["receivingFitment"])}
      data-represented-receiver={Jason.encode!(@model.evidence.represented_receiver)}
      data-standing={Jason.encode!(@model.evidence.standing)}
      data-road={Jason.encode!(@model.evidence.road_registration)}
      data-acquired-road={Jason.encode!(@model.evidence.acquired_road)}
      data-road-aperture={Jason.encode!(@model.evidence.road_aperture)}
      data-conjointing={Jason.encode!(@model.evidence.road_relationings)}
      data-from-there={Jason.encode!(@model.evidence.from_there)}
      data-selected-regarding={Jason.encode!(@model.evidence.selected_regarding)}
    >
      <p :if={@objection} id="ordinary-aligning-objection" role="status">{@objection}</p>
      <div class="center-regarding-controls">
        <button
          :if={@primary || @common_onward}
          id="ordinary-common-onward"
          type="button"
          phx-click="ordinary-common-onward"
          aria-pressed={to_string(@common_onward)}
        >
          {if @common_onward, do: "Return to Furnishing TOWARD", else: "Regard COMMON ONWARD"}
        </button>
        <button
          :if={@primary}
          id="ordinary-address-cross"
          type="button"
          phx-click="ordinary-regarding"
          phx-value-action="point"
          phx-value-occasion={@occasion}
        >Point THROUGH the Pocketing</button>
      </div>
      <p :if={@proposal["opticalPurchase"] || @common_onward} id="ordinary-purchase-angle">
        {rounded(@optical["bearing"])}° signed Bearing · {rounded(@optical["includedAngle"])}° between rays. {if @optical[
                                                                                                                   "monitorObstruction"
                                                                                                                 ][
                                                                                                                   "verified"
                                                                                                                 ],
                                                                                                                 do:
                                                                                                                   "Monitor · appointed obstruction.",
                                                                                                                 else:
                                                                                                                   "Monitor · obstruction verification unresolved."}
      </p>
      <p :if={@model.transverse} id="ordinary-transverse-reading" class="sr-only">
        {if @model.transverse.evidence.face == "B", do: "YT TOWARD YT FROM THERE · "} Prospective SEVENTH · {rounded(
          @model.transverse.evidence.signed_fold
        )}° fold
      </p>
      <details :if={@model.transverse} id="ordinary-prospective-incidence">
        <summary>IN-VOLUMING · signed ray incidences</summary>
        <dl :for={plane <- @model.transverse.incidence["planes"]}>
          <dt>WEDGING {plane["station"]}</dt>
          <dd>Ray FOR Regarding · {incidence_status(plane["rays"]["eye"])}</dd>
          <dd>Projectioning Ray · {incidence_status(plane["rays"]["projection"])}</dd>
        </dl>
        <p :if={@model.transverse.incidence["netting"]}>
          Prospective Observationary Netting · mounted receiving face HELD.
        </p>
      </details>
      <details
        :if={@model.seated_section}
        id="ordinary-seated-section"
        data-section={Jason.encode!(@model.seated_section)}
      >
        <summary>XT and YT Seat WEDGINGS</summary>
        <dl>
          <div :for={wedging <- @model.seated_section["wedgings"]}>
            <dt>{wedging["office"]} signed normal change</dt>
            <dd>
              {if(is_number(wedging["signedNormalChange"]),
                do: rounded(wedging["signedNormalChange"]),
                else: "A antecedent unresolved"
              )}
            </dd>
          </div>
          <dt>Axle-to-Pan datum separation</dt>
          <dd>{rounded(@model.seated_section["nativeStock"]["axleToPanGap"])}</dd>
        </dl>
        <p>{@model.seated_section["refusal"]}</p>
      </details>
      <p :if={@common_onward && @model.from_there}>
        YT TOWARD YT FROM THERE · ALONGSIDE WITH · −45°
      </p>
      <details id="ordinary-staging-regardings" phx-mounted={JS.ignore_attributes("open")}>
        <summary>Particular Regardings FOR STAGING</summary>
        <div :if={@primary} class="center-regarding-controls">
          <button
            :for={
              {slot, label} <- [
                {"ninth", "FROM NINTH AWAY FROM TWO TOWARD ZERO"},
                {"two", "FROM TWO TOWARD THREE AT FOUR"}
              ]
            }
            type="button"
            id={"ordinary-freeze-" <> slot}
            phx-click="ordinary-regarding"
            phx-value-action="freeze"
            phx-value-slot={slot}
            phx-value-occasion={@occasion}
          >Freeze {label}</button>
          <button
            :if={map_size(@frozen) == 2}
            id="ordinary-clasp-regardings"
            type="button"
            phx-click="ordinary-regarding"
            phx-value-action="clasp"
            phx-value-occasion={@occasion}
          >Clasp FOR STAGING</button>
          <button
            :if={@proposal["opticalPurchase"] || @clasp}
            id="ordinary-return-regarding"
            type="button"
            phx-click="ordinary-regarding"
            phx-value-action="return"
            phx-value-occasion={@occasion}
          >Return to the acquired Regarding</button>
        </div>
        <ul>
          <li
            :for={{slot, witness} <- Enum.sort(@frozen)}
            id={"ordinary-frozen-" <> slot}
            data-registration={Jason.encode!(witness)}
          >
            {witness["office"]} · TURN {witness["turn"]} · {rounded(witness["bearing"])}°
            <button
              type="button"
              id={"ordinary-regard-frozen-" <> slot}
              phx-click="ordinary-frozen-regarding"
              phx-value-slot={slot}
              aria-pressed={to_string(@frozen_regarding == slot)}
            >Regard</button>
          </li>
        </ul>
        <button
          :if={@frozen_regarding}
          id="ordinary-regard-current"
          type="button"
          phx-click="ordinary-frozen-regarding"
          phx-value-slot="current"
        >Regard the present occasion</button>
        <p :if={@clasp}>Clasped FOR STAGING.</p>
      </details>
      <details id="ordinary-inscription-resolution" phx-mounted={JS.ignore_attributes("open")}>
        <summary>JANUSITE lettering ALONG THROUGH the Road</summary>
        <div class="center-regarding-controls" role="group" aria-label="Road aperture">
          <button
            :for={{extent, label} <- [{"whole", "FOUR aperture"}, {"footing", "THREE aperture"}]}
            id={"ordinary-road-aperture-" <> extent}
            type="button"
            phx-click="responsive-control"
            phx-value-operation="road-aperture"
            phx-value-extent={extent}
            aria-pressed={to_string(@model.evidence.road_aperture["election"] == extent)}
          >{label}</button>
        </div>
        <div class="center-regarding-controls">
          <button
            :for={
              {scope, label} <- [
                {"whole", "Whole"},
                {"word", "Word"},
                {"letter", "Letter"},
                {"interval", "Interval"}
              ]
            }
            id={"ordinary-inscription-" <> scope}
            type="button"
            phx-click="responsive-control"
            phx-value-operation="inscription-resolution"
            phx-value-scope={scope}
            aria-pressed={to_string(@inscription.scope == scope)}
          >{label}</button>
        </div>
        <.form
          :if={@inscription.scope in ["word", "letter", "interval"]}
          id="ordinary-inscription-address"
          for={@letter_form}
          phx-change="responsive-control"
        >
          <input type="hidden" name="operation" value="inscription-letter" />
          <.input
            field={@letter_form[:letter]}
            type="select"
            label="Address ALONG THROUGH the Road"
            options={Enum.map(@letters, &{"#{&1.word} · #{&1.index} · #{&1.letter}", &1.index - 1})}
          />
        </.form>
        <output id="ordinary-letter-registration" data-inscription={Jason.encode!(@inscription)}>
          {@inscription.selected["word"]} · {@inscription.selected["letter"]} · Cage {@inscription.selected[
            "index"
          ]}. Road {rounded(@inscription.development)} developed · {rounded(@inscription.presented)} presented · {rounded(
            @inscription.seven["available"]
          )} available THROUGH SEVEN
        </output>
        <p :if={@primary && !@resolution["authoringFrame"]} id="ordinary-region-prepared">
          Furnish a fresh String here through IN-STRINGING-MENTING to particularize this Pocketing.
        </p>
        <div :if={@primary} class="center-regarding-controls">
          <button
            :for={index <- 0..4}
            id={"ordinary-interpolate-#{index}"}
            type="button"
            phx-click="ordinary-regarding"
            phx-value-action="interpolate"
            phx-value-index={index}
            phx-value-occasion={@occasion}
            disabled={is_nil(@resolution["authoringFrame"])}
            aria-pressed={to_string(@resolution["fraction"] == index / 4)}
          >{index * 25}%</button>
        </div>
      </details>
      <details id="ordinary-road-relations" phx-mounted={JS.ignore_attributes("open")}>
        <summary>CON-Jointing-Menting</summary>
        <ul>
          <li :for={joint <- @model.evidence.road_relationings["weave"]}>
            {joint["id"]} · {joint["chart"]["disposition"]}
          </li>
        </ul>
        <p>
          Gallery Floor THROUGHBY the Door and the below-Seat reference TOWARD {@model.evidence.road_relationings[
            "continuity"
          ]["sharedFrame"]["address"]}.
          ALONG THROUGH the Road TOWARD {@model.evidence.road_registration["pocket"]}.
        </p>
      </details>
    </section>
    """
  end

  attr :cage, :map, required: true
  attr :inaugural, :boolean, required: true
  attr :detailed, :boolean, required: true

  defp road_cage(assigns) do
    ~H"""
    <g
      id={if(@inaugural, do: @cage.id, else: "ordinary-" <> @cage.id)}
      class={["road-cell", @inaugural && "arrival-letter", @detailed && "road-cell-detailed"]}
      data-letter-cage={if(@inaugural, do: @cage.index)}
      data-letter-address={unless(@inaugural, do: @cage.id)}
      data-material-interval={Jason.encode!(@cage.interval)}
    >
      <title>{@cage.word} · {@cage.index} · {@cage.letter}</title>
      <polygon :for={face <- @cage.faces} points={points(face)} class="road-cell-face" />
      <polyline :for={edge <- @cage.ribbons} points={points(edge)} class="road-cell-ribbon" />
      <polyline points={points(@cage.centerline)} class="road-cell-axis" />
      <circle
        :for={[x, y] <- @cage.toes}
        class="road-cell-toe"
        cx={x}
        cy={y}
        r={if(@detailed, do: 1.45, else: 0.85)}
      />
      <text transform={"matrix(" <> Enum.join(@cage.glyph, " ") <> ")"} class="road-cell-letter">
        {@cage.letter}
      </text>
    </g>
    """
  end

  defp incidence_status(%{"illuminated" => true}), do: "forward interior incidence"

  defp incidence_status(%{"parameter" => parameter}) when parameter <= 0,
    do: "behind or at origin"

  defp incidence_status(%{}), do: "outside the finite face"
  defp incidence_status(nil), do: "parallel"

  defp points(list), do: CivicInstrument.points(list)
  defp road_measure_title(:rise), do: "COB UP BY ONE FROM the Table"
  defp road_measure_title(:prospective), do: "Prospective COB HALF TOWARD the receiver"

  defp road_measure_title(:partition),
    do: "RE-STEP extent · HALF FOR HERE and HALF FOR HERE FROM OVER ACROSS FROM HERE"

  defp rounded(number), do: :erlang.float_to_binary(number / 1, decimals: 2)
  defp line(list), do: "M" <> Enum.map_join(list, "L", &Enum.join(&1, ","))
  defp at([x, y]), do: "translate(#{x} #{y})"
end
