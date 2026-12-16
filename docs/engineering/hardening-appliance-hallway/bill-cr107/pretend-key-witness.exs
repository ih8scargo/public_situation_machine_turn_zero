# This witness uses a disposable database, fixture-only profiles and no network send.
alias PublicSituationMachineTurnZero.{Grounding, Repo}
alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile
alias PublicSituationMachineTurnZero.Architecture.CardRelationings

"psm_bill_cr107_test" = Repo.config()[:database]
false = System.get_env("PSM_CR058_FIXTURE_FILE") != nil
Application.put_env(:public_situation_machine_turn_zero, :dev_routes, true)
System.put_env("PSM_COMPOSITION_FIXTURE_DB", "psm_bill_cr107_test")
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")

issuer = CR058HarborFixture.profile()
recipient = CR058HarborFixture.profile()
unrelated = CR058HarborFixture.profile()
true = length(Enum.uniq([issuer.owner, recipient.owner, unrelated.owner])) == 3
issuer_token = issuer.token
recipient_token = recipient.token
text = "Repair the wooden table"

{:ok, _, file} =
  Grounding.ordinary_resources(issuer_token, "personal", ["garden"], "garden-notes", 0)

{:ok, _} =
  CR058HarborFixture.event(issuer_token, "ordinary_text", %{
    "turn" => "0",
    "text" => text,
    "draft_source" => %{"path" => ["garden"], "descriptor" => file}
  })

for office <- ~w(one two) do
  {:ok, read} = Grounding.rooming_fashion(issuer_token, "personal", "read", nil)

  {:ok, _} =
    Grounding.rooming_operation(issuer_token, :ft, "personal", nil, %{
      "action" => "save",
      "frame" => read["frame"]["identity"],
      "expected" => read["revision"],
      "locality" => office,
      "digest" => read["stringRevision"]
    })
end

expected = fn token ->
  {:ok, state} = Grounding.read(token)
  [state["scope"], state["revision"], get_in(state, ["cardMotor", "sequence"])]
end

exchange = fn token, action, input ->
  Grounding.harbor_exchange(
    token,
    "personal",
    expected.(token),
    action,
    Map.put_new(input, "purpose", "harbor-regard")
  )
end

request = %{"kind" => "saved", "chart" => "A"}
{:ok, %{harbor: a}} = exchange.(issuer_token, "own", request)
{:ok, %{harbor: b}} = exchange.(issuer_token, "own", %{request | "chart" => "B"})
true = CardRelationings.point(a.from, "B") == b.from
true = CardRelationings.point(a.toward, "B") == b.toward
nil = a.occasion
nil = a.selected

choose = fn previous, start, count ->
  exact =
    Map.merge(request, %{
      "binding" => previous.source,
      "occasion" => previous.occasion,
      "start" => start,
      "count" => count,
      "bearing" => "provision"
    })

  {:ok, %{guard: guard}} = exchange.(issuer_token, "inquire", exact)
  {:ok, %{harbor: selected}} = exchange.(issuer_token, "fashion", Map.put(exact, "guard", guard))
  selected
end

issue = fn selected ->
  binding =
    Map.merge(request, %{
      "binding" => selected.source,
      "occasion" => selected.occasion,
      "pupil" => recipient.name
    })

  {:ok, %{guard: guard, preview: preview, lifetime: 3600}} =
    exchange.(issuer_token, "prepare", binding)

  {:ok, %{invitation: grant}} = exchange.(issuer_token, "hail", Map.put(binding, "guard", guard))
  {grant, preview, binding}
end

selected = choose.(a, 1, 6)
{first, preview, binding} = issue.(selected)
"Repair" = preview.particular
true = not Enum.any?(~w(text folder rooming history invitation)a, &Map.has_key?(preview, &1))

{:ok, %{metadata: ^preview, visitor: %{chart: "B"}, guard: _}} =
  exchange.(recipient_token, "metadata", %{"invitation" => first})

{:error, _} = exchange.(unrelated.token, "metadata", %{"invitation" => first})
{:error, _} = exchange.(issuer_token, "metadata", %{"invitation" => first})

{:error, _} =
  exchange.(recipient_token, "metadata", %{
    "invitation" => first,
    "purpose" => "situation-pathway"
  })

{:error, _} = exchange.(issuer_token, "prepare", %{binding | "binding" => "changed source"})

{:error, _} =
  Grounding.harbor_exchange(
    issuer_token,
    "personal",
    ["personal", -1, -1],
    "prepare",
    Map.put(binding, "purpose", "harbor-regard")
  )

{:error, _} =
  Grounding.situation_pathway(
    recipient_token,
    "personal",
    expected.(recipient_token),
    "receive",
    %{"invitation" => first}
  )

{:ok, %{receipts: []}} =
  Grounding.situation_pathway(
    recipient_token,
    "personal",
    expected.(recipient_token),
    "read",
    %{}
  )

# Explicit reauthentication of the same synthetic owner models a new entrance.
{:ok, renewed} =
  CoStewardingProfile.authenticate(recipient.name, "synthetic-private-passphrase",
    preserve_standing: true
  )

{:error, :unauthorized} = Grounding.read(recipient_token)

{:ok, %{metadata: ^preview, guard: response_guard}} =
  exchange.(renewed, "metadata", %{"invitation" => first})

response = %{"invitation" => first, "guard" => response_guard, "answer" => "returned"}
{:ok, %{response: "returned"}} = exchange.(renewed, "respond", response)
{:error, _} = exchange.(renewed, "respond", response)

{:ok, %{receipts: []}} =
  Grounding.situation_pathway(renewed, "personal", expected.(renewed), "read", %{})

{:ok, %{harbor: unchanged}} = exchange.(issuer_token, "own", request)
true = unchanged.source == selected.source and unchanged.occasion == selected.occasion

{second, _, _} = issue.(unchanged)
{:ok, %{withdrawn: true}} = exchange.(issuer_token, "withdraw", %{"invitation" => second})
{:error, _} = exchange.(renewed, "metadata", %{"invitation" => second})
{third, _, _} = issue.(unchanged)
replacement = choose.(unchanged, 8, 3)
{:error, _} = exchange.(renewed, "metadata", %{"invitation" => third})
{fourth, _, _} = issue.(replacement)
{fifth, final_preview, _} = issue.(replacement)
{:error, _} = exchange.(renewed, "metadata", %{"invitation" => fourth})
{:ok, %{metadata: ^final_preview}} = exchange.(renewed, "metadata", %{"invitation" => fifth})
{:error, _} = CoStewardingProfile.authenticate(recipient.name, "wrong synthetic authenticator")

# Sender login renewal is distinct from cancelling an already-elected grant.
{:ok, issuer_renewed} =
  CoStewardingProfile.authenticate(issuer.name, "synthetic-private-passphrase",
    preserve_standing: true
  )

{:error, :unauthorized} = Grounding.read(issuer_token)
{:ok, %{harbor: own_again}} = exchange.(issuer_renewed, "own", request)
true = own_again.source == replacement.source and own_again.occasion == replacement.occasion
{:ok, %{metadata: ^final_preview}} = exchange.(renewed, "metadata", %{"invitation" => fifth})

# Relinquish the HERE session without using the new receiver as a recovery authority.
_ = CoStewardingProfile.relinquish(issuer_renewed)
{:error, :unauthorized} = Grounding.read(issuer_renewed)
{:error, _} = CoStewardingProfile.authenticate(issuer.name, "wrong synthetic authenticator")

# Clock boundary test with an independent synthetic key and unrelated purpose.
# This token is never accepted or offered to a native Harbor.
clock_key = Base.url_encode64(:crypto.strong_rand_bytes(32), padding: false)
clock_context = "CR-107 isolated expiry control"
now = System.system_time(:second)
fresh = Phoenix.Token.encrypt(clock_key, clock_context, :synthetic, signed_at: now)
past = Phoenix.Token.encrypt(clock_key, clock_context, :synthetic, signed_at: now - 3601)
{:ok, :synthetic} = Phoenix.Token.decrypt(clock_key, clock_context, fresh, max_age: 3600)
{:error, :expired} = Phoenix.Token.decrypt(clock_key, clock_context, past, max_age: 3600)

IO.puts(
  Jason.encode!(%{
    confirmed: true,
    exact_native_private_grant: true,
    independently_authenticated_recipient: true,
    refused: [
      "wrong recipient",
      "issuer as visitor",
      "wrong purpose",
      "wrong source reference",
      "stale Standing",
      "material Receive using metadata invitation",
      "old entrance",
      "response replay",
      "withdrawn",
      "source selection replaced",
      "offer superseded",
      "wrong authenticator"
    ],
    scoped_metadata_after_new_entrance: true,
    own_selection_after_sender_reentry: true,
    relinquished_here_entrance_refused: true,
    material_receipt_count: 0,
    independent_expiry_control: "expired after one-hour bound",
    signed: %{a: [a.from, a.toward], b: [b.from, b.toward]},
    extent: preview.extent
  })
)
