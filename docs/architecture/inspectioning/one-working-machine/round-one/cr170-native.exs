alias PublicSituationMachineTurnZero.Architecture.{
  AtRestWedgingNeedle,
  CardMotor,
  CardRelationings,
  ConjointZero,
  EighteenthFiling,
  HelicalNext,
  InscriptionResolution,
  NinthPerch,
  ProjectioningLaw,
  TheatreStanding,
  TraversalingPurchase
}

{revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
seal = String.trim(revision)
true = seal == "03e356429609ce12a2f623da522b338eae709c64"
cards = CardMotor.initial()
nil = TheatreStanding.current_turn(cards)
perch = NinthPerch.read()
{:ok, filing} = EighteenthFiling.fetch()

zeros =
  for side <- ["A", "B"], into: %{} do
    data =
      ConjointZero.regard(
        TraversalingPurchase.medium(),
        HelicalNext.reference(),
        perch,
        %{folder: nil},
        nil,
        side
      )

    {side, Map.take(data, [:lower, :upper, :signed_resolution, :directed_invariance])}
  end

cages =
  Enum.map(InscriptionResolution.curved_cages(), fn row ->
    update_in(row["native"], &Map.drop(&1, ~w(faces ribbon materialFace)))
    |> Map.delete("projection")
  end)

law = ProjectioningLaw.read(%{opened_yt_toward_yt: nil})

IO.puts(
  Jason.encode!(%{
    seal: seal,
    turn: TheatreStanding.current_turn(cards),
    cages: cages,
    law: law,
    integrated: Tuple.to_list(ProjectioningLaw.require_integrated(law)),
    relation_trial: Map.drop(InscriptionResolution.model(), ["letters"]),
    chart:
      Enum.map([[0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1]], &CardRelationings.point(&1, "B")),
    wedge: AtRestWedgingNeedle.wedge(),
    apron: filing["folding"],
    canopy: filing["canopy"]["staging"]["apron"],
    things: Map.take(filing["things"], ~w(eye human bar here-square axle zero)),
    zeros: zeros,
    perch: Map.take(perch, [:origin, :optics])
  })
)
