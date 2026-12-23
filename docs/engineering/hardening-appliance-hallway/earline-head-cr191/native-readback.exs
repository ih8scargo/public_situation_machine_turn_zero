alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestAxleRegarding,
  AtRestOnOn,
  AtRestRestep,
  AtRestScene,
  ContinuityProduction,
  CardRelationings,
  ClaspedSections,
  Computatorium,
  OperativeAtRest
}

alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
alias PublicSituationMachineTurnZeroWeb.Endpoint
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

app = :public_situation_machine_turn_zero
database = System.fetch_env!("PSM_DEV_DATABASE")
"psm_thirtieth_restep_earline_cr191_" <> _ = database
true = Mix.env() == :dev
port = String.to_integer(System.fetch_env!("EARLINE_CR191_PORT"))
scratch = System.fetch_env!("EARLINE_CR191_SCRATCH")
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

sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
a_seated = AtRestAxleRegarding.seated_reference("A")
b_seated = AtRestAxleRegarding.seated_reference("B")
true = length(a_seated.offices) == 11
true = a_seated.axle.foot == [3.0, 0.0, -3.0]
true = norm(sub(a_seated.axle.extent, [0.12, 0.94, 0.12])) < 1.0e-12
true = a_seated.agar.sight == Enum.reverse(a_seated.agar.return)
true = a_seated.agar.ribbon.source_join_residual < 1.0e-12
true = is_nil(a_seated.agar.ribbon.center_attachment)
true = abs(a_seated.native_hip_difference) < 1.0e-12
true = length(a_seated.hip_sections) == 3

for {a, b} <- Enum.zip(a_seated.offices, b_seated.offices) do
  true = a.id == b.id
  true = norm(sub(ClaspedSections.vector(a.offset, "B"), b.offset)) < 1.0e-12
  true = norm(sub(CardRelationings.point(a.point, "B"), b.point)) < 1.0e-12
  true = a.inverse_residual < 1.0e-12 and b.inverse_residual < 1.0e-12
end

line = fn profile, chart ->
  ContinuityProduction.source_line(cards.(profile), holding, chart, profile.token, nil)
end

signed =
  for side <- ~w(a b), into: %{} do
    profile = profiles[side]
    a = line.(profile, "A")
    b = line.(profile, "B")
    true = a.exact_return == b.exact_return
    true = Enum.map(a.interim, & &1.glyph) == ["0", "I"]

    true =
      Enum.map(a.interim, &CardRelationings.point(&1.reference, "B")) ==
        Enum.map(b.interim, & &1.reference)

    true = is_nil(a.succession.receiver_27) and is_nil(a.succession.authored_mark_point)
    true = is_nil(a.regarding.additional_u.bar_binding)
    true = a.succession.phase.carried == b.succession.phase.carried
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
        :interim,
        :succession,
        :inverse_residual,
        :turn,
        :pocket
      ])
    end

    fingerprint = fn fields ->
      :crypto.hash(:sha256, :erlang.term_to_binary(fields, [:deterministic]))
      |> Base.encode16(case: :lower)
    end

    paired =
      case AtRestOnOn.begin(cards.(profile), sources, holding, 7) do
        {:error, first} ->
          %{refusal: first}

        {:ok, state} ->
          [left, right] = state.instrument.bar.endpoints
          base = %{"source" => state.instrument.bar.source, "token" => state.token}

          read_pair = fn chart, l, r ->
            Map.merge(base, %{
              "side" => chart,
              "contacts" => [
                %{"id" => 11, "point" => left, "delta" => l},
                %{"id" => 22, "point" => right, "delta" => r}
              ]
            })
          end

          {:error, _} =
            AtRestOnOn.preview_pair(state, 8, cards.(profile), holding, read_pair.("A", 0, 0))

          {:error, _} =
            AtRestOnOn.preview_pair(state, 7, cards.(profile), "wrong", read_pair.("B", 0, 0))

          {:error, _} =
            AtRestOnOn.preview_pair(
              %{state | closure: %{}},
              7,
              cards.(profile),
              holding,
              read_pair.("A", 0, 0)
            )

          for chart <- ~w(A B), {l, r} <- [{0, 0}, {1, 1}, {-1, -1}, {0, 1}, {1, 0}, {-1, 1}] do
            {:ok, ^state, %{pair: pair}} =
              AtRestOnOn.preview_pair(state, 7, cards.(profile), holding, read_pair.(chart, l, r))

            preview = pair.seam_preview
            true = preview.inverse_residual < 1.0e-12
            true = is_nil(preview.mounted_deformation) and is_nil(preview.lanterning)

            for {edge, delta} <- Enum.zip(preview.edges, [l, r]) do
              true = edge.station == state.approach.bar_scan + delta
              true = Enum.all?(edge.displacement, &(norm(&1) < 1.0e-12)) == (delta == 0)
            end

            %{
              chart: chart,
              common: pair.common,
              differential: pair.differential,
              preview: preview
            }
          end
      end

    {side,
     %{
       paired: paired,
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
  BoundedStageOne,
  ProjectioningLaw,
  ResoundingReadiness,
  SeventhReference,
  TheatreStanding,
  TwoZeroLocalities
}

phase = BoundedStageOne.phase_registration(sources)

# The public Horn guard has an unconditional refusal for this approaching
# counterpart. The witness never elects an ordinary material or Sounding action.
{:error, awaiting_approaching} =
  ProjectioningLaw.horn_release(phase, %{
    "receiver" => phase.receiver,
    "ship" => "approaching",
    "hand" => 1
  })

{:error, wrong_receiver} =
  ProjectioningLaw.horn_release(phase, %{"receiver" => "unregistered-locality"})

{:error, duplicate} =
  ProjectioningLaw.horn_release(phase, %{"already_rolled" => true})

junction =
  for side <- ~w(a b) do
    profile = profiles[side]
    owner_cards = cards.(profile)
    native = line.(profile, "A")
    record = TheatreStanding.current_turn(owner_cards)
    {:ok, standing} = Grounding.read(profile.token)
    expected = [standing["scope"], standing["revision"], owner_cards["sequence"]]

    {:ok, folder, descriptor} =
      Grounding.ordinary_resources(
        profile.token,
        holding,
        native.file.path,
        native.file.id,
        native.turn,
        standing: expected
      )

    true =
      Map.take(descriptor, ~w(id revision)) == %{
        "id" => native.file.id,
        "revision" => native.file.revision
      }

    %{material_pinning: "held"} = TwoZeroLocalities.pointer(descriptor)
    receipt = record["reciprocalSuccession"]
    head = get_in(receipt, ~w(headTail head projected point))
    tail = get_in(receipt, ~w(headTail tail point))
    ^tail = get_in(receipt, ~w(stringingCustody chaining terminal))
    [zero, i] = native.interim
    true = {zero.glyph, zero.reference, i.glyph, i.reference} == {"0", head, "I", tail}
    true = is_nil(native.succession.authored_mark_point)
    true = is_nil(native.course.mark_distance_binding)
    true = is_nil(native.succession.receiver_27)
    true = is_nil(native.regarding.e14.segment_addresses)
    true = is_nil(native.regarding.additional_u.bar_binding)

    guards =
      for chart <- ~w(A B) do
        reading = line.(profile, chart)
        %{center: center, normal: normal} = reading.course.receiver_reference

        true =
          norm(
            sub(center, CardRelationings.point(native.course.receiver_reference.center, chart))
          ) < 1.0e-9

        true =
          norm(
            sub(normal, ClaspedSections.vector(native.course.receiver_reference.normal, chart))
          ) < 1.0e-9

        [
          chart: chart,
          receiver: reading.course.receiver_reference,
          interim: reading.interim,
          e14: reading.regarding.e14,
          u17: reading.regarding.additional_u,
          finite_bar_comparison: reading.regarding.bar,
          working_bar:
            Enum.map(Computatorium.reference().bar, &CardRelationings.point(&1, chart)),
          phase: reading.succession.phase
        ]
        |> Map.new()
      end

    retained = ResoundingReadiness.cupping(owner_cards, native.turn)
    [] = ResoundingReadiness.cupping(owner_cards, native.turn - 1).retained
    nil = retained.qualified_resounding
    nil = retained.operative_tone
    nil = retained.observationing_bell

    ^owner_cards = cards.(profile)

    %{
      side: side,
      turn: record["index"],
      bearing: record["bearing"],
      pocket: native.pocket,
      holding: holding,
      folder: Map.take(folder, ~w(id label)),
      file: Map.take(descriptor, ~w(id label revision)),
      term: native.authored_revision,
      road_registration: native.registration,
      term_matches_receipt: native.authored_revision == receipt["revision"],
      exact_chained_tail: true,
      head: head,
      tail: tail,
      chart_reads: guards,
      retained_cupping: retained,
      wrong_preceding_cupping_count: 0
    }
  end

true = Enum.all?(junction, & &1.term_matches_receipt)

dependency = %{
  junction: "CR-191 E/U/PINNING",
  owners: junction,
  lexical_sources: [
    SeventhReference.inscription_ancestry() | SeventhReference.inscription_references()
  ],
  horn_refusals: %{
    approaching_same_receiver: awaiting_approaching,
    wrong_receiving_locality: wrong_receiver,
    duplicate: duplicate
  },
  ordinary_qualified_election_exercised: false
}

write = fn name, payload ->
  target = Path.join(scratch, name)
  File.write!(target <> ".next", Jason.encode!(payload, pretty: true))
  File.chmod!(target <> ".next", 0o600)
  File.rename!(target <> ".next", target)
end

^rows = Enum.map([profiles["a"], profiles["b"], foreign], row)
write.("dependency-source.json", dependency)

if System.get_env("EARLINE_CR191_RECORD_ONLY") == "1" do
  System.stop(0)
  Process.sleep(:infinity)
end

write.(
  "browser-fixture.json",
  Map.merge(Map.take(entering, ~w(a b)), %{
    "build" => build,
    "bar" => %{source: sources["transverse-bar"].source, endpoints: Computatorium.reference().bar}
  })
)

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

write.("evidence.json", %{
  build: build,
  owners: signed,
  seated: %{a: a_seated, b: b_seated},
  head_a_dependency: dependency,
  browser: browser,
  exact_saved_rows: true
})
