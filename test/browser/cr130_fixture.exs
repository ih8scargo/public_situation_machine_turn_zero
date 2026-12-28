# Existing ordinary isolated synthetic acquisition, with no external Hailing.
alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  AtRestStorybooking,
  CardRelationings,
  AcquiredTail,
  InauguralComingAboard,
  SameMaterialCourse,
  SameMaterialSource,
  TheatreStanding
}

# This fixture cannot authorize a sweep. The isolated launch must already
# supply the private synthetic profile and its matching test database.
"1" = System.fetch_env!("PSM_TEST_SYNTHETIC_RESTEP")
"psm_thirtieth_restep_" <> _ = database = Repo.config()[:database]
^database = System.fetch_env!("PSM_DEV_DATABASE")
true = AtRestRestep.synthetic?()
System.delete_env("PSM_CR058_FIXTURE_FILE")
System.put_env("PSM_COMPOSITION_FIXTURE_DB", database)
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
alias CR058HarborFixture, as: Fixture

issuer = Fixture.profile()
approaching = Fixture.profile()
true = issuer.owner != approaching.owner
holding = "personal"
cards = fn profile -> Grounding.diorama_standing(profile.token).cards end

expected = fn profile ->
  {:ok, state} = Grounding.read(profile.token)
  [state["scope"], state["revision"], state["cardMotor"]["sequence"]]
end

exchange = fn profile, action, input ->
  Grounding.harbor_exchange(
    profile.token,
    holding,
    expected.(profile),
    action,
    Map.put_new(input, "purpose", "harbor-regard")
  )
end

author = fn profile, text ->
  native = cards.(profile)
  binding = InauguralComingAboard.successor_candidate(native)

  {:ok, prospect} =
    InauguralComingAboard.successor_prospect(
      native,
      Map.merge(binding, %{"address" => [0, 0], "placement" => "from-within"})
    )

  {:ok, _} =
    Fixture.event(profile.token, "inaugural_successor", %{
      "lock" => prospect,
      "face" => "A",
      "expected_sequence" => native["sequence"],
      "expected_holding" => holding
    })

  {:ok, _, file} =
    Grounding.ordinary_resources(profile.token, holding, ["garden"], "garden-notes", 0)

  {:ok, _} =
    Fixture.event(profile.token, "ordinary_text", %{
      "turn" => "0",
      "text" => text,
      "draft_source" => %{"path" => ["garden"], "descriptor" => file}
    })
end

operate = fn profile, action, extra ->
  {:ok, room} = Grounding.rooming_fashion(profile.token, holding, "read", nil)

  guard = %{
    "action" => action,
    "frame" => room["frame"]["identity"],
    "expected" => room["revision"]
  }

  Grounding.rooming_operation(profile.token, :ft, holding, nil, Map.merge(guard, extra))
end

acquire = fn profile ->
  nil = TheatreStanding.current_turn(cards.(profile))
  {:ok, _} = AtRestRestep.regard(profile.token, cards.(profile), holding, 9)

  for locality <- ~w(one two) do
    {:ok, read} = Grounding.rooming_fashion(profile.token, holding, "read", nil)

    {:ok, _} =
      operate.(profile, "save", %{"locality" => locality, "digest" => read["stringRevision"]})
  end

  {:ok, saved} = Grounding.rooming_fashion(profile.token, holding, "read", nil)

  {:ok, staged} =
    operate.(profile, "pending", %{"locality" => "two", "draft" => saved["record"]["two"]["id"]})

  pending = staged["record"]["pending"]

  {:ok, _} =
    operate.(profile, "elect", %{
      "pending" => pending["id"],
      "receiver" => pending["preparedReceiver"]
    })

  {:ok, lock} = AtRestRestep.lock(profile.token, cards.(profile), holding)

  staged_cards = cards.(profile)
  lock_read = AtRestRestep.read(staged_cards, holding, lock)

  %{phase: "prepared", turn: 0} =
    before = AtRestStorybooking.local(staged_cards, "A", lock_read, nil)

  nil = AtRestStorybooking.local(staged_cards, "B", lock_read, nil)
  nil = TheatreStanding.current_turn(staged_cards)

  sweep = %{"token" => lock.token, "face" => "A", "from" => [300, 0], "toward" => [300, 360]}
  {:ok, _} = AtRestRestep.sweep(profile.token, staged_cards, holding, lock, sweep)
  next = cards.(profile)
  %{"index" => 1} = TheatreStanding.current_turn(next)
  {:error, _} = AtRestRestep.sweep(profile.token, next, holding, lock, sweep)
  %{turn: turn, binding: material} = source = SameMaterialSource.read(next)
  %{phase: "acquired", turn: 1} = a = AtRestStorybooking.local(next, "A", nil, source)
  %{phase: "acquired", turn: 1} = b = AtRestStorybooking.local(next, "B", nil, source)
  ^a = AtRestStorybooking.local(next, "A", nil, source)
  keys = [:term, :order, :count, :road, :pocket, :address]
  true = Map.take(before, keys) == Map.take(a, keys)
  true = Map.take(a, keys) == Map.take(b, keys)
  %{cards: next, term: material.term, token: material.token, turn: turn, a: a, b: b}
end

{:ok, unstarted} = Grounding.rooming_fashion(approaching.token, holding, "read", nil)
%{"head" => first_zero, "tail" => second_zero} = unstarted["projectioning"]["reservedZeros"]
"reserved" = first_zero["standing"]
"reserved" = second_zero["standing"]
true = first_zero["identity"] != second_zero["identity"]
nil = second_zero["reference"]["actualPinning"]
nil = unstarted["record"]["two"]

{:ok, _} = author.(issuer, "A repeated A · same File")
{:ok, _} = author.(approaching, "B distinct File B")
one = acquire.(issuer)
{:ok, _} = Fixture.appoint(issuer.token, one.cards)

nil = TheatreStanding.current_turn(cards.(approaching))
nil = SameMaterialCourse.read(cards.(approaching), "B", one.token, 1)

{:ok, %{receipts: []}} =
  Grounding.situation_pathway(approaching.token, holding, expected.(approaching), "read", %{})

request = %{"kind" => "acquired", "chart" => "A"}
{:ok, %{harbor: own}} = exchange.(issuer, "own", request)
nil = own.selected
nil = own.offices

selection =
  Map.merge(request, %{
    "binding" => own.source,
    "occasion" => nil,
    "bearing" => "provision",
    "start" => 3,
    "count" => 8
  })

{:ok, %{guard: guard}} = exchange.(issuer, "inquire", selection)
{:ok, %{harbor: selected}} = exchange.(issuer, "fashion", Map.put(selection, "guard", guard))
"repeated" = selected.selected.particular
true = selected.offices["eye"].area > 0
nil = selected.offices["light"]
nil = selected.support.attachment
nil = selected.support.second_pocket_contact
{:ok, %{harbor: reflected}} = exchange.(issuer, "own", %{request | "chart" => "B"})
true = selected.support.selected_section == reflected.support.selected_section
true = selected.offices["eye"].polygon == reflected.offices["eye"].polygon

offer =
  Map.merge(request, %{
    "binding" => selected.source,
    "occasion" => selected.occasion,
    "includeSection" => true,
    "pupil" => approaching.name
  })

{:ok, %{guard: grant_guard, preview: preview}} = exchange.(issuer, "prepare", offer)
{:ok, %{invitation: invitation}} = exchange.(issuer, "hail", Map.put(offer, "guard", grant_guard))

{:ok, %{metadata: ^preview, visitor: %{chart: "B"}, order: ["light", "eye"]} = unsolicited} =
  exchange.(approaching, "metadata", %{"invitation" => invitation})

nil = unsolicited.review

{:error, _} =
  exchange.(approaching, "respond", %{
    "answer" => "receive-hailing",
    "invitation" => invitation,
    "guard" => unsolicited.guard
  })

nil = TheatreStanding.current_turn(cards.(approaching))

{:ok, %{receipts: []}} =
  Grounding.situation_pathway(approaching.token, holding, expected.(approaching), "read", %{})

p = approaching

for locality <- ~w(one two) do
  {:ok, read} = Grounding.rooming_fashion(p.token, holding, "read", nil)
  {:ok, _} = operate.(p, "save", %{"locality" => locality, "digest" => read["stringRevision"]})
end

{:ok, reply} = exchange.(p, "metadata", %{"invitation" => invitation})
true = reply.includesSection
%{review: %{standing: prepared_standing}, receipt: nil, hailingReceived: false} = reply
%{readiness: %{turn: 0}, furnished: %{turn: 1, hailing: "awaiting election"}} = prepared_standing
%{standing: "held", turn: nil, tail_pinning: nil} = prepared_standing.acquisition

{:error, _} =
  exchange.(p, "respond", %{
    "answer" => "receive-hailing",
    "invitation" => invitation,
    "guard" => unsolicited.guard
  })

b_ready = cards.(p)

if output = System.get_env("PSM_B_PREPARATION_EVIDENCE") do
  %{review: %{prepared_receiver: prepared}, receipt: nil, hailingReceived: false} = reply
  %{chart: "B", frame: frame, revision: revision, grant: grant} = prepared
  true = is_binary(grant) and is_binary(revision)
  {:ok, %{"frame" => receiving_frame}} = Grounding.rooming_fashion(p.token, holding, "read", nil)

  {:ok, %{"frame" => issuing_frame}} =
    Grounding.rooming_fashion(issuer.token, holding, "read", nil)

  ^frame = receiving_frame["identity"]
  true = frame != issuing_frame["identity"]
  true = prepared.here.point == receiving_frame["one"]["pointB"]
  true = prepared.receiver.origin == receiving_frame["two"]["pointB"]
  true = is_number(prepared.bearing.degrees)
  true = prepared.first_monitor.eye != prepared.first_monitor.light
  true = prepared.first_monitor.source != prepared.second_table.source
  true = length(prepared.first_monitor.seam) == 2 and length(prepared.second_table.path) >= 3
  true = prepared.second_table.source == receiving_frame["room"]["tableSource"]
  nil = TheatreStanding.current_turn(cards.(p))

  {:ok, %{review: %{prepared_receiver: ^prepared}}} =
    exchange.(p, "metadata", %{"invitation" => invitation})

  foreign = Fixture.profile()
  {:error, _} = exchange.(foreign, "metadata", %{"invitation" => invitation})

  alias PublicSituationMachineTurnZero.Architecture.ReceivedHailing

  # Bill's archived depths remain separate adverse controls.
  before_entry = [-0.161032916, -0.006743686, -0.338967084, -0.493256314]
  traces = Enum.map(before_entry, &%{hit: %{inside: true, parameter: &1}, interval: "beyond"})
  %{side: "before", distance: distance} = gap = ReceivedHailing.depth_gap(traces, [2, 10])
  true = abs(distance - 0.053949488) < 1.0e-9

  File.write!(
    output,
    Jason.encode!(%{
      receiver: Map.drop(prepared, [:frame, :source, :revision, :grant]),
      independent_frame: true,
      receiver_revision_bound: true,
      grant_bound: true,
      foreign_profile_refused: true,
      exact_preparation_reread: true,
      prior_turn: 0,
      elected_receipt: nil,
      reserved_before_authorship: true,
      no_receiver_refused: true,
      stale_receiver_guard_refused: true,
      before_entry_controls: before_entry,
      before_entry_gap: gap
    })
  )
end

{:ok, %{receipt: receipt}} =
  exchange.(p, "respond", %{
    "answer" => "receive-hailing",
    "invitation" => invitation,
    "guard" => reply.guard
  })

%{readiness: readiness, furnished: %{hailing: "received"}, acquisition: acquisition} =
  receipt.standing

^readiness = prepared_standing.readiness
^acquisition = prepared_standing.acquisition

%{common_forward_light: false, through_selected_span: false, mounted_width: nil} =
  receipt.finite_receiving

true =
  Enum.all?(
    receipt.correspondence.shared_boundary ++ receipt.correspondence.offered_endpoints,
    &(&1.forward_residual < 1.0e-9 and &1.reverse_residual < 1.0e-9)
  )

8 = length(receipt.correspondence.offered_endpoints)
true = Enum.any?(receipt.correspondence.offered_endpoints, &(&1.issuing != &1.receiving))

{:ok, %{receipt: ^receipt}} = exchange.(p, "metadata", %{"invitation" => invitation})

{:error, _} =
  exchange.(p, "respond", %{
    "answer" => "receive-hailing",
    "invitation" => invitation,
    "guard" => reply.guard
  })

{:ok, %{receipts: []}} = Grounding.situation_pathway(p.token, holding, expected.(p), "read", %{})

b_before = cards.(p)
^b_ready = b_before

# Optional inspection of this exact pair while the original grant is current.
verify_cr135 =
  if output = System.get_env("PSM_CR135_EVIDENCE") do
    a_before = cards.(issuer)
    Code.require_file("cr135_fixture.exs", __DIR__)

    current = fn ->
      with {:ok, %{receipt: ^receipt}} <-
             exchange.(p, "metadata", %{"invitation" => invitation}),
           true <- cards.(p) == b_before and cards.(issuer) == a_before do
        {receipt, a_before, b_before}
      else
        _ -> nil
      end
    end

    apply(CR135Fixture, :write!, [current, output])
    ^b_before = cards.(p)
    current
  end

{:ok, %{observations: [%{"reference" => ref}]}} =
  Grounding.harbor_observation(issuer.token, holding, expected.(issuer), nil, "A")

{:ok, %{reading: before}} =
  Grounding.harbor_observation(issuer.token, holding, expected.(issuer), ref, "A")

{:ok, _, file} =
  Grounding.ordinary_resources(issuer.token, holding, ["garden"], "garden-notes", 0)

{:ok, _} =
  Fixture.event(issuer.token, "ordinary_text", %{
    "turn" => "1",
    "text" => "A repeated A · same File II",
    "draft_source" => %{"path" => ["garden"], "descriptor" => file}
  })

{:ok, _} = AtRestRestep.regard(issuer.token, cards.(issuer), holding, 17)
{:ok, lock} = AtRestRestep.lock(issuer.token, cards.(issuer), holding)
sweep = %{"token" => lock.token, "face" => "A", "from" => [300, 0], "toward" => [300, 360]}
{:ok, _} = AtRestRestep.sweep(issuer.token, cards.(issuer), holding, lock, sweep)
second = cards.(issuer)

{:ok, %{reading: retained}} =
  Grounding.harbor_observation(issuer.token, holding, expected.(issuer), ref, "A")

true =
  Map.take(before, ~w(file term observedTurn occasion)) ==
    Map.take(retained, ~w(file term observedTurn occasion))

%{"observedTurn" => 1, "currentTurn" => 2} = retained
{:error, _} = Grounding.harbor_observation(p.token, holding, expected.(p), ref, "A")
{:error, _} = exchange.(p, "metadata", %{"invitation" => invitation})

{:ok, %{harbor: previous}} =
  exchange.(issuer, "own", %{"kind" => "filed", "reference" => ref, "chart" => "B"})

true =
  previous.turn == 1 and previous.extent == 24 and previous.inquiry.term == selected.inquiry.term

^b_before = cards.(p)
if verify_cr135, do: nil = verify_cr135.()
nil = TheatreStanding.current_turn(b_before)
^second = cards.(issuer)
%{current: %{extent: 27}, previous: %{extent: 24}} = course = AcquiredTail.read(second, "A")
true = course.same_path and not course.same_registration
true = course.pin == course.previous.tail and course.pin == course.purchase_from
true = course.pin != course.current.here and course.current.here == course.previous.here
true = course.current.length == course.previous.length
true = receipt.issuing_tail_in_b == CardRelationings.point(course.pin, "B")
true = receipt.receiving.turn == 0 and is_nil(receipt.receiving.acquired_tail)
nil = SameMaterialCourse.read(second, "A", one.token, 1)

# Reusing a frame is local to this occurrence. Neither the same geometry
# nor an earlier successful read admits stale phase, receipt or material.
%{binding: active, frame: frame} = SameMaterialSource.read(second)
path = ["traversaling_purchase", "turns", Access.at(-1)]

for side <- ~w(A B) do
  read = fn local -> SameMaterialCourse.read(local, side, active.token, 1) end
  %{binding: ^active, terminal: terminal} = packet = read.(second)

  expected_carrier =
    for face <- Enum.take(frame.native.paths, 2),
        do: Enum.map(face, &CardRelationings.point(&1, side))

  ^expected_carrier = terminal.carrier

  for {keys, value} <- [
        {~w(deformation fraction), 0.75},
        {~w(reciprocalSuccession material), "other"},
        {~w(reciprocalSuccession tailLink prior), "other"},
        {~w(reciprocalSuccession ribbonSection revision), "other"}
      ] do
    nil = read.(put_in(second, path ++ keys, value))
  end

  ^packet = read.(second)
end

nil = previous.selected
{:error, _} = exchange.(p, "metadata", %{"invitation" => invitation})
^second = cards.(issuer)
^b_before = cards.(p)

# Keep local authentication separate from the publishable measurements.
File.write!(
  System.fetch_env!("PSM_CR109_FIXTURE_FILE"),
  Jason.encode!(%{teacher: issuer.name, visitor: approaching.name, turn: 2})
)

File.write!(
  System.fetch_env!("PSM_EVIDENCE"),
  Jason.encode!(%{
    scope: "isolated synthetic acquisition",
    course: course,
    turnsBefore: [1, 0],
    turnsAfter: [2, 0],
    retainedObservation: retained["observedTurn"],
    formerGrantRefused: true,
    foreignFileRefused: true,
    oldTokenRefused: true,
    originalOccurrence: true,
    carrierRechecked: true,
    receiverUnchanged: true,
    noNewSelection: true
  })
)
