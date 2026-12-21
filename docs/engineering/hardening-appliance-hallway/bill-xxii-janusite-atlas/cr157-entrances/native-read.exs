# Execute on the CR-156 exact native warrant 0883138343057fff9e6e123442884e203354fca3.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint,
  AtRestDocenting,
  AtRestScene,
  AtRestTableGauge,
  Bearingings,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  CardThreshold,
  FurnishingSurface,
  HelicalNext,
  InscriptionResolution,
  ProjectioningManifold,
  ResponsiveApproach,
  SeatEqualization
}

alias PublicSituationMachineTurnZero.Workshop.{MaterialRibbon, SnailBody, StringRibbonGeometry}

distance = fn a, b -> MaterialRibbon.norm(MaterialRibbon.sub(a, b)) end
dimensions = fn [a, b, _, d] -> [distance.(a, b), distance.(a, d)] end
scene = AtRestScene.read()
cards = CardMotor.initial()
sources = Map.new(scene.things, &{&1.id, &1})
basis = HelicalNext.reference()

context =
  BoundedStageOne.context("cr157-source", scene.geometry_revision, "personal", %{turn: 0}, cards)

proposal = FurnishingSurface.ordinary_proposal(cards)
road = FurnishingSurface.road_registration(proposal)
flats = AtRestTableGauge.flats()
table = FurnishingSurface.ordinary_table()

approached =
  ResponsiveApproach.command(ResponsiveApproach.initial(), "arrive", %{"id" => table["door"]})

{:ok, at_table} =
  CardMotor.command(cards, :ft, "observe", %{
    "thing" => "Responsive Gallery · arrive",
    "reading" => %{"toward" => approached}
  })

text = "CR-157 synthetic source"
draft_request = %{"text" => text, "turn" => "0"}
{:ok, drafted} = CardMotor.command(at_table, :ft, "ordinary_text", draft_request)
{:error, _} = CardMotor.command(at_table, :ft, "ordinary_text", %{draft_request | "turn" => "1"})
{:error, _} = CardMotor.command(cards, :ft, "ordinary_text", draft_request)
%{"text" => ^text} = FurnishingSurface.read(drafted)
0 = SeatEqualization.read(drafted)["turn"]
nil = drafted["piece"]

{:error, no_acquired} =
  AtRestDocenting.read(sources, %{prepared: nil, acquired: nil}, basis, "ninth-perch", "B", 1)

cages =
  for cage <- InscriptionResolution.curved_cages() do
    native = cage["native"]
    centerline = native["centerline"]
    length = Bearingings.arc(centerline, "A")

    Map.take(cage, ~w(id letter word index interval allocation source))
    |> Map.merge(%{
      from: native["from"],
      toward: native["toward"],
      measures: Map.take(length, ~w(developed chord))
    })
  end

doors =
  for door <- ResponsiveApproach.source()["doors"] do
    id = door["id"]
    room = ResponsiveApproach.rooming(id)
    rotation = CardThreshold.gallery_rotation(id)

    Map.take(room, ~w(id source thresholdSource floorSource width height bearing points))
    |> Map.merge(%{
      dimensions: dimensions.(room["points"]),
      rotation: rotation.degrees,
      inverse_rotation: rotation.inverse_degrees,
      outline_residual: rotation.outline_residual,
      corners_b: Enum.map(room["points"], &CardRelationings.point(&1, "B")),
      opening: rotation.pretend.opening,
      pockets:
        Enum.map(
          rotation.pockets,
          &Map.take(&1, [:ordinal, :antecedent, :inverse_residual, :pretend])
        ),
      mounted: rotation.mounted
    })
  end

charts =
  Map.new(~w(A B), fn chart ->
    c = AtRestConjoint.read(cards, sources, chart, %{folder: nil, file: nil}, basis, context)

    native_cards =
      for ordinal <- 0..9 do
        face = CardMotor.face(ordinal, chart)
        Map.take(face, ~w(id ordinal numeral title name side paths source))
      end

    initial = CardMotor.view(cards, chart)

    {chart,
     %{
       zero: Map.take(c.conjoint_zero, [:upper, :lower, :signed_resolution]),
       optics: c.optical_origins,
       cards: native_cards,
       entering_card: Map.take(initial.card, ~w(id ordinal numeral)),
       station_regard: HelicalNext.regarding(basis, chart),
       adjacent: Enum.map([0, 1], &HelicalNext.regarding_station(basis, chart, &1)),
       out_of_range_refusal: HelicalNext.regarding_station(basis, chart, 17),
       axle_optical: Enum.find(c.axle_regarding.studies, &(&1.id == "03")).evidence
     }}
  end)

coil = SnailBody.reference_arc()
sheet_course = StringRibbonGeometry.pocketing()
sheet = Enum.at(StringRibbonGeometry.faces(%{id: "pocketing", trace: sheet_course}, "flat"), 144)
assert = fn true -> :ok end
assert.(Enum.map(cages, & &1["index"]) == Enum.to_list(1..25))

assert.(
  Enum.all?(Enum.chunk_every(cages, 2, 1, :discard), fn [a, b] ->
    List.last(a["interval"]) == hd(b["interval"])
  end)
)

assert.(
  length(doors) == 8 and
    Enum.all?(doors, fn d ->
      [w, h] = d.dimensions
      abs(w - d["width"]) < 1.0e-12 and abs(h - d["height"]) < 1.0e-12 and is_nil(d.mounted)
    end)
)

assert.(is_nil(CardThreshold.gallery_rotation("ROOMING/00")))
assert.(is_nil(ResponsiveApproach.rooming("ROOMING/00")))
assert.(sheet.world == Enum.reverse(sheet.back_world))

assert.(
  Enum.all?(charts, fn {_, c} -> is_nil(c.out_of_range_refusal) and length(c.cards) == 10 end)
)

assert.(cards["sequence"] == 0 and cards["ordinal"] == 0 and cards["events"] == [])
assert.(Enum.map(Enum.take(charts["A"].station_regard.stations, 2), & &1.sample) == [96, 84])

pane = ProjectioningManifold.reliable()

packet = %{
  executable: "0883138343057fff9e6e123442884e203354fca3",
  geometry_revision: scene.geometry_revision,
  turn: cards["sequence"],
  events: cards["events"],
  owner_binding: nil,
  synthetic_authorship: %{
    table_source: table["thresholdSource"],
    text: FurnishingSurface.read(drafted)["text"],
    turn: SeatEqualization.read(drafted)["turn"],
    sequence: drafted["sequence"],
    acquired_piece: drafted["piece"],
    stale_turn_refused: true,
    wrong_locality_refused: true,
    docenting_b_without_acquired: no_acquired
  },
  charts: charts,
  cages: cages,
  doors: doors,
  flats: %{
    here: flats.from,
    monitor: flats.toward,
    here_dimensions: dimensions.(flats.from["corners"]),
    monitor_dimensions: dimensions.(flats.toward["corners"]),
    seam: flats.common_edge,
    inverse_residual: Enum.max(Enum.map(flats.points, & &1.residual)),
    registered_monitor_four_center: pane["monitor"]["center"]
  },
  road: Map.take(road, ~w(identity receivingAddress path)),
  copper: %{
    version: coil.version,
    analytic: coil.length,
    sampled: Map.fetch!(Bearingings.arc(Enum.map(coil.samples, & &1.point), "A"), "developed"),
    station96: Enum.at(coil.samples, 96),
    position144: Enum.at(sheet_course, 144),
    front: sheet.world,
    front_normal:
      sheet.world
      |> Enum.take(3)
      |> then(fn [a, b, c] ->
        MaterialRibbon.unit(
          MaterialRibbon.cross(MaterialRibbon.sub(b, a), MaterialRibbon.sub(c, a))
        )
      end),
    back: sheet.back_world,
    actual_envelope: nil,
    pin_plate: nil
  }
}

File.write!(System.fetch_env!("CR157_WITNESS"), Jason.encode_to_iodata!(packet, pretty: true))
