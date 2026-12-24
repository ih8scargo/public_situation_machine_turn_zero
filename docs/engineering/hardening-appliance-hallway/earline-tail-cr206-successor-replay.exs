# Run with the isolated Tail B copied CR-206 cabinet and development-only native read.
alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestEmbodiedCob,
  AtRestLetterClosure,
  CardRelationings,
  ContinuityProduction,
  ResponsiveApproach
}

alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [dot: 2, norm: 1, scale: 2, sub: 2]

[fixture_path, served_path, output] = System.argv()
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
{build, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"54ff1314a19d0ac3d6aa37d383bda2d5bed6c777" = build = String.trim(build)

fixtures = fixture_path |> File.read!() |> Jason.decode!()
sealed = served_path |> File.read!() |> Jason.decode!()
"dc5044ae0547c62776f5b7f85ac3801c99f418c5" = sealed["executable"]

login = fn key ->
  {:ok, token} = CoStewardingProfile.authenticate(fixtures[key], "synthetic-private-passphrase")
  token
end

b = login.("b")
a = login.("a")
{:ok, current} = Grounding.read(b)
{:ok, other} = Grounding.read(a)
cards = current["cardMotor"]
holding = current["folder"]["id"]
guard = [current["scope"], current["revision"], cards["sequence"]]
context = %{owner: b, holding: holding, receiver_revision: guard}
nil = Grounding.here_engaging(b, holding, guard, "B")
nil = ContinuityProduction.source_line(cards, holding, "B", a, guard)
tol = 1.0e-9
eq = fn x, y -> norm(sub(x, y)) < tol end
room_ids = Enum.map(ResponsiveApproach.doors(%{locality: nil}), & &1["id"])

records =
  Map.new(~w(B A), fn chart ->
    source = sealed["geometry"][chart]["far"]
    line = ContinuityProduction.source_line(cards, context, chart)
    1 = line.turn
    # Public finite source geometry for the view comparison. No private Harbor ticket is issued.
    stage = %{
      chart: chart,
      center: %{point: source["center"], corners: source["corners"], screen: :geometry},
      path: %{term: :public_geometry},
      turn: 1,
      registration: :public_geometry,
      receiving_here: %{center: CardRelationings.point([3, 2.4, -3], chart)}
    }

    clip = AtRestEmbodiedCob.harbor_clip(stage, "center")
    base_room = hd(room_ids)
    also = AtRestLetterClosure.read(cards, context, clip, base_room, "spatial", %{"wedge" => 0})

    false =
      AtRestLetterClosure.read(cards, context, clip, base_room, "face-on", %{
        "wedge" => 0,
        "line_term" => "stale synthetic TERM"
      })

    false =
      AtRestLetterClosure.read(cards, context, clip, base_room, "face-on", %{"wedge" => 1.01})

    "bar-e14" = also.e.id
    nil = also.e.receipt
    nil = also.e.head_of_string
    nil = also.trial.binding
    7 = length(also.trial.seven)
    true = Enum.all?(also.trial.seven, &(&1.registered_bar.distance > 0))
    25 = length(also.trial.cage_path)
    25 = length(also.lexical.ordered)
    26 = length(also.lexical.four)
    true = also.lexical.exact_complement
    17 = also.lexical.reserve.lexical_address
    nil = also.lexical.reserve.signed_metric_interval
    nil = also.lexical.reserve.material_debit
    nil = also.u17.bearing
    nil = also.law.ordered_signed_measure
    %{} = cord = also.cord
    true = cord.term == line.authored_revision and cord.registration == line.registration
    true = abs(cord.developed - 3.592112571238583) < tol
    true = abs(cord.filed_after_prefix - 3.14309849983376) < tol
    nil = cord.paid_out_balance
    [first, last] = cord.straight
    true = abs(norm(sub(last, first)) - cord.developed) < tol
    true = abs(also.cob_out.extent - 0.01) < tol
    path_legs = Enum.map(also.e.paths, fn [p, q] -> sub(q, p) end)
    [post | bars] = path_legs
    true = Enum.all?(bars, &(abs(dot(post, &1)) < tol))

    rooms =
      for room <- room_ids do
        result = AtRestLetterClosure.read(cards, context, clip, room, "face-on", %{})
        true = result.e.paths == also.e.paths and result.e.face_on == also.e.face_on
        %{id: room, fixed_native_paths: true, qualified_material: false}
      end

    sweep =
      for i <- -8..8 do
        f = i / 8

        result =
          AtRestLetterClosure.read(cards, context, clip, base_room, "spatial", %{"wedge" => f})

        angle = result.angle
        true = angle.incidence.inside == abs(f) < 1
        true = eq.(angle.return_direction, scale(angle.direction, -1))
        true = result.e.paths == also.e.paths

        %{
          fraction: f,
          incidence: angle.incidence,
          azimuth: angle.azimuth,
          elevation: angle.elevation
        }
      end

    ^current = elem(Grounding.read(b), 1)
    ^other = elem(Grounding.read(a), 1)

    {chart,
     %{
       e: also.e,
       trial:
         Map.take(also.trial, [
           :source,
           :post_center,
           :e25,
           :e25_incoming,
           :delta,
           :reciprocal_delta,
           :separation,
           :inverse,
           :seven,
           :binding
         ]),
       reserve: also.lexical.reserve,
       law: also.law,
       angle_sweep: sweep,
       rooms: rooms,
       acquired_cord: Map.drop(cord, [:registration, :term]),
       out: also.cob_out,
       turn: line.turn,
       e_material_binding: line.regarding.e14.binding,
       acquired_head_tail: Enum.map(line.interim, &Map.take(&1, [:office, :reference, :glyph]))
     }}
  end)

left = records["A"]
right = records["B"]
true = abs(left.trial.separation - right.trial.separation) < tol
true = abs(right.trial.separation - 4.727843060) < tol

for key <- [:post_center, :e25],
    do: true = eq.(left.trial[key], CardRelationings.native_point(right.trial[key], "B"))

result = %{
  executable: build,
  native_owner_read: true,
  archived_public_harbor_geometry: true,
  independent_connected_harbor: false,
  compatible_prepared_two: false,
  foreign_line_refused: true,
  before_after_records_exact: true,
  charts: records,
  human_stop: true
}

File.write!(output, [Jason.encode_to_iodata!(result, pretty: true), "\n"])
