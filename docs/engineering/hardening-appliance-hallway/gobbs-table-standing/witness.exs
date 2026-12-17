# Run on the candidate with MIX_ENV=test mix run --no-start witness.exs EARLINE_WITNESS BILL_JSON.
# First generate BILL_JSON with the signed Bill and Earline witnesses linked from README.md.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  AtRestStorybooking,
  CardMotor,
  CardRelationings,
  CardThreshold,
  FurnishingSurface,
  ResponsiveApproach,
  SituatedCamera,
  TheatreStanding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

[earline_source, bill_path] = System.argv()
{_, binds} = Code.eval_file(earline_source)
bill = bill_path |> File.read!() |> Jason.decode!()
held = Keyword.fetch!(binds, :sixth)
opened = Keyword.fetch!(binds, :fifth)
turn = TheatreStanding.current_turn(held)
receipt = turn["reciprocalSuccession"]
opening = TheatreStanding.current_turn(opened)["reciprocalSuccession"]["fifth"]["purchase"]
sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
reference = SituatedCamera.tamping_reference(held, sources, turn["ship"])
square = SituatedCamera.tamping_comparison(reference, "square", "A")
{:ok, "tamp"} = SituatedCamera.tamping_step(reference, "square", "away")
tamp = SituatedCamera.tamping_comparison(reference, "tamp", "A")
back = SituatedCamera.tamping_comparison(reference, "tamp", "B")
a = square.material_section
b = back.material_section
table = a.table_projection

true = a == tamp.material_section
true = a.phase == "retained" and a.turn == 6 and a.opening == 5
true = a.pinning == receipt["pinning"]
true = a.ordered_four == opening["four"]
true = b.ordered_four == Enum.map(a.ordered_four, &CardRelationings.point(&1, "B"))
true = table.opening_material == opening["openingMaterial"]
true = table.opening_occasion == opening["establishedAt"] and table.opening_occasion == 19
true = b.table_projection.opening_material == table.opening_material
true = b.table_projection.inverse == table.inverse
true = b.table_projection.presentation != table.presentation

true =
  table.fifth == bill["structural_fifth"] and table.fifth == FurnishingSurface.geometry(0).fifth

true = norm(sub(table.receiver.center, bill["center"])) < 1.0e-9
true = abs(table.receiver.separation - bill["structural_fifth_gap"]) < 1.0e-9
plane = turn["plane"]
[u, v, depth] = CardThreshold.chart(table.fifth, plane["center"], plane["basis"])
recovered = CardThreshold.resolve([u, v, depth], plane["center"], plane["basis"])
flattened = CardThreshold.resolve([u, v, 0], plane["center"], plane["basis"])
true = norm(sub(recovered, table.fifth)) < 1.0e-9
true = norm(sub(flattened, table.fifth)) > 2
true = table.inverse.table_residual < 1.0e-9 and table.inverse.zero_residual < 1.0e-9
[6, 3, -2] = table.from
[[6, 3, -2], [6, 4, -2]] = table.bodily.chord
[[363, 303], [363, 255]] = table.presentation.standing
true = table.screen.readable.parameter > 0 and not table.screen.readable.inside
true = Enum.all?(table.screen.apertures, &(&1.parameter > 0 and not &1.inside))
true = a.ninth.centered_incidence.inside and not a.ninth.direct_facing
nil = a.fifth_point
nil = a.issued_cut
nil = a.second_yt_contact
nil = back.joint

foreign = put_in(sources, ["pointingable", Access.key(:source)], "foreign synthetic source")
nil = SituatedCamera.tamping_reference(held, foreign, turn["ship"]).material
nil = SituatedCamera.tamping_reference(held, sources, "foreign synthetic holding").material

wrong_phase =
  update_in(held, ["traversaling_purchase", "turns", Access.at(-1)], fn t ->
    put_in(t, ~w(reciprocalSuccession fifth phase), "prospective")
  end)

nil = SituatedCamera.tamping_reference(wrong_phase, sources, turn["ship"]).material

pose = ResponsiveApproach.restore(get_in(held, ~w(native A)))
pointer = ResponsiveApproach.command(pose, "point", %{"x" => 180, "y" => 250})
pointed = put_in(held, ~w(native A), pointer)
read = SituatedCamera.tamping_reference(pointed, sources, turn["ship"]).material["A"]
true = read.table_projection == table
true = read.tip_comparison != a.tip_comparison
^turn = TheatreStanding.current_turn(pointed)

# The ordinary working Table is filed by the same existing writer as the
# authored piece. Read that exact placement through the existing Card view.
ordinary_table = held["piece"]["ordinaryTable"]
true = ordinary_table == opened["piece"]["ordinaryTable"]
true = held["piece"] == hd(held["versions"])
true = held["piece"]["id"] == receipt["material"]
true = ordinary_table["table"] != table.from

ordinary_screen =
  Map.new(~w(A B), fn chart ->
    following = AtRestStorybooking.following(held, chart)

    [pivot | _] =
      screen =
      CardMotor.project([following.pivot | following.table], chart, CardMotor.view(held, chart))

    true = length(screen) == length(following.table) + 1
    {chart, %{pivot: pivot, outline: tl(screen)}}
  end)

true = ordinary_screen["A"] != ordinary_screen["B"]

{:ok, "square"} = SituatedCamera.tamping_step(reference, "tamp", "toward")
^square = SituatedCamera.tamping_comparison(reference, "square", "A")

File.write!(
  System.fetch_env!("PSM_TABLE_EVIDENCE"),
  Jason.encode!(
    %{
      table: table,
      turn: a.turn,
      phase: a.phase,
      opening: a.opening,
      ninth: a.ninth,
      exact_return: true,
      foreign_holding_refused: true,
      foreign_pointingable_refused: true,
      prospective_phase_refused: true,
      moved_leading_tip_kept_table: true,
      receiver_depth: depth,
      flattened_displacement: norm(sub(flattened, table.fifth)),
      ordinary_table: Map.take(ordinary_table, ~w(door table tableSource)),
      ordinary_screen: ordinary_screen,
      material_fifth: a.fifth_point,
      issued_cut: a.issued_cut,
      second_yt_contact: a.second_yt_contact
    },
    pretty: true
  ) <> "\n"
)
