# Use the independently acquired CR-094 fixture and a third, unrelated
# synthetic profile. This recipient starts without any material receipt.
"psm_thirtieth_restep_" <> _ = db = System.fetch_env!("PSM_DEV_DATABASE")
System.put_env("PSM_COMPOSITION_FIXTURE_DB", db)
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
alias PublicSituationMachineTurnZero.Grounding
alias CR058HarborFixture, as: Fixture
f = System.fetch_env!("PSM_CR094_FIXTURE_FILE") |> File.read!() |> Jason.decode!()
visitor = Fixture.profile()

{:ok, _, file} =
  Grounding.ordinary_resources(visitor.token, "personal", ["garden"], "garden-notes", 0)

{:ok, _} =
  Fixture.event(visitor.token, "ordinary_text", %{
    "turn" => "0",
    "text" => "Other particular",
    "draft_source" => %{"path" => ["garden"], "descriptor" => file}
  })

for k <- ~w(one two) do
  {:ok, read} = Grounding.rooming_fashion(visitor.token, "personal", "read", nil)

  {:ok, _} =
    Grounding.rooming_operation(visitor.token, :ft, "personal", nil, %{
      "action" => "save",
      "frame" => read["frame"]["identity"],
      "expected" => read["revision"],
      "locality" => k,
      "digest" => read["stringRevision"]
    })
end

alias PublicSituationMachineTurnZero.Architecture.FurnishingSurface
p = Fixture.profile()
token = p.token
{:ok, _, file} = Grounding.ordinary_resources(token, "personal", ["garden"], "garden-notes", 0)

{:ok, _} =
  Fixture.event(token, "ordinary_text", %{
    "turn" => "0",
    "text" => "Filed particular",
    "draft_source" => %{"path" => ["garden"], "descriptor" => file}
  })

{:ok, c} = Fixture.event(token, "ordinary_square", %{"index" => 3})
proposal = FurnishingSurface.ordinary_proposal(c)

{:ok, c} =
  Fixture.event(token, "surface_open", %{"token" => FurnishingSurface.token(c, proposal)})

{:ok, _} = Fixture.appoint(token, c)

# A draft-only author does not acquire authority over the filed particular.
author = Fixture.profile()
{:ok, room} = Grounding.rooming_fashion(token, "personal", "read", nil)
frame = room["frame"]["identity"]
{:ok, g} = Grounding.appoint_rooming_agent(token, "personal", frame, author.name)
draft = %{"grant" => g["receipt"], "expected" => 0, "text" => "Independent proposal"}

{:ok, authored} =
  Grounding.rooming_agent_draft(author.token, g["custodian"], "personal", frame, draft)

true = authored["author"] == g["author"] and authored["author"] != g["custodian"]

{:error, _} =
  Grounding.rooming_agent_draft(visitor.token, g["custodian"], "personal", frame, draft)

{:error, _} =
  Grounding.rooming_agent_draft(
    author.token,
    g["custodian"],
    "personal",
    frame,
    Map.put(draft, "text", "Changed")
  )

File.write!(
  System.fetch_env!("PSM_CR101_FIXTURE_FILE"),
  Jason.encode!(Map.merge(f, %{"visitor" => visitor.name, "filed" => p.name}))
)
