defmodule PublicSituationMachineTurnZeroWeb.CardMotorView do
  use PublicSituationMachineTurnZeroWeb, :html

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    CardThreshold,
    CivicInstrument
  }

  alias PublicSituationMachineTurnZeroWeb.CardThresholdView

  @ordinals ~w(ZERO ONE TWO THREE FOUR FIVE SIX SEVEN EIGHT NINTH)

  attr :caption, :string, default: "THE PUBLIC-SITUATION-MACHINE-"

  def inscription(assigns) do
    assigns = assign(assigns, :letters, CivicInstrument.caged_inscription())

    ~H"""
    <g id="card-letter-curvature" aria-label={@caption}>
      <text x="300" y="26" text-anchor="middle" class="card-inscription-caption">
        {@caption}
      </text>
      <g transform="translate(0 41)">
        <g :for={cage <- @letters} id={cage.id} data-letter-cage={cage.index} data-word={cage.word}>
          <title>{cage.letter} · {cage.word} · {cage.index}</title>
          <polyline points={CivicInstrument.points(cage.outline)} class="card-cage-outline" />
          <polyline points={CivicInstrument.points(cage.center)} class="arrival-letter" />
        </g>
      </g>
    </g>
    """
  end

  attr :state, :map, required: true
  attr :side, :string, required: true

  def geometry(assigns) do
    read = CardMotor.view(assigns.state, assigns.side)

    assigns =
      assign(assigns,
        read: read,
        paths: CardMotor.geometry(read),
        registration: CardMotor.source()
      )

    ~H"""
    <g
      id="card-motor-geometry"
      data-face={@read.card["id"]}
      data-ordinal={@read.card["ordinal"]}
      data-side={@side}
      data-sequence={@state["sequence"]}
      data-authority="HELD"
      data-waist={@read.optics["waist"]}
      data-cross={@read.optics["cross"]}
      data-bearing={@read.regarding.bearing}
      data-zeroeth={Jason.encode!(@read.zeroeth)}
      data-sacral={Jason.encode!(@read.regarding.references["commonSacral"])}
      data-wedging={Jason.encode!(@read.regarding.references["wedgingCenter"])}
      data-originating-here={Jason.encode!(CardThreshold.source()["here"]["center"])}
      data-regarding-center={Jason.encode!(@read.regarding.center)}
      data-rest-four={Jason.encode!(@registration["frame"]["face"])}
    >
      <g
        :for={{thing, strands} <- @paths}
        data-card-geometrical-office={thing}
        data-inspected={inspected?(thing, @read.optics["joint"]) && "true"}
      >
        <polyline
          :for={path <- strands}
          :if={is_list(path) and match?([[_, _, _] | _], path)}
          points={CivicInstrument.points(CardMotor.project(path, @side, @read))}
        />
      </g>
      <g :if={@read.card["ordinal"] in [3, 5, 6, 9]} id="card-tongue-markers">
        <%= for office <- ["footing", "axle"] do %>
          <% [x, y] = CardMotor.project([@read.threshold_c.tongue[office]], @side, @read) |> hd() %>
          <circle cx={x} cy={y} r="4" class="card-wedging-center" data-interval={office} />
        <% end %>
      </g>
      <.inscription />
      <g
        :if={@read.card["ordinal"] == 9}
        data-card-thing="apron"
        aria-label="Draw or slide along the Stage Apron"
      >
        <polyline
          :for={path <- for({"apron", paths} <- @paths, path <- paths, do: path)}
          class="card-direct-line"
          points={CivicInstrument.points(CardMotor.project(path, @side, @read))}
        />
      </g>
      <g :if={@state["engaged"]} id="card-operated-instruments">
        <g data-card-thing="tunnel" aria-label="Take up the Bar and point THROUGH">
          <polyline
            :for={path <- @read.card["paths"]}
            class="card-direct-line"
            points={CivicInstrument.points(CardMotor.project(path, @side, @read))}
          />
          <% [x, y] = @read.cob.upon |> then(&CardMotor.project([&1], @side, @read)) |> hd() %>
          <circle cx={x} cy={y} r="12" class="card-direct-target" />
        </g>
        <% [[cx, cy], [tx, ty]] =
          CardMotor.project([@read.from.purchase, @read.toward], @side, @read) %>
        <circle cx={cx} cy={cy} r="6" class="card-origin">
          <title>Common sacral PITTONING for both embodied pivots</title>
        </circle>
        <% [rx, ry] = CardMotor.project([CardRelationings.center()], @side, @read) |> hd() %>
        <circle id="card-wedging-center" cx={rx} cy={ry} r="5" class="card-wedging-center">
          <title>Center of THIS WEDGING · retained RE-Referencing purchase</title>
        </circle>
        <circle cx={tx} cy={ty} r="6" class="card-toward" />
        <% [wx, wy] = CardMotor.project([@read.cob.upon], @side, @read) |> hd() %>
        <g data-card-thing="waist" aria-label="Sweep the Bobbining Thing Waistband">
          <circle cx={wx} cy={wy} r="24" class="card-direct-target" />
          <polyline
            :for={path <- CardMotor.cob_paths(@read)}
            class="card-waist"
            points={CivicInstrument.points(CardMotor.project(path, @side, @read))}
          />
        </g>
        <% [ex, ey] = CardMotor.project([@read.eye], @side, @read) |> hd()
        [hx, hy] = CardMotor.project([@read.handle], @side, @read) |> hd() %>
        <circle
          data-card-thing="eye"
          aria-label="Take up the circular Camera Eye"
          cx={ex}
          cy={ey}
          r="15"
          class="card-direct-target"
        />
        <circle
          data-card-thing="cross"
          aria-label="Take the Projectioning Cross Handle for the upper embodied pivot"
          cx={hx}
          cy={hy}
          r="16"
          class="card-direct-target"
        />
      </g>
    </g>
    """
  end

  attr :state, :map, required: true
  attr :side, :string, required: true
  attr :folder, :map, default: nil
  attr :objection, :any, default: nil
  attr :diorama, :boolean, default: false
  attr :filing, :map, required: true

  def panel(assigns) do
    read = CardMotor.view(assigns.state, assigns.side)

    read = put_in(read.account["folder"], assigns.folder && assigns.folder["id"])

    assigns =
      assign(assigns,
        read: read,
        ordinals: Enum.with_index(@ordinals),
        source: CardMotor.source(),
        lawful: CardRelationings.source(),
        latest: Enum.find(assigns.state["events"], &(&1["side"] == assigns.side)),
        continuing: CardRelationings.continuing(),
        c_source: CardThreshold.source(),
        joint: CardRelationings.joint(read.optics["joint"]),
        history: Enum.take(assigns.state["events"], 40),
        form:
          to_form(%{"text" => get_in(assigns.state, ["piece", "text"]) || ""}, as: :inscription)
      )

    ~H"""
    <section id="card-motor" data-side={@side} data-occasion={@state["sequence"]}>
      <nav class="card-strip" aria-label="Ten Cards">
        <button
          :for={{title, number} <- @ordinals}
          id={"card-elect-#{number}"}
          type="button"
          phx-click="card-motor"
          phx-value-operation="card"
          phx-value-ordinal={number}
          aria-pressed={to_string(@state["engaged"] && @state["ordinal"] == number)}
        >{title}</button>
      </nav>

      <nav class="card-context" aria-label="Reciprocal Regarding">
        <.link :if={@side == "A"} href="/machine/tf" id="card-view-b">View B · OVER ACROSS</.link>
        <.link :if={@side == "B"} href="/machine" id="card-view-a">View A · FROM HERE</.link>
        <.link :if={@side == "A"} href="/machine?toy_box=1" id="card-toy-box">Toy Box</.link>
        <button
          :if={@state["engaged"]}
          type="button"
          phx-click="card-motor"
          phx-value-operation="chamber"
        >
          ROUNDABOUT Gallery
        </button>
      </nav>

      <p id="card-computatorium-standing" data-from="retained Seat">
        {cond do
          @state["tunnel"] -> "TOWARD THE COMPUTATORIUM · PRETEND"
          @folder && @state["engaged"] -> "WITHIN THE COMPUTATORIUM · signed Groundward Holding"
          true -> "REGARDING THE COMPUTATORIUM"
        end}
      </p>

      <section
        :if={@state["engaged"]}
        id="card-active"
        aria-labelledby="card-name"
        data-file={@read.state["filing"] && @read.state["filing"]["id"]}
        data-piece={@read.state["piece"] && @read.state["piece"]["id"]}
      >
        <h2 id="card-name">{@read.card["title"]}</h2>
        <p>{@read.card["office"]} · {@read.card["standing"]}</p>
        <p
          id="card-lawful-face"
          data-previous={@read.account["previous"]}
          data-reciprocal={@read.account["reciprocal"]}
        >
          {@read.account["bearing"]} · {@read.account["office"]}
        </p>
        <nav class="card-actions" aria-label="Four Square Relationings">
          <button
            :for={{square, index} <- Enum.with_index(@lawful["squares"])}
            id={"card-square-#{index}"}
            type="button"
            phx-click="card-motor"
            phx-value-operation="square"
            phx-value-index={index}
            aria-pressed={to_string((@state["square"] || 0) == index)}
          >{square["office"]}</button>
        </nav>
        <p id="card-square-standing">
          {Enum.at(@lawful["squares"], @state["square"] || 0)["office"]} · {signed(
            Enum.at(@lawful["squares"], @state["square"] || 0)["center"]
          )}
        </p>
        <div class="card-square-inscription">
          <%= case @state["square"] || 0 do %>
            <% 0 -> %>
              <p>FROM UP UPON THIS HERE SQUARE.</p>
            <% 1 -> %>
              <p>UP YT TOWARD YT BY WAY OF YT TOWARD HERE.</p>
            <% 2 -> %>
              <p>HERE HERE furnishes the center of THIS WEDGING FROM HERE.</p>
            <% 3 -> %>
              <p>
                THROUGHBY STANDING TOWARD HERE BY WAY OF STANDING UP FROM HERE OVER ACROSS FROM HERE.
              </p>
              <p>THROUGHBY STANDING TOWARD HERE WITHIN THIS RE-STEPPING FRAMING FROM HERE.</p>
          <% end %>
        </div>
        <div class="card-actions">
          <button
            id="card-reciprocal"
            type="button"
            phx-click="card-motor"
            phx-value-operation="reciprocal"
          >
            Lock HERE HERE BY WAY OF THERE OVER ACROSS
          </button>
          <button
            id="card-machine"
            type="button"
            phx-click="card-motor"
            phx-value-operation="machine"
            aria-pressed={to_string(@state["machine"] != false)}
          >
            Whole Machine Piece
          </button>
          <button
            :if={"next" in @read.account["accepted"]}
            id="card-next"
            type="button"
            phx-click="card-motor"
            phx-value-operation="next"
          >
            Regard the next Card THROUGH the present Face
          </button>
        </div>
        <p>THIS ONE STEWARDLY CO-CAPTAIN COB stands UP FROM HERE, UP UPON the Table.</p>
        <div id="card-regarding">
          <p>
            <strong>Transverse Regarding {@read.regarding.bearing}°.</strong>
            The appointed +{@continuing["bearing"]["degrees"]}° Bearing is {@continuing["bearing"][
              "office"
            ]}
          </p>
          <div class="card-actions" aria-label="Independent Regarding">
            <button
              id="card-regard-left"
              type="button"
              phx-click="card-motor"
              phx-value-operation="regard"
              phx-value-delta="-15"
            >
              Regard left
            </button>
            <button
              id="card-regard-right"
              type="button"
              phx-click="card-motor"
              phx-value-operation="regard"
              phx-value-delta="15"
            >
              Regard right
            </button>
            <button
              id="card-rereference"
              type="button"
              phx-click="card-motor"
              phx-value-operation="re_reference"
            >
              Regard FROM the center of THIS WEDGING
            </button>
            <button
              :if={@read.optics["reference_return"]}
              id="card-reference-return"
              type="button"
              phx-click="card-motor"
              phx-value-operation="return_reference"
            >
              Return from the WEDGING purchase
            </button>
          </div>
          <p :if={@latest && @latest["operation"] in ["waist", "cross"]} id="card-deformation">
            OUT-Reading-Menting · {@latest["reading"]["office"]}. {signed(@latest["reading"]["axis"])} axis · {@latest[
              "reading"
            ]["fromAngle"]}° → {@latest["reading"]["towardAngle"]}° ·
            retained {@latest["reading"]["held"]} {@latest["reading"]["heldValue"]}°.
          </p>
        </div>
        <CardThresholdView.compose read={@read} folder={@folder} diorama={@diorama} />
        <p :if={@read.card["ordinal"] in [6, 7, 9]} id="card-one-tenth">
          THIS ONE LITTLE ROUNDING FOOTING FROM HERE. · .90 TO ONE · signed one-tenth reference.
          Native /{@continuing["foot"]["station"]} · {@continuing["foot"]["phase"]}° ·
          eighth-TURN in the quarter-TURN RE-STEPPING Framing. Receiving surface and occupied clearance YELLOW.
        </p>
        <div :if={@read.card["ordinal"] in [3, 5, 9]} id="card-readying">
          <p>
            READYING-MENTING FOR the Tongue at the Threshold · incoming and outgoing LOCKINGS remain separate.
          </p>
          <p>
            Groundward Folder File · {if @folder, do: @folder["id"], else: "available from the Glass"}.
            TOWARD File File · {if @read.state["filing"],
              do: @read.state["filing"]["title"],
              else: "no File elected"}.
          </p>
          <p>
            Recorded incoming Valve open → closed at the qualified TURN. Outgoing remains closed. Passage HELD.
          </p>
        </div>
        <div class="card-actions">
          <button
            id="card-waist"
            type="button"
            phx-click="card-motor"
            phx-value-operation="waist"
            phx-value-delta="90"
          >
            Pivot Waistband 90°
          </button>
          <button
            id="card-cross"
            type="button"
            phx-click="card-motor"
            phx-value-operation="cross"
            phx-value-delta="45"
          >
            Pivot upper body 45° through the Cross Handle
          </button>
          <button id="card-eye" type="button" phx-click="card-motor" phx-value-operation="eye">
            Take up or reseat Eye
          </button>
          <button
            id="card-lock"
            type="button"
            phx-click="card-motor"
            phx-value-operation="hold"
            aria-pressed={to_string(@read.optics["held"] != nil)}
          >
            LOCK or release FOUR
          </button>
          <button
            type="button"
            phx-click="card-motor"
            phx-value-operation="distance"
            phx-value-delta={-0.25}
          >
            Approach
          </button>
          <button
            type="button"
            phx-click="card-motor"
            phx-value-operation="distance"
            phx-value-delta={0.25}
          >
            Withdraw
          </button>
          <button
            id="card-computatorium"
            type="button"
            phx-click="card-motor"
            phx-value-operation="volume"
            aria-pressed={to_string(@state["volume"] == true)}
          >
            Regard THE COMPUTATORIUM · EIGHT
          </button>
          <button id="card-through" type="button" phx-click="card-motor" phx-value-operation="tunnel">
            Point ALONG THROUGH
          </button>
          <button id="card-return" type="button" phx-click="card-motor" phx-value-operation="return">
            Return this Regarding
          </button>
        </div>
        <div :if={@read.card["ordinal"] in [8, 9]} class="card-actions">
          <button
            :for={slice <- @source["slice"]}
            type="button"
            phx-click="card-motor"
            phx-value-operation="slice"
            phx-value-index={slice["index"]}
            aria-pressed={to_string(@read.state["slice"] == slice["index"])}
          >Bellows {slice["angle"]}°</button>
        </div>

        <div :if={@read.card["ordinal"] == 9} id="card-understage">
          <button
            id="card-apron"
            type="button"
            phx-click="card-motor"
            phx-value-operation="apron"
            aria-expanded={to_string(@state["apron"])}
          >
            Draw the Stage Apron DOWN UNDER
          </button>
          <button
            :if={@folder}
            type="button"
            phx-click="responsive-control"
            phx-value-operation="consoles"
          >
            Open the three equal extents
          </button>
          <section :if={@state["apron"]} id="card-resources">
            <p>Equal Presentationing offices · T THERE · H HERE · E ENGAGING-MENTING</p>
            <h3>
              {if(@diorama,
                do: "UNDERSTAGE PROJECTIONING COMPOSEMENTING RESOURCING ROOM",
                else: "UNDERSTAGE PROJECTIONING COMPOSEMENTING RESOURCE ROOM"
              )}
            </h3>
            <p>
              Groundward Folder File · {if @folder,
                do: @folder["id"],
                else: "introductory Holding available from the Glass"}
            </p>
            <p>Resources for the TOWARD Aperture</p>
            <button
              :for={file <- @filing["materials"]}
              :if={@side == "A"}
              type="button"
              phx-click="card-motor"
              phx-value-operation="file"
              phx-value-id={file["id"]}
            >{file["title"]}</button>
            <p :if={@read.state["filing"]}>Particular File File · {@read.state["filing"]["title"]}</p>
            <p>
              REAL REAL · originating workstation. REAL PRETEND · NINTH Presentationing. PRETEND PRETEND · inherited Cabinet comparison.
            </p>
          </section>
        </div>

        <div :if={@read.card["ordinal"] in [0, 2, 3, 5]} id="card-nozzle">
          <p>UP FROM HERE, FOR HERE.</p>
          <p id="card-head">
            {if head = @read.state["reservation"]["head"],
              do: "Confirmed Head of String · " <> head,
              else: "Reserved interim Head of String"}
          </p>
          <p>interim interim Tail of String · YT far Wall · fitted PINNING YELLOW</p>
          <.form
            :if={@side == "A" && !@diorama}
            for={@form}
            id="card-inscription"
            phx-submit="card-fashion"
          >
            <.input
              field={@form[:text]}
              type="textarea"
              label="Fashion a PRETEND Inscriptioning"
              maxlength="1024"
            />
            <button type="submit">Furnish PRETEND</button>
          </.form>
          <blockquote :if={@read.state["piece"]} id="card-material">
            {@read.state["piece"]["text"]}
          </blockquote>
          <p :if={@read.state["piece"]}>{@read.state["piece"]["staging"]}</p>
          <button
            :if={@side == "A" && @state["piece"]}
            id="card-tongue"
            type="button"
            phx-click="card-motor"
            phx-value-operation="select"
          >
            Elect TOWARD at the Tongue
          </button>
          <p id="card-threshold">
            {@read.state["threshold"]} · receipt and consequential RE-STEP HELD
          </p>
        </div>
      </section>
      <p :if={@objection} id="card-objection" role="status">{@objection}</p>

      <details
        :if={@state["engaged"]}
        id="card-reading"
        phx-mounted={JS.ignore_attributes(["open"])}
      >
        <summary>OUT-Reading-Menting · this Card</summary>
        <dl>
          <dt>Operative Thing · predecessor · reciprocal Face</dt>
          <dd>
            {@read.account["thing"]} · {@read.account["previous"] || "ZEROETH"} · {@read.account[
              "reciprocal"
            ]}
          </dd>
          <dt>Available and refused operationings</dt>
          <dd>{Enum.join(@read.account["accepted"], " · ")}</dd>
          <dd>{Enum.join(@read.account["refused"], " · ")}</dd>
          <dt>Groundward Folder File · TOWARD File File</dt>
          <dd>
            {@read.account["folder"] || "available from the Glass"} · {get_in(@read.account, [
              "filing",
              "id"
            ]) || "none elected"}
          </dd>
          <dt>FROM UP UPON THIS HERE SQUARE</dt>
          <dd>
            Groundward {signed(@read.account["groundward"])} · fixed Traversaling Seat {signed(
              @read.account["seat"]
            )}
          </dd>
          <dt>UP YT TOWARD YT BY WAY OF YT TOWARD HERE</dt>
          <dd>
            HERE HERE transverse center {signed(Enum.at(@lawful["squares"], 2)["center"])}. The field-side Square is its separately shown proper-chart comparison.
          </dd>

          <dt>THE COMPUTATORIUM</dt>
          <dd>EIGHT × EIGHT × EIGHT CUBICAL · the constituted Diorama</dd>
          <dt>REGARDING · TOWARD · WITHIN · FROM HERE</dt>
          <dd>
            The present Bearing · prospective COB relation · {if @folder,
              do: "signed Groundward Holding",
              else: "no introductory Holding yet"} ·
            the retained originating Seat.
          </dd>
          <dt>Distinct offices</dt>
          <dd>
            THE TERRESTRIAL COMPUTER performs Computering. THIS EN-COUNTERING-MENTING WHARF affords public encounters between independently situated tuple ships.
          </dd>

          <dt>FROM · Human Seat / Eye / sacral PITTONING</dt>
          <dd>
            {signed(@read.from.seat)} / {signed(@read.from.eye)} / {signed(@read.from.purchase)}
          </dd>
          <dt>TOWARD · COB Positioning / finite Pointing</dt>
          <dd>{signed(@read.cob.upon)} / {signed(@read.cob.toward)}</dd>
          <dt>Inherited · Reciprocal Face</dt>
          <dd>
            {if @read.previous, do: @read.previous["id"], else: "ZEROETH"} / {@read.counterpart["id"]}
          </dd>
          <dt>AT REST transverse Projectioning</dt>
          <dd id="card-rest-projection">
            Signed inherited HERE inclination {quantity(@continuing["wedging"]["inclination"])}° about +X.
            Native curvature, Projectioning path and letter Caging stay on their source references.
          </dd>
          <dt>Field-side Resolutioning</dt>
          <dd id="card-field-side">
            THIS ONE CONSTITUTIONING HUMAN furnishes Resolutioning through the existing body.
            The Eye affords Regarding FROM HERE at {signed(@read.regarding.body_eye)}.
            The Projectioning Thing furnishes Projectioning TOWARD HERE from its source reference {signed(
              @continuing["wedging"]["projector"]
            )}.
          </dd>
          <dt>Retained purchases THROUGH the Four Squares</dt>
          <dd id="card-purchases">
            Seat at TWO {signed(@read.from.seat)} · common sacral datum {signed(@read.from.purchase)} ·
            center of THIS WEDGING {signed(CardRelationings.center())} ·
            local chart {signed(@read.regarding.references["wedgingChart"])}.
          </dd>
          <dt>Signed Regardings</dt>
          <dd>
            Regarding {@read.regarding.bearing}° · lower {@read.optics["waist"]}° · upper {@read.optics[
              "cross"
            ]}° · {@read.optics["eye"]}
          </dd>
          <dt>Regarding occasion</dt>
          <dd>
            {if @read.history, do: @read.history["occasion"], else: @state["sequence"]} · Regarding preserves originating Standing
          </dd>
          <dt>Preserved refusal</dt>
          <dd>
            Native Pan · station {@source["sectionRefusal"]["station"]} · {@source["sectionRefusal"][
              "margin"
            ]} World extent
          </dd>
        </dl>
        <div id="card-joints">
          <h3>Inspect the remaining YELLOW joints</h3>
          <div class="card-actions">
            <button
              :for={joint <- @continuing["joints"]}
              id={"card-joint-" <> joint["id"]}
              type="button"
              phx-click="card-motor"
              phx-value-operation="joint"
              phx-value-id={joint["id"]}
              aria-pressed={to_string(@read.optics["joint"] == joint["id"])}
            >{joint["name"]}</button>
          </div>
          <dl :if={@joint} id="card-joint-reading" data-joint={@joint["id"]}>
            <dt>{@joint["name"]} · WHAT-FOR</dt>
            <dd>{@joint["office"]}</dd>
            <dt>Appointed Things</dt>
            <dd>{@joint["things"]}</dd>
            <dt>Human Appointmenting</dt>
            <dd>{@joint["appointment"]}</dd>
            <dt>Composed in the aperture</dt>
            <dd>{@joint["composed"]}</dd>
            <dt>Twentieth C Appointmenting and composition</dt>
            <dd>{@c_source["jointDetails"][@joint["id"]]["composed"]}</dd>
            <dt>Residual · YELLOW</dt>
            <dd>{@c_source["jointDetails"][@joint["id"]]["remaining"]}</dd>
            <dd>
              <a href={
                source_href(%{
                  "revision" => @c_source["revision"],
                  "path" => @c_source["jointDetails"][@joint["id"]]["source"]
                })
              }>
                Signed source for this joint
              </a>
            </dd>
            <dd><a href="#civic-glass">Regard the elected joint in the aperture</a></dd>
          </dl>
        </div>
        <a href={source_href(@read.card["source"])}>Exact Card source</a>
        <p :if={@latest} id="card-event" data-consequence={to_string(@latest["consequential"])}>
          Occasion {@latest["occasion"]} · {@latest["thing"]} · {@latest["operation"]}
        </p>
        <div class="card-actions" aria-label="Established frozen comparisons">
          <button
            :for={id <- @read.account["poses"]}
            id={"card-pose-#{id}"}
            phx-click="card-motor"
            phx-value-operation="pose"
            phx-value-id={id}
            type="button"
          >
            {@lawful["frozen"][id]["label"]}
          </button>
        </div>
        <details :if={@latest} id="card-event-record">
          <summary>Signed FROM and TOWARD record</summary>
          <pre>{Jason.encode!(@latest, pretty: true)}</pre>
        </details>
        <div :if={@history != []} class="card-actions" aria-label="Regard earlier occasions">
          <button
            :for={event <- @history}
            type="button"
            phx-click="card-motor"
            phx-value-operation="history"
            phx-value-index={event["occasion"]}
          >{@side} · {event["occasion"]} {event["thing"]}</button>
        </div>
      </details>
    </section>
    """
  end

  defp inspected?(thing, id) do
    thing == get_in(CardThreshold.source(), ["jointDetails", id, "geometry"]) ||
      thing in (get_in(CardRelationings.joint(id), ["geometry"]) || [])
  end

  defp quantity(number), do: :erlang.float_to_binary(number * 1.0, decimals: 3)

  defp signed(nil), do: "YELLOW"

  defp signed(point),
    do: Enum.map_join(point, ", ", &quantity/1)

  defp source_href(source),
    do:
      "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/#{source["revision"]}/#{source["path"]}"
end
