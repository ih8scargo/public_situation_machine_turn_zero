# Existing owner B laboratory fixture. No material command or Harbor grant.
alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AcquiredTail,
  AtRestCenterThrough,
  AtRestCornering,
  AtRestRestep,
  AtRestEmbodiedCob,
  AtRestGroundwardIncidence,
  AtRestLetterClosure,
  AtRestOagRegarding,
  AtRestScene,
  AtRestStorybooking,
  BowStringRegard,
  CardRelationings,
  Computatorium,
  ContinuityProduction,
  ProjectioningManifold,
  ProjectioningLaw,
  ResponsiveApproach,
  SameMaterialSource,
  SeamContacts,
  TransverseCircuit
}

alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

[fixture_file, source_file, output] = System.argv()
app = :public_situation_machine_turn_zero
"psm_thirtieth_restep_earline_cr206_owner" = db = System.fetch_env!("PSM_TEST_DATABASE")
Application.put_env(app, :dev_routes, true)
Logger.configure(level: :warning)

Application.put_env(
  app,
  Repo,
  Keyword.put(Application.fetch_env!(app, Repo), :pool, DBConnection.ConnectionPool)
)

Application.put_env(app, :private_machine,
  database: db,
  presentation: "thirtieth-at-rest",
  constitutional_shell: true,
  constitutional_succession: true,
  two_zero_localities: true,
  encompassing_cards: true,
  synthetic_restep: true,
  fixture_extents: 2
)

System.put_env("PSM_GROUNDWARD_CABINET_ROOT", "/workspace/scratch/earline-cr206-owner/cabinet")
System.put_env("PSM_COMPOSITION_FIXTURE_DB", db)
{:ok, _} = Application.ensure_all_started(app)
^db = Repo.config()[:database]
{revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"53aab6d4c81319f8a71832d7160f92e9923c928f" = build = String.trim(revision)
load = fn path -> path |> File.read!() |> Jason.decode!() end
names = load.(fixture_file)
old = load.(source_file)
"dc5044ae0547c62776f5b7f85ac3801c99f418c5" = old["executable"]

auth = fn role ->
  {:ok, token} = CoStewardingProfile.authenticate(names[role], System.fetch_env!("PSM_CR209_FIXTURE_PASSPHRASE"))
  token
end

owner = auth.("b")
foreign = auth.("a")
{:ok, before} = Grounding.read(owner)
{:ok, peer_before} = Grounding.read(foreign)
cards = before["cardMotor"]
holding = before["folder"]["id"]
revision_guard = [before["scope"], before["revision"], cards["sequence"]]
context = %{owner: owner, holding: holding, receiver_revision: revision_guard}
nil = Grounding.here_engaging(owner, holding, revision_guard, "B")
nil = ContinuityProduction.source_line(cards, holding, "B", foreign, revision_guard)
nil = ContinuityProduction.source_line(cards, holding, "wrong", owner, revision_guard)
%{turn: turn} = SameMaterialSource.read(cards)
scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
crossing = sources["projectioning-crossing"]
wall = TransverseCircuit.longhouse_wall()
tolerance = 1.0e-9
extent = fn p, q -> norm(sub(q, p)) end

cut = fn face, [from, toward] ->
  ProjectioningManifold.incidence(face, from, sub(toward, from))
end

{:ok, %{acquired: acquired, prepared_refusal: reason}} =
  AtRestRestep.interpolation_read(cards, holding, nil)

1 = acquired.turn

indices =
  Map.new([0, 2, 4], fn index ->
    {:error, refusal} = AtRestRestep.interpolation_read(cards, holding, index)
    {index, refusal}
  end)

rows =
  Enum.map(~w(B A), fn chart ->
    sign = &CardRelationings.point(&1, chart)
    native = &CardRelationings.native_point(&1, chart)
    line = ContinuityProduction.source_line(cards, context, chart)
    cob = AtRestStorybooking.cob(cards, chart)
    tail = AcquiredTail.read(cards, chart)
    1 = line.turn
    1 = cob.turn
    nil = cob.mounting
    nil = tail.previous
    nil = tail.roundabout.supported_return
    nil = line.regarding.e14.binding
    nil = line.regarding.additional_u.bar_binding
    true = norm(sub(tail.pin, cob.pin)) < tolerance

    bow = BowStringRegard.read(wall, chart) |> BowStringRegard.with_recorded(turn, chart)
    own = bow.own_screen
    full = bow.screen
    filed = bow.bow_string.center_return
    filed_on_own = cut.(own.corners, filed)
    filed_reverse = cut.(own.corners, Enum.reverse(filed))
    own_control = cut.(own.corners, own.bow_comparison)
    physical = cut.(full.corners, [cob.pin, cob.tail])
    physical_reverse = cut.(full.corners, [cob.tail, cob.pin])
    true = abs(filed_on_own.parameter + filed_reverse.parameter - 1) < tolerance
    false = filed_on_own.inside
    true = own_control.inside and abs(own_control.parameter - 1) < tolerance
    true = extent.(own.center, full.center) > tolerance

    far = old["geometry"][chart]["far"]

    stage = %{
      chart: chart,
      center: %{point: far["center"], corners: far["corners"], screen: :public_geometry},
      path: %{term: :public_geometry},
      turn: 1,
      registration: :public_geometry,
      receiving_here: %{center: sign.([3, 2.4, -3])}
    }

    geometry = AtRestEmbodiedCob.harbor_clip(stage, "center")
    rooms = Enum.map(ResponsiveApproach.doors(%{locality: nil}), & &1["id"])

    built =
      Enum.map(rooms, fn room ->
        spatial = AtRestLetterClosure.read(cards, context, geometry, room, "spatial", %{})
        front = AtRestLetterClosure.read(cards, context, geometry, room, "face-on", %{})
        true = spatial.e.paths == front.e.paths
        incidence = AtRestGroundwardIncidence.read(geometry, crossing, %{"rooming" => room})

        clip =
          Map.put(
            geometry,
            :groundward_incidence,
            Map.merge(incidence, %{e: spatial.e, closure: Map.delete(spatial, :e)})
          )

        integrated = AtRestCenterThrough.read(clip, cards, holding, nil, "center")
        5 = length(integrated.rows)
        nil = integrated.particular.prospective

        {AtRestOagRegarding.authorized_harbor(clip, holding, cards, nil, "center").terminal,
         integrated.gallery}
      end)

    [{terminal, _} | _] = built
    law = ProjectioningLaw.read(%{opened_yt_toward_yt: nil})
    {:error, requirements} = ProjectioningLaw.require_integrated(law)
    5 = length(requirements)
    {:ok, u13} = ProjectioningLaw.workshop_projection(law, chart)

    lexical =
      AtRestLetterClosure.read(cards, context, geometry, hd(rooms), "spatial", %{}).lexical

    true = lexical.exact_complement
    nil = lexical.reserve.signed_metric_interval
    8 = MapSet.size(MapSet.new(built, fn {_, g} -> g.table end))
    nil = terminal.pinning.seat
    nil = terminal.pinning.interval
    nil = terminal.pinning.support
    [yt_start, yt_end] = cob.yt_toward_yt
    [_filed_prev, e25] = terminal.from.endpoints
    [^e25, here] = terminal.turning.endpoints
    return_vector = sub(here, e25)
    yt_vector = sub(yt_end, yt_start)
    true = extent.(e25, yt_start) > tolerance and extent.(e25, cob.pin) > tolerance

    prefix = [line.course.zero | Enum.map(line.course.intervals, & &1.point)]
    physical_course = Enum.map(prefix, native)
    bar = Computatorium.reference().bar
    forward = line.regarding.bar
    reverse = SeamContacts.finite_course(bar, Enum.reverse(physical_course), chart)
    %{"distinctContacts" => 0, "nearest" => nearest} = forward
    %{"distinctContacts" => 0, "nearest" => back} = reverse
    true = extent.(nearest.point, back.point) < tolerance
    true = abs(nearest.residual - back.residual) < tolerance

    water = AtRestCornering.water_table(chart)

    curve = %{
      approaching: prefix,
      held: hd(prefix),
      source: "ContinuityProduction.source_line/3 · authenticated retained prefix",
      axis_source: "AtRestCornering.water_table/1 · fixed table normal",
      station: nil
    }

    bend = AtRestCornering.bend(curve, chart, "forward", water)
    back_bend = AtRestCornering.bend(curve, chart, "reverse", water)
    true = abs(bend.developed - back_bend.developed) < tolerance
    true = abs(bend.developed - List.last(line.course.interval)) < tolerance
    true = abs(dot(unit(return_vector), unit(yt_vector))) < 1 - tolerance

    {chart,
     %{
       turn: line.turn,
       acquired_native: line.native,
       inverse_residual: line.inverse_residual,
       cob: %{pin: cob.pin, head: cob.head, tail: cob.tail, acquired_yt: cob.yt_toward_yt},
       bow: %{
         stock: bow.bow_string.source,
         reference: full.source,
         full_center: full.center,
         recorded_center: own.center,
         filed_pair: filed,
         filed_on_owner_screen: filed_on_own,
         reciprocal: filed_reverse,
         owner_center_control: own_control,
         pin_to_tail_on_full_screen: physical,
         reversed_pin_tail: physical_reverse,
         registered_bow_to_particular_pin: nil
       },
       galleries: Enum.map(built, fn {_, gallery} -> gallery end),
       terminal: %{
         from: terminal.from,
         turning: terminal.turning,
         pinning: terminal.pinning,
         e14: Map.drop(terminal.e14, [:term]),
         e14_binding: line.regarding.e14,
         additional_u: line.regarding.additional_u,
         law: terminal.law,
         installed_requirements: requirements,
         u13_workshop: u13,
         lexical_u17_reserve: lexical.reserve,
         e25_to_yt_start: extent.(e25, yt_start),
         e25_to_pin: extent.(e25, cob.pin),
         e25_back_extent: norm(return_vector),
         e25_back_dot_acquired_yt: dot(unit(return_vector), unit(yt_vector)),
         reverse_acquired_yt: scale(yt_vector, -1)
       },
       retained: %{
         interval: line.mark_reservation.acquired_interval,
         next_mark: line.mark_reservation.next_address,
         marks: line.mark_reservation.count,
         shortfall_to_one: line.mark_reservation.shortfall,
         e_appointment: line.e_appointment,
         developed: bend.developed,
         chord: bend.chord,
         signed_course: prefix,
         bar: forward,
         reverse_bar_control: reverse,
         water_table: Map.take(bend, [:topmost_relative_to_planes, :cuts]),
         reverse_water_table: Map.take(back_bend, [:topmost_relative_to_planes, :cuts]),
         second_pin: nil,
         supported_return: nil
       }
     }, line.exact_return}
  end)

[{"B", b, exact}, {"A", a, exact_a}] = rows
^exact = exact_a
true = a.acquired_native == b.acquired_native
true = extent.(a.cob.pin, CardRelationings.native_point(b.cob.pin, "B")) < tolerance

true =
  abs(a.bow.filed_on_owner_screen.parameter - b.bow.filed_on_owner_screen.parameter) < tolerance

true = abs(a.terminal.e25_to_pin - b.terminal.e25_to_pin) < tolerance
{:ok, ^before} = Grounding.read(owner)
{:ok, ^peer_before} = Grounding.read(foreign)

result = %{
  build: build,
  public_gallery_comparator: old["executable"],
  evidence_scope:
    "Existing independently authenticated synthetic B Holding; opposite chart read from B's source",
  exact_return_identity_preserved: true,
  unchanged_authenticated_rows: true,
  incompatible_owner_and_chart_refused: true,
  prepared: %{compatible_two: false, refusal: reason, sampled_indices: indices},
  charts: %{"B" => b, "A" => a},
  retained_hailing: %{
    exact_receipt: "d51901bef115afb2b41f867952aafabdea509c4cab38a8cf4bc428182bf1ec4b",
    issuer_turn: 1,
    recipient_turn: 0,
    source: "24583fef27b775a9ad92aa4801c33da3ea7bfee5"
  },
  human_stop: true
}

File.write!(output, [Jason.encode_to_iodata!(result, pretty: true), "\n"])
