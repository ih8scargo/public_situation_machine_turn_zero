defmodule PublicSituationMachineTurnZeroWeb.Router do
  use PublicSituationMachineTurnZeroWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {PublicSituationMachineTurnZeroWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", PublicSituationMachineTurnZeroWeb do
    pipe_through :browser

    live "/workshop", WorkshopLive, :index
    live "/workshop/rail-recovery", RailRecoveryLive, :index
    live "/workshop/wedging-geometry", WedgingGeometryLive, :index
    live "/workshop/string-ribbon", StringRibbonLive, :index
    live "/workshop/coming-aboard", ComingAboardReconstructionLive, :index
    live "/workshop/engineering-quarry", EngineeringQuarryLive, :index
    live "/workshop/engineering-quarry/coming-aboard-rehearsal", ComingAboardLive, :index
    live "/experiments/architecture", ArchitectureLive, :index
    live "/experiments/instrumentation", InstrumentationLive, :index
    live "/experiments/motor", MotorLive, :index
    live "/experiments/refolding", RefoldingLive, :index
    live "/", LandingingLive, :index
    live "/our-canonical-tuple", CanonicalTupleLive, :index
    live "/the-appliance", ApplianceLive, :index
    live "/this-tuple-ship-field", TupleShipFieldLive, :index
    live "/constitutioning-bearingings", ConstitutioningFoundationsLive, :index
    live "/correspondencingments", CorrespondencingmentsLive, :index
  end

  # Other scopes may use custom stacks.
  # scope "/api", PublicSituationMachineTurnZeroWeb do
  #   pipe_through :api
  # end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:public_situation_machine_turn_zero, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    pipeline :storybooking do
      plug :storybooking_browser
    end

    pipeline :conjoint do
      plug :conjoint_browser
    end

    pipeline :private_machine do
      plug :private_machine_browser
    end

    scope "/machine", PublicSituationMachineTurnZeroWeb do
      pipe_through [:browser, :private_machine]

      get "/status", PrivateMachine, :status
      get "/gallery/specimen", HistoricalGallery, :show

      post "/profile", CoStewardingProfileController, :update

      live_session :thirtieth_at_rest do
        live "/at-rest", AtRestLive, :index
      end

      live_session :private_machine do
        live "/", HumanApplianceLive, :ft
        live "/tf", HumanApplianceLive, :tf
        live "/inspectioning", HistoricalApplianceLive, :ft, metadata: %{ordinary: false}
        live "/tf/inspectioning", HistoricalApplianceLive, :tf, metadata: %{ordinary: false}
        live "/engineering/history", HistoricalApplianceLive, :ft
        live "/engineering/history/tf", HistoricalApplianceLive, :tf
        live "/engineering/eighteenth", EighteenthInspectioningLive, :ft
        live "/engineering/eighteenth/tf", EighteenthInspectioningLive, :tf
        live "/inaugural-inspectioning", TenthInspectioningLive, :index
      end
    end

    scope "/workshop", PublicSituationMachineTurnZeroWeb do
      pipe_through [:browser, :storybooking]

      live "/diorama-at-rest", DioramaAtRestLive, :index
      live "/engineering-quarry/diorama-at-rest", DioramaAtRestLive, :engineering
    end

    scope "/workshop/conjoint", PublicSituationMachineTurnZeroWeb do
      pipe_through [:browser, :conjoint]

      live "/ft", MachineCompositionLive, :ft
      live "/tf", MachineCompositionLive, :tf
    end

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: PublicSituationMachineTurnZeroWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end

  if Application.compile_env(:public_situation_machine_turn_zero, :dev_routes) do
    defp conjoint_browser(conn, _opts) do
      conn = fetch_query_params(conn)

      if conn.query_params["pretend"] == "1" and
           PublicSituationMachineTurnZero.Architecture.NinthConjoint.enabled?() and
           is_nil(get_session(conn, :ninth_conjoint_owner)) do
        put_session(conn, :ninth_conjoint_owner, Ecto.UUID.generate())
      else
        conn
      end
    end

    defp private_machine_browser(%Plug.Conn{host: "127.0.0.1", port: port} = conn, _opts) do
      with settings when is_list(settings) <-
             Application.get_env(:public_situation_machine_turn_zero, :private_machine),
           true <- port == Keyword.get(settings, :port, 4310),
           database when is_binary(database) and database != "" <- settings[:database],
           true <- database == PublicSituationMachineTurnZero.Repo.config()[:database],
           build when is_binary(build) <- settings[:build] do
        entrance = get_session(conn, :steward_entrance)
        prior = get_session(conn, :tenth_machine_owner)
        profiles = PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

        at_rest = settings[:presentation] == "thirtieth-at-rest"

        {owner, profile_name} =
          cond do
            profile = profiles.active(entrance) -> {entrance, profile.name}
            at_rest and is_binary(entrance) -> {nil, nil}
            match?({:ok, _}, profiles.owner(prior)) -> {prior, nil}
            at_rest and is_binary(prior) -> {nil, nil}
            true -> {Ecto.UUID.generate(), nil}
          end

        conn
        |> put_resp_header("cache-control", "no-store")
        |> put_session(:tenth_machine_owner, owner)
        |> put_session(:steward_profile_name, profile_name)
        |> put_session(:appliance_build, build)
        |> put_session(:appliance_presentation, settings[:presentation])
        |> put_session(:responsive, settings[:responsive] == true)
        |> put_session(
          :cards,
          settings[:responsive] == true and
            (settings[:standing_entrance] == true or settings[:cards] == true)
        )
        |> put_session(
          :diorama_course,
          settings[:responsive] == true and
            (settings[:standing_entrance] == true or settings[:diorama_course] == true)
        )
        |> put_session(:civic_instrument, settings[:civic_instrument] == true)
        |> put_session(:inaugural_course, Keyword.get(settings, :inaugural_course, true))
        |> put_session(:fifth_course, Keyword.get(settings, :fifth_course, true))
        |> put_session(:sixth_course, settings[:sixth_course] == true)
        |> put_session(:seventh_course, settings[:seventh_course] == true)
        |> put_session(:sounding_course, settings[:sounding_course] == true)
        |> put_session(:integration_course, settings[:integration_course] == true)
        |> put_session(:originating_course, settings[:originating_course] == true)
        |> put_session(:direct_arrival, settings[:direct_arrival] == true)
        |> put_session(:toy_box_opening, settings[:toy_box_opening] == true)
      else
        _ -> unavailable_private_machine(conn)
      end
    end

    defp private_machine_browser(conn, _opts), do: unavailable_private_machine(conn)

    defp unavailable_private_machine(conn) do
      conn
      |> send_resp(:not_found, "The private Machine entrance is unavailable.")
      |> halt()
    end

    defp storybooking_browser(conn, _opts) do
      case get_session(conn, :storybooking_id) do
        nil -> put_session(conn, :storybooking_id, Ecto.UUID.generate())
        _ -> conn
      end
    end
  end
end
