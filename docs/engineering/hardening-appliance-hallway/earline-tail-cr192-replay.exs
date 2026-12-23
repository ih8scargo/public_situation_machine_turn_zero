alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRegarding,
  AtRestRestep,
  AtRestScene,
  BarLettering,
  CardMotor,
  CardRelationings,
  ContinuityProduction,
  FurnishingSurface,
  InauguralComingAboard,
  ProjectioningLaw,
  ProjectioningManifold,
  ResoundingReadiness,
  SeamContacts,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Grounding.{AuthoredOrigin, CoStewardingProfile, Standing}
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

database = Repo.config()[:database]
"psm_thirtieth_restep_earline_cr189_" <> _ = database
^database = System.fetch_env!("PSM_TEST_DATABASE")
{build, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"1c14a0d00bdc383b69f250a23ddd0e4634d78df7" = String.trim(build)
app = :public_situation_machine_turn_zero
Application.put_env(app, :dev_routes, true)

Application.put_env(app, :private_machine,
  database: database,
  presentation: "thirtieth-at-rest",
  constitutional_shell: true,
  constitutional_succession: true,
  two_zero_localities: true,
  encompassing_cards: true
)

fixture = System.fetch_env!("EARLINE_CR190_FIXTURE") |> File.read!() |> Jason.decode!()

lookup = fn name ->
  {:ok, token} = CoStewardingProfile.authenticate(name, "synthetic-private-passphrase")
  %{token: token, owner: CoStewardingProfile.active(token).owner_id}
end

b = lookup.(fixture["b"])
a = lookup.(fixture["a"])
true = a.owner != b.owner
cards = fn profile -> Grounding.diorama_standing(profile.token).cards end
row = fn profile -> Repo.get!(Standing, profile.owner, log: false) end
existing = Enum.map([b, a], row)
holding = "personal"

digest = fn term ->
  :crypto.hash(:sha256, :erlang.term_to_binary(term, [:deterministic]))
  |> Base.encode16(case: :lower)
end

standing = row.(b)
baseline_cards = cards.(b)
baseline_line = ContinuityProduction.source_line(baseline_cards, holding, "B", b.token, nil)
baseline_receipt = TheatreStanding.current_turn(baseline_cards)["reciprocalSuccession"]
[baseline_span] = baseline_line.course.intervals

identity = %{
  exact_return: baseline_line.exact_return,
  owner_bound_row_sha256: digest.({b.owner, standing.revision, standing.standing}),
  native_receipt_sha256: digest.(baseline_receipt),
  groundward_b: CardMotor.originating_bar(baseline_cards, "B", nil).zero.ground,
  road_ordered_native: baseline_line.native,
  prefix_interval: baseline_line.course.interval,
  prefix_b: [baseline_span.from, baseline_span.point],
  receiver_b: baseline_line.course.receiver_reference,
  authored_bearing_a: baseline_receipt["bearing"],
  aperture: baseline_receipt["aperture"]
}

rooming = hd(BarLettering.roomings())
things = Map.new(AtRestScene.read().things, &{&1.id, &1})
letters = ~w(C I T M W V R)
^letters = BarLettering.letters()

readings =
  for {owner, other} <- [{b, a}, {a, b}] do
    snapshot = cards.(owner)
    source = AtRestRestep.read(snapshot, holding, nil)
    %{acquired: acquired} = source
    %{"standing" => "bound", "record" => archive} = AuthoredOrigin.read(snapshot)

    {:ok, folder, descriptor} =
      Grounding.ordinary_resources(owner.token, holding, ["garden"], "garden-notes", 0)

    "garden" = folder["id"]
    true = descriptor == archive["descriptor"]
    nil = ContinuityProduction.source_line(snapshot, holding, "B", other.token, nil)

    by_chart =
      for chart <- ~w(B A) do
        line = ContinuityProduction.source_line(snapshot, holding, chart, owner.token, nil)
        true = line.authored_revision == archive["authoredRevision"]
        true = line.file.revision == descriptor["revision"]
        %{binding: nil, segment_addresses: nil} = line.regarding.e14

        %{receiver_27: nil, authored_mark_point: nil, phase: %{carried: 0}, seventh: nil} =
          line.succession

        receiver = AtRestRegarding.receiver(acquired, chart)
        origin = CardMotor.originating_bar(snapshot, chart, receiver)

        {:error, :unregistered_letter_or_rooming} =
          BarLettering.read(snapshot, origin, "E", rooming)

        glyphs =
          for letter <- letters, into: %{} do
            {:ok, glyph} = BarLettering.read(snapshot, origin, letter, rooming)
            nil = glyph.material_deformation
            true = glyph.geometry.inverse_residual < 1.0e-12
            true = glyph.purchasing.road == line.registration
            true = glyph.purchasing.custody.term == line.authored_revision
            {letter, glyph.geometry.ordered_source}
          end

        [%{glyph: "0", reference: head}, %{glyph: "I", reference: tail}] = line.interim
        native = &CardRelationings.native_point(&1, chart)
        bar_paths = [origin.bar.endpoints, origin.bar.working.endpoints]

        distances =
          for bar <- bar_paths do
            %{"contacts" => [], "nearest" => %{residual: distance}} =
              SeamContacts.finite_course(
                Enum.map(bar, native),
                Enum.map([head, tail], native),
                chart
              )

            distance
          end

        # The chord and registered/working Bars are existing source comparisons.
        # A hit in the retained receiver alone would confer no Crossing or PINNING.
        hit = ProjectioningManifold.incidence(receiver.corners, head, sub(tail, head))
        inverse_hit = ProjectioningManifold.incidence(receiver.corners, tail, sub(head, tail))
        %{parameter: 1.0, inside: true, uv: [0.5, 0.5]} = hit
        %{parameter: opposite_t, inside: true, uv: [0.5, 0.5]} = inverse_hit
        true = abs(opposite_t) < 1.0e-12
        true = norm(sub(hit.point, inverse_hit.point)) < 1.0e-12

        directed = CardMotor.regard_sacral(snapshot, origin, receiver, "two-to-sacral")
        3 = length(directed.direction.sections)

        for section <- directed.direction.sections do
          "shared finite vertex" = section.incidence.locality
          true = abs(section.incidence.parameter - 1) < 1.0e-12
        end

        crossing = ProjectioningManifold.crossing_regard(things["projectioning-crossing"], chart)

        for {_, diagonal} <- crossing.diagonals do
          true = abs(diagonal.unit_diagonal - :math.sqrt(2)) < 1.0e-12
          2 = length(diagonal.halves)
        end

        %{
          chart: chart,
          line: line.exact_return,
          head: native.(head),
          tail: native.(tail),
          glyphs: glyphs,
          bar_misses: distances,
          receiver_hit: hit,
          medium: directed.medium.two.disposition
        }
      end

    [across, here] = by_chart
    true = across.line == here.line
    true = across.glyphs == here.glyphs
    true = norm(sub(across.head, here.head)) < 1.0e-12
    true = norm(sub(across.tail, here.tail)) < 1.0e-12

    true =
      Enum.zip(across.bar_misses, here.bar_misses)
      |> Enum.all?(fn {x, y} -> abs(x - y) < 1.0e-12 end)

    %{qualified_resounding: nil, operative_tone: nil, observationing_bell: nil, retained: [_]} =
      ResoundingReadiness.cupping(snapshot, 1)

    %{retained: []} = ResoundingReadiness.cupping(snapshot, 0)
    Enum.map(by_chart, &Map.drop(&1, [:glyphs]))
  end

{:error, refusal} =
  ProjectioningLaw.horn_release(%{receiver: "same"}, %{
    "receiver" => "same",
    "ship" => "approaching",
    "hand" => 1
  })

true = refusal =~ "RE-SOUNDING refused"
^existing = Enum.map([b, a], row)

# The only new writer action is a disposable Human-authored Slate draft.
# It exercises the existing authorized File connector before any acquisition.
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
alias CR058HarborFixture, as: Fixture
draft_owner = Fixture.profile()
prepared = cards.(draft_owner)
binding = InauguralComingAboard.successor_candidate(prepared)

{:ok, prospect} =
  InauguralComingAboard.successor_prospect(
    prepared,
    Map.merge(binding, %{"address" => [0, 0], "placement" => "from-within"})
  )

{:ok, _} =
  Fixture.event(draft_owner.token, "inaugural_successor", %{
    "lock" => prospect,
    "face" => "A",
    "expected_sequence" => prepared["sequence"],
    "expected_holding" => holding
  })

{:ok, _, file} =
  Grounding.ordinary_resources(draft_owner.token, holding, ["garden"], "garden-notes", 0)

{:ok, _, before_file} =
  Grounding.ordinary_resources(draft_owner.token, holding, ["garden"], "garden-notes", 0,
    preview: true
  )

draft = "E · e\u0301 · I · R"

entry = %{
  "turn" => "0",
  "text" => draft,
  "draft_source" => %{"path" => ["garden"], "descriptor" => file}
}

{:ok, _} = Fixture.event(draft_owner.token, "ordinary_text", entry)
saved_draft = cards.(draft_owner)
^draft = FurnishingSurface.read(saved_draft)["text"]

true =
  String.graphemes(draft) == String.graphemes(FurnishingSurface.read(cards.(draft_owner))["text"])

nil = TheatreStanding.current_turn(saved_draft)
%{"standing" => "unacquired"} = AuthoredOrigin.read(saved_draft)

{:ok, _, ^before_file} =
  Grounding.ordinary_resources(draft_owner.token, holding, ["garden"], "garden-notes", 0,
    preview: true
  )

for bad <- [%{"revision" => "stale"}, %{"id" => "unregistered-file"}] do
  wrong = put_in(entry, ["draft_source", "descriptor"], Map.merge(file, bad))

  {:error, "The selected File or its originating revision no longer agrees."} =
    Fixture.event(draft_owner.token, "ordinary_text", wrong)

  ^saved_draft = cards.(draft_owner)
end

^existing = Enum.map([b, a], row)

if output = System.get_env("EARLINE_CR192_OCCURRENCE") do
  packet = %{
    junction: "CR-192 /02 E14, temporary 0/I and finite Crossing comparator",
    executable: String.trim(build),
    locator: "Tail B's existing CR-190/191 disposable acquired witness, B-first owner",
    scope: "Public synthetic evidence. Authenticated fixture access must be arranged separately.",
    b_first: identity,
    measurements: List.first(readings),
    unchanged_acquired_rows: 2,
    acquired_turns_during_replay: 0
  }

  File.write!(
    output,
    Jason.encode_to_iodata!(packet, pretty: true) |> IO.iodata_to_binary() |> Kernel.<>("\n")
  )
end

IO.inspect(
  %{
    readings: readings,
    draft_graphemes: String.graphemes(draft),
    prior_owners_unchanged: 2,
    acquisitions: 0,
    horn_refusal: refusal
  },
  label: "CR-192 Tail B"
)
