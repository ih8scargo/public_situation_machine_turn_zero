# Documentary extraction from 66aadc96f. Local public examples only.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  AtRestConjoint,
  AtRestStagePlate,
  AtRestGroundwardIncidence,
  AtRestPlaneRegister,
  AtRestNettingSweep,
  AtRestBilateralPurchasing,
  AtRestCobRecognition,
  AtRestEmbodiedCob,
  AtRestPreparedCrossing,
  AtRestCenterThrough,
  AtRestGoldRing,
  AtRestSeventhBridge,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  CardThreshold,
  HelicalNext,
  NinthPerch,
  ProjectioningManifold,
  Computatorium,
  FurnishingSurface,
  ThereHereRegard,
  TransverseCircuit,
  BowStringRegard,
  TheatreStanding,
  SameMaterialSource,
  AtRestCenterRegarding,
  AtRestNativeIII,
  InauguralComingAboard,
  SameMaterialCourse,
  ResponsiveApproach,
  AtRestGaugeStationing,
  AtRestFiveAttachment,
  TheatreMotor,
  ClaspedSections,
  SeventhPivot,
  SeventhReference
}

[dest] = System.argv()
scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
crossing = AtRestScene.projectioning_crossing()
helix = HelicalNext.reference()
holding = "disposable signed Groundward Holding"

cmd = fn cards, op, attrs ->
  {:ok, next} = CardMotor.command(cards, :ft, op, Map.put(attrs, "holding", holding))
  next
end

door = InauguralComingAboard.prepared()
[_, pocket | _] = InauguralComingAboard.pockets(door)

{:ok, prospect} =
  InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

seated =
  Enum.reduce(
    [
      {"inaugural_seat", %{}},
      {"inaugural_within", %{"direction" => 1}},
      {"inaugural_rooming", %{"door" => door}},
      {"inaugural_confirm", %{"lock" => prospect}}
    ],
    CardMotor.initial(),
    fn {op, d}, s -> cmd.(s, op, d) end
  )

source = %{
  "path" => ["garden"],
  "descriptor" => %{"id" => "synthetic", "revision" => "synthetic-file-revision"}
}

draft = fn state, text, n ->
  state
  |> cmd.("ordinary_text", %{
    "draft_source" => source,
    "text" => text,
    "turn" => Integer.to_string(n)
  })
  |> cmd.("ordinary_square", %{"index" => 3})
end

open = fn state ->
  cmd.(state, "surface_open", %{
    "token" => FurnishingSurface.token(state, FurnishingSurface.ordinary_proposal(state))
  })
end

typed = seated |> cmd.("ordinary_aboard", %{}) |> draft.("E", 0)

first =
  cmd.(typed, "ordinary_regarding", %{
    "occasion" => FurnishingSurface.ordinary_occasion(typed),
    "action" => "point",
    "along" => 0,
    "pivot" => 0
  })
  |> open.()

turn = TheatreStanding.current_turn(first)
same = SameMaterialSource.read(first)

ground = %{folder: nil, file: nil, acquired_file: nil}

read = fn cards, ch, t ->
  ctx =
    BoundedStageOne.context(
      String.duplicate("0", 40),
      scene.geometry_revision,
      holding,
      %{turn: t},
      cards
    )

  AtRestConjoint.read(cards, sources, ch, ground, helix, ctx)
end

alias PublicSituationMachineTurnZero.Architecture.{ReceivedHailing}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, sub: 2, scale: 2, norm: 1, unit: 1]

# Same writer and synthetic /02 file as CR089. Only one original E.
actual = turn["reciprocalSuccession"]
road = FurnishingSurface.acquired_road(turn)
ledger = FurnishingSurface.read(typed)["authoredMarks"]
true = same.turn == turn and ledger["revision"] == actual["revision"]
true = length(same.marks) == 1
replay = SameMaterialSource.read(Jason.decode!(Jason.encode!(first)))

true =
  Map.delete(replay.binding, :token) == Map.delete(same.binding, :token) and
    replay.marks == same.marks

{:error, _} =
  CardMotor.command(first, :ft, "surface_open", %{
    "holding" => holding,
    "token" => FurnishingSurface.token(typed, FurnishingSurface.ordinary_proposal(typed))
  })

screens = ResponsiveApproach.source()["screens"]
law = Jason.decode!(File.read!("priv/grounding/twentieth/lawful-relationings.json"))
foot = Map.take(law["foot"], ~w(native comparison delta))
here = CardThreshold.source()["here"]
%{center: mid} = AtRestPreparedCrossing.registration(crossing.registration["corners"])
true = norm(sub(mid, here["center"])) < 1.0e-12
# Read-only condition demonstration from the existing public supplemental test.
rule = %{
  "count" => 2,
  "predicate" => "seated",
  "branch" => "through",
  "effect" => "return",
  "revision" => FurnishingSurface.digest("E")
}

{:ok, appointed, _, empty} = TheatreMotor.appoint_station(typed, rule)

tail = %{
  "incidence" => %{"forwardInsideSection" => true, "intersection" => [3, 1.63, -2]},
  "neighborDepths" => [-0.35, 0.35],
  "address" => ["synthetic", "tail"]
}

conditions =
  for {label, when_turn, near, far} <- [
        {"touch", 0, 0, 0.35},
        {"through", 0, -0.35, 0.35},
        {"reverse", 0, 0.35, -0.35},
        {"stale", 1, -0.35, 0.35}
      ],
      into: %{} do
    event = %{
      "from" => %{"from" => when_turn},
      "horn" => %{"tail" => Map.put(tail, "neighborDepths", [near, far])}
    }

    state = Map.put(appointed, "seventh_staging", event)
    result = TheatreMotor.stationary_rule(state)
    true = result == TheatreMotor.stationary_rule(state)
    true = result["result"] == "return" == (label == "through")
    {label, Map.take(result, ~w(throughby result ground materialCourse))}
  end

# The native held Cross has its own Door ONE source. No fabricated seat match.
door = InauguralComingAboard.prepared()
{:ok, c, _, _} = InauguralComingAboard.seat(CardMotor.initial(), %{"holding" => "own"})
{:ok, c, _, _} = InauguralComingAboard.within(c, 1)
{:ok, c, _, _} = InauguralComingAboard.elect_rooming(c, %{"door" => door})

{:ok, preview} =
  AtRestNativeIII.operate(
    "local",
    c,
    AtRestNativeIII.initial(),
    %{"action" => "bar-preview", "door" => door, "chart" => "A", "address" => [0.25, -0.125]},
    door
  )

ticket = AtRestNativeIII.read(c, preview, "local", door).bar.ticket

[_locked, crossed, returned] =
  Enum.scan(~w(bar-lock bar-cross bar-return), preview, fn op, st ->
    {:ok, next} =
      AtRestNativeIII.operate("local", c, st, %{"action" => op, "ticket" => ticket}, door)

    next
  end)

nil = AtRestNativeIII.read(c, returned, "foreign", door)[:bar_cross]

{:error, _} =
  AtRestNativeIII.operate(
    "local",
    c,
    returned,
    %{"action" => "bar-reclasp", "ticket" => "stale"},
    door
  )

# Public HarborLessonTest. A separate synthetic lesson. No real visitor route.
alias PublicSituationMachineTurnZero.Grounding.HarborLesson
lesson_text = "Order C A B. A precedes B; C follows B."

marks =
  lesson_text
  |> String.graphemes()
  |> Enum.with_index(1)
  |> Enum.map(fn {glyph, i} ->
    %{"address" => i, "mark" => glyph, "identity" => "fixture-mark-#{i}"}
  end)

source = %{
  kind: "acquired",
  id: "directed-source",
  term: "authored-term",
  index: 1,
  turn: %{
    "reciprocalSuccession" => %{
      "authoredMarks" => %{"revision" => "authored-term", "marks" => marks}
    }
  }
}

meta = %{
  extent: [1, 39],
  particular: lesson_text,
  file: %{"revision" => "file"},
  bearing: "provision"
}

{:ok, nil} = HarborLesson.offer(source, meta, %{transformation: "elected"}, false)

{:error, :lesson_marks_unavailable} =
  HarborLesson.offer(%{source | term: "stale"}, meta, %{transformation: "elected"}, true)

{:ok, lesson} = HarborLesson.offer(source, meta, %{transformation: "elected"}, true)
study = %{"pathway" => "verified-pathway", "sequence" => 9}

initial_record = HarborLesson.initial(lesson, study)

decisions =
  ~w(start continue start help decline continue start help enter resume continue start help cancel help decline help enter resume continue)

record =
  Enum.reduce(decisions, initial_record, fn action, rec ->
    packet = %{
      "revision" => rec["revision"],
      "condition" => lesson["revision"],
      "decision" => action
    }

    {:ok, n} = HarborLesson.advance(rec, lesson, packet)
    {:error, _} = HarborLesson.advance(n, lesson, packet)
    n
  end)

traces = record["events"] |> Enum.chunk_by(& &1["course"])

true =
  Enum.map(traces, fn events -> for %{"visit" => true, "mark" => mark} <- events, do: mark end) ==
    [
      ~w(first second),
      ~w(first second),
      ~w(first comparison first second),
      ~w(first comparison first second)
    ]

lesson_read = %{
  condition: lesson["condition"],
  original: Map.take(lesson, ~w(turn reference file revision)),
  text: lesson_text,
  first: lesson["first"]["range"],
  second: lesson["second"]["range"],
  routes:
    Enum.map(traces, fn events ->
      Enum.map(events, &Map.take(&1, ~w(mark decision mark_identity resumed_at visit)))
    end)
}

alias PublicSituationMachineTurnZero.Architecture.AtRestTableGauge
nil = AtRestTableGauge.treadmill_course(first, "foreign", "forward")

ticks =
  for direction <- ~w(forward reverse), into: %{} do
    q = AtRestTableGauge.treadmill_course(first, holding, direction)
    t = q.tick_seconds
    accel = if q.drive.reverse, do: -q.settings.working, else: q.settings.working

    packet = %{
      "distance" => q.drive.distance + accel * t * t / 2,
      "velocity" => accel * t,
      "reverse" => q.drive.reverse
    }

    result = AtRestTableGauge.treadmill_tick(q, packet)
    nil = result.station_arrival
    nil = AtRestTableGauge.treadmill_tick(q, %{packet | "reverse" => !q.drive.reverse})
    nil = AtRestTableGauge.treadmill_tick(q, %{packet | "distance" => q.drive.distance})

    {direction,
     %{
       first:
         Map.take(q, [
           :road_segment,
           :drive,
           :road_pose,
           :tick_seconds,
           :settings,
           :course,
           :filed_section_comparison
         ]),
       packet: packet,
       read:
         Map.take(result, [
           :realized_pose,
           :station_arrival,
           :refusal,
           :road_point,
           :displacement_components
         ]),
       gauge: AtRestTableGauge.station_reference(result.realized_pose.origin, "A")
     }}
  end

# Each owner would enter through its own finite frame. Only the issued one and
# its opposite comparison are available locally. Keep their origins unchanged.
plane = turn["plane"]
[a, b, c1, d] = plane["corners"]
[u, v, n] = plane["basis"]
reverse = %{plane | "corners" => [d, c1, b, a], "basis" => [u, scale(v, -1), scale(n, -1)]}
common = ReceivedHailing.common(plane, reverse)
nil = ReceivedHailing.common(plane, turn["precedingPlane"])

transported =
  for original_p <- plane["corners"] do
    loc = CardThreshold.chart(original_p, plane["center"], plane["basis"])
    world = CardThreshold.resolve(loc, plane["center"], plane["basis"])
    across = CardThreshold.chart(world, reverse["center"], reverse["basis"])
    back = CardThreshold.resolve(across, reverse["center"], reverse["basis"])
    true = norm(sub(original_p, back)) < 1.0e-12
    %{point: original_p, local: loc, across: across, back: back}
  end

signed =
  for ch <- ~w(A B), into: %{} do
    sign = &CardRelationings.point(&1, ch)
    vec = &ClaspedSections.vector(&1, ch)
    same_read = SameMaterialCourse.read(first, ch, same.binding.token, 1)
    nil = SameMaterialCourse.read(first, ch, same.binding.token, 2)
    nil = SameMaterialCourse.read(first, ch, "wrong", 1)
    true = same_read.occurrence.identity == hd(ledger["marks"])["identity"]

    reread =
      SameMaterialCourse.read(Jason.decode!(Jason.encode!(first)), ch, replay.binding.token, 1)

    true = reread.occurrence == same_read.occurrence and reread.crossing == same_read.crossing
    # Guard exercise patterned on AtRestPreparedCrossingTest. This synthetic envelope
    # is separate from both an actual receipt and the authoritative E on the Road.
    proof = %{
      "identity" => %{
        "crossing" => "trial",
        "folder" => "fixture",
        "file" => "common",
        "turn" => 0
      },
      "prepared_four" => %{"ordered_four" => crossing.registration["corners"]},
      "selection" => %{"source" => crossing.source, "reference" => "trial", "road" => "fixture"},
      "reference" => "synthetic-test-only",
      "originating_occurrence" => "test",
      "phase" => "locative PRETEND"
    }

    current = %{
      folder: "fixture",
      turn: 0,
      files: %{prepared: %{status: "registered", file: "common"}}
    }

    prepared = AtRestPreparedCrossing.read(proof, current, ch)
    nil = AtRestPreparedCrossing.read(proof, %{current | turn: 1}, ch)
    nil = AtRestPreparedCrossing.read(proof, %{current | folder: "foreign"}, ch)

    nil =
      AtRestPreparedCrossing.read(put_in(proof, ["selection", "reference"], "other"), current, ch)

    original = read.(first, ch, 1)
    p = original.tupleship.stage_plate
    pane = Enum.at(original.axle_regarding.studies, 2).evidence

    line = fn st ->
      card = AtRestGoldRing.card_purchase(AtRestNativeIII.read(c, st, "local", door), ch)

      Map.take(card, [
        :face,
        :point,
        :reference,
        :datum,
        :line,
        :offset,
        :inverse,
        :state,
        :door,
        :pocket,
        :address,
        :first_missing
      ])
    end

    gold = line.(crossed)
    ^gold = line.(returned)
    # Structural control on this recorded Screen only. No accepted Hailing or second-owner grant.
    signed_screen =
      BowStringRegard.with_recorded(
        BowStringRegard.read(TransverseCircuit.longhouse_wall(), ch),
        turn,
        ch
      ).own_screen

    g = AtRestPlaneRegister.local_groundward(%{}, ch)

    stage = %{
      chart: ch,
      registration: nil,
      turn: turn["index"],
      center: %{point: signed_screen.center, corners: signed_screen.corners, screen: nil},
      receiving_here: g.grounded_here,
      path: %{term: ledger["revision"]}
    }

    clip = AtRestEmbodiedCob.harbor_clip(stage, "center")

    clip =
      put_in(clip, [:surface, :source], "same /02 recorded Screen as four-unit self-control only")

    gi = AtRestGroundwardIncidence.read(clip, crossing, %{})

    registered =
      AtRestCenterThrough.read(
        Map.put(clip, :groundward_incidence, gi),
        first,
        holding,
        nil,
        "center"
      )

    foreign =
      AtRestCenterThrough.read(
        Map.put(clip, :groundward_incidence, gi),
        first,
        "foreign",
        nil,
        "center"
      )

    nil = foreign.cob.comparison
    true = registered.cob.comparison != nil

    sides =
      AtRestBilateralPurchasing.centered(
        clip.surface.center,
        AtRestCenterThrough.five_targets(clip.surface),
        %{},
        ch
      )

    ctr = ProjectioningManifold.crossing_regard(crossing, ch)
    cam = ProjectioningManifold.table_camera_regard(gi.near.corners, gi.near.center, ch)
    # Finite directed trials. No ACTUAL substitutions. Native checks on each registered face.
    faces = %{
      front: pane.aperture.lower,
      rear: pane.aperture.upper,
      ninth: p.opening.near,
      ninthRear: p.opening.far,
      common: gi.near.corners,
      monitor: gi.monitor.corners,
      screen: signed_screen.corners,
      perch: Enum.map(screens["perch"], sign)
    }

    origins = %{
      near: gi.gallery.threshold,
      originating: g.grounded_here.center,
      upstanding: g.raised_reference.center
    }

    trials =
      for {office, target} <- [near: :front, originating: :common, upstanding: :ninth],
          into: %{} do
        origin = origins[office]
        [a, b, d, _] = face = faces[target]
        center = scale(add(a, d), 0.5)
        aim = unit(sub(center, origin))
        outside = unit(sub(add(center, sub(b, a)), origin))

        checks =
          for {id, ray} <- [
                center: aim,
                outside: outside,
                parallel: unit(sub(b, a)),
                backward: scale(aim, -1),
                equal: vec.([0, :math.sqrt(0.5), :math.sqrt(0.5)])
              ],
              into: %{} do
            hit = ProjectioningManifold.finite_incidence(face, origin, ray)

            verdict =
              cond do
                is_nil(hit) -> :parallel
                hit.parameter <= 0 -> :backward_or_on
                !hit.inside -> :outside
                true -> :forward
              end

            {id,
             %{
               vector: ray,
               hit: hit,
               verdict: verdict,
               back: if(hit, do: sub(hit.point, scale(ray, hit.parameter)))
             }}
          end

        %{
          center: %{verdict: :forward},
          outside: %{verdict: :outside},
          parallel: %{verdict: :parallel},
          backward: %{verdict: :backward_or_on}
        } = checks

        {office, %{source: origin, reference_only: target, cuts: checks}}
      end

    filed = Enum.map(Enum.take(screens["here"], 4), sign)
    elected = %{corners: signed_screen.corners}

    sweep =
      AtRestNettingSweep.comparison(AtRestNettingSweep.references(g, ch), filed, elected, ch)

    centered =
      AtRestNettingSweep.centered(sweep, %{crossing: %{corners: filed}, seat: p.seat}, elected)

    samples =
      if sweep && sweep.finite do
        t = sweep.last_contact

        for {lo, hi} <- [{0, t}, {t, t}, {t, t + 0.001}, {t + 0.001, t + 0.001}, {t + 0.001, t}],
            do: %{from: lo, to: hi, read: AtRestNettingSweep.sample(sweep, lo, hi)}
      end

    survey =
      AtRestGaugeStationing.read(ch, %{
        registration: nil,
        screen: nil,
        term: ledger["revision"],
        road: road["registration"],
        selected_section: %{authored_extent: [1, 1]}
      })

    pv = SeventhPivot.reference().charts[ch]

    moving =
      for frame <- pv.frames,
          do:
            Map.take(frame, [
              :angle,
              :stations,
              :fixed_slice,
              :moving_slice,
              :half,
              :rise_26,
              :endpoint_28_separation
            ])

    {ch,
     %{
       prepared: prepared,
       legs: %{six: pv.six, eight: pv.eight, frames: moving},
       screen: signed_screen,
       face: faces,
       origins: origins,
       cuts: trials,
       chart: ch,
       axes: Map.new(Computatorium.axes(), fn {k, v} -> {k, vec.(v)} end),
       foot: Enum.map(foot["comparison"], sign),
       opening: p.opening,
       seat: p.seat,
       ninth: p.ninth,
       glass: Map.take(pane, [:candidate, :signed_aperture_to_rear, :monitor, :aperture]),
       detent: Map.take(p.pretending, [:detents, :detent_reference]),
       stand: AtRestStagePlate.marks(first, ch).acquired,
       material:
         Map.take(same_read || %{}, [
           :occurrence,
           :terminal,
           :crossing,
           :presentation,
           :receiver,
           :acquisition
         ]),
       e: gi.e,
       common: Map.take(ctr, [:center, :diagonals, :common_square_binding, :installed_crossing]),
       square_binding: gi.sq_binding,
       side: Enum.map(sides.sides, &Map.take(&1, [:id, :face, :origin])),
       gold: gold,
       comparison: registered.cob,
       gallery: gi.gallery.threshold,
       selected: registered.selected.five,
       camera: cam,
       relay: centered,
       samples: samples,
       sweep: Map.take(sweep || %{}, [:finite, :last_contact, :travel, :receiver, :framing]),
       bridge: AtRestSeventhBridge.read(turn, survey),
       gauge: Map.take(survey, [:stationings, :station_arrival, :monitor_entry]),
       turning: AtRestCobRecognition.through_alongs(ch).return_course,
       u13: AtRestCenterRegarding.caging_return(helix, ch).u13,
       foot_axis: vec.([1, 0, 0]),
       pivot: SeventhPivot.reference().charts[ch].hinge
     }}
  end

out = %{
  executable: "66aadc96ff5cf6f46475046392de5051759df48a",
  charts: signed,
  surfacePair: %{common: common, transport: transported},
  lesson: lesson_read,
  ticks: ticks,
  token_unchanged: replay.binding.token == same.binding.token,
  lawfulFoot: foot,
  here: here,
  registration: crossing.registration,
  optical: Computatorium.registration().optics,
  perch: Map.take(NinthPerch.read(), [:origin, :aperture, :optics, :readable]),
  nativeE: ThereHereRegard.opening(),
  word: SeventhReference.inscription_ancestry(),
  marks: Map.take(ledger, ~w(revision marks source region count)),
  road: Map.take(road, ~w(identity interval source path developed chord pocket)),
  original: Map.take(turn, ~w(index preceding bearing address aperture plane precedingPlane)),
  conditions: Map.put(conditions, "empty", Map.take(empty, ~w(throughby result ground))),
  rule: rule,
  seam: Map.take(AtRestGoldRing.structural_comparison(), [:source, :displacement, :delta, :legs]),
  crossRefusal: AtRestFiveAttachment.course(nil, nil, nil)
}

File.write!(dest, Jason.encode!(out) <> "\n")
