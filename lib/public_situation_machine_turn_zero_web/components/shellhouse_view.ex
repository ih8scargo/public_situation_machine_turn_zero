defmodule PublicSituationMachineTurnZeroWeb.ShellhouseView do
  use PublicSituationMachineTurnZeroWeb, :html

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CivicInstrument,
    ClosingFraming,
    CollarRegistration,
    Computatorium,
    FurnishingSurface,
    HarborMouthing,
    OrdinaryFraming,
    ResponsiveApproach,
    SeventhStaging,
    SheetAugmentation,
    TheatreMotor,
    TheatreStanding,
    TransverseRegarding
  }

  alias PublicSituationMachineTurnZeroWeb.SheetAugmentationView

  attr :standing, :map, required: true

  def aperture_reading(assigns) do
    body = assigns.standing["embodied"]
    frame = assigns.standing["plane"]["corners"]
    positions = project(frame ++ [hd(frame)])

    re_referenced =
      if pane = body["reReferencedPlane"] do
        corners = Enum.map(pane["corners"], &CardRelationings.native_point(&1, body["face"]))
        project(corners ++ [hd(corners)])
      end

    rays =
      if cross = body["cross"] do
        for ray <- [body["eye"], body["sacralRay"]] do
          [ray["origin"], cross]
          |> Enum.map(&CardRelationings.native_point(&1, body["face"]))
          |> project()
        end
      else
        []
      end

    assigns =
      assign(assigns, positions: positions, body: body, rays: rays, re_referenced: re_referenced)

    ~H"""
    <div id="ninth-aperture-standing" data-registration={Jason.encode!(@standing)}>
      <svg
        viewBox="0 0 600 600"
        role="img"
        aria-label="Upright NINTH plane, embodied rays and RE-referenced plane"
        class="ninth-aperture-standing"
      >
        <polyline points={@positions} stroke-dasharray="5 6" />
        <polyline :if={@re_referenced} points={@re_referenced} />
        <polyline :for={ray <- @rays} points={ray} stroke="currentColor" fill="none" />
      </svg>
      <span>Upright plane · {Float.round(@standing["seatedDistance"], 3)} extents FROM the Seat</span>
      <span :if={@body["cross"]} id="embodied-projectioning-cross">
        Projectioning Cross · Human PIVOTING {@body["degrees"]}°
      </span>
      <span :if={@standing["regardingCollar"]} id="prospective-collar-needle">
        Collar FOR Regarding · acquired at TURN {@standing["regardingCollar"]["fromOpening"]}
      </span>
      <span id="aperture-current-bearing">Aperture Regarding · {@standing["apertureBearing"]}°</span>
    </div>
    """
  end

  attr :standing, :map, required: true

  attr :primary, :boolean, required: true

  def aperture_control(assigns) do
    assigns = assign(assigns, :form, to_form(%{"datum" => assigns.standing["datum"]}))

    ~H"""
    <.form
      :if={@primary}
      for={@form}
      id="groundward-aperture-registration"
      phx-change="responsive-control"
    >
      <input type="hidden" name="operation" value="seated-plane" />
      <.input
        field={@form[:datum]}
        id="groundward-aperture-plane"
        type="select"
        label="Seated distance to the upright plane"
        options={[
          {"Near reference", "nearPlane"},
          {"Monitor reference", "monitorPlane"},
          {"Far reference", "farPlane"}
        ]}
      />
    </.form>
    <div class="diorama-actions">
      <button
        id="groundward-human-pivot-from"
        type="button"
        phx-click="responsive-control"
        phx-value-operation="pivot-human-from"
        disabled={@standing["embodied"]["degrees"] == 0}
      >Return Human PIVOTING</button>
      <button
        id="groundward-human-pivot-toward"
        type="button"
        phx-click="responsive-control"
        phx-value-operation="pivot-human-toward"
        disabled={@standing["embodied"]["degrees"] == 90}
      >Human PIVOTING · 90°</button>
    </div>
    """
  end

  def reference, do: Computatorium.reference()

  attr :reference, :map, required: true
  attr :transverse, :map, default: nil
  attr :stage_token, :string, default: nil
  attr :staging, :map, default: nil
  attr :acquired, :map, default: nil
  attr :primary, :boolean, default: false
  attr :at_rest, :boolean, default: false
  attr :horn, :map, default: nil
  attr :face, :string, default: "A"
  attr :objection, :any, default: nil

  def seam(assigns) do
    ref = assigns.reference
    seam = ResponsiveApproach.project(ref.seam, ResponsiveApproach.initial())
    [across, vertical] = hd(seam)
    [right, _] = List.last(seam)

    assigns =
      assign(assigns,
        from: across,
        to: right,
        vertical: vertical,
        seam: CivicInstrument.points(seam),
        bar: project(ref.bar),
        form: to_form(%{"station" => assigns.transverse && assigns.transverse["position"]}),
        limit: TransverseRegarding.limit(),
        evidence:
          get_in(assigns.staging || get_in(assigns.acquired, ["staged"]), [
            "readings",
            assigns.face
          ])
      )

    ~H"""
    <div id="shellhouse-seam-control" phx-hook="SeventhBar" data-stage-token={@stage_token}>
      <svg
        id="shellhouse-seam"
        viewBox={"#{@from - 4} #{@vertical - 6} #{@to - @from + 8} 12"}
        role="img"
        aria-label="Transverse bar at the HERE Square and approaching Landinging SEAM"
        data-world={Jason.encode!(@reference.seam)}
        data-bar={Jason.encode!(@reference.bar)}
        data-here={Jason.encode!(@reference.here)}
        data-monitor={Jason.encode!(@reference.upper)}
        data-lower={Jason.encode!(@reference.lower)}
        data-camera={Jason.encode!(@reference.camera)}
      >
        <polyline class="shellhouse-seam-line" points={@seam} />
        <polyline class="shellhouse-transverse-bar" points={@bar} />
        <circle
          :if={@transverse}
          id="transverse-grip"
          cx={(@from + @to) / 2 + (@to - @from) * @transverse["position"] / (2 * @limit)}
          cy={@vertical}
          r="5"
        />
        <circle
          :if={@stage_token}
          id="seventh-bar-draw"
          cx={(@from + @to) / 2 + (@to - @from) * @transverse["position"] / (2 * @limit)}
          cy={@vertical}
          r="11"
        />
      </svg>
      <.form
        :if={@transverse}
        for={@form}
        id="transverse-regarding"
        phx-change="responsive-control"
        data-registration={Jason.encode!(@transverse)}
      >
        <input type="hidden" name="operation" value="bar-regarding" />
        <.input
          field={@form[:station]}
          id="transverse-regarding-station"
          type="range"
          label="Regard OVER ACROSS from the center"
          min={-@limit}
          max={@limit}
          step="1"
          class="transverse-regarding-input w-full"
        />
        <p id="transverse-lockings">OUT + UP held · ACROSS free</p>
        <svg
          id="transverse-projectioning"
          viewBox="-4.5 -4.5 9 9"
          role="img"
          aria-label="The inner aperture projected through the held Monitor reference"
        >
          <polygon
            :for={square <- @transverse["projectedSquares"]}
            class="transverse-reference-square"
            points={CivicInstrument.points(square)}
          />
          <polyline
            class="transverse-wedging"
            points={CivicInstrument.points(@transverse["projectedWedging"])}
          />
          <circle :for={[x, y] <- @transverse["projectedWedging"]} cx={x} cy={y} r=".045" />
          <polygon points={CivicInstrument.points(@transverse["projection"])} />
        </svg>
        <details id="transverse-out-reading">
          <summary>Regarding standing standing FROM HERE UP UPON the NINTH Perch</summary>
          <p>Interpretationing Interpolationing Layering FROM HERE</p>
          <p>standing standing TOWARD Regarding</p>
          <p>Regarding Standing FROM this Standing FOR RE-REGARDING</p>
          <p>
            FROM NINTH · AWAY FROM TWO TOWARD ZERO · {Enum.join(@transverse["order"], " TOWARD ")}
          </p>
          <p id="seam-contact-reading">
            Reliable SEAM · {@transverse["seamContacts"]["distinctContacts"]} distinct native contact
            · signed normal {Float.round(@transverse["signedNormal"], 9)}
          </p>
          <dl>
            <div :for={contact <- @transverse["seamContacts"]["contacts"]}>
              <dt><code>{contact.address}</code></dt>
              <dd>
                FROM {Jason.encode!(contact.from)} TOWARD {Jason.encode!(contact.toward)} · contact {Jason.encode!(
                  contact.point
                )}
              </dd>
            </div>
          </dl>
          <p>
            Second contact open · nearest later SEAM segment
            <code>{@transverse["seamContacts"]["closestSubsequentQuarterSegment"].address}</code>
            · separation {Float.round(
              @transverse["seamContacts"]["closestSubsequentQuarterSegment"].residual,
              9
            )}
          </p>
          <p>Little Valve flap · comparison THROUGH the SEVENTH Bar</p>
          <svg
            id="transverse-receiving-piece"
            viewBox="-.16 -.09 .32 .18"
            role="img"
            aria-label="Outline of the existing Valve flap section"
          >
            <polygon points={
              CivicInstrument.points(
                get_in(@staging, ["readings", @face, "valve", "flapComparison"]) ||
                  @transverse["valve"]["atRestPreview"]
              )
            } />
          </svg>
        </details>
      </.form>
      <section
        :if={@transverse}
        id="seventh-standing"
        data-stage={Jason.encode!(@staging && Map.drop(@staging, ["readings"]))}
        data-reading={Jason.encode!(@staging && @staging["readings"][@face])}
        data-acquired={Jason.encode!(@acquired && Map.drop(@acquired, ["staged"]))}
        data-acquired-reading={Jason.encode!(get_in(@acquired, ["staged", "readings", @face]))}
      >
        <p :if={@staging || @at_rest}>
          {if(@staging, do: "AT REST FOR STAGING", else: "AT REST FOR Regarding")}
        </p>
        <p :if={@staging}>
          INTERPOLATIONING THROUGH SEVEN · station {@staging["station"]} ·
          turned flap {@staging["foldDegrees"]}°
        </p>
        <p :if={@acquired}>SEVEN acquired by qualified RE-STEP · TURN {@acquired["turn"]}</p>
        <details :if={@evidence} id="seventh-out-reading">
          <summary>Signed SEAM and Valve–Collar OUT-Reading-Menting</summary>
          <dl>
            <dt>Elected grip and signed normal</dt>
            <dd>
              {Jason.encode!(@evidence["bar"]["grip"])} · {Float.round(
                @evidence["bar"]["signedNormal"],
                9
              )}
            </dd>
            <dt>Distinct contacts with the held SEAM</dt>
            <dd>{@evidence["seam"]["nativeFold"]["distinctContacts"]}</dd>
            <dt>Valve and ordered Collar signed incidence</dt>
            <dd>
              {Float.round(@evidence["valve"]["eyeElected"]["signedIncidence"], 9)} · {Float.round(
                @evidence["valve"]["orderedCollar"]["signedIncidence"],
                9
              )}
            </dd>
            <dt>Finite Valve–Collar correspondence</dt>
            <dd>
              {if(@evidence["valve"]["matched"],
                do: "matched in order",
                else: "receiving attachment open"
              )}
            </dd>
          </dl>
        </details>
        <button
          :if={@stage_token}
          id="seventh-stage"
          type="button"
          phx-click="card-motor"
          phx-value-operation="stage_seventh"
          phx-value-token={@stage_token}
        >Draw the Transverse Bar TOWARD me</button>
        <button
          :if={@primary && @staging}
          id="seventh-release"
          type="button"
          phx-click="card-motor"
          phx-value-operation="release_seventh"
          phx-value-staging={SeventhStaging.id(@staging)}
        >Relinquish STAGING</button>
        <p :if={@objection} id="seventh-objection" role="status">{@objection}</p>
      </section>
      <section
        :if={@horn && (@horn["source"] || @horn["acquired"] != [])}
        id="horn-tunneling-standing"
        data-registration={Jason.encode!(@horn)}
      >
        <p :if={@horn["source"]}>
          Incoming Horn · {@horn["source"]["file"]["holding"]} TOWARD {@horn["source"]["toward"]} · source TURN {@horn[
            "source"
          ]["file"]["turn"]}
        </p>
        <button
          :if={@primary && @horn["source"] && !@staging}
          id="horn-tunneling-release"
          type="button"
          phx-click="card-motor"
          phx-value-operation="release_horn_tunneling"
        >Relinquish the Horn election</button>
        <p :if={@horn["staged"]} id="horn-tail-prospective">
          STAGING · Collar {@horn["staged"]["collar"]["signedDegrees"]}° FROM the preceding Bearing ·
          Eye through station {@horn["staged"]["receiver"]["station"]}
        </p>
        <details :for={reading <- @horn["acquired"]} id={"horn-tail-#{reading["turn"]}"}>
          <summary>Horn TUNNELING · acquired Tail · TURN {reading["turn"]}</summary>
          <dl>
            <dt>PINNING ALONG THROUGH the aperture</dt><dd>
              {Jason.encode!(reading["tail"]["pin"])}
            </dd>
            <dt>Independent Eye crossing</dt><dd>{Jason.encode!(reading["eye"]["intersection"])}</dd>
            <dt>Preceding Tail</dt><dd>{Jason.encode!(reading["predecessor"]["address"])}</dd>
            <dt>Valve–Collar continuation</dt>
            <dd>
              {if(reading["valveCollar"]["ordered"],
                do: "ordered centerline witness",
                else: "finite joint retained"
              )}
            </dd>
          </dl>
        </details>
      </section>
    </div>
    """
  end

  attr :open, :boolean, required: true

  attr :points, :list, default: nil

  def here_tab(assigns) do
    square = TheatreStanding.here_square()
    frame = FurnishingSurface.geometry(if(assigns.open, do: -1, else: 0))
    origin = FurnishingSurface.geometry(0)
    paths = if assigns.open, do: [frame.pivot_upper, frame.pivot_lower], else: square["paths"]

    assigns =
      assign(assigns,
        paths:
          if assigns.points do
            [CivicInstrument.points(Enum.take(assigns.points, 3))]
          else
            Enum.map(paths, &project(&1 ++ [hd(&1)]))
          end,
        native: square["paths"],
        bar: origin.bar,
        ground: ResponsiveApproach.source()["origin"],
        angle: frame.pivot
      )

    ~H"""
    <g
      id="shellhouse-here-tab"
      class="shellhouse-here-tab"
      role="button"
      tabindex="0"
      aria-label="PULL THE TAB TO STAND OPEN THE TOY BOX FROM HERE."
      aria-controls="shellhouse-cylinder"
      aria-expanded={to_string(@open)}
      phx-keydown="shellhouse-opening"
      phx-key="Enter"
      data-world={Jason.encode!(@native)}
      data-bar={Jason.encode!(@bar)}
      data-ground={Jason.encode!(@ground)}
      data-angle={@angle}
    >
      <title>PULL THE TAB TO STAND OPEN THE TOY BOX FROM HERE.</title>
      <polyline :for={path <- @paths} points={path} />
    </g>
    """
  end

  attr :reference, :map, required: true
  attr :face, :string, required: true
  attr :selected, :integer, required: true
  attr :signed_selection, :boolean, default: false
  attr :turn, :integer, required: true
  attr :posture, :string, required: true
  attr :appointed, :boolean, required: true
  attr :inaugural, :boolean, default: false

  def waistband(assigns) do
    native = SheetAugmentation.panels(assigns.face)

    points =
      Enum.flat_map(native, fn square ->
        Enum.map(square["waistband"], &screen(&1, assigns.face))
      end)

    {left, top, width, height} = bounds(points)

    assigns =
      assign(assigns,
        viewbox: "#{left - 6} #{top - 6} #{width + 12} #{height + 12}",
        aspect: "#{width + 12} / #{height + 12}"
      )

    ~H"""
    <div
      id="diorama-stage-apron"
      class="shellhouse-upper-lip"
      data-posture={@posture}
      data-occasion={if @inaugural, do: "at-rest"}
      data-cylinder={Jason.encode!(@reference.cylinder["threshold"])}
    >
      <SheetAugmentationView.waistband_elections
        face={@face}
        selected={@selected}
        signed_selection={@signed_selection}
        appointed={@appointed}
      />
      <svg
        id="shellhouse-waistband-geometry"
        viewBox={@viewbox}
        style={"--waistband-proportion: #{@aspect}"}
        aria-label="THREE WEDGING relations through the FOUR Squares"
        data-perch={Jason.encode!(@reference.perch)}
        data-computer={Jason.encode!(@reference.reciprocal_computer)}
        data-material-turn={@turn}
        data-segmentation="NINTH"
      >
        <SheetAugmentationView.waistband face={@face} appointed={@appointed} />
      </svg>
      <div class="shellhouse-postures" aria-label="THREE WEDGING postures">
        <span
          :for={
            office <-
              if(@inaugural,
                do: [@posture],
                else: [
                  if(@appointed, do: "RE-CLASPING", else: "CLASPING"),
                  "UN-CLASPING",
                  "COMMON ONWARD"
                ]
              )
          }
          data-standing={if office == @posture, do: "current"}
        >{office}</span>
      </div>
    </div>
    """
  end

  attr :proposal, :map, required: true
  attr :state, :map, required: true
  attr :responsive, :map, required: true

  def ordinary_projection(assigns) do
    text = FurnishingSurface.read(assigns.state)["text"]
    acquired = TheatreStanding.current_turn(assigns.state)
    plane = if text == "", do: acquired && acquired["plane"], else: assigns.proposal["plane"]
    writing = assigns.proposal["writing"]
    [writing_at] = ResponsiveApproach.project([writing["from"]], assigns.responsive)

    assigns =
      assign(assigns,
        text: text,
        acquired: acquired,
        actual: text == "" && is_map(plane),
        writing: writing,
        writing_at: writing_at,
        path:
          plane &&
            CivicInstrument.points(
              ResponsiveApproach.project(
                plane["corners"] ++ [hd(plane["corners"])],
                assigns.responsive
              )
            )
      )

    ~H"""
    <g
      :if={@path}
      id="ordinary-projection"
      class="ordinary-projection"
      data-standing={if @actual, do: "registered-pretend", else: "prospective"}
      data-turn={@proposal["from"]}
      data-digest={FurnishingSurface.digest(@text)}
      data-table={Jason.encode!(@proposal["workingTable"]["table"])}
      data-writing={Jason.encode!(@writing)}
    >
      <polyline points={@path} />
      <text :if={@text != ""} x={hd(@writing_at)} y={List.last(@writing_at)}>
        {String.slice(@text, 0, 45)}
      </text>
    </g>
    """
  end

  attr :proposal, :map, required: true
  attr :state, :map, required: true
  attr :working, :boolean, required: true
  attr :primary, :boolean, required: true
  attr :regarding, :boolean, required: true
  attr :alignment, :map, required: true

  attr :anchored, :boolean, default: false

  def ordinary_waist(assigns) do
    seat = PublicSituationMachineTurnZero.Architecture.SeatEqualization.read(assigns.state)
    text = FurnishingSurface.read(assigns.state)["text"]
    tail = assigns.primary && HarborMouthing.candidate(assigns.state, "reappoint_harbor_tail")

    assigns =
      assign(assigns,
        seat: seat,
        text: text,
        framing_witness: ClosingFraming.read(assigns.alignment["face"]),
        framing_entry: OrdinaryFraming.read(assigns.state),
        framing_available: OrdinaryFraming.available?(assigns.state),
        mouthing: HarborMouthing.read(assigns.state, assigns.alignment["face"]),
        mouthing_candidate: assigns.primary && HarborMouthing.candidate(assigns.state),
        tail_form: if(tail, do: to_form(Map.take(tail, ["material"]), as: :tail)),
        ready: FurnishingSurface.ordinary_ready?(assigns.state, assigns.proposal),
        prospective_collar:
          CollarRegistration.prospective(
            assigns.proposal,
            assigns.alignment,
            assigns.alignment["face"]
          )
      )

    ~H"""
    <section
      id="ordinary-waist-reading"
      class="ordinary-waist-reading"
      data-draft-digest={@proposal["draftDigest"]}
      data-turn={@proposal["from"]}
      data-pocket={@proposal["pocket"]}
      data-table={Jason.encode!(@proposal["workingTable"])}
      data-receiving={Jason.encode!(@proposal["receiving"])}
      data-wedging-centers={Jason.encode!(Enum.map(@proposal["wedgings"], & &1["center"]))}
    >
      <div :if={@working}>
        <strong>RE-Surfacing Table · {@proposal["workingTable"]["door"]}</strong>
        <span>Pocketing {String.slice(@proposal["pocket"], -2, 2)} · TURN {@proposal["from"]}</span>
        <p :if={@text != ""}>Prospective WEDGING · {length(@proposal["wedgings"])} sections</p>
        <p
          id="ordinary-return-registration"
          data-alignment={Jason.encode!(@alignment)}
          data-prospective-bearing={@proposal["bearing"]}
          data-prospective-office={@proposal["apertureOffice"]}
        >
          XT TOWARD YT FROM HERE · {@alignment["returnExtent"]} extents
          <span :if={@alignment["operation"] == "retained-tunnel"}> · acquired tunnel retained</span>
        </p>
        <details
          id="ordinary-collar-registration"
          data-prospective={Jason.encode!(@prospective_collar)}
          data-acquired={Jason.encode!(@alignment["collar"])}
        >
          <summary>JANUSITE Collar FOR Standing</summary>
          <dl :if={@alignment["collar"]}>
            <dt>Acquired at TURN {@alignment["collar"]["openedAt"]}</dt>
            <dd>XT TOWARD YT FROM HERE · {Jason.encode!(@alignment["collar"]["xtTowardYt"])}</dd>
            <dd>YT TOWARD YT FROM THERE · {Jason.encode!(@alignment["collar"]["ytTowardYt"])}</dd>
          </dl>
          <dl :for={through <- List.wrap(get_in(@alignment, ["collar", "valve", "nativeThrough"]))}>
            <dt>Finite Valve flap · <code>{Enum.at(through["addresses"], 1)}/vertices</code></dt>
            <dd>
              Direction {Jason.encode!(through["valve"]["direction"])} · entry {Jason.encode!(
                through["valve"]["intersection"]
              )} · signed incidence {through["valve"]["signedIncidence"]}
            </dd>
            <dt>
              Ordered Collar section ·
              <code>{@alignment["collar"]["cupToCollar"]["sailclothSource"]}</code>
            </dt>
            <dd>
              Signed incidence {through["collarPlane"]["signedIncidence"]} · receiving attachment open
            </dd>
          </dl>
          <p>Prospective aperture · {@proposal["bearing"]}°</p>
          <p :if={fitment = @proposal["receivingFitment"]} id="ordinary-tube-fitment">
            Tube Head THROUGHBY Projectioning · Needle at {Jason.encode!(fitment["needle"]["point"])} · {fitment[
              "pan"
            ]["standing"]}
          </p>
          <p :if={@alignment["airplane"]}>
            COB RE-ZIPPERING · TURN {@alignment["airplane"]["turn"]} · {length(
              @alignment["airplane"]["cages"]
            )} letter cages
          </p>
          <p :if={get_in(@alignment, ["material", "standingExtent"])}>
            Acquired Table level · {@alignment["material"]["standingExtent"]["nativeLevel"]}
          </p>
        </details>
        <details id="closing-framing" data-witness={Jason.encode!(@framing_witness)}>
          <summary>Whole framing · qualified Storybook PRETEND</summary>
          <dl>
            <dt>Acquired ceiling</dt><dd>{Jason.encode!(@framing_witness["acquiredCeiling"])}</dd>
            <dt>Approaching floor</dt><dd>{Jason.encode!(@framing_witness["approachingFloor"])}</dd>
          </dl>
        </details>
        <details
          id="observationing-harbor"
          data-registration={Jason.encode!(@mouthing)}
          phx-mounted={JS.ignore_attributes(["open"])}
        >
          <summary>Observationing Harbor · Annex/Mouthing</summary>
          <p>Outlet FOR THE MOUTHING OF THIS ONE OBSERVATIONING HARBOR FOR CORRESPONDENCING</p>
          <button
            :if={@mouthing_candidate}
            id="harbor-appoint-material"
            type="button"
            phx-click="card-motor"
            phx-value-operation="appoint_harbor_mouthing"
            phx-value-material={@mouthing_candidate["material"]}
          >
            Point out this TURN {@mouthing_candidate["turn"]} material
          </button>
          <dl :if={@mouthing["appointment"]} id="mouthing-appointment">
            <dt>Appointed FOR CORRESPONDENCING</dt>
            <dd>TURN {@mouthing["appointment"]["turn"]} · {@mouthing["appointment"]["material"]}</dd>
            <dt>Acquired Needle Purchase</dt>
            <dd>
              {@mouthing["appointment"]["purchaseDegrees"]}° ·
              FROM {Jason.encode!(@mouthing["regardedNeedle"]["from"])} TOWARD {Jason.encode!(
                @mouthing["regardedNeedle"]["toward"]
              )}
            </dd>
          </dl>
          <.form :if={@tail_form} for={@tail_form} id="harbor-tail-form" phx-submit="harbor-tail">
            <.input type="hidden" field={@tail_form[:material]} />
            <.input
              type="number"
              field={@tail_form[:degrees]}
              label="Signed Tail twist (degrees)"
              min="-180"
              max="180"
              step="any"
              required
            />
            <button type="submit" id="harbor-tail-appoint">
              RE-PIN the interim interim Tail FOR Regarding
            </button>
          </.form>
          <p :if={@mouthing["tailPinning"]} id="harbor-tail-pinning">
            YT TOWARD YT FROM THERE · {@mouthing["tailPinning"]["degrees"]}°
            · {Jason.encode!(@mouthing["tailPinning"]["regardedDirection"])}
          </p>
          <p>
            RE-STEP FOR OUTING AMONG WITH stands beyond EIGHT and requires a separate Human election.
          </p>
        </details>
        <p :if={@framing_entry} id="ordinary-framing-entry" data-stage={@framing_entry["stage"]}>
          {@framing_entry["stage"]} · TURN {@framing_entry["revision"]["turn"]}
        </p>
        <p
          :if={@alignment["discreteFraming"]["acquired"]}
          id="ordinary-framing-acquired"
          data-turn={@alignment["discreteFraming"]["acquired"]["turn"]}
        >
          Acquired PRETEND ceiling · {Jason.encode!(@alignment["discreteFraming"]["approachingFloor"])} · approaching floor
        </p>
        <div class="diorama-actions">
          <button
            :if={@primary && @framing_available}
            id="ordinary-inspect-framing"
            type="button"
            phx-click="card-motor"
            phx-value-operation="inspect_whole_framing"
          >Inspect the whole PRETEND ceiling</button>
          <button
            :if={!@anchored}
            id="ordinary-understage"
            type="button"
            phx-click="diorama-reading"
            phx-value-office="understage"
            aria-expanded={to_string(@regarding)}
          >Understage RESOURCING</button>
          <button
            :if={!@anchored && @primary && !@seat["taken"]}
            id="ordinary-seat"
            type="button"
            phx-click="card-motor"
            phx-value-operation="take_seat"
          >Take the Seat</button>
          <button
            :if={@primary && @seat["taken"] && !@seat["puffed"]}
            id="ordinary-puff"
            type="button"
            phx-click="card-motor"
            phx-value-operation="puff_seat"
          >PUFF</button>
          <button
            :if={!@anchored && @primary && @ready}
            id="ordinary-re-step"
            type="button"
            phx-click="card-motor"
            phx-value-operation="surface_open"
            phx-value-token={FurnishingSurface.token(@state, @proposal)}
            phx-value-staging={SeventhStaging.id(SeventhStaging.current(@state))}
          >PRETEND RE-STEP from FOUR</button>
          <button
            :if={
              @primary && @ready && @framing_entry && @framing_entry["stage"] == "entry eligible" &&
                @proposal["apertureOffice"] == "new"
            }
            id="ordinary-framing-re-step"
            type="button"
            phx-click="card-motor"
            phx-value-operation="surface_open"
            phx-value-framing="whole"
            phx-value-token={FurnishingSurface.token(@state, @proposal)}
            phx-value-staging={SeventhStaging.id(SeventhStaging.current(@state))}
          >PRETEND RE-STEP into the whole frame</button>
        </div>
      </div>
    </section>
    """
  end

  attr :proposal, :map, required: true
  attr :state, :map, required: true
  attr :face, :string, required: true

  def reciprocal_ordinary(assigns) do
    current = TheatreStanding.current_turn(assigns.state)
    proposal = assigns.proposal

    assigns =
      assign(assigns,
        material: assigns.state["piece"],
        acquired: current,
        reading:
          Jason.encode!(%{
            face: assigns.face,
            turn: proposal["from"],
            revision: proposal["draftDigest"],
            bearing: proposal["bearing"],
            pocket: proposal["pocket"],
            prospect:
              Enum.map(proposal["plane"]["corners"], &CardRelationings.point(&1, assigns.face)),
            acquired:
              current && Map.take(current, ~w(index preceding plane horn reciprocalSuccession))
          })
      )

    ~H"""
    <section id="ordinary-reciprocal" data-reading={@reading} aria-label="Reciprocal Table Regarding">
      <p>View {@face} · acquired TURN {@proposal["from"]}</p>
      <p :if={@proposal["draftDigest"]}>Prospective WEDGING FOR TURN {@proposal["from"] + 1}</p>
      <p :if={@acquired && @material} id="flat-ninth-string" data-material={@material["id"]}>
        {@material["text"]}
      </p>
    </section>
    """
  end

  attr :proposal, :map, required: true
  attr :curve, :map, required: true
  attr :primary, :boolean, required: true
  attr :state, :map, required: true

  def ordinary_understage(assigns) do
    paths =
      Enum.map(assigns.proposal["wedgings"], fn section ->
        project(section["corners"] ++ [hd(section["corners"])])
      end)

    rule = TheatreMotor.stationary_rule(assigns.state)

    form =
      to_form(
        %{
          "count" => to_string((rule && rule["count"]) || 2),
          "predicate" => (rule && rule["if"]) || "seated",
          "branch" => (rule && rule["branch"]) || "single",
          "effect" => (rule && rule["then"]) || "return"
        },
        as: :station
      )

    assigns =
      assign(assigns,
        paths: paths,
        curve_path: project(assigns.curve.approaching),
        issued_path: project(assigns.curve.road.path),
        rule: rule,
        station_form: form,
        roll_form: to_form(%{"station" => to_string(assigns.curve.station)})
      )

    ~H"""
    <section
      id="ordinary-understage-reading"
      class="diorama-reading"
      data-draft-digest={@proposal["draftDigest"]}
      data-turn={@proposal["from"]}
      data-table={Jason.encode!(@proposal["workingTable"])}
      data-plane={Jason.encode!(@proposal["plane"])}
      data-pinning={Jason.encode!(@proposal["pinning"])}
      data-footing={Jason.encode!(@proposal["footing"])}
      data-tail={Jason.encode!(@proposal["tail"])}
      data-curvature={Jason.encode!(@curve)}
    >
      <header>
        <h2>Understage Projectioning Composementing Resourcing Room</h2>
        <button
          id="ordinary-understage-return"
          type="button"
          phx-click="diorama-reading"
          phx-value-office="close"
        >Return to the Table</button>
      </header>
      <svg
        viewBox="0 0 600 600"
        aria-label="Prospective WEDGING from the retained HERE to the receiving plane"
        role="img"
      >
        <polyline :for={path <- @paths} points={path} />
        <polyline id="ordinary-locked-path" points={@curve_path} stroke="#e1bf71" fill="none" />
        <polyline id="ordinary-road-issued" points={@issued_path} stroke="#79d9b4" fill="none" />
      </svg>
      <fieldset>
        <legend>Curvature reference</legend>
        <button
          :for={{key, label} <- [{"from", "FROM-LOCKED"}, {"toward", "TOWARD-LOCKED"}]}
          id={"ordinary-curve-lock-" <> key}
          type="button"
          phx-click="responsive-control"
          phx-value-operation="curvature-lock"
          phx-value-reference={key}
          aria-pressed={to_string(@curve.lock == key)}
        >{label}</button>
        <output id="ordinary-curve-held">
          {Jason.encode!(@curve.held)} · {Float.round(@curve.degrees, 3)}°
        </output>
      </fieldset>
      <.form
        id="ordinary-road-re-rolling"
        for={@roll_form}
        phx-change="responsive-control"
        data-road={Jason.encode!(@curve.road)}
      >
        <input type="hidden" name="operation" value="bar-regarding" />
        <.input
          field={@roll_form[:station]}
          id="ordinary-road-station"
          type="range"
          min={-TransverseRegarding.limit()}
          max={TransverseRegarding.limit()}
          step="1"
          label="Road RE-ROLLING along the Transverse Bar"
        />
        <output>
          {Float.round(@curve.road.unscrolled, 3)} unscrolled · {Float.round(@curve.road.re_rolled, 3)} RE-ROLLED
        </output>
      </.form>
      <div :if={@primary && @proposal["draftDigest"]} class="diorama-actions">
        <a href="#ordinary-string">Refashion the String</a>
        <button
          id="ordinary-release-draft"
          type="button"
          phx-click="card-motor"
          phx-value-operation="ordinary_release"
          phx-value-digest={@proposal["draftDigest"]}
          phx-value-turn={@proposal["from"]}
        >Relinquish STAGING</button>
      </div>
      <div
        :if={@state["ordinary_aboard"]}
        id="ordinary-station-projectioning-cross"
        data-station="projectioning-cross"
      >
        <.form
          :if={@primary && @proposal["draftDigest"]}
          for={@station_form}
          id="ordinary-station-appointment"
          phx-submit="ordinary-station"
        >
          <input type="hidden" name="station[revision]" value={@proposal["draftDigest"]} />
          <.input
            field={@station_form[:count]}
            type="select"
            label="Lanterning Bugs"
            options={[{"ONE", "1"}, {"TWO", "2"}, {"THREE", "3"}]}
          />
          <.input
            field={@station_form[:predicate]}
            type="select"
            label="IF"
            options={[
              {"Seat prepared and material present", "seated"},
              {"Receiving purchase taken", "purchase"}
            ]}
          />
          <.input
            field={@station_form[:branch]}
            type="select"
            label="Relationing"
            options={[
              {"Single predicate", "single"},
              {"Finite presence", "presence"},
              {"Presence AND predicate", "and"},
              {"Presence OR predicate", "or"},
              {"Predicate THROUGHBY presence", "through"}
            ]}
          />
          <.input
            field={@station_form[:effect]}
            type="select"
            label="THEN"
            options={[{"Return", "return"}, {"UN-BUTTONING of STAGING", "unbutton"}]}
          />
          <button type="submit">Appoint at the Cross</button>
        </.form>
        <output :if={@rule} id="ordinary-station-result" data-rule={Jason.encode!(@rule)}>
          Projectioning Cross · {@rule["status"]} · {@rule["result"] || @rule["throughby"]}
        </output>
        <button
          :if={@primary && @rule && @rule["result"] == "unbutton"}
          id="ordinary-unbutton"
          type="button"
          phx-click="card-motor"
          phx-value-operation="ordinary_unbutton"
          phx-value-digest={@proposal["draftDigest"]}
          phx-value-turn={@proposal["from"]}
        >UN-BUTTON the appointed STAGING</button>
      </div>
      <p>
        Retained HERE · Pocketing {String.slice(@proposal["pocket"], -2, 2)} · {length(@paths)} WEDGING sections
      </p>
    </section>
    """
  end

  attr :proposal, :map, required: true
  attr :state, :map, required: true

  attr :anchored, :boolean, default: false

  def ordinary_input(assigns) do
    text = FurnishingSurface.read(assigns.state)["text"]

    assigns =
      assign(assigns,
        form: to_form(%{"text" => text}, as: :inscription),
        seat_taken:
          PublicSituationMachineTurnZero.Architecture.SeatEqualization.read(assigns.state)[
            "taken"
          ],
        ready: FurnishingSurface.ordinary_ready?(assigns.state, assigns.proposal),
        registered:
          if(get_in(assigns.state, ["piece", "ordinaryTable"]), do: assigns.state["piece"])
      )

    ~H"""
    <.form
      id="ordinary-fashioning"
      data-writing-reference={Jason.encode!(@proposal["writing"])}
      class="ordinary-fashioning"
      for={@form}
      phx-change="ordinary-text"
      phx-submit="ordinary-text"
    >
      <input type="hidden" name="turn" value={@proposal["from"]} />
      <.input
        field={@form[:text]}
        id="ordinary-string"
        type="textarea"
        label="IN-Stringing-Menting"
        rows="3"
        maxlength="4096"
        phx-debounce="150"
        autocomplete="off"
      />
    </.form>
    <section
      :if={@state["ordinary_aboard"]}
      id="ordinary-mobile-furnishing"
      phx-hook="OrdinaryFurnishing"
      phx-update="ignore"
      aria-label="Projectioning Cross and optional Camera"
    >
      <button
        id="ordinary-swipe-cross"
        type="button"
        phx-click="card-motor"
        phx-value-operation="ordinary_square"
        phx-value-index="3"
        data-station="projectioning-cross"
        aria-describedby="ordinary-swipe-instruction"
      >Projectioning Cross · FOUR</button>
      <p id="ordinary-swipe-instruction">Elect FOUR, then swipe up here to RE-STEP.</p>
      <details id="ordinary-camera-controls">
        <summary>Appoint a Camera image</summary>
        <label for="ordinary-book-camera">Regard a book through this device’s Camera</label>
        <input id="ordinary-book-camera" type="file" accept="image/*" capture="environment" />
        <img id="ordinary-book-preview" alt="Locally selected book" hidden />
        <button type="button" id="ordinary-book-appoint" hidden>Appoint this image alongside the String</button>
        <button type="button" id="ordinary-book-release" hidden>Relinquish Camera preview</button>
      </details>
    </section>
    <output
      :if={@proposal["image"]}
      id="ordinary-image-standing"
      data-image={Jason.encode!(@proposal["image"])}
    >Local Camera image appointed to this String.</output>
    <div :if={@anchored} class="central-furnishing-actions">
      <button
        :if={!@seat_taken}
        id="ordinary-seat"
        type="button"
        phx-click="card-motor"
        phx-value-operation="take_seat"
      >Take the Seat</button>
      <button
        id="ordinary-understage"
        type="button"
        phx-click="diorama-reading"
        phx-value-office="understage"
      >UNDERSTAGE</button>
      <button
        :if={@ready}
        id="ordinary-re-step"
        type="button"
        phx-click="card-motor"
        phx-value-operation="surface_open"
        phx-value-token={FurnishingSurface.token(@state, @proposal)}
        phx-value-staging={SeventhStaging.id(SeventhStaging.current(@state))}
      >PRETEND RE-STEP</button>
    </div>
    <output
      :if={@registered}
      id="ordinary-registered"
      data-material={@registered["id"]}
      data-digest={FurnishingSurface.digest(@registered["text"])}
      data-turn={@registered["furnishing"]["turn"]}
      data-table={Jason.encode!(@registered["ordinaryTable"])}
      data-plane={Jason.encode!(@registered["ordinaryPlane"])}
      data-image={Jason.encode!(@registered["appointedImage"])}
    >
      Exact String retained at TURN {@registered["furnishing"]["turn"]}.
    </output>
    """
  end

  attr :reference, :map, required: true

  def apron(assigns) do
    ref = assigns.reference
    apron = ref.apron ++ [hd(ref.apron)]
    mouth = ref.cylinder["points"] ++ [hd(ref.cylinder["points"])]
    paths = [apron, mouth, [ref.ground, ref.cylinder["threshold"]]]
    viewing = ResponsiveApproach.initial()
    flat = Enum.map(paths, &ResponsiveApproach.project(&1, viewing))

    points = Enum.flat_map(flat, fn path -> Enum.map(path, &List.to_tuple/1) end)
    {left, top, width, height} = bounds(points)

    assigns =
      assign(assigns,
        paths: Enum.map(flat, &CivicInstrument.points/1),
        viewbox: "#{left - 6} #{top - 6} #{width + 12} #{height + 12}",
        aspect: "#{width + 12} / #{height + 12}"
      )

    ~H"""
    <svg
      id="shellhouse-apron-geometry"
      viewBox={@viewbox}
      style={"--apron-proportion: #{@aspect}"}
      role="img"
      aria-label="Stage Apron FROM the ROUNDABOUT Gallery toward the Groundward cylinder"
      data-apron={Jason.encode!(@reference.apron)}
      data-cylinder={Jason.encode!(@reference.cylinder["threshold"])}
      data-ground={Jason.encode!(@reference.ground)}
    >
      <polyline class="shellhouse-apron-fold" points={Enum.at(@paths, 0)} />
      <polyline class="shellhouse-cylinder-mouth" points={Enum.at(@paths, 1)} />
      <polyline class="shellhouse-groundward-line" points={Enum.at(@paths, 2)} />
    </svg>
    """
  end

  attr :reference, :map, required: true
  attr :from, :list, required: true
  attr :face, :string, required: true
  attr :office, :string, default: nil

  def connection(assigns) do
    target = CardRelationings.point(assigns.reference.stand, assigns.face)
    [a, b] = assigns.reference.bar
    across = Enum.zip_with(a, b, &((&1 + &2) / 2))

    projected =
      Enum.map(
        [assigns.from, CardRelationings.point(across, assigns.face), target],
        &screen(&1, assigns.face)
      )

    assigns =
      assign(assigns,
        target: target,
        points: Enum.map_join(projected, " ", fn {x, y} -> "#{x},#{y}" end)
      )

    ~H"""
    <polyline
      :if={@office}
      id="shellhouse-regarding-connection"
      class="shellhouse-regarding-connection"
      data-sign={@office}
      data-from={Jason.encode!(@from)}
      data-stand={Jason.encode!(@target)}
      data-via={Jason.encode!(@reference.bar)}
      points={@points}
    />
    """
  end

  defp screen(point, face), do: TheatreStanding.screen(point, face)

  defp project(path),
    do: CivicInstrument.points(ResponsiveApproach.project(path, ResponsiveApproach.initial()))

  defp bounds(points) do
    {left, right} = points |> Enum.map(&elem(&1, 0)) |> Enum.min_max()
    {top, bottom} = points |> Enum.map(&elem(&1, 1)) |> Enum.min_max()
    {left, top, right - left, bottom - top}
  end
end
