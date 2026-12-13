# Read-only synthetic Card Motor comparison. Run from the exact executable's compiled checkout.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  CardMotor,
  CardRelationings,
  ClaspedSections,
  CollarRegistration,
  Computatorium,
  FurnishingSurface,
  InauguralComingAboard,
  NinthPerch,
  ResponsiveApproach,
  TheatreStanding,
  TransverseRegarding,
  TwoZeroLocalities,
  UpstandingRegarding
}

[out] = System.argv()
executable = "7da5cc0fc079b9426536b7c28b0c4153db8a8e10"
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
true = String.trim(head) == executable
holding = "independent in-memory atlas witness"

{:ok, seated} =
  CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{"holding" => holding})

prepare = fn state, turn, text, wanted ->
  {:ok, draft} =
    CardMotor.command(state, :ft, "ordinary_text", %{"turn" => to_string(turn), "text" => text})

  {:ok, square} = CardMotor.command(draft, :ft, "ordinary_square", %{"index" => 3})
  {square, FurnishingSurface.ordinary_proposal(square, wanted)}
end

issue = fn state, proposal ->
  attributes = %{
    "holding" => holding,
    "bearing" => proposal["bearing"],
    "token" => FurnishingSurface.token(state, proposal)
  }

  {:error, _} = CardMotor.command(state, :tf, "surface_open", attributes)
  {:ok, issued} = CardMotor.command(state, :ft, "surface_open", attributes)
  issued
end

{ready, proposal} = prepare.(seated, 0, "First synthetic TERM", 0)

waist =
  TransverseRegarding.waistband(Computatorium.reference(), ResponsiveApproach.initial(), proposal)

sections = proposal["wedgings"]
6 = length(sections)
4 = length(waist.squares)
indices = [0, 1, 4, "receiving"]

[0, 1, 4, nil] =
  Enum.map(waist.squares, fn corners ->
    Enum.find_index(sections, &(&1["corners"] == corners))
  end)

receiver = proposal["plane"]
last_sample = List.last(sections)
true = List.last(waist.squares) == receiver["corners"]
true = receiver["center"] == last_sample["center"]

corner_delta =
  Enum.zip_with(receiver["corners"], last_sample["corners"], fn p, q ->
    Enum.zip_with(p, q, &((&1 - &2) ** 2)) |> Enum.sum() |> :math.sqrt()
  end)
  |> Enum.max()

true = corner_delta > 1.0e-6

first = issue.(ready, proposal)
t1 = TheatreStanding.current_turn(first)
{ready_two, proposal_two} = prepare.(first, 1, "Second synthetic TERM", t1["bearing"] - 1.25)
second = issue.(ready_two, proposal_two)
t2 = TheatreStanding.current_turn(second)
turns = second["traversaling_purchase"]["turns"]
true = Enum.find(turns, &(&1["index"] == 1)) == t1

cup = fn turn, face ->
  CollarRegistration.acquired(turns, turn, face)["cupToCollar"]
end

first_cloth = cup.(t1, "A")
second_cloth = cup.(t2, "A")
b_cloth = cup.(t2, "B")
4 = length(first_cloth["purchases"])
4 = length(second_cloth["transported"])
true = second_cloth["inverseResidual"] < 1.0e-12

true =
  Enum.zip(second_cloth["transported"], b_cloth["transported"])
  |> Enum.all?(fn {a, b} ->
    CardRelationings.point(a, "B")
    |> Enum.zip_with(b, &abs(&1 - &2))
    |> Enum.max() < 1.0e-12
  end)

approach = ResponsiveApproach.restore(get_in(second, ["native", "A"]))
reference = UpstandingRegarding.source(second, approach)
initial = UpstandingRegarding.initial()
a = UpstandingRegarding.read(reference, initial)
bmode = UpstandingRegarding.apply(reference, initial, "grip", %{"token" => reference["token"]})
b = UpstandingRegarding.read(reference, bmode)
returned = UpstandingRegarding.apply(reference, bmode, "return", %{})
return_read = UpstandingRegarding.read(reference, returned)
true = Map.delete(a, "events") == Map.delete(return_read, "events")
true = a["identity"] == b["identity"]
nil = a["pin"]["actualMount"]
nil = a["tail"]["fittedSupport"]
true = b["inverseResidual"] < 1.0e-11

scene = AtRestScene.read()
points = Map.new(scene.things, &{&1.id, &1})
computering = TwoZeroLocalities.read("computering", "A", seated)
nil = computering.real_real.point
valve = ClaspedSections.valve()
nil = valve.installed_actuation

doors =
  Enum.map(ResponsiveApproach.source()["doors"], fn door ->
    id = door["id"]
    room = ResponsiveApproach.rooming(id)

    %{
      id: id,
      threshold: room["thresholdSource"],
      floor: room["floorSource"],
      locative_pocket_count: length(InauguralComingAboard.pockets(id))
    }
  end)

packet = %{
  executable: executable,
  geometry: scene.geometry_revision,
  synthetic_in_memory: true,
  waistband: %{
    source: waist.sources.sections,
    centers_a: Enum.map(sections, & &1["center"]),
    centers_b: Enum.map(sections, &CardRelationings.point(&1["center"], "B")),
    square_source_indices: indices,
    squares_a: waist.squares,
    squares_b:
      Enum.map(waist.squares, fn corners ->
        Enum.map(corners, &CardRelationings.point(&1, "B"))
      end),
    adjacent_index_intervals: [[0, 1], [1, 4], [4, "receiving"]],
    sample_5_shared_center: true,
    sample_5_corners_a: last_sample["corners"],
    sample_5_max_corner_delta: corner_delta,
    mounted_cloth_to_cob_to_wedging: nil
  },
  cloth: %{
    source: first_cloth["sailclothSource"],
    native_a: first_cloth["purchases"],
    first_a: first_cloth["transported"],
    second_a: second_cloth["transported"],
    second_b: b_cloth["transported"],
    turn_indices: [t1["index"], t2["index"]],
    relative_bearing: second_cloth["signedDegrees"] - first_cloth["signedDegrees"],
    rigid_inverse_residual: second_cloth["inverseResidual"],
    approach_normals_a: [first_cloth["approach"], second_cloth["approach"]],
    installed_valve: valve.installed_actuation
  },
  regard: %{
    geometric_pin_a: a["pin"]["presented"],
    geometric_pin_b: b["pin"]["presented"],
    exact_ab_return: true,
    source_identity_held: true,
    chart_inverse_residual: b["inverseResidual"],
    actual_mount: a["pin"]["actualMount"],
    fitted_support: a["tail"]["fittedSupport"],
    prior_turn_held: true,
    ninth_a: NinthPerch.origin(),
    ninth_b: CardRelationings.point(NinthPerch.origin(), "B")
  },
  computering: computering,
  pointing: Map.take(points["pointingable"], [:source, :origin, :standing]),
  doors: doors
}

File.write!(out, Jason.encode!(packet, pretty: true) <> "\n")
