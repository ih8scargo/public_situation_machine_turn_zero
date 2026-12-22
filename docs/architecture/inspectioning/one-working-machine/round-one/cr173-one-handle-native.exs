alias PublicSituationMachineTurnZero.Architecture.{
  AnchoredProjectioning,
  CardMotor,
  CardRelationings,
  ClaspedSections,
  Computatorium,
  FurnishingSurface,
  InscriptionResolution,
  ResponsiveApproach,
  TheatreStanding,
  TransverseRegarding
}

cards = CardMotor.initial()
nil = TheatreStanding.current_turn(cards)
proposal = FurnishingSurface.ordinary_proposal(cards)
reference = Computatorium.reference()
original = ResponsiveApproach.initial()

lock_and_scan = fn lock, scan ->
  original
  |> ResponsiveApproach.command("curvature-lock", %{"reference" => lock})
  |> ResponsiveApproach.command("bar-regarding", %{"station" => to_string(scan)})
end

push = lock_and_scan.("from", 1)
pull = lock_and_scan.("toward", -1)
returned_push = ResponsiveApproach.command(push, "return", %{})
returned_pull = ResponsiveApproach.command(pull, "return", %{})
true = original == returned_push
true = original == returned_pull

addresses = Enum.map([11, 12, 13, 14, 16], &"inscription-letter-#{&1}")
cages = Enum.map(addresses, &InscriptionResolution.curved_cage/1)

readback = fn pose ->
  a = TransverseRegarding.locked_curve(reference, pose, proposal, "A")
  b = TransverseRegarding.locked_curve(reference, pose, proposal, "B")
  true = Enum.map(a.approaching, &CardRelationings.point(&1, "B")) == b.approaching
  true = Enum.reverse(a.approaching) == a.returning

  # The native Cage producer is evaluated on the prepared Bar curve for a
  # detached same-identity control. No authored letter or acquired road is filed.
  chart = AnchoredProjectioning.lettering_chart(a.approaching, a.road.fraction)
  projection = InscriptionResolution.transport(a.approaching, a.road.source_length, 8, chart)
  rendered = InscriptionResolution.cages(projection, nil)
  selected = Enum.filter(rendered, &(&1["id"] in addresses))
  true = Enum.map(selected, & &1["id"]) == addresses

  grip = TransverseRegarding.move_section(reference, pose, []).grip

  %{
    A: a,
    B: b,
    grip: grip,
    COB: Enum.map([false, true], &ResponsiveApproach.cob_base(pose, &1)),
    chart: chart,
    selected: selected
  }
end

neutral = readback.(original)
push_read = readback.(push)
pull_read = readback.(pull)
true = neutral == readback.(returned_push)
true = neutral == readback.(returned_pull)
true = push_read[:COB] == pull_read[:COB]
true = neutral[:COB] == push_read[:COB]
valve = ClaspedSections.valve()

IO.puts(
  Jason.encode!(%{
    native: cages,
    neutral: neutral,
    push: push_read,
    pull: pull_read,
    valve: %{outline: valve.flap.outline, route: valve.route},
    exact_return: true,
    current_turn: TheatreStanding.current_turn(cards)
  })
)
