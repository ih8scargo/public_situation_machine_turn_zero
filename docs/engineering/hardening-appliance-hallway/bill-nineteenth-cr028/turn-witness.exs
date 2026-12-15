# Run from the exact compiled CR-026 checkout with MIX_ENV=test mix run --no-compile --no-start.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  AtRestScene,
  CardMotor,
  CardRelationings,
  ClosingFraming,
  Computatorium,
  EncompassingCards,
  FurnishingSurface,
  GroundwardUpstanding,
  HeadTailRegistration,
  ProjectioningLaw,
  ResponsiveApproach,
  RibbonSection,
  SeventhReference,
  StandingLandinging,
  TerminalBearinging,
  TheatreStanding,
  UpstandingRegarding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

executable = "999abdc156146c8806389234e0cbb805ed81bef3"
{revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^executable = String.trim(revision)
initial = CardMotor.initial()
nil = TheatreStanding.current_turn(initial)
things = Map.new(AtRestScene.read().things, &{&1.id, &1})

context = %{
  revision: executable,
  geometry_revision: "CR-028 source probe",
  scope: "disposable",
  owner_scope: "Bill fixture",
  turn: 0,
  draft_digest: "AT REST"
}

request = Map.new(context, fn {key, val} -> {Atom.to_string(key), val} end)

facings =
  for n <- 0..9, {face, role} <- [{"A", :ft}, {"B", :tf}] do
    params =
      Map.merge(request, %{
        "ordinal" => n,
        "chart" => face,
        "mode" => "thing",
        "elected" => true,
        "source" => CardMotor.face(n, face)["id"]
      })

    {:ok, read} = EncompassingCards.read(params, context, things)

    {:ok, reference} =
      EncompassingCards.read(Map.put(params, "comparison_chart", face), context, things)

    ^face = reference.measuring.comparison_ref
    {:error, :stale_turn} = EncompassingCards.read(Map.put(params, "turn", 1), context, things)

    start = Map.put(initial, "ordinal", n)
    {:ok, regarded} = CardMotor.command(start, role, "regard", %{"delta" => 15})
    {:ok, returned} = CardMotor.command(regarded, role, "regard", %{"delta" => -15})
    ignored = ["sequence", "events"]
    true = Map.drop(start, ignored) == Map.drop(returned, ignored)
    nil = TheatreStanding.current_turn(returned)

    Map.take(
      read,
      ~w(ordinal chart card thing direction measuring observations native_return_to bow cob)a
    )
  end

measures = fn read -> Map.take(read.measuring, [:spatial, :projected, :developed]) end

for [a, b] <- Enum.chunk_every(facings, 2), measure <- [:spatial, :projected, :developed] do
  true = abs(measures.(a)[measure] - measures.(b)[measure]) < 1.0e-10
end

a_course = Enum.filter(facings, &(&1.chart == "A"))

joins =
  a_course
  |> Enum.chunk_every(2, 1, :discard)
  |> Enum.map(fn [a, b] -> norm(sub(a.direction.toward, b.direction.from)) end)

true = Enum.max(joins) < 1.0e-10
a_start = hd(a_course).direction.from
a_end = List.last(a_course).direction.toward
[dx, _, dz] = sub(a_end, a_start)

course = %{
  a_endpoints: [a_start, a_end],
  maximum_joint_residual: Enum.max(joins),
  spatial: norm(sub(a_end, a_start)),
  projected: norm([dx, 0, dz]),
  developed: Enum.sum(Enum.map(a_course, & &1.measuring.developed)),
  summed_projected: Enum.sum(Enum.map(a_course, & &1.measuring.projected))
}

true = abs(course.projected - course.summed_projected) < 1.0e-10
1 = facings |> Enum.map(& &1.cob) |> Enum.uniq() |> length()

command = fn cards, action, params ->
  {:ok, result} =
    CardMotor.command(cards, :ft, action, Map.put(params, "holding", "disposable CR-028"))

  result
end

approach =
  initial["native"]["A"]
  |> ResponsiveApproach.restore()
  |> Map.put(:fifth_regarding, UpstandingRegarding.initial())
  |> Map.put(:finite_closure, true)
  |> Map.put(:seventh_reference, true)

terminal = fn cards -> TheatreStanding.current_turn(cards) end
head_tail = fn plan, road, cards -> HeadTailRegistration.read(plan, road, terminal.(cards)) end

{acts, last} =
  ["G · first isolated String", "U · second isolated String"]
  |> Enum.with_index()
  |> Enum.map_reduce(command.(initial, "ordinary_aboard", %{}), fn {words, n}, cards ->
    staged =
      cards
      |> command.("ordinary_text", %{"text" => words, "turn" => to_string(n)})
      |> command.("ordinary_square", %{"index" => 3})

    before = terminal.(cards)
    ^before = terminal.(staged)
    bearing = if before, do: before["bearing"] - 1.25, else: nil

    plan =
      if bearing,
        do: FurnishingSurface.ordinary_proposal(staged, bearing),
        else: FurnishingSurface.ordinary_proposal(staged)

    road = FurnishingSurface.road_registration(plan)
    prepared = head_tail.(plan, road, cards)
    token = FurnishingSurface.token(staged, plan)
    request = %{"token" => token}
    request = if bearing, do: Map.put(request, "bearing", bearing), else: request
    acquired = command.(staged, "surface_open", request)
    receipt = terminal.(acquired)["reciprocalSuccession"]
    true = prepared["head"] == receipt["headTail"]["head"]
    true = prepared["tail"] == receipt["headTail"]["tail"]
    true = road == receipt["road"]

    {:error, stale} =
      CardMotor.command(
        acquired,
        :ft,
        "surface_open",
        Map.put(request, "holding", "disposable CR-028")
      )

    {:error, reciprocal} = CardMotor.command(staged, :tf, "surface_open", request)

    closure =
      StandingLandinging.read(
        acquired,
        approach,
        FurnishingSurface.ordinary_proposal(acquired),
        "A"
      ).finite_closure

    false = closure["closed"]

    %{"opening" => opening} =
      Map.new(Computatorium.ordinary_road_measures(road), fn {k, v} -> {Atom.to_string(k), v} end)

    row = %{
      before: before && Map.take(before["reciprocalSuccession"], ~w(turn material revision)),
      prepared: prepared,
      road: road,
      opening: opening,
      head_datum:
        Map.take(
          RibbonSection.head(plan["plane"]["center"], nil),
          ~w(cageSource voiceSource cageSource bodilyOrigin opening openingCenter voiceToOpening voiceToOpeningResidual proposedVoiceTransform capRimMargins capSignedDepths sourceInverseResidual)
        ),
      acquired:
        Map.take(
          receipt,
          ~w(turn material revision predecessor road headTail authoredOrigin needles)
        ),
      finite_closure: Map.take(closure, ~w(firstUnclosed firstUnmet closed tolerance)),
      stale_refusal: stale,
      reciprocal_refusal: reciprocal
    }

    {row, acquired}
  end)

transport = TerminalBearinging.read(last)
true = Enum.all?(Map.values(transport.charts), &(&1.return_residual < 1.0e-10))
[_, last_act] = acts
[_, second] = last["traversaling_purchase"]["turns"]
true = last_act.acquired["material"] == second["reciprocalSuccession"]["material"]

registered = SeventhReference.registered_zero(initial)
native = registered["A"].bar.inverse
displaced = List.update_at(native, 0, fn [x, y, z] -> [x + 0.01, y, z] end)

controls = %{
  reverse: SeventhReference.ordered_zero(0, Enum.reverse(native), native),
  off_station: SeventhReference.ordered_zero(1, native, native),
  displacement: SeventhReference.ordered_zero(0, displaced, native)
}

true = Enum.all?(Map.values(controls), &(!&1.qualified))

phase = %{opened_yt_toward_yt: nil}
law = ProjectioningLaw.read(phase)
{:error, missing} = ProjectioningLaw.require_integrated(law)
cage = things["letter-cage"]
cob = things["cob"]

reference = Computatorium.reference()
[low, high] = Computatorium.native_world()["eight"]

[crossing | _] =
  PublicSituationMachineTurnZero.Architecture.CivicInstrument.source()["cross"]["paths"]

world_charts =
  for face <- ["A", "B"], into: %{} do
    point = &CardRelationings.point(&1, face)

    {face,
     %{
       opposite_corners: Enum.map([low, high], point),
       seam: Enum.map(reference.seam, point),
       crossing: Enum.map(Enum.take(crossing, 4), point),
       perch: Enum.map(Computatorium.ninth_join().down_for_regarding, point),
       tube_sections:
         Map.new(Computatorium.stringing_sections(), fn {id, paths} ->
           {id, Enum.map(paths, fn path -> Enum.map(path, point) end)}
         end)
     }}
  end

IO.puts(
  Jason.encode!(%{
    executable: executable,
    at_rest: AtRestRestep.read(initial, nil, nil),
    facings: facings,
    complete_card_course: course,
    world_charts: world_charts,
    action_count: length(acts),
    acts: acts,
    world: Map.take(Computatorium.native_world(), ~w(eight partitions groundward)),
    pocket_and_tenth: %{
      groundward: Computatorium.reference().ground,
      cob: cob && Map.take(cob, [:id, :origin, :source, :shapes])
    },
    cage: cage && Map.take(cage, [:id, :origin, :source, :shapes]),
    framing: ClosingFraming.offices(),
    perch: Computatorium.ninth_join(),
    reciprocal_zero: registered,
    adverse_zero: controls,
    consecutive_transport: transport,
    projectioning_law:
      Map.take(law, [:authority, :extent_correspondence, :opening, :half_turn, :gallery]),
    missing_projectioning_operands: missing,
    groundward_A: Map.take(GroundwardUpstanding.plate("A"), [:prepared_step, :paths]),
    groundward_B: Map.take(GroundwardUpstanding.plate("B"), [:prepared_step, :paths])
  })
)
