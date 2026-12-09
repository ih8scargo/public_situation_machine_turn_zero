defmodule PublicSituationMachineTurnZeroWeb.HumanApplianceLive do
  use Phoenix.LiveView, log: false

  alias PublicSituationMachineTurnZero.Grounding
  alias PublicSituationMachineTurnZero.Grounding.SteeringAccount

  alias PublicSituationMachineTurnZero.Architecture.{
    CageCensus,
    CardMotor,
    SeatEqualization,
    SensoryRegarding,
    CivicInstrument,
    EighteenthFiling,
    FiniteRibbonClosure,
    FurnishingSurface,
    InauguralComingAboard,
    OrdinaryContext,
    OriginatingStanding,
    StandingLandinging,
    ReciprocalRegistration,
    ResponsiveApproach,
    SeventhStaging,
    TheatreMotor,
    UpstandingRegarding,
    VolumetricStanding
  }

  alias PublicSituationMachineTurnZeroWeb.{CivicInstrumentView, Layouts}

  @impl true
  def mount(_params, %{"appliance_presentation" => "eighteenth"} = session, socket) do
    filing =
      case EighteenthFiling.fetch() do
        {:ok, record} -> record
        {:error, :filing_unavailable} -> nil
      end

    civic = session["civic_instrument"] == true
    owner = session["tenth_machine_owner"]
    standing = Grounding.diorama_standing(owner)
    cards = session["cards"] == true
    card_state = if cards, do: standing.cards
    if cards and connected?(socket), do: Grounding.subscribe_cards(owner)

    integration =
      session["integration_course"] == true && session["diorama_course"] == true &&
        session["responsive"] == true && FurnishingSurface.ordinary?(card_state)

    seventh =
      integration ||
        (session["seventh_course"] == true && session["sixth_course"] == true &&
           session["diorama_course"] == true && FurnishingSurface.ordinary?(card_state))

    {:ok,
     assign(socket,
       civic: civic,
       integration: integration,
       originating_mode: integration && session["originating_course"] == true,
       originating_reading: nil,
       inaugural_door_election: nil,
       inaugural_rooming_token: Ecto.UUID.generate(),
       ordinary_context: nil,
       ordinary_resource: nil,
       resource_folder: nil,
       resource_path: [],
       resource_objection: nil,
       ordinary_reference_full: false,
       responsive:
         if(session["responsive"] == true,
           do: restore_responsive(card_state, socket.assigns.live_action)
         ),
       reciprocal_registration:
         if(session["responsive"] == true, do: ReciprocalRegistration.initial()),
       civic_folder: standing.folder,
       diorama_course: session["diorama_course"] == true,
       inaugural_mode:
         (integration || session["inaugural_course"] == true) && session["diorama_course"] == true &&
           socket.assigns.live_action == :ft && FurnishingSurface.ordinary?(card_state),
       fifth_mode:
         integration || (session["fifth_course"] == true && session["diorama_course"] == true),
       fifth_regarding: UpstandingRegarding.initial(),
       sixth_mode:
         integration || (session["sixth_course"] == true && session["diorama_course"] == true),
       finite_probe: nil,
       seventh_mode: seventh,
       sounding_mode: seventh && (integration || session["sounding_course"] == true),
       sensory_state: SensoryRegarding.initial(),
       cage_summary: if(seventh, do: CageCensus.summary()),
       cage_addresses: if(seventh, do: CageCensus.address_ids(), else: []),
       cage_cell: if(seventh, do: CageCensus.resolve([0, 0, 0])),
       steering_account: nil,
       inaugural_progress: 0,
       inaugural_prospect: nil,
       inaugural_lock: nil,
       cob_ready: false,
       diorama_reading: nil,
       theatre_face: nil,
       shellhouse_square: 0,
       common_onward: false,
       frozen_regarding: nil,
       here_open: false,
       retained_regarding: nil,
       diorama_turn_index: nil,
       cabinet: nil,
       cards: card_state,
       card_objection: nil,
       civic_inspection: false,
       civic_card: false,
       civic_regarding: if(civic, do: CivicInstrument.regard("reference")),
       arrival_owner: session["tenth_machine_owner"],
       profile_name: session["steward_profile_name"],
       filing: filing,
       page_title:
         if(cards,
           do: "YOUR VERY OWN COMPUTATORIUM FROM HERE.",
           else: "YOUR VERY OWN SITUATIONING DOLLHOUSE THEATRE FROM HERE"
         ),
       build: session["appliance_build"],
       material_role: socket.assigns.live_action
     )
     |> prepare_ordinary()}
  end

  @impl true
  def handle_event(event, data, socket) do
    case operation_event(event, data, socket) do
      {:noreply, socket} -> {:noreply, prepare_ordinary(socket)}
      {:reply, reply, socket} -> {:reply, reply, prepare_ordinary(socket)}
    end
  end

  defp operation_event(
         "civic-puff",
         _,
         %{assigns: %{inaugural_mode: true, cards: cards}} = socket
       ) do
    case InauguralComingAboard.phase(cards) do
      "rest" ->
        {:noreply, inaugural_seat(socket)}

      phase when phase in ["return", "confirmed"] ->
        {:noreply, apply_card(socket, "puff_seat", %{})}

      _ ->
        {:noreply, socket}
    end
  end

  defp operation_event("ordinary-aboard", _, %{assigns: %{inaugural_mode: true}} = socket),
    do: {:noreply, socket}

  defp operation_event(
         "upstanding",
         %{"action" => action} = data,
         %{assigns: %{fifth_mode: true, civic_folder: %{}} = assigns} = socket
       ) do
    source = OrdinaryContext.upstanding_source(assigns)
    next = UpstandingRegarding.apply(source, socket.assigns.fifth_regarding, action, data)
    socket = assign(socket, :fifth_regarding, next)

    socket =
      if socket.assigns.sounding_mode &&
           (action == "return" || (action == "gauge" && next.value == 0)) do
        update(socket, :sensory_state, &SensoryRegarding.elect(&1, nil, "release", %{}))
      else
        socket
      end

    {:noreply, socket}
  end

  defp operation_event("upstanding-gauge", %{"gauge" => %{} = data}, socket),
    do: operation_event("upstanding", Map.put(data, "action", "gauge"), socket)

  defp operation_event("upstanding", _, socket), do: {:noreply, socket}

  defp operation_event(
         "cage-address",
         %{"cage" => %{"address" => address}},
         %{assigns: %{seventh_mode: true}} = socket
       ) do
    case CageCensus.resolve(address) do
      nil -> {:noreply, socket}
      cell -> {:noreply, assign(socket, :cage_cell, cell)}
    end
  end

  defp operation_event("cage-address", _, socket), do: {:noreply, socket}

  defp operation_event(
         "sounding-attention",
         %{"target" => target, "revision" => revision},
         %{assigns: %{sounding_mode: true, civic_folder: %{}, material_role: :ft}} = socket
       ),
       do:
         {:noreply,
          apply_card(socket, "sounding_attention", %{"target" => target, "revision" => revision})}

  defp operation_event("sounding-attention", _, socket), do: {:noreply, socket}

  defp operation_event(
         "sounding-affordance",
         %{"action" => action} = data,
         %{
           assigns:
             %{sounding_mode: true, civic_folder: %{"id" => folder}, material_role: :ft} = assigns
         } = socket
       ) do
    case Grounding.diorama_standing(assigns.arrival_owner) do
      %{folder: %{"id" => ^folder}, cards: cards} ->
        {_, reading} = operation_read(cards, assigns)

        fields = if is_map(data["sensory"]), do: Map.merge(data, data["sensory"]), else: data
        state = SensoryRegarding.elect(assigns.sensory_state, reading, action, fields)

        appointing_profile = action == "profile" && state.last["status"] == "appointed"

        socket =
          if appointing_profile do
            profile =
              Map.take(fields, ~w(hz level))
              |> Map.put("turn", reading["context"]["from"])
              |> Map.put("draft", reading["context"]["draftDigest"])

            apply_card(socket, "sounding_profile", profile)
          else
            socket
          end

        state =
          if appointing_profile && socket.assigns.card_objection do
            %{
              assigns.sensory_state
              | last: %{
                  "office" => "Sounding profile",
                  "status" => "refused",
                  "refusal" => socket.assigns.card_objection
                }
            }
          else
            state
          end

        {:noreply, assign(socket, :sensory_state, state)}

      _ ->
        {:noreply, assign(socket, :sensory_state, SensoryRegarding.initial())}
    end
  end

  defp operation_event(
         "sounding-affordance",
         %{"action" => "still"},
         %{assigns: %{sounding_mode: true}} = socket
       ) do
    state = socket.assigns.sensory_state
    {:noreply, assign(socket, :sensory_state, %{state | still: !state.still})}
  end

  defp operation_event("sounding-affordance", _, socket), do: {:noreply, socket}

  defp operation_event(
         "finite-closure",
         %{"token" => token, "station" => station},
         %{assigns: %{sixth_mode: true, civic_folder: %{"id" => folder}} = assigns} = socket
       ) do
    outcome =
      case Grounding.diorama_standing(assigns.arrival_owner) do
        %{folder: %{"id" => ^folder}, cards: cards} ->
          FiniteRibbonClosure.probe(finite_closure(cards, assigns), token, station)

        _ ->
          {:error, "Recover the appointed Holding before checking the finite purchase."}
      end

    {:noreply, assign(socket, :finite_probe, {token, outcome})}
  end

  defp operation_event("finite-closure", _, socket), do: {:noreply, socket}

  defp operation_event(
         "originating-regard",
         _,
         %{assigns: %{originating_mode: true, civic_folder: %{}, cards: cards}} = socket
       ) do
    if SeatEqualization.read(cards)["taken"] do
      if socket.assigns.originating_reading do
        {:noreply, assign(socket, :originating_reading, nil)}
      else
        reading = OriginatingStanding.read()
        {:noreply, assign(socket, :originating_reading, reading)}
      end
    else
      {:noreply, socket}
    end
  end

  defp operation_event(
         "originating-hold",
         _,
         %{assigns: %{originating_mode: true, originating_reading: nil}} = socket
       ),
       do: operation_event("originating-regard", %{}, socket)

  defp operation_event("originating-hold", _, socket), do: {:noreply, socket}

  defp operation_event(
         "originating-stage-sweep",
         %{"token" => token} = data,
         %{
           assigns: %{
             originating_mode: true,
             material_role: :ft,
             ordinary_context: %{view: %{middle: %{cross: center}}}
           }
         } =
           socket
       )
       when is_binary(token) do
    if InauguralComingAboard.cross_origin?(data["from"], center) &&
         InauguralComingAboard.downward?(data["from"], data["toward"]) &&
         SeventhStaging.id(SeventhStaging.current(socket.assigns.cards)) == data["staging"] do
      operation_event(
        "card-motor",
        %{"operation" => "surface_open", "token" => token, "staging" => data["staging"]},
        socket
      )
    else
      {:noreply, socket}
    end
  end

  defp operation_event("originating-stage-sweep", _, socket), do: {:noreply, socket}

  defp operation_event(
         "originating-rooming-close",
         %{"token" => token} = data,
         %{
           assigns: %{
             originating_mode: true,
             material_role: :ft,
             civic_folder: %{},
             cards: cards,
             responsive: responsive
           }
         } = socket
       )
       when is_binary(token) do
    qualified =
      data["input"] == "control" ||
        (InauguralComingAboard.upper_rooming_origin?(data["from"]) &&
           InauguralComingAboard.downward?(data["from"], data["toward"]))

    if qualified && OriginatingStanding.rooming_token(cards, responsive) == token do
      operation_event("responsive", %{"operation" => "return"}, socket)
    else
      {:noreply, socket}
    end
  end

  defp operation_event("originating-rooming-close", _, socket), do: {:noreply, socket}

  defp operation_event("ordinary-reference-full", _, %{assigns: %{integration: true}} = socket),
    do: {:noreply, update(socket, :ordinary_reference_full, &(!&1))}

  defp operation_event(
         "ordinary-resource",
         %{"action" => action, "id" => id},
         %{
           assigns:
             %{integration: true, material_role: :ft, civic_folder: %{"id" => root}} = assigns
         } = socket
       )
       when action in ["folder", "read"] and is_binary(id) do
    path = assigns.resource_path

    {path, selected} =
      case action do
        "read" ->
          {path, id}

        "folder" ->
          if id in path or id == root do
            {if(id == root, do: [], else: Enum.take_while(path, &(&1 != id)) ++ [id]), nil}
          else
            {path ++ [id], nil}
          end
      end

    result =
      if length(path) <= 4 do
        Grounding.ordinary_resources(assigns.arrival_owner, root, path, selected, 0)
      else
        {:error, :resource}
      end

    case result do
      {:ok, folder, resource} ->
        {:noreply,
         assign(socket,
           resource_folder: folder,
           resource_path: path,
           ordinary_resource: resource,
           resource_objection: nil
         )}

      {:error, :resource} ->
        {:noreply,
         assign(
           socket,
           :resource_objection,
           "This resource requires its exact authorized originating folder and a readable document."
         )}
    end
  end

  defp operation_event(
         "steering-snapshot",
         params,
         %{assigns: %{fifth_mode: true, civic_folder: %{"id" => folder}}} = socket
       ) do
    assigns = socket.assigns

    outcome =
      with {:ok, identity, cards} <- Grounding.steering_snapshot(assigns.arrival_owner, folder) do
        {reading, seated_section} =
          if assigns.ordinary_context do
            {middle, sensory} = OrdinaryContext.operation(cards, assigns)

            reading =
              (middle.upstanding || %{})
              |> Map.put("closure", middle.finite_closure)
              |> Map.put("seventh", %{
                "reference" => middle.seventh_reference,
                "cages" => assigns.cage_summary
              })
              |> Map.put("sensory", sensory)
              |> Map.put("twoArrows", %{
                "prospective" => middle.two_arrows,
                "acquired" => middle.acquired_two_arrows
              })
              |> Map.put(
                "headTail",
                OrdinaryContext.selected_registration(middle, assigns.cage_cell)
              )
              |> Map.put(
                "ordinaryContext",
                OrdinaryContext.account(
                  cards,
                  assigns,
                  middle,
                  snapshot_resource(assigns, folder, identity["turn"]),
                  inaugural_presentation(%{assigns | cards: cards})
                )
              )

            {reading, middle.seated_section}
          else
            {legacy_snapshot(cards, assigns), nil}
          end

        case params["format"] do
          "contemporary" ->
            reading =
              if assigns.originating_mode do
                proposal = FurnishingSurface.ordinary_proposal(cards)

                Map.put(reading || %{}, "originatingStanding", %{
                  "frames" => OriginatingStanding.read(),
                  "table" => OriginatingStanding.table(cards, proposal),
                  "volumes" =>
                    VolumetricStanding.read(cards, proposal, %{
                      upstanding: reading,
                      seated_section: seated_section,
                      two_arrows: get_in(reading, ["twoArrows", "prospective"])
                    })
                })
              else
                reading
              end

            SteeringAccount.snapshot(
              socket,
              identity,
              reading,
              "primary",
              SteeringAccount.contemporary_schema()
            )

          _ ->
            SteeringAccount.snapshot(socket, identity, reading, "primary")
        end
      end

    {:noreply, assign(socket, :steering_account, {:snapshot, outcome})}
  end

  defp operation_event(
         "steering-restore",
         %{"steering" => documents},
         %{assigns: %{fifth_mode: true, profile_name: name, civic_folder: %{"id" => folder}}} =
           socket
       )
       when is_binary(name) do
    canonical =
      Map.new(documents, fn
        {key, value} when is_binary(value) -> {key, String.replace(value, "\r\n", "\n")}
        pair -> pair
      end)

    outcome =
      with {:ok, identity} <- Grounding.steering_identity(socket.assigns.arrival_owner, folder) do
        SteeringAccount.restore(socket, identity, canonical, canonical["location"])
      end

    {:noreply, assign(socket, :steering_account, {:return, outcome})}
  end

  defp operation_event("steering-restore", _, socket),
    do:
      {:noreply,
       assign(
         socket,
         :steering_account,
         {:return, {:error, "Authenticate to the appointed Holding before Groundward Return."}}
       )}

  defp operation_event("inaugural", %{"action" => action} = data, socket),
    do: {:noreply, inaugural_event(socket, action, data)}

  defp operation_event(
         "civic-puff",
         %{"action" => "sweep"},
         %{assigns: %{diorama_course: true, civic_folder: nil, cob_ready: false}} = socket
       ),
       do: {:noreply, socket}

  defp operation_event(
         "civic-puff",
         _,
         %{assigns: %{diorama_course: true, civic_folder: nil, cob_ready: false}} = socket
       ),
       do: {:noreply, assign(socket, :cob_ready, true)}

  defp operation_event(
         "ordinary-aboard",
         _,
         %{assigns: %{diorama_course: true, civic_folder: nil, material_role: :ft}} = socket
       ) do
    owner = socket.assigns.arrival_owner

    with {:ok, folder} <- Grounding.open_personal(owner, :ft),
         {:ok, cards} <-
           Grounding.card_event(
             owner,
             :ft,
             "ordinary_aboard",
             %{"expected_holding" => folder["id"]},
             socket.assigns.cards
           ) do
      {:noreply,
       assign(socket,
         civic_folder: folder,
         cards: cards,
         responsive: restore_responsive(cards, :ft),
         card_objection: nil
       )}
    else
      _ ->
        {:noreply, assign(socket, :card_objection, "The introductory Holding is unavailable.")}
    end
  end

  defp operation_event("ordinary-aboard", _, socket), do: {:noreply, socket}

  defp operation_event(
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
           responsive: restore_responsive(cards, socket.assigns.live_action),
           card_objection: nil
         )}

      {:error, reason} ->
        {:noreply, assign(socket, :card_objection, reason)}
    end
  end

  defp operation_event("diorama-develop", _, socket), do: {:noreply, socket}

  defp operation_event(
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

  defp operation_event("diorama-reading", %{"office" => office}, socket)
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

      socket = assign(socket, :frozen_regarding, nil)
      {:noreply, if(reading == "cabinet", do: refresh_cabinet(socket), else: socket)}
    else
      {:noreply, socket}
    end
  end

  defp operation_event(
         "shellhouse-square",
         %{"index" => index},
         %{assigns: %{diorama_course: true, frozen_regarding: nil}} = socket
       )
       when is_binary(index) do
    case Integer.parse(index) do
      {n, ""} when n in 0..3 ->
        {:noreply, elect_shellhouse_square(socket, n)}

      _ ->
        {:noreply, socket}
    end
  end

  defp operation_event(
         "shellhouse-opening",
         _,
         %{assigns: %{diorama_course: true, civic_folder: nil, here_open: open}} = socket
       ) do
    socket = assign(socket, :here_open, !open)
    {:noreply, if(open, do: socket, else: push_event(socket, "shellhouse:groundward", %{}))}
  end

  defp operation_event(
         "ordinary-station",
         %{"station" => %{"count" => choice} = data},
         %{assigns: %{diorama_reading: "understage", material_role: :ft, civic_folder: %{}}} =
           socket
       )
       when is_binary(choice) do
    count =
      case Integer.parse(choice) do
        {number, ""} -> number
        _ -> nil
      end

    {:noreply, apply_card(socket, "ordinary_station", Map.put(data, "count", count))}
  end

  defp operation_event("ordinary-station", _, socket), do: {:noreply, socket}

  defp operation_event(
         "ordinary-image",
         data,
         %{
           assigns: %{
             diorama_course: true,
             material_role: :ft,
             civic_folder: %{},
             responsive: %{locality: "ROOMING/01"}
           }
         } = socket
       ) do
    {:noreply, apply_card(socket, "ordinary_image", data)}
  end

  defp operation_event("ordinary-image", _, socket), do: {:noreply, socket}

  defp operation_event(
         "ordinary-regarding",
         %{"action" => _, "occasion" => _} = data,
         %{
           assigns: %{
             material_role: :ft,
             diorama_course: true,
             diorama_reading: nil,
             frozen_regarding: nil,
             civic_folder: %{},
             responsive: %{locality: "ROOMING/01"} = approach
           }
         } = socket
       ) do
    along =
      case data["along"] do
        step when step in [-1, "-1"] -> -1
        step when step in [1, "1"] -> 1
        _ -> 0
      end

    pivot = if is_number(data["pivot"]), do: data["pivot"], else: approach.human_pivot
    index = if is_binary(data["index"]), do: Integer.parse(data["index"]), else: nil

    index =
      case index do
        {n, ""} -> n
        _ -> nil
      end

    view = %{
      "bearing" => approach.yaw,
      "scale" => approach.distance,
      "monitor" => approach.seated_plane
    }

    {:noreply,
     apply_card(
       socket,
       "ordinary_regarding",
       Map.merge(data, %{"along" => along, "pivot" => pivot, "index" => index, "view" => view})
     )}
  end

  defp operation_event("ordinary-regarding", _, socket), do: {:noreply, socket}

  defp operation_event(
         "ordinary-common-onward",
         _,
         %{assigns: %{diorama_course: true, civic_folder: %{}, cards: cards}} = socket
       ) do
    if cards["ordinary_aboard"] do
      {:noreply, assign(socket, :common_onward, !socket.assigns.common_onward)}
    else
      {:noreply, socket}
    end
  end

  defp operation_event(
         "ordinary-frozen-regarding",
         %{"slot" => slot},
         %{assigns: %{diorama_course: true, civic_folder: %{}, cards: cards}} = socket
       )
       when slot in ["five", "two", "current"] do
    frozen = FurnishingSurface.read(cards)["regardings"] || %{}

    if cards["ordinary_aboard"] && (slot == "current" || Map.has_key?(frozen, slot)) do
      {:noreply, assign(socket, :frozen_regarding, if(slot != "current", do: slot))}
    else
      {:noreply, socket}
    end
  end

  defp operation_event(
         "ordinary-text",
         %{"inscription" => %{"text" => text}, "turn" => turn},
         %{
           assigns: %{
             diorama_course: true,
             material_role: :ft,
             frozen_regarding: nil,
             civic_folder: %{},
             responsive: %{locality: "ROOMING/01"}
           }
         } = socket
       ) do
    {:noreply, apply_card(socket, "ordinary_text", %{"text" => text, "turn" => turn})}
  end

  defp operation_event(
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
      cards = Grounding.diorama_standing(owner).cards

      {:noreply,
       socket
       |> assign(
         civic_folder: folder,
         cards: cards,
         responsive: restore_responsive(cards, socket.assigns.live_action)
       )
       |> refresh_cabinet()}
    else
      _ ->
        {:noreply,
         assign(socket, :card_objection, "The receiving Groundward Holding is unavailable.")}
    end
  end

  defp operation_event(
         "diorama-cabinet",
         %{"action" => "outing", "reference" => reference} = params,
         %{
           assigns: %{
             diorama_reading: "cabinet",
             civic_folder: %{"id" => folder},
             cabinet: %{} = cabinet
           }
         } = socket
       ) do
    with true <-
           Enum.any?(
             cabinet.mouthing,
             &(&1.direction == "TOWARD HERE" && &1.file["reference"] == reference)
           ) do
      {operation, values} = ResponsiveApproach.control(params["regarding"], %{})
      approach = ResponsiveApproach.command(socket.assigns.responsive, operation, values)
      face = socket.assigns.theatre_face || CardMotor.side(socket.assigns.material_role)

      reading =
        Grounding.outing_projection(
          socket.assigns.arrival_owner,
          folder,
          reference,
          face,
          approach.yaw
        )

      {:noreply,
       assign(socket,
         responsive: approach,
         cabinet: Map.put(cabinet, :outing, {reference, reading})
       )}
    else
      _ -> {:noreply, socket}
    end
  end

  defp operation_event(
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

  defp operation_event("diorama-cabinet", _, socket), do: {:noreply, socket}

  defp operation_event(
         "civic-puff",
         _,
         %{assigns: %{diorama_course: true, civic_folder: folder, material_role: :ft}} = socket
       )
       when is_map(folder),
       do: {:noreply, apply_card(socket, "puff_seat", %{})}

  defp operation_event("civic-puff", _, %{assigns: %{civic: true}} = socket) do
    case Grounding.open_personal(socket.assigns.arrival_owner, socket.assigns.material_role) do
      {:ok, folder} ->
        socket = assign(socket, :civic_folder, folder)

        {:noreply,
         record_regarding(socket, "Bug-Eyed Glass", nil, %{"standing" => "FROM WITHIN"})}

      _ ->
        {:noreply, put_flash(socket, :error, "The introductory Holding is unavailable.")}
    end
  end

  defp operation_event("card-purchase", %{"thing" => thing}, %{assigns: %{cards: cards}} = socket)
       when is_map(cards) and thing in ["cross", "waist", "eye", "apron", "tunnel"] do
    {:noreply,
     apply_card(socket, "observe", %{
       "thing" => "Direct purchase · " <> thing,
       "reading" => %{"standing" => "taken up", "consequential" => false}
     })}
  end

  defp operation_event("card-motor", %{"operation" => operation}, socket)
       when operation in ~w(inaugural_seat inaugural_within inaugural_rooming inaugural_rooming_close inaugural_confirm),
       do: {:noreply, socket}

  defp operation_event(
         "card-motor",
         %{"operation" => operation},
         %{assigns: %{frozen_regarding: frozen}} = socket
       )
       when is_binary(frozen) and operation in ["surface_open", "ordinary_square"],
       do: {:noreply, socket}

  defp operation_event(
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

    values =
      cond do
        operation == "surface_open" && FurnishingSurface.ordinary?(cards) ->
          Map.merge(values, %{
            "bearing" => ordinary_bearing(socket.assigns),
            "regarding" => socket.assigns.responsive,
            "ordinary_source" =>
              if(socket.assigns.ordinary_resource,
                do: %{
                  "descriptor" => socket.assigns.ordinary_resource,
                  "path" => socket.assigns.resource_path
                }
              )
          })

        operation == "ordinary_square" && FurnishingSurface.ordinary?(cards) ->
          Map.put(values, "bearing", ordinary_bearing(socket.assigns))

        operation == "stage_seventh" ->
          Map.put(values, "regarding", socket.assigns.responsive)

        true ->
          values
      end

    {:noreply, apply_card(socket, operation, values)}
  end

  defp operation_event("harbor-tail", %{"tail" => data}, socket) when is_map(data),
    do: {:noreply, apply_card(socket, "reappoint_harbor_tail", data)}

  defp operation_event(
         "theatre-face",
         %{"face" => face},
         %{assigns: %{diorama_reading: "theatre"}} = socket
       )
       when face in ["A", "B"],
       do: {:noreply, assign(socket, :theatre_face, face)}

  defp operation_event(
         "diorama-rooming",
         %{"rooming" => %{"name" => name}},
         %{assigns: %{diorama_course: true, responsive: %{locality: "ROOMING/01"}}} = socket
       ) do
    {:noreply, apply_card(socket, "originate_rooming", %{"name" => name, "door" => "ROOMING/01"})}
  end

  defp operation_event(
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

  defp operation_event(
         "surface-text",
         %{"voice" => %{"text" => text, "turn" => turn}},
         %{assigns: %{diorama_reading: "theatre"}} = socket
       ),
       do: {:noreply, apply_card(socket, "surface_text", %{"text" => text, "turn" => turn})}

  defp operation_event(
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

  defp operation_event(
         "conjoint-voice",
         %{"voice" => %{"text" => text}},
         %{assigns: %{diorama_reading: "theatre"}} = socket
       ),
       do: {:noreply, apply_card(socket, "conjoint_voice", %{"text" => text})}

  defp operation_event(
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

  defp operation_event(
         "theatre-logic",
         %{"logic" => logic},
         %{assigns: %{diorama_reading: "theatre"}} = socket
       ),
       do: {:noreply, apply_card(socket, "theatre_rule", logic)}

  defp operation_event(
         "fashion-sheet",
         %{"sheet" => values},
         %{assigns: %{diorama_reading: "theatre"}} = socket
       ),
       do: {:noreply, apply_card(socket, "sheet_fashion", values)}

  defp operation_event(
         "return-sheet",
         values,
         %{assigns: %{diorama_reading: "theatre"}} = socket
       ),
       do: {:noreply, apply_card(socket, "sheet_return", values)}

  defp operation_event(
         "card-rooming",
         %{"rooming" => rooming},
         %{assigns: %{cards: cards}} = socket
       )
       when is_map(cards) and not socket.assigns.diorama_course do
    {:noreply, apply_card(socket, "originate_rooming", rooming)}
  end

  defp operation_event(
         "card-particularize",
         %{"purchase" => purchase},
         %{assigns: %{cards: cards}} = socket
       )
       when is_map(cards) do
    {:noreply, apply_card(socket, "particularize", purchase)}
  end

  defp operation_event(
         "card-fashion",
         %{"inscription" => %{"text" => text}},
         %{assigns: %{cards: cards}} = socket
       )
       when is_map(cards) and not socket.assigns.diorama_course do
    {:noreply, apply_card(socket, "fashion", %{"text" => text})}
  end

  defp operation_event(
         "civic-inspection",
         _,
         %{assigns: %{diorama_course: false, civic: true, civic_folder: folder}} = socket
       )
       when is_map(folder) do
    prior = socket.assigns.civic_inspection

    {:noreply,
     socket
     |> assign(:civic_inspection, !prior)
     |> record_regarding("Monitor Inspectioning", prior, !prior)}
  end

  defp operation_event(
         "civic-distance",
         %{"election" => election},
         %{assigns: %{diorama_course: false, civic: true, civic_inspection: true}} = socket
       )
       when election in ["reference", "approach", "withdraw"] do
    prior = socket.assigns.civic_regarding
    next = CivicInstrument.regard(election)

    {:noreply,
     socket
     |> assign(:civic_regarding, next)
     |> record_regarding("Human Eye", prior.election, next.election)}
  end

  defp operation_event(
         "civic-restore",
         %{"election" => election, "inspection" => inspection},
         %{assigns: %{diorama_course: false, civic: true, civic_folder: folder}} = socket
       )
       when election in ["reference", "approach", "withdraw"] and is_boolean(inspection) and
              is_map(folder) do
    {:noreply,
     assign(socket,
       civic_inspection: inspection,
       civic_regarding: CivicInstrument.regard(election)
     )}
  end

  defp operation_event(
         "responsive",
         %{"operation" => method} = data,
         %{assigns: %{responsive: state, civic_folder: folder}} = socket
       )
       when is_map(state) and is_map(folder) do
    {:noreply, apply_responsive(socket, state, method, data)}
  end

  defp operation_event(
         "responsive-control",
         %{"operation" => operation} = data,
         %{assigns: %{diorama_course: true, responsive: state, civic_folder: nil}} = socket
       )
       when operation in ["surface-address", "bar-regarding"] do
    {:noreply, assign(socket, :responsive, ResponsiveApproach.command(state, operation, data))}
  end

  defp operation_event(
         "responsive-control",
         %{"operation" => method} = data,
         %{assigns: %{responsive: state, civic_folder: folder}} = socket
       )
       when is_map(state) and is_map(folder) do
    {operation, values} = ResponsiveApproach.control(method, data)
    {:noreply, apply_responsive(socket, state, operation, values)}
  end

  defp operation_event(
         "reciprocal-registration",
         %{"operation" => operation} = data,
         %{
           assigns: %{diorama_course: false, reciprocal_registration: state, civic_folder: folder}
         } =
           socket
       )
       when is_map(state) and is_map(folder) do
    {command, values} = ReciprocalRegistration.control(operation, data)
    next = ReciprocalRegistration.command(state, command, values)

    {:noreply,
     socket
     |> assign(:reciprocal_registration, next)
     |> record_regarding("Reciprocal Diorama · " <> command, state, next)}
  end

  defp operation_event(
         "civic-card",
         _,
         %{assigns: %{diorama_course: false, civic: true}} = socket
       ) do
    prior = socket.assigns.civic_card

    {:noreply,
     socket
     |> assign(:civic_card, !prior)
     |> record_regarding("RAIL LINE Reservationing", prior, !prior)}
  end

  defp operation_event(_, _, %{assigns: %{diorama_course: true}} = socket),
    do: {:reply, %{error: "This Standing affords no such Operationing."}, socket}

  defp operation_event(_, _, %{assigns: %{civic: true}} = socket),
    do:
      {:reply, %{error: "Civic Inspectioning carries no material acquisition or RE-STEP."},
       socket}

  @impl true
  def handle_info(:card_motor_changed, %{assigns: %{cards: cards, arrival_owner: owner}} = socket)
      when is_map(cards) do
    current = Grounding.diorama_standing(owner).cards

    {:noreply,
     if(current["sequence"] >= cards["sequence"],
       do: socket |> assign(:cards, current) |> prepare_ordinary(),
       else: socket
     )}
  end

  defp prepare_ordinary(%{assigns: %{integration: true} = assigns} = socket) do
    context =
      if FurnishingSurface.ordinary?(assigns.cards),
        do:
          OrdinaryContext.prepare(
            assigns.ordinary_context,
            assigns,
            inaugural_presentation(assigns)
          )

    assign(socket, :ordinary_context, context)
  end

  defp prepare_ordinary(socket), do: socket

  defp operation_read(cards, %{ordinary_context: %{}} = assigns),
    do: OrdinaryContext.operation(cards, assigns)

  defp operation_read(cards, assigns) do
    middle = finite_middle(cards, assigns)
    {middle, sensory_read(cards, assigns, middle)}
  end

  defp snapshot_resource(%{ordinary_resource: %{"id" => id}} = assigns, folder, turn) do
    case Grounding.ordinary_resources(
           assigns.arrival_owner,
           folder,
           assigns.resource_path,
           id,
           turn
         ) do
      {:ok, _, resource} -> resource
      _ -> nil
    end
  end

  defp snapshot_resource(_, _, _), do: nil

  defp legacy_snapshot(cards, assigns) do
    reading =
      cards
      |> UpstandingRegarding.source(assigns.responsive)
      |> UpstandingRegarding.read(assigns.fifth_regarding)

    reading =
      if assigns.sixth_mode do
        middle = finite_middle(cards, assigns)
        reading = Map.put(reading || %{}, "closure", middle.finite_closure)

        reading =
          if assigns.seventh_mode do
            Map.put(reading, "seventh", %{
              "reference" => middle.seventh_reference,
              "cages" => assigns.cage_summary
            })
          else
            reading
          end

        if assigns.sounding_mode,
          do: Map.put(reading, "sensory", sensory_read(cards, assigns, middle)),
          else: reading
      else
        reading
      end

    reading
  end

  defp sensory_read(cards, assigns, middle) do
    SensoryRegarding.read(
      cards,
      middle.seventh_reference,
      middle.upstanding,
      assigns.cage_summary,
      assigns.cage_cell,
      assigns.sensory_state
    )
  end

  defp ordinary_bearing(%{seventh_mode: true}), do: nil
  defp ordinary_bearing(%{responsive: approach}), do: approach.yaw

  defp finite_closure(cards, %{ordinary_context: %{}} = assigns) do
    {middle, _sensory} = OrdinaryContext.operation(cards, assigns)
    middle.finite_closure
  end

  defp finite_closure(cards, assigns), do: finite_middle(cards, assigns).finite_closure

  defp finite_middle(cards, assigns) do
    approach =
      assigns.responsive
      |> Map.put(:fifth_regarding, assigns.fifth_regarding)
      |> Map.put(:finite_closure, true)
      |> Map.put(:seventh_reference, assigns.seventh_mode)

    StandingLandinging.read(cards, approach, FurnishingSurface.ordinary_proposal(cards), "A")
  end

  defp restore_responsive(cards, role),
    do: ResponsiveApproach.restore(get_in(cards, ["native", CardMotor.side(role)]))

  defp inaugural_presentation(%{inaugural_mode: false}), do: nil

  defp inaugural_presentation(assigns) do
    case InauguralComingAboard.phase(assigns.cards) do
      "return" ->
        nil

      "confirmed" ->
        standing = assigns.cards["inaugural_coming_aboard"]

        %{
          phase: "confirmed",
          rooming: nil,
          door: standing["evidence"]["door"],
          progress: 0,
          prospect: standing["evidence"],
          token: nil,
          authored: standing["authored"] == true
        }

      phase ->
        rooming = InauguralComingAboard.elected_rooming(assigns.cards)

        phase =
          cond do
            assigns.inaugural_lock -> "locked"
            rooming -> "rooming"
            true -> phase
          end

        %{
          phase: phase,
          door:
            (assigns.inaugural_door_election && assigns.inaugural_door_election.door) ||
              (rooming && rooming["id"]) || InauguralComingAboard.prepared(),
          election: assigns.inaugural_door_election,
          rooming_token:
            if(assigns.originating_mode && rooming, do: assigns.inaugural_rooming_token),
          door_direction: InauguralComingAboard.swirl_direction(assigns.cards),
          rooming: rooming,
          authored: false,
          progress: if(phase == "seated", do: assigns.inaugural_progress, else: 0),
          prospect:
            if(rooming && get_in(assigns.inaugural_prospect, ["door"]) == rooming["id"],
              do: assigns.inaugural_prospect
            ),
          token: assigns.inaugural_lock && assigns.inaugural_lock.token
        }
    end
  end

  defp inaugural_seat(socket) do
    case Grounding.open_personal(socket.assigns.arrival_owner, :ft) do
      {:ok, folder} ->
        socket |> assign(:civic_folder, folder) |> apply_card("inaugural_seat", %{})

      _ ->
        assign(socket, :card_objection, "The introductory Holding is unavailable.")
    end
  end

  defp inaugural_event(%{assigns: %{inaugural_mode: false}} = socket, _, _), do: socket

  defp inaugural_event(socket, action, data) do
    course = inaugural_presentation(socket.assigns)
    if course, do: inaugural_action(socket, course, action, data), else: socket
  end

  defp inaugural_action(
         %{assigns: %{originating_mode: true}} = socket,
         %{phase: "seated"},
         action,
         %{"samples" => samples}
       )
       when action in ["swirl", "swirl-finish"] do
    signed = InauguralComingAboard.signed_swirl(samples, StandingLandinging.aperture_origin())

    cond do
      action == "swirl" ->
        assign(socket, :inaugural_progress, abs(signed))

      abs(signed) == 1 ->
        apply_card(socket, "inaugural_within", %{"direction" => if(signed < 0, do: -1, else: 1)})

      true ->
        assign(socket, :inaugural_progress, 0)
    end
  end

  defp inaugural_action(socket, %{phase: "rest"}, "touch", _), do: inaugural_seat(socket)

  defp inaugural_action(socket, %{phase: "seated"}, action, %{"samples" => samples})
       when action in ["swirl", "swirl-finish"] do
    progress = InauguralComingAboard.swirl(samples, StandingLandinging.aperture_origin())

    if action == "swirl-finish" && progress == 1 do
      apply_card(socket, "inaugural_within", %{})
    else
      assign(socket, :inaugural_progress, if(action == "swirl", do: progress, else: 0))
    end
  end

  defp inaugural_action(socket, %{phase: "seated"}, "swirl-keyboard", _),
    do: apply_card(socket, "inaugural_within", %{})

  defp inaugural_action(socket, %{phase: phase, prospect: prospect}, "roundabout", %{
         "delta" => delta
       })
       when phase in ["within", "rooming"] do
    approach =
      ResponsiveApproach.command(socket.assigns.responsive, "roundabout", %{"delta" => delta})

    socket = assign(socket, :responsive, approach)

    case prospect do
      %{"door" => door, "pocket" => id, "address" => address} ->
        inaugural_prospect(socket, door, id, address)

      nil ->
        socket
    end
  end

  defp inaugural_action(
         %{assigns: %{originating_mode: true}} = socket,
         %{phase: phase},
         "door",
         %{"id" => id}
       )
       when phase in ["within", "rooming"] do
    if ResponsiveApproach.rooming(id) do
      assign(socket, inaugural_door_election: %{door: id, token: Ecto.UUID.generate()})
    else
      socket
    end
  end

  defp inaugural_action(
         %{assigns: %{originating_mode: true}} = socket,
         %{phase: phase, election: %{door: id, token: token}},
         "open-door",
         %{"id" => id, "token" => token, "from" => from, "toward" => toward}
       )
       when phase in ["within", "rooming"] do
    doors = socket.assigns.ordinary_context.view.middle.inaugural.doors

    with %{path: path} <- Enum.find(doors, &(&1.id == id)),
         true <- InauguralComingAboard.door_origin?(path, from),
         true <- InauguralComingAboard.upward?(from, toward) do
      inaugural_open_rooming(socket, id)
    else
      _ -> socket
    end
  end

  defp inaugural_action(
         %{assigns: %{originating_mode: true}} = socket,
         %{phase: phase, election: %{door: id, token: token}},
         "open-door-keyboard",
         %{"id" => id, "token" => token}
       )
       when phase in ["within", "rooming"],
       do: inaugural_open_rooming(socket, id)

  defp inaugural_action(
         %{assigns: %{originating_mode: true}} = socket,
         %{phase: phase, rooming_token: token},
         "close-rooming",
         %{"token" => token, "from" => from, "toward" => toward}
       )
       when phase in ["rooming", "locked"] and is_binary(token) do
    if InauguralComingAboard.upper_rooming_origin?(from) &&
         InauguralComingAboard.downward?(from, toward),
       do: inaugural_close_rooming(socket),
       else: socket
  end

  defp inaugural_action(
         %{assigns: %{originating_mode: true}} = socket,
         %{phase: phase, rooming_token: token},
         "close-rooming-keyboard",
         %{"token" => token}
       )
       when phase in ["rooming", "locked"] and is_binary(token),
       do: inaugural_close_rooming(socket)

  defp inaugural_action(
         %{assigns: %{originating_mode: false}} = socket,
         %{phase: phase},
         "door",
         %{"id" => id}
       )
       when phase in ["within", "rooming", "locked"] do
    inaugural_open_rooming(socket, id)
  end

  defp inaugural_action(socket, %{phase: "rooming", door: door}, "pocket", %{"id" => id}),
    do: inaugural_prospect(socket, door, id, [0, 0])

  defp inaugural_action(
         socket,
         %{phase: "rooming", door: door, prospect: %{"pocket" => id}} = course,
         "there",
         %{"point" => point}
       ) do
    %{responsive: approach, cards: cards} = socket.assigns
    proposal = FurnishingSurface.ordinary_proposal(cards, approach.yaw)

    model =
      StandingLandinging.read(cards, Map.put(approach, :inaugural_course, course), proposal, "A")

    case InauguralComingAboard.ordinate(model.inaugural.selection.chart, point) do
      {:ok, address} ->
        inaugural_prospect(socket, door, id, address)

      :error ->
        assign(
          socket,
          :card_objection,
          "This projected address falls outside the inherited signed TWO footprint."
        )
    end
  end

  defp inaugural_action(
         socket,
         %{phase: "rooming", prospect: %{} = prospect, election: nil},
         "cross",
         _
       ),
       do:
         assign(socket,
           inaugural_lock: %{token: Ecto.UUID.generate(), prospect: prospect},
           card_objection: nil
         )

  defp inaugural_action(socket, %{phase: "locked"}, "cross", _),
    do: assign(socket, inaugural_lock: nil, card_objection: nil)

  defp inaugural_action(socket, %{phase: "locked", token: token}, "confirm", %{
         "token" => token,
         "from" => from,
         "toward" => toward
       }) do
    origin_aligned =
      !socket.assigns.originating_mode ||
        InauguralComingAboard.cross_origin?(
          from,
          socket.assigns.ordinary_context.view.middle.inaugural.selection.center
        )

    if origin_aligned && InauguralComingAboard.downward?(from, toward) do
      inaugural_confirmation(socket)
    else
      socket
    end
  end

  defp inaugural_action(socket, %{phase: "locked", token: token}, "confirm-keyboard", %{
         "token" => token
       }),
       do: inaugural_confirmation(socket)

  defp inaugural_action(socket, _, _, _), do: socket

  defp inaugural_open_rooming(socket, id) do
    approach = ResponsiveApproach.command(socket.assigns.responsive, "elect", %{"id" => id})

    if approach.selected == id do
      result = apply_card(socket, "inaugural_rooming", %{"door" => id})

      if get_in(InauguralComingAboard.elected_rooming(result.assigns.cards), ["id"]) == id do
        result =
          assign(result,
            responsive: approach,
            inaugural_prospect: nil,
            inaugural_lock: nil,
            inaugural_door_election: nil,
            inaugural_rooming_token: Ecto.UUID.generate()
          )

        case InauguralComingAboard.pockets(id) do
          [pocket | _] ->
            inaugural_prospect(result, id, pocket["key"], [0, 0])

          [] ->
            result
        end
      else
        result
      end
    else
      socket
    end
  end

  defp inaugural_close_rooming(socket) do
    result = apply_card(socket, "inaugural_rooming_close", %{})

    if is_nil(InauguralComingAboard.elected_rooming(result.assigns.cards)) do
      approach = %{result.assigns.responsive | selected: nil}

      assign(result,
        responsive: approach,
        inaugural_prospect: nil,
        inaugural_lock: nil,
        inaugural_door_election: nil,
        inaugural_rooming_token: Ecto.UUID.generate()
      )
    else
      result
    end
  end

  defp inaugural_confirmation(socket) do
    result =
      apply_card(socket, "inaugural_confirm", %{"lock" => socket.assigns.inaugural_lock.prospect})

    if InauguralComingAboard.phase(result.assigns.cards) == "confirmed" do
      assign(result,
        responsive: restore_responsive(result.assigns.cards, :ft),
        inaugural_lock: nil
      )
    else
      result
    end
  end

  defp inaugural_prospect(socket, door, id, address) do
    case InauguralComingAboard.prospect(door, id, address, socket.assigns.responsive) do
      {:ok, prospect} -> assign(socket, inaugural_prospect: prospect, card_objection: nil)
      {:error, reason} -> assign(socket, card_objection: reason)
    end
  end

  defp elect_shellhouse_square(%{assigns: %{civic_folder: nil}} = socket, index),
    do: assign(socket, :shellhouse_square, index)

  defp elect_shellhouse_square(%{assigns: %{material_role: :ft, cards: cards}} = socket, index) do
    if FurnishingSurface.ordinary?(cards),
      do:
        apply_card(socket, "ordinary_square", %{
          "index" => index,
          "bearing" => ordinary_bearing(socket.assigns)
        }),
      else: assign(socket, :shellhouse_square, index)
  end

  defp elect_shellhouse_square(socket, index), do: assign(socket, :shellhouse_square, index)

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
             "inspect_whole_framing",
             "appoint_harbor_mouthing",
             "reappoint_harbor_tail",
             "leave_seat",
             "stage_clasped",
             "take_receiving_purchase",
             "puff_seat",
             "stage_seventh",
             "elect_horn_tunneling",
             "release_horn_tunneling",
             "release_seventh",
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
      {:ok, %{"ordinary_aboard" => true} = next} when operation == "surface_open" ->
        responsive = socket.assigns.responsive
        bearing = restore_responsive(next, :ft).yaw
        assign(socket, cards: next, card_objection: nil, responsive: %{responsive | yaw: bearing})

      {:ok, next} ->
        assign(socket, cards: next, card_objection: nil)

      {:error, message} ->
        assign(socket, :card_objection, message)
    end
  end

  defp apply_responsive(%{assigns: %{diorama_reading: "theatre"}} = socket, _, operation, _)
       when operation not in ["arrive", "return", "seated-plane"],
       do: socket

  defp apply_responsive(
         %{assigns: %{diorama_course: true, material_role: :ft}} = socket,
         state,
         "seated-plane",
         values
       ) do
    if SeatEqualization.read(socket.assigns.cards)["taken"] do
      next = ResponsiveApproach.command(state, "seated-plane", values)
      result = record_regarding(socket, "Responsive Gallery · seated plane", state, next)
      if result.assigns.card_objection, do: result, else: assign(result, :responsive, next)
    else
      socket
    end
  end

  defp apply_responsive(socket, _, "seated-plane", _), do: socket

  defp apply_responsive(
         %{assigns: %{fifth_regarding: %{active: token}}} = socket,
         _,
         "tip-table",
         _
       )
       when is_binary(token) do
    state = %{
      socket.assigns.fifth_regarding
      | refusal: "Return from the PINNING before using the independent Table handle."
    }

    assign(socket, :fifth_regarding, state)
  end

  defp apply_responsive(socket, state, operation, values)
       when operation in ["tip-table", "pivot-human", "bar-regarding", "surface-address"] do
    if socket.assigns.diorama_course &&
         SeatEqualization.read(socket.assigns.cards || %{})["taken"] do
      next = ResponsiveApproach.command(state, operation, values)
      socket = assign(socket, :responsive, next)

      if socket.assigns.sounding_mode && operation == "bar-regarding" && next.bar_scan == 0 do
        update(socket, :sensory_state, &SensoryRegarding.elect(&1, nil, "release", %{}))
      else
        socket
      end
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
end
