defmodule PublicSituationMachineTurnZeroWeb.MachineCompositionLive do
  use PublicSituationMachineTurnZeroWeb, :live_view

  alias PublicSituationMachineTurnZero.Architecture.Composition

  @impl true
  def mount(_params, _session, socket) do
    role = socket.assigns.live_action

    snapshot =
      case Composition.fetch() do
        {:ok, snapshot} -> snapshot
        {:error, :fixture_unavailable} -> nil
      end

    title = if role == :ft, do: "FT · ZERO TOWARD NINE", else: "TF · NINE TOWARD ZERO"

    {:ok, assign(socket, snapshot: snapshot, role: role, page_title: title)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} active_locality={:workshop} show_navigation={false}>
      <main class="mx-auto max-w-[96rem] px-4 py-6 sm:px-8">
        <header class="mb-4 flex flex-wrap items-end justify-between gap-3">
          <div>
            <p class="text-xs font-medium tracking-widest">PUBLIC-SITUATION-MACHINE-</p>
            <h1 class="text-2xl font-semibold sm:text-3xl">
              Conjoint Machine · read-only Inspectioning
            </h1>
          </div>
          <.link
            navigate={if(@role == :ft, do: "/workshop/conjoint/tf", else: "/workshop/conjoint/ft")}
            class="underline underline-offset-4"
          >
            {if(@role == :ft, do: "Open TF · NINE TOWARD ZERO", else: "Open FT · ZERO TOWARD NINE")}
          </.link>
        </header>
        <div
          :if={@snapshot}
          id="machine-composition"
          phx-hook="MachineComposition"
          phx-update="ignore"
          data-role={@role}
          data-snapshot={Jason.encode!(@snapshot)}
        >
          <p role="status">Opening the registered Machine…</p>
        </div>
        <p :if={is_nil(@snapshot)} id="composition-unavailable" role="alert">
          The pinned Inspectioning fixture is unavailable in this Repo.
        </p>
      </main>
    </Layouts.app>
    """
  end

  @impl true
  def handle_event("confirm_readback", _, socket) do
    case Composition.fetch() do
      {:ok, %{"revision" => revision, "material" => material}} ->
        {:reply, %{revision: revision, held: material["held"], receipt: material["receipt"]},
         socket}

      {:error, :fixture_unavailable} ->
        {:reply, %{revision: nil}, socket}
    end
  end
end
