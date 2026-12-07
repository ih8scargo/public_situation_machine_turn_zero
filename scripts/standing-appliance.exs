defmodule StandingAppliance do
  @endpoint PublicSituationMachineTurnZeroWeb.Endpoint
  @repo PublicSituationMachineTurnZero.Repo

  def child_specs(endpoint, config) do
    opts = Keyword.merge(config[:http], plug: {__MODULE__, endpoint}, display_plug: endpoint)
    [Supervisor.child_spec(Bandit.child_spec(opts), id: {endpoint, :http})]
  end

  def server_info(endpoint, scheme), do: Bandit.PhoenixAdapter.server_info(endpoint, scheme)

  def init(endpoint), do: endpoint

  def call(
        %Plug.Conn{
          host: "127.0.0.1",
          port: 4310,
          method: "GET",
          path_info: ["machine", "standing"]
        } = conn,
        _
      ) do
    available? = match?({:ok, _}, Ecto.Adapters.SQL.query(@repo, "SELECT 1", [], timeout: 2_000))
    previous = System.fetch_env!("PSM_PREVIOUS_BUILD")
    designation = System.fetch_env!("PSM_BUILD_STANDING")

    conn
    |> Plug.Conn.put_resp_header("cache-control", "no-store")
    |> Plug.Conn.put_resp_content_type("text/plain")
    |> Plug.Conn.send_resp(if(available?, do: 200, else: 503), """
    PUBLIC-SITUATION-MACHINE-
    Availability: #{if available?, do: "available", else: "unavailable"}
    Checkpoint: #{System.fetch_env!("PSM_APPLIANCE_BUILD")}
    Standing: #{designation}
    Predecessor: #{if previous == "-", do: "none appointed", else: previous}
    """)
  end

  def call(conn, endpoint), do: endpoint.call(conn, endpoint.init([]))

  def start do
    app = :public_situation_machine_turn_zero
    address = "http://127.0.0.1:4310"
    database = System.fetch_env!("PSM_MACHINE_DB")
    build = System.fetch_env!("PSM_APPLIANCE_BUILD")

    settings = [database: database, build: build, port: 4310, standing_entrance: true]

    settings =
      case System.fetch_env!("PSM_BUILD_PROFILE") do
        "legacy" ->
          settings

        "responsive" ->
          Keyword.merge(settings,
            presentation: "eighteenth",
            civic_instrument: true,
            inaugural_course: System.get_env("PSM_INAUGURAL_WITNESS") != "false",
            fifth_course: false,
            responsive: true
          )
      end

    Application.put_env(app, :private_machine, settings)

    Application.put_env(
      app,
      @endpoint,
      Keyword.merge(Application.fetch_env!(app, @endpoint),
        adapter: __MODULE__,
        server: true,
        code_reloader: false,
        http: [ip: {127, 0, 0, 1}, port: 4310],
        url: [host: "127.0.0.1", port: 4310],
        check_origin: [address],
        secret_key_base: System.fetch_env!("PSM_APPLIANCE_SECRET"),
        debug_errors: false,
        watchers: []
      )
    )

    {:ok, _} = Application.ensure_all_started(app)
  end
end

StandingAppliance.start()
