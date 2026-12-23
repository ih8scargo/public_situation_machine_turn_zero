alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRegarding,
  AtRestRestep,
  AtRestTableGauge,
  BarLettering,
  CardMotor,
  CardRelationings,
  Computatorium,
  OperativeAtRest,
  ResoundingReadiness,
  ResponsiveApproach,
  TransverseRegarding,
  ContinuityProduction,
  SeventhReference,
  TraversalingPurchase
}

alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
alias PublicSituationMachineTurnZero.Workshop.StringRibbonGeometry
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

app = :public_situation_machine_turn_zero
scratch = System.fetch_env!("XXV_CR192_SCRATCH")
database = System.fetch_env!("PSM_DEV_DATABASE")
"psm_thirtieth_restep_gobbs_bars_yt_cr190_" <> _ = database
true = Mix.env() == :dev
{revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(revision)
System.put_env("PSM_COMPOSITION_FIXTURE_DB", database)
System.put_env("PSM_GROUNDWARD_CABINET_ROOT", Path.join(scratch, "cabinet"))
{:ok, _} = Application.ensure_all_started(:crypto)

Application.put_env(app, :private_machine,
  database: database,
  port: 4232,
  build: build,
  presentation: "thirtieth-at-rest",
  constitutional_shell: true,
  constitutional_succession: true,
  two_zero_localities: true,
  encompassing_cards: true,
  synthetic_restep: true,
  fixture_extents: 2,
  operative_stock: OperativeAtRest.prepare(build)
)

{:ok, _} = Application.ensure_all_started(app)
^database = Repo.config()[:database]

fixture = scratch |> Path.join("entering-fixture.json") |> File.read!() |> Jason.decode!()

users =
  Map.new(~w(b a), fn owner ->
    {:ok, token} =
      CoStewardingProfile.authenticate(fixture[owner], "synthetic-private-passphrase")

    {owner, %{token: token, id: CoStewardingProfile.active(token).owner_id}}
  end)

rows = fn ->
  Map.new(users, fn {key, owner} -> {key, Repo.get!(Standing, owner.id, log: false)} end)
end

before = rows.()
room = hd(BarLettering.roomings())
reference = Computatorium.reference()
table = AtRestTableGauge.table()

triangles =
  for q <- [0, 1], do: Enum.map(StringRibbonGeometry.triangles(q), &Map.take(&1, [:id, :points]))

evidence =
  for {side, peer} <- [{"b", "a"}, {"a", "b"}] do
    profile = users[side]
    cards = Grounding.diorama_standing(profile.token).cards
    {:ok, current} = Grounding.read(profile.token)
    standing = [current["scope"], current["revision"], current["cardMotor"]["sequence"]]

    line = fn chart ->
      ContinuityProduction.source_line(cards, "personal", chart, profile.token, standing)
    end

    b = line.("B")
    a = line.("A")
    true = b.exact_return == a.exact_return and a.marks == b.marks
    true = a.exact_return == line.("B").exact_return
    nil = ContinuityProduction.source_line(cards, "personal", "B", users[peer].token, standing)

    {:ok, _, descriptor} =
      Grounding.ordinary_resources(profile.token, "personal", b.file.path, b.file.id, b.turn,
        standing: standing,
        revision: b.file.revision
      )

    true = descriptor["revision"] == b.file.revision and descriptor["source"] == b.file.source

    {:error, :resource} =
      Grounding.ordinary_resources(profile.token, "personal", b.file.path, b.file.id, b.turn,
        standing: standing,
        revision: "substituted-file-revision"
      )

    {:error, :resource} =
      Grounding.ordinary_resources(
        profile.token,
        "personal",
        ["substituted-folder"],
        b.file.id,
        b.turn,
        standing: standing,
        revision: b.file.revision
      )

    restep = AtRestRestep.read(cards, "personal", nil)

    chart_reads =
      for {chart, source} <- [{"B", b}, {"A", a}] do
        receiver = AtRestRegarding.receiver(restep.prepared || restep.acquired, chart)
        bar = CardMotor.originating_bar(cards, chart, receiver)
        {:ok, letter} = BarLettering.read(cards, bar, "I", room)
        {:ok, blank} = BarLettering.read(cards, bar, "", room)
        {:error, :unregistered_letter_or_rooming} = BarLettering.read(cards, bar, "E", room)

        {:error, :unregistered_letter_or_rooming} =
          BarLettering.read(cards, bar, "I", "unappointed")

        true = letter.guide == blank.guide and letter.material_deformation == nil
        hip = CardMotor.regard_sacral(cards, bar, receiver, "two-to-sacral")
        true = Enum.all?(hip.direction.sections, &(&1.incidence.parameter == 1.0))

        true =
          is_nil(source.regarding.e14.binding) and is_nil(source.course.mark_distance_binding)

        true = is_nil(source.succession.receiver_27) and is_nil(source.succession.seventh)

        %{
          chart: chart,
          letter: Map.take(letter, [:geometry, :definition, :frame]),
          interim: source.interim,
          course: source.course.interval,
          bar: bar.bar,
          finite_prefix_bar: source.regarding.bar,
          hip: Map.take(hip.direction, [:from, :toward, :sections]),
          medium: hip.medium.two.coplanar_interval,
          finite_two: hip.planes.recepting_framing.corners
        }
      end

    [right, left] = chart_reads
    true = right.letter.geometry.ordered_source == left.letter.geometry.ordered_source

    for {point, reciprocal} <-
          Enum.zip(
            Enum.concat(left.letter.geometry.transported),
            Enum.concat(right.letter.geometry.transported)
          ) do
      true = norm(sub(point, CardRelationings.native_point(reciprocal, "B"))) < 1.0e-10
    end

    metadata = fn owner ->
      Grounding.harbor_exchange(profile.token, "personal", standing, "metadata", %{
        "invitation" => fixture["hailing"][owner]["invitation"],
        "purpose" => "harbor-regard"
      })
    end

    {:error, _} = metadata.(peer)

    hailing =
      case metadata.(side) do
        {:error, reason} ->
          %{refusal: reason}

        {:ok, %{receipt: title}} ->
          for chart <- ~w(B A) do
            {:ok, %{stage: stage}} =
              Grounding.harbor_exchange(profile.token, "personal", standing, "stage-center", %{
                "invitation" => fixture["hailing"][side]["invitation"],
                "purpose" => "harbor-regard",
                "chart" => chart,
                "registration" => title.registration,
                "center" => title.projected_hailing.charts[chart].own_two
              })

            true = stage.turn == b.turn and is_nil(stage.acquisition) and stage.six.cut.hit.inside

            %{
              chart: chart,
              turn: stage.turn,
              point: stage.six.cut.hit.point,
              parameter: stage.six.cut.hit.parameter
            }
          end
      end

    twist = ResoundingReadiness.twist(cards)
    true = twist.degrees == 180 and not twist.applied
    true = is_nil(twist.supported_cup)

    {:error, stop} = AtRestRestep.sweep(profile.token, cards, "personal", nil, %{})

    %{
      owner: side,
      turn: b.turn,
      marks: length(b.marks),
      charts: chart_reads,
      same_owner_file_exact: true,
      stop: stop,
      hailing: hailing,
      twist: Map.take(twist, [:degrees, :applied, :supported_cup, :receiving_axis])
    }
  end

^before = rows.()
medium = TraversalingPurchase.medium()
seat = medium["seat"]
table_center = table.finished_table
pose = ResponsiveApproach.initial()
neutral = TransverseRegarding.move_section(reference, pose, [seat, table_center])
posed = TransverseRegarding.move_section(reference, %{pose | bar_scan: 1}, [seat, table_center])
true = norm(sub(Enum.at(posed.inverse, 0), seat)) < 1.0e-10
true = norm(sub(Enum.at(posed.inverse, 1), table_center)) < 1.0e-10

File.write!(
  Path.join(scratch, "native.json"),
  Jason.encode!(
    %{
      build: build,
      owners: evidence,
      exact_rows: true,
      triangles: triangles,
      framework: %{
        reference_bar: reference.bar,
        seam: reference.seam,
        table: Map.take(table, [:finished_table, :structural_table])
      },
      lexical:
        Enum.map(
          [SeventhReference.inscription_ancestry() | SeventhReference.inscription_references()],
          &Map.take(&1, ~w(centering geometry))
        ),
      working_monitor: TraversalingPurchase.seam()["line"],
      regard_pose: %{neutral: neutral, moved: posed}
    },
    pretty: true
  )
)
