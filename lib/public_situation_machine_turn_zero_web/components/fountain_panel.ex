defmodule PublicSituationMachineTurnZeroWeb.FountainPanel do
  @moduledoc false
  use Phoenix.Component

  alias PublicSituationMachineTurnZero.Grounding
  alias PublicSituationMachineTurnZero.Grounding.SeventeenthReference
  import PublicSituationMachineTurnZeroWeb.CoreComponents, only: [input: 1]

  def mount(socket, session) do
    owner = session["tenth_machine_owner"]
    if owner && Phoenix.LiveView.connected?(socket), do: Grounding.subscribe(owner)

    socket
    |> assign(fountain_owner: owner, fountain_notice: nil, fountain_form: appointment_form())
    |> refresh()
  end

  def refresh(socket) do
    state =
      case Grounding.read(socket.assigns.fountain_owner) do
        {:ok, state} -> state
        {:error, _} -> nil
      end

    assign(socket, :fountain_state, state)
  end

  def handle_event("fountain_" <> action, params, socket) do
    fields =
      case params["fountain"] do
        submitted when is_map(submitted) -> submitted
        _ -> %{}
      end

    command = params |> Map.delete("fountain") |> Map.merge(fields) |> Map.put("action", action)

    case Grounding.command(socket.assigns.fountain_owner, socket.assigns.material_role, command) do
      {:ok, state} ->
        {:noreply,
         assign(socket,
           fountain_state: state,
           fountain_notice: nil,
           fountain_form: appointment_form(state["fountain"] || fields)
         )}

      {:error, reason} ->
        socket = if reason == :stale, do: refresh(socket), else: socket

        socket =
          if action == "appoint_fountain",
            do: assign(socket, :fountain_form, appointment_form(fields)),
            else: socket

        {:noreply, assign(socket, :fountain_notice, refusal(reason))}
    end
  end

  attr :state, :map, required: true
  attr :role, :atom, required: true
  attr :form, :any, default: nil
  attr :notice, :string, default: nil

  def panel(assigns) do
    state = assigns.state || %{}

    assigns =
      assign(assigns,
        source: state["fountain"],
        folder: state["folder"],
        poofed: state["poofed"],
        editing: assigns.role == :ft && assigns.state != nil,
        standing_form: assigns.form || appointment_form(),
        ground_form: to_form(%{"scope" => state["scope"]}),
        pittoning_form: to_form(%{"file" => nil, "bearing" => "XT TOWARD YT"}),
        purchase_form: purchase_form(state["particularReference"]),
        reading:
          Map.take(
            state,
            ~w(revision scope poofed fountain folder lockings gauge alongside harbor holding earlierHoldings trace approach pittoning earlierPittonings fileChoices particularReference earlierReferences referenceUsable)
          )
      )

    ~H"""
    <section
      id="machine-fountain"
      phx-hook="FountainDisclosures"
      class="machine-fountain"
      aria-labelledby="fountain-heading"
      data-revision={(@state || %{})["revision"]}
      data-poofed={to_string(!!@poofed)}
      data-fountain-reading={Jason.encode!(@reading)}
    >
      <div class="fountain-station">
        <div>
          <p class="fountain-bearing">ZERO THROUGH NINE AND BACK AGAIN</p>
          <h2 id="fountain-heading">THIS ONE GROUNDING HOLDING STAND</h2>
          <p
            :if={@source}
            id="fountain-appointed-from"
            data-resource={resource_id(@source["resource"])}
          >
            FROM <strong>{@source["name"]}</strong> · {resource_label(@source["resource"])}
          </p>
        </div>
        <div class="fountain-actions">
          <button
            :if={@editing && !@poofed && @folder}
            id="fountain-poof"
            type="button"
            phx-click="fountain_poof"
            phx-value-expected={@state["revision"]}
            aria-controls="fountain-two"
          >
            POOF toward TWO
          </button>
          <button
            id="fountain-locate"
            type="button"
            aria-controls="fountain-inspection"
            aria-expanded="false"
          >
            Locate in the square
          </button>
        </div>
      </div>
      <p :if={is_nil(@state)} role="status">
        Open the private appliance to take up Groundward purchase.
      </p>
      <.form
        :if={@editing && !@folder}
        for={@ground_form}
        id="fountain-ground-form"
        phx-submit="fountain_ground"
        class="fountain-inline"
      >
        <input type="hidden" name="expected" value={@state["revision"]} />
        <.input
          field={@ground_form[:scope]}
          id="fountain-scope"
          type="select"
          label="Groundward FROM"
          options={options(@state["scopes"])}
          prompt="Choose a provided resource structure"
          required
        />
        <button type="submit" id="fountain-ground">Open Folder File</button>
      </.form>
      <details :if={@editing && @folder} id="fountain-ground-switch" class="fountain-leaf">
        <summary>Choose another Folder File</summary>
        <.form
          for={@ground_form}
          id="fountain-scope-switch-form"
          phx-submit="fountain_ground"
          class="fountain-leaf-content fountain-inline"
        >
          <input type="hidden" name="expected" value={@state["revision"]} />
          <.input
            field={@ground_form[:scope]}
            id="fountain-switch-scope"
            type="select"
            label="Groundward FROM"
            options={options(@state["scopes"])}
            required
          />
          <button type="submit" id="fountain-switch-ground">Open Folder File</button>
        </.form>
      </details>
      <p :if={@folder} id="fountain-ground-standing" data-folder={@folder["id"]}>
        {@folder["label"]} · <span id="fountain-scope-standing">{scope_label(@state["scope"])}</span>
      </p>
      <details :if={@state["approach"]} id="fountain-approach" class="fountain-leaf">
        <summary>ZERO and ONE · THERE-HERE ENGAGEMENTING</summary>
        <div class="fountain-leaf-content">
          <p>T · H · E · Opening FROM ZERO TOWARD ONE.</p>
          <p
            :if={@state["pittoning"]}
            id="fountain-pittoning-standing"
            data-appointment={@state["pittoning"]["id"]}
          >
            Appointed FROM {@state["pittoning"]["folder"]["label"]} · {@state["pittoning"]["file"][
              "label"
            ]} · {@state["pittoning"]["bearing"]}
          </p>
          <p :if={is_nil(@state["pittoning"])} id="fountain-pittoning-prepared">
            Prepared at the sacral PITTONING. If you wish, choose a particular File File and appoint FROM it.
          </p>
          <.form
            :if={@editing && @state["fileChoices"] != []}
            for={@pittoning_form}
            id="fountain-pittoning-form"
            phx-submit="fountain_appoint_pittoning"
            class="fountain-inline"
          >
            <input type="hidden" name="expected" value={@state["revision"]} />
            <.input
              field={@pittoning_form[:file]}
              id="fountain-pittoning-file"
              type="select"
              label="File File"
              options={options(@state["fileChoices"])}
              prompt="Choose a registered File File"
              required
            />
            <.input
              field={@pittoning_form[:bearing]}
              id="fountain-pittoning-bearing"
              type="select"
              label="Appointed Bearinging"
              options={["XT TOWARD YT", "OVER ACROSS"]}
              required
            />
            <button type="submit" id="fountain-pittoning-appoint">Appoint PITTONING</button>
          </.form>
          <details :if={@state["earlierPittonings"] != []} id="fountain-pittoning-ancestry">
            <summary>Earlier appointed Standings</summary>
            <ol>
              <li :for={record <- @state["earlierPittonings"]} id={"fountain-origin-" <> record["id"]}>
                {record["folder"]["label"]} · {record["file"]["label"]} · {record["bearing"]}
              </li>
            </ol>
          </details>
        </div>
      </details>
      <.purchase_reference
        :if={@state["pittoning"]}
        state={@state}
        editing={@editing}
        form={@purchase_form}
      />
      <p :if={@notice} id="fountain-refusal" role="status">{@notice}</p>
      <div :if={@poofed} id="fountain-two">
        <p id="fountain-poof-standing" role="status">
          TWO is available. Table-center Fashioning FROM this opening awaits RE-STEP.
        </p>
        <div
          :if={@editing && @folder}
          class="fountain-actions fountain-quick"
          aria-label="Travel readily through the connected Folder"
        >
          <button
            :if={@folder["parent"]}
            id="fountain-quick-up"
            type="button"
            phx-click="fountain_navigate"
            phx-value-folder={@folder["parent"]}
            phx-value-expected={@state["revision"]}
          >Up one Folder</button>
          <button
            :for={entry <- Enum.filter(@folder["children"], &(&1["kind"] == "folder"))}
            id={"fountain-quick-" <> entry["id"]}
            data-fountain-next-folder
            type="button"
            phx-click="fountain_navigate"
            phx-value-folder={entry["id"]}
            phx-value-expected={@state["revision"]}
          >{entry["label"]}</button>
          <button
            :if={@folder["parent"] || Enum.any?(@folder["children"], &(&1["kind"] == "folder"))}
            id="fountain-folder-grip"
            aria-describedby="fountain-folder-grip-help"
            type="button"
          >Grip the Folder rail</button>
          <span id="fountain-folder-grip-help" class="sr-only">
            Draw left to return to the parent Folder. Draw right to open the next visible Folder. Arrow keys work too.
          </span>
        </div>
        <.room
          state={@state}
          folder={@folder}
          source={@source}
          editing={@editing}
          form={@standing_form}
        />
        <.lockings state={@state} editing={@editing} />
        <.harbor state={@state} editing={@editing} />
        <.holdings state={@state} editing={@editing} />
      </div>
      <div id="fountain-inspection" class="fountain-inspection" hidden>
        <div class="fountain-actions" role="group" aria-label="Fountain Regardings">
          <button id="fountain-regard-a" type="button" aria-pressed="true">A · FROM HERE</button>
          <button id="fountain-regard-b" type="button" aria-pressed="false">B · OVER ACROSS</button>
          <button id="fountain-cob-size" type="button">Compress COB for Navigationing</button>
          <button id="fountain-overhead" type="button" aria-pressed="false">Regard through the Table Camera</button>
          <button id="fountain-alongside-visibility" type="button" hidden>Relinquish the alongside Regarding</button>
        </div>
        <div class="fountain-ranges">
          <label for="fountain-waist">
            Change reach at the waist
            <input id="fountain-waist" type="range" min="-45" max="45" step="1" value="0" />
          </label>
          <label for="fountain-gaze">
            Regarding Bearing
            <input id="fountain-gaze" type="range" min="-90" max="90" step="1" value="0" />
          </label>
          <label for="fountain-bellows">
            Bellows planar section
            <input id="fountain-bellows" type="range" min="0" max="8" step="1" value="0" />
          </label>
          <label for="fountain-handoff">
            Hold along the Table handoff
            <input id="fountain-handoff" type="range" min="0" max="1" step="0.01" value="0" />
          </label>
          <label for="fountain-transfer">
            Handoff comparison
            <select id="fountain-transfer">
              <option value="upright">Upright</option>
              <option value="half-twist">Terminal half-twist</option>
              <option value="raised-half-twist">Raised half-twist comparison</option>
            </select>
          </label>
        </div>
        <section id="fountain-airiness-gauge" aria-labelledby="fountain-airiness-gauge-title">
          <h3 id="fountain-airiness-gauge-title">THIS ONE OSCILLATIONING AIRINESS GAUGE</h3>
          <div class="fountain-ranges">
            <label for="fountain-gauge-address">
              Matched address on FOUR, SIX and EIGHT
              <input id="fountain-gauge-address" type="range" min="0" max="24" step="1" value="12" />
            </label>
            <label for="fountain-arc">
              Pivot UP the Reliable Reference Arc
              <input id="fountain-arc" type="range" min="0" max="90" step="1" value="0" />
            </label>
          </div>
          <output id="fountain-gauge-geometry-reading" aria-live="polite"></output>
          <p>
            The Bellows Regards the material elected ALONGSIDE WITH. The Harbor comparison has its own elected receipt.
          </p>
        </section>
        <output id="fountain-geometry-reading" aria-live="polite"></output>
      </div>
    </section>
    """
  end

  attr :state, :map, required: true
  attr :editing, :boolean, required: true
  attr :form, :any, required: true

  defp purchase_reference(assigns) do
    assigns = assign(assigns, reference: assigns.state["particularReference"])

    ~H"""
    <details id="fountain-purchase-reference" class="fountain-leaf">
      <summary>Appoint HERE-HERE on the Projectioning CROSS</summary>
      <div class="fountain-leaf-content">
        <p
          :if={@reference}
          id="fountain-reference-standing"
          data-reference={@reference["id"]}
          data-usable={to_string(@state["referenceUsable"])}
        >
          Signed HERE-HERE {Enum.join(@reference["address"], ", ")} · {@reference["operativeFoot"]} foot operative
          · {@reference["lanterning"]}.
        </p>
        <p :if={@reference && !@state["referenceUsable"]}>
          The earlier reference is retained. Appoint FROM this File File to use a new reference.
        </p>
        <.form
          :if={@editing}
          for={@form}
          id="fountain-reference-form"
          phx-submit="fountain_appoint_reference"
          class="fountain-inline"
        >
          <input type="hidden" name="expected" value={@state["revision"]} />
          <input type="hidden" name="pittoning" value={@state["pittoning"]["id"]} />
          <.input
            field={@form[:u]}
            id="fountain-purchase-u"
            type="number"
            label="HERE-HERE U"
            min="-0.5"
            max="0.5"
            step="0.01"
            required
          />
          <.input
            field={@form[:v]}
            id="fountain-purchase-v"
            type="number"
            label="HERE-HERE V"
            min="-0.5"
            max="0.5"
            step="0.01"
            required
          />
          <.input
            field={@form[:operativeFoot]}
            id="fountain-purchase-foot"
            type="select"
            label="Operative foot"
            options={[{"Left", "left"}, {"Right", "right"}]}
            required
          />
          <.input
            field={@form[:scissor]}
            id="fountain-purchase-scissor"
            type="number"
            label="WEDGING comparison"
            min="-1"
            max="1"
            step="0.05"
            required
          />
          <.input
            field={@form[:bias]}
            id="fountain-purchase-bias"
            type="number"
            label="Directed comparison"
            min="-1"
            max="1"
            step="0.05"
            required
          />
          <.input
            field={@form[:lanterning]}
            id="fountain-purchase-lanterning"
            type="select"
            label="Lanterning Footing"
            options={SeventeenthReference.footings()}
            required
          />
          <button id="fountain-purchase-appoint" type="submit">
            {if @reference, do: "Appoint a succeeding reference", else: "Appoint HERE-HERE"}
          </button>
        </.form>
        <details :if={@state["earlierReferences"] != []} id="fountain-reference-ancestry">
          <summary>Earlier signed references</summary>
          <ol>
            <li :for={entry <- @state["earlierReferences"]} id={"fountain-reference-" <> entry["id"]}>
              {entry["file"]["label"]} · {Enum.join(entry["address"], ", ")} · {entry["operativeFoot"]}
            </li>
          </ol>
        </details>
      </div>
    </details>
    """
  end

  defp purchase_form(nil) do
    to_form(%{
      "u" => 0,
      "v" => 0,
      "operativeFoot" => "left",
      "scissor" => 0,
      "bias" => 0,
      "lanterning" => hd(SeventeenthReference.footings())
    })
  end

  defp purchase_form(%{"address" => [u, v]} = reference) do
    reference
    |> Map.take(~w(operativeFoot scissor bias lanterning))
    |> Map.merge(%{"u" => u, "v" => v})
    |> to_form()
  end

  attr :state, :map, required: true
  attr :folder, :map, required: true
  attr :source, :map, default: nil
  attr :editing, :boolean, required: true
  attr :form, :any, required: true

  defp room(assigns) do
    children = (assigns.folder || %{})["children"] || []

    appointments =
      if assigns.folder do
        [Map.take(assigns.folder, ~w(id label)) | children]
      else
        children
      end

    assigns = assign(assigns, children: children, resources: appointments)

    ~H"""
    <details id="fountain-room" class="fountain-leaf">
      <summary>THE UNDERSTAGE PROJECTIONING COMPOSEMENTING RESOURCE ROOM</summary>
      <div class="fountain-leaf-content">
        <div class="fountain-folder-caption">
          <h3>GROUNDING EN-STANDING-MENTING Folder</h3>
          <p id="fountain-folder-name">{(@folder || %{})["label"]}</p>
        </div>
        <div class="fountain-actions" aria-label="Folder navigation">
          <button
            :if={@editing && (@folder || %{})["parent"]}
            id="fountain-folder-parent"
            type="button"
            phx-click="fountain_navigate"
            phx-value-folder={@folder["parent"]}
            phx-value-expected={@state["revision"]}
          >
            Up one Folder
          </button>
          <button
            :for={entry <- Enum.filter(@children, &(&1["kind"] == "folder"))}
            :if={@editing}
            id={"fountain-folder-" <> entry["id"]}
            type="button"
            phx-click="fountain_navigate"
            phx-value-folder={entry["id"]}
            phx-value-expected={@state["revision"]}
          >
            {entry["label"]}
          </button>
        </div>
        <ul id="fountain-resource-list" class="fountain-resources">
          <li :for={entry <- @children} data-resource={entry["id"]} data-kind={entry["kind"]}>
            <strong>{entry["label"]}</strong> <span>{entry["kind"]}</span>
            <code :if={entry["address"]}>{entry["address"]}</code>
          </li>
        </ul>
        <.form
          :if={@editing && @resources != []}
          for={@form}
          id="fountain-appointment"
          phx-submit="fountain_appoint_fountain"
          class="fountain-form-grid"
        >
          <input type="hidden" name="expected" value={@state["revision"]} />
          <.input
            field={@form[:resource]}
            id="fountain-source"
            type="select"
            label="Originating resource"
            options={options(@resources)}
            prompt="Choose a visible resource"
            required
          />
          <.input
            field={@form[:name]}
            id="fountain-name"
            label="Name this Fountain"
            maxlength="64"
            required
          />
          <.input
            field={@form[:toward]}
            id="fountain-toward"
            label="TOWARD File or receiving locality"
            maxlength="90"
            required
          />
          <.input
            field={@form[:bearing]}
            id="fountain-bearing"
            type="select"
            label="Directed Relationing"
            options={["XT TOWARD YT", "ALONG THROUGH", "THROUGH ALONG", "OVER ACROSS"]}
            required
          />
          <.input
            field={@form[:whatFor]}
            id="fountain-what-for"
            label="WHAT-FOR"
            maxlength="120"
            required
          />
          <button id="fountain-appoint" type="submit">Appoint this Fountain</button>
        </.form>
        <dl :if={@source} id="fountain-source-reading" class="fountain-facts">
          <dt>FROM</dt><dd>{resource_label(@source["resource"])}</dd>
          <dt>Exact source</dt><dd><code>{@source["resource"]["source"]}</code></dd>
          <dt>Source revision</dt><dd><code>{@source["resource"]["revision"]}</code></dd>
          <dt>Authority</dt><dd>{@source["resource"]["authority"]}</dd>
          <dt>TOWARD</dt><dd>{@source["toward"]}</dd>
          <dt>Relationing</dt><dd>{@source["bearing"]}</dd>
          <dt>WHAT-FOR</dt><dd>{@source["whatFor"]}</dd>
        </dl>
      </div>
    </details>
    """
  end

  attr :state, :map, required: true
  attr :editing, :boolean, required: true

  defp lockings(assigns) do
    assigns = assign(assigns, :locks, assigns.state["lockings"] || %{})

    ~H"""
    <div
      id="fountain-lockings"
      class="fountain-lockings"
      data-incoming={to_string(!!@locks["incoming"])}
      data-outgoing={to_string(!!@locks["outgoing"])}
    >
      <h3>LOCKINGS</h3>
      <div class="fountain-locking-row">
        <section aria-label="Incoming passage">
          <strong>FROM Groundward</strong>
          <p id="fountain-incoming-standing">{valve_label(@locks["incoming"])}</p>
          <.command
            :if={@editing && !@locks["incoming"]}
            id="fountain-open"
            action="incoming"
            revision={@state["revision"]}
            open="true"
            disabled={is_nil(@state["fountain"]) || @locks["outgoing"]}
          >
            Open incoming
          </.command>
          <.command
            :if={@editing && @locks["incoming"]}
            id="fountain-close"
            action="incoming"
            revision={@state["revision"]}
            open="false"
          >
            Close incoming
          </.command>
          <.command
            :if={@editing && @locks["incoming"]}
            id="fountain-receive"
            action="receive"
            revision={@state["revision"]}
          >
            Receive WITHIN
          </.command>
        </section>
        <section aria-label="Mixing Region">
          <strong>WITHIN the Mixing Region</strong>
          <p id="fountain-mixing-standing" data-source={get_in(@locks, ["mixing", "id"])}>
            {if @locks["mixing"], do: "Particular material retained.", else: "Ready for material."}
          </p>
          <details :if={@locks["mixing"]} id="fountain-mixing">
            <summary>Regard the material held here</summary>
            <pre>{pretty(@locks["mixing"])}</pre>
          </details>
        </section>
        <section aria-label="Outgoing passage">
          <strong>TOWARD Harbor</strong>
          <p id="fountain-outgoing-standing">{valve_label(@locks["outgoing"])}</p>
          <.command
            :if={@editing && !@locks["outgoing"]}
            id="fountain-open-outgoing"
            action="outgoing"
            revision={@state["revision"]}
            open="true"
            disabled={is_nil(@state["fountain"]) || @locks["incoming"]}
          >
            Open outgoing
          </.command>
          <.command
            :if={@editing && @locks["outgoing"]}
            id="fountain-close-outgoing"
            action="outgoing"
            revision={@state["revision"]}
            open="false"
          >
            Close outgoing
          </.command>
          <.command
            :if={@editing && @locks["outgoing"]}
            id="fountain-furnish"
            action="furnish"
            revision={@state["revision"]}
            disabled={is_nil(@locks["mixing"])}
          >
            Furnish TOWARD Harbor
          </.command>
        </section>
      </div>
    </div>
    """
  end

  attr :state, :map, required: true
  attr :editing, :boolean, required: true

  defp harbor(assigns) do
    assigns =
      assign(assigns,
        receipts: assigns.state["harbor"] || [],
        gauge: assigns.state["gauge"],
        alongside: assigns.state["alongside"],
        gauge_form: to_form(%{"reference" => "3", "receipt" => ""}, as: :fountain)
      )

    ~H"""
    <details id="fountain-harbor" class="fountain-leaf">
      <summary>Observationing Harbor <span>{length(@receipts)} in Harbor</span></summary>
      <div class="fountain-leaf-content">
        <p id="fountain-harbor-standing" role="status">
          {if @receipts == [],
            do: "Ready to receive.",
            else: "Arrived at the doorstep. Elect what to Regard ALONGSIDE WITH."}
        </p>
        <ul id="fountain-receipts" class="fountain-receipts">
          <li
            :for={receipt <- Enum.reverse(@receipts)}
            id={"fountain-receipt-" <> receipt["id"]}
            data-receipt={receipt["id"]}
          >
            <details id={"fountain-detail-" <> receipt["id"]}>
              <summary>{receipt_label(receipt)}</summary>
              <pre>{pretty(receipt)}</pre>
            </details>
            <.command
              :if={@editing}
              id={"fountain-regard-" <> receipt["id"]}
              action="regard_harbor"
              revision={@state["revision"]}
              receipt={receipt["id"]}
            >
              Regard ALONGSIDE WITH
            </.command>
          </li>
        </ul>
        <div :if={@alongside} id="fountain-alongside" data-receipt={receipt_id(@alongside)}>
          <p>ALONGSIDE WITH · {receipt_label(@alongside)}</p>
          <button id="fountain-conduct" type="button" aria-pressed="false">Conduct through the COB</button>
        </div>
        <details :if={@receipts != []} id="fountain-gauge-open">
          <summary>Elect a Harbor observation for comparison</summary>
          <.form
            :if={@editing}
            for={@gauge_form}
            id="fountain-gauge-form"
            phx-submit="fountain_gauge"
            class="fountain-inline"
          >
            <input type="hidden" name="expected" value={@state["revision"]} />
            <.input
              field={@gauge_form[:receipt]}
              id="fountain-gauge-receipt"
              type="select"
              label="Harbor receipt"
              options={Enum.map(@receipts, &{receipt_label(&1), &1["id"]})}
              prompt="Elect an arrival"
              required
            />
            <.input
              field={@gauge_form[:reference]}
              id="fountain-gauge-reference"
              type="number"
              label="Reference value"
              min="-100"
              max="100"
              step="1"
              required
            />
            <button id="fountain-gauge-appoint" type="submit">Compare this Harbor observation</button>
          </.form>
          <div :if={@gauge} id="fountain-gauge-reading">
            <p>THIS ONE OSCILLATIONING AIRINESS GAUGE · Harbor arithmetic comparison</p>
            <pre>{pretty(@gauge)}</pre>
          </div>
        </details>
      </div>
    </details>
    """
  end

  attr :state, :map, required: true
  attr :editing, :boolean, required: true

  defp holdings(assigns) do
    assigns =
      assign(assigns,
        holding: assigns.state["holding"],
        earlier: assigns.state["earlierHoldings"] || [],
        holding_form: to_form(%{"steps" => "3", "threshold" => "3"}, as: :fountain)
      )

    ~H"""
    <details id="fountain-holdings" class="fountain-leaf">
      <summary>Continuing Holdings</summary>
      <div class="fountain-leaf-content">
        <ul class="fountain-holding-offices">
          <li>A REGARDING HOLDING · retain a particular Gauge appointment.</li>
          <li>A CONCURRENTING HOLDING · continue a bounded resource operationing.</li>
          <li>A HOLDINGING IN STANDINGING · Regard retained Harbor arrivals on Return.</li>
        </ul>
        <.form
          :if={@editing && @state["fountain"]}
          for={@holding_form}
          id="fountain-holding-form"
          phx-submit="fountain_hold"
          class="fountain-inline"
        >
          <input type="hidden" name="expected" value={@state["revision"]} />
          <.input
            field={@holding_form[:steps]}
            id="fountain-holding-steps"
            type="number"
            label="Discrete turns"
            min="1"
            max="6"
            required
          />
          <.input
            field={@holding_form[:threshold]}
            id="fountain-holding-threshold"
            type="number"
            label="IF value reaches this reference, THEN furnish to Harbor"
            min="-100"
            max="100"
            step="1"
            required
          />
          <button id="fountain-hold" type="submit">Appoint bounded Holding</button>
        </.form>
        <div :if={@holding} id="fountain-holding-standing" data-holding={@holding["status"]}>
          <pre>{pretty(@holding)}</pre>
          <.command
            :if={@editing && @holding["status"] == "running"}
            id="fountain-cancel-holding"
            action="cancel_holding"
            revision={@state["revision"]}
          >
            Cancel continuing operationing
          </.command>
        </div>
        <details :if={@earlier != []} id="fountain-earlier-holdings">
          <summary>Regard earlier retained Holdings</summary>
          <pre>{pretty(@earlier)}</pre>
        </details>
      </div>
    </details>
    """
  end

  attr :id, :string, required: true
  attr :action, :string, required: true
  attr :revision, :any, required: true
  attr :disabled, :boolean, default: false
  attr :open, :string, default: nil
  attr :receipt, :string, default: nil
  slot :inner_block, required: true

  defp command(assigns) do
    ~H"""
    <button
      id={@id}
      type="button"
      phx-click={"fountain_" <> @action}
      phx-value-expected={@revision}
      phx-value-open={@open}
      phx-value-receipt={@receipt}
      disabled={@disabled}
    >{render_slot(@inner_block)}</button>
    """
  end

  defp appointment_form(fields \\ %{}) do
    to_form(
      Map.merge(
        %{"bearing" => "ALONG THROUGH"},
        Map.put(fields, "resource", resource_id(fields["resource"]))
      ),
      as: :fountain
    )
  end

  defp options(rows), do: Enum.map(rows || [], &{&1["label"], &1["id"]})
  defp scope_label("personal"), do: "Personal Groundward purchase"
  defp scope_label("work"), do: "Provided workplace Groundward purchase"
  defp scope_label(_), do: "Groundward purchase"
  defp valve_label(true), do: "Open"
  defp valve_label(_), do: "Closed"

  defp receipt_id(%{"id" => id}), do: id
  defp receipt_id(id), do: id
  defp receipt_label(%{"label" => label}), do: label

  defp receipt_label(%{"resource" => resource, "id" => id}),
    do: resource_label(resource) <> " · " <> id

  defp receipt_label(%{"id" => id}), do: id
  defp receipt_label(id) when is_binary(id), do: id
  defp receipt_label(_), do: "Harbor readback"

  defp resource_id(%{"id" => id}), do: id
  defp resource_id(id) when is_binary(id), do: id
  defp resource_id(_), do: ""
  defp resource_label(%{"label" => label}), do: label
  defp resource_label(resource), do: resource_id(resource)

  defp pretty(value), do: Jason.encode!(value, pretty: true)

  defp refusal(:stale),
    do: "The Groundward reading changed. Regard its current Standing and elect again."

  defp refusal(:unauthorized),
    do: "This reciprocal Regarding has no Groundward command authority."

  defp refusal(:resource), do: "That resource is outside the appointed private authority."

  defp refusal(:pittoning_file),
    do: "Choose a registered File File directly within the current Folder File."

  defp refusal(:pittoning_bearing), do: "Choose a registered Groundward Bearinging."
  defp refusal(:same_pittoning), do: "This exact Groundward Standing continues."

  defp refusal(:reference_origin),
    do: "Appoint HERE-HERE FROM the currently registered File File and PITTONING."

  defp refusal(:pocket_boundary),
    do:
      "The finite Pointing footprint extends beyond this WEDGING. Move it inward before appointing."

  defp refusal(:purchase_fields),
    do: "Use a signed WEDGING, operative foot and registered Lanterning Footing."

  defp refusal(:same_reference), do: "This exact HERE-HERE reference continues standing."
  defp refusal(:held_capability), do: "That resource has no appointed callable capability."

  defp refusal(:incoming_closed),
    do: "The incoming Locking is closed. The appointed source remains held."

  defp refusal(:outgoing_closed),
    do: "The outgoing Locking is closed. Regard the Mixing Region while it stands held."

  defp refusal(:mixing_full),
    do: "The Mixing Region retains an earlier arrival. Furnish it first or continue Regarding it."

  defp refusal(:opposite_open),
    do: "Close the opposite Locking first so the Mixing Region can retain its material."

  defp refusal(:gauge), do: "Elect a numerical Harbor observation and a whole-number reference."

  defp refusal(:not_callable),
    do: "Appoint a bounded callable source to continue a computational Holding."

  defp refusal(:fields),
    do: "Complete the particular resource, Relationing, receiving locality and WHAT-FOR."

  defp refusal(reason),
    do: "The appointed Groundward operation did not advance · " <> inspect(reason)
end
