# Run at the immutable CR-167 seal: MIX_ENV=test mix run --no-start --no-compile.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestBodilySection,
  AtRestTableGauge,
  CardMotor,
  CardRelationings,
  CardThreshold,
  CollarRegistration,
  Computatorium,
  ConstitutionalAlignment,
  FurnishingSurface,
  GroundwardUpstanding,
  OriginatingStanding,
  TheatreStanding,
  TraversalingPurchase
}

{commit, 0} = System.cmd("git", ["rev-parse", "HEAD"])
ref = String.trim(commit)
true = ref == "03e356429609ce12a2f623da522b338eae709c64"

cards = CardMotor.initial()
proposal = FurnishingSurface.ordinary_proposal(cards)
fields = ~w(xtToXt xtTowardYt ytToXt ytTowardYt pinning pocket)

collar =
  Map.new(~w(A B), fn chart ->
    value =
      CollarRegistration.prospective(proposal, ConstitutionalAlignment.read(cards, chart), chart)

    {chart, Map.take(value, fields)}
  end)

nil = TheatreStanding.current_turn(cards)
medium = TraversalingPurchase.medium()
section = AtRestBodilySection.read()
half_sections = CardThreshold.source()["seam"]["halfSections"]

IO.puts(
  Jason.encode!(%{
    seal: ref,
    turn: TheatreStanding.current_turn(cards),
    collar: collar,
    extent_basis: proposal["plane"]["basis"],
    calibration: GroundwardUpstanding.calibration(),
    half_sections:
      Enum.with_index(half_sections, 1)
      |> Enum.map(fn {row, i} ->
        %{number: i, path: row["path"]}
      end),
    body: Map.take(medium, ~w(zero groundward seat sacral hips eye soundCup)),
    bodily: Map.take(section, [:foot, :seat, :a, :down, :b, :pointing, :feet, :inverse_residual]),
    chart_marks:
      Enum.map([[0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1]], &CardRelationings.point(&1, "B")),
    gauge: AtRestTableGauge.gauge(),
    directions: Computatorium.axes(),
    historical_body: OriginatingStanding.read() |> Map.take(~w(charts pointing))
  })
)
