defmodule PublicSituationMachineTurnZeroWeb.HistoricalApplianceLive do
  @moduledoc false
  use Phoenix.LiveView, log: false

  alias PublicSituationMachineTurnZero.Grounding

  alias PublicSituationMachineTurnZero.Architecture.{
    Composition,
    FifteenthContraption,
    NinthConjoint,
    SeventeenthBRegarding
  }

  alias PublicSituationMachineTurnZeroWeb.{
    FountainPanel,
    HumanApplianceGallery,
    Layouts,
    TenthMaterialPanel
  }

  @rooms Enum.map(1..8, &"ROOMING/0#{&1}")

  @impl true
  def mount(_params, session, socket) do
    snapshot =
      case Composition.fetch() do
        {:ok, snapshot} -> snapshot
        {:error, :fixture_unavailable} -> nil
      end

    socket =
      assign(socket,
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
  def handle_params(params, uri, socket) do
    ordinary =
      String.trim_trailing(URI.parse(uri).path, "/") in [
        "/machine/engineering/history",
        "/machine/engineering/history/tf"
      ]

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
end
