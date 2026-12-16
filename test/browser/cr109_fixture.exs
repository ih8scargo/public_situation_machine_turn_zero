# Use an independently acquired CR-094 sender and a fresh, unadvanced recipient.
path = System.fetch_env!("PSM_CR109_FIXTURE_FILE")

%{"teacher" => teacher} =
  File.read!(System.fetch_env!("PSM_CR094_FIXTURE_FILE")) |> Jason.decode!()

"psm_thirtieth_restep_" <> _ = System.fetch_env!("PSM_DEV_DATABASE")
System.put_env("PSM_COMPOSITION_FIXTURE_DB", System.fetch_env!("PSM_DEV_DATABASE"))
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
alias CR058HarborFixture, as: Fixture
alias PublicSituationMachineTurnZero.Grounding
alias PublicSituationMachineTurnZero.Architecture.InauguralComingAboard
visitor = Fixture.profile()
token = visitor.token
text = "My independent signed TWO"
%{cards: cards} = Grounding.diorama_standing(token)
binding = InauguralComingAboard.successor_candidate(cards)

{:ok, prospect} =
  InauguralComingAboard.successor_prospect(
    cards,
    Map.merge(binding, %{"address" => [0, 0], "placement" => "from-within"})
  )

{:ok, _} =
  Fixture.event(token, "inaugural_successor", %{
    "lock" => prospect,
    "face" => "A",
    "expected_sequence" => cards["sequence"],
    "expected_holding" => "personal"
  })

{:ok, _, file} = Grounding.ordinary_resources(token, "personal", ["garden"], "garden-notes", 0)

{:ok, _} =
  Fixture.event(token, "ordinary_text", %{
    "turn" => "0",
    "text" => text,
    "draft_source" => %{"path" => ["garden"], "descriptor" => file}
  })

for locality <- ~w(one two) do
  {:ok, read} = Grounding.rooming_fashion(token, "personal", "read", nil)

  {:ok, _} =
    Grounding.rooming_operation(token, :ft, "personal", nil, %{
      "action" => "save",
      "locality" => locality,
      "frame" => read["frame"]["identity"],
      "expected" => read["revision"],
      "digest" => read["stringRevision"]
    })
end

File.write!(path, Jason.encode!(%{teacher: teacher, visitor: visitor.name}))
