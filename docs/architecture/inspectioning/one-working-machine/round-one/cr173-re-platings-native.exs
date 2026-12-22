alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CollarRegistration,
  ConstitutionalAlignment,
  FurnishingSurface,
  TraversalingPurchase
}

alias PublicSituationMachineTurnZero.Workshop.WedgingGeometry

elbows =
  Map.new(~w(same next previous), fn layout ->
    pair = WedgingGeometry.pair(WedgingGeometry.pair_defaults(0, layout))

    courses =
      Map.new(~w(ordinary up_over), fn name ->
        course = pair[name]
        97 = length(course.centerline)
        true = Enum.all?(course.rings, &(length(&1) == 12))
        {name, Map.take(course, [:centerline, :entrance, :return, :length])}
      end)

    record =
      Map.take(pair, ~w(clearance contact_distance curvature_measurements within_reserved))
      |> Map.put("courses", courses)

    {layout, record}
  end)

true = elbows["previous"]["clearance"] < 0
true = elbows["same"]["clearance"] > 0.002
true = elbows["next"]["clearance"] > 0.002

medium = TraversalingPurchase.medium()
true = is_map(medium["tongue"])
cloth = Map.new(~w(A B), &{&1, CollarRegistration.sail_cloth(&1)})

cards = CardMotor.initial()
proposal = FurnishingSurface.ordinary_proposal(cards)

collars =
  Map.new(~w(A B), fn face ->
    alignment = ConstitutionalAlignment.read(cards, face)
    {face, CollarRegistration.prospective(proposal, alignment, face)}
  end)

IO.puts(
  Jason.encode!(%{
    elbows: elbows,
    cloth: cloth,
    cup: medium["soundCup"],
    collars: collars,
    theatre: Enum.map(WedgingGeometry.outline(), &Tuple.to_list/1)
  })
)
