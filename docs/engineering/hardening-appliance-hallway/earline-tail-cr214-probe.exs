alias PublicSituationMachineTurnZero.{Grounding, Repo}
alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile
alias PublicSituationMachineTurnZero.Architecture.{
  AcquiredTail, AtRestRestep, AtRestStorybooking, AtRestNativeIII, AtRestScene,
  CardRelationings, ClaspedSections, ContinuityProduction,
  InauguralComingAboard, ProjectioningManifold, SameMaterialSource, TheatreStanding
}
import Ecto.Query
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [cross: 2, dot: 2, norm: 1, sub: 2, unit: 1]

candidate = "efd8c43c8096306210ddbd3fe4cd6129810e9073"
{revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^candidate = String.trim(revision)
app = :public_situation_machine_turn_zero
database = "psm_thirtieth_restep_earline_cr210_native"
^database = System.fetch_env!("PSM_TEST_DATABASE")
Application.put_env(app, :dev_routes, true)
Application.put_env(app, Repo, Keyword.put(Application.fetch_env!(app, Repo), :pool, DBConnection.ConnectionPool))
Application.put_env(app, :private_machine,
  database: database, presentation: "thirtieth-at-rest", constitutional_shell: true,
  constitutional_succession: true, two_zero_localities: true, encompassing_cards: true,
  synthetic_restep: true, fixture_extents: 2)
Logger.configure(level: :warning)
{:ok, _} = Application.ensure_all_started(app)
^database = Repo.config()[:database]

tolerance = 1.0e-9
fit = fn left, right -> norm(sub(left, right)) < tolerance end
b_inverse = &CardRelationings.native_point(&1, "B")
b_up = ClaspedSections.vector([0, 1, 0], "B")
true = fit.(b_up, [0, 0, -1])

{:error, {:probe, result}} =
  Repo.transaction(fn ->
    names = Repo.all(from p in CoStewardingProfile, select: p.name)
    2 = length(names)
    true = Enum.all?(names, &String.starts_with?(&1, "cr058-harbor-"))
    credentials = System.fetch_env!("PSM_TAIL_B_FIXTURE_PASSPHRASE")

    profiles =
      for name <- names do
        {:ok, token} = CoStewardingProfile.authenticate(name, credentials)
        {:ok, row} = Grounding.read(token)
        %{token: token, row: row}
      end

    {[%{token: owner, row: before}], [%{token: peer, row: peer_before}]} =
      Enum.split_with(profiles, &match?(%{"index" => 1}, TheatreStanding.current_turn(&1.row["cardMotor"])))

    cards = before["cardMotor"]
    holding = before["folder"]["id"]
    guard = [before["scope"], before["revision"], cards["sequence"]]
    %{turn: turn, binding: binding} = SameMaterialSource.read(cards)
    1 = turn["index"]
    nil = ContinuityProduction.source_line(cards, holding, "B", peer, guard)
    nil = ContinuityProduction.source_line(cards, holding, "wrong", owner, guard)
    {:ok, %{acquired: %{turn: 1}, prepared_refusal: prepared_refusal}} =
      AtRestRestep.interpolation_read(cards, holding, nil)

    %{token: nil, prepared: nil, pending_buttoning: nil, acquired: %{turn: 1}} =
      AtRestRestep.read(cards, holding, nil, guard)
    {:error, ^prepared_refusal} = AtRestRestep.lock(owner, cards, holding)

    dry = %{token: "dry-fixture", command: :never_issued, pending: nil}
    sweep = %{"token" => dry.token, "face" => "A", "from" => [300, 0], "toward" => [300, 54]}
    {:error, ^prepared_refusal} = AtRestRestep.sweep(owner, cards, holding, dry, sweep)
    {:error, opposite} =
      AtRestRestep.sweep(owner, cards, holding, dry, Map.put(sweep, "toward", [300, -54]))
    {:error, stale} =
      AtRestRestep.sweep(owner, cards, holding, dry, Map.put(sweep, "token", "stale-fixture"))
    {:error, ^stale} =
      AtRestRestep.sweep(owner, cards, holding, dry, Map.put(sweep, "face", "B"))

    locative = %{lock: %{token: "expired-locative", sequence: cards["sequence"] - 1}, prospect: %{}}
    {:error, stale_locative} =
      AtRestNativeIII.operate(owner, cards, locative,
        %{"action" => "confirm", "token" => "expired-locative", "face" => "A"}, "ROOMING/01")

    {:ok, seventh} = AtRestStorybooking.replay(turn)
    :unavailable = AtRestStorybooking.replay(update_in(turn, ["deformation", "carried"], &Enum.reverse/1))
    rows =
      for chart <- ~w(B A) do
        %{turn: 1} = line = ContinuityProduction.source_line(cards, holding, chart, owner, guard)
        %{pin: pin, current: %{tail: tail}, roundabout: %{filed_return: filed, supported_return: nil}} =
          AcquiredTail.read(cards, chart)
        %{chart: chart, exact: line.exact_return, prefix: line.course.interval,
          full_road: line.course.filed.developed, pin: pin, tail: tail, filed_return: filed,
          signed_seventh: Enum.map(seventh["carried"], &CardRelationings.point(&1, chart)),
          terminal_pitch_fields: Map.take(turn["regarding"], ~w(waist cross bearing_offset interpolation))}
      end

    [b, a] = rows
    true = b.exact == a.exact
    for field <- [:pin, :tail, :filed_return] do
      true = fit.(b_inverse.(Map.fetch!(b, field)), Map.fetch!(a, field))
    end

    [cross | _] =
      Jason.decode!(File.read!("priv/grounding/eighteenth/civic-registration.json"))
      |> get_in(["cross", "paths"])
    squares = [cross: Enum.take(cross, 4), here: ProjectioningManifold.reliable()["here"]["corners"]]
    square_controls =
      for {office, corners} <- squares, into: %{} do
        4 = length(corners)
        signed = Enum.map(corners, &CardRelationings.point(&1, "B"))
        residual = Enum.zip_with(signed, corners, fn bp, ap -> norm(sub(b_inverse.(bp), ap)) end) |> Enum.max()
        true = residual < tolerance
        edge_lengths = Enum.zip_with(corners, tl(corners) ++ [hd(corners)], fn p, q -> norm(sub(p, q)) end)
        [p, q, _, s] = signed
        center = Enum.zip_with(signed, fn coordinates -> Enum.sum(coordinates) / 4 end)
        normal = unit(cross(sub(q, p), sub(s, p)))
        {office, %{ordered_b_corners: signed, edge_lengths: edge_lengths, center_b: center,
          oriented_normal_b: normal, inverse: residual}}
      end

    plane_dot = dot(square_controls.cross.oriented_normal_b, square_controls.here.oriented_normal_b)
    true = abs(plane_dot) < tolerance
    true = fit.(square_controls.here.center_b, b.pin)
    crossing = Enum.find(AtRestScene.read().things, &(&1.id == "projectioning-crossing"))
    %{common_square_binding: nil} = ProjectioningManifold.crossing_regard(crossing, "B")
    doors = Enum.map(InauguralComingAboard.pockets(InauguralComingAboard.prepared()), & &1["key"])
    [_ | _] = doors

    {:ok, ^before} = Grounding.read(owner)
    {:ok, ^peer_before} = Grounding.read(peer)
    Repo.rollback({:probe, %{
      candidate: candidate, holding: holding, turn: 1, pocketing: binding.pocket, address: binding.address,
      term: binding.term, file: Map.take(binding.file, ~w(id revision)),
      road: binding.road["registration"], signed_b_up: b_up,
      chart_rows: Enum.map(rows, &Map.delete(&1, :exact)), same_exact_return: true,
      prepared_lock_refusal: prepared_refusal, opposite_motion_refusal: opposite,
      stale_material_lock_refusal: stale, originating_face_only_refusal: stale,
      stale_locative_lock_refusal: stale_locative, wrong_owner_and_chart_refuse: true,
      reversed_seventh_refuses: true, unchanged_authorized_rows: true,
      registered_square_comparison: square_controls, oriented_plane_normal_dot: plane_dot,
      comparison_here_center_equals_acquired_pin: true, common_square_binding: nil,
      supported_return: nil
    }})
  end, timeout: 60_000)

IO.puts(Jason.encode!(result, pretty: true))
