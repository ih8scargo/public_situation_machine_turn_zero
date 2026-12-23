alias PublicSituationMachineTurnZero.{Grounding, Repo}
alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

"psm_thirtieth_" <> _ = database = Repo.config()[:database]
^database = System.fetch_env!("PSM_COMPOSITION_FIXTURE_DB")
false = PublicSituationMachineTurnZero.Architecture.AtRestRestep.synthetic?()

profiles =
  for layout <- [:pointer, :touch], into: %{} do
    owner = Ecto.UUID.generate()
    name = "history-" <> String.slice(owner, 0, 10)
    {:ok, _} = Grounding.open_personal(owner, :ft)

    {:ok, _} =
      CoStewardingProfile.claim(owner, name, "synthetic-private-passphrase",
        preserve_standing: true
      )

    {layout, name}
  end

File.write!(System.fetch_env!("PSM_CR173_RESOUNDING_FIXTURE"), Jason.encode!(profiles))
