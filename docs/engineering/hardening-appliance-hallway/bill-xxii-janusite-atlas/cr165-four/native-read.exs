alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint,
  AtRestScene,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  AtRestRestep,
  RibbonSection,
  SeatEqualization,
  TheatreMotor,
  TheatreStanding,
  TraversalingPurchase,
  EmbodiedRegarding,
  ReceivedHailing,
  HelicalNext
}

{ref, 0} = System.cmd("git", ["rev-parse", "HEAD"])
executable = String.trim(ref)
true = executable in ~w(49f52f94eb436fd78af469b7065ecb4fcd606fae)
cards = CardMotor.initial()
scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})

context =
  BoundedStageOne.context(
    executable,
    scene.geometry_revision,
    "cr164-ground-read-only",
    %{turn: 0},
    cards
  )

read = fn local_cards, chart ->
  AtRestConjoint.read(
    local_cards,
    sources,
    chart,
    %{folder: nil, file: nil},
    HelicalNext.reference(),
    context
  )
end

medium = TraversalingPurchase.medium()
fittings = medium["machinePiece"]["fittings"]
native_eye = CardMotor.source()["pairedEyes"]
body = Map.new(~w(A B), fn chart -> {chart, EmbodiedRegarding.read(0, "monitorPlane", nil, chart)} end)
tuples = Map.new(~w(A B), fn chart -> {chart, read.(cards, chart).tupleship} end)
cage = tuples["A"].cage_ray.cage
head = RibbonSection.head([5.498361316135508, 1.63, -0.9558861958891294], nil)

courses =
  Map.new([{"A", :ft}, {"B", :tf}], fn {chart, actor} ->
    {rows, _} =
      Enum.map_reduce(0..9, CardMotor.initial(), fn n, state ->
        view = CardMotor.view(state, chart)
        true = view.card["ordinal"] == n
        step = CardMotor.command(state, actor, "next", %{})

        {transition, next} =
          case step do
            {:ok, moved} when n < 9 ->
              {%{status: "PRETEND Regarding", event: hd(moved["events"]), next: moved["ordinal"]}, moved}

            {:error, reason} when n == 9 ->
              {%{status: "refused at NINE", reason: reason, next: nil}, state}
          end

        true = TheatreStanding.current_turn(next) == nil

        {%{
           face: Map.take(view.card, ~w(id title office standing course boundary register source filing)),
           first_path_endpoints: [hd(hd(view.card["paths"])), view.toward],
           previous: view.previous && view.previous["id"],
           counterpart: view.counterpart["id"],
           from: view.from,
           subject: view.subject && Map.take(view.subject, ~w(id source point)),
           references: view.regarding.references,
           accepted: view.account["accepted"],
           refused: view.account["refused"],
           transition: if(n < 9, do: %{transition | event: Map.take(transition.event, ~w(operation occasion authority reference reading))}, else: transition),
           motor_turn: nil
         }, next}
      end)

    {chart, rows}
  end)

sat = SeatEqualization.command(cards, "take_seat")
seated_no_election = CardMotor.command(sat, :ft, "surface_open", %{})
controls = %{
  fresh_rule: TheatreMotor.read_rule(cards),
  prepared_seat: SeatEqualization.read(sat),
  seated_absent_prospect: Tuple.to_list(seated_no_election),
  absent_lock_sweep: Tuple.to_list(AtRestRestep.sweep(nil, cards, nil, nil, %{})),
  no_offer: Tuple.to_list(ReceivedHailing.offer(false, nil, nil, nil, nil)),
  unelected_counterpart: ReceivedHailing.read(nil, nil),
  saved_metadata_offer: ReceivedHailing.offer(true, %{kind: "saved"}, nil, nil, nil),
  unbound_rule:
    Tuple.to_list(TheatreMotor.command(Map.put(cards, "developed_pretend", true), "A", "theatre_rule", %{
      "holding" => "detached-witness", "condition" => "seated", "effect" => "return"
    })),
  before_and_after_seat_turn: [TheatreStanding.current_turn(cards), TheatreStanding.current_turn(sat)]
}

IO.puts(Jason.encode!(%{
  build: executable,
  medium: Map.take(medium, ~w(source zero groundward seat sacral hips eye projectioning wedging gimbalizing)),
  native_human_bearing: fittings["human-bearing"],
  native_projection_paths: fittings["main-projection"],
  paired_card_eyes: native_eye,
  body: body,
  upper: %{screen: cage.screen_reference, slate: cage.slate, specific_thing: tuples["A"].five_seven.territories.five.prospective_five},
  head: Map.take(head, ~w(standing qualification cageSource civicSource openingCenter voiceTerminus toe frame capRimMargins sourceInverseResidual)),
  lower: Map.new(tuples, fn {chart, tuple} ->
    {chart, Map.take(tuple.groundward_gallery, [:origin, :levels, :hips, :lily, :offsets, :projection, :authority])}
  end),
  chart_B_probe: Enum.map([[0,0,0],[1,0,0],[0,1,0],[0,0,1]], &CardRelationings.point(&1, "B")),
  courses: courses,
  controls: controls
}))
