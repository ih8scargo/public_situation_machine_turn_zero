defmodule PublicSituationMachineTurnZeroWeb.HumanApplianceLive do
  use Phoenix.LiveView, log: false

  alias PublicSituationMachineTurnZero.Grounding

  alias PublicSituationMachineTurnZero.Architecture.{
    CivicInstrument,
    Composition,
    EighteenthFiling,
    FifteenthContraption,
    NinthConjoint,
    ReciprocalRegistration,
    ResponsiveApproach,
    SeventeenthBRegarding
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

    {:ok,
     assign(socket,
       eighteenth: true,
       civic: civic,
       responsive: if(session["responsive"] == true, do: ResponsiveApproach.initial()),
       reciprocal_registration:
         if(session["responsive"] == true, do: ReciprocalRegistration.initial()),
       civic_folder: civic_folder,
       civic_inspection: false,
       civic_card: false,
       civic_regarding: if(civic, do: CivicInstrument.regard("reference")),
       direct_arrival: session["direct_arrival"] == true,
       arrival_owner: session["tenth_machine_owner"],
       toy_box_opening: session["toy_box_opening"] == true,
       eighteenth_topic: topic,
       filing: filing,
       eighteenth_state: if(filing, do: EighteenthFiling.initial(filing)),
       page_title: "YOUR VERY OWN SITUATIONING DOLLHOUSE THEATRE FROM HERE",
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
  def handle_event("civic-puff", _, %{assigns: %{civic: true, toy_box_opening: false}} = socket) do
    case ensure_arrival_folder(socket.assigns.arrival_owner, socket.assigns.material_role) do
      {:ok, folder} -> {:noreply, assign(socket, :civic_folder, folder)}
      _ -> {:noreply, put_flash(socket, :error, "The introductory Holding is unavailable.")}
    end
  end

  def handle_event(
        "civic-inspection",
        _,
        %{assigns: %{civic: true, civic_folder: folder, toy_box_opening: false}} = socket
      )
      when is_map(folder) do
    {:noreply, assign(socket, :civic_inspection, !socket.assigns.civic_inspection)}
  end

  def handle_event(
        "civic-distance",
        %{"election" => election},
        %{assigns: %{civic: true, civic_inspection: true, toy_box_opening: false}} = socket
      )
      when election in ["reference", "approach", "withdraw"] do
    {:noreply, assign(socket, :civic_regarding, CivicInstrument.regard(election))}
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
    {:noreply, assign(socket, :responsive, ResponsiveApproach.command(state, method, data))}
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
    {:noreply, assign(socket, :responsive, ResponsiveApproach.command(state, operation, values))}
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

    {:noreply,
     assign(
       socket,
       :reciprocal_registration,
       ReciprocalRegistration.command(state, command, values)
     )}
  end

  def handle_event("civic-card", _, %{assigns: %{civic: true, toy_box_opening: false}} = socket) do
    {:noreply, assign(socket, :civic_card, !socket.assigns.civic_card)}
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
