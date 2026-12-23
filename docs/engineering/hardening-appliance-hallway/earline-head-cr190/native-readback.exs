alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  ContinuityProduction,
  CardRelationings,
  OperativeAtRest
}

alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
alias PublicSituationMachineTurnZeroWeb.Endpoint
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

app = :public_situation_machine_turn_zero
database = System.fetch_env!("PSM_DEV_DATABASE")
"psm_thirtieth_restep_earline_cr190_" <> _ = database
true = Mix.env() == :dev
port = String.to_integer(System.fetch_env!("EARLINE_CR190_PORT"))
scratch = System.fetch_env!("EARLINE_CR190_SCRATCH")
true = Path.type(scratch) == :absolute and File.dir?(scratch)
{build, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(build)
System.put_env("PSM_COMPOSITION_FIXTURE_DB", database)
System.put_env("PSM_GROUNDWARD_CABINET_ROOT", Path.join(scratch, "cabinet"))
File.mkdir_p!(System.fetch_env!("PSM_GROUNDWARD_CABINET_ROOT"))
System.delete_env("PSM_CR058_FIXTURE_FILE")

{:ok, _} = Application.ensure_all_started(:crypto)

Application.put_env(app, :private_machine,
  database: database,
  port: port,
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

Application.put_env(
  app,
  Endpoint,
  Keyword.merge(Application.get_env(app, Endpoint),
    server: true,
    watchers: [],
    code_reloader: false,
    http: [ip: {127, 0, 0, 1}, port: port],
    url: [host: "127.0.0.1", port: port],
    check_origin: ["http://127.0.0.1:#{port}"]
  )
)

{:ok, _} = Application.ensure_all_started(app)
^database = Repo.config()[:database]
true = AtRestRestep.synthetic?()

Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
alias CR058HarborFixture, as: Fixture

holding = "personal"
entering = Path.join(scratch, "entering-fixture.json") |> File.read!() |> Jason.decode!()

login = fn name ->
  {:ok, token} = CoStewardingProfile.authenticate(name, "synthetic-private-passphrase")
  %{token: token, owner: CoStewardingProfile.active(token).owner_id}
end

profiles = Map.new(~w(a b), &{&1, login.(entering[&1])})
foreign = Fixture.profile()
row = fn profile -> Repo.get!(Standing, profile.owner, log: false) end
cards = fn profile -> Grounding.diorama_standing(profile.token).cards end
rows = Enum.map([profiles["a"], profiles["b"], foreign], row)

line = fn profile, chart ->
  ContinuityProduction.source_line(cards.(profile), holding, chart, profile.token, nil)
end

signed =
  for side <- ~w(a b), into: %{} do
    profile = profiles[side]
    a = line.(profile, "A")
    b = line.(profile, "B")
    true = a.exact_return == b.exact_return
    true = a.native == b.native
    true = a.inverse_residual < 1.0e-10 and b.inverse_residual < 1.0e-10
    true = Enum.map(a.addresses, & &1.reciprocal) == Enum.map(b.addresses, & &1.address)
    true = Enum.map(a.addresses, & &1.index) == Enum.to_list(0..9)
    true = Enum.map(a.marks, & &1["address"]) == Enum.to_list(1..length(a.marks))
    true = a.marks == b.marks and a.marks != []
    true = a.course.interval == b.course.interval
    true = a.course.intervals != []
    true = a.course.filed.developed > List.last(a.course.interval)
    true = length(a.course.filed.intervals) == length(a.native) - 1
    true = CardRelationings.point(a.course.zero, "B") == b.course.zero

    for {left, right} <-
          Enum.zip(a.course.intervals, b.course.intervals) ++
            Enum.zip(a.course.filed.intervals, b.course.filed.intervals) do
      true = left.index == right.index
      true = left.predecessor + 1 == left.index
      true = abs(left.distance - right.distance) < 1.0e-10
      true = norm(sub(CardRelationings.point(left.point, "B"), right.point)) < 1.0e-10
      true = left.inverse_residual < 1.0e-10 and right.inverse_residual < 1.0e-10
    end

    for x <- [a, b] do
      true = is_nil(x.regarding.e14.binding)
      true = is_nil(x.regarding.groundward.mounted_seam)
      true = x.regarding.groundward.reference != x.regarding.monitor.line
      true = is_nil(x.course.mark_distance_binding)
      true = is_nil(x.resounding.qualified_resounding)
      true = is_nil(x.resounding.operative_tone) and is_nil(x.resounding.observationing_bell)
    end

    other = profiles[if(side == "a", do: "b", else: "a")]
    nil = ContinuityProduction.source_line(cards.(profile), holding, "B", other.token, nil)

    nil =
      ContinuityProduction.source_line(cards.(profile), "wrong-Holding", "A", profile.token, nil)

    nil = ContinuityProduction.source_line(cards.(profile), holding, "A", foreign.token, nil)

    reading = fn x ->
      Map.take(x, [
        :addresses,
        :course,
        :regarding,
        :resounding,
        :inverse_residual,
        :turn,
        :pocket
      ])
    end

    fingerprint = fn fields ->
      :crypto.hash(:sha256, :erlang.term_to_binary(fields, [:deterministic]))
      |> Base.encode16(case: :lower)
    end

    {side,
     %{
       a: reading.(a),
       b: reading.(b),
       marks: length(a.marks),
       source_fingerprint: fingerprint.(a.exact_return),
       mark_fingerprint: fingerprint.(a.marks),
       full_course_knots: length(a.native)
     }}
  end

true = signed["a"].source_fingerprint != signed["b"].source_fingerprint

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint,
  AtRestOnOn,
  AtRestScene,
  BarLettering,
  BoundedStageOne,
  CardMotor,
  ClaspedSections,
  Computatorium,
  HelicalNext,
  NinthPerch,
  ProjectioningManifold,
  SeventhReference,
  TraversalingPurchase,
  TwoZeroLocalities
}

alias PublicSituationMachineTurnZero.Workshop.{
  SnailBody,
  SnailEmergence,
  SnailWeave,
  SnailWeaveGeometry
}

{:ok, workshop} =
  SnailWeave.import(File.read!("docs/visual-witnesses/snail-weave/two-woven-turns.json"))

saved_workshop = SnailWeave.export(workshop)
emergence = SnailEmergence.model(workshop, SnailWeaveGeometry.model(workshop))
^saved_workshop = SnailWeave.export(workshop)
prefix = emergence.binding.prefix
true = hd(prefix) == emergence.registration.revised_aperture
true = norm(Enum.at(prefix, 32)) < 1.0e-10
true = norm(sub(List.last(prefix), SnailBody.arc_point(0))) < 1.0e-10
false = emergence.registration.seat_motion

copper_points = Enum.map(SnailBody.reference_arc().samples, & &1.point)
plan_repeated_pairs = Enum.zip(copper_points, Enum.drop(copper_points, 96))

separations =
  Enum.map(plan_repeated_pairs, fn {[x, y, z], [u, v, w]} ->
    {norm([x - u, z - w]), abs(y - v)}
  end)

49 = length(separations)
true = Enum.all?(separations, fn {plan, height} -> plan < 1.0e-9 and abs(height - 1) < 1.0e-9 end)
{min_height, max_height} = Enum.min_max(Enum.map(separations, &elem(&1, 1)))

plan_overlap = %{
  samples: length(copper_points),
  plan_repeated_pairs: length(separations),
  max_plan_residual: Enum.max(Enum.map(separations, &elem(&1, 0))),
  min_separation: min_height,
  max_separation: max_height
}

scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
basis = HelicalNext.reference()

basis =
  Map.put(
    basis,
    :conjoint_references,
    AtRestConjoint.reference_reads(basis.roundabout, NinthPerch.read())
  )

study = fn group, id -> Enum.find(group.studies, &(&1.id == id)).evidence end
medium = TraversalingPurchase.medium()
monitor = ProjectioningManifold.reliable()["monitor"]
[world_zero, ground_zero, _] = Computatorium.native_world()["fixed"]["zero_one"]
stations = ClaspedSections.references()

witness =
  for side <- ~w(a b) do
    profile = profiles[side]
    old_cards = cards.(profile)
    source = line.(profile, "A")
    {:ok, current} = Grounding.read(profile.token)
    guard = [current["scope"], current["revision"], old_cards["sequence"]]

    {:ok, _, resource} =
      Grounding.ordinary_resources(
        profile.token,
        holding,
        source.file.path,
        source.file.id,
        source.turn,
        standing: guard
      )

    true =
      Map.take(resource, ~w(id revision)) == %{
        "id" => source.file.id,
        "revision" => source.file.revision
      }

    {:error, :resource} =
      Grounding.ordinary_resources(
        "not-an-active-credential",
        holding,
        source.file.path,
        source.file.id,
        source.turn,
        standing: guard
      )

    {:ok, folder, nil} =
      Grounding.ordinary_resources(profile.token, holding, [], nil, source.turn, standing: guard)

    phase =
      BoundedStageOne.context(
        build,
        scene.geometry_revision,
        holding,
        %{turn: source.turn},
        old_cards
      )

    descriptor = Map.take(resource, ~w(id label revision))

    read_ground = %{
      folder: Map.take(folder, ~w(id label)),
      file: %{descriptor: descriptor},
      acquired_file: %{descriptor: descriptor}
    }

    [{chart_a, reading_a}, {chart_b, reading_b}] =
      for chart <- ~w(A B) do
        {chart, AtRestConjoint.read(old_cards, sources, chart, read_ground, basis, phase)}
      end

    {^chart_a, ^chart_b} = {"A", "B"}

    chest_read = TwoZeroLocalities.read("origins", "A", old_cards)
    axle_a = study.(reading_a.axle_regarding, "02").axle
    [low, high] = axle_a.a_bounds

    axle_foot = [
      (Enum.at(low, 0) + Enum.at(high, 0)) / 2,
      Enum.at(low, 1),
      (Enum.at(low, 2) + Enum.at(high, 2)) / 2
    ]

    true = norm(sub(axle_foot, ground_zero)) < 1.0e-9

    operands = [
      {"world_zero", world_zero, "Computatorium.native_world/0 · WORLD ZERO"},
      {"groundward_zero", ground_zero, "Computatorium.native_world/0 · source Groundward"},
      {"axle_foot", axle_foot, "AtRestAxleRegarding · registered hardware comparison"},
      {"footing", get_in(medium, ["footing", "coil", "contact"]),
       "TraversalingPurchase.medium/0#/footing/coil/contact"},
      {"seat", medium["seat"], "TraversalingPurchase.medium/0"},
      {"sacral", medium["sacral"], "TraversalingPurchase.medium/0"},
      {"xt_hip", medium["hips"]["left"], "CivicInstrument through TraversalingPurchase.medium/0"},
      {"yt_hip", medium["hips"]["right"],
       "CivicInstrument through TraversalingPurchase.medium/0"},
      {"eye", reading_a.tupleship.zeros.upper, "ConjointZero through AtRestTupleship"},
      {"voicing", reading_a.tupleship.zeros.lower, "ConjointZero through AtRestTupleship"},
      {"sound_cup", medium["soundCup"], "CardThreshold through TraversalingPurchase.medium/0"},
      {"reliable_monitor", monitor["center"], "ProjectioningManifold.reliable/0"}
    ]

    charts =
      for {chart, reading} <- [{chart_a, reading_a}, {chart_b, reading_b}] do
        signed_origin = CardRelationings.point(axle_foot, chart)

        offsets =
          for {office, native, consumer} <- operands do
            point = CardRelationings.point(native, chart)
            vector = sub(point, signed_origin)
            expected = ClaspedSections.vector(sub(native, axle_foot), chart)
            residual = norm(sub(vector, expected))
            inverse = CardRelationings.native_point(point, chart)
            true = residual < 1.0e-9 and norm(sub(inverse, native)) < 1.0e-9

            %{
              office: office,
              native: native,
              point: point,
              offset: vector,
              reciprocal_residual: residual,
              inverse_residual: norm(sub(inverse, native)),
              consumer: consumer
            }
          end

        pivot = reading.tupleship.akimbo.body.origin
        present = study.(reading.oag_regarding, "D")
        body = reading.tupleship.groundward_gallery.hips
        center = reading.tupleship.center

        {:ok, w} =
          BarLettering.read(
            old_cards,
            CardMotor.originating_bar(old_cards, chart, nil),
            "W",
            hd(BarLettering.roomings())
          )

        {:ok, m} =
          BarLettering.read(
            old_cards,
            CardMotor.originating_bar(old_cards, chart, nil),
            "M",
            hd(BarLettering.roomings())
          )

        %{
          chart: chart,
          offsets: offsets,
          axle_bounds: axle_a.a_bounds,
          local_sacral_pivot: pivot,
          hip_comparison: body,
          center_frame: center.frames,
          center_incidence: center.controls,
          lanterning: %{
            source: center.paired.source,
            reference_count: length(center.paired.stations),
            actual: center.paired.actual_lanterning
          },
          e14: %{
            address: present.lexical_address,
            binding: present.ordinary_road.e14_binding,
            alignment: present.e_alignment,
            material_sweep: present.swept_section
          },
          string_pointer: reading.string_regarding.pointer,
          prepared_tail: reading.string_regarding.interim_interim_tail,
          file_pointer:
            Map.take(reading.tupleship.cubical.groundward, [
              :computer_world_point,
              :folder_world_point,
              :acquired_here,
              :computer
            ]),
          letters:
            Enum.map(
              [w, m],
              &%{
                letter: &1.letter,
                definition: &1.definition,
                inverse_residual: &1.geometry.inverse_residual
              }
            )
        }
      end

    {:ok, state} = AtRestOnOn.begin(old_cards, sources, holding, guard)
    [left, right] = state.instrument.bar.endpoints

    pairs =
      for chart <- ~w(A B), {dl, dr} <- [{0, 0}, {1, 1}, {-1, -1}, {1, -1}, {-1, 1}] do
        request = %{
          "token" => state.token,
          "source" => state.instrument.bar.source,
          "side" => chart,
          "contacts" => [
            %{"id" => 1, "point" => left, "delta" => dl},
            %{"id" => 2, "point" => right, "delta" => dr}
          ]
        }

        {:ok, ^state, %{pair: preview}} =
          AtRestOnOn.preview_pair(state, guard, old_cards, holding, request)

        {:error, _} = AtRestOnOn.preview_pair(state, [:stale], old_cards, holding, request)

        %{
          chart: chart,
          deltas: [dl, dr],
          station: preview.station,
          common: preview.common,
          differential: preview.differential,
          source: preview.source,
          corners: preview.corners
        }
      end

    ^old_cards = cards.(profile)

    %{
      side: side,
      file: Map.take(resource, ~w(id label revision)),
      authored_bearing:
        get_in(old_cards, ["traversaling_purchase", "turns", Access.at(-1), "bearing"]),
      owner_file_revision_exact: true,
      no_credential_refused: true,
      charts: charts,
      pairs: pairs,
      issue_points: %{human: chest_read.human.issue_point, nozzle_pupil: chest_read.machine.pupil}
    }
  end

source_witness = %{
  owners: witness,
  plan_overlap: plan_overlap,
  groundward_joining_lines: Computatorium.joining_lines(),
  monitor_seam: Map.take(TraversalingPurchase.seam(), ~w(line actualPinning discrepancy)),
  station_24: stations["Station 24"],
  station_27: stations["Station 27"],
  e_u_ancestry: [
    SeventhReference.inscription_ancestry() | SeventhReference.inscription_references()
  ],
  workshop: %{
    origin: emergence.registration.fixed_seat,
    eye: emergence.registration.revised_eye,
    aperture: hd(prefix),
    center: Enum.at(prefix, 32),
    helix_join: List.last(prefix),
    join_tangent: emergence.binding.join_tangent,
    prefix_addresses: emergence.binding.prefix_addresses,
    prefix_samples: length(prefix),
    width: emergence.binding.material_width,
    seam_edge: emergence.binding.seam,
    scope: emergence.binding.continuity,
    clearances: emergence.physical_clearance,
    actual_seat_motion: emergence.registration.seat_motion
  }
}

write = fn name, payload ->
  target = Path.join(scratch, name)
  File.write!(target <> ".next", Jason.encode!(payload, pretty: true))
  File.chmod!(target <> ".next", 0o600)
  File.rename!(target <> ".next", target)
end

^rows = Enum.map([profiles["a"], profiles["b"], foreign], row)
write.("source-witness.json", source_witness)
write.("browser-fixture.json", Map.take(entering, ~w(a b)) |> Map.put("build", build))

done = Path.join(scratch, "browser-done.json")

browser =
  Enum.reduce_while(1..1400, nil, fn _, _ ->
    case File.read(done) do
      {:ok, encoded} ->
        {:halt, Jason.decode!(encoded)}

      {:error, :enoent} ->
        Process.sleep(300)
        {:cont, nil}
    end
  end)

true = is_map(browser)
^rows = Enum.map([profiles["a"], profiles["b"], foreign], row)
write.("evidence.json", %{build: build, owners: signed, browser: browser, exact_saved_rows: true})
