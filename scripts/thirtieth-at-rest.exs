# Start from a clean experimental checkout with a separate migrated database.
app = :public_situation_machine_turn_zero
endpoint = PublicSituationMachineTurnZeroWeb.Endpoint
port = String.to_integer(System.get_env("PSM_THIRTIETH_PORT", "4350"))
address = "http://127.0.0.1:#{port}"
constitutional_shell = System.get_env("PSM_CONSTITUTIONAL_SHELL") == "1"
constitutional_succession = System.get_env("PSM_CONSTITUTIONAL_SUCCESSION") == "1"
database = System.fetch_env!("PSM_DEV_DATABASE")
cabinet = System.fetch_env!("PSM_GROUNDWARD_CABINET_ROOT")
{build, 0} = System.cmd("git", ["rev-parse", "HEAD"])
{status, 0} = System.cmd("git", ["status", "--porcelain"])
{branch, 0} = System.cmd("git", ["branch", "--show-current"])
build = String.trim(build)

unless Mix.env() == :dev and status == "" and port in 1..65_535 and
         String.starts_with?(database, "psm_thirtieth_") and
         database != System.get_env("PSM_TEST_DATABASE") and
         database != System.get_env("PSM_MACHINE_DB") and Path.type(cabinet) == :absolute and
         File.dir?(cabinet) do
  raise "Use a clean experimental checkout, its separate psm_thirtieth_ database and private Cabinet."
end

# The existing Grounding boundary keys its private access to the appointed database.
System.put_env("PSM_COMPOSITION_FIXTURE_DB", database)

operative = constitutional_succession and System.get_env("PSM_TWO_ZERO_LOCALITIES") == "1"

stock =
  if operative, do: PublicSituationMachineTurnZero.Architecture.OperativeAtRest.prepare(build)

Application.put_env(app, :private_machine,
  database: database,
  build: build,
  branch: String.trim(branch),
  port: port,
  constitutional_shell: constitutional_shell,
  constitutional_succession: constitutional_succession,
  two_zero_localities: operative,
  fixture_extents:
    case System.get_env("PSM_THIRTIETH_FIXTURE_EXTENTS") do
      nil ->
        nil

      "0" ->
        0

      "1" ->
        1

      "2" ->
        "psm_thirtieth_restep_gobbs_bars_yt_" <> _ = database
        2

      _ ->
        raise "Unsupported isolated opening"
    end,
  synthetic_restep:
    operative && String.starts_with?(database, "psm_thirtieth_restep_") &&
      System.get_env("PSM_THIRTIETH_SYNTHETIC_RESTEP") == "1",
  operative_stock: stock,
  encompassing_cards:
    constitutional_succession or
      (constitutional_shell and System.get_env("PSM_ENCOMPASSING_CARDS") == "1"),
  presentation: "thirtieth-at-rest"
)

Application.put_env(
  app,
  endpoint,
  Keyword.merge(Application.fetch_env!(app, endpoint),
    server: true,
    code_reloader: false,
    debug_errors: false,
    watchers: [],
    http: [ip: {127, 0, 0, 1}, port: port],
    url: [host: "127.0.0.1", port: port],
    check_origin: [address],
    secret_key_base: System.fetch_env!("PSM_APPLIANCE_SECRET")
  )
)

if constitutional_shell or constitutional_succession, do: Logger.configure(level: :warning)

{:ok, _} = Application.ensure_all_started(app)
