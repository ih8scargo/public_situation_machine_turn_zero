# Native read-only fixture. No material command, Hailing issue or Hailing copy.
alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AcquiredTail,
  AtRestConjoint,
  AtRestEmbodiedCob,
  AtRestHarbor,
  AtRestLetterClosure,
  AtRestScene,
  AtRestStorybooking,
  BoundedStageOne,
  CardRelationings,
  ContinuityProduction,
  HelicalNext,
  InscriptionResolution,
  ProjectioningManifold
}

alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

[fixtures, seal, output] = System.argv()
app = :public_situation_machine_turn_zero
"psm_thirtieth_restep_earline_cr206_owner" = db = System.fetch_env!("PSM_TEST_DATABASE")
Application.put_env(app, :dev_routes, true)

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
"54ff1314a19d0ac3d6aa37d383bda2d5bed6c777" = build = String.trim(revision)
data = fn path -> path |> File.read!() |> Jason.decode!() end
names = data.(fixtures)
geometry = data.(seal)["geometry"]

login = fn side ->
  {:ok, token} = CoStewardingProfile.authenticate(names[side], "synthetic-private-passphrase")
  token
end

owner = login.("b")
foreign = login.("a")
{:ok, before} = Grounding.read(owner)
{:ok, foreign_before} = Grounding.read(foreign)
cards = before["cardMotor"]
holding = before["folder"]["id"]
revision_guard = [before["scope"], before["revision"], cards["sequence"]]
context = %{owner: owner, holding: holding, receiver_revision: revision_guard}
nil = Grounding.here_engaging(owner, holding, revision_guard, "B")
nil = ContinuityProduction.source_line(cards, holding, "B", foreign, revision_guard)
nil = ContinuityProduction.source_line(cards, holding, "invalid", owner, revision_guard)

scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})

phase_context =
  BoundedStageOne.context(build, scene.geometry_revision, "tail-b", %{turn: 1}, cards)

grounding = %{folder: nil, file: nil, acquired_file: nil}
provision = HelicalNext.reference()
wall = AtRestHarbor.wall_source()
cages = InscriptionResolution.letters()
25 = length(cages)
e25 = List.last(cages)
"inscription-letter-25" = e25["id"]
samples = e25["samples"]
terminal = List.last(samples)
prev = Enum.at(samples, -2)
tol = 1.0e-9
near = fn a, b -> norm(sub(a, b)) < tol end

measure = fn points ->
  points |> Enum.chunk_every(2, 1, :discard) |> Enum.sum_by(fn [a, b] -> norm(sub(b, a)) end)
end

cage_rows =
  Enum.map(cages, fn cage ->
    path = Enum.map(cage["samples"], & &1["point"])
    [first, last] = [hd(path), List.last(path)]

    %{
      id: cage["id"],
      glyph: cage["letter"],
      first: first,
      last: last,
      sample_count: length(path),
      developed: measure.(path),
      chord: norm(sub(last, first))
    }
  end)

cage_path = Enum.flat_map(cages, fn cage -> Enum.map(cage["samples"], & &1["point"]) end)

bridges =
  cage_rows
  |> Enum.chunk_every(2, 1, :discard)
  |> Enum.map(fn [l, r] -> norm(sub(r.first, l.last)) end)

sum = Enum.sum_by(cage_rows, & &1.developed)
true = abs(measure.(cage_path) - sum - Enum.sum(bridges)) < tol

normal =
  unit(
    cross(
      unit(terminal["tangent"]),
      unit(sub(List.last(terminal["edges"]), hd(terminal["edges"])))
    )
  )

angle = fn x, y ->
  cosine = dot(unit(x), unit(y)) |> max(-1.0) |> min(1.0)
  :math.acos(cosine) * 180 / :math.pi()
end

rows =
  Map.new(~w(B A), fn chart ->
    sign = &CardRelationings.point(&1, chart)
    sing = &CardRelationings.native_point(&1, chart)
    vector = fn x -> sub(sign.(x), sign.([0, 0, 0])) end
    t = sign.(terminal["point"])
    approach = vector.(terminal["tangent"])
    sampled_tangent = unit(sub(t, sign.(prev["point"])))
    line = ContinuityProduction.source_line(cards, context, chart)
    cob = AtRestStorybooking.cob(cards, chart)
    acquired = AcquiredTail.read(cards, chart)
    1 = line.turn
    1 = cob.turn
    nil = cob.mounting
    nil = cob.release
    nil = line.regarding.e14.binding
    nil = line.regarding.e14.segment_addresses

    existing =
      AtRestConjoint.read(cards, sources, chart, grounding, provision, phase_context).oag_regarding

    direction_study = Enum.find(existing.studies, &(&1.id == "C")).evidence
    eye_study = Enum.find(existing.studies, &(&1.id == "B")).evidence
    e_study = Enum.find(existing.studies, &(&1.id == "D")).evidence
    nil = e_study.e_alignment
    true = Enum.all?(direction_study.courses, &is_nil(&1.actual_support))

    far = geometry[chart]["far"]

    stage = %{
      chart: chart,
      center: %{point: far["center"], corners: far["corners"], screen: :public_geometry},
      path: %{term: :public_geometry},
      turn: 1,
      registration: :public_geometry,
      receiving_here: %{center: sign.([3, 2.4, -3])}
    }

    plate =
      Map.new(~w(toward-here center out), fn side ->
        {side, AtRestEmbodiedCob.harbor_clip(stage, side)}
      end)

    closure =
      AtRestLetterClosure.read(cards, context, plate["center"], "ROOMING/01", "spatial", %{})

    face_on =
      AtRestLetterClosure.read(cards, context, plate["center"], "ROOMING/01", "face-on", %{})

    true = face_on.e.paths == closure.e.paths
    true = near.(closure.trial.e25, t)
    true = abs(closure.trial.separation - 4.727843060) < tol
    true = closure.lexical.exact_complement
    nil = closure.lexical.reserve.signed_metric_interval

    false =
      AtRestLetterClosure.read(cards, context, plate["center"], "ROOMING/01", "face-on", %{
        "line_term" => "stale"
      })

    ground = plate["center"].grounded.center
    eye = plate["center"].visual.toward
    camera = plate["center"].grounded.camera
    false = near.(eye, camera)

    directions =
      Map.new([xt_toward_yt: cob.xt_toward_yt, yt_toward_yt: cob.yt_toward_yt], fn {name,
                                                                                    [from, toward]} ->
        %{
          current_endpoints: [from, toward],
          reverse: [toward, from],
          e25_to_from: norm(sub(from, t)),
          e25_to_toward: norm(sub(toward, t)),
          angle_to_reversed_filed_tangent: angle.(sub(toward, from), scale(approach, -1)),
          angle_to_direct_ground_bearing: angle.(sub(toward, from), sub(ground, t))
        }
        |> then(&{name, &1})
      end)

    wall_face = Enum.map(wall.face, sign)
    [wa, wb, _, wd] = wall_face
    wn = unit(cross(sub(wb, wa), sub(wd, wa)))
    wall_signed_distance = dot(sub(t, wa), wn)
    wall_ray = ProjectioningManifold.incidence(wall_face, t, scale(approach, -1))

    {chart,
     %{
       terminal: %{
         point: t,
         incoming_tangent: approach,
         sampled_tangent: sampled_tangent,
         sampled_to_registered_angle: angle.(approach, sampled_tangent),
         normal: vector.(normal),
         exact_inverse: norm(sub(sing.(t), terminal["point"])),
         reversed_tangent: scale(approach, -1),
         ordered_reverse_cage_path_ends: [t, sign.(hd(cage_path))],
         straight_comparison_to_held_ground: %{
           endpoints: [t, ground],
           developed: norm(sub(t, ground)),
           bearing: unit(sub(ground, t)),
           angle_from_reverse_tangent: angle.(sub(ground, t), scale(approach, -1))
         },
         wall: %{
           id: wall.id,
           origin: sign.(wall.origin),
           signed_distance: wall_signed_distance,
           reverse_tangent_infinite_ray: wall_ray
         }
       },
       distinct_refs: %{
         e14: closure.trial.post_center,
         e25: t,
         sep: closure.trial.separation,
         structural_point: closure.cob_out.from,
         structural_tip: closure.cob_out.toward,
         structural_extent: closure.cob_out.extent,
         ground: ground,
         eye: eye,
         camera: camera,
         clip_choices:
           Map.new(plate, fn {choice, v} ->
             {choice,
              %{
                tip: v.clip.tip,
                extent: v.clip.signed_extent,
                from_ground: norm(sub(v.clip.tip, ground)),
                center_held: v.surface.center,
                corners: v.surface.corners,
                candidate_monitor: v.visual.center_finite
              }}
           end)
       },
       current_acquired: %{
         head: cob.head,
         tail: cob.tail,
         pin_as_registered: cob.pin,
         predecessor: acquired && acquired.previous,
         opening: cob.opening,
         e25_to_acquired_tail: norm(sub(cob.tail, t)),
         e25_to_pin: norm(sub(cob.pin, t)),
         turn: line.turn,
         two: cob.two,
         three: cob.three,
         seventh: cob.seventh,
         directions: directions,
         mounting: cob.mounting
       },
       standing_oag: %{
         bar: direction_study.bar,
         courses: direction_study.courses,
         eye: eye_study.origin,
         e_alignment: e_study.e_alignment,
         accepted_harbor_input: nil
       },
       lexical_reservation: %{
         reserve: closure.lexical.reserve,
         ordered: closure.lexical.ordered,
         metric_bar_measure: closure.law.ordered_signed_measure
       },
       held_u13: closure.u13
     }}
  end)

for field <- [:point, :reversed_tangent, :normal] do
  coordinate =
    if field == :point,
      do: CardRelationings.native_point(rows["B"].terminal[field], "B"),
      else:
        sub(
          CardRelationings.native_point(rows["B"].terminal[field], "B"),
          CardRelationings.native_point([0, 0, 0], "B")
        )

  true = near.(coordinate, rows["A"].terminal[field])
end

{:ok, ^before} = Grounding.read(owner)
{:ok, ^foreign_before} = Grounding.read(foreign)

result = %{
  executable: build,
  owner_scope: "fresh synthetic B acquired Line, with separately checked public Harbor geometry",
  charts: rows,
  cages: cage_rows,
  complete_filed_bunting_a: cage_path,
  cage_path_developed: measure.(cage_path),
  cage_chord: norm(sub(List.last(cage_path), hd(cage_path))),
  cage_bridges: bridges,
  same_owner_native_return: true,
  compatible_prepared_two: false,
  terminal_to_pinning_binding: nil,
  e25_turning_bearing_registration: nil,
  human_stop: true
}

File.write!(output, [Jason.encode_to_iodata!(result, pretty: true), "\n"])
