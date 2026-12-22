# Read exact successor with mix run --no-start --no-compile from its checkout.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestBodilySection, AtRestOnOn, AtRestRecursive, AtRestScene,
  AtRestWedgingNeedle, CardMotor, CardThreshold, Computatorium, EmbodiedRegarding, ProjectioningManifold, ResponsiveApproach,
  TransverseRegarding, TraversalingPurchase
}
alias PublicSituationMachineTurnZero.Workshop.WedgingGeometry

sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
cards = CardMotor.initial()
atlas = AtRestRecursive.atlas(sources, cards)
ref = Computatorium.reference()
reliable = ProjectioningManifold.reliable()
body = AtRestBodilySection.read()
eye = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
parts = [body.cob, eye["hips"]["left"], eye["hips"]["right"], eye["sacral"]]
bar =
  Map.new([0, 1, -1, 5, -5], fn step ->
    v = TransverseRegarding.move_section(ref, %{bar_scan: step}, parts)
    return = TransverseRegarding.move_section(ref, %{bar_scan: -step}, v.points)
    {Integer.to_string(step), %{signed: v, same_opposite_control: return.points}}
  end)
wall =
  Map.new([{0,0},{1,1},{-1,-1},{1,-1}], fn {left,right} ->
    {"#{left}/#{right}",
      AtRestOnOn.wall_registration(ref, left, right, reliable["here"]["corners"], eye["eye"]["origin"])}
  end)
pairs =
  Map.new(~w(same next previous), fn layout ->
    value = WedgingGeometry.pair(WedgingGeometry.pair_defaults(0,layout))
    {layout, Map.take(value, ~w(parameters upper_bay clearance within_reserved curvature_measurements contact_distance inheritance))}
  end)
waist = AtRestBodilySection.waistband()
[pocket | _] = CardThreshold.source()["pockets"]
receiver = CardThreshold.pocket_reference(pocket,[0,0],"A")
optical = EmbodiedRegarding.receiving(pocket,[0,0],0,"A","monitorPlane")
flat = TransverseRegarding.prospective_incidence(waist, ResponsiveApproach.initial(),
  %{"opticalPurchase"=>optical,"plane"=>%{"center"=>receiver["point"],"basis"=>pocket["basis"]}}, eye, "A")
result = %{
  macaroni: atlas.macaroni, flat_net: flat, waist: Map.take(waist, [:squares, :fold]),
  current_wedge: AtRestWedgingNeedle.wedge(),
  crossing: sources["projectioning-crossing"].registration,
  corners: Map.take(reliable, ~w(here monitor staging historical)),
  posture: Map.take(eye, ~w(seat hips hipSections hipRegistration sacral eye light)),
  hinge: Map.take(ref, [:bar,:seam]),
  body: body, seat_source: Map.take(TraversalingPurchase.medium(),~w(seat hips sacral)),
  bar: %{order: ["COB standing", "native left", "native right", "sacral"],
    transform: bar, paired_wall: wall},
  workshop_pairs: pairs
}
File.write!(System.fetch_env!("CR173_W_NATIVE"), Jason.encode!(result, pretty: true))
