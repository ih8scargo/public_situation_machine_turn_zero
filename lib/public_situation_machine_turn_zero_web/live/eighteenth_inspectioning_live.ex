defmodule PublicSituationMachineTurnZeroWeb.EighteenthInspectioningLive do
  @moduledoc false
  use Phoenix.LiveView, log: false

  alias PublicSituationMachineTurnZero.Grounding
  alias PublicSituationMachineTurnZero.Architecture.EighteenthFiling
  alias PublicSituationMachineTurnZeroWeb.{EighteenthTheatre, Layouts}

  @impl true
  def mount(params, session, socket) do
    owner = session["tenth_machine_owner"]
    topic = "eighteenth-regarding:" <> owner

    filing =
      case EighteenthFiling.fetch() do
        {:ok, record} -> record
        {:error, :filing_unavailable} -> nil
      end

    toy_box = session["toy_box_opening"] == true || params["toy_box"] == "1"

    if connected?(socket) do
      Phoenix.PubSub.subscribe(PublicSituationMachineTurnZero.PubSub, topic)

      Phoenix.PubSub.broadcast_from(
        PublicSituationMachineTurnZero.PubSub,
        self(),
        topic,
        {:eighteenth_joined, self()}
      )
    end

    {:ok,
     assign(socket,
       eighteenth: true,
       filing: filing,
       eighteenth_state: if(filing, do: EighteenthFiling.initial(filing)),
       eighteenth_topic: topic,
       toy_box_opening: toy_box,
       civic: session["civic_instrument"] == true,
       direct_arrival: session["direct_arrival"] == true,
       cards: session["cards"] == true,
       arrival_owner: owner,
       build: session["appliance_build"],
       material_role: socket.assigns.live_action,
       page_title: "Eighteenth Engineering Inspectioning"
     )}
  end

  @impl true
  def handle_event(
        "arrival-puff",
        _,
        %{assigns: %{direct_arrival: true, toy_box_opening: false}} = socket
      ) do
    case Grounding.open_personal(socket.assigns.arrival_owner, socket.assigns.material_role) do
      {:ok, folder} ->
        {:reply, %{folder: folder["id"]}, socket}

      {:error, _} ->
        {:reply,
         %{error: "The introductory Holding is unavailable. Try PUFFING again from HERE."},
         socket}
    end
  end

  def handle_event(
        "card-toy-regarding",
        %{"action" => action, "from" => from, "toward" => toward},
        %{assigns: %{cards: true, toy_box_opening: true}} = socket
      )
      when action in ["taken", "groundward", "return"] and is_number(from) and is_number(toward) and
             from >= 300 and from <= 1000 and toward >= 300 and toward <= 1000 do
    owner = socket.assigns.arrival_owner
    %{folder: folder, cards: cards} = Grounding.diorama_standing(owner)

    if folder do
      Grounding.card_event(
        owner,
        socket.assigns.material_role,
        "observe",
        %{
          "expected_holding" => folder["id"],
          "thing" => "HERE Square Tab · " <> action,
          "reading" => %{
            "from" => from,
            "toward" => toward,
            "unit" => "aperture drawing ordinate"
          }
        },
        cards
      )
    end

    {:noreply, socket}
  end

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

  def handle_event(_, _, socket),
    do: {:reply, %{error: "The inaugural Eighteenth remains read-only."}, socket}

  @impl true
  def handle_info({:eighteenth_joined, pid}, socket) do
    if socket.assigns.eighteenth_state,
      do: send(pid, {:eighteenth_readback, socket.assigns.eighteenth_state})

    {:noreply, socket}
  end

  def handle_info({:eighteenth_readback, proposed}, socket) do
    state = socket.assigns.eighteenth_state

    if state && proposed.registration == state.registration && proposed.clock > state.clock do
      {:noreply,
       socket
       |> assign(:eighteenth_state, proposed)
       |> push_event("eighteenth_readback", proposed)}
    else
      {:noreply, socket}
    end
  end
end
