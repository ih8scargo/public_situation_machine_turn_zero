alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint,
  AtRestBodilySection,
  AtRestScene,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  CivicInstrument,
  ReceivedHailing,
  Computatorium,
  HelicalNext
}

{ref, 0} = System.cmd("git", ["rev-parse", "HEAD"])
executable = String.trim(ref)
true = executable in ~w(e229f5940ce180282b3c71204cc2d5abdc7ad4f0 49f52f94eb436fd78af469b7065ecb4fcd606fae)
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

body = AtRestBodilySection.read()
scene_references = Map.new(~w(bodily-cob pointingable), fn id ->
  t = Map.fetch!(sources, id)
  {id, Map.take(t, [:id, :title, :source, :origin, :registration])}
end)

# The B-first and A-first schedules use independent fresh prepared Card states.
# Chart selection alone is a read of the same registered geometry.
read_order = fn order ->
  Enum.map(order, fn chart ->
    fresh = CardMotor.initial()
    tuple = read.(fresh, chart).tupleship
    gallery = tuple.groundward_gallery

    %{
      chart: chart,
      ground_post: gallery.origin,
      seat: gallery.levels[:Seat],
      wedging: hd(gallery.wedgings),
      pitch: gallery.ring.native_pitch,
      offsets: gallery.offsets,
      lily: gallery.lily,
      hips: gallery.hips,
      reference_NINTH:
        Map.take(tuple.ninth_crossing, [:pinning, :acquired_pinning, :one, :body, :physical_receipt]),
      prepared: tuple.reseating_purchase.prepared,
      purchased: tuple.reseating_purchase.acquired,
      directed_hailing_without_offer: Tuple.to_list(ReceivedHailing.offer(false, nil, nil, nil, nil)),
      stored_offer_without_acquired_file: ReceivedHailing.offer(true, %{kind: "saved"}, nil, nil, nil),
      raw_receiving_without_grant: ReceivedHailing.read(nil, nil),
      c_o_b: CardRelationings.point(body.cob, chart),
      c_o_b_terminal: CardRelationings.point(body.pointing["cobAtTerminalComparison"], chart),
      angle_and_mount: gallery.projection,
      chart_probe:
        Enum.map([[0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1]], fn p ->
          CardRelationings.point(p, chart)
        end)
    }
  end)
end

IO.puts(
  Jason.encode!(%{
    build: executable,
    source_revision: scene.geometry_revision,
    orders: %{B_first: read_order.(~w(B A)), A_first: read_order.(~w(A B))},
    references: scene_references,
    bodily: body,
    constitutional_cob: CivicInstrument.source()["registration"]["cob"],
    axes: Computatorium.axes(),
    ground: HelicalNext.reference().groundward,
    signed_turn: 0,
    prepared_writes: 0
  })
)
