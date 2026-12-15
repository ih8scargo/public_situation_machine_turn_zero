# Run through Mix on a disposable migrated CR-058 dev database with the ordinary fixture gate.
import ExUnit.Assertions

alias PublicSituationMachineTurnZero.{Grounding, Repo}
alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

database = Repo.config()[:database]
assert String.starts_with?(database, "psm_thirtieth_cr060_")
assert System.get_env("PSM_COMPOSITION_FIXTURE_DB") == database
Logger.configure(level: :warning)
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")

mother = CR058HarborFixture.profile()
partner = CR058HarborFixture.profile()
regard = CR058HarborFixture.profile()
contributor = CR058HarborFixture.profile()
unappointed = CR058HarborFixture.profile()
holding = "personal"

read = fn profile ->
  assert {:ok, standing} = Grounding.read(profile.token)
  standing
end

guard = fn profile ->
  standing = read.(profile)
  [standing["scope"], standing["revision"], get_in(standing, ["cardMotor", "sequence"])]
end

room = fn profile ->
  assert {:ok, value} = Grounding.rooming_fashion(profile.token, holding, "read", nil)
  value
end

frames = Enum.map([mother, partner, regard, contributor, unappointed], &room.(&1)["frame"]["identity"])
assert length(Enum.uniq(frames)) == 5
[frame | _] = frames

source = "A private synthetic welcome for a future Human."
assert {:ok, _, descriptor} =
         Grounding.ordinary_resources(mother.token, holding, ["garden"], "garden-notes", 0)

assert {:ok, _} =
         CR058HarborFixture.event(mother.token, "ordinary_text", %{
           "turn" => "0", "text" => source,
           "draft_source" => %{"path" => ["garden"], "descriptor" => descriptor}
         })

for locality <- ["one", "two"] do
  current = room.(mother)

  assert {:ok, _} =
           Grounding.rooming_operation(mother.token, :ft, holding, nil, %{
             "action" => "save", "frame" => frame, "expected" => current["revision"],
             "locality" => locality, "digest" => current["stringRevision"]
           })
end

assert {:ok, original} = Grounding.continuing_undertaking(mother.token, holding, guard.(mother))
assert original.turn == 0
assert hd(original.steps).text == source
assert {:error, _} = Grounding.continuing_undertaking(unappointed.token, holding, guard.(unappointed))

appoint = fn custodian, delegate -> Grounding.appoint_rooming_agent(custodian.token, holding, frame, delegate.name) end
draft = fn delegate, grant, expected, text, scope, origin ->
  Grounding.rooming_agent_draft(delegate.token, mother.owner, scope, origin, %{
    "grant" => grant["receipt"], "expected" => expected, "text" => text
  })
end
save = fn actor, grant, revision, text -> draft.(actor, grant, revision, text, holding, frame) end

assert {:error, _} = appoint.(unappointed, partner)
assert {:ok, partner_grant} = appoint.(mother, partner)
assert {:ok, contributor_grant} = appoint.(mother, contributor)
assert partner_grant["draftOnly"] && contributor_grant["draftOnly"]
assert {:error, :unauthorized} = save.(regard, partner_grant, 0, "Refused Regard write")
assert {:error, :unauthorized} = save.(unappointed, partner_grant, 0, "Refused foreign write")
assert {:error, _} = draft.(partner, partner_grant, 0, "Wrong Holding", "work", frame)
assert {:error, _} = draft.(partner, partner_grant, 0, "Wrong ROOMING", holding, Enum.at(frames, 1))
assert {:error, _} = Grounding.rooming_operation(partner.token, :ft, holding, nil, %{
  "action" => "save", "frame" => frame, "expected" => 0, "locality" => "two", "digest" => "unbound"
})
assert {:ok, first} = save.(partner, partner_grant, 0, "Proposed welcome draft.")
assert {:ok, ^first} = save.(partner, partner_grant, 0, "Proposed welcome draft.")
assert {:error, :stale_agent_draft} = save.(partner, partner_grant, 0, "Lost version.")
assert {:ok, %{"revision" => 1}} = save.(contributor, contributor_grant, 0, "A separate contribution.")

# Exercise two requests for the same author's revision on separate connection checkouts.
parent = self()
racing = for text <- ["One proposed revision.", "Another proposed revision."] do
  Task.async(fn ->
    send(parent, {:ready, self()})
    receive do
      :submit -> save.(partner, partner_grant, 1, text)
    after
      5000 -> exit(:missing_start)
    end
  end)
end
for task <- racing do
  pid = task.pid
  assert_receive {:ready, ^pid}, 5000
end
Enum.each(racing, &send(&1.pid, :submit))
results = Task.await_many(racing, 10_000)
assert Enum.count(results, &match?({:ok, %{"revision" => 2}}, &1)) == 1
assert Enum.count(results, &(&1 == {:error, :stale_agent_draft})) == 1

CoStewardingProfile.relinquish(mother.token)
assert {:ok, %{"revision" => 3}} = save.(partner, partner_grant, 2, "Custodian signed out.")
CoStewardingProfile.relinquish(partner.token)
assert {:error, :unauthorized} = save.(partner, partner_grant, 3, "Delegate signed out.")
renew = fn user ->
  assert {:ok, token} = CoStewardingProfile.authenticate(user.name, "synthetic-private-passphrase", preserve_standing: true)
  %{user | token: token}
end
mother = renew.(mother)
partner = renew.(partner)
assert {:ok, %{"revision" => 4}} = save.(partner, partner_grant, 3, "Newly authenticated delegate.")
assert {:ok, replacement} = appoint.(mother, partner)
assert {:error, :unauthorized} = save.(partner, partner_grant, 4, "Superseded receipt.")
assert {:ok, %{"revision" => 5}} = save.(partner, replacement, 4, "Current receipt.")

pathway = fn actor, action, args -> Grounding.situation_pathway(actor.token, holding, guard.(actor), action, args) end
assert {:ok, %{receipts: []}} = pathway.(regard, "read", %{})
assert {:error, :unauthorized_pathway} = pathway.(partner, "offer", %{"pupil" => regard.name})
assert {:ok, %{invitation: invitation}} = pathway.(mother, "offer", %{"pupil" => regard.name})
assert {:ok, %{receipts: []}} = pathway.(regard, "read", %{})
assert {:error, :unauthorized_pathway} = pathway.(unappointed, "receive", %{"invitation" => invitation})
assert {:ok, %{revoked: true}} = pathway.(mother, "revoke", %{"invitation" => invitation})
assert {:error, :unauthorized_pathway} = pathway.(regard, "receive", %{"invitation" => invitation})
assert {:ok, %{invitation: next_invitation}} = pathway.(mother, "offer", %{"pupil" => regard.name})
recipient_before = read.(regard)["cardMotor"]
assert {:ok, %{received: receipt}} = pathway.(regard, "receive", %{"invitation" => next_invitation})
assert receipt["text"] == source
assert receipt["file"]["revision"] == descriptor["revision"]
assert receipt["from"] == frame && receipt["toward"] == Enum.at(frames, 2)
assert {:error, :unauthorized_pathway} = pathway.(regard, "receive", %{"invitation" => next_invitation})
assert {:error, :unauthorized_pathway} = pathway.(regard, "offer", %{"pupil" => unappointed.name})
assert read.(regard)["cardMotor"] == recipient_before
assert {:ok, final} = Grounding.continuing_undertaking(mother.token, holding, guard.(mother))
assert Map.drop(original, [:standing]) == Map.drop(final, [:standing])

output = %{
  separate_adult_frames: 5,
  authoring: %{bounded_drafts: true, separate_contribution: true, same_revision_conflict: ["one accepted", "one stale"], delegate_signout_and_renewal: true, replacement: true, wrong_room_and_excess_scope_refused: true},
  pathway: %{passive_read_no_acceptance: true, named_receipt: true, exact_source: true, wrong_recipient_refused: true, revoked_refused: true, replay_refused: true, onward_furnishing_refused: true, recipient_material_unchanged: true},
  original_course_unchanged: true, mother_turn: final.turn
}
IO.puts(Jason.encode!(output))
