alias PublicSituationMachineTurnZero.Architecture.{
  ApplianceShell,
  AtRestScene,
  CardMotor,
  CardRelationings,
  ClosingFraming,
  Computatorium,
  ConjointDiorama,
  OrdinaryFraming,
  TerminalBearinging,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Workshop.{MaterialRibbon, RailRecovery, RoomToyBox}

to_b = &CardRelationings.point(&1, "B")
to_a = &CardRelationings.native_point(&1, "B")
near? = fn a, b -> MaterialRibbon.norm(MaterialRibbon.sub(a, b)) < 1.0e-12 end

pair = fn a ->
  b = to_b.(a)
  true = near?.(to_a.(b), a)
  %{a: a, b: b}
end

scene = AtRestScene.read()
shell = ApplianceShell.read(scene)
world = Computatorium.native_world()
native_rail = for s <- shell.line.rail, do: Map.merge(s, pair.(s.point))
theatre = for s <- TheatreStanding.stations(), do: Map.merge(s, pair.(s["point"]))

registered_ids =
  ~w(rail seat seated-human table working-seam transverse-bar projectioning-cross
                    projectioning-crossing ninth-perch reciprocal-five six here seat-back waistband gallery-floor)

things =
  for id <- registered_ids, thing = shell.things[id], into: %{} do
    {id, %{source: thing.source, origin: pair.(thing.origin)}}
  end

card_fields =
  ~w(id title object office ordinal register returnTo source standing filing probeInterval
     profile profileAuthority permanentStockLength anchoredTurnIndex boundary affordments)

cards =
  for n <- [0, 1, 3, 6] do
    card = shell.cards[to_string(n)]

    %{
      shell: Map.put(card, :signed, pair.(card.origin)),
      ordinary_a: Map.take(CardMotor.face(n, "A"), card_fields),
      ordinary_b: Map.take(CardMotor.face(n, "B"), card_fields)
    }
  end

toy = RoomToyBox.new()
model = RoomToyBox.model(toy)
wanted = ~w(room:zero-one room:inner-u room:body-bearing)

pieces =
  for p <- model.pieces, p.id in wanted do
    Map.take(p, [:id, :source_identity, :material_office, :attachment, :evidence, :yellow])
    |> Map.put(:line_ends, Enum.map(p.lines, &[hd(&1), List.last(&1)]))
  end

two = Enum.find(model.stands, &(&1.id == "TWO"))
five = Enum.find(model.stands, &(&1.id == "FIVE"))

view_direction = fn stand ->
  MaterialRibbon.unit(MaterialRibbon.sub(stand.target, stand.point))
end

true = near?.(view_direction.(two), MaterialRibbon.scale(view_direction.(five), -1))
toy_stands = Enum.filter(model.stands, &(&1.id in ~w(TWO FIVE SIX)))

{:error, :preceding_hold_required} = RoomToyBox.change(toy, toy.revision, {:pin, 2})
{:ok, elected_toy} = RoomToyBox.change(toy, toy.revision, {:select, "room:zero-one"})
{:error, :stale} = RoomToyBox.change(elected_toy, toy.revision, {:view, "reciprocal"})

{:ok, returned_toy} =
  RoomToyBox.change(elected_toy, elected_toy.revision, {:select, toy.selected})

true = returned_toy.selected == toy.selected
true = toy.events == []
true = Enum.all?(returned_toy.events, &(&1.acquired_delta == 0))
true = RoomToyBox.model(returned_toy).pieces == model.pieces

before_frame = ConjointDiorama.framing([], "A")
candidate = %{"floor" => before_frame.floor, "ceiling" => before_frame.ceiling}
compare = fn f, side -> ConjointDiorama.framing([%{"index" => 1, "wholeFraming" => f}], side) end
before_frame = compare.(Map.put(candidate, "standing", "prepared"), "A")

shifted = %{
  "floor" => before_frame.floor,
  "ceiling" => MaterialRibbon.add(before_frame.ceiling, [0, 0.01, 0]),
  "standing" => "acquired"
}

before_frame = compare.(shifted, "A")
after_a = compare.(Map.put(candidate, "standing", "acquired"), "A")
after_b = compare.(Map.put(candidate, "standing", "acquired"), "B")
true = near?.(after_a.floor, before_frame.ceiling)
true = near?.(after_a.floor, to_a.(after_b.floor))
true = near?.(after_a.ceiling, to_a.(after_b.ceiling))
true = before_frame.camera == after_a.camera

offices = ClosingFraming.offices()
[_, old, new, _] = offices
true = Enum.all?(old.a.corners, fn p -> Enum.any?(new.a.corners, &near?.(&1, p)) end)
true = Enum.all?(old.b.corners, fn p -> Enum.any?(new.b.corners, &near?.(&1, p)) end)
true = old.a.normal == MaterialRibbon.scale(new.a.normal, -1)
true = old.b.normal == MaterialRibbon.scale(new.b.normal, -1)

empty = CardMotor.initial()
{:error, denied} = OrdinaryFraming.inspect(empty, "inspection-fixture")
nil = TerminalBearinging.read(empty)
rail_trial = RailRecovery.model()

result = %{
  source_geometry: scene.geometry_revision,
  chart: shell.chart,
  fixed_zero_one: Enum.map(world["fixed"]["zero_one"], pair),
  shell_cards: cards,
  shell_things: things,
  rail: %{vertical: native_rail, theatre: theatre, theatre_links: shell.line.chain},
  toy_box: %{
    pieces: pieces,
    stands: toy_stands,
    reciprocal_view_directions: %{two: view_direction.(two), five: view_direction.(five)},
    return_selection: returned_toy.selected,
    source_pieces_preserved: true,
    out_of_order_refused: true,
    stale_refused: true,
    events: Enum.map(returned_toy.events, &Map.take(&1, [:kind, :scope, :acquired_delta]))
  },
  rail_recovery_trial: %{
    letters: length(rail_trial.letters),
    source_to_gallery: rail_trial.source_to_gallery,
    constitutional_handedness: rail_trial.constitutional_handedness
  },
  ceiling_floor: %{
    offices: offices,
    before: Map.take(before_frame, [:floor, :ceiling, :camera]),
    successor_comparison: %{
      a: Map.take(after_a, [:floor, :ceiling, :camera]),
      b: Map.take(after_b, [:floor, :ceiling, :camera])
    },
    prepared_and_shifted_refused: true,
    receipt: nil,
    ordinary_empty_refusal: denied,
    terminal_transport: nil
  }
}

IO.puts(Jason.encode!(result))
