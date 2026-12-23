# Run from the exact served checkout with MIX_ENV=test and isolated synthetic
# fixture configuration. This script accepts no personal source or live owner.
alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AcquiredTail,
  AtRestRegarding,
  AtRestRestep,
  CardMotor,
  CardRelationings,
  DirectedHarbor,
  HarborMouthing,
  ResoundingReadiness,
  TheatreStanding,
  ThereHereRegard
}

alias PublicSituationMachineTurnZero.Grounding.Standing
alias PublicSituationMachineTurnZero.Workshop.Lanterning

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

database = Repo.config()[:database]
"psm_thirtieth_restep_earline_cr195_harbor" = database
{revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(revision)
"fed7c1ab433dcefc4356ed80924811399eeaf4c5" = build

# Reuse the pinned synthetic setup, its stale/foreign controls and its first
# authorized receive. Stop before its separate next material TURN.
path = Path.expand("test/browser/cr130_fixture.exs")

[setup, _] =
  File.read!(path) |> String.split("# Optional inspection of this exact pair", parts: 2)

{_, context} = Code.eval_string(setup, [], file: path)

%{
  issuer: origin,
  p: receiver,
  exchange: exchange,
  cards: cards,
  expected: expected,
  offer: offer,
  reply: initial_preview,
  receipt: receipt,
  invitation: first_grant,
  request: own_request,
  holding: holding
} = Map.new(context)

read_row = fn profile -> Repo.get!(Standing, profile.owner, log: false) end
read_turn = &(TheatreStanding.current_turn(cards.(&1)) || %{"index" => 0})
prior_turns = Enum.map([origin, receiver], read_turn)
[%{"index" => 1}, %{"index" => 0}] = prior_turns
prior_cards = Enum.map([origin, receiver], cards)

read_opening = fn profile, chart ->
  Grounding.here_engaging(profile.token, holding, expected.(profile), chart)
end

a = read_opening.(receiver, "A")
b = read_opening.(receiver, "B")
^a = read_opening.(receiver, "A")
false = is_nil(a)
# This owner already has a material piece.
nil = read_opening.(origin, "A")
nil = Grounding.here_engaging(receiver.token, holding, ["stale", -1, -1], "A")
nil = Grounding.here_engaging(receiver.token, "other", expected.(receiver), "A")
true = a.frame == b.frame and a.file == b.file and a.here.source == b.here.source
true = a.here.point != a.two.point
4 = length(a.receiver.corners)
true = a.route == ~w(NINTH SEVENTH FIFTH TWO)
%{prospective: nil, new_occupancy: 0, material_receipt: nil, tone: nil} = a

chart_residual = fn vertices_a, vertices_b ->
  Enum.zip_with(vertices_a, vertices_b, fn from, toward ->
    native = CardRelationings.native_point(toward, "B")
    norm(sub(from, CardRelationings.point(native, "A")))
  end)
  |> Enum.max()
end

square_inverse = chart_residual.(a.receiver.corners, b.receiver.corners)
true = square_inverse < 1.0e-9

parcel = fn action, profile, invitation, extra ->
  exchange.(profile, action, Map.put(extra, "invitation", invitation))
end

{:ok, %{receipt: ^receipt}} = parcel.("metadata", receiver, first_grant, %{})
{:error, :unauthorized_pathway} = parcel.("metadata", origin, first_grant, %{})

{:error, :unauthorized_pathway} =
  parcel.("metadata", receiver, first_grant, %{"purpose" => "situation-pathway"})

issue = fn ->
  {:ok, %{guard: guard}} = exchange.(origin, "prepare", offer)
  {:ok, %{invitation: invitation}} = exchange.(origin, "hail", Map.put(offer, "guard", guard))
  invitation
end

decide = fn invitation, choice ->
  {:ok, %{guard: review}} = parcel.("metadata", receiver, invitation, %{})
  parcel.("respond", receiver, invitation, %{"answer" => choice, "guard" => review})
end

decline_grant = issue.()
{:ok, %{response: "declined"}} = decide.(decline_grant, "declined")

{:ok, %{outcome: "declined", hailingReceived: false}} =
  parcel.("outcome", origin, decline_grant, %{})

{:error, :unauthorized_pathway} = parcel.("metadata", receiver, decline_grant, %{})

return_grant = issue.()
{:ok, %{response: "returned"}} = decide.(return_grant, "returned")

{:ok, %{outcome: "returned", hailingReceived: false}} =
  parcel.("outcome", origin, return_grant, %{})

withdraw_grant = issue.()
{:ok, %{guard: _}} = parcel.("metadata", receiver, withdraw_grant, %{})
{:ok, %{withdrawn: true}} = parcel.("withdraw", origin, withdraw_grant, %{})
{:error, :unauthorized_pathway} = parcel.("metadata", receiver, withdraw_grant, %{})
{:ok, %{harbor: own}} = exchange.(origin, "own", own_request)

{:error, :unauthorized_pathway} =
  Grounding.harbor_exchange(
    receiver.token,
    holding,
    ["stale", -1, -1],
    "metadata",
    %{"purpose" => "harbor-regard", "invitation" => withdraw_grant}
  )

# Observe the native expiry rule with a fixed clock, without minting or exposing
# a grant token. The wall-clock expiry of an actual invitation is a separate lane.
true = DirectedHarbor.live?(%{"issuedAt" => 100}, 3_700_000, 3600)
false = DirectedHarbor.live?(%{"issuedAt" => 100}, 3_700_001, 3600)
false = DirectedHarbor.live?(%{"issuedAt" => 100}, 99_999, 3600)

[a_cards, b_cards] = prior_cards
{a_saved, b_saved} = {read_row.(origin), read_row.(receiver)}
nil = a.receiving_course
nil = b.receiving_course

medium_reads =
  for {local_cards, survey_chart} <- [{a_cards, "A"}, {b_cards, "B"}] do
    restep = AtRestRestep.read(local_cards, holding, nil)
    receiver = AtRestRegarding.receiver(restep.prepared || restep.acquired, survey_chart)
    local = CardMotor.originating_bar(local_cards, survey_chart, receiver)
    reading = CardMotor.regard_sacral(local_cards, local, receiver, "two-to-sacral")

    %{
      chart: survey_chart,
      turn: local.turn,
      frame_phase: receiver && receiver.phase,
      direction: reading.direction,
      medium: reading.medium,
      installed_receiver: reading.planes.recepting_framing[:mounted]
    }
  end

[1, 2, 3] = Enum.map(Lanterning.choices(), &elem(&1, 1))
2 = Lanterning.inaugural()
glass = ThereHereRegard.read(b_cards, "B")
%{shared_e_receiver: nil, installed_fold: nil, joined_five_incidence: nil} = glass.safety

tail_b = AcquiredTail.read(a_cards, "B")
tail_a = AcquiredTail.read(a_cards, "A")
^tail_b = AcquiredTail.read(a_cards, "B")
false = is_nil(tail_a)
nil = tail_a.roundabout.supported_return
tail_inverse = chart_residual.([tail_a.current.tail], [tail_b.current.tail])
true = tail_inverse < 1.0e-9

%{"material" => material} = HarborMouthing.candidate(a_cards, "reappoint_harbor_tail")
params = %{"holding" => holding, "material" => material, "degrees" => "30"}
{:ok, ^a_cards, _, twisted} = HarborMouthing.reappoint_tail(a_cards, params)
{:ok, ^a_cards, _, resting} = HarborMouthing.reappoint_tail(a_cards, %{params | "degrees" => "0"})
true = resting["tail"] == twisted["tail"]
true = resting["referenceDirection"] == twisted["referenceDirection"]
true = resting["appointedDirection"] != twisted["appointedDirection"]
{:error, _} = HarborMouthing.reappoint_tail(a_cards, %{params | "degrees" => "181"})
{:error, _} = HarborMouthing.reappoint_tail(a_cards, %{params | "material" => "foreign"})

^a_saved = read_row.(origin)
^b_saved = read_row.(receiver)
^prior_turns = Enum.map([origin, receiver], read_turn)
^prior_cards = Enum.map([origin, receiver], cards)
false = ResoundingReadiness.twist(a_cards).applied

correspondence =
  receipt.correspondence.shared_boundary ++ receipt.correspondence.offered_endpoints

grant_inverse =
  Enum.max(Enum.flat_map(correspondence, &[&1.forward_residual, &1.reverse_residual]))

true = grant_inverse < 1.0e-9

true = a.frame == initial_preview.review.prepared_receiver.frame

digest = fn value ->
  :crypto.hash(:sha256, :erlang.term_to_binary(value, [:deterministic]))
  |> Base.encode16(case: :lower)
end

report = %{
  build: build,
  scope: "independent isolated Tail B synthetic pair; receipt metadata kept local",
  receiver: %{
    charts:
      for(
        o <- [a, b],
        do: Map.take(o, [:chart, :route, :receiver, :new_occupancy, :material_receipt, :tone])
      ),
    round_trip: square_inverse,
    frame_sha256: digest.(a.frame),
    file_sha256: digest.(a.file),
    saved_revision_sha256: digest.(a.saved_revision),
    frame_matches_signed_preview: a.frame == initial_preview.review.prepared_receiver.frame,
    authored_source_present: is_binary(a.file["id"]) and is_binary(a.file["revision"]),
    origin_harbor_selection_present: is_binary(own.occasion),
    source_and_holding_refused: true,
    installed_glass_holds: glass.safety
  },
  grant: %{
    accepted: true,
    exact_receipt: receipt.registration,
    offered_particular: receipt.particular,
    originating_source_sha256: digest.(own.source),
    originating_file_sha256: digest.(own.file),
    originating_frame_sha256: digest.(receipt.issuing.provenance),
    origin_term_receipt: receipt.issuing_term,
    recipient_term_sha256: digest.(receipt.receiving_term),
    finite_rays:
      for(
        side <- [receipt.issuing, receipt.receiving],
        do: %{
          chart: side.chart,
          furnishing:
            Enum.map(side.traces, fn trace ->
              %{
                parameter: trace.hit.parameter,
                inside: trace.hit.inside,
                position: trace.position
              }
            end),
          eye_inside: side.rays["eye"].toward_purchase.inside,
          light_inside: side.rays["light"].toward_purchase.inside,
          eye_forward: side.rays["eye"].toward_purchase.parameter,
          light_forward: side.rays["light"].toward_purchase.parameter
        }
      ),
    reread_exact: true,
    duplicate_refused: true,
    no_receiver_refused: true,
    stale_guard_refused: true,
    sender_and_foreign_refused: true,
    wrong_purpose_refused: true,
    declined: true,
    returned_unelected: true,
    withdrawal_refused: true,
    expiry_boundary: true,
    ordered_offered_points: length(receipt.correspondence.offered_endpoints),
    max_inverse: grant_inverse,
    finite:
      Map.take(receipt.finite_receiving, [
        :common_forward_light,
        :through_selected_span,
        :mounted_width
      ]),
    prior_turns: [1, 0],
    after_turns: [1, 0],
    cards_unchanged: true
  },
  medium: %{
    owner_local: medium_reads,
    joined_prepared_course: nil,
    options: [1, 2, 3],
    inaugural: Lanterning.inaugural(),
    paired_bug_receipt: nil
  },
  tail: %{
    chart_a: tail_a.current.tail,
    chart_b: tail_b.current.tail,
    inverse: tail_inverse,
    prior: tail_a.roundabout.roundabout_reference.predecessor,
    fitted_end: tail_a.roundabout.tail_closure.fitted_end,
    supported_return: nil,
    proposed_twist: twisted["degrees"],
    same_endpoints: true,
    out_of_range_refused: true,
    wrong_material_refused: true,
    mounted_fin: nil,
    occupied_clearance: nil
  }
}

File.write!(
  System.fetch_env!("EARLINE_CR195_EVIDENCE"),
  Jason.encode_to_iodata!(report, pretty: true)
)

if browser_fixture = System.get_env("EARLINE_CR195_BROWSER_FIXTURE") do
  File.write!(browser_fixture, Jason.encode!(%{teacher: origin.name, visitor: receiver.name}))
  File.chmod!(browser_fixture, 0o600)
end
