defmodule PublicSituationMachineTurnZero.Architecture.OperativeAtRest do
  @moduledoc "Immutable AT REST geometry and elective native-basis readback for the ordinary aperture."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestSensory,
    ApplianceShell,
    AtRestConjoint,
    AtRestOnOn,
    AtRestScene,
    AtRestWedgingNeedle,
    CageCensus,
    CardMotor,
    CardRelationings,
    ClaspedSections,
    ConjointDiorama,
    EncompassingCards,
    HelicalNext,
    InscriptionResolution,
    NinthPerch,
    ProjectioningLaw,
    SeatEqualization,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.SnailBody
  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  @basis_sources ~w(bodily-cob seat working-seam transverse-bar ninth-perch)

  # Installation holds only owner-independent stock. The LiveView still reads each
  # Holding, authored TURN and receiver from its own current authoritative context.
  def prepare(build) do
    scene = AtRestScene.read()

    sources = Map.new(scene.things, &{&1.id, &1})
    perch = NinthPerch.read()
    body = TraversalingPurchase.medium()
    helical = HelicalNext.reference()
    references = AtRestConjoint.reference_reads(helical.roundabout, perch)

    census =
      Map.take(
        CageCensus.summary(),
        ~w(sourceDigest bounds addresses localFaces interiorInterfaces boundaryFaces geometrySource missing)
      )

    cell = CageCensus.resolve("EIGHT/0/0/0")

    %{
      build: build,
      scene: scene,
      sources: sources,
      card_reference: EncompassingCards.reference(sources, body),
      json: Jason.encode!(scene),
      census: census,
      at_rest_undulation: AtRestSensory.phase(census, cell, CardMotor.initial()),
      invariant_basis: %{
        bar: AtRestOnOn.instrument(sources),
        body: body,
        needle: AtRestWedgingNeedle.read(scene, perch),
        arc: SnailBody.reference_arc(),
        letter: InscriptionResolution.curved_cage("inscription-letter-18"),
        cell: cell,
        helical: Map.put(helical, :conjoint_references, references),
        horn_trials: ProjectioningLaw.horn_trials()
      }
    }
  end

  def shell(%{build: build, scene: scene}) do
    key = {__MODULE__, :appliance_shell, build, scene.geometry_revision}

    case :persistent_term.get(key, :absent) do
      :absent ->
        :global.trans({key, self()}, fn ->
          case :persistent_term.get(key, :absent) do
            :absent ->
              shell = ApplianceShell.read(scene)
              :persistent_term.put(key, shell)
              shell

            shell ->
              shell
          end
        end)

      shell ->
        shell
    end
  end

  def eligible?(id), do: id in @basis_sources

  def basis(%{scene: scene, sources: sources, invariant_basis: invariant}, id, chart)
      when id in @basis_sources and chart in ["A", "B"] do
    %{bar: bar, body: body, needle: needle, arc: arc, letter: letter, cell: cell} = invariant
    thing = sources[id]
    station = Enum.at(arc.samples, 96)
    [from, toward] = bar.bar.endpoints
    cage = letter["native"]

    %{
      chart: chart,
      source: thing.source,
      geometry: scene.geometry_revision,
      reference: signed(thing.origin, chart),
      # The lower embodied pivot, R62 purchase and optical Bar retain their own
      # bases. Their source relations do not supply a shared mounted hinge.
      gimbalizing: %{
        source: "continuing-relationings.json#/pivot/lower",
        reference_source: "TraversalingPurchase.medium/0#/sacral",
        sacral: signed(body["sacral"], chart),
        native: body["gimbalizing"]
      },
      pittoning: %{
        source: "docs/architecture/geometry/cubical-construction-2026-11-15.md",
        office: "The cursor furnishes WHERE. The succeeding origin requires actual Landinging.",
        pinning: "PINNING remains separately appointed."
      },
      piton: bar.piton,
      on_on: %{
        source: bar.bar.source,
        from: signed(from, chart),
        through: signed(bar.bar.center, chart),
        toward: signed(toward, chart),
        axis: sub(CardRelationings.point(toward, chart), CardRelationings.point(from, chart)),
        extent: norm(sub(toward, from)),
        held_reference: signed(bar.from_here, chart),
        station_limit: bar.limit,
        finite_eye: bar.eye,
        independent_light: bar.light
      },
      needle: %{
        source: "AtRestWedgingNeedle.read/2",
        from: signed(needle.pocket_center.point.a, chart),
        toward: signed(needle.localities.finite.point.a, chart),
        address: needle.localities.finite.address,
        direct_extent: needle.distances.finite,
        full_two_extent: needle.distances.full_two,
        finite_incidence: Map.take(needle.localities.finite, [:eye, :light]),
        mounted_transfer: nil
      },
      letter: %{
        id: letter["id"],
        glyph: letter["letter"],
        source: letter["source"],
        frame: "Letter-local",
        interval: letter["interval"],
        from: cage["from"],
        toward: cage["toward"],
        faces: cage["faces"]
      },
      coil: %{
        id: arc.version,
        source: "SnailBody.reference_arc/0",
        frame: "Snail-local",
        samples: length(arc.samples),
        developed_extent: arc.length,
        station: 96,
        point: station.point,
        tangent: station.tangent
      },
      cell: %{id: cell["id"], center: signed(cell["center"], chart), faces: cell["faces"]},
      helical: HelicalNext.regarding(invariant.helical, chart),
      mounted_junction: nil
    }
  end

  # The appointed seated engagement is an ordered read of native offices.
  # The authorized physical operation and any new receipt stay with their native producers.
  def seated_groundward(cards, native_phase, chart) do
    seat = SeatEqualization.read(cards)
    refs = ClaspedSections.references()
    pan = seat["airCourse"]["seatPan"]

    %{
      authority: "docs/correspondencing/gobbs-seated-pittoning-un-clasping-addendum.md",
      posture: ConjointDiorama.valve(cards),
      ordinary_phase: native_phase,
      originating: "XT TO XT",
      taking_the_seat: "XT TOWARD YT FROM HERE",
      needle: "YT TOWARD YT FROM HERE",
      seat: %{
        taken: seat["taken"],
        puffed: seat["puffed"],
        source: "SeatEqualization.read/1",
        pan: Enum.map(pan, &signed(&1, chart)),
        downward_engagement: nil
      },
      mixing: %{
        source: "ClaspedSections.references/0",
        axle: signed(refs["Pan axle underside"], chart),
        valve: signed(refs["Valve site"], chart),
        floor: signed(refs["Gallery Floor (native trial)"], chart),
        authorization: "Grounding.ordinary_resources/6",
        mounted_clearance: nil
      },
      computers: %{
        source: "giraffe/PSM-MORPHOLOGY-AND-AGENT-RULES.md",
        real_real: "THIS ONE REAL REAL TERRESTRIAL COMPUTER FROM HERE",
        real_pretend: "THIS ONE REAL PRETEND TERRESTRIAL COMPUTER FROM HERE",
        pretend_pretend: "THIS ONE PRETEND PRETEND TERRESTRIAL COMPUTER FROM HERE"
      }
    }
  end

  defp signed(point, chart) do
    regarded = CardRelationings.point(point, chart)

    %{a: point, regarded: regarded, inverse: CardRelationings.native_point(regarded, chart)}
  end
end
