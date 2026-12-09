# Run with mix run --no-start --no-halt after provisioning a separate fixture DB.
app = :public_situation_machine_turn_zero
endpoint = PublicSituationMachineTurnZeroWeb.Endpoint
port = 4340
address = "http://127.0.0.1:#{port}"
database = System.fetch_env!("PSM_COMPOSITION_FIXTURE_DB")
build = System.fetch_env!("EIGHTEENTH_EXPECT_BUILD")
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
{worktree, 0} = System.cmd("git", ["status", "--porcelain"])

unless Mix.env() == :dev and database == System.fetch_env!("PSM_DEV_DATABASE") and
         database != System.get_env("PSM_TEST_DATABASE") and
         String.starts_with?(database, "psm_eighteenth_candidate_") and
         Regex.match?(~r/^[a-f0-9]{40}$/, build) and String.trim(head) == build and worktree == "" do
  raise "Use an exact Eighteenth candidate and its separate disposable witness database."
end

Application.put_env(app, :private_machine,
  database: database,
  build: build,
  port: port,
  presentation: "eighteenth",
  civic_instrument: true,
  cards: true,
  diorama_course: System.get_env("PSM_DIORAMA_FIXTURE") == "true",
  inaugural_course: System.get_env("PSM_INAUGURAL_WITNESS") == "true",
  fifth_course: System.get_env("PSM_FIFTH_WITNESS") == "true",
  sixth_course: System.get_env("PSM_SIXTH_WITNESS") == "true",
  seventh_course: System.get_env("PSM_SEVENTH_WITNESS") == "true",
  integration_course: System.get_env("PSM_ROUND27_WITNESS") == "true",
  originating_course: System.get_env("PSM_TWENTY_EIGHTH_WITNESS") == "true",
  sounding_course: System.get_env("PSM_SOUNDING_WITNESS") == "true",
  responsive: true
)

Application.put_env(
  app,
  endpoint,
  Keyword.merge(Application.fetch_env!(app, endpoint),
    server: true,
    http: [ip: {127, 0, 0, 1}, port: port],
    url: [host: "127.0.0.1", port: port],
    check_origin: [address],
    secret_key_base: System.fetch_env!("PSM_APPLIANCE_SECRET"),
    watchers: [],
    code_reloader: false
  )
)

{:ok, _} = Application.ensure_all_started(app)
