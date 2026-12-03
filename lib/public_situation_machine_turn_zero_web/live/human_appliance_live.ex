defmodule PublicSituationMachineTurnZeroWeb.HumanApplianceLive do
  use Phoenix.LiveView, log: false

  alias PublicSituationMachineTurnZero.Architecture.{Composition, NinthConjoint}

  alias PublicSituationMachineTurnZeroWeb.{
    FountainPanel,
    HumanApplianceGallery,
    Layouts,
    TenthMaterialPanel
  }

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
  def handle_params(_params, _uri, socket) do
    {:noreply, assign(socket, material_role: socket.assigns.live_action)}
  end

  @impl true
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

  def handle_event(event, params, socket)
      when event in [
             "material_prepare",
             "material_rehearse",
             "material_command",
             "material_stage_native"
           ] do
    TenthMaterialPanel.handle_event(event, params, socket)
  end

  def handle_event("fountain_" <> _ = event, params, socket),
    do: FountainPanel.handle_event(event, params, socket)

  def handle_event("gallery_" <> _ = event, params, socket) do
    gallery = HumanApplianceGallery.update(socket.assigns.gallery, event, params)
    {:noreply, assign(socket, :gallery, gallery)}
  end

  @impl true
  def handle_info(:tenth_material_changed, socket),
    do: {:noreply, TenthMaterialPanel.refresh(socket)}

  def handle_info(:grounding_changed, socket), do: {:noreply, FountainPanel.refresh(socket)}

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
