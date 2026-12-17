"psm_thirtieth_restep_" <> _ = System.fetch_env!("PSM_DEV_DATABASE")
System.put_env("PSM_COMPOSITION_FIXTURE_DB", System.fetch_env!("PSM_DEV_DATABASE"))
Code.require_file("appliance_observationing_harbor_fixture.exs", __DIR__)

alias CR058HarborFixture, as: Fixture
alias PublicSituationMachineTurnZero.Architecture.{AtRestRegarding, InauguralComingAboard}
alias PublicSituationMachineTurnZero.Grounding

file_draft = fn token, path, id, text ->
  {:ok, _, file} = Grounding.ordinary_resources(token, "personal", path, id, 0)

  {:ok, _} =
    Fixture.event(token, "ordinary_text", %{
      "turn" => "0",
      "text" => text,
      "draft_source" => %{"path" => path, "descriptor" => file}
    })
end

prepare = fn path, id, text ->
  %{token: token} = profile = Fixture.profile()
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

  file_draft.(token, path, id, text)

  for locality <- ~w(one two) do
    {:ok, room} = Grounding.rooming_fashion(token, "personal", "read", nil)

    {:ok, _} =
      Grounding.rooming_operation(token, :ft, "personal", nil, %{
        "action" => "save",
        "locality" => locality,
        "frame" => room["frame"]["identity"],
        "expected" => room["revision"],
        "digest" => room["stringRevision"]
      })
  end

  profile
end

first = prepare.(["garden"], "garden-notes", "My signed HERE and TWO")
second = prepare.(["garden", "plans"], "garden-log", "My independent signed HERE and TWO")
stale = prepare.(["garden"], "garden-notes", "My preceding saved draft")
file_draft.(stale.token, ["garden", "plans"], "garden-log", "My current replacement draft")

{:ok, standing} = Grounding.read(second.token)
expected = [standing["scope"], standing["revision"], standing["cardMotor"]["sequence"]]
%{receiver: receiver} = Grounding.here_engaging(second.token, "personal", expected, "A")
nil = Grounding.here_engaging(second.token, "foreign-holding", expected, "A")
nil = Grounding.here_engaging(second.token, "personal", expected, "C")

plane = %{"center" => receiver.origin, "basis" => receiver.basis, "corners" => receiver.corners}
[a, b, c, d] = plane["corners"]
%{inverse: _} = AtRestRegarding.receiver(%{plane: plane}, "B")
nil = AtRestRegarding.receiver(%{plane: %{plane | "corners" => [a, d, c, b]}}, "B")

File.write!(
  System.fetch_env!("PSM_HERE_FIXTURE"),
  Jason.encode!(%{first: first.name, second: second.name, stale: stale.name})
)
