defmodule PublicSituationMachineTurnZeroWeb.MachineCompositionLive do
  use Phoenix.LiveView, log: false

  alias PublicSituationMachineTurnZero.Architecture.{Composition, NinthConjoint}
  alias PublicSituationMachineTurnZeroWeb.Layouts

  @impl true
  def mount(params, session, socket) do
    role = socket.assigns.live_action

    snapshot =
      case Composition.fetch() do
        {:ok, snapshot} -> snapshot
        {:error, :fixture_unavailable} -> nil
      end

    title = if role == :ft, do: "FT · ZERO TOWARD NINE", else: "TF · NINE TOWARD ZERO"

    owner = if params["pretend"] == "1", do: session["ninth_conjoint_owner"]
    if owner && connected?(socket), do: NinthConjoint.subscribe(owner)
    trial = trial_readback(owner)

    {:ok,
     assign(socket,
       snapshot: snapshot,
       role: role,
       page_title: title,
       trial_owner: owner,
       trial: trial,
       trial_geometry: if(trial, do: NinthConjoint.geometry()),
       trial_notice: nil
     )}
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
              {if(@trial,
                do: "Conjoint Machine · Fieldside PRETEND",
                else: "Conjoint Machine · read-only Inspectioning"
              )}
            </h1>
          </div>
          <.link
            navigate={paired_path(@role, @trial)}
            class="underline underline-offset-4"
          >
            {if(@role == :ft, do: "Open TF · NINE TOWARD ZERO", else: "Open FT · ZERO TOWARD NINE")}
          </.link>
        </header>
        <.fieldside_trial
          :if={@trial}
          trial={@trial}
          role={@role}
          geometry={@trial_geometry}
          connected={connected?(@socket)}
          notice={@trial_notice}
        />
        <div
          :if={@snapshot}
          id="machine-composition"
          phx-hook="MachineComposition"
          phx-update="ignore"
          data-role={@role}
          data-snapshot={Jason.encode!(@snapshot)}
          data-ninth-fieldside={if(@trial, do: "chair")}
          data-ninth-handoff={handoff_paths(@trial_geometry)}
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

  attr :trial, :map, required: true
  attr :role, :atom, required: true
  attr :geometry, :any, required: true
  attr :connected, :boolean, required: true
  attr :notice, :any, required: true

  defp fieldside_trial(assigns) do
    assigns =
      assign(assigns,
        prospect: assigns.trial["draft"],
        material: assigns.trial["standing"] || assigns.trial["draft"]
      )

    ~H"""
    <section
      id="ninth-conjoint-standing"
      phx-hook="NinthConjoint"
      data-revision={@trial["revision"]}
      data-phase={@trial["phase"]}
      data-connected={to_string(@connected)}
      data-state={Jason.encode!(@trial)}
      class="mb-4 rounded-lg border border-zinc-300 bg-zinc-50 p-4 text-zinc-900"
      aria-label="Conjoint Fieldside Standing"
    >
      <div class="flex flex-wrap items-start justify-between gap-4">
        <div aria-live="polite">
          <h2 class="font-semibold">Fieldside Standing</h2>
          <p id="ninth-conjoint-phase" class="mt-1 text-sm">
            {phase_reading(@role, @trial["phase"])}
          </p>
          <p :if={@material} id="ninth-conjoint-words" class="mt-2 font-medium">
            {@material["text"]}
          </p>
          <p :if={@material} class="text-sm">
            {@material["fieldside"]["name"]} · HERE HERE {@material["fieldside"]["hereHere"]}
          </p>
        </div>
        <label
          :if={@role == :ft && @trial["phase"] in ["available", "cancelled"]}
          class="text-sm font-medium"
        >
          Carry the ordinary prospective TERM
          <input
            id="ninth-conjoint-file"
            type="file"
            accept=".json,application/json"
            class="block max-w-72 text-sm"
          />
        </label>
        <div :if={@role == :ft && @prospect} class="flex flex-wrap gap-2">
          <button
            :for={{action, label} <- actions(@trial["phase"])}
            id={"ninth-conjoint-" <> action}
            type="button"
            phx-click="ninth_command"
            phx-value-action={action}
            phx-value-expected={@trial["revision"]}
            phx-value-term={@prospect["term"]}
            phx-value-material={@prospect["material"]}
            class="rounded-md border border-zinc-400 px-3 py-1.5 text-sm font-semibold hover:bg-zinc-200"
          >
            {label}
          </button>
        </div>
      </div>
      <p :if={@notice} id="ninth-conjoint-notice" role="status" class="mt-2 text-sm">
        {@notice}
      </p>
      <details :if={@material || @geometry} id="ninth-conjoint-proof" class="mt-3 text-sm">
        <summary class="cursor-pointer font-medium">Regard the continuing Relationings</summary>
        <dl :if={@material} class="mt-2 grid gap-x-5 gap-y-1 sm:grid-cols-[max-content_1fr]">
          <dt>TERM</dt><dd>{@material["term"]} · authored revision {@material["revision"]}</dd>
          <dt>TURN</dt><dd>{@material["turn"]}</dd>
          <dt>Road B</dt>
          <dd>
            {inspect(@material["road"]["index"])} · {number(@material["road"]["length"])} extents
          </dd>
          <dt>Particular Stringing</dt>
          <dd>
            {number(@material["placement"]["developed"])} developed extents in the PRETEND chart
          </dd>
          <dt>Chaining</dt><dd>Reservation FOR Standing through SEVENTH</dd>
          <dt>ZEROETH</dt><dd>THIS OUR CURRENT LOCAL MOMENT · reciprocal THERE/HERE</dd>
          <dt :if={@trial["standing"]}>Physical passage</dt>
          <dd :if={@trial["standing"]}>
            Native Seat Pan · station {@trial["standing"]["physicalPassage"]["station"]} · {@trial[
              "standing"
            ]["physicalPassage"]["margin"]}
          </dd>
        </dl>
        <p :if={@geometry} class="mt-2">
          TWO Cross · THREE Table · FOUR Crossing. Inspectable Table-to-Tube PRETEND.
        </p>
        <p :if={@geometry} class="mt-1">
          Departure {inspect(@geometry["handoff"]["departure"]["point"])} ·
          bend {number(@geometry["handoff"]["bend"]["degrees"])}° ·
          receiver {inspect(@geometry["handoff"]["receiving"]["point"])}
        </p>
        <p :if={@geometry} class="mt-1">
          Little Platform {inspect(@geometry["platform"]["span"])} extents ·
          receiving profile {inspect(Enum.map(@geometry["handoff"]["profile"], &number/1))} ·
          installed fit YELLOW
        </p>
      </details>
    </section>
    """
  end

  defp handoff_paths(nil), do: nil

  defp handoff_paths(geometry) do
    Jason.encode!(%{
      table_to_tube: geometry["handoff"]["path"],
      platform: geometry["platform"]["path"]
    })
  end

  @impl true
  def handle_event("ninth_command", command, socket) do
    case NinthConjoint.command(socket.assigns.trial_owner, socket.assigns.role, command) do
      {:ok, record} ->
        {:noreply, assign(socket, trial: NinthConjoint.readback(record), trial_notice: nil)}

      {:error, reason} ->
        {:noreply, assign(socket, trial_notice: refusal(reason))}
    end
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

  @impl true
  def handle_info(:ninth_conjoint_changed, socket) do
    {:noreply, assign(socket, trial: trial_readback(socket.assigns.trial_owner))}
  end

  defp trial_readback(nil), do: nil

  defp trial_readback(owner) do
    case NinthConjoint.fetch(owner) do
      {:ok, record} -> NinthConjoint.readback(record)
      {:error, _reason} -> nil
    end
  end

  defp paired_path(role, trial) do
    other = if role == :ft, do: "/workshop/conjoint/tf", else: "/workshop/conjoint/ft"
    if trial, do: other <> "?pretend=1", else: other
  end

  defp actions("staging"), do: [{"confirm", "Confirm HERE HERE"}, {"cancel", "Cancel prospect"}]

  defp actions("confirmed"),
    do: [{"qualify", "Qualify PRETEND RE-STEP"}, {"cancel", "Cancel prospect"}]

  defp actions(_phase), do: []

  defp phase_reading(:ft, "staging"), do: "TWO · STAGING FOR STANDING"
  defp phase_reading(:ft, "confirmed"), do: "TWO · Confirmed prospective appointment"
  defp phase_reading(:ft, "qualified"), do: "Qualified PRETEND Standing · COB RE-ZIPPERING"

  defp phase_reading(:tf, phase) when phase in ["staging", "confirmed"],
    do: "Prospective Regarding · Standing awaits qualified PRETEND RE-STEP"

  defp phase_reading(:tf, "qualified"),
    do: "FIVE · Reciprocal Regarding of the same qualified PRETEND Standing"

  defp phase_reading(_role, "cancelled"),
    do: "Prospect withdrawn · available for further Fashioning"

  defp phase_reading(_role, _phase), do: "Available for an ordinary Fieldside prospect"

  defp refusal(:stale), do: "Refused stale authoritative revision. Regard the current Standing."
  defp refusal(:unauthorized), do: "Refused outside the FT authoring office."
  defp refusal(:source), do: "Refused unrelated source, placement or material measure."
  defp refusal(:unrelated), do: "Refused an unrelated TERM or material identity."
  defp refusal(:phase), do: "Refused outside the appointed phase."

  defp number(value) when is_number(value), do: :erlang.float_to_binary(value * 1.0, decimals: 6)
  defp number(_), do: "YELLOW"
end
