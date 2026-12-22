import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint,
  AtRestEmbodying,
  AtRestRestep,
  AtRestScene,
  BoundedStageOne,
  AtRestStorybooking,
  CardMotor,
  CardRelationings,
  CardThreshold,
  CivicInstrument,
  Computatorium,
  FurnishingSurface,
  HeadTailRegistration,
  HelicalNext,
  InauguralComingAboard,
  Opening,
  ProjectioningLaw,
  ResponsiveApproach,
  SeatEqualization,
  TheatreStanding,
  TraversalingPurchase
}

[archive, output] = System.argv()
%{"fresh_synthetic_restep" => filed} = archive |> File.read!() |> Jason.decode!()
head = filed["acquired_head"]
tail = filed["acquired_tail"]
receiver = filed["acquired_receiver"]

purchase =
  HeadTailRegistration.signed_purchase(tail["direction"], receiver["toward"], receiver["axis"])

cards = CardMotor.initial()
baseline = :erlang.term_to_binary(cards)
assert TheatreStanding.current_turn(cards) == nil
assert {:error, _} = CardMotor.command(cards, :ft, "surface_open", %{})
assert {:error, _} = AtRestRestep.sweep(nil, cards, "personal", %{}, %{})
assert {:error, _} = ProjectioningLaw.horn_release(%{}, %{"already_rolled" => true})
seated = SeatEqualization.command(cards, "take_seat")
puffed = SeatEqualization.command(seated, "puff_seat")
assert SeatEqualization.read(puffed)["equalized"]
assert TheatreStanding.current_turn(puffed) == nil
assert {:error, _} = AtRestRestep.sweep(nil, puffed, "personal", %{}, %{})

move = fn state, action, input ->
  {:ok, result} =
    CardMotor.command(state, :ft, action, Map.put(input, "holding", "gallery-guard"))

  result
end

door = InauguralComingAboard.prepared()
[_, pocket | _] = InauguralComingAboard.pockets(door)

{:ok, lock} =
  InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

draft =
  cards
  |> move.("inaugural_seat", %{})
  |> move.("inaugural_within", %{"direction" => 1})
  |> move.("inaugural_rooming", %{"door" => door})
  |> move.("inaugural_confirm", %{"lock" => lock})
  |> move.("ordinary_aboard", %{})
  |> move.("ordinary_text", %{
    "text" => "A repeated A · same signed File",
    "turn" => "0",
    "draft_source" => %{
      "path" => ["bounded-comparison"],
      "descriptor" => %{"id" => "xxv-groundward", "revision" => "synthetic-comparison"}
    }
  })
  |> move.("ordinary_square", %{"index" => 3})

prepared =
  move.(draft, "ordinary_regarding", %{
    "occasion" => FurnishingSurface.ordinary_occasion(draft),
    "action" => "point",
    "along" => 0,
    "pivot" => 0
  })

proposal = FurnishingSurface.ordinary_proposal(prepared)
assert FurnishingSurface.ordinary_ready?(prepared, proposal)
unseated = SeatEqualization.command(prepared, "leave_seat")
refute FurnishingSurface.ordinary_ready?(unseated, proposal)
token = FurnishingSurface.token(prepared, proposal)

assert {:error, _} =
         CardMotor.command(unseated, :ft, "surface_open", %{
           "holding" => "gallery-guard",
           "token" => token
         })

assert {:error, _} =
         CardMotor.command(prepared, :ft, "surface_open", %{
           "holding" => "gallery-guard",
           "token" => "foreign-ordinary-election"
         })

assert TheatreStanding.current_turn(prepared) == nil
assert TheatreStanding.current_turn(unseated) == nil
assert :erlang.term_to_binary(cards) == baseline

source = CardThreshold.source()
medium = TraversalingPurchase.medium()
world = Computatorium.native_world()
registered = Computatorium.registration()
helix = HelicalNext.reference()
embodying = AtRestEmbodying.read(cards)

stock =
  for id <- ["cb:table", "cb:seat", "cb:monitor", "cb:glass"],
      into: %{},
      do: {id, world["stock"][id]["bounds"]}

scene = AtRestScene.read()
things = Map.new(scene.things, &{&1.id, &1})

context =
  BoundedStageOne.context(
    String.duplicate("0", 40),
    scene.geometry_revision,
    "test",
    %{turn: 0},
    cards
  )

references = %{folder: nil, file: nil, acquired_file: nil}

sections =
  Map.new(["A", "B"], fn chart ->
    {chart,
     AtRestConjoint.read(cards, things, chart, references, helix, context).tupleship.curved_leaves}
  end)

out = %{
  build: "145c5d81d9ade6d46987c4893b3da9cc84d216b0",
  sections: sections,
  body: Map.take(medium, ~w(groundward zero seat sacral hips eye)),
  stick: get_in(medium, ["machinePiece", "fittings", "human-bearing"]),
  little_stick:
    elem(Opening.bearing(%{"yaw" => 0, "pitch" => 0, "extension" => 1, "length" => 1}), 1),
  macaroni_ends:
    CivicInstrument.source()["card"]["paths"] |> hd() |> then(&[hd(&1), List.last(&1)]),
  bellows:
    Enum.map(source["bellows"], &Map.take(&1, ~w(index basis reference section opening sight))),
  fixed_post: world["fixed"]["post"],
  world_eight: world["eight"],
  stock: stock,
  table_datums: Map.take(registered.optics, [:finished_table, :structural_table]),
  axes: Computatorium.axes(),
  coil:
    Map.take(helix, [
      :source,
      :groundward,
      :next_pitch,
      :station_step,
      :stations,
      :courses,
      :mounted_wheel
    ]),
  lily: embodying.lily,
  lily_charts: Map.new(embodying.charts, fn {chart, row} -> {chart, row.lily_endpoints} end),
  prepared_five:
    Map.new(["A", "B"], fn chart -> {chart, AtRestStorybooking.following(cards, chart)} end),
  purchased: %{
    head: head,
    tail: tail,
    receiver: receiver,
    signed: purchase,
    term: filed["term"],
    increment: filed["debit_on_reciprocal_read"]
  },
  guards: %{
    unseated_after_ready_refusal: true,
    absent_lock_refusal: true,
    absent_and_foreign_election_refused: true,
    duplicate_material_roll_refused: true,
    centering_cannot_spend_turn: true,
    seating_and_puff_only_turn: SeatEqualization.read(puffed)["turn"],
    all_comparison_turns: 0,
    same_baseline: true
  }
}

Enum.zip_with(
  CardRelationings.native_point(out.prepared_five["B"].fifth, "B"),
  out.prepared_five["A"].fifth,
  fn a, b -> assert_in_delta a, b, 1.0e-10 end
)

File.write!(output, Jason.encode!(out))
