# Source/authority witness only. No external Hailing or material advancement.
alias PublicSituationMachineTurnZero.{Grounding, Repo}
alias PublicSituationMachineTurnZero.Architecture.{CardMotor, NinthDependencies, TheatreStanding}
alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

"psm_bill_cr110_test" = database = Repo.config()[:database]
nil = System.get_env("PSM_CR058_FIXTURE_FILE")
Application.put_env(:public_situation_machine_turn_zero, :dev_routes, true)
System.put_env("PSM_COMPOSITION_FIXTURE_DB", database)
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
alias CR058HarborFixture, as: Fixture

project = Fixture.profile()
organizer = Fixture.profile()
recipient = Fixture.profile()
unrelated = Fixture.profile()
4 = length(Enum.uniq(Enum.map([project, organizer, recipient, unrelated], & &1.owner)))
holding = "personal"

expected = fn token ->
  {:ok, state} = Grounding.read(token)
  [state["scope"], state["revision"], state["cardMotor"]["sequence"]]
end

course = fn token ->
  Grounding.continuing_undertaking(token, holding, expected.(token))
end

draft = fn token, text ->
  {:ok, _, descriptor} =
    Grounding.ordinary_resources(token, holding, ["garden"], "garden-notes", 0)

  {:ok, _} =
    Fixture.event(token, "ordinary_text", %{
      "draft_source" => %{"path" => ["garden"], "descriptor" => descriptor},
      "text" => text,
      "turn" => "0"
    })

  for locality <- ~w(one two) do
    {:ok, read} = Grounding.rooming_fashion(token, holding, "read", nil)

    {:ok, _} =
      Grounding.rooming_operation(token, :ft, holding, nil, %{
        "action" => "save",
        "expected" => read["revision"],
        "frame" => read["frame"]["identity"],
        "locality" => locality,
        "digest" => read["stringRevision"]
      })
  end
end

{:error, _} = course.(project.token)
project_text = "Bench repair. Finished: measured the legs. Next: check the brace."
draft.(project.token, project_text)
{:ok, %{turn: 0, steps: [saved, file, folder, root]} = opened} = course.(project.token)
^project_text = saved.text
"garden-notes" = file.id
"garden" = folder.id
"personal" = root.id
{:error, _} = course.(unrelated.token)
{:error, _} = Grounding.continuing_undertaking(project.token, "work", expected.(project.token))
{:error, _} = Grounding.continuing_undertaking(project.token, holding, ["personal", -1, -1])

_ = CoStewardingProfile.relinquish(project.token)
{:error, :unauthorized} = Grounding.read(project.token)

{:ok, recovered} =
  CoStewardingProfile.authenticate(project.name, "synthetic-private-passphrase",
    preserve_standing: true
  )

{:ok, reopened} = course.(recovered)
true = Map.drop(opened, [:standing]) == Map.drop(reopened, [:standing])
draft.(recovered, "Bench repair. Brace checked. Next: review the finish.")
{:ok, %{turn: 0, steps: [replacement | _]}} = course.(recovered)
true = replacement.revision != saved.revision

# The inherited Card Apron is a local PRETEND comparison with both faces.
{:ok, card} = CardMotor.command(CardMotor.initial(), :ft, "card", %{"ordinal" => 9})
{:ok, apron} = CardMotor.command(card, :ft, "apron", %{})
true = apron["apron"]
{:ok, returned} = CardMotor.command(apron, :ft, "apron", %{})
false = returned["apron"]
a = CardMotor.view(apron, "A")
b = CardMotor.view(apron, "B")
true = a.counterpart == b.card and b.counterpart == a.card
nil = TheatreStanding.current_turn(returned)
%{state: :optional} = NinthDependencies.read("sound")
%{state: :missing} = NinthDependencies.read("missing")

event_text = "Saturday 3 pm. Bring chairs. Private draft: check the key."
chosen = "Saturday 3 pm"
draft.(organizer.token, event_text)

exchange = fn token, action, data ->
  Grounding.harbor_exchange(
    token,
    holding,
    expected.(token),
    action,
    Map.put_new(data, "purpose", "harbor-regard")
  )
end

request = %{"kind" => "saved", "chart" => "A"}
{:ok, %{harbor: empty}} = exchange.(organizer.token, "own", request)
nil = empty.occasion
nil = empty.selected

selection =
  Map.merge(request, %{
    "binding" => empty.source,
    "occasion" => nil,
    "bearing" => "provision",
    "start" => 1,
    "count" => String.length(chosen)
  })

{:ok, %{proposed: %{particular: ^chosen}, guard: guard}} =
  exchange.(organizer.token, "inquire", selection)

{:ok, %{harbor: selected}} =
  exchange.(organizer.token, "fashion", Map.put(selection, "guard", guard))

^chosen = selected.selected.particular
nil = selected.offices
"confirmed" = selected.inquiry.looking
"separate Cartridge required" = selected.inquiry.particular.material_receipt

destination =
  Map.merge(request, %{
    "pupil" => recipient.name,
    "binding" => selected.source,
    "occasion" => selected.occasion
  })

{:ok, %{guard: :unavailable, preview: %{particular: ^chosen}}} =
  exchange.(organizer.token, "prepare", %{
    destination
    | "pupil" => "unavailable-synthetic-destination"
  })

issue = fn ->
  {:ok, %{guard: exact, preview: %{particular: ^chosen}}} =
    exchange.(organizer.token, "prepare", destination)

  {:ok, %{invitation: token}} =
    exchange.(organizer.token, "hail", Map.put(destination, "guard", exact))

  token
end

respond = fn invitation, answer ->
  {:ok, %{metadata: %{particular: ^chosen} = data, visitor: %{chart: "B"}, guard: current}} =
    exchange.(recipient.token, "metadata", %{"invitation" => invitation})

  true = data.extent == [1, String.length(chosen)]
  false = Map.has_key?(data, :text)

  {:ok, %{response: ^answer}} =
    exchange.(recipient.token, "respond", %{
      "invitation" => invitation,
      "guard" => current,
      "answer" => answer
    })

  {:ok, %{outcome: ^answer}} =
    exchange.(organizer.token, "outcome", %{"invitation" => invitation})
end

first = issue.()
{:ok, %{outcome: "unreturned"}} = exchange.(organizer.token, "outcome", %{"invitation" => first})
{:error, _} = exchange.(unrelated.token, "metadata", %{"invitation" => first})
respond.(first, "declined")
second = issue.()
respond.(second, "returned")

{:error, _} =
  Grounding.situation_pathway(recipient.token, holding, expected.(recipient.token), "receive", %{
    "invitation" => second
  })

{:ok, %{receipts: []}} =
  Grounding.situation_pathway(recipient.token, holding, expected.(recipient.token), "read", %{})

{:ok, %{harbor: final}} = exchange.(organizer.token, "own", request)
true = final.source == selected.source and final.occasion == selected.occasion
%{"returned" => 1} = final.inquiry.particular.recorded_outcomes
nil = TheatreStanding.current_turn(Grounding.diorama_standing(recipient.token).cards)
nil = TheatreStanding.current_turn(Grounding.diorama_standing(organizer.token).cards)
{:ok, %{turn: 0, steps: [^replacement | _]}} = course.(recovered)

IO.puts(
  Jason.encode!(%{
    private_project: %{
      turn: 0,
      steps: Enum.map(opened.steps, & &1.operation),
      exact_source_after_reentry: true,
      explicit_new_revision: true
    },
    ninth: %{
      face_a: a.card["ordinal"],
      face_b: b.card["ordinal"],
      reciprocal_faces: true,
      apron_return: true
    },
    shared_event: %{
      extent: [1, String.length(chosen)],
      metadata_only: true,
      outcomes: ["unreturned", "declined", "returned"],
      holdings_preserved: true,
      material_receipts: 0,
      turn: 0
    },
    missing: [
      "CR-109 explicit Hailing receipt",
      "registered cross-Ship purchase",
      "content-derived task or event semantics"
    ]
  })
)
