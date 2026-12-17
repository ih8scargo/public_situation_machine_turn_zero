# Run MIX_ENV=test mix run --no-start witness.exs EARLINE_WITNESS (linked in README.md).
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  CardMotor,
  CardRelationings,
  FurnishingSurface,
  ResponsiveApproach,
  SeventhStaging,
  SituatedCamera,
  TheatreStanding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

{_, context} = Code.eval_file(hd(System.argv()))
before = Keyword.fetch!(context, :second)
fixture = Keyword.fetch!(context, :fixture)
prior = TheatreStanding.current_turn(before)
holding = prior["ship"]
authored = prior["reciprocalSuccession"]

command = fn cards, operation, params ->
  CardMotor.command(cards, :ft, operation, Map.put(params, "holding", holding))
end

{:ok, appointed} = command.(before, "appoint_needle_from", %{"preceding" => prior["index"]})
^prior = TheatreStanding.current_turn(appointed)
pose = ResponsiveApproach.restore(get_in(appointed, ~w(native A)))
sources = Map.new(AtRestScene.read().things, &{&1.id, &1})

rows =
  for station <- [-1, 1] do
    regarding = %{pose | bar_scan: station}
    token = SeventhStaging.token(appointed, regarding)

    {:ok, staged} =
      command.(appointed, "stage_seventh", %{"token" => token, "regarding" => regarding})

    ^prior = TheatreStanding.current_turn(staged)
    stage = SeventhStaging.current(staged)
    draft = fixture.draft.(staged, "Signed same-Needle SEVENTH synthetic assembly", 2)
    plan = FurnishingSurface.ordinary_proposal(draft)
    confirm = %{"token" => FurnishingSurface.token(draft, plan), "regarding" => regarding}
    {:error, _} = command.(draft, "surface_open", Map.put(confirm, "staging", "foreign"))

    {:ok, held} =
      command.(draft, "surface_open", Map.put(confirm, "staging", SeventhStaging.id(stage)))

    turn = TheatreStanding.current_turn(held)
    3 = turn["index"]
    receipt = turn["reciprocalSuccession"]
    true = authored["headTail"]["tail"] == receipt["headTail"]["tail"]
    true = receipt["pinning"] == authored["headTail"]["tail"]["point"]
    true = receipt["authoredHead"] != authored["authoredHead"]
    true = receipt["needleFrom"]["appointment"] == appointed["needle_from"]

    view = SituatedCamera.tamping_reference(held, sources, holding)
    square = SituatedCamera.tamping_comparison(view, "square", "A")
    {:ok, "tamp"} = SituatedCamera.tamping_step(view, "square", "away")
    tamp = SituatedCamera.tamping_comparison(view, "tamp", "A")
    {:ok, "square"} = SituatedCamera.tamping_step(view, "tamp", "toward")
    ^square = SituatedCamera.tamping_comparison(view, "square", "A")
    across = SituatedCamera.tamping_comparison(view, "tamp", "B")
    a = square.material_section.seventh_assembly
    b = across.material_section.seventh_assembly
    true = a == tamp.material_section.seventh_assembly
    true = a.material == b.material
    true = a.authored_head == b.authored_head
    true = a.needle["occasion"] == b.needle["occasion"]
    true = a.needle["pinning"] == receipt["pinning"]
    true = a.needle["shaft"] == appointed["needle_from"]["nativeShaft"]
    true = b.needle["shaft"] == Enum.map(a.needle["shaft"], &CardRelationings.point(&1, "B"))
    true = a.preceding_head == Map.put(authored["authoredHead"], "turn", 2)
    true = a.stage.filed.station == station and a.stage.carried_fraction == 0
    true = a.stage.filed.fraction == 0.2
    0 = a.seam["distinctContacts"]
    0 = a.bar["distinctContacts"]
    true = abs(a.seam["nearest"].residual - b.seam["nearest"].residual) < 1.0e-9

    for {one, other} <- Enum.zip(a.ordered_opening, b.ordered_opening) do
      true = norm(sub(one.point, CardRelationings.native_point(other.point, "B"))) < 1.0e-9
    end

    true = Enum.all?(Map.values(a.issued), &is_nil/1)

    bad =
      update_in(
        held,
        ["traversaling_purchase", "turns", Access.at(-1)],
        &put_in(&1, ~w(reciprocalSuccession needleFrom occasion), 1)
      )

    nil = SituatedCamera.tamping_reference(bad, sources, holding).material
    nil = SituatedCamera.tamping_reference(held, sources, "foreign synthetic holding").material
    persisted = held |> Jason.encode!() |> Jason.decode!()

    ^a =
      SituatedCamera.tamping_reference(persisted, sources, holding).material["A"].seventh_assembly

    %{
      station: station,
      fold: stage["foldDegrees"],
      native_line_contacts: get_in(stage, ~w(readings A seam nativeFold distinctContacts)),
      prospective_miss: get_in(stage, ["readings", "A", "seam", "prospectiveNearest", :residual]),
      carried: a.stage.carried_fraction,
      staged: a.stage.filed.fraction,
      seam: a.seam,
      bar: a.bar,
      opening: a.ordered_opening,
      issued: a.issued,
      exact_return: true,
      changed_head: true,
      complete_tail_preserved: true,
      exact_needle_retained: true,
      persisted: true
    }
  end

new_draft = fixture.draft.(appointed, "Separate synthetic elected aperture", 2)

{:ok, elected} =
  command.(new_draft, "ordinary_regarding", %{
    "occasion" => FurnishingSurface.ordinary_occasion(new_draft),
    "action" => "point",
    "along" => 0,
    "address" => [0.125, -0.25],
    "pivot" => 9
  })

^prior = TheatreStanding.current_turn(elected)
new_plan = FurnishingSurface.ordinary_proposal(elected)

{:ok, acquired} =
  command.(elected, "surface_open", %{"token" => FurnishingSurface.token(elected, new_plan)})

new_turn = TheatreStanding.current_turn(acquired)
%{"office" => "new-aperture", "pin" => pin} = new_turn["succession"]
true = pin == authored["headTail"]["tail"]["point"]
true = new_turn["plane"] != prior["plane"]
new_receipt = new_turn["reciprocalSuccession"]
true = new_receipt["needleFrom"]["appointment"] == appointed["needle_from"]
true = new_receipt["authoredHead"] != authored["authoredHead"]

output = %{
  continued: rows,
  elected: %{
    turn: new_turn["index"],
    aperture_office: new_turn["succession"]["office"],
    address: new_turn["address"],
    prior_pin_preserved: true,
    same_needle_reference: true,
    confirmed_after_election: true
  }
}

File.write!(
  System.fetch_env!("PSM_ASSEMBLY_EVIDENCE"),
  Jason.encode!(output, pretty: true) <> "\n"
)
