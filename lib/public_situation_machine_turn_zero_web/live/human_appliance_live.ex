defmodule PublicSituationMachineTurnZeroWeb.HumanApplianceLive do
  use Phoenix.LiveView, log: false

  alias PublicSituationMachineTurnZero.Grounding

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    SeatEqualization,
    CivicInstrument,
    Composition,
    EighteenthFiling,
    FifteenthContraption,
    FurnishingSurface,
    NinthConjoint,
    ReciprocalRegistration,
    ResponsiveApproach,
    SeventeenthBRegarding,
    TheatreMotor
  }

  alias PublicSituationMachineTurnZeroWeb.{
    CivicInstrumentView,
    EighteenthTheatre,
    FountainPanel,
    HumanApplianceGallery,
    Layouts,
    TenthMaterialPanel
  }

  @rooms Enum.map(1..8, &"ROOMING/0#{&1}")

  @impl true
  def mount(_params, %{"appliance_presentation" => "eighteenth"} = session, socket) do
    topic = "eighteenth-regarding:" <> session["tenth_machine_owner"]

    if connected?(socket) do
      Phoenix.PubSub.subscribe(PublicSituationMachineTurnZero.PubSub, topic)

      Phoenix.PubSub.broadcast_from(
        PublicSituationMachineTurnZero.PubSub,
        self(),
        topic,
        {:eighteenth_joined, self()}
      )
    end

    filing =
      case EighteenthFiling.fetch() do
        {:ok, record} -> record
        {:error, :filing_unavailable} -> nil
      end

    civic = session["civic_instrument"] == true
    owner = session["tenth_machine_owner"]
    civic_folder = if civic, do: current_arrival_folder(owner)
    cards = session["cards"] == true
    card_state = if cards, do: current_cards(owner)
    if cards and connected?(socket), do: Grounding.subscribe_cards(owner)

    {:ok,
     assign(socket,
       eighteenth: true,
       civic: civic,
       responsive:
         if(session["responsive"] == true,
           do: responsive_state(card_state, socket.assigns.live_action)
         ),
       reciprocal_registration:
         if(session["responsive"] == true, do: ReciprocalRegistration.initial()),
       civic_folder: civic_folder,
       diorama_course: session["diorama_course"] == true,
       cob_ready: false,
       diorama_reading: nil,
       theatre_face: nil,
       shellhouse_square: 0,
       here_open: false,
       retained_regarding: nil,
       diorama_turn_index: nil,
       cabinet: nil,
       cards: card_state,
       card_objection: nil,
       civic_inspection: false,
       civic_card: false,
       civic_regarding: if(civic, do: CivicInstrument.regard("reference")),
       direct_arrival: session["direct_arrival"] == true,
       arrival_owner: session["tenth_machine_owner"],
       profile_name: session["steward_profile_name"],
       toy_box_opening: session["toy_box_opening"] == true,
       eighteenth_topic: topic,
       filing: filing,
       eighteenth_state: if(filing, do: EighteenthFiling.initial(filing)),
       page_title:
         if(cards,
           do: "YOUR VERY OWN COMPUTATORIUM FROM HERE.",
           else: "YOUR VERY OWN SITUATIONING DOLLHOUSE THEATRE FROM HERE"
         ),
       build: session["appliance_build"],
       material_role: socket.assigns.live_action
     )}
  end

  def mount(_params, session, socket) do
    snapshot =
      case Composition.fetch() do
        {:ok, snapshot} -> snapshot
        {:error, :fixture_unavailable} -> nil
      end

    socket =
      assign(socket,
        eighteenth: false,
        page_title: "The Machine AT REST",
        build: session["appliance_build"] || System.get_env("PSM_APPLIANCE_BUILD"),
        snapshot: snapshot,
        ordinary: true,
        rest_regarding: nil,
        fourteenth_pose: %{phase: :rest, room: nil},
        fifteenth_rehearsal: FifteenthContraption.inactive(),
        gallery: HumanApplianceGallery.initial(),
        geometry_register: geometry_register(NinthConjoint.geometry())
      )

    socket =
      socket
      |> TenthMaterialPanel.mount(session, socket.assigns.live_action)
      |> FountainPanel.mount(session)

    {:ok, socket}
  end

  @impl true
  def handle_params(params, uri, %{assigns: %{eighteenth: true}} = socket) do
    socket =
      if socket.assigns.direct_arrival || socket.assigns.civic do
        assign(socket, :toy_box_opening, params["toy_box"] == "1")
      else
        socket
      end

    case String.trim_trailing(URI.parse(uri).path, "/") do
      path when path in ["/machine", "/machine/tf"] ->
        {:noreply, socket}

      _ ->
        entrance = if socket.assigns.material_role == :tf, do: "/machine/tf", else: "/machine"
        {:noreply, push_navigate(socket, to: entrance)}
    end
  end

  def handle_params(params, uri, socket) do
    ordinary = String.trim_trailing(URI.parse(uri).path, "/") in ["/machine", "/machine/tf"]

    rest_regarding =
      if ordinary && Map.has_key?(params, "regarding") do
        case params do
          %{"regarding" => subject, "basis" => basis, "address" => address}
          when is_binary(subject) and is_binary(basis) and is_binary(address) ->
            regarding_reply(socket, subject, basis, address)

          _ ->
            %{error: "regarding_match_incomplete"}
        end
      end

    {:noreply,
     assign(socket,
       ordinary: ordinary,
       material_role: socket.assigns.live_action,
       rest_regarding: rest_regarding
     )}
  end

  @impl true
  def handle_event(
        "civic-puff",
        %{"action" => "sweep"},
        %{assigns: %{diorama_course: true, civic_folder: nil, cob_ready: false}} = socket
      ),
      do: {:noreply, socket}

  def handle_event(
        "civic-puff",
        _,
        %{assigns: %{diorama_course: true, civic_folder: nil, cob_ready: false}} = socket
      ),
      do: {:noreply, assign(socket, :cob_ready, true)}

  def handle_event(
        "diorama-develop",
        _,
        %{assigns: %{diorama_course: true, civic_folder: nil}} = socket
      ) do
    case Grounding.developed(socket.assigns.arrival_owner, socket.assigns.material_role) do
      {:ok, %{"folder" => folder, "cardMotor" => cards}} ->
        {:noreply,
         assign(socket,
           civic_folder: folder,
           cards: cards,
           responsive: responsive_state(cards, socket.assigns.live_action),
           card_objection: nil
         )}

      {:error, reason} ->
        {:noreply, assign(socket, :card_objection, reason)}
    end
  end

  def handle_event("diorama-develop", _, socket), do: {:noreply, socket}

  def handle_event(
        "diorama-rail-turn",
        %{"index" => raw},
        %{assigns: %{diorama_course: true}} = socket
      ) do
    selection =
      case is_binary(raw) && Integer.parse(raw) do
        {number, ""} when number in 1..100_000 -> number
        _ -> nil
      end

    {:noreply, assign(socket, :diorama_turn_index, selection)}
  end

  def handle_event("diorama-reading", %{"office" => office}, socket)
      when office in [
             "cards",
             "track",
             "door",
             "surfaces",
             "purchase",
             "cabinet",
             "clasped",
             "theatre",
             "understage",
             "close"
           ] do
    if socket.assigns[:diorama_course] && socket.assigns.civic_folder do
      reading =
        if office == "close" or socket.assigns.diorama_reading == office, do: nil, else: office

      socket =
        case {reading, socket.assigns.retained_regarding} do
          {nil, %{responsive: retained, face: face}} ->
            assign(socket,
              diorama_reading: nil,
              responsive: retained,
              retained_regarding: nil,
              theatre_face: face
            )

          {office, nil} when is_binary(office) ->
            responsive = socket.assigns.responsive

            reference = %{
              responsive: responsive,
              cob: ResponsiveApproach.cob_base(responsive, true),
              face: socket.assigns.theatre_face
            }

            assign(socket, diorama_reading: office, retained_regarding: reference)

          _ ->
            assign(socket, :diorama_reading, reading)
        end

      {:noreply, if(reading == "cabinet", do: refresh_cabinet(socket), else: socket)}
    else
      {:noreply, socket}
    end
  end

  def handle_event(
        "shellhouse-square",
        %{"index" => index},
        %{assigns: %{diorama_course: true}} = socket
      )
      when is_binary(index) do
    case Integer.parse(index) do
      {n, ""} when n in 0..3 ->
        {:noreply, elect_shellhouse_square(socket, n)}

      _ ->
        {:noreply, socket}
    end
  end

  def handle_event(
        "shellhouse-opening",
        _,
        %{assigns: %{diorama_course: true, here_open: open}} = socket
      ) do
    socket = assign(socket, :here_open, !open)
    {:noreply, if(open, do: socket, else: push_event(socket, "shellhouse:groundward", %{}))}
  end

  def handle_event(
        "ordinary-text",
        %{"inscription" => %{"text" => text}, "turn" => turn},
        %{
          assigns: %{
            diorama_course: true,
            material_role: :ft,
            responsive: %{locality: locality},
            cards: cards
          }
        } = socket
      )
      when (is_nil(locality) or locality == "ROOMING/01") and is_binary(text) and
             byte_size(text) <= 4096 do
    case {FurnishingSurface.ordinary?(cards), socket.assigns.civic_folder, text} do
      {true, nil, ""} ->
        {:noreply, socket}

      {true, folder, _} ->
        with {:ok, holding} <- ordinary_holding(socket, folder) do
          next = assign(socket, :civic_folder, holding)
          table = FurnishingSurface.ordinary_table()

          next =
            if is_nil(locality),
              do:
                apply_responsive(next, next.assigns.responsive, "arrive", %{"id" => table["door"]}),
              else: next

          {:noreply, apply_card(next, "ordinary_text", %{"text" => text, "turn" => turn})}
        else
          _ ->
            {:noreply,
             assign(socket, :card_objection, "The originating Groundward Holding is unavailable.")}
        end

      _ ->
        {:noreply, socket}
    end
  end

  def handle_event(
        "diorama-cabinet",
        %{"action" => "ground", "scope" => scope},
        %{assigns: %{material_role: :ft, diorama_reading: "cabinet"}} = socket
      ) do
    owner = socket.assigns.arrival_owner

    with true <- Grounding.Cabinet.enabled?(),
         {:ok, %{"revision" => revision}} <- Grounding.read(owner),
         {:ok, %{"folder" => folder}} <-
           Grounding.command(owner, :ft, %{
             "expected" => revision,
             "action" => "ground",
             "scope" => scope
           }) do
      cards = current_cards(owner)

      {:noreply,
       socket
       |> assign(
         civic_folder: folder,
         cards: cards,
         responsive: responsive_state(cards, socket.assigns.live_action)
       )
       |> refresh_cabinet()}
    else
      _ ->
        {:noreply,
         assign(socket, :card_objection, "The receiving Groundward Holding is unavailable.")}
    end
  end

  def handle_event(
        "diorama-cabinet",
        %{"action" => action} = params,
        %{assigns: %{diorama_reading: "cabinet", civic_folder: %{"id" => folder}}} = socket
      ) do
    case Grounding.cabinet(
           socket.assigns.arrival_owner,
           socket.assigns.material_role,
           action,
           params["reference"],
           folder
         ) do
      {:ok, reading} ->
        {:noreply, assign(socket, cabinet: reading, card_objection: nil)}

      {:error, reason} when is_binary(reason) ->
        {:noreply, assign(socket, :card_objection, reason)}

      {:error, _} ->
        {:noreply, assign(socket, :card_objection, "This Face lacks custody for that operation.")}
    end
  end

  def handle_event("diorama-cabinet", _, socket), do: {:noreply, socket}

  def handle_event(
        "civic-puff",
        _,
        %{assigns: %{diorama_course: true, civic_folder: folder, material_role: :ft}} = socket
      )
      when is_map(folder),
      do: {:noreply, apply_card(socket, "puff_seat", %{})}

  def handle_event("civic-puff", _, %{assigns: %{civic: true, toy_box_opening: false}} = socket) do
    case ensure_arrival_folder(socket.assigns.arrival_owner, socket.assigns.material_role) do
      {:ok, folder} ->
        socket = assign(socket, :civic_folder, folder)

        {:noreply,
         record_regarding(socket, "Bug-Eyed Glass", nil, %{"standing" => "FROM WITHIN"})}

      _ ->
        {:noreply, put_flash(socket, :error, "The introductory Holding is unavailable.")}
    end
  end

  def handle_event("card-purchase", %{"thing" => thing}, %{assigns: %{cards: cards}} = socket)
      when is_map(cards) and thing in ["cross", "waist", "eye", "apron", "tunnel"] do
    {:noreply,
     apply_card(socket, "observe", %{
       "thing" => "Direct purchase · " <> thing,
       "reading" => %{"standing" => "taken up", "consequential" => false}
     })}
  end

  def handle_event(
        "card-motor",
        %{"operation" => operation} = data,
        %{assigns: %{cards: cards}} = socket
      )
      when is_map(cards) and operation != "observe" do
    values =
      Map.new(data, fn {key, value} ->
        if key in ~w(ordinal index delta preceding) and is_binary(value) do
          case Integer.parse(value) do
            {number, ""} -> {key, number}
            _ -> {key, value}
          end
        else
          {key, value}
        end
      end)

    values =
      if TheatreMotor.regarding?(operation) && socket.assigns.theatre_face,
        do: Map.put(values, "regard_face", socket.assigns.theatre_face),
        else: Map.delete(values, "regard_face")

    {:noreply, apply_card(socket, operation, values)}
  end

  def handle_event(
        "theatre-face",
        %{"face" => face},
        %{assigns: %{diorama_reading: "theatre"}} = socket
      )
      when face in ["A", "B"],
      do: {:noreply, assign(socket, :theatre_face, face)}

  def handle_event(
        "card-toy-regarding",
        %{"action" => action, "from" => from, "toward" => toward},
        %{assigns: %{cards: cards, toy_box_opening: true}} = socket
      )
      when is_map(cards) and action in ["taken", "groundward", "return"] and
             is_number(from) and is_number(toward) and from >= 300 and from <= 1000 and
             toward >= 300 and toward <= 1000 do
    next =
      apply_card(socket, "observe", %{
        "thing" => "HERE Square Tab · " <> action,
        "reading" => %{"from" => from, "toward" => toward, "unit" => "aperture drawing ordinate"}
      })

    {:noreply, next}
  end

  def handle_event(
        "diorama-rooming",
        %{"rooming" => %{"name" => name}},
        %{assigns: %{diorama_course: true, responsive: %{locality: "ROOMING/01"}}} = socket
      ) do
    {:noreply, apply_card(socket, "originate_rooming", %{"name" => name, "door" => "ROOMING/01"})}
  end

  def handle_event(
        "diorama-fashion",
        %{"inscription" => %{"text" => text}},
        %{assigns: %{diorama_course: true, responsive: %{locality: "ROOMING/01"}, cards: cards}} =
          socket
      ) do
    if is_map(cards["rooming"]) and socket.assigns.material_role == :ft do
      {:noreply, apply_card(socket, "fashion", %{"text" => text, "door" => "ROOMING/01"})}
    else
      {:noreply, socket}
    end
  end

  def handle_event(
        "surface-text",
        %{"voice" => %{"text" => text, "turn" => turn}},
        %{assigns: %{diorama_reading: "theatre"}} = socket
      ),
      do: {:noreply, apply_card(socket, "surface_text", %{"text" => text, "turn" => turn})}

  def handle_event(
        "surface-extent",
        %{"extent" => %{"value" => value, "axis" => axis, "pair" => pair}},
        %{assigns: %{diorama_reading: "theatre"}} = socket
      )
      when is_binary(value) do
    case Float.parse(value) do
      {number, ""} ->
        {:noreply,
         apply_card(socket, "surface_extent", %{"axis" => axis, "pair" => pair, "value" => number})}

      _ ->
        {:noreply, socket}
    end
  end

  def handle_event(
        "conjoint-voice",
        %{"voice" => %{"text" => text}},
        %{assigns: %{diorama_reading: "theatre"}} = socket
      ),
      do: {:noreply, apply_card(socket, "conjoint_voice", %{"text" => text})}

  def handle_event(
        "theatre-wall",
        %{"wall" => %{"index" => index} = values},
        %{assigns: %{diorama_reading: "theatre"}} = socket
      ) do
    case Integer.parse(index) do
      {step, ""} ->
        {:noreply, apply_card(socket, "theatre_elect", Map.put(values, "index", step))}

      _ ->
        {:noreply, assign(socket, :card_objection, "Elect a registered SEVEN fraction.")}
    end
  end

  def handle_event(
        "theatre-logic",
        %{"logic" => logic},
        %{assigns: %{diorama_reading: "theatre"}} = socket
      ),
      do: {:noreply, apply_card(socket, "theatre_rule", logic)}

  def handle_event(
        "fashion-sheet",
        %{"sheet" => values},
        %{assigns: %{diorama_reading: "theatre"}} = socket
      ),
      do: {:noreply, apply_card(socket, "sheet_fashion", values)}

  def handle_event("return-sheet", values, %{assigns: %{diorama_reading: "theatre"}} = socket),
    do: {:noreply, apply_card(socket, "sheet_return", values)}

  def handle_event("card-rooming", %{"rooming" => rooming}, %{assigns: %{cards: cards}} = socket)
      when is_map(cards) and not socket.assigns.diorama_course do
    {:noreply, apply_card(socket, "originate_rooming", rooming)}
  end

  def handle_event(
        "card-particularize",
        %{"purchase" => purchase},
        %{assigns: %{cards: cards}} = socket
      )
      when is_map(cards) do
    {:noreply, apply_card(socket, "particularize", purchase)}
  end

  def handle_event(
        "card-fashion",
        %{"inscription" => %{"text" => text}},
        %{assigns: %{cards: cards}} = socket
      )
      when is_map(cards) and not socket.assigns.diorama_course do
    {:noreply, apply_card(socket, "fashion", %{"text" => text})}
  end

  def handle_event(
        "civic-inspection",
        _,
        %{assigns: %{civic: true, civic_folder: folder, toy_box_opening: false}} = socket
      )
      when is_map(folder) do
    prior = socket.assigns.civic_inspection

    {:noreply,
     socket
     |> assign(:civic_inspection, !prior)
     |> record_regarding("Monitor Inspectioning", prior, !prior)}
  end

  def handle_event(
        "civic-distance",
        %{"election" => election},
        %{assigns: %{civic: true, civic_inspection: true, toy_box_opening: false}} = socket
      )
      when election in ["reference", "approach", "withdraw"] do
    prior = socket.assigns.civic_regarding
    next = CivicInstrument.regard(election)

    {:noreply,
     socket
     |> assign(:civic_regarding, next)
     |> record_regarding("Human Eye", prior.election, next.election)}
  end

  def handle_event(
        "civic-restore",
        %{"election" => election, "inspection" => inspection},
        %{assigns: %{civic: true, civic_folder: folder, toy_box_opening: false}} = socket
      )
      when election in ["reference", "approach", "withdraw"] and is_boolean(inspection) and
             is_map(folder) do
    {:noreply,
     assign(socket,
       civic_inspection: inspection,
       civic_regarding: CivicInstrument.regard(election)
     )}
  end

  def handle_event(
        "responsive",
        %{"operation" => method} = data,
        %{assigns: %{responsive: state, civic_folder: folder, toy_box_opening: false}} = socket
      )
      when is_map(state) and is_map(folder) do
    {:noreply, apply_responsive(socket, state, method, data)}
  end

  def handle_event(
        "responsive-control",
        %{"operation" => method} = data,
        %{assigns: %{responsive: state, civic_folder: folder, toy_box_opening: false}} = socket
      )
      when is_map(state) and is_map(folder) do
    command =
      case method do
        "left" -> {"roundabout", %{"delta" => -24}}
        "right" -> {"roundabout", %{"delta" => 24}}
        "near" -> {"draw", %{"delta" => -0.18}}
        "away" -> {"draw", %{"delta" => 0.18}}
        other -> {other, data}
      end

    {operation, values} = command
    {:noreply, apply_responsive(socket, state, operation, values)}
  end

  def handle_event(
        "reciprocal-registration",
        %{"operation" => operation} = data,
        %{assigns: %{reciprocal_registration: state, civic_folder: folder}} = socket
      )
      when is_map(state) and is_map(folder) do
    {command, values} =
      case operation do
        "left" -> {"regard", Map.merge(data, %{"yaw" => -20, "distance" => 0})}
        "right" -> {"regard", Map.merge(data, %{"yaw" => 20, "distance" => 0})}
        "near" -> {"regard", Map.merge(data, %{"yaw" => 0, "distance" => -0.18})}
        "away" -> {"regard", Map.merge(data, %{"yaw" => 0, "distance" => 0.18})}
        _ -> {operation, data}
      end

    next = ReciprocalRegistration.command(state, command, values)

    {:noreply,
     socket
     |> assign(:reciprocal_registration, next)
     |> record_regarding("Reciprocal Diorama · " <> command, state, next)}
  end

  def handle_event("civic-card", _, %{assigns: %{civic: true, toy_box_opening: false}} = socket) do
    prior = socket.assigns.civic_card

    {:noreply,
     socket
     |> assign(:civic_card, !prior)
     |> record_regarding("RAIL LINE Reservationing", prior, !prior)}
  end

  def handle_event(_, _, %{assigns: %{civic: true}} = socket),
    do:
      {:reply, %{error: "Civic Inspectioning carries no material acquisition or RE-STEP."},
       socket}

  def handle_event(
        "arrival-puff",
        _,
        %{assigns: %{direct_arrival: true, toy_box_opening: false}} = socket
      ) do
    result = ensure_arrival_folder(socket.assigns.arrival_owner, socket.assigns.material_role)

    case result do
      {:ok, folder} ->
        {:reply, %{folder: folder["id"]}, socket}

      {:error, _} ->
        {:reply,
         %{error: "The introductory Holding is unavailable. Try PUFFING again from HERE."},
         socket}
    end
  end

  def handle_event(_, _, %{assigns: %{direct_arrival: true}} = socket),
    do: {:reply, %{error: "Coming Aboard carries no consequential material operation."}, socket}

  def handle_event(_, _, %{assigns: %{toy_box_opening: true}} = socket),
    do:
      {:reply, %{error: "The introductory Groundward Holding gives no material authority."},
       socket}

  def handle_event(
        "eighteenth",
        params,
        %{assigns: %{eighteenth: true, filing: filing, eighteenth_state: current}} = socket
      )
      when is_map(filing) do
    case EighteenthFiling.inspect(current, filing, params) do
      {:ok, proposed} ->
        next = %{proposed | clock: System.unique_integer([:positive, :monotonic])}

        Phoenix.PubSub.broadcast_from(
          PublicSituationMachineTurnZero.PubSub,
          self(),
          socket.assigns.eighteenth_topic,
          {:eighteenth_readback, next}
        )

        {:reply, %{state: next}, assign(socket, :eighteenth_state, next)}

      {:error, reason} ->
        {:reply, %{error: reason}, socket}
    end
  end

  def handle_event(_, _, %{assigns: %{eighteenth: true}} = socket),
    do: {:reply, %{error: "The inaugural Eighteenth remains read-only."}, socket}

  def handle_event("seventeenth_b_regard", params, socket) when is_map(params) do
    reply =
      if socket.assigns.ordinary do
        regarding_reply(socket, params["subject"], params["basis"], params["address"])
      else
        %{error: "ordinary_view_required"}
      end

    {:reply, reply, socket}
  end

  def handle_event("seventeenth_b_regard", _params, socket),
    do: {:reply, %{error: "regarding_payload"}, socket}

  def handle_event("confirm_readback", _, socket) do
    reply =
      case Composition.fetch() do
        {:ok, %{"revision" => revision, "material" => material}} ->
          %{revision: revision, held: material["held"], receipt: material["receipt"]}

        {:error, :fixture_unavailable} ->
          %{revision: nil}
      end

    {:reply, reply, socket}
  end

  def handle_event("fourteenth_pose", %{"action" => action} = params, socket) do
    current = socket.assigns.fourteenth_pose

    next =
      if socket.assigns.ordinary,
        do: next_pose(current, action, params["room"]),
        else: nil

    if next do
      {:reply, %{ok: true, pose: next}, assign(socket, :fourteenth_pose, next)}
    else
      {:reply, %{ok: false, pose: current}, socket}
    end
  end

  def handle_event("fourteenth_pose", _params, socket),
    do: {:reply, %{ok: false, pose: socket.assigns.fourteenth_pose}, socket}

  def handle_event("fifteenth_rehearsal", %{"action" => action}, socket) do
    current = socket.assigns.fifteenth_rehearsal

    material =
      if socket.assigns.material_role == :tf,
        do: get_in(socket.assigns.material_state || %{}, ["standing"]),
        else: TenthMaterialPanel.current(socket.assigns.material_state)

    result =
      if socket.assigns.ordinary,
        do: FifteenthContraption.advance(current, action, material),
        else: {:error, :pose}

    case result do
      {:ok, next} ->
        {:reply, FifteenthContraption.readback(next, true),
         assign(socket, :fifteenth_rehearsal, next)}

      {:error, _} ->
        {:reply, FifteenthContraption.readback(current, false), socket}
    end
  end

  def handle_event("fifteenth_rehearsal", _, socket),
    do: {:reply, FifteenthContraption.readback(socket.assigns.fifteenth_rehearsal, false), socket}

  def handle_event(event, params, socket)
      when event in [
             "material_prepare",
             "material_rehearse",
             "material_command",
             "material_stage_native",
             "material_furnish_fourteenth"
           ] do
    if socket.assigns.ordinary do
      TenthMaterialPanel.handle_event(event, params, socket)
    else
      {:noreply,
       assign(socket, :material_notice, "Engineering Inspectioning reads the retained material.")}
    end
  end

  def handle_event("fountain_" <> _ = event, params, socket) do
    if socket.assigns.ordinary do
      FountainPanel.handle_event(event, params, socket)
    else
      {:noreply,
       assign(
         socket,
         :fountain_notice,
         "Engineering Inspectioning reads the retained Groundward Standing."
       )}
    end
  end

  def handle_event("gallery_" <> _ = event, params, socket) do
    gallery = HumanApplianceGallery.update(socket.assigns.gallery, event, params)
    {:noreply, assign(socket, :gallery, gallery)}
  end

  @impl true
  def handle_info(
        {:eighteenth_joined, pid},
        %{assigns: %{eighteenth: true, eighteenth_state: state}} = socket
      ) do
    if state, do: send(pid, {:eighteenth_readback, state})
    {:noreply, socket}
  end

  def handle_info(
        {:eighteenth_readback, proposed},
        %{assigns: %{eighteenth: true, eighteenth_state: state}} = socket
      ) do
    if state && proposed.registration == state.registration && proposed.clock > state.clock do
      {:noreply,
       socket
       |> assign(:eighteenth_state, proposed)
       |> push_event("eighteenth_readback", proposed)}
    else
      {:noreply, socket}
    end
  end

  def handle_info(:card_motor_changed, %{assigns: %{cards: cards, arrival_owner: owner}} = socket)
      when is_map(cards) do
    current = current_cards(owner)

    {:noreply,
     if(current["sequence"] >= cards["sequence"],
       do: assign(socket, :cards, current),
       else: socket
     )}
  end

  def handle_info(:tenth_material_changed, socket),
    do: {:noreply, TenthMaterialPanel.refresh(socket)}

  def handle_info(:grounding_changed, socket), do: {:noreply, FountainPanel.refresh(socket)}

  defp regarding_reply(socket, subject, basis, address) do
    with {:ok, grounding} <- Grounding.read(socket.assigns.fountain_owner),
         {:ok, registration} <- SeventeenthBRegarding.resolve(grounding, subject, basis, address) do
      %{registration: registration}
    else
      {:error, reason} -> %{error: Atom.to_string(reason)}
    end
  end

  defp next_pose(current, "read", _), do: current
  defp next_pose(%{phase: :rest} = pose, "pull", _), do: %{pose | phase: :pulled}
  defp next_pose(%{phase: :pulled} = pose, "puff", _), do: %{pose | phase: :within}

  defp next_pose(%{phase: phase} = pose, "select", room)
       when phase in [:within, :rooming, :pocketing] and room in @rooms,
       do: %{pose | phase: :rooming, room: room}

  defp next_pose(%{phase: :rooming, room: room} = pose, "poof", room),
    do: %{pose | phase: :pocketing}

  defp next_pose(%{phase: phase} = pose, "return", _)
       when phase in [:rooming, :pocketing],
       do: %{pose | phase: :within, room: nil}

  defp next_pose(_pose, _action, _room), do: nil

  defp geometry_register(nil), do: nil

  defp geometry_register(data) do
    Jason.encode!(%{
      handoff: %{table_to_tube: data["handoff"]["path"], platform: data["platform"]["path"]},
      platform: data["platform"],
      foot_turn: data["turning"]["footing"],
      frame_turn: data["turning"]["framing"],
      seam: data["optics"]["seam"],
      outbearing: data["optics"]["outbearing"],
      measures: data["measures"],
      optics: data["optics"]["eyes"]
    })
  end

  defp responsive_state(card_state, role) do
    original = ResponsiveApproach.initial()
    saved = get_in(card_state || %{}, ["native", CardMotor.side(role)])

    if is_map(saved) do
      for {key, default} <- original, into: %{} do
        value = Map.get(saved, Atom.to_string(key), default)

        value =
          case {key, value} do
            {:pointer, %{"cob" => cob, "tip" => tip, "extent" => extent}} ->
              %{cob: cob, tip: tip, extent: extent}

            {:return_to, %{"yaw" => yaw, "distance" => distance}} ->
              %{yaw: yaw, distance: distance}

            {:lock, %{"id" => id, "locality" => locality, "bearing" => bearing}} ->
              %{id: id, locality: locality, bearing: bearing}

            _ ->
              value
          end

        {key, value}
      end
    else
      original
    end
  end

  defp current_cards(owner) do
    case Grounding.read(owner) do
      {:ok, %{"cardMotor" => state}} when is_map(state) -> state
      _ -> CardMotor.initial()
    end
  end

  defp elect_shellhouse_square(%{assigns: %{civic_folder: nil}} = socket, index),
    do: assign(socket, :shellhouse_square, index)

  defp elect_shellhouse_square(%{assigns: %{material_role: :ft, cards: cards}} = socket, index) do
    if FurnishingSurface.ordinary?(cards),
      do: apply_card(socket, "ordinary_square", %{"index" => index}),
      else: assign(socket, :shellhouse_square, index)
  end

  defp elect_shellhouse_square(socket, index) do
    posture = Enum.at(["CLASPING", "UN-CLASPING", "COMMON ONWARD", "COMMON ONWARD"], index)

    socket
    |> assign(:shellhouse_square, index)
    |> apply_card("regard_posture", %{"posture" => posture})
  end

  defp ordinary_holding(_socket, %{} = folder), do: {:ok, folder}

  defp ordinary_holding(socket, nil),
    do: ensure_arrival_folder(socket.assigns.arrival_owner, socket.assigns.material_role)

  defp apply_card(socket, operation, data) do
    %{arrival_owner: owner, material_role: role, cards: state, civic_folder: folder} =
      socket.assigns

    result =
      if is_map(folder) do
        Grounding.card_event(
          owner,
          role,
          operation,
          Map.put(data, "expected_holding", folder["id"]),
          state
        )
      else
        if operation in [
             "fashion",
             "select",
             "originate_rooming",
             "open_pocket",
             "take_seat",
             "leave_seat",
             "stage_clasped",
             "take_receiving_purchase",
             "puff_seat",
             "appoint_needle_from",
             "conjoint_voice",
             "conjoint_valve_open",
             "conjoint_reference",
             "surface_text",
             "surface_open"
           ] do
          {:error, "Tap the Glass to recover or initiate your Groundward Holding."}
        else
          CardMotor.command(state, role, operation, data)
        end
      end

    case result do
      {:ok, next} -> assign(socket, cards: next, card_objection: nil)
      {:error, message} -> assign(socket, :card_objection, message)
    end
  end

  defp apply_responsive(%{assigns: %{diorama_reading: "theatre"}} = socket, _, operation, _)
       when operation not in ["arrive", "return"],
       do: socket

  defp apply_responsive(socket, state, "tip-table", values) do
    if socket.assigns.diorama_course &&
         SeatEqualization.read(socket.assigns.cards || %{})["taken"] do
      assign(socket, :responsive, ResponsiveApproach.command(state, "tip-table", values))
    else
      socket
    end
  end

  defp apply_responsive(socket, state, operation, values) do
    next = ResponsiveApproach.command(state, operation, values)

    if socket.assigns.diorama_course do
      if operation in ["arrive", "return"] and next != state do
        result = record_regarding(socket, "Responsive Gallery · " <> operation, state, next)

        if result.assigns.card_objection do
          result
        else
          assign(result, responsive: next, diorama_reading: nil, retained_regarding: nil)
        end
      else
        assign(socket, :responsive, next)
      end
    else
      socket
      |> assign(:responsive, next)
      |> record_regarding("Responsive Gallery · " <> operation, state, next)
    end
  end

  defp record_regarding(%{assigns: %{cards: cards}} = socket, thing, before, next)
       when is_map(cards) and before != next do
    apply_card(socket, "observe", %{
      "thing" => thing,
      "reading" => %{"from" => before, "toward" => next}
    })
  end

  defp record_regarding(socket, _, _, _), do: socket

  defp refresh_cabinet(socket) do
    case Grounding.cabinet(socket.assigns.arrival_owner, socket.assigns.material_role) do
      {:ok, reading} ->
        assign(socket, cabinet: reading, card_objection: nil)

      {:error, _} ->
        assign(socket,
          cabinet: nil,
          card_objection: "Groundward file custody is unavailable here."
        )
    end
  end

  defp current_arrival_folder(owner) do
    case Grounding.read(owner) do
      {:ok, %{"folder" => folder}} -> folder
      _ -> nil
    end
  end

  defp ensure_arrival_folder(owner, role) do
    case Grounding.read(owner) do
      {:ok, %{"folder" => folder}} when is_map(folder) ->
        {:ok, folder}

      {:ok, %{"revision" => revision}} when role == :ft ->
        result =
          Grounding.command(owner, :ft, %{
            "expected" => revision,
            "action" => "ground",
            "scope" => "personal"
          })

        with true <- match?({:ok, _}, result) || result == {:error, :stale},
             folder when is_map(folder) <- current_arrival_folder(owner) do
          {:ok, folder}
        else
          _ -> {:error, :arrival}
        end

      _ ->
        {:error, :arrival}
    end
  end
end
