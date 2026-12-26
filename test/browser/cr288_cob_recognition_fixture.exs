alias PublicSituationMachineTurnZero.{Grounding, Repo}

true = Repo.config()[:database] in ~w(psm_thirtieth_restep_cr288 psm_thirtieth_restep_cr289)
Code.require_file("cr285_original_point_fixture.exs", __DIR__)

owner = Ecto.UUID.generate()
name = "cr288-own-" <> String.slice(owner, 0, 8)
{:ok, _} = Grounding.open_personal(owner, :ft)

{:ok, _} =
  Grounding.CoStewardingProfile.claim(owner, name, "synthetic-private-passphrase",
    preserve_standing: true
  )

File.write!(System.fetch_env!("PSM_CR288_OWN_FILE"), Jason.encode!(name))
