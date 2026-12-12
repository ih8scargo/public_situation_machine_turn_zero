alias PublicSituationMachineTurnZero.Architecture.{
  AtRestFurnishing,
  AtRestHarbor,
  AtRestNativeIII,
  AtRestRecursive,
  AtRestScene,
  AtRestSeatBack,
  AtRestSuccessor,
  AtRestTableGauge,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  ClaspedSections,
  HarborMouthing,
  InauguralComingAboard,
  InscriptionResolution,
  ProjectioningLaw,
  ResponsiveApproach,
  SeatEqualization,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon

[build | options] = System.argv()
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^build = String.trim(head)

{law_blob, 0} =
  System.cmd("git", [
    "rev-parse",
    "HEAD:lib/public_situation_machine_turn_zero/architecture/projectioning_law.ex"
  ])

scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
cards = CardMotor.initial()
harbor = AtRestHarbor.read(sources)
section = harbor.harbor.gauge.section
[gauge_from, gauge_to] = section
[low, high] = harbor.harbor.gauge.bounds
slope = MaterialRibbon.sub(gauge_to, gauge_from)

# Independent slab intersection for the native Seat-back. Off-stock parallel
# controls and segments which never reach the stock keep their own refusal.
slab = fn a, b, lo, hi ->
  {start, finish} =
    Enum.zip([a, b, lo, hi])
    |> Enum.reduce({0.0, 1.0}, fn {from, toward, lower, upper}, {entry, exit} ->
      d = toward - from

      if abs(d) < 1.0e-14 do
        if from >= lower and from <= upper, do: {entry, exit}, else: {1.0, 0.0}
      else
        [first, last] = Enum.sort([(lower - from) / d, (upper - from) / d])
        {max(entry, first), min(exit, last)}
      end
    end)

  if start <= finish, do: [start, finish]
end

[entry, exit] = expected = slab.(gauge_from, gauge_to, low, high)
true = expected == harbor.harbor.gauge.seat_back
reverse = slab.(gauge_to, gauge_from, low, high)

true =
  Enum.zip_with(reverse, [1 - exit, 1 - entry], fn a, b -> abs(a - b) end) |> Enum.max() < 1.0e-12

nil =
  slab.(
    MaterialRibbon.add(gauge_from, [1, 0, 0]),
    MaterialRibbon.add(gauge_to, [1, 0, 0]),
    low,
    high
  )

solid = Enum.map(expected, &MaterialRibbon.add(gauge_from, MaterialRibbon.scale(slope, &1)))
extent = MaterialRibbon.norm(MaterialRibbon.sub(List.last(solid), hd(solid)))
true = extent > 0
four = harbor.harbor.four
true = four.center.inside && four.center.parameter > 0 && !four.off_face.inside
true = four.inverse_residual < 1.0e-12
phase = BoundedStageOne.phase_registration(sources)
true = abs(phase.margin + 0.15) < 1.0e-9
nil = phase.opened_yt_toward_yt.moving_pan_polygon

for chart <- [:a, :b] do
  true = phase.closed_eye[chart].hit.inside
  false = phase.closed_light[chart].hit.inside
end

nil = ClaspedSections.valve().installed_actuation

mouthing = Map.new(["A", "B"], &{&1, HarborMouthing.read(cards, &1)})
{inlet_source, survey_start, inlet} = HarborMouthing.inlet_mark()
true = mouthing["A"]["inlet"] == inlet
true = mouthing["B"]["inlet"] == CardRelationings.point(inlet, "B")
nil = HarborMouthing.candidate(cards)
gauge = AtRestTableGauge.gauge()
"THIS ONE OSCILLATIONING AIRINESS GAUGE" = gauge.title
refusal_now = ProjectioningLaw.read(phase)
{:error, integrated} = ProjectioningLaw.require_integrated(refusal_now)

{:error, _} =
  ProjectioningLaw.require_integrated(
    ProjectioningLaw.read(phase, tl(InscriptionResolution.letters()))
  )

floor = sources["gallery-floor"]
civic = AtRestFurnishing.read(sources, cards)
framing = AtRestRecursive.read(cards, sources, nil)
seat = SeatEqualization.read(cards)
true = sources["seat-cushion"].registration.bounds == seat["airCourse"]["cushionTrial"]
true = is_list(framing.voicing) && length(framing.voicing) >= 2

true =
  Enum.all?(1..8, &Map.has_key?(sources, "ROOMING/" <> String.pad_leading(to_string(&1), 2, "0")))

door = ResponsiveApproach.rooming("ROOMING/01")
[f1, f2] = InauguralComingAboard.pockets(door["id"])
[] = InauguralComingAboard.pockets("ROOMING/02")

{:error, right_door_refusal} =
  AtRestNativeIII.operate(
    nil,
    cards,
    AtRestNativeIII.initial(),
    %{"action" => "door"},
    "ROOMING/02"
  )

first_pocket =
  Enum.reduce(
    [
      {"inaugural_seat", %{}},
      {"inaugural_within", %{"direction" => 1}},
      {"inaugural_rooming", %{"door" => door["id"]}},
      {"inaugural_confirm",
       %{
         "lock" =>
           elem(
             InauguralComingAboard.prospect(
               door["id"],
               f1["key"],
               [0, 0],
               ResponsiveApproach.initial()
             ),
             1
           )
       }}
    ],
    cards,
    fn {operation, data}, state ->
      {:ok, next} = CardMotor.command(state, :ft, operation, Map.put(data, "holding", "personal"))
      next
    end
  )

{:ok, authored} =
  CardMotor.command(first_pocket, :ft, "ordinary_text", %{
    "text" => "Disposable continuity witness",
    "turn" => "0"
  })

candidate = InauguralComingAboard.successor_candidate(authored)
address = [0.03, -0.02]

{:ok, lock} =
  InauguralComingAboard.successor_prospect(
    authored,
    Map.merge(candidate, %{"address" => address, "placement" => "from-within"})
  )

{:ok, continued} =
  CardMotor.command(authored, :ft, "inaugural_successor", %{
    "holding" => "personal",
    "face" => "A",
    "lock" => lock,
    "expected_sequence" => authored["sequence"]
  })

nil = TheatreStanding.current_turn(continued)
restored = AtRestNativeIII.read(continued, AtRestNativeIII.initial())
seatback = AtRestSeatBack.read(continued, sources)
framing_return = AtRestSuccessor.read(continued, "personal")
second_reader = Enum.find(seatback.receivers, &(&1.key == f2["key"]))
second_framing = Enum.find(framing_return.pockets, &(&1.key == f2["key"]))
true = second_framing.native_receipt and second_reader.native_receipt
^address = second_reader.address
true = seatback.pocket == f2["key"]
true = restored.receipt.pocket == f1["key"]

record = %{
  build: build,
  geometry: scene.geometry_revision,
  law_blob: String.trim(law_blob),
  harbor: %{
    section: section,
    seat_back_bounds: [low, high],
    positive_four: four.center,
    exterior_four: four.off_face,
    inverse_residual: four.inverse_residual,
    blocked_a: solid,
    blocked_b: Enum.map(solid, &CardRelationings.point(&1, "B")),
    interval: expected,
    reversed_interval: reverse,
    through_stock_extent: extent,
    offset_slab_miss: true,
    mouthing_source: inlet_source,
    survey_start: survey_start,
    inlet_a: inlet,
    inlet_b: mouthing["B"]["inlet"],
    no_authored_occasion: is_nil(mouthing["A"]["occasion"]),
    no_horn_gauge_without_exact_turn: true,
    distinct_from_real_receipt: true
  },
  phase: %{
    source: phase.source,
    pan_margin: phase.margin,
    eye: phase.closed_eye,
    light: phase.closed_light,
    opened: phase.opened_yt_toward_yt,
    integrated_refusals: integrated
  },
  anatomy: %{
    seat: sources["seat"].origin,
    eye: sources["regarding-eye"].origin,
    cushion: sources["seat-cushion"].registration.bounds,
    air_course: seat["airCourse"],
    mixing: sources["mixing-down-under"].registration,
    floor: hd(floor.shapes).points,
    sources:
      Map.new(
        Map.take(
          sources,
          ~w(seat seat-cushion seat-back seat-underside mixing-down-under gallery-floor ROOMING/01 ROOMING/02
      seated-human regarding-eye bodily-cob working-seam)
        ),
        fn {k, v} -> {k, v.source} end
      ),
    body_and_voice_paths: %{voice: framing.voicing, body_segments: length(framing.body)},
    civic_sections: Map.keys(civic)
  },
  successors: %{
    door: Map.take(door, ~w(id thresholdSource floorSource tableSource)),
    first: restored.receipt.pocket,
    current: seatback.pocket,
    address: address,
    reader_address: second_reader.address,
    framing_signed: second_framing.native_receipt,
    first_predecessor_held: true,
    door_two: right_door_refusal
  }
}

IO.puts(Jason.encode!(record))

if options != [] do
  [candidate_commit] = options
  files = ~w(bounded_stage_one projectioning_law)
  Code.compiler_options(ignore_module_conflict: true)

  for file <- files do
    source_path = "lib/public_situation_machine_turn_zero/architecture/#{file}.ex"
    {source, 0} = System.cmd("git", ["show", "#{candidate_commit}:#{source_path}"])
    Code.compile_string(source, source_path)
  end

  registry =
    apply(ProjectioningLaw, :harbor_mouthing, [
      harbor,
      BoundedStageOne.phase_registration(sources),
      cards
    ])

  for face <- ["A", "B"] do
    read = registry.charts[face]
    true = read.regarding.available
    "REFUSED" = read.passage.standing
    ^expected = read.passage.interval
    true = abs(read.passage.extent - extent) < 1.0e-12
    true = read.passage.signed_block == Enum.map(solid, &CardRelationings.point(&1, face))
    false = read.passage.closed_light.inside
    nil = read.passage.opened_polygon
  end

  IO.puts(
    Jason.encode!(%{
      candidate_source_only: candidate_commit,
      result: registry,
      comparison:
        "Recompiled two exact changed native modules in an isolated process against the pinned served BEAM. No browser activation inferred."
    })
  )
end

if function_exported?(ProjectioningLaw, :horn_trials, 0) do
  trials = apply(ProjectioningLaw, :horn_trials, [])
  baseline = %{"ship" => "approaching", "hand" => 1}
  {:ok, a} = apply(ProjectioningLaw, :horn_regarding, [trials, phase, cards, "A", baseline])
  {:ok, b} = apply(ProjectioningLaw, :horn_regarding, [trials, phase, cards, "B", baseline])

  {:ok, other} =
    apply(ProjectioningLaw, :horn_regarding, [
      trials,
      phase,
      cards,
      "A",
      %{baseline | "hand" => -1}
    ])

  {:ok, own} =
    apply(ProjectioningLaw, :horn_regarding, [
      trials,
      phase,
      cards,
      "A",
      %{baseline | "ship" => "own"}
    ])

  nil = own.ribbon
  nil = b.receiving.assent
  true = a.receiving.prepared_face != b.receiving.prepared_face
  true = a.ribbon.trace == b.ribbon.trace
  true = Enum.at(a.ribbon.trace, 4).normal != Enum.at(other.ribbon.trace, 4).normal
  release = fn params -> apply(ProjectioningLaw, :horn_release, [phase, params]) end
  request = Map.put(baseline, "receiver", phase.receiver)
  {:error, unqualified} = release.(request)
  {:error, duplicate} = release.(Map.put(request, "already_rolled", true))
  {:error, outside} = release.(%{request | "receiver" => "ROOMING/02"})

  IO.puts(
    Jason.encode!(%{
      horn: %{
        build: build,
        a: Enum.at(a.ribbon.trace, 4),
        b: Enum.at(b.ribbon.trace, 4),
        opposed: Enum.at(other.ribbon.trace, 4),
        b_receiving: b.receiving,
        unqualified: unqualified,
        duplicate: duplicate,
        wrong_receiver: outside,
        own_ship_ribbon: own.ribbon
      }
    })
  )
end
