alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestObservationaryNetting,
  AtRestRestep,
  AtRestScene,
  AtRestTableGauge,
  AuthoredMarkAddresses,
  Bearingings,
  BoundedStageOne,
  CardRelationings,
  ClaspedSections,
  Computatorium,
  ContinuityProduction,
  FurnishingSurface,
  GroundwardUpstanding,
  InscriptionResolution,
  ProjectioningLaw,
  ProjectioningManifold,
  ResoundingReadiness,
  TheatreStanding,
  TransverseRegarding
}

alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
alias PublicSituationMachineTurnZero.Floatationing.Diorama

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [norm: 1, sub: 2, scale: 2, unit: 1]

database = System.fetch_env!("PSM_DEV_DATABASE")
"psm_thirtieth_restep_" <> _ = database
fixture = System.fetch_env!("XXV_CR199_FIXTURE")
{sha, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"b722ae6df513b4c28a366cf95dd575c9b05003ca" = build = String.trim(sha)
true = Mix.env() == :dev
System.put_env("PSM_COMPOSITION_FIXTURE_DB", database)
System.put_env("PSM_GROUNDWARD_CABINET_ROOT", Path.join(fixture, "cabinet"))
{:ok, _} = Application.ensure_all_started(:public_situation_machine_turn_zero)
^database = Repo.config()[:database]
names = fixture |> Path.join("entering-fixture.json") |> File.read!() |> Jason.decode!()

profiles =
  for side <- ~w(b a) do
    {:ok, token} = CoStewardingProfile.authenticate(names[side], "synthetic-private-passphrase")
    {side, token, CoStewardingProfile.active(token).owner_id}
  end

true = profiles |> Enum.map(&elem(&1, 2)) |> Enum.uniq() |> length() == 2
rows = fn -> Enum.map(profiles, fn {_, _, id} -> Repo.get!(Standing, id, log: false) end) end
before = rows.()
near = fn left, right -> norm(sub(left, right)) < 1.0e-9 end

sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
crossing = sources["projectioning-crossing"]
held = AtRestObservationaryNetting.reference(crossing, "field-side")
changed = AtRestObservationaryNetting.reference(crossing, "crossing")
true = held.reference != changed.reference
law = ProjectioningLaw.read(BoundedStageOne.phase_registration(sources))
{:error, _} = ProjectioningLaw.require_integrated(law)
letters = InscriptionResolution.model()["letters"]
25 = length(Enum.uniq_by(letters, & &1["id"]))
"THEPUBLICSITUATIONMACHINE" = Enum.map_join(letters, & &1["letter"])

[[xl, bottom, zl], [xh, top, zh]] = Computatorium.native_world()["stock"]["cb:table"]["bounds"]
table_corners = fn y -> [[xl, y, zl], [xl, y, zh], [xh, y, zh], [xh, y, zl]] end

table = %{
  stock_source: "source-world.json#/stock/cb:table/bounds",
  structural_center: AtRestTableGauge.table().structural_table,
  finished_center: AtRestTableGauge.table().finished_table,
  support: AtRestTableGauge.table().support,
  top: table_corners.(top),
  bottom: table_corners.(bottom),
  thickness: top - bottom,
  normal: [0, 1, 0],
  radius: ClaspedSections.table("A").radius,
  bore: ClaspedSections.table("A").bore
}

ref = Computatorium.reference()
limit = TransverseRegarding.limit()

grade =
  for station <- Enum.to_list(-limit..limit) do
    pose = TransverseRegarding.move_section(ref, %{bar_scan: station}, [held.target])
    true = near.(hd(pose.inverse), held.target)
    %{station: station, fold_degrees: pose.fold, grip: pose.grip, displaced: hd(pose.points)}
  end

owners =
  Map.new(profiles, fn {side, token, _} ->
    c = Grounding.diorama_standing(token).cards
    {:ok, standing} = Grounding.read(token)
    ticket = [standing["scope"], standing["revision"], standing["cardMotor"]["sequence"]]
    restep = AtRestRestep.read(c, "personal", nil)
    turn = TheatreStanding.current_turn(c)
    1 = turn["index"]
    {:error, _} = AtRestRestep.sweep(token, c, "personal", nil, %{})
    receipt = turn["reciprocalSuccession"]
    ledger = receipt["authoredMarks"]
    road = FurnishingSurface.acquired_road(turn)
    bound = AuthoredMarkAddresses.bind(ledger, road, turn["preceding"])
    count = ledger["count"]
    1 = bound["extentPerMark"]
    ^count = bound["markDerivedExtent"]

    # Ephemeral source-valid ledger revisions only. This never writes a draft,
    # moves the Airplane or consumes a reserved Mark on the real carried Road.
    fixture_marks = Enum.map_join(ledger["marks"], & &1["mark"])

    samples =
      Enum.reduce(
        [fixture_marks, fixture_marks <> "x", fixture_marks <> "xy"],
        {ledger, []},
        fn text, {prior, output} ->
          revised = AuthoredMarkAddresses.revise(text, prior, ledger["region"], ledger["source"])

          true =
            Enum.map(prior["marks"], & &1["identity"]) ==
              Enum.map(Enum.take(revised["marks"], prior["count"]), & &1["identity"])

          ^revised =
            AuthoredMarkAddresses.revise(text, revised, ledger["region"], ledger["source"])

          result = AuthoredMarkAddresses.bind(revised, road, turn["preceding"])
          {revised, output ++ [result["markDerivedExtent"]]}
        end
      )
      |> elem(1)

    true = samples == [count, count + 1, count + 2]

    invalid =
      AuthoredMarkAddresses.bind(put_in(ledger["region"]["pocket"], "unregistered"), road, nil)

    nil = invalid["markDerivedExtent"]

    charts =
      for chart <- ~w(B A), into: %{} do
        line = ContinuityProduction.source_line(c, "personal", chart, token, ticket)
        nil = line.course.mark_distance_binding
        nil = line.succession.authored_mark_point
        intervals = line.course.filed.intervals
        points = [hd(intervals).from | Enum.map(intervals, & &1.point)]
        native_points = Enum.map(points, &CardRelationings.native_point(&1, chart))
        forward = Bearingings.arc(native_points, chart)
        reverse = Bearingings.arc(Enum.reverse(native_points), chart)
        true = abs(forward["developed"] - reverse["developed"]) < 1.0e-9
        true = forward["developed"] > forward["chord"]

        turns =
          for [a, b] <- Enum.chunk_every(intervals, 2, 1, :discard) do
            angle =
              :math.acos(
                max(
                  -1.0,
                  min(1.0, Enum.zip_with(a.tangent, b.tangent, &Kernel.*/2) |> Enum.sum())
                )
              ) * 180 / :math.pi()

            %{corner: a.point, incoming: a.tangent, outgoing: b.tangent, angle: angle}
          end

        table_cuts =
          for {name, face} <- [top: table.top, bottom: table.bottom], into: %{} do
            corners = Enum.map(face, &CardRelationings.point(&1, chart))

            cuts =
              Enum.map(intervals, fn segment ->
                first = segment.from
                last = segment.point
                hit = ProjectioningManifold.incidence(corners, first, sub(last, first))
                back = ProjectioningManifold.incidence(corners, last, sub(first, last))

                if hit do
                  true = near.(hit.point, back.point)
                  true = abs(hit.parameter + back.parameter - 1) < 1.0e-9
                end

                %{
                  index: segment.index,
                  forward: hit,
                  reverse: back,
                  finite: match?(%{inside: true, parameter: t} when t >= 0 and t <= 1, hit)
                }
              end)

            {name, cuts}
          end

        original = AtRestObservationaryNetting.preview(c, restep, held, chart, "center", 0)

        previews =
          for direction <- ~w(left right up down), into: %{} do
            moved = AtRestObservationaryNetting.preview(c, restep, held, chart, direction, 9)
            true = original.target == moved.target and original.reference == moved.reference

            true =
              original.groundward == moved.groundward and original.pittoning == moved.pittoning

            true =
              moved.table.center == original.table.center and
                moved.table.bearing != original.table.bearing

            true = abs(norm(moved.table.displacement) - 3) < 1.0e-9
            true = moved.seventh.segments != original.seventh.segments

            {direction,
             Map.take(moved, [
               :seat,
               :groundward,
               :pittoning,
               :target,
               :table,
               :tunneling,
               :seventh,
               :election
             ])}
          end

        ^line = ContinuityProduction.source_line(c, "personal", chart, token, ticket)

        {chart,
         %{
           corners: turns,
           intervals: intervals,
           developed: forward["developed"],
           chord: forward["chord"],
           retained_prefix: line.course.interval,
           inverse: line.inverse_residual,
           table_cuts: table_cuts,
           previews: previews
         }}
      end

    sound = ResoundingReadiness.read(c)
    cupping = ResoundingReadiness.cupping(c, turn["index"])
    false = sound.twist.applied
    nil = sound.centered_receiver.mounting
    nil = cupping.operative_tone
    nil = cupping.observationing_bell

    {side,
     %{
       turn: 1,
       mark_count: count,
       cubical_trial_reservations: samples,
       one_per_mark_geometric_binding: nil,
       charts: charts,
       reg_half_turn: sound.twist,
       cup_horn: Map.take(sound.centered_receiver, [:presentation, :original_cup, :mounting]),
       cup_retained: cupping.retained,
       tone: nil
     }}
  end)

^before = rows.()

%{seventh: %{regions: [region | _]}} = Diorama.build()
stations = Enum.take(region.points, 4)

workshop =
  for chart <- ~w(B A), into: %{} do
    {:ok, u13_workshop} = ProjectioningLaw.workshop_projection(law, chart)

    {chart,
     %{
       source: region.id,
       stations:
         Enum.zip_with(24..27, stations, fn index, point ->
           %{index: index, point: CardRelationings.point(point, chart)}
         end),
       span: Bearingings.arc(stations, chart),
       reverse: Bearingings.arc(Enum.reverse(stations), chart),
       installed_station_27: nil,
       u13: u13_workshop,
       pan:
         ClaspedSections.seat_pan(ClaspedSections.references()["Station 24"], chart)[
           "nativeStation24"
         ]
     }}
  end

evidence = %{
  build: build,
  rows_equal: true,
  table: table,
  owners: owners,
  grade: grade,
  bump_calibration: GroundwardUpstanding.calibration(),
  workshop_stations: workshop,
  u13:
    Map.take(law.u13, [:id, :ordinal, :zeroeth, :center, :locking, :nesting_mount, :actual_return]),
  letter_ids: Enum.map(letters, & &1["id"]),
  card_axes: law.half_turn,
  extent_registration: law.extent_correspondence
}

File.write!(
  System.fetch_env!("XXV_CR199_EVIDENCE"),
  Jason.encode!(evidence, pretty: true) <> "\n"
)
