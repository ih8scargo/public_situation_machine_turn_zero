{_, profiles} = Code.eval_file("gobbs_here_engaging_fixture.exs", __DIR__)

alias CR058HarborFixture, as: Fixture
alias PublicSituationMachineTurnZero.Architecture.FurnishingSurface
alias PublicSituationMachineTurnZero.Grounding

for role <- [:first, :second] do
  %{token: token} = Keyword.fetch!(profiles, role)
  %{cards: cards} = Grounding.diorama_standing(token)
  revision = FurnishingSurface.ordinary_proposal(cards)["draftDigest"]

  {:ok, _} =
    Fixture.event(token, "ordinary_station", %{
      "count" => 2,
      "predicate" => "seated",
      "branch" => "single",
      "effect" => "return",
      "revision" => revision
    })
end
