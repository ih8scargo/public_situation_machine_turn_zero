{_, profiles} = Code.eval_file("gobbs_here_engaging_fixture.exs", __DIR__)

alias CR058HarborFixture, as: Fixture
alias PublicSituationMachineTurnZero.Architecture.{AtRestRestep, FurnishingSurface}
alias PublicSituationMachineTurnZero.Grounding

"1" = System.fetch_env!("PSM_TEST_SYNTHETIC_RESTEP")
true = AtRestRestep.synthetic?()
issuer = profiles[:first]
visitor = profiles[:second]
foreign = profiles[:stale]
holding = "personal"
cards = fn profile -> Grounding.diorama_standing(profile.token).cards end

expected = fn profile ->
  {:ok, state} = Grounding.read(profile.token)
  [state["scope"], state["revision"], state["cardMotor"]["sequence"]]
end

rooming = fn profile, action, fields ->
  {:ok, room} = Grounding.rooming_fashion(profile.token, holding, "read", nil)

  Grounding.rooming_operation(
    profile.token,
    :ft,
    holding,
    nil,
    Map.merge(
      %{"action" => action, "frame" => room["frame"]["identity"], "expected" => room["revision"]},
      fields
    )
  )
end

exchange = fn profile, action, fields ->
  Grounding.harbor_exchange(
    profile.token,
    holding,
    expected.(profile),
    action,
    Map.put(fields, "purpose", "harbor-regard")
  )
end

revision = FurnishingSurface.ordinary_proposal(cards.(issuer))["draftDigest"]

{:ok, _} =
  Fixture.event(issuer.token, "ordinary_station", %{
    "revision" => revision,
    "count" => 2,
    "predicate" => "seated",
    "branch" => "single",
    "effect" => "return"
  })

{:ok, _} = AtRestRestep.regard(issuer.token, cards.(issuer), holding, 9)
{:ok, saved} = Grounding.rooming_fashion(issuer.token, holding, "read", nil)

{:ok, staged} =
  rooming.(issuer, "pending", %{"locality" => "two", "draft" => saved["record"]["two"]["id"]})

pending = staged["record"]["pending"]

{:ok, _} =
  rooming.(issuer, "elect", %{
    "pending" => pending["id"],
    "receiver" => pending["preparedReceiver"]
  })

{:ok, lock} = AtRestRestep.lock(issuer.token, cards.(issuer), holding)

{:ok, _} =
  AtRestRestep.sweep(issuer.token, cards.(issuer), holding, lock, %{
    "token" => lock.token,
    "face" => "A",
    "from" => [300, 0],
    "toward" => [300, 54]
  })

{:ok, _} = Fixture.appoint(issuer.token, cards.(issuer))
source = %{"kind" => "acquired", "chart" => "A"}
{:ok, %{harbor: own}} = exchange.(issuer, "own", source)

selection =
  Map.merge(source, %{
    "binding" => own.source,
    "occasion" => nil,
    "bearing" => "provision",
    "start" => 4,
    "count" => 6
  })

{:ok, %{guard: guard}} = exchange.(issuer, "inquire", selection)
{:ok, %{harbor: selected}} = exchange.(issuer, "fashion", Map.put(selection, "guard", guard))

offer =
  Map.merge(source, %{
    "binding" => selected.source,
    "occasion" => selected.occasion,
    "includeSection" => true,
    "pupil" => visitor.name
  })

{:ok, %{guard: guard}} = exchange.(issuer, "prepare", offer)
{:ok, %{invitation: invitation}} = exchange.(issuer, "hail", Map.put(offer, "guard", guard))
{:error, _} = exchange.(foreign, "metadata", %{"invitation" => invitation})

{:ok, %{review: %{elected_facing: nil}, receipt: nil}} =
  exchange.(visitor, "metadata", %{"invitation" => invitation})

File.write!(
  System.fetch_env!("PSM_SEATED_FIXTURE"),
  Jason.encode!(%{
    visitor: visitor.name,
    invitation: invitation,
    selected: selected.selected.particular
  })
)
