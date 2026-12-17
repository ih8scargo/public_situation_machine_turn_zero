# Run against the restarted private fixture after the browser has filed TURN 2.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  AtRestScene,
  CardRelationings,
  HelicalNext,
  SituatedCamera,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Grounding
alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

true = AtRestRestep.synthetic?()
Code.require_file(hd(System.argv()))
fixture = System.fetch_env!("PSM_CR109_FIXTURE_FILE") |> File.read!() |> Jason.decode!()

login = fn key ->
  "cr058-harbor-" <> _ = profile = Map.fetch!(fixture, key)

  {:ok, token} =
    CoStewardingProfile.authenticate(profile, "synthetic-private-passphrase",
      preserve_standing: true
    )

  token
end

owner = login.("successor")
{:ok, saved} = Grounding.read(owner)
cards = saved["cardMotor"]
holding = saved["folder"]["id"]
expected = [saved["scope"], saved["revision"], cards["sequence"]]
%{"A" => origin_a, "B" => origin_b} = Grounding.zeroth_issuing(owner, holding, cards, expected)
[] = Map.keys(Grounding.zeroth_issuing(login.("visitor"), holding, cards, expected))

[] =
  Map.keys(
    Grounding.zeroth_issuing(owner, holding, cards, List.update_at(expected, 1, &(&1 - 1)))
  )

true = origin_a.originating_file == origin_b.originating_file
1 = origin_a.originating_file.turn
2 = origin_a.current_file.turn

sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
view = SituatedCamera.tamping_reference(cards, sources, holding)
a = view.material["A"].seventh_assembly
b = view.material["B"].seventh_assembly
receipt = TheatreStanding.current_turn(cards)["reciprocalSuccession"]
binding = receipt["ribbonSection"]
^binding = a.finite_road_section.binding
^binding = b.finite_road_section.binding
true = binding["roadRegistration"] == a.road["registration"]
true = a.needle["occasion"] == origin_a.needle_occasion
nil = receipt["needleFrom"]["fittedContact"]

for {one, other} <-
      Enum.zip(a.finite_road_section.ribbon_edges, b.finite_road_section.ribbon_edges) do
  true = Enum.map(one.points, &CardRelationings.point(&1, "B")) == other.points
end

signed = %{source: origin_a, comparison: a.finite_road_section}
false = signed.comparison.binding["developedInterval"] == [0, 0.01]
helical = HelicalNext.reference()
nil = helical.opening.mounted_boundary
nil = helical.mounted_wheel
nil = helical.gauge_station_binding
{:error, onward} = HelicalNext.onward(cards)

bill =
  for {chart, assembly} <- [{"A", a}, {"B", b}], into: %{} do
    %{tip_patch: nil, traversaling_subarc: nil, material_four: nil, second_yt: nil} =
      assembly.issued

    # A File and Road comparison are present. Bill's first operand is the issued occurrence.
    {:error, refusal} =
      Bill.SeventhQualification.check(assembly.issued.tip_patch, nil, nil, chart)

    :missing_issuing_source = refusal

    {:error, tone} = Bill.SeventhQualification.closure_tone(nil, nil, MapSet.new())
    :missing_completed_closure_or_elected_tone = tone
    {chart, %{passage: refusal, tone: tone}}
  end

edge_readings = fn edge ->
  %{
    opening: edge.ordered_opening,
    seam: edge.seam["nearest"].residual,
    bar: edge.bar["nearest"].residual
  }
end

output = %{
  bill: bill,
  source: signed.source,
  binding: signed.comparison.binding,
  ribbon_edges: Enum.map(signed.comparison.ribbon_edges, edge_readings),
  filed_road: %{
    seam: a.seam["nearest"].residual,
    bar: a.bar["nearest"].residual,
    opening: a.ordered_opening,
    stage: a.stage
  },
  helical: %{source: helical.source, prepared: helical.courses.prepared, onward: onward},
  held: a.issued
}

File.write!(
  System.fetch_env!("PSM_ASSEMBLY_EVIDENCE"),
  Jason.encode!(output, pretty: true) <> "\n"
)
