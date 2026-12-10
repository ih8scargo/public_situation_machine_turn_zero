alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardThreshold,
  EmbodiedRegarding,
  FurnishingSurface,
  HeadTailRegistration,
  InscriptionResolution,
  RibbonSection,
  TheatreStanding,
  TwoArrows
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [norm: 1, sub: 2]

prepare = fn text ->
  {:ok, cards} =
    CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{
      "holding" => "synthetic-thirty-second"
    })

  point = %{
    "action" => "point",
    "along" => 0,
    "pivot" => 25,
    "address" => [0, 0],
    "occasion" => FurnishingSurface.ordinary_occasion(cards)
  }

  {:ok, cards} = CardMotor.command(cards, :ft, "ordinary_regarding", point)
  {:ok, cards} = CardMotor.command(cards, :ft, "ordinary_text", %{"text" => text, "turn" => "0"})
  {:ok, cards} = CardMotor.command(cards, :ft, "ordinary_square", %{"index" => 3})
  proposal = FurnishingSurface.ordinary_proposal(cards)
  {cards, proposal, FurnishingSurface.road_registration(proposal)}
end

{cards, proposal, road} = prepare.("T")
{_, alternative, alternative_road} = prepare.("TT")
body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
receiver = proposal["plane"]
head = RibbonSection.head(receiver["center"], body["eye"])
tail = HeadTailRegistration.read(proposal, road, nil)
section = RibbonSection.section(road)
historical = InscriptionResolution.leading_cage()
paths = CardThreshold.source()["paths"]
arrows = TwoArrows.prepare(proposal, road, nil)

registration = %{
  source: "43154fc113b062e0dcaadbbd5cb883493f8f7f95",
  authored: %{
    draft: proposal["draftDigest"],
    text: "T",
    region: proposal["region"],
    readiness: FurnishingSurface.ordinary_ready?(cards, proposal),
    turn: TheatreStanding.current_turn(cards),
    material: cards["piece"]
  },
  road:
    Map.take(road, ~w(identity source registration developed chord path fromFrame receivingFrame addresses interval fraction)),
  carrier: Map.merge(RibbonSection.identity(road), %{
    width: norm(sub(hd(historical["native"]["ribbon"]) |> hd(),
      List.last(historical["native"]["ribbon"]) |> hd())),
    thickness: tail["carrier"]["thickness"],
    native: Map.take(section["native"], ~w(from toward ribbon centerline leadingToe trailingToe)),
    original: Map.take(historical["native"], ~w(from toward ribbon centerline leadingToe trailingToe)),
    atRestChart: Map.take(body, ~w(seat sacral hips eye light cross))
  }),
  issue: Map.take(head,
    ~w(bodilyOrigin cageSource voiceSource opening openingCenter voiceTerminus voiceToOpeningResidual
    capRimMargins capSignedDepths sourceInverseResidual needle projectioningRay eyeRay proposedVoiceTransform)),
  preparedTail: Map.take(tail, ~w(authority tail receiving acquisition)),
  separateArrows: Map.take(arrows, ~w(head tail landingDown)),
  provenance: %{
    nativeQuarter: hd(paths["c-seam-quarter"]),
    voice: hd(paths["c-voice"]),
    textChangeControl: %{
      alternative: "TT",
      distinctDraft: alternative["draftDigest"] != proposal["draftDigest"],
      sameRoadDigest: alternative_road["registration"] == road["registration"],
      samePath: alternative_road["path"] == road["path"],
      sameLength: alternative_road["developed"] == road["developed"]
    }
  }
}

IO.puts(Jason.encode!(registration, pretty: true))
