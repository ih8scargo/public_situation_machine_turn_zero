defmodule PublicSituationMachineTurnZeroWeb.AtRestLive do
  use PublicSituationMachineTurnZeroWeb, :live_view

  alias PublicSituationMachineTurnZero.Architecture.{AtRestScene, CardMotor, TheatreStanding}
  alias PublicSituationMachineTurnZero.Grounding

  @impl true
  def mount(
        _params,
        %{
          "appliance_presentation" => "thirtieth-at-rest",
          "appliance_build" => build,
          "tenth_machine_owner" => owner
        },
        socket
      ) do
    started = System.monotonic_time()
    scene = AtRestScene.read()
    elapsed = System.convert_time_unit(System.monotonic_time() - started, :native, :microsecond)

    if connected?(socket) do
      :ok = Grounding.subscribe(owner)
      :ok = Grounding.subscribe_cards(owner)
    end

    socket =
      assign(socket,
        page_title: "The Public Situation Machine · AT REST",
        build: build,
        owner: owner,
        scene: scene,
        scene_json: Jason.encode!(scene),
        scene_read_us: elapsed,
        sources: Map.new(scene.things, &{&1.id, &1}),
        scope: Base.url_encode64(:crypto.strong_rand_bytes(12), padding: false),
        address: nil,
        context: nil,
        disclosure: "hover"
      )
      |> refresh_context()

    {:ok, socket}
  end

  def mount(_params, _session, socket), do: {:ok, redirect(socket, to: "/machine")}

  @impl true
  def handle_event("at-rest-context", params, socket) when is_map(params) do
    address = params["restore"]

    socket =
      if is_nil(socket.assigns.address) and Map.has_key?(socket.assigns.sources, address) do
        assign(socket, :address, address)
      else
        socket
      end
      |> refresh_context()

    {:reply, %{context: socket.assigns.context}, socket}
  end

  def handle_event("at-rest-regard", %{"address" => address}, socket) when is_binary(address) do
    if Map.has_key?(socket.assigns.sources, address) do
      socket = socket |> assign(:address, address) |> refresh_context()
      {:reply, %{context: socket.assigns.context}, socket}
    else
      {:reply, %{refusal: "No registered Thing at this address."}, socket}
    end
  end

  def handle_event("at-rest-disclosure", %{"mode" => mode}, socket)
      when mode in ~w(off hover all) do
    {:noreply, assign(socket, :disclosure, mode)}
  end

  def handle_event(_event, _params, socket), do: {:noreply, socket}

  @impl true
  def handle_info(change, socket) when change in [:grounding_changed, :card_motor_changed] do
    previous = socket.assigns.context
    socket = refresh_context(socket)

    if previous == socket.assigns.context do
      {:noreply, socket}
    else
      {:noreply, push_event(socket, "at-rest:context", socket.assigns.context)}
    end
  end

  defp refresh_context(socket) do
    %{owner: owner, sources: sources, address: address, context: previous} = socket.assigns
    {:ok, standing} = Grounding.read(owner)
    cards = standing["cardMotor"] || CardMotor.initial()
    current = TheatreStanding.current_turn(cards)

    readback = %{
      revision: standing["revision"],
      holding: is_map(standing["folder"]),
      sequence: cards["sequence"],
      turn: (current && current["index"]) || 0,
      material_present: is_map(cards["piece"])
    }

    elected =
      case Map.get(sources, address) do
        nil -> nil
        thing -> Map.take(thing, [:id, :source, :standing, :origin, :registration])
      end

    # The read-only packet is scoped by the LiveView's signed owner session.
    # Its receiver revision never grants a receiver or a material operation.
    packet = %{
      scope: socket.assigns.scope,
      geometry_revision: socket.assigns.scene.geometry_revision,
      receiver_revision: [standing["scope"], readback.revision, readback.sequence, address],
      frame: socket.assigns.scene.frame,
      selected: elected,
      standing: readback
    }

    context =
      case previous do
        %{generation: generation} ->
          if Map.delete(previous, :generation) == packet,
            do: previous,
            else: Map.put(packet, :generation, generation + 1)

        nil ->
          Map.put(packet, :generation, 0)
      end

    assign(socket, context: context, standing: readback)
  end
end
