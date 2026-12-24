alias PublicSituationMachineTurnZero.{Grounding, Repo}
alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  AtRestTableGauge,
  CardRelationings,
  ClaspedSections,
  ContinuityProduction,
  ProjectioningManifold,
  TheatreStanding
}
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2]

candidate = "224fc2a237af352457133cd02ba847c8f65f090d"
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^candidate = String.trim(head)

expected_modules = %{
  "projectioning_manifold.ex" => "c9ac80d592c7929e087691dceaf6995ef0531151",
  "continuity_production.ex" => "09ba9b262e2e3adbe0d3b76ef6d55868cb249538"
}

for {name, hash} <- expected_modules, commit <- [candidate, "6f03e7face42d647fef8c4c38202bbac01734d05"] do
  {blob, 0} = System.cmd("git", ["rev-parse", "#{commit}:lib/public_situation_machine_turn_zero/architecture/#{name}"])
  ^hash = String.trim(blob)
end

app = :public_situation_machine_turn_zero
database = "psm_thirtieth_restep_earline_227_continuity_d"
^database = System.fetch_env!("PSM_TEST_DATABASE")
System.put_env("PSM_DEV_DATABASE", database)
System.put_env("PSM_COMPOSITION_FIXTURE_DB", database)
Application.put_env(app, :dev_routes, true)
Application.put_env(app, Repo, Keyword.put(Application.fetch_env!(app, Repo), :pool, DBConnection.ConnectionPool))
Application.put_env(app, :private_machine,
  database: database,
  build: candidate,
  presentation: "thirtieth-at-rest",
  constitutional_shell: true,
  constitutional_succession: true,
  two_zero_localities: true,
  encompassing_cards: true,
  synthetic_restep: true,
  fixture_extents: 2
)
Logger.configure(level: :warning)
{:ok, _} = Application.ensure_all_started(app)
^database = Repo.config()[:database]

fixture = "test/browser/cr222_staged_harbor_fixture.exs"
[setup, _output] = String.split(File.read!(fixture), "File.write!(System.fetch_env!", parts: 2)
setup = String.replace(setup, ~s("psm_thirtieth_restep_cr222"), Jason.encode!(database))
{pairs, _} = Code.eval_string(setup, [], file: fixture)
2 = length(pairs)

read_profile = fn name ->
  {:ok, token} = CoStewardingProfile.authenticate(name, "synthetic-private-passphrase")
  {:ok, state} = Grounding.read(token)
  %{token: token, state: state, cards: state["cardMotor"],
    guard: [state["scope"], state["revision"], state["cardMotor"]["sequence"]]}
end

[one, two] = Enum.map(pairs, &read_profile.(&1.teacher))
receiving = Enum.map(pairs, &read_profile.(&1.pupil))
root_one = Grounding.groundward_registration(one.token, "personal", one.guard)
root_two = Grounding.groundward_registration(two.token, "personal", two.guard)
true = root_one.owner_scope != root_two.owner_scope and root_one.folder != root_two.folder
for profile <- receiving do
  nil = TheatreStanding.current_turn(profile.cards)
  nil = ContinuityProduction.source_line(profile.cards, "personal", "B", profile.token, profile.guard)
end

scene = AtRestScene.read()
crossing = Enum.find(scene.things, &(&1.id == "projectioning-crossing"))
tolerance = 1.0e-9
close = fn a, b -> norm(sub(a, b)) < tolerance end
corners = ~w(lower-left upper-left upper-right lower-right)

reliable = ProjectioningManifold.reliable()
prepared_squares =
  for office <- ~w(here monitor) do
    plane = reliable[office]
    {"reliable/" <> office,
      %{origin: plane["center"], source: "ProjectioningManifold.reliable/0#/" <> office,
        registration: plane}}
  end

geometry =
  for {locality, square} <- [{"filed-crossing", crossing} | prepared_squares], chart <- ~w(B A) do
    read = ProjectioningManifold.crossing_regard(square, chart)
    nil = read.installed_crossing
    nil = read.common_square_binding
    4 = read.edge_extent
    4 = length(read.entrances)
    4 = length(read.local_squares)
    true = close.(hd(read.circuit), List.last(read.circuit))
    nil = ProjectioningManifold.corner_regard(square, "unappointed", chart)
    corner_controls =
      for name <- corners do
        regard = ProjectioningManifold.corner_regard(square, name, chart)
        ^name = regard.selected.corner
        nil = regard.mounted_registration
        true = close.(add(regard.selected.from, regard.selected.direction), read.center)
        true = regard.selected.inverse_residual < tolerance
        Map.take(regard.selected, [:corner, :from, :direction, :inverse_residual])
      end

    courses =
      for id <- [:a, :b] do
        %{halves: [here, across], chord: chord} = Map.fetch!(read.diagonals, id)
        "HALF FOR HERE" = here.office
        "HALF FOR OVER ACROSS" = across.office
        true = close.(here.toward, across.from)
        true = close.(here.direction, across.direction)
        true = abs(here.extent - 2 * :math.sqrt(2)) < tolerance
        true = abs(across.extent - 2 * :math.sqrt(2)) < tolerance
        true = abs(chord - here.extent - across.extent) < tolerance
        ordered = [here.from, here.toward, across.toward]
        return = Enum.reverse(ordered)
        false = ordered == return
        true = close.(scale(here.direction, -1), sub(Enum.at(return, 1), hd(return)))
        %{id: id, ordered: ordered, complementary_return: return, halves: [here, across], chord: chord}
      end

    [base, across, top | _] = read.circuit
    normal = cross(sub(across, base), sub(top, across))
    reflect = fn [x, y, z] -> [-x, y, z] end
    reflected_normal = cross(reflect.(sub(across, base)), reflect.(sub(top, across)))
    true = dot(reflect.(normal), reflected_normal) < 0
    Map.merge(Map.take(read, [:source, :chart, :center, :circuit, :legs, :local_squares,
      :edge_extent, :installed_crossing, :common_square_binding]), %{
        locality: locality, corners: corner_controls, courses: courses, mirror_not_proper: true
      })
  end

for [b_geometry, a_geometry] <- Enum.chunk_every(geometry, 2) do
  true = b_geometry.locality == a_geometry.locality
  for {b_read, a_read} <- Enum.zip(b_geometry.courses, a_geometry.courses) do
    true = Enum.all?(Enum.zip(b_read.ordered, a_read.ordered), fn {b, a} ->
      close.(CardRelationings.native_point(b, "B"), a)
    end)
  end
end

lock_archive = "a08474caa70d76cadc2999e783ec50f64de38d82"
lock_path = "docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/lock-xxv.json"
{locked, 0} = System.cmd("git", ["show", "#{lock_archive}:#{lock_path}"])
lock = Jason.decode!(locked)
[s, h] = [lock["S"], lock["H"]]
far = Enum.find(lock["falseLock"], &(abs(&1["station"] - -1.0015925918459385) < tolerance))
true = abs(norm(sub(far["receiver"], far["gauge"])) - 2.783022613365598) < tolerance

owners =
  for {profile, foreign, rank} <- [{one, two, 1}, {two, one, 2}] do
    cards = profile.cards
    %{"index" => 1} = TheatreStanding.current_turn(cards)
    nil = ContinuityProduction.source_line(cards, "personal", "B", foreign.token, foreign.guard)
    nil = ContinuityProduction.source_line(cards, "work", "B", profile.token, profile.guard)
    edited = Map.update!(cards, "sequence", &(&1 + 1))
    nil = ContinuityProduction.source_line(edited, "personal", "B", profile.token, profile.guard)
    [scope, revision, sequence] = profile.guard

    read =
      for chart <- ~w(B A) do
        line = ContinuityProduction.source_line(cards, "personal", chart, profile.token, profile.guard)
        %{extent: 1, allocation: %{here: 0.5, over_across: 0.5}, ordered_lines: nil} = line.e_appointment
        nil = line.course.mark_distance_binding
        true = line.inverse_residual < tolerance
        true = is_list(line.surfacing.marks) and length(line.surfacing.marks) > 0
        stale = ContinuityProduction.source_line(cards, "personal", chart, profile.token, [scope, revision - 1, sequence])
        nil = stale.surfacing
        stale_seq = ContinuityProduction.source_line(cards, "personal", chart, profile.token, [scope, revision, sequence - 1])
        nil = stale_seq.surfacing
        [penultimate, terminal] = Enum.take(line.native, -2)
        road_step = sub(terminal, penultimate)
        wall_ray = sub(h, s)
        true = close.(terminal, h)
        true = abs(Enum.at(road_step, 1)) > tolerance
        true = norm(cross(road_step, wall_ray)) > tolerance
        signed = &CardRelationings.point(&1, chart)
        gauge_reference = AtRestTableGauge.station_reference(signed.(far["receiver"]), chart)
        nil = gauge_reference.station_binding
        nil = gauge_reference.station_arrival
        %{chart: chart, return: line.exact_return, file: line.file, pocket: line.pocket,
          held_end: %{signed_road_step: ClaspedSections.vector(road_step, chart),
            signed_wall_ray: ClaspedSections.vector(wall_ray, chart),
            source_endpoint_matches_historical_h: true, actual_station_arrival: nil},
          far_reference: %{p: signed.(far["receiver"]), q: signed.(far["gauge"]),
            separation: norm(sub(signed.(far["receiver"]), signed.(far["gauge"]))), arrival: nil},
          interval: line.course.interval, developed: line.course.filed.developed,
          native_road_endpoints: [hd(line.native), List.last(line.native)],
          prefix_start: line.course.zero,
          prefix_end: List.last(line.course.intervals).point,
          source_mark_count: length(line.surfacing.marks),
          half_allocation: line.e_appointment, mark_distance_binding: line.course.mark_distance_binding,
          inverse_residual: line.inverse_residual, stale_surfacing_refused: true,
          same_coordinate_join_verified: false}
      end

    [b, a] = read
    true = b.return == a.return
    true = close.(CardRelationings.native_point(b.prefix_start, "B"), a.prefix_start)
    true = close.(CardRelationings.native_point(b.prefix_end, "B"), a.prefix_end)
    {:ok, unchanged} = Grounding.read(profile.token)
    true = unchanged == profile.state
    %{synthetic_owner: rank, acquired_turn: 1, separate_receiving_turn: 0,
      wrong_owner_refused: true, wrong_holding_refused: true, wrong_motor_source_refused: true,
      owner_standing_unchanged: true, charts_b_first: read}
  end

report = %{candidate: candidate, module_blobs: expected_modules, geometry_b_first: geometry,
  owner_local_b_first: owners, shared_material_result: nil,
  first_unbound: "Same elected acquired Road occurrence through the ordered FOUR/HALF addresses and signed finite receiver."}
File.write!("/workspace/tb227a-work/native.json", Jason.encode!(report, pretty: true))
