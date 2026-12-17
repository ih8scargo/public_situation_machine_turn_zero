alias PublicSituationMachineTurnZero.Architecture.{
  AtRestFootings,
  AtRestHarbor,
  AtRestOnOn,
  AtRestScene,
  AtRestTableGauge,
  CardRelationings,
  CardThreshold,
  ClaspedSections,
  CollarRegistration,
  Computatorium,
  ConjointDiorama,
  ConstitutionalAlignment,
  FurnishingSurface,
  HeadTailRegistration,
  InscriptionResolution,
  NativeNeedleLoading,
  NinthPerch,
  ResponsiveApproach,
  RetainedFifth,
  RibbonSection,
  SameMaterialSource,
  TheatreStanding,
  TraversalingPurchase,
  UpstandingRegarding
}

alias PublicSituationMachineTurnZero.Grounding
alias PublicSituationMachineTurnZero.Workshop.GeometryExploration
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

[output] = System.argv()

{_, profiles} =
  Code.eval_file(Path.join(File.cwd!(), "test/browser/gobbs_here_engaging_fixture.exs"))

owners =
  for {profile, name} <- [{profiles[:first], "A"}, {profiles[:second], "B"}] do
    {:ok, state} = Grounding.read(profile.token)
    expected = [state["scope"], state["revision"], state["cardMotor"]["sequence"]]
    a = Grounding.here_engaging(profile.token, "personal", expected, "A")
    b = Grounding.here_engaging(profile.token, "personal", expected, "B")
    nil = Grounding.here_engaging(profile.token, "foreign-holding", expected, "A")

    nil =
      Grounding.here_engaging(
        profile.token,
        "personal",
        List.update_at(expected, 2, &(&1 + 1)),
        "B"
      )

    nil = Grounding.here_engaging(profile.token, "personal", expected, "C")

    %{cards: cards} = Grounding.diorama_standing(profile.token)
    nil = TheatreStanding.current_turn(cards)
    nil = SameMaterialSource.read(cards)
    nil = a.material_receipt
    nil = a.holding_zeroes.tail.actual_pinning
    0 = b.new_occupancy
    true = a.reference == b.reference
    plan = FurnishingSurface.ordinary_proposal(cards)
    road = FurnishingSurface.road_registration(plan)
    approach = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
    nil = UpstandingRegarding.source(cards, approach)
    nil = AtRestTableGauge.treadmill_course(cards, "personal", "forward")
    string = HeadTailRegistration.read(plan, road, nil)
    authored = FurnishingSurface.read(cards)["authoredMarks"]
    loading = NativeNeedleLoading.read(cards, "personal", %{chart: "A"}, [])

    data = %{
      owner: name,
      file: Map.take(a.file, ~w(id revision)),
      authored_revision: plan["draftDigest"],
      marks: Enum.map(authored["marks"], & &1["address"]),
      pocket: plan["pocket"],
      address: a.two.address,
      turn: a.turn,
      seventh_A: a.seventh,
      seventh_B: b.seventh,
      receiver_A: a.receiver,
      receiver_B: b.receiver,
      own_here_A: a.here.point,
      own_here_B: b.here.point,
      head_tail: Map.take(string, ~w(head tail receiving carrier)),
      held_tip_FIFTH: RetainedFifth.prospective(cards, plan),
      loading: loading,
      holds_preserved: true,
      refused_foreign_holding_stale_sequence_and_invalid_chart: true
    }

    {a, b, cards, plan, road, data}
  end

[{issue, _, _, _, _, _}, {opening_a, opening_b, cards, proposal, road, _}] = owners
true = issue.frame != opening_a.frame and issue.file["id"] != opening_a.file["id"]
scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
instrument = AtRestOnOn.instrument(sources)
gauge = AtRestTableGauge.gauge()
gauge_scope = AtRestTableGauge.toy_read(proposal, instrument, cards)
framing_a = ConjointDiorama.framing(cards, "A")
framing_b = ConjointDiorama.framing(cards, "B")
footing = AtRestFootings.read(cards)
harbor = AtRestHarbor.read(sources)
issuing = Map.new(["A", "B"], &{&1, AtRestHarbor.issuing_reference(sources, &1)})
half_pivot = for quarter <- -1..1, do: FurnishingSurface.geometry(quarter)
perch = NinthPerch.read()
medium = TraversalingPurchase.medium()
head = RibbonSection.head(opening_a.two.point, nil)

native_letters =
  road["path"]
  |> InscriptionResolution.transport(road["developed"], 8, road["projection"])
  |> InscriptionResolution.cages(road["fromFrame"]["basis"])
  |> Enum.map(fn cage ->
    native = cage["native"]
    # "ribbon" is the transported two-edge source; "faces" is the finite letter cage.
    Map.take(cage, ~w(id index letter source allocation interval))
    |> Map.put(
      "native",
      Map.take(native, ~w(from toward faces centerline ribbon leadingToe trailingToe glyph))
    )
  end)

cage18 = InscriptionResolution.curved_cage("inscription-letter-18")
shaft = medium["needle"]
true = is_list(shaft) and length(shaft) >= 2

collars =
  Map.new(["A", "B"], fn chart ->
    c =
      CollarRegistration.prospective(proposal, ConstitutionalAlignment.read(cards, chart), chart)

    {chart, Map.take(c, ~w(xtToXt xtTowardYt ytTowardYt ytToXt cupToCollar valve))}
  end)

%{seam_center: pivot, axis: axis} = FurnishingSurface.geometry(0)
p0 = hd(road["path"])
true = norm(sub(p0, [3, 2.4, -3])) < 1.0e-9
approach = ResponsiveApproach.initial()
up = ResponsiveApproach.command(approach, "pivot-human", %{"delta" => 45})
down = ResponsiveApproach.command(up, "pivot-human", %{"delta" => -45})
true = down == approach

stock =
  Computatorium.native_world()["stock"]
  |> Map.new(fn {id, record} -> {id, Map.take(record, ~w(bounds revision filing))} end)

result = %{
  executable: "dc240e4bfe4e21a0bb9faaf75564796b52e3bd3d",
  owners: Enum.map(owners, &elem(&1, 5)),
  road: Map.take(road, ~w(path developed chord fromFrame receivingAddress)),
  letters: native_letters,
  cage: %{
    head: head,
    retained_scope_selected_cage_18: Map.take(cage18, ~w(id index letter source interval native)),
    native_needle_survey: shaft,
    prepared_head_needle: head["needle"],
    exact_native_loading_contact: nil
  },
  harbor_issuing: issuing,
  harbor: harbor.harbor,
  squares:
    Enum.map(
      half_pivot,
      &Map.take(&1, [:pivot, :pivot_upper, :pivot_lower, :seam, :axis, :seam_center, :bar])
    ),
  supporting_stock: stock,
  fifth: %{A: opening_a.fifth, B: opening_b.fifth},
  couch_table: ClaspedSections.table("A"),
  seventh: %{
    A: opening_a.seventh,
    B: opening_b.seventh,
    existing_interpolation_family:
      Enum.map(CardThreshold.source()["material"], fn specimen ->
        f = specimen["fraction"]

        {^f, _, _, _, _, corners} =
          TraversalingPurchase.seventh_transfer(
            opening_a.receiver.origin,
            opening_a.receiver.basis,
            %{"interpolation" => f}
          )

        %{fraction: f, A: corners, B: Enum.map(corners, &CardRelationings.point(&1, "B"))}
      end),
    origin_derivative: nil
  },
  collars: collars,
  gauge: %{
    fixed: gauge,
    native_scope: gauge_scope,
    signed_bar: instrument.bar,
    authored_scope_at_TURN_ZERO: nil,
    centered_road: road["path"],
    reversible_optical_pose: [approach.human_pivot, up.human_pivot, down.human_pivot],
    seam_pivot: pivot,
    seam_axis: axis
  },
  framing: %{
    A: framing_a,
    B: framing_b,
    native_cubical: GeometryExploration.frame(),
    footing_extent: footing.extent,
    footing_stock_trials: footing.filed_trials
  },
  perch: Map.take(perch, [:origin, :supports, :aperture, :reciprocal]),
  native_cage_section_thickness: nil
}

File.write!(output, Jason.encode!(result, pretty: true) <> "\n")
