defmodule PublicSituationMachineTurnZeroWeb.TenthInspectioningLive do
  use PublicSituationMachineTurnZeroWeb, :live_view

  alias PublicSituationMachineTurnZero.Architecture.InauguralInspectioning

  @impl true
  def mount(_params, session, socket) do
    owner = session["tenth_machine_owner"]

    {:ok,
     assign(socket,
       page_title: "Inaugural Inspectioning",
       owner: owner,
       witness: fetch(owner),
       notice: nil
     )}
  end

  @impl true
  def handle_event("inspection-request", %{"work" => work, "expected" => expected}, socket) do
    apply_inspection_command(socket, expected, &InauguralInspectioning.request(&1, work))
  end

  def handle_event("inspection-execute", %{"expected" => expected}, socket) do
    apply_inspection_command(socket, expected, &InauguralInspectioning.inspect_inherited/1)
  end

  def handle_event("inspection-execute-morphology", %{"expected" => expected}, socket) do
    apply_inspection_command(socket, expected, &InauguralInspectioning.inspect_morphologies/1)
  end

  def handle_event(
        "inspection-override",
        %{"work" => work, "reference" => reference, "expected" => expected},
        socket
      ) do
    apply_inspection_command(socket, expected, fn state ->
      InauguralInspectioning.inscribe_fixture_override(
        state,
        work,
        reference,
        :appointed_fixture_human
      )
    end)
  end

  def handle_event(_event, _params, socket), do: {:noreply, socket}

  @impl true
  def render(assigns) do
    assigns = assign(assigns, decision: assigns.witness && assigns.witness["decision"])

    ~H"""
    <Layouts.app flash={@flash} active_locality={:workshop} show_navigation={false}>
      <main id="inaugural-inspectioning" class="mx-auto max-w-3xl space-y-6 px-5 py-8">
        <header>
          <.link
            href="/machine/engineering/history#machine-gallery"
            class="text-sm underline underline-offset-4"
          >
            Return to the Engineering Gallery
          </.link>
          <h1 class="mt-4 text-3xl font-semibold">Inaugural Inspectioning</h1>
          <p class="mt-2 max-w-prose text-sm">
            Exercise a disposable constitutional gate for one commissioned artifice. Requests and overrides here are PRETEND. System security, access permissions, production and material custody keep their own authority.
          </p>
        </header>

        <p :if={is_nil(@witness)} id="inspection-unavailable" role="alert">
          The private disposable Inspectioning session is unavailable. Return to the standing Machine entrance and reopen this Gallery locality.
        </p>
        <section
          :if={@witness}
          id="inspection-witness"
          data-revision={@witness["revision"]}
          class="space-y-5"
          aria-label="Inaugural Inspectioning witness"
        >
          <div class="flex flex-wrap gap-2" aria-label="Disposable requests">
            <button
              :for={
                {work, label} <- [
                  {"commission", "Request PRETEND commissioning"},
                  {"labor", "Request PRETEND laboring"},
                  {"incoming", "Request incoming Correspondencing Mobs commissioning"},
                  {"external", "Test the external Observationing boundary"}
                ]
              }
              type="button"
              id={"inspection-request-" <> work}
              phx-click="inspection-request"
              phx-value-work={work}
              phx-value-expected={@witness["revision"]}
              class="rounded border border-current/50 px-3 py-2 text-sm hover:bg-current/5"
            >
              {label}
            </button>
          </div>
          <section
            :if={@decision}
            id="inspection-decision"
            data-standing={@decision["standing"]}
            data-inspection={@decision["inspection_standing"]}
            aria-live="polite"
            class="border border-current/20 p-4"
          >
            <h2 class="font-semibold">
              {if(@decision["standing"] == "objection",
                do: "Constitutional objection",
                else: "PRETEND continuation available"
              )}
            </h2>
            <dl class="mt-3 grid grid-cols-1 gap-2 text-sm sm:grid-cols-[10rem_minmax(0,1fr)]">
              <dt>Requested laboring</dt>
              <dd>{@decision["laboring"]}</dd>
              <dt>Requirement</dt>
              <dd>{@decision["reference"]}</dd>
              <dt>Required evidence</dt>
              <dd>{@decision["required_evidence"]}</dd>
              <dt>Inspectioning Standing</dt>
              <dd>{@decision["inspection_standing"]}</dd>
              <dt :if={@decision["work"] == "incoming"}>IA-01 sources</dt>
              <dd :if={@decision["work"] == "incoming"} id="inspection-incoming-inherited">
                {@decision["inherited_standing"]}
              </dd>
              <dt :if={@decision["work"] == "incoming"}>IA-03 Morphological Inspectioning</dt>
              <dd :if={@decision["work"] == "incoming"} id="inspection-incoming-morphology">
                {@decision["morphological_standing"]}
              </dd>
              <dt>Lawful continuation</dt>
              <dd>{@decision["continuation"]}</dd>
            </dl>
            <button
              :if={@decision["overrideable"]}
              id="inspection-fixture-override"
              type="button"
              phx-click="inspection-override"
              phx-value-work={@decision["work"]}
              phx-value-reference={@decision["reference"]}
              phx-value-expected={@witness["revision"]}
              class="mt-4 rounded border border-current/50 px-3 py-2 text-sm hover:bg-current/5"
            >
              Inscribe the PRETEND Human override for this request
            </button>
          </section>
          <section aria-labelledby="inspection-evidence-title" class="space-y-3">
            <h2 id="inspection-evidence-title" class="font-semibold">Required source evidence</h2>
            <button
              type="button"
              id="inspection-execute"
              phx-click="inspection-execute"
              phx-value-expected={@witness["revision"]}
              class="rounded border border-current/50 px-3 py-2 text-sm hover:bg-current/5"
            >
              Execute the exact inherited source checks
            </button>
            <p id="inspection-evidence-standing" class="text-sm" aria-live="polite">
              {if(@witness["inspection"],
                do: "Local Inspectioning " <> @witness["inspection"]["standing"],
                else: "Local Inspectioning unexecuted"
              )}
            </p>
            <ul :if={@witness["inspection"]} class="space-y-1 text-sm">
              <li :for={source <- @witness["inspection"]["sources"]} class="break-words">
                {source["path"]} · {if(source["verified"], do: "exact", else: "refused")}
              </li>
            </ul>
          </section>
          <section
            id="inspection-morphology"
            aria-labelledby="inspection-morphology-title"
            class="space-y-3"
          >
            <h2 id="inspection-morphology-title" class="font-semibold">
              IA-03 · Morphological Inspectioning
            </h2>
            <p class="text-sm">
              The incoming Correspondencing Mobs request requires the inherited IA-01 source check and this separate check of appointed forms, exact historical words and recognizable Deformationings.
            </p>
            <button
              type="button"
              id="inspection-execute-morphology"
              phx-click="inspection-execute-morphology"
              phx-value-expected={@witness["revision"]}
              class="rounded border border-current/50 px-3 py-2 text-sm hover:bg-current/5"
            >
              Execute Morphological Inspectioning
            </button>
            <p id="inspection-morphology-standing" class="text-sm" aria-live="polite">
              {if(@witness["morphology"],
                do: "Local Morphological Inspectioning " <> @witness["morphology"]["standing"],
                else: "Local Morphological Inspectioning unexecuted"
              )}
            </p>
            <details :if={@witness["morphology"]} class="space-y-2 text-sm">
              <summary id="inspection-morphology-evidence">
                Sources and recognizable specimens
              </summary>
              <ul class="space-y-1">
                <li :for={source <- @witness["morphology"]["sources"]} class="break-words">
                  {source["path"]} · {if(source["verified"], do: "exact", else: "refused")}
                </li>
              </ul>
              <ul class="space-y-2">
                <li
                  :for={specimen <- @witness["morphology"]["specimens"]}
                  id={"inspection-morphology-" <> specimen["id"]}
                  data-status={specimen["status"]}
                >
                  <strong>{specimen["received"]}</strong>
                  · {specimen["context"]}
                  <span :if={specimen["form"]}>
                    · {specimen["form"]} · {specimen["office"]} · {specimen["source"]}
                  </span>
                  <span :if={is_nil(specimen["form"])}> · Unresolved</span>
                </li>
              </ul>
            </details>
          </section>
          <section
            :if={@witness["overrides"] != []}
            id="inspection-inscriptions"
            aria-labelledby="inspection-inscriptions-title"
            class="space-y-3"
          >
            <h2 id="inspection-inscriptions-title" class="font-semibold">Inscribed overrides</h2>
            <article
              :for={{inscription, index} <- Enum.with_index(@witness["overrides"], 1)}
              id={"inspection-inscription-" <> to_string(index)}
              class="border border-current/20 p-3 text-sm"
            >
              <p class="font-medium">{inscription["reference"]} · {inscription["authority"]}</p>
              <p>Scope · {inscription["scope"]} · {inscription["original_objection"]["laboring"]}</p>
              <p class="break-all">Inherited checkpoint · {inscription["checkpoint"]}</p>
              <details class="mt-2">
                <summary>Original objection and evidence</summary>
                <p>{inscription["original_objection"]["reference"]}</p>
                <p>{inscription["original_objection"]["required_evidence"]}</p>
                <p>Inspectioning at override · {inscription["inspection_standing"]}</p>
                <p>{inscription["original_objection"]["continuation"]}</p>
              </details>
            </article>
          </section>
        </section>
        <p :if={@notice} id="inspection-notice" role="alert" class="text-sm">{@notice}</p>
      </main>
    </Layouts.app>
    """
  end

  defp fetch(owner) do
    case InauguralInspectioning.fetch(owner) do
      {:ok, record} -> InauguralInspectioning.readback(record)
      {:error, _} -> nil
    end
  end

  defp apply_inspection_command(socket, expected, command) do
    owner = socket.assigns.owner

    case InauguralInspectioning.command(owner, expected, command) do
      {:ok, record} ->
        {:noreply, assign(socket, witness: InauguralInspectioning.readback(record), notice: nil)}

      {:error, refusal} ->
        notice =
          case refusal do
            :stale ->
              "This rehearsal revision changed. Inspect the current Standing before continuing."

            :outside_witness ->
              "This browser session has no available disposable Inspectioning record."

            :unrelated_request ->
              "The requested laboring is outside this rehearsal."

            :unavailable_override ->
              "The current objection cannot be overridden under that scope."
          end

        {:noreply, assign(socket, witness: fetch(owner), notice: notice)}
    end
  end
end
