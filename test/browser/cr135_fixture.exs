defmodule CR135Fixture do
  @moduledoc """
  Optional CR-130 synthetic fixture read, before the next TURN.
  No identities, grants, File contents or authority leave the fixture.
  """
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestScene,
    AtRestSeatBack,
    CardRelationings,
    CardThreshold,
    EmbodiedRegarding,
    FurnishingSurface,
    HelicalNext,
    InscriptionResolution,
    ProjectioningManifold,
    ResponsiveApproach,
    RibbonSection,
    SameMaterialSource,
    SeatedSection,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Workshop.SnailBody

  def write!(current, output) do
    {receipt, a, b} = original = current.()
    %{issuing: issuing, receiving: receiving, mounted: nil} = receipt
    %{turn: 1, chart: "A"} = issuing
    %{turn: 0, chart: "B", acquired_tail: nil} = receiving
    true = issuing.provenance != receiving.provenance
    nil = TheatreStanding.current_turn(b)
    %{turn: turn, binding: binding} = SameMaterialSource.read(a)
    prior = turn["reciprocalSuccession"]
    plan = FurnishingSurface.ordinary_proposal(b)
    true = plan["from"] == 0 and plan["draftDigest"] == receipt.receiving_term
    true = binding.term == prior["authoredMarks"]["revision"]
    ledger = FurnishingSurface.read(b)["authoredMarks"]
    true = ledger["revision"] == plan["draftDigest"]
    left = standing(a, issuing, prior["road"], prior["authoredMarks"])
    right = standing(b, receiving, FurnishingSurface.road_registration(plan), ledger)
    true = left.term != right.term and left.order != right.order
    reference = HelicalNext.reference().roundabout
    # Signed sources are checked again after the read. A lost scope cannot publish.
    ^original = current.()

    File.write!(
      output,
      Jason.encode!(
        %{
          a: left,
          b: right,
          chart: CardRelationings.source()["chart"],
          shared: receipt.purchase,
          gallery: Enum.map(reference.spatial, & &1.a),
          snail: SnailBody.reference_arc(),
          mounted: nil,
          visitingRail: nil,
          seamTriangle: nil,
          source: "CR-130 isolated pair before successor · CR-135"
        },
        pretty: true
      ) <> "\n"
    )
  end

  defp standing(cards, side, road, ledger) do
    %{extent: extent} = SameMaterialSource.reserve(ledger)
    # Use the same sampling as the actual registered first cap, across all
    # 25 civic intervals. These are not the Human's variable-length marks.
    cages =
      InscriptionResolution.transport(road["path"], road["developed"], 2, road["projection"])
      |> InscriptionResolution.cages(road["fromFrame"]["basis"])

    true = hd(cages) == RibbonSection.section(road)
    true = Enum.map(cages, & &1["id"]) == road["addresses"]

    rim = fn c ->
      [entry, exit | _] = c["native"]["faces"]

      %{
        id: c["id"],
        letter: c["letter"],
        word: c["word"],
        interval: c["interval"],
        entry: entry,
        exit: exit,
        material: c["native"]["materialFace"]
      }
    end

    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    back = AtRestSeatBack.read(cards, sources)
    pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
    proposal = FurnishingSurface.ordinary_proposal(cards)

    regional =
      FurnishingSurface.ordinary_resolution(
        proposal,
        FurnishingSurface.road_registration(proposal)
      )

    body = EmbodiedRegarding.read(pose.human_pivot, pose.seated_plane, nil, "A")
    seated = SeatedSection.read(cards, proposal, regional, body)
    raw = &CardRelationings.native_point(&1, side.chart)
    path = fn points -> Enum.map(points, raw) end
    # Local source in each aperture. No personally acquired Rail is present.
    rail = HelicalNext.reference().roundabout.rail

    triangles =
      Map.new(seated["wedgings"], fn w ->
        {w["office"], Enum.map(w["comparison"], & &1["A"])}
      end)

    %{
      chart: side.chart,
      turn: side.turn,
      phase: side.phase,
      term: ledger["revision"],
      order: Enum.map(ledger["marks"], & &1["address"]),
      extent: extent,
      cob: sources["bodily-cob"].origin,
      here: raw.(side.here),
      ground: raw.(side.seams.groundward),
      reliable: ProjectioningManifold.reliable()["here"]["corners"],
      screen: path.(side.screen),
      seventh: path.(side.section),
      squares: Enum.map(side.squares, path),
      seat: back.wedgings,
      triangles: triangles,
      mouth: Enum.take(hd(CardThreshold.source()["paths"]["c-cage"]), 4),
      road: Map.take(road, ~w(path bearing developed fromFrame receivingFrame)),
      cages: Enum.map(cages, rim),
      rail: rail,
      presented: Map.take(side, [:chart, :here, :screen, :section])
    }
  end
end
