alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestBodilySection,
  AtRestOnOn,
  AtRestRestep,
  AtRestScene,
  ClaspedSections,
  ContinuityProduction,
  FurnishingSurface,
  HornTunneling,
  SituatedCamera
}

alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
alias PublicSituationMachineTurnZero.Workshop.StringRibbonGeometry
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

app = :public_situation_machine_turn_zero
scratch = System.fetch_env!("XXV_CR193_SCRATCH")
database = System.fetch_env!("PSM_DEV_DATABASE")
"psm_thirtieth_restep_gobbs_bars_yt_cr192_" <> _ = database
true = Mix.env() == :dev
{sha, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(sha)
System.put_env("PSM_COMPOSITION_FIXTURE_DB", database)
System.put_env("PSM_GROUNDWARD_CABINET_ROOT", Path.join(scratch, "cabinet"))
{:ok, _} = Application.ensure_all_started(app)
^database = Repo.config()[:database]

fixture = scratch |> Path.join("entering-fixture.json") |> File.read!() |> Jason.decode!()

users =
  Map.new(~w(b a), fn side ->
    {:ok, token} = CoStewardingProfile.authenticate(fixture[side], "synthetic-private-passphrase")
    {side, %{token: token, id: CoStewardingProfile.active(token).owner_id}}
  end)

rows = fn ->
  Map.new(users, fn {key, owner} -> {key, Repo.get!(Standing, owner.id, log: false)} end)
end

before = rows.()
sources = Map.new(AtRestScene.read().things, &{&1.id, &1})

results =
  for {side, peer} <- [{"b", "a"}, {"a", "b"}] do
    profile = users[side]
    cards = Grounding.diorama_standing(profile.token).cards
    {:ok, current} = Grounding.read(profile.token)
    expected = [current["scope"], current["revision"], current["cardMotor"]["sequence"]]

    line = fn chart ->
      ContinuityProduction.source_line(cards, "personal", chart, profile.token, expected)
    end

    b = line.("B")
    a = line.("A")
    true = b == line.("B") and b.exact_return == a.exact_return
    true = b.surfacing.marks == a.surfacing.marks
    [%{"mark" => _} | _] = a.surfacing.marks
    true = Enum.map(a.surfacing.marks, &Map.drop(&1, ["mark"])) == a.marks
    graphemes = Enum.map(a.surfacing.marks, & &1["mark"])
    true = FurnishingSurface.digest(Enum.join(graphemes)) == a.authored_revision
    nil = ContinuityProduction.source_line(cards, "personal", "B", users[peer].token, expected)
    [scope, revision, seq] = expected

    %{surfacing: nil} =
      ContinuityProduction.source_line(cards, "personal", "B", profile.token, [
        scope,
        revision - 1,
        seq
      ])

    true = is_nil(a.surfacing.e14_geometry) and is_nil(a.course.mark_distance_binding)
    true = is_nil(a.crossing.opposite_receiver) and is_nil(a.crossing.lock_receipt)
    true = is_nil(a.succession.receiver_27)

    tamp = SituatedCamera.tamping_reference(cards, sources, "personal")
    {:ok, "tamp"} = SituatedCamera.tamping_step(tamp, "square", "away")
    {:ok, "square"} = SituatedCamera.tamping_step(tamp, "tamp", "toward")
    {:error, _} = SituatedCamera.tamping_step(tamp, "tamp", "away")
    {:error, _} = SituatedCamera.tamping_step(tamp, "square", "toward")
    {:error, _} = SituatedCamera.tamping_step(%{tamp | out_is_away: false}, "square", "away")

    signed_tamp =
      for chart <- ~w(B A), into: %{} do
        start = SituatedCamera.tamping_comparison(tamp, "square", chart)
        stop = SituatedCamera.tamping_comparison(tamp, "tamp", chart)
        ^start = SituatedCamera.tamping_comparison(tamp, "square", chart)
        true = start.held_here == stop.held_here and stop.joint == nil
        true = abs(stop.interval.extent - 1.0) < 1.0e-10
        true = start.inverse_residual < 1.0e-10 and stop.inverse_residual < 1.0e-10

        {chart,
         [start, stop]
         |> Enum.map(
           &Map.take(&1, [
             :position,
             :center,
             :axis,
             :held_here,
             :boundary,
             :inverse_residual,
             :regarding,
             :projectioning,
             :joint
           ])
         )}
      end

    true =
      norm(sub(ClaspedSections.vector(tamp.axis, "B"), List.last(signed_tamp["B"]).axis)) <
        1.0e-10

    {:ok, state} = AtRestOnOn.begin(cards, sources, "personal", expected)
    [left, right] = state.instrument.bar.endpoints

    pairs =
      for chart <- ~w(B A),
          {l, r} <- [{0, 0}, {1, 0}, {0, 1}, {1, 1}, {-1, 1}, {1, -1}, {0, 0}] do
        params = %{
          "source" => state.instrument.bar.source,
          "token" => state.token,
          "side" => chart,
          "contacts" => [
            %{"id" => 11, "point" => left, "delta" => l},
            %{"id" => 22, "point" => right, "delta" => r}
          ]
        }

        {:ok, ^state, %{pair: pair}} =
          AtRestOnOn.preview_pair(state, expected, cards, "personal", params)

        true = pair.common - pair.differential == l and pair.common + pair.differential == r

        {:error, _} =
          AtRestOnOn.preview_pair(
            state,
            expected,
            cards,
            "personal",
            Map.update!(params, "contacts", &Enum.reverse/1)
          )

        {:error, _} = AtRestOnOn.preview_pair(state, :obsolete, cards, "personal", params)
        Map.take(pair, [:side, :station, :common, :differential, :corners])
      end

    [ch_b, ch_a] = Enum.chunk_every(pairs, 7)
    true = hd(ch_b) == List.last(ch_b) and hd(ch_a) == List.last(ch_a)
    {:error, horn} = HornTunneling.elect(cards, %{"holding" => "personal"})
    {:error, stop} = AtRestRestep.sweep(profile.token, cards, "personal", nil, %{})

    %{
      owner: side,
      turn: a.turn,
      authored_graphemes: length(graphemes),
      ordinary_e_present: "E" in graphemes or "e" in graphemes,
      file_exact: true,
      current_receiver_a: a.surfacing.receiver,
      current_receiver_b: b.surfacing.receiver,
      course: a.course.interval,
      e14_geometry: nil,
      hand_wrist_binding: nil,
      tamp: signed_tamp,
      pairs: pairs,
      horn_refusal: horn,
      stop: stop
    }
  end

^before = rows.()
body = AtRestBodilySection.read()

triangles =
  for fold <- [0, 1],
      do: Enum.map(StringRibbonGeometry.triangles(fold), &Map.take(&1, [:id, :points]))

File.write!(
  Path.join(scratch, "native.json"),
  Jason.encode!(
    %{
      build: build,
      exact_rows: true,
      triangles: triangles,
      owners: results,
      current_body:
        Map.take(body, [:source, :seat, :foot, :table, :cob, :pointing, :inverse_residual])
    },
    pretty: true
  )
)
