# Run with MIX_ENV=test mix run --no-start <absolute path to native.exs>
# in an exact checkout of 93b55e5f68ff60c9950417eb110e2a65b72e90a0.
alias PublicSituationMachineTurnZero.Architecture.{
  AnchoredProjectioning,
  AtRestStagePlate,
  CardMotor,
  Computatorium,
  FurnishingSurface,
  InscriptionResolution,
  ResponsiveApproach,
  TheatreStanding,
  TransverseRegarding
}

cards = CardMotor.initial()
proposal = FurnishingSurface.ordinary_proposal(cards)
road = FurnishingSurface.road_registration(proposal)

transported =
  InscriptionResolution.transport(road["path"], road["developed"], 2, road["projection"])

cages = InscriptionResolution.cages(transported, road["fromFrame"]["basis"])
civic = InscriptionResolution.curved_cages()
trial_chart = AnchoredProjectioning.lettering_chart(road["path"], 0.5)

trial_cages =
  InscriptionResolution.transport(road["path"], road["developed"], 2, trial_chart)
  |> InscriptionResolution.cages(road["fromFrame"]["basis"])

true = Enum.map(cages, & &1["native"]) == Enum.map(trial_cages, & &1["native"])
true = Enum.at(cages, 11)["projection"] != Enum.at(trial_cages, 11)["projection"]
reference = Computatorium.reference()
pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))

elect = fn state, lock, station ->
  state
  |> ResponsiveApproach.command("curvature-lock", %{"reference" => lock})
  |> ResponsiveApproach.command("bar-regarding", %{"station" => Integer.to_string(station)})
end

neutral = elect.(pose, "from", 0)
push = elect.(neutral, "from", 1)
pull = elect.(neutral, "toward", -1)
limit = TransverseRegarding.limit()
^neutral = elect.(push, "from", 0)
^neutral = elect.(pull, "from", 0)
^neutral = elect.(neutral, "from", limit + 1)
^neutral = elect.(neutral, "from", -limit - 1)

cob = fn selected -> Enum.map([false, true], &ResponsiveApproach.cob_base(selected, &1)) end
true = cob.(neutral) == cob.(push) and cob.(neutral) == cob.(pull)

curves =
  for {name, lock, station} <- [
        {"neutral", "from", 0},
        {"push", "from", 1},
        {"pull", "toward", -1}
      ],
      into: %{} do
    selected = elect.(neutral, lock, station)

    {name,
     Map.new(~w(A B), &{&1, TransverseRegarding.locked_curve(reference, selected, proposal, &1)})}
  end

25 = length(cages)
25 = length(Enum.uniq_by(cages, & &1["id"]))
true = Enum.map(civic, & &1["id"]) == Enum.map(cages, & &1["id"])

for {_, chart_curves} <- curves, {_, curve} <- chart_curves do
  true = curve.approaching == Enum.reverse(curve.returning)
  true = abs(curve.road.source_length - curve.road.unscrolled - curve.road.re_rolled) < 1.0e-10
end

IO.puts(
  Jason.encode!(%{
    source_revision: "93b55e5f68ff60c9950417eb110e2a65b72e90a0",
    scope:
      "Pure initial native fixture. No owner, consent, actual input, material write or acquisition.",
    turn: TheatreStanding.current_turn(cards),
    source_antecedent: proposal["from"],
    term: proposal["draftDigest"],
    neutral_marks: Map.new(~w(A B), &{&1, AtRestStagePlate.marks(cards, &1)}),
    zero_cages:
      Enum.map([11, 16], &InscriptionResolution.curved_cage("inscription-letter-#{&1}")),
    limits: %{scan: limit},
    command_readback: %{
      neutral: neutral.bar_scan,
      push: push.bar_scan,
      pull: pull.bar_scan,
      exact_neutral_restore: true,
      out_of_range_refused: [-limit - 1, limit + 1],
      cob_held: cob.(neutral)
    },
    table: FurnishingSurface.ordinary_table(cards),
    seam: reference.seam,
    road: Map.take(road, ~w(developed fromFrame receivingFrame registration)),
    letter_ids: Enum.map(cages, & &1["id"]),
    civic: Enum.slice(civic, 10..12),
    ordinary: Enum.slice(cages, 10..12),
    detached_projection: %{
      fraction: 0.5,
      chart: trial_chart,
      cages: Enum.slice(trial_cages, 10..12)
    },
    curves: curves
  })
)
