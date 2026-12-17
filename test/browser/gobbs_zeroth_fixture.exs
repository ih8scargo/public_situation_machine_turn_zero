# CR-143 enforces the isolated synthetic launch before creating these profiles.
{_, fixture} = Code.eval_file("test/browser/cr143_fixture.exs")

alias PublicSituationMachineTurnZero.Grounding
alias PublicSituationMachineTurnZero.Architecture.TheatreStanding

pair = Keyword.fetch!(fixture, :pair)
profile = Keyword.fetch!(fixture, :profile)
holding = pair[:holding]

edit = fn operation, data ->
  cards = pair[:cards].(profile)

  Grounding.card_event(
    profile.token,
    :ft,
    operation,
    Map.merge(data, %{"expected_sequence" => cards["sequence"], "expected_holding" => holding}),
    cards
  )
end

%{"index" => 1} = previous = TheatreStanding.current_turn(pair[:cards].(profile))
{:ok, _} = edit.("appoint_needle_from", %{"preceding" => 1})

{:ok, _, file} =
  Grounding.ordinary_resources(profile.token, holding, ["garden"], "garden-notes", 1)

{:ok, _} =
  edit.("ordinary_text", %{
    "turn" => "1",
    "text" => "Synthetic ordinary same-Needle continuation",
    "draft_source" => %{"path" => ["garden"], "descriptor" => file}
  })

^previous = TheatreStanding.current_turn(pair[:cards].(profile))
