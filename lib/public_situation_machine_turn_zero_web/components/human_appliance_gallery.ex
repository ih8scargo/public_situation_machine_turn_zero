defmodule PublicSituationMachineTurnZeroWeb.HumanApplianceGallery do
  use PublicSituationMachineTurnZeroWeb, :html

  alias PublicSituationMachineTurnZeroWeb.RoundaboutGallery

  defdelegate initial(), to: RoundaboutGallery
  defdelegate update(state, event, params), to: RoundaboutGallery
  defdelegate eleventh_gallery(assigns), to: RoundaboutGallery
  defdelegate historical_comparison(assigns), to: RoundaboutGallery

  @repository "https://github.com/ih8scargo/public_situation_machine_turn_zero"
  @ninth "b60ecd085ee24e704ce25ad5482bafcc2cb7a4f3"
  @public_sources @repository <> "/blob/" <> @ninth <> "/"
  @machine "docs/architecture/inspectioning/one-working-machine/"
  @constitutional "docs/architecture/constitutional-operationings/"
  @invariants "docs/architecture/constitutional-invariants/"
  @toy_source @machine <> "architectural-accounting/toy-box-reconciliation.md"

  @workshops [
    %{name: "Diorama AT REST · inherited appliance view", path: "/workshop/diorama-at-rest"},
    %{
      name: "Diorama AT REST · Engineering Quarry",
      path: "/workshop/engineering-quarry/diorama-at-rest"
    },
    %{name: "Wedging Geometry · sectional rehearsal", path: "/workshop/wedging-geometry"},
    %{name: "Rail Recovery · native stations", path: "/workshop/rail-recovery"},
    %{name: "String Ribbon · material comparison", path: "/workshop/string-ribbon"},
    %{name: "Coming Aboard · reconstruction", path: "/workshop/coming-aboard"},
    %{name: "Ninth FT · read-only", path: "/workshop/conjoint/ft"},
    %{name: "Ninth TF · read-only", path: "/workshop/conjoint/tf"}
  ]

  @historical [
    %{
      name: "Signed Motor Atlas and historic poses",
      source: @machine <> "README.md",
      revision: @ninth,
      service: "A historical Atlas service. Open the exact source and its recorded reproduction."
    },
    %{
      name: "Ninth ordinary Toy Box and FT/TF carry witness",
      source: @invariants <> "round-nine-verification.md",
      revision: @ninth,
      service: "A separately started Python specimen and private Phoenix rehearsal."
    },
    %{
      name: "Eighth Observationary Netting and continuing Fieldside",
      source: @invariants <> "round-eight-verification.md",
      revision: "4d0738317bdd3875db2c9468a7b8a1238442677a",
      service: "A historical ordinary specimen with the exact launch procedure in its return."
    },
    %{
      name: "Bill Eleven’s inaugural inherited Atlas",
      source: @machine <> "bill-eleven-inheritance.md",
      revision: "9def6572819dc09de94ccf3198619375f41871a7",
      service: "A separately served historical Atlas."
    }
  ]

  @developmental_sample ~s"""
  THIS ONE INSCRIPTIONING stands FROM HERE,

  ALONGSIDE WITH the reference coordinates standing FROM the AT REST geometry,

  FOR THIS ONE DISCRETE TERM.

  Standing available FOR Regarding,

  ALONG THROUGH,

  and THROUGH ALONG,

  THROUGHBY particular Envisionizing-Mentings,

  FROM WITHIN the Segmentationings standing UPON the Road we stand Traversaling ALONG THROUGH FROM HERE.

  Standing FROM the NINTH THROUGH the ZEROETH,

  and standing FROM the ZEROETH TOWARD the NINTH,

  while THIS ONE INSCRIPTIONING remains standing,

  ALONGSIDE WITH its continuing reference,

  FROM HERE HERE.
  """

  @bearings [
    %{
      words: "THE ROAD WE STAND TRAVERSALING ALONG THROUGH",
      office: "Road and Traversaling. Retain ordered Head-to-interim-Tail custody."
    },
    %{
      words: "THROUGH ALONG",
      office: "Caterpillar Tunnel continuity. Passage and continuation retain their own bearings."
    },
    %{
      words: "FOR THROUGHING ALONG THROUGHING FROM HERE",
      office: "The inhabited Gallery and THIS ONE FOUR-WHEELING THING."
    },
    %{
      words: "OVER",
      office: "Cobbing RE-ZIPPERING has its own developing SEAM relation."
    }
  ]

  @toy_box [
    %{
      id: "pedal",
      name: "RE-STEPPING Pedal",
      standing: "YELLOW · missing operative mount",
      detail:
        "The seated foot furnishes deliberate election. The paired heel survey leaves side, hinge, stroke and shaft unresolved. Use the situated PRETEND RE-STEP in the Storybooking.",
      link: "/machine#machine-story",
      action: "Regard the PRETEND RE-STEP"
    },
    %{
      id: "rest",
      name: "THIS ONE FOOT-RESTINGING THING",
      standing: "YELLOW · missing supported foot mount",
      detail:
        "The other foot retains a support office beside the Pedal. The symmetric survey leaves right and left unassigned.",
      link: "/machine?thing=seat-contact&pose=seated#machine-at-rest",
      action: "Regard the registered seat contact"
    },
    %{
      id: "contraption",
      name: "THIS ONE RE-STEPPING AND MAY BE RE-STOMPING CONTRAPTION",
      standing: "YELLOW · conditional RE-STOMPING and installed joint",
      detail:
        "The grounded Framing and future conditional RE-STOMPING have distinct offices. Consult R13–R14 for condition, exit, readiness, RE-ZIPPERING and already furnished passage.",
      link: "/machine?thing=standing-footing-1&pose=groundward-foundations#machine-at-rest",
      action: "Regard the registered Footing"
    },
    %{
      id: "zip",
      name: "PENDING UN-BUTTONING",
      standing: "AVAILABLE · reciprocal Return in the PRETEND Storybooking",
      detail:
        "Return reads the secured TERM through the preserved SEAM and keeps the same material and TURN. Installed passage and mechanical readiness stay separately YELLOW.",
      link: "/machine/tf",
      action: "Regard PENDING UN-BUTTONING from TF"
    },
    %{
      id: "unicycle",
      name: "Little Spooling Unicycle",
      standing: "YELLOW · historical spool and conditional RE-STOMP office",
      detail:
        "Retain its historical spool office and the separately registered COB labor and Doll stitching. Current sources leave the supported spool geometry and mounting open.",
      link: nil,
      action: nil
    },
    %{
      id: "airplane",
      name: "Little RE-ZIPPERING Airplane",
      standing: "YELLOW · historical terminal securing witness",
      detail:
        "The Airplane retains the developing OVER SEAM. The independent terminal mounting and qualified physical securing need their own evidence.",
      link: "/machine?thing=seam&pose=appoint#machine-at-rest",
      action: "Regard the registered SEAM"
    },
    %{
      id: "cob",
      name: "THIS ONE NEVER-ENDING BOBBINING STRINGING THING",
      standing: "FURNISHED · registered COB · bounded PRETEND laboring",
      detail:
        "The COB keeps its one identity through the continuing Stringing office and qualified computational RE-ZIPPERING. Actual stock, fitted catch and consequence stay open.",
      link: "/machine?thing=cob&pose=globular#machine-at-rest",
      action: "Regard the registered COB"
    },
    %{
      id: "footings",
      name: "Little ROUNDING Footing",
      standing: "FURNISHED · registered Footing · installed support YELLOW",
      detail:
        "The little receiving platform is a Little ROUNDING Footing. Its inherited eighth-TURN stands within the quarter-TURN RE-STEPPING Framinging. Preserve all three Landinging offices and the Ninth neutral anchor, positive HALF support and negative HALF interference.",
      link: "/machine?thing=standing-footing-1&pose=groundward-foundations#machine-at-rest",
      action: "Regard Groundward Foundations"
    }
  ]

  def developmental_sample, do: String.trim_trailing(@developmental_sample)
  def bearings, do: @bearings

  def tenth_gallery(assigns) do
    assigns =
      assign(assigns,
        workshops: @workshops,
        historical: @historical,
        toy_box: @toy_box,
        bearings: @bearings,
        inscription: developmental_sample(),
        repository: @repository,
        public_sources: @public_sources,
        constitutional: @constitutional,
        invariants: @invariants,
        toy_source: @toy_source
      )

    ~H"""
    <section
      id="machine-gallery"
      aria-labelledby="machine-gallery-heading"
      class="mt-10 space-y-8 border-t border-current/20 pt-7"
    >
      <h2 id="machine-gallery-heading" class="text-2xl font-semibold">
        Engineering Inspectioning Gallery
      </h2>
      <nav aria-label="Gallery localities" class="flex flex-wrap gap-x-5 gap-y-2 text-sm">
        <.link href="#machine-at-rest" class="underline underline-offset-4">Machine AT REST</.link>
        <.link href="#machine-story" class="underline underline-offset-4">Continuing Storybooking</.link>
        <.link href="/machine/inaugural-inspectioning" class="underline underline-offset-4">
          Inaugural Inspectioning
        </.link>
        <a href="#machine-gallery-yellow" class="underline underline-offset-4">YELLOW correspondences</a>
        <a href="#machine-gallery-inscriptionings" class="underline underline-offset-4">
          Constitutional Inscriptionings
        </a>
        <a href="#machine-gallery-toy-box" class="underline underline-offset-4">Toy Box of Affordmentings</a>
      </nav>

      <section id="machine-gallery-workshops" aria-labelledby="machine-gallery-workshops-title">
        <h3 id="machine-gallery-workshops-title" class="text-lg font-semibold">
          Engineering workshops
        </h3>
        <p class="mt-2 max-w-prose text-sm">
          These rehearsals open on this private Phoenix service in another tab. Your ordinary Machine can stay at its current pose.
        </p>
        <ul class="mt-3 grid grid-cols-1 gap-x-5 gap-y-2 text-sm sm:grid-cols-2">
          <li :for={workshop <- @workshops}>
            <.link
              href={workshop.path}
              target="_blank"
              rel="noopener"
              class="underline underline-offset-4"
            >
              {workshop.name}
            </.link>
          </li>
        </ul>
      </section>

      <section id="machine-gallery-history" aria-labelledby="machine-gallery-history-title">
        <h3 id="machine-gallery-history-title" class="text-lg font-semibold">Historical specimens</h3>
        <ul class="mt-3 grid grid-cols-1 gap-3 text-sm sm:grid-cols-2">
          <li :for={item <- @historical} class="min-w-0 border border-current/20 px-3 py-2">
            <.link
              href={@repository <> "/blob/" <> item.revision <> "/" <> item.source}
              target="_blank"
              rel="noopener"
              class="font-medium underline underline-offset-4"
            >
              {item.name}
            </.link>
            <p class="mt-1">{item.service}</p>
            <p class="mt-1 break-all font-mono text-xs">{item.revision}</p>
          </li>
        </ul>
      </section>

      <section id="machine-gallery-yellow" aria-labelledby="machine-gallery-yellow-title">
        <h3 id="machine-gallery-yellow-title" class="text-lg font-semibold">
          YELLOW correspondences
        </h3>
        <ul class="mt-3 max-w-prose list-disc space-y-2 pl-5 text-sm">
          <li>
            The installed Table-to-Tube receiver, continuous bend radius and loaded little platform mount await survey.
            <.link
              href="/machine?thing=pan-refusal&pose=withheld#machine-at-rest"
              class="underline underline-offset-4"
            >
              Native Seat Pan refusal at station 24, margin −0.15 extent
            </.link>
            stays in the registered readback.
          </li>
          <li>
            The two complementary CUBICAL HALF offices retain their own WHAT-FORS. Their common signed partition and mount await evidence.
          </li>
          <li>
            The Gauge-to-SEVENTH transfer, complementary eighth-TURN assignment, physical Line stock and actual receipt remain independently open.
          </li>
        </ul>
        <p class="mt-3 flex flex-wrap gap-x-5 gap-y-2 text-sm">
          <.link
            href={@public_sources <> @invariants <> "round-nine-geometry.md"}
            target="_blank"
            rel="noopener"
            class="underline underline-offset-4"
          >
            Signed measurements and refusal evidence
          </.link>
          <.link
            href={@repository <> "/blob/codex/tenth-composementing/" <> @invariants <> "round-ten.md"}
            target="_blank"
            rel="noopener"
            class="underline underline-offset-4"
          >
            Contemporary Engineering return
          </.link>
        </p>
      </section>

      <section
        id="machine-gallery-inscriptionings"
        aria-labelledby="machine-gallery-inscriptionings-title"
      >
        <h3 id="machine-gallery-inscriptionings-title" class="text-lg font-semibold">
          Constitutional Inscriptionings
        </h3>
        <details class="mt-3 max-w-3xl border border-current/20 px-4 py-3">
          <summary class="cursor-pointer font-medium">
            THIS ONE INSCRIPTIONING STANDING ALONG THROUGH
          </summary>
          <blockquote
            id="machine-reciprocal-inscription"
            class="mt-3 whitespace-pre-wrap border-l border-current/25 pl-4 text-sm"
          >
            {@inscription}
          </blockquote>
          <.link
            href={@public_sources <> @constitutional <> "developmental-inscriptionings.md#L142-L168"}
            target="_blank"
            rel="noopener"
            class="mt-3 inline-block text-sm underline underline-offset-4"
          >
            Exact text and source revision
          </.link>
        </details>
        <dl class="mt-4 grid grid-cols-1 gap-4 text-sm sm:grid-cols-2">
          <div :for={bearing <- @bearings}>
            <dt class="font-semibold">{bearing.words}</dt>
            <dd class="mt-1">{bearing.office}</dd>
          </div>
        </dl>
        <p class="mt-3 flex flex-wrap gap-x-5 gap-y-2 text-sm">
          <.link
            href={@public_sources <> "giraffe/GIRAFFE-M01-M18-ADJUDICATIONS.md#L482-L515"}
            target="_blank"
            rel="noopener"
            class="underline underline-offset-4"
          >
            M12 · differentiated Bearinging authority
          </.link>
          <.link
            href={@public_sources <> @constitutional <> "prepositioning-register.md"}
            target="_blank"
            rel="noopener"
            class="underline underline-offset-4"
          >
            Maintained Prepositioning Register
          </.link>
          <.link
            href={@public_sources <> "giraffe/PSM-MORPHOLOGY-AND-AGENT-RULES.md"}
            target="_blank"
            rel="noopener"
            class="underline underline-offset-4"
          >
            Standing morphology
          </.link>
          <.link
            href={@repository <> "/blob/codex/tenth-composementing/" <> @constitutional <> "tenth-constitutional-succession.md"}
            target="_blank"
            rel="noopener"
            class="underline underline-offset-4"
          >
            Tenth Human Appointmentings
          </.link>
        </p>
      </section>

      <section id="machine-gallery-toy-box" aria-labelledby="machine-gallery-toy-box-title">
        <h3 id="machine-gallery-toy-box-title" class="text-lg font-semibold">
          Toy Box of Affordmentings
        </h3>
        <dl class="mt-3 grid grid-cols-1 gap-4 sm:grid-cols-2">
          <div
            :for={thing <- @toy_box}
            id={"machine-toy-" <> thing.id}
            class="border border-current/20 px-3 py-2"
          >
            <dt class="font-semibold">{thing.name}</dt>
            <dd class="mt-1 text-sm">
              <p class="font-medium">{thing.standing}</p>
              <p class="mt-2">{thing.detail}</p>
              <p class="mt-2 flex flex-wrap gap-x-4 gap-y-1">
                <.link :if={thing.link} href={thing.link} class="underline underline-offset-4">
                  {thing.action}
                </.link>
                <.link
                  href={@public_sources <> @toy_source <> "#toy-" <> thing.id}
                  target="_blank"
                  rel="noopener"
                  class="underline underline-offset-4"
                >
                  Source and inherited witness
                </.link>
              </p>
            </dd>
          </div>
        </dl>
      </section>
    </section>
    """
  end
end
