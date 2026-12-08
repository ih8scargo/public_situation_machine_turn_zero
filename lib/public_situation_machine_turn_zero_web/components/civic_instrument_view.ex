defmodule PublicSituationMachineTurnZeroWeb.CivicInstrumentView do
  use PublicSituationMachineTurnZeroWeb, :html

  alias PublicSituationMachineTurnZero.Architecture.CivicInstrument, as: Civic

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    ConstitutionalAlignment,
    Computatorium,
    FurnishingSurface,
    HornTunneling,
    InstrumentedSurfacing,
    OriginatingStanding,
    ResponsiveApproach,
    SeatEqualization,
    SeventhStaging,
    StandingLandinging,
    TheatreStanding,
    TransverseRegarding,
    VolumetricStanding
  }

  alias PublicSituationMachineTurnZeroWeb.{
    CardMotorView,
    ConjointDioramaView,
    DioramaCourseView,
    GroundwardReturnView,
    FurnishingSurfaceView,
    ReciprocalRegistrationView,
    ShellhouseView,
    StandingLandingingView,
    TheatreStandingView
  }

  alias PublicSituationMachineTurnZeroWeb.ResponsiveApproachView, as: Responsive
  alias PublicSituationMachineTurnZeroWeb.TraversalingPurchaseView

  @copyright Path.expand("../../../priv/grounding/twenty-sixth/at-rest-copyright.txt", __DIR__)
  @external_resource @copyright
  @copyright_paragraphs @copyright |> File.read!() |> String.trim() |> String.split("\n\n")

  attr :fifth_regarding, :map, default: nil
  attr :sixth_mode, :boolean, default: false
  attr :sounding_mode, :boolean, default: false
  attr :sensory_state, :map, default: nil
  attr :seventh_mode, :boolean, default: false
  attr :cage_summary, :map, default: nil
  attr :cage_addresses, :list, default: []
  attr :cage_cell, :map, default: nil
  attr :finite_probe, :any, default: nil
  attr :steering_account, :any, default: nil
  attr :cards, :map, default: nil
  attr :diorama, :boolean, default: false
  attr :cob_ready, :boolean, default: false
  attr :reading, :string, default: nil
  attr :cabinet, :map, default: nil
  attr :turn_index, :integer, default: nil
  attr :card_side, :string, default: "A"
  attr :theatre_face, :string, default: nil
  attr :shellhouse_square, :integer, default: 0
  attr :common_onward, :boolean, default: false
  attr :frozen_regarding, :string, default: nil
  attr :here_open, :boolean, default: false
  attr :retained_regarding, :map, default: nil
  attr :card_objection, :any, default: nil
  attr :responsive, :map, default: nil
  attr :reciprocal_registration, :map, default: nil
  attr :profile_name, :string, default: nil
  attr :profile_error, :string, default: nil
  attr :owner, :string
  attr :build, :string
  attr :filing, :map
  attr :folder, :map
  attr :inspection, :boolean
  attr :card, :boolean
  attr :regarding, :map

  attr :originating_mode, :boolean, default: false
  attr :originating_reading, :map, default: nil
  attr :ordinary_context, :map, default: nil
  attr :ordinary_reference_full, :boolean, default: false
  attr :resource_folder, :map, default: nil
  attr :resource_objection, :string, default: nil
  attr :coming_aboard, :map, default: nil

  def appliance(assigns) do
    source = Civic.source()
    custody = :crypto.hash(:sha256, assigns.owner) |> Base.url_encode64(padding: false)

    face = assigns.theatre_face || assigns.card_side

    theatre =
      if assigns.reading == "theatre" && assigns.cards["developed_pretend"] == true,
        do: TheatreStanding.read(assigns.cards, face)

    course = %{
      state: assigns.cards,
      responsive: assigns.responsive,
      side: assigns.card_side,
      folder: assigns.folder,
      filing: assigns.filing,
      reading: assigns.reading,
      cabinet: assigns.cabinet,
      turn_index: assigns.turn_index,
      objection: assigns.card_objection
    }

    turn = if assigns.diorama && assigns.cards, do: TheatreStanding.current_turn(assigns.cards)
    early_square = assigns.shellhouse_square
    ordinary = assigns.diorama && FurnishingSurface.ordinary?(assigns.cards)

    working =
      ordinary &&
        assigns.responsive.locality == FurnishingSurface.ordinary_table(assigns.cards)["door"]

    surface =
      cond do
        assigns.ordinary_context ->
          assigns.ordinary_context.proposal

        ordinary ->
          bearing =
            if assigns.card_side == "A" && !assigns.seventh_mode, do: assigns.responsive.yaw

          FurnishingSurface.ordinary_proposal(assigns.cards, bearing)

        true ->
          nil
      end

    selected =
      if ordinary && assigns.folder &&
           (assigns.card_side == "A" || assigns.cards["ordinary_aboard"]),
         do: FurnishingSurface.read(assigns.cards)["square"],
         else: get_in(assigns.cards, ["augmentation", "panel"]) || early_square

    appointed_posture = ordinary || (assigns.diorama && is_nil(assigns.folder))
    posture = if assigns.diorama, do: FurnishingSurface.standing_posture(assigns.cards)

    posture =
      if appointed_posture, do: FurnishingSurface.appointed_posture(posture), else: posture

    alignment =
      if assigns.diorama && assigns.folder, do: ConstitutionalAlignment.read(assigns.cards, face)

    seated = assigns.cards && SeatEqualization.read(assigns.cards)["taken"]

    human_standing =
      cond do
        seated -> "RESTFULLYINGINGLYMENT"
        assigns.folder -> "FROM WITHIN"
        true -> "BEFORE ENTRANCE"
      end

    shellhouse = if assigns.diorama, do: ShellhouseView.reference()

    transverse =
      if ordinary && seated do
        TransverseRegarding.read(shellhouse, assigns.responsive, surface, face)
      end

    introductory = assigns.coming_aboard && assigns.coming_aboard.phase != "confirmed"

    central =
      ordinary && assigns.reading not in ["cards", "purchase", "theatre", "track", "door"] &&
        (introductory || (is_nil(assigns.folder) && !assigns.cob_ready) ||
           (assigns.cards["ordinary_aboard"] &&
              (assigns.responsive.locality == "ROOMING/01" ||
                 (assigns.card_side == "B" && is_nil(assigns.responsive.locality)))))

    originating_stage =
      if assigns.originating_mode && central && !introductory && assigns.card_side == "A" &&
           FurnishingSurface.ordinary_ready?(assigns.cards, surface) do
        %{
          token: FurnishingSurface.token(assigns.cards, surface),
          staging: SeventhStaging.id(SeventhStaging.current(assigns.cards))
        }
      end

    originating_rooming =
      if assigns.originating_mode && central && !introductory && assigns.card_side == "A",
        do: OriginatingStanding.rooming_token(assigns.cards, assigns.responsive)

    assigns =
      assign(assigns,
        originating_stage: originating_stage,
        originating_rooming: originating_rooming
      )

    center_approach =
      if central && assigns.card_side == "B" && assigns.folder do
        native = ResponsiveApproach.restore(get_in(assigns.cards, ["native", "A"]))

        %{
          native
          | yaw: surface["bearing"] + assigns.responsive.yaw,
            distance: assigns.responsive.distance,
            bar_scan: assigns.responsive.bar_scan
        }
      else
        assigns.responsive
      end

    center_approach =
      if assigns.coming_aboard,
        do: Map.put(center_approach, :inaugural_course, assigns.coming_aboard),
        else: center_approach

    center_approach =
      if central && assigns.fifth_regarding,
        do: Map.put(center_approach, :fifth_regarding, assigns.fifth_regarding),
        else: center_approach

    center_approach =
      if central && assigns.sixth_mode,
        do: Map.put(center_approach, :finite_closure, true),
        else: center_approach

    center_approach =
      if central && assigns.seventh_mode,
        do: Map.put(center_approach, :seventh_reference, true),
        else: center_approach

    middle_face = if central && assigns.common_onward, do: "B", else: face

    assigns =
      assign(assigns,
        central: central,
        introductory: introductory,
        middle_face: middle_face,
        middle:
          if central do
            if assigns.ordinary_context do
              assigns.ordinary_context.view.middle
            else
              StandingLandinging.read(
                assigns.cards,
                center_approach,
                surface,
                middle_face,
                assigns.frozen_regarding
              )
            end
          end,
        custody: custody,
        copyright_inscription: @copyright_paragraphs,
        groundward_return: if(assigns.diorama, do: GroundwardReturnView.reference()),
        shellhouse: shellhouse,
        consoling:
          if(shellhouse, do: Enum.find(Computatorium.joining_lines(), &(&1.id == "consoling"))),
        transverse: transverse,
        seventh_token:
          if(working && seated && assigns.card_side == "A",
            do: SeventhStaging.token(assigns.cards, assigns.responsive)
          ),
        seventh_staging: if(ordinary, do: SeventhStaging.current(assigns.cards)),
        seventh_acquired: if(ordinary, do: SeventhStaging.acquired(assigns.cards)),
        horn_tunneling: if(ordinary, do: HornTunneling.read(assigns.cards, face)),
        instrumented:
          if(assigns.diorama && assigns.responsive,
            do:
              InstrumentedSurfacing.read(
                shellhouse,
                transverse || TransverseRegarding.read(shellhouse, assigns.responsive, nil, face),
                assigns.cards,
                assigns.responsive,
                face
              )
          ),
        course: course,
        course_ready:
          !introductory && assigns.diorama && assigns.folder && assigns.cards &&
            assigns.responsive,
        turn: (turn && turn["index"]) || 0,
        signed_waistband:
          (turn && turn["index"] >= 9 && assigns.cards["developed_pretend"] == true &&
             assigns.card_side == "A" && face == "A") || false,
        waistband_square: selected,
        waistband_posture: posture || "CLASPING",
        appointed_posture: appointed_posture,
        human_standing: human_standing,
        inaugural: assigns.diorama && is_nil(assigns.folder),
        developable:
          !introductory && assigns.diorama && is_nil(assigns.folder) && assigns.card_side == "A" &&
            PublicSituationMachineTurnZero.Grounding.DevelopedCourse.enabled?(),
        ordinary: ordinary,
        working: working,
        ordinary_surface: surface,
        alignment: alignment,
        aperture_standing:
          if assigns.diorama && assigns.folder do
            datum =
              get_in(assigns.cards, ["native", "A", "seated_plane"]) ||
                assigns.responsive.seated_plane

            ConstitutionalAlignment.aperture_standing(
              %{assigns.responsive | seated_plane: datum},
              alignment,
              face
            )
          end,
        ordinary_primary: working && assigns.card_side == "A" && is_map(assigns.folder),
        stand_from:
          if(theatre,
            do: theatre.cob,
            else:
              CardRelationings.point(
                ResponsiveApproach.cob_base(
                  assigns.responsive || ResponsiveApproach.initial(),
                  true
                ),
                face
              )
          ),
        face: face,
        theatre: theatre,
        course_track:
          if(assigns.diorama && assigns.folder && assigns.responsive.locality == "ROOMING/01",
            do: CardMotor.groundward_track(assigns.cards, assigns.folder)
          ),
        visible_regarding:
          if(assigns.inspection, do: assigns.regarding, else: Civic.regard("reference")),
        source: source,
        identity: source["registration"],
        registered: assigns.filing && assigns.filing["revision"] == source["filing"]
      )

    ~H"""
    <main
      :if={@registered}
      id="civic-instrument"
      class={[
        "toy-box-opening civic-instrument",
        @diorama && "diorama-course ordinary-aperture-course",
        @central && "central-course"
      ]}
      data-course={@diorama && "diorama"}
      data-cob-ready={@diorama && to_string(@cob_ready)}
      data-build={@build}
      data-medium={@identity["id"]}
      data-holding={@folder && @folder["id"]}
      data-standing={if @folder, do: "ready", else: "arrival"}
      data-readying={@diorama && "READYINGMENTING"}
      data-occasion={if @inaugural, do: "at-rest"}
      data-inaugural-phase={@coming_aboard && @coming_aboard.phase}
      data-inaugural-receipt={
        if @coming_aboard && @coming_aboard.phase == "confirmed",
          do: Jason.encode!(@coming_aboard.prospect)
      }
      data-material-turn={if @diorama, do: @turn}
      data-human-standing={@diorama && @human_standing}
      data-election={@visible_regarding.election}
    >
      <header>
        <h1>
          {cond do
            @diorama -> "YOUR VERY OWN SITUATIONING DOLLHOUSE THEATRE FROM HERE."
            @cards -> "YOUR VERY OWN COMPUTATORIUM FROM HERE."
            true -> "YOUR VERY OWN SITUATIONING DOLLHOUSE THEATRE FROM HERE"
          end}
        </h1>
        <p
          :if={@diorama}
          id="shellhouse-opening-standing"
          data-preparation="DE-FERING DE-FENCINGING"
          data-first-turn="constitutional preparation"
          data-receiving="half-step"
          data-determination="whole TURN"
        >
          <span :if={@inaugural}>AT REST · RE-CLASPING · </span>{@human_standing}
        </p>
      </header>
      <div class={["toy-box-apparatus", @diorama && "shellhouse"]}>
        <section id="situationing-staging" aria-label="Situationing Staging">
          <div id="civic-presentation">
            <div
              id="civic-aperture"
              phx-hook="CivicGesture"
              data-diorama={@diorama && "true"}
              data-inaugural-phase={@introductory && @coming_aboard.phase}
              data-inaugural-token={@coming_aboard && @coming_aboard.token}
              data-originating-course={@originating_mode && "true"}
              data-swirl-origin={
                @originating_mode && Jason.encode!(StandingLandinging.aperture_origin())
              }
              data-door-election={@coming_aboard && get_in(@coming_aboard, [:election, :token])}
              data-elected-door={@coming_aboard && get_in(@coming_aboard, [:election, :door])}
              data-rooming-revision={@coming_aboard && @coming_aboard[:rooming_token]}
              data-originating-stage={@originating_stage && @originating_stage.staging}
              data-originating-stage-token={@originating_stage && @originating_stage.token}
              data-originating-rooming={@originating_rooming}
              data-central={@central && "true"}
              data-grand-opening={@inaugural && @card_side == "A" && "true"}
              data-shellhouse-grab={@diorama && is_nil(@responsive.locality) && "true"}
              data-responsive={
                @responsive && @folder &&
                  if(@diorama,
                    do: @reading not in ["cards", "purchase", "theatre"],
                    else: !(@cards && @cards["engaged"]) || @cards["ordinal"] == 9
                  ) && "true"
              }
              data-card-active={
                @cards && @cards["engaged"] && (!@diorama || @reading == "cards") && "true"
              }
              data-custody={@custody}
              data-seat-taken={to_string(@cards != nil && SeatEqualization.read(@cards)["taken"])}
              data-holding={@folder && @folder["id"]}
              data-election={@regarding.election}
              data-inspection={to_string(@inspection)}
            >
              <svg
                id="civic-glass"
                viewBox="0 0 600 600"
                tabindex="0"
                role="button"
                phx-keydown={if(!@theatre && !@introductory, do: "civic-puff")}
                phx-key="Enter"
                aria-label={
                  if(@diorama && !@cob_ready && !@folder,
                    do: "Touch the COB",
                    else: "Glass · PUFFING"
                  )
                }
              >
                <rect
                  :if={!@central}
                  class="toy-box-frame"
                  x="1"
                  y="1"
                  width="598"
                  height="598"
                  rx="9"
                />
                <circle :if={!@central} class="toy-box-outer" cx="300" cy="300" r="284" />
                <StandingLandingingView.geometry
                  :if={@central}
                  model={@middle}
                  compact={@ordinary_context != nil && !@ordinary_reference_full}
                  transverse_operable={@ordinary_primary}
                  face={@middle_face}
                  common_onward={@common_onward}
                  frozen_regarding={@frozen_regarding}
                  prospect={@ordinary_surface["opticalPurchase"]}
                  occasion={FurnishingSurface.ordinary_occasion(@cards)}
                  at_rest={@inaugural}
                  coming_aboard={@coming_aboard}
                  selected={@waistband_square}
                  turn={@turn}
                  text={FurnishingSurface.read(@cards)["text"]}
                  posture={@waistband_posture}
                />
                <g
                  :if={!@central && !@folder && (@diorama || !(@cards && @cards["engaged"]))}
                  class="civic-bobbining"
                  id="civic-rest"
                  aria-label="THE PUBLIC SITUATION MACHINE"
                >
                  <CardMotorView.inscription
                    :if={@cards}
                    caption={
                      if(@diorama,
                        do: "THE PUBLIC SITUATION MACHINE",
                        else: "THE PUBLIC-SITUATION-MACHINE-"
                      )
                    }
                  />
                  <polyline
                    :for={points <- Civic.inscription()}
                    :if={!@cards}
                    class="arrival-letter"
                    points={Civic.points(points)}
                  />
                  <g id="civic-rest-cob" class={[@cob_ready && "diorama-cob-ready"]}>
                    <polyline
                      :for={points <- Civic.plot(@identity["cob"]["paths"], :cob)}
                      class="arrival-meridian"
                      points={Civic.points(points)}
                    />
                  </g>
                </g>
                <CardMotorView.geometry
                  :if={@cards && @cards["engaged"] && (!@diorama || @reading == "cards")}
                  state={@cards}
                  side={@card_side}
                />
                <TraversalingPurchaseView.geometry
                  :if={
                    @diorama &&
                      (@reading == "purchase" ||
                         (is_nil(@reading) && @responsive.table_tilt > 0))
                  }
                  state={@cards}
                  side={@card_side}
                />
                <TheatreStandingView.stage :if={@theatre} model={@theatre} />
                <Responsive.stage
                  :if={
                    !@central && @folder && @responsive &&
                      if @diorama,
                        do: @reading not in ["cards", "purchase", "theatre"],
                        else: !(@cards && @cards["engaged"]) || @cards["ordinal"] == 9
                  }
                  state={@responsive}
                  identity={@identity}
                  specimen={@source["specimen"]}
                  diorama={@diorama}
                  side={@card_side}
                  groundward={@reading in ["track", "door"]}
                  track={@reading == "track" && is_map(@course_track)}
                  cob_receiving={
                    @diorama && !@reading && @card_side == "A" &&
                      @responsive.locality == "ROOMING/01"
                  }
                />
                <g :if={@folder && !@responsive} id="civic-theatre">
                  <g id="civic-cross" data-world={Jason.encode!(@source["cross"]["point"])}>
                    <polyline
                      :for={points <- Civic.cross_paths()}
                      class="toy-box-cross"
                      points={Civic.points(points)}
                    />
                  </g>
                  <g :for={section <- @source["wedgings"]} data-wedging={section["id"]}>
                    <polyline
                      :for={points <- Civic.plot([section["floor"], section["opening"]], :theatre)}
                      points={Civic.points(points)}
                      class="civic-wedging"
                    />
                  </g>
                </g>
                <g
                  :if={@inspection}
                  id="civic-projection"
                  data-specimen={@source["specimen"]["id"]}
                  data-source={@source["specimen"]["source"]["revision"]}
                  data-locality={Jason.encode!(@source["specimen"]["plane"]["center"])}
                  data-term={@source["specimen"]["term"]}
                  data-turn={@source["specimen"]["turn"]}
                  data-ancestry={Enum.join(@source["specimen"]["ancestry"], " → ")}
                  data-distance={@regarding.distance}
                  data-span={@regarding.optical_span}
                >
                  <polyline
                    :for={points <- @regarding.paths}
                    points={Civic.points(points)}
                    class="arrival-stringing"
                  />
                </g>
                <g
                  :if={@card}
                  id="civic-card-geometry"
                  data-station={@source["card"]["address"]}
                  data-locality={Jason.encode!(@source["card"]["datum"])}
                >
                  <rect x="34" y="45" width="114" height="91" rx="4" class="civic-card-frame" />
                  <text x="43" y="127" class="civic-card-label">PUFFING · TUBE</text>
                  <polyline
                    :for={points <- Civic.plot(@source["card"]["paths"], :card)}
                    points={Civic.points(points)}
                    class="arrival-letter"
                  />
                </g>
                <GroundwardReturnView.landing
                  :if={@groundward_return && !@central}
                  reference={@groundward_return}
                  recovered={is_binary(@profile_name) && not is_nil(@folder)}
                />
                <ShellhouseView.ordinary_projection
                  :if={@working && !@central}
                  proposal={@ordinary_surface}
                  state={@cards}
                  responsive={@responsive}
                />
                <ShellhouseView.here_tab
                  :if={@inaugural}
                  open={@here_open}
                  points={
                    if(@central, do: if(@here_open, do: @middle.opened_here, else: @middle.here))
                  }
                />
                <ShellhouseView.connection
                  :if={@shellhouse && !@central}
                  reference={@shellhouse}
                  face={@face}
                  from={@stand_from}
                  office={@reading}
                />
                <rect
                  :if={@originating_mode && @coming_aboard && @coming_aboard[:rooming_token]}
                  id="inaugural-upper-rooming"
                  x="0"
                  y="0"
                  width="600"
                  height="108"
                  fill="transparent"
                  data-inaugural-target="upper-rooming"
                />
                <rect
                  :if={@originating_rooming}
                  id="originating-upper-rooming"
                  x="0"
                  y="0"
                  width="600"
                  height="108"
                  fill="transparent"
                  data-originating-rooming-close
                />
              </svg>
              <button
                :if={!@diorama}
                id="civic-reservation"
                type="button"
                phx-click="civic-card"
                aria-expanded={to_string(@card)}
                aria-controls="civic-card"
                aria-label="RAIL LINE Reservationing"
              >
                <span aria-hidden="true">◈</span>
              </button>
            </div>
            <section
              :if={@central && @folder && !@introductory}
              id="constitutional-flat"
              class="ordinary-here-station"
              data-face={@middle_face}
              data-from={Jason.encode!(@middle.evidence.here)}
              data-central={Jason.encode!(@middle.evidence.central)}
              data-pocket={@middle.evidence.pocket}
              aria-label={
                if(@middle_face == "A",
                  do: "Flat HERE Square",
                  else: "Reciprocal OUT-Reading-Menting"
                )
              }
            >
              <header>
                <p class="constitutional-kicker">
                  {if @middle_face == "A", do: "VIEW A · FROM HERE", else: "VIEW B · FROM THERE"}
                </p>
                <h2>
                  {cond do
                    @frozen_regarding -> "Frozen Regarding"
                    @middle_face == "A" -> "HERE Square"
                    true -> "OUT-Reading-Menting"
                  end}
                </h2>
                <p>
                  ROOMING ONE · POCKETING {if @middle.pocket_ordinal == 1, do: "ONE", else: "TWO"}
                </p>
              </header>
              <ShellhouseView.ordinary_input
                :if={@ordinary_primary && !@common_onward && is_nil(@frozen_regarding)}
                proposal={@ordinary_surface}
                state={@cards}
                anchored={true}
              />
              <ShellhouseView.reciprocal_ordinary
                :if={@cards["ordinary_aboard"]}
                proposal={@ordinary_surface}
                state={@cards}
                face={@middle_face}
              />
            </section>
            <section
              :if={@central && @folder && !@introductory}
              id="constitutional-regarding-controls"
              class="ordinary-regarding-station"
              aria-label="Regarding around the held center"
            >
              <StandingLandingingView.alignment
                :if={@cards["ordinary_aboard"] && is_nil(@reading)}
                model={@middle}
                proposal={@ordinary_surface}
                cards={@cards}
                common_onward={@common_onward}
                frozen_regarding={@frozen_regarding}
                primary={@ordinary_primary && !@common_onward && is_nil(@frozen_regarding)}
                objection={@card_objection}
              />
              <nav class="center-regarding-controls" aria-label="Change Regarding">
                <button
                  :for={
                    {name, label} <- [
                      {"regard-toward-xt", "TOWARD XT"},
                      {"regard-toward-yt", "TOWARD YT"},
                      {"near", "Approach"},
                      {"away", "Withdraw"}
                    ]
                  }
                  type="button"
                  id={"center-regard-" <> name}
                  phx-click="responsive-control"
                  phx-value-operation={name}
                >{label}</button>
                <button
                  :if={@card_side == "A"}
                  type="button"
                  id="center-regard-gallery"
                  phx-click="responsive-control"
                  phx-value-operation="return"
                >ROUNDABOUT Gallery</button>
              </nav>
              <p id="central-bearing" data-bearing={@middle.evidence.bearing}>
                Guide 0° · Regarding {Float.round(@middle.evidence.bearing / 1, 2)}°
              </p>
            </section>
          </div>
          <PublicSituationMachineTurnZeroWeb.UpstandingView.controls
            :if={@middle && @middle.upstanding}
            reading={@middle.upstanding}
          />
          <PublicSituationMachineTurnZeroWeb.UpstandingView.steering
            :if={@fifth_regarding && @folder && @middle}
            account={@steering_account}
            contemporary={@originating_mode}
          />
          <PublicSituationMachineTurnZeroWeb.SeventhReferenceView.account
            :if={@middle && @middle.seventh_reference}
            reading={@middle.seventh_reference}
            compact={@ordinary_context != nil && !@ordinary_reference_full}
            expandable={@ordinary_context != nil}
            census={@cage_summary}
            addresses={@cage_addresses}
            cell={@cage_cell}
            operable={@ordinary_primary && SeatEqualization.read(@cards)["taken"]}
          />
          <PublicSituationMachineTurnZeroWeb.SoundingView.account
            :if={@sounding_mode && @middle && @middle.seventh_reference}
            reading={
              if @ordinary_context do
                @ordinary_context.sensory
              else
                PublicSituationMachineTurnZero.Architecture.SensoryRegarding.read(
                  @cards,
                  @middle.seventh_reference,
                  @middle.upstanding,
                  @cage_summary,
                  @cage_cell,
                  @sensory_state
                )
              end
            }
            operable={@ordinary_primary && !@common_onward && is_nil(@frozen_regarding)}
          />
          <PublicSituationMachineTurnZeroWeb.FiniteClosureView.account
            :if={@middle && @middle.finite_closure}
            reading={@middle.finite_closure}
            probe={@finite_probe}
            operable={@folder != nil}
          />
          <details :if={@middle} id="ordinary-ribbon-joints">
            <summary>Registered Ribbonating section</summary>
            <dl>
              <div :for={joint <- @middle.ribbon_section["joints"]}>
                <dt>Joint {joint["joint"]} · {joint["source"]}</dt>
                <dd>{joint["qualification"]}</dd>
              </div>
            </dl>
          </details>
          <p
            :if={
              @introductory &&
                (@card_objection || (@coming_aboard.rooming && !@coming_aboard.prospect))
            }
            id="inaugural-refusal"
            role="status"
          >
            {@card_objection ||
              "This Gallery Door has no inherited signed Pocketing receiver. The ROOMING is elected."}
          </p>
          <nav
            :if={
              @originating_mode && @introductory &&
                (@coming_aboard[:election] || @coming_aboard[:rooming_token])
            }
            class="diorama-actions"
            aria-label="Elected ROOMING"
          >
            <button
              :if={@coming_aboard[:election]}
              id="inaugural-open-rooming"
              type="button"
              phx-click="inaugural"
              phx-value-action="open-door-keyboard"
              phx-value-id={@coming_aboard.election.door}
              phx-value-token={@coming_aboard.election.token}
            >Open elected Door</button>
            <button
              :if={@coming_aboard[:rooming_token]}
              id="inaugural-close-rooming"
              type="button"
              phx-click="inaugural"
              phx-value-action="close-rooming-keyboard"
              phx-value-token={@coming_aboard.rooming_token}
            >Close ROOMING</button>
          </nav>
          <button
            :if={@originating_rooming}
            id="originating-close-rooming"
            type="button"
            phx-click="originating-rooming-close"
            phx-value-token={@originating_rooming}
            phx-value-input="control"
          >Close ROOMING</button>
          <button
            :if={@originating_mode && @folder && SeatEqualization.read(@cards)["taken"]}
            id="originating-regard"
            type="button"
            phx-click="originating-regard"
            aria-expanded={to_string(@originating_reading != nil)}
            aria-controls="originating-standing"
          >Regard the originating Standing</button>
          <section
            :if={@originating_reading}
            id="originating-standing"
            aria-label="Originating Human and Table"
          >
            <dl>
              <dt>Shared Eye level</dt>
              <dd>{@originating_reading["human"]["sharedEyeWorldHeight"]} native extents</dd>
              <dt>Approach FROM EIGHT</dt>
              <dd>{@originating_reading["human"]["remaining"]}</dd>
              <dt>HERE, folded THERE, and Stage</dt>
              <dd>{@originating_reading["squares"]["remaining"]}</dd>
              <dt>Pointing-able Thing from the Cross</dt>
              <dd>{@originating_reading["pointing"]["remaining"]}</dd>
              <dt>P1 bodily issue</dt>
              <dd>{@originating_reading["p1"]["remaining"]}</dd>
            </dl>
            <details
              id="originating-theatre-charts"
              data-originating-charts={Jason.encode!(@originating_reading["charts"])}
            >
              <summary>Regard HERE, folded THERE and the Stage together</summary>
              <div
                id="originating-chart-canvases"
                phx-update="ignore"
                class="grid gap-3 md:grid-cols-2"
              >
                <canvas
                  id="originating-three-chart"
                  width="380"
                  height="280"
                  class="block h-auto w-full"
                  role="img"
                  aria-label="Three.js view of the signed A chart"
                >
                  The signed A frame coordinates are available below.
                </canvas>
                <canvas
                  id="originating-paper-chart"
                  width="380"
                  height="280"
                  class="block h-auto w-full"
                  role="img"
                  aria-label="Paper.js view of the signed B chart"
                >
                  The signed B frame coordinates are available below.
                </canvas>
              </div>
              <p>HERE in blue, folded THERE in teal, and the Stage in amber.</p>
            </details>
            <details id="originating-signed-frames">
              <summary>Signed geometry in A and B</summary>
              <pre class="overflow-x-auto">{Jason.encode!(@originating_reading, pretty: true)}</pre>
            </details>
            <.volumetric_regarding reading={
              VolumetricStanding.read(
                @cards,
                @ordinary_surface,
                get_in(@ordinary_context, [:view, :middle])
              )
            } />
            <details id="originating-table-order">
              <summary>Table Confirmationing and Pocketing order</summary>
              <pre class="overflow-x-auto">{Jason.encode!(
                OriginatingStanding.table(@cards, FurnishingSurface.ordinary_proposal(@cards)),
                pretty: true
              )}</pre>
            </details>
          </section>
          <details :if={@introductory && @coming_aboard.phase == "within"} id="inaugural-quiet-alcove">
            <summary>THIS ONE SOME QUIET ALCOVE</summary>
            <a href="https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/6eb74a59378fd2825b587472545d052ab903669f/giraffe/video-one/GIRAFFE-VIDEO-ONE.md#L2330-L2375">
              Regard the inherited Storybooking
            </a>
          </details>
          <button
            :if={@inaugural && @card_side == "A" && !@introductory}
            id="computatorium-aboard"
            class="computatorium-aboard"
            type="button"
            phx-click="ordinary-aboard"
          >Come aboard · take the Seat</button>
          <p :if={@inaugural && !@here_open && !@introductory} class="shellhouse-tab-inscription">
            PULL THE TAB TO STAND OPEN THE TOY BOX FROM HERE.
          </p>
        </section>
        <ShellhouseView.seam
          :if={@shellhouse}
          reference={@shellhouse}
          transverse={if(!@introductory, do: @transverse)}
          stage_token={if(!@introductory, do: @seventh_token)}
          staging={@seventh_staging}
          acquired={@seventh_acquired}
          primary={@ordinary_primary}
          at_rest={@ordinary && FurnishingSurface.read(@cards)["text"] == ""}
          horn={@horn_tunneling}
          face={@face}
          objection={@card_objection}
        />
        <section
          :if={@shellhouse && !@introductory}
          id="shellhouse-waistband"
          aria-label="Waistband · PRETEND PRETEND TERRESTRIAL COMPUTER"
        >
          <div
            id="shellhouse-perch"
            data-world={Jason.encode!(@shellhouse.perch)}
            data-readying-pocket={@ordinary_surface && @ordinary_surface["pocket"]}
            aria-label="NINTH Perch"
          >
            <ShellhouseView.waistband
              :if={!@central}
              reference={@shellhouse}
              face={@face}
              selected={@waistband_square}
              signed_selection={@signed_waistband}
              turn={@turn}
              posture={@waistband_posture}
              appointed={@appointed_posture}
              inaugural={@inaugural}
            />
            <ShellhouseView.ordinary_waist
              :if={@ordinary && @working}
              proposal={@ordinary_surface}
              state={@cards}
              working={@working}
              primary={@ordinary_primary}
              regarding={@reading == "understage"}
              alignment={@alignment}
              anchored={@central}
            />
            <ShellhouseView.aperture_reading
              :if={@aperture_standing && SeatEqualization.read(@cards)["taken"]}
              standing={@aperture_standing}
            />
            <ShellhouseView.reciprocal_ordinary
              :if={!@central && @ordinary && @folder && @cards["ordinary_aboard"]}
              proposal={@ordinary_surface}
              state={@cards}
              face={@face}
            />
            <FurnishingSurfaceView.diorama :if={@instrumented} model={@instrumented} />
            <DioramaCourseView.controls :if={@course_ready} {@course} region={:perch} />
          </div>
          <section
            :if={@reading && @course_ready}
            id="shellhouse-consoling-stand"
            aria-label="OUT-Reading-Menting from the appointed Upstanding Stand"
            data-sign={@reading}
            data-stand={Jason.encode!(@shellhouse.stand)}
            data-station="human-consoling"
            data-joining={Jason.encode!(@consoling)}
            data-retained-cob={if(@retained_regarding, do: Jason.encode!(@retained_regarding.cob))}
          >
            <TheatreStandingView.controls
              :if={@theatre}
              model={@theatre}
              state={@cards}
              side={@theatre.face}
              primary={@card_side == "A" && @theatre.face == "A"}
              objection={@card_objection}
            />
            <DioramaCourseView.controls {@course} region={:consoling} />
            <ShellhouseView.ordinary_understage
              :if={@ordinary && @reading == "understage" && (@working || @card_side == "B")}
              proposal={@ordinary_surface}
              curve={
                TransverseRegarding.locked_curve(@shellhouse, @responsive, @ordinary_surface, @face)
              }
              primary={@ordinary_primary}
              state={@cards}
            />
            <Responsive.extents
              :if={@reading == "surfaces"}
              state={@responsive}
              standing={@responsive.locality || "ROUNDABOUT Gallery"}
              apron_reading={
                if(@course_track, do: "Groundward · PRETEND String filed", else: "Groundward · ready")
              }
            />
          </section>
        </section>
        <section :if={@shellhouse} id="shellhouse-groundward" aria-label="Groundward Standing">
          <section id="shellhouse-real-computer" aria-label="REAL REAL TERRESTRIAL COMPUTER">
            <section
              id="shellhouse-stage-apron"
              aria-label="Stage Apron"
              data-world={Jason.encode!(@shellhouse.apron)}
            >
              <ShellhouseView.apron reference={@shellhouse} />
              <section
                id="shellhouse-cylinder"
                aria-label="Groundward cylinder FROM OUT OF the ROUNDABOUT Gallery"
                data-world={Jason.encode!(@shellhouse.cylinder["threshold"])}
                data-source={@shellhouse.cylinder["source"]["entry"]}
              >
                <GroundwardReturnView.surface
                  reference={@groundward_return}
                  name={@profile_name}
                  folder={@folder}
                  error={@profile_error}
                />
                <ShellhouseView.ordinary_input
                  :if={@ordinary_primary && !@central}
                  proposal={@ordinary_surface}
                  state={@cards}
                />
                <ShellhouseView.aperture_control
                  :if={!@introductory && @aperture_standing && SeatEqualization.read(@cards)["taken"]}
                  standing={@aperture_standing}
                  primary={@card_side == "A"}
                />
                <div
                  :if={!@folder && (@developable || @cob_ready || @card_objection)}
                  class="diorama-ready"
                  data-diorama-controls
                >
                  <button
                    :if={@developable}
                    id="diorama-board-developed"
                    type="button"
                    phx-click="diorama-develop"
                  >Board developed PRETEND</button>
                  <p :if={@card_objection} role="status">{@card_objection}</p>
                  <p :if={@cob_ready} role="status">PUFF again to come FROM WITHIN.</p>
                </div>
                <DioramaCourseView.controls :if={@course_ready} {@course} region={:groundward} />
                <ConjointDioramaView.groundward_voice
                  :if={@theatre && @theatre.conjoint}
                  model={@theatre}
                  state={@cards}
                  primary={@card_side == "A" && @theatre.face == "A"}
                />
              </section>
            </section>
          </section>
        </section>
        <CardMotorView.panel
          :if={@cards && !@diorama}
          state={@cards}
          side={@card_side}
          folder={@folder}
          filing={@filing}
          objection={@card_objection}
        />
        <Responsive.extents
          :if={!@diorama && @folder && @responsive && @responsive.consoles}
          state={@responsive}
        />
        <aside :if={@card} id="civic-card" aria-labelledby="civic-card-title">
          <h2 id="civic-card-title">{@source["card"]["label"]}</h2>
          <p>{@source["card"]["office"]}</p>
          <p>{@source["card"]["address"]} · {coordinates(@source["card"]["datum"])}</p>
          <p>Prospective Wayfinding toward the Horn and Mixing Region.</p>
          <a href={card_source(@source["card"]["source"])}>Exact source</a>
        </aside>
        <ReciprocalRegistrationView.diorama
          :if={@folder && @reciprocal_registration && !@diorama}
          state={@reciprocal_registration}
        />
        <section
          :if={!@diorama}
          id="civic-instrument-reading"
          aria-labelledby="civic-reading-title"
          hidden={!@folder}
        >
          <h2 id="civic-reading-title">OUT-Reading-Menting</h2>
          <p id="civic-relation">
            {if @folder,
              do: "Standing FROM WITHIN · ROUNDABOUT readying",
              else: "STEADY + STEADY · COB at rest"}
          </p>
          <Responsive.readback :if={@responsive} state={@responsive} />
          <dl>
            <dt>Sacral PITTONING</dt><dd>{coordinates(@identity["sacral"])}</dd>
            <dt>HIP localities</dt><dd>
              {coordinates(@identity["hips"]["left"])} / {coordinates(@identity["hips"]["right"])}
            </dd>
            <dt>Traversaling Seat / Seat Cup</dt><dd>
              {coordinates(@identity["seat"])} / {coordinates(@source["cup"]["point"])}
            </dd>
            <dt>Back Plane normal / Eye TWO</dt><dd>
              {coordinates(@identity["backComparison"]["normal"])} / {coordinates(@identity["eye"])}
            </dd>
            <dt>Native Monitor and signed offset</dt><dd>
              {coordinates(@identity["monitor"]["stock"])} · {rounded(
                @identity["monitor"]["seatOffset"]
              )} World extents
            </dd>
            <dt>NINTH PERCH / Standinging Landinging</dt><dd>
              {coordinates(@identity["perch"])} / {coordinates(@identity["landinging"])}
            </dd>
            <dt>Stage Apron hinge reference</dt><dd>{coordinates(@identity["apron"]["hinge"])}</dd>
            <dt>Projectioning Cross</dt><dd>
              {coordinates(@source["cross"]["point"])} · FROM HERE TOWARD UP OVER ACROSS
            </dd>
            <dt>Current Regarding distance</dt><dd id="civic-distance">
              {rounded(@visible_regarding.distance)} World extents
            </dd>
            <dt>Elected Bearing / TURN index</dt>
            <dd>
              {if @inspection,
                do: "YT TOWARD YT TOWARD HERE ON HERE AT HERE",
                else: "FROM HERE · medium"} · fixed TURN
            </dd>
            <dt>Monitor angle</dt><dd id="civic-span">
              {rounded(@visible_regarding.angle)}°
            </dd>
            <dt :if={@inspection}>Specimen projected width</dt>
            <dd :if={@inspection} id="civic-specimen-width">
              {rounded(@regarding.optical_span)} projection units
            </dd>
          </dl>
          <p :if={@folder} id="civic-holding">GROUNDING EN-STANDING-MENTING · {@folder["id"]}</p>
          <button
            :if={@folder}
            id="civic-inspection"
            phx-click="civic-inspection"
            type="button"
            aria-expanded={to_string(@inspection)}
          >Inspect the Regarding reference</button>
          <div :if={@inspection} id="civic-comparison">
            <p>Fixed Bookshelf specimen · YT TOWARD YT TOWARD HERE ON HERE AT HERE</p>
            <p id="civic-seat-profile">
              Traversaling Seat Cup profile · {Enum.map_join(
                @source["cup"]["profile"],
                " / ",
                &coordinates/1
              )}.
              Sounding Cup · {coordinates(@source["soundingCup"]["anchor"])}.
            </p>
            <button
              :for={
                {election, title} <- [
                  {"approach", "Approach"},
                  {"withdraw", "Withdraw"},
                  {"reference", "Return to Reference"}
                ]
              }
              id={"civic-" <> election}
              phx-click="civic-distance"
              phx-value-election={election}
              aria-pressed={to_string(@regarding.election == election)}
              type="button"
            >{title}</button>
            <p>
              Illustrative equal-width screens · two feet and ten feet. World-to-feet calibration and physical mounting YELLOW.
            </p>
            <a href="/machine?toy_box=1">Optional Toy Box</a>
          </div>
        </section>
      </div>
      <PublicSituationMachineTurnZeroWeb.OrdinarySurfacingView.account
        :if={@ordinary_context && @ordinary_context.surfacing}
        rows={@ordinary_context.surfacing}
        registration={@ordinary_context.view.middle.head_tail}
        cell={@cage_cell}
        folder={if @ordinary_primary, do: @resource_folder || @folder}
        resource_open={@resource_folder != nil}
        refusal={@resource_objection}
      />
      <details :if={@inaugural} id="at-rest-copyright" class="instrumented-surfacings">
        <summary>AT REST copyright Inscriptioning</summary>
        <p :for={paragraph <- @copyright_inscription}>{paragraph}</p>
      </details>
      <footer :if={!@diorama}>THE PUBLIC SITUATION MACHINE</footer>
    </main>
    <p :if={!@registered} role="alert">
      The Civic Instrument’s required registration is unavailable.
    </p>
    """
  end

  defp coordinates(points), do: Enum.map_join(points, ", ", &rounded/1)
  defp rounded(value), do: :erlang.float_to_binary(value * 1.0, decimals: 3)

  defp card_source(source),
    do:
      "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/#{source["revision"]}/#{source["path"]}##{source["fragment"]}"

  attr :reading, :map, required: true

  defp volumetric_regarding(assigns) do
    landinging = assigns.reading["landinging"]
    crossing = assigns.reading["crossing"]
    [center_x, center_z] = crossing["encompassingXZ"]
    plan = fn [x, _, z] -> [160 + 36 * (x - center_x), 142 + 36 * (z - center_z)] end
    [low, high] = landinging["bounds"]
    [x0, y0] = plan.(low)
    [x1, y1] = plan.(high)
    [axle, _] = assigns.reading["axial"]["stock"]
    [table_x, table_y] = plan.(assigns.reading["axial"]["table"])
    [axle_x, axle_y] = plan.(axle)

    assigns =
      assign(assigns,
        landinging: landinging,
        doors: Enum.map(landinging["doors"], &{&1["id"], plan.(&1["threshold"])}),
        enclosure: [x0, y0, x1 - x0, y1 - y0],
        axle: [axle_x, axle_y],
        table: [table_x, table_y],
        stringing: assigns.reading["stringing"]
      )

    ~H"""
    <details id="ordinary-volumetric-standing">
      <summary>SIX within SIX and reciprocal SEVENTH</summary>
      <svg
        viewBox="0 0 320 285"
        class="block w-full max-w-md"
        role="img"
        aria-labelledby="volumetric-plan-title"
      >
        <title id="volumetric-plan-title">
          Horizontal section of Landinging inside the SIX CUBICAL
        </title>
        <rect
          x={Enum.at(@enclosure, 0)}
          y={Enum.at(@enclosure, 1)}
          width={Enum.at(@enclosure, 2)}
          height={Enum.at(@enclosure, 3)}
          fill="none"
          stroke="currentColor"
          opacity=".55"
        />
        <circle
          cx="160"
          cy="142"
          r={18 * @landinging["diameter"]}
          fill="none"
          stroke="#728dff"
          stroke-width="2"
        />
        <polyline points={Civic.points([@axle, [160, 142], @table])} fill="none" stroke="#e5a24d" />
        <circle :for={{door, [x, y]} <- @doors} cx={x} cy={y} r="3.5" fill="currentColor">
          <title>{door} surveyed threshold</title>
        </circle>
        <circle cx="160" cy="142" r="4" fill="#e5a24d" />
        <circle
          cx={hd(@table)}
          cy={List.last(@table)}
          r={36 * @reading["axial"]["boreRadius"]}
          stroke="#54baa7"
          stroke-width="2"
          fill="none"
        >
          <title>Separate axial opening of the Table</title>
        </circle>
        <text x={hd(@axle) - 8} y={List.last(@axle) + 18} fill="currentColor">Axle</text>
        <text x={hd(@table) + 5} y={List.last(@table) + 18} fill="currentColor">Table</text>
        <text x="169" y="133" fill="currentColor">Crossing XZ</text>
      </svg>
      <dl>
        <dt>STANDINGING LANDINGING</dt>
        <dd>SIX up and SIX in diameter. Eight surveyed Door references.</dd>
        <dt>Encompassing Crossing XZ</dt>
        <dd>
          {inspect(@reading["crossing"]["encompassingXZ"])}. The local Crossing and its optical meeting keep their references.
        </dd>
        <dt>Cylindrical SEVENTH</dt>
        <dd>{@reading["seventh"]["remaining"]}</dd>
        <dt>Axle OUT-Reading</dt>
        <dd>Signed axial reference through the bore. {@reading["axial"]["supportedTransfer"]}.</dd>
      </dl>
      <section id="ordinary-stringing-standing" aria-labelledby="ordinary-stringing-title">
        <h3 id="ordinary-stringing-title" class="font-semibold">
          {@stringing["thing"]["name"]}
        </h3>
        <dl>
          <dt>UN-VANISHING POINT</dt>
          <dd>{@stringing["unVanishing"]["origin"]}.</dd>
          <dt>Regardable axial locality</dt>
          <dd>
            The same COB furnishes the Stringing Line. The Table's central opening affords axial OUT-Reading. Its surrounding surface affords Fashioning OVER ACROSS.
          </dd>
          <dt>Signed reciprocal section</dt>
          <dd>
            {rounded(@stringing["axialPresentation"]["tableReferenceSpan"])} extent from the View B Crossing to the bore. The embodied correspondence and fitted assembly remain held.
          </dd>
        </dl>
      </section>
      <details id="ordinary-volumetric-signed">
        <summary>Signed sections, Reservationing, and current Standing</summary>
        <pre class="overflow-x-auto">{Jason.encode!(@reading, pretty: true)}</pre>
      </details>
    </details>
    """
  end
end
