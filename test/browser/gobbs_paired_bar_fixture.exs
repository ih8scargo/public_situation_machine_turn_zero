# Disposable signed draft, no material opening.
"psm_thirtieth_restep_" <> _ = db = System.fetch_env!("PSM_DEV_DATABASE")
System.put_env("PSM_COMPOSITION_FIXTURE_DB", db)
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
%{name: name, token: token} = CR058HarborFixture.profile()

{:ok, _, file} =
  PublicSituationMachineTurnZero.Grounding.ordinary_resources(
    token,
    "personal",
    ["garden"],
    "garden-notes",
    0
  )

{:ok, _} =
  CR058HarborFixture.event(token, "ordinary_text", %{
    "turn" => "0",
    "text" => "Two hands on this signed draft",
    "draft_source" => %{"path" => ["garden"], "descriptor" => file}
  })

File.write!(System.fetch_env!("PSM_PAIR_PROFILE"), name)
