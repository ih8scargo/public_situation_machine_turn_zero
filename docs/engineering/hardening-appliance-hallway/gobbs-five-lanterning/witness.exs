# Run in the existing isolated CR-143 synthetic profile.
{_, bindings} =
  Code.eval_file("docs/engineering/hardening-appliance-hallway/gobbs-retained-fifth/witness.exs")

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  CardRelationings,
  ResponsiveApproach,
  SituatedCamera,
  TheatreStanding
}

held = Keyword.fetch!(bindings, :held)
holding = Keyword.fetch!(bindings, :holding)
turn = TheatreStanding.current_turn(held)
receipt = turn["reciprocalSuccession"]
sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
pose = ResponsiveApproach.restore(get_in(held, ["native", "A"]))

pointed =
  put_in(
    held,
    ["native", "A"],
    ResponsiveApproach.command(pose, "point", %{"x" => 180, "y" => 250})
  )

reference = SituatedCamera.tamping_reference(pointed, sources, holding)
{:ok, "tamp"} = SituatedCamera.tamping_step(reference, "square", "away")
{:error, _} = SituatedCamera.tamping_step(reference, "tamp", "away")
{:ok, "square"} = SituatedCamera.tamping_step(reference, "tamp", "toward")
square = SituatedCamera.tamping_comparison(reference, "square", "A")
tamp = SituatedCamera.tamping_comparison(reference, "tamp", "A")
back = SituatedCamera.tamping_comparison(reference, "tamp", "B")
a = square.material_section
b = back.material_section

true = a == tamp.material_section
true = a.turn == 2 and a.opening == 1 and a.phase == "retained"
true = a.needle_occasion == receipt["needleFrom"]["occasion"]
true = a.pinning == receipt["pinning"]
true = a.ordered_four == receipt["fifth"]["purchase"]["four"]
true = b.ordered_four == Enum.map(a.ordered_four, &CardRelationings.point(&1, "B"))
true = a.tip_comparison.distance > 0
true = b.tip_comparison.tip == CardRelationings.point(a.tip_comparison.tip, "B")
true = square.independent_camera.camera == tamp.independent_camera.camera
true = a.ninth.centered_incidence.inside and not a.ninth.direct_facing
true = b.ninth.centered_incidence.inside and not b.ninth.direct_facing
nil = a.fifth_point
nil = a.issued_cut
nil = a.second_yt_contact
nil = back.joint

# Reject a coordinate-preserving substitution of the signed Needle occurrence.
foreign =
  update_in(held, ["traversaling_purchase", "turns", Access.at(-1)], fn t ->
    put_in(t, ~w(reciprocalSuccession needleFrom occasion), 1)
  end)

nil = SituatedCamera.tamping_reference(foreign, sources, holding).material
nil = SituatedCamera.tamping_reference(held, sources, "foreign synthetic holding").material
^turn = TheatreStanding.current_turn(pointed)

File.write!(
  System.fetch_env!("PSM_FIVE_EVIDENCE"),
  Jason.encode!(
    %{
      build: System.fetch_env!("THIRTIETH_EXPECT_BUILD"),
      turn: a.turn,
      opening: a.opening,
      needleOccasion: a.needle_occasion,
      fourA: a.ordered_four,
      fourB: b.ordered_four,
      clothA: a.collar_cloth,
      pinningA: a.pinning,
      xtTowardYtA: a.xt_toward_yt,
      secondYTReferenceA: a.second_yt_reference,
      tipComparisonA: a.tip_comparison,
      centeredUVA: a.ninth.centered_incidence.uv,
      centeredUVB: b.ninth.centered_incidence.uv,
      normalResidualA: a.ninth.normal_residual,
      normalResidualB: b.ninth.normal_residual,
      tableCameraA: square.independent_camera.camera,
      materialFifth: a.fifth_point,
      issuedCut: a.issued_cut,
      secondYTContact: a.second_yt_contact,
      syntheticStaleSourceRefused: true,
      exactPreparedReturn: square == SituatedCamera.tamping_comparison(reference, "square", "A")
    },
    pretty: true
  ) <> "\n"
)
