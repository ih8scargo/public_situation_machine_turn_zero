defmodule PublicSituationMachineTurnZeroWeb.TenthMaterialPanel do
  @moduledoc false

  use Phoenix.Component

  alias PublicSituationMachineTurnZero.Architecture.TenthMaterial
  alias TenthMaterial.{Authorship, Directional, Passage}
  import PublicSituationMachineTurnZeroWeb.CoreComponents, only: [input: 1]

  def mount(socket, session, role) do
    owner = session["tenth_machine_owner"]

    if owner && Phoenix.LiveView.connected?(socket), do: TenthMaterial.subscribe(owner)

    socket
    |> assign(
      material_owner: owner,
      material_role: role,
      material_notice: nil,
      material_form: material_form(%{})
    )
    |> refresh()
  end

  def refresh(socket) do
    state =
      case TenthMaterial.read(socket.assigns.material_owner) do
        {:ok, exact} -> exact
        {:error, _} -> nil
      end

    assign(socket, :material_state, state)
  end

  def current(nil), do: nil
  def current(state), do: state["draft"] || state["standing"]

  def regarding(nil, _role), do: nil
  def regarding(state, :tf), do: state["standing"] || state["draft"]
  def regarding(state, _role), do: current(state)

  def handle_event("material_stage_native", %{"thing" => "seat"}, socket) do
    if socket.assigns.material_role == :ft &&
         Passage.elected?(socket.assigns[:fourteenth_pose]) &&
         is_map(socket.assigns.material_state) do
      socket =
        if socket.assigns.material_state["draft"] do
          socket
        else
          fields = %{
            "field" => "seat",
            "name" => "THIS ONE TRAVERSALING SEAT",
            "where" => "FROM the native Seat UP OVER ACROSS",
            "region" => "center",
            "wedging" => "center"
          }

          assign(socket, material_form: material_form(fields), material_notice: nil)
        end

      {:reply, %{ready: true}, socket}
    else
      {:reply, %{ready: false}, socket}
    end
  end

  def handle_event("material_stage_native", _, socket), do: {:reply, %{ready: false}, socket}

  def handle_event("material_prepare", %{"material" => fields, "expected" => revision}, socket)
      when is_map(fields) do
    socket
    |> assign(:material_form, material_form(fields))
    |> reply(%{"action" => "prepare", "expected" => revision, "material" => fields})
  end

  def handle_event(
        "material_rehearse",
        %{"rehearsal" => changes, "expected" => revision, "term" => term, "identity" => identity},
        socket
      )
      when is_map(changes) do
    reply(socket, %{
      "action" => "rehearse",
      "expected" => revision,
      "term" => term,
      "material" => identity,
      "changes" => changes
    })
  end

  def handle_event("material_rehearse", _params, socket),
    do: {:noreply, assign(socket, :material_notice, notice(:fields))}

  def handle_event("material_command", %{"action" => "cancel"} = command, socket),
    do: reply(socket, command)

  def handle_event("material_command", _params, socket),
    do: {:noreply, assign(socket, :material_notice, notice(:seam))}

  def handle_event("material_furnish_fourteenth", params, socket) do
    command = Map.take(params, ~w(expected term material))
    reply(socket, Map.put(command, "action", "furnish"))
  end

  def handle_event("material_prepare", _params, socket) do
    {:noreply, assign(socket, :material_notice, notice(:fields))}
  end

  defp reply(socket, command) do
    case run_command(socket, command) do
      {:ok, state} ->
        {:noreply,
         assign(socket,
           material_state: state,
           material_notice: command_notice(command),
           material_form: material_form(next_fields(state))
         )}

      {:error, reason} ->
        socket =
          case reason do
            :stale -> refresh(socket)
            :grounding_stale -> PublicSituationMachineTurnZeroWeb.FountainPanel.refresh(socket)
            :pittoning_changed -> PublicSituationMachineTurnZeroWeb.FountainPanel.refresh(socket)
            :reference_changed -> PublicSituationMachineTurnZeroWeb.FountainPanel.refresh(socket)
            _ -> socket
          end

        {:noreply, assign(socket, :material_notice, notice(reason))}
    end
  end

  defp run_command(socket, command) do
    TenthMaterial.command_seventeenth(
      socket.assigns.material_owner,
      socket.assigns.material_role,
      command,
      socket.assigns[:fourteenth_pose],
      get_in(socket.assigns.fountain_state || %{}, ["revision"])
    )
  end

  attr :state, :map, required: true
  attr :role, :atom, required: true
  attr :notice, :string, default: nil
  attr :authoring, :boolean, default: true
  attr :fourteenth, :boolean, default: false
  attr :form, :any, default: nil
  attr :purchase_reference, :map, default: nil

  def material_panel(assigns) do
    assigns =
      assigns
      |> assign(
        author_form: assigns.form || material_form(next_fields(assigns.state)),
        record: regarding(assigns.state, assigns.role),
        draft: (assigns.state || %{})["draft"],
        standing: (assigns.state || %{})["standing"],
        passage: get_in(assigns.state || %{}, ["standing", "passage"]),
        eligible:
          assigns.authoring && assigns.role == :ft && assigns.state &&
            is_nil(assigns.state["draft"])
      )

    assigns =
      assign(assigns,
        rehearsal_form: rehearsal_form(assigns.draft),
        prospective_plane: prospective_plane(assigns.draft)
      )

    ~H"""
    <section
      id="machine-material-state"
      class="machine-material-panel"
      data-state={Jason.encode!(@state)}
      data-vamp-authority={Jason.encode!(Directional.readback(@state))}
      data-regard={@role}
      data-phase={(@state || %{})["phase"]}
      data-pretending={pretending(@state)}
      data-table-fashioning={if @standing, do: "qualified-term", else: "unavailable"}
      data-revision={(@state || %{})["revision"]}
      aria-labelledby="machine-material-heading"
    >
      <div>
        <h2 id="machine-material-heading">
          {if @role == :ft, do: "Fashion particular material", else: "Reciprocal Regarding"}
        </h2>
        <p :if={@state} id="machine-material-phase" aria-live="polite">
          {phase_text(@state, @role)}
        </p>
        <p :if={is_nil(@state)} role="alert">
          Private PRETEND Standing is unavailable. Open the standing Machine through its private launcher.
        </p>
      </div>
      <details :if={@state} id="machine-grounding-folder">
        <summary>GROUNDING EN-STANDING-MENTING Folder</summary>
        <p>Registered Chair furnishing · <code>{Authorship.field_source()}</code></p>
        <p :if={@state["fashioningGrounding"]} id="machine-draft-pittoning">
          Fashioning FROM {@state["fashioningGrounding"]["file"]["label"]} · {@state[
            "fashioningGrounding"
          ]["bearing"]}
        </p>
        <dl :if={@standing} id="machine-grounding-source" data-term={@standing["term"]}>
          <dt>Qualified TERM</dt><dd>{@standing["term"]}</dd>
          <dt>Original source</dt><dd>{@standing["source"]}</dd>
          <dt>Signed TURN · Pocketing</dt><dd>{@standing["turn"]} · {@standing["pocket"]}</dd>
          <dt>Authored material</dt><dd class="whitespace-pre-wrap">{@standing["text"]}</dd>
          <dt :if={@standing["wedging"]}>Original WEDGING locality</dt>
          <dd :if={@standing["wedging"]}>{numbers(@standing["wedging"]["anchor"])}</dd>
          <dt :if={@standing["grounding"]}>Originating appointed File File</dt>
          <dd :if={@standing["grounding"]} id="machine-consequent-pittoning">
            {@standing["grounding"]["appointment"]["file"]["label"]} · {@standing["grounding"][
              "appointment"
            ]["bearing"]}
          </dd>
        </dl>
      </details>
      <p
        :if={(@state || %{})["seventeenthHolding"]}
        id="machine-seventeenth-holding"
        data-turn={@state["seventeenthHolding"]["pin"]["turnAddress"]}
      >
        This TERM stands held within the Mixing Region. The RE-STEP Wall holds its exact Tail.
      </p>
      <p
        :if={@standing && @standing["seventeenth"]}
        id="machine-seventeenth-consequence"
        data-turn={@standing["seventeenth"]["pin"]["turnAddress"]}
      >
        Reciprocal Regarding is available UP ONE, THROUGHBY, OUT BY ONE from the retained Standing.
      </p>
      <.form
        :if={@eligible}
        for={@author_form}
        id="machine-author"
        phx-submit="material_prepare"
        class="machine-form-grid"
      >
        <input type="hidden" name="expected" value={@state["revision"]} />
        <input
          :if={@author_form[:field].value == "seat"}
          id="machine-native-field"
          type="hidden"
          name="material[field]"
          value="seat"
        />
        <.input
          field={@author_form[:region]}
          id="machine-region"
          type="select"
          label={
            if @author_form[:field].value == "seat",
              do: "Region of the registered Traversaling Seat",
              else: "Region of the registered Chair on the Projectioning Cross"
          }
          prompt="Choose the particular region"
          options={TenthMaterial.regions()}
          required
        />
        <.input
          field={@author_form[:name]}
          id="machine-field-name"
          label="Name the Thing"
          maxlength="40"
          required
          autocomplete="off"
        />
        <.input
          field={@author_form[:where]}
          id="machine-here-here"
          label="Furnish HERE HERE"
          maxlength="80"
          required
          autocomplete="off"
        />
        <.input
          field={@author_form[:words]}
          id="machine-words"
          type="textarea"
          label="Author the words for this TERM"
          maxlength="64"
          required
          rows="2"
        />
        <.input
          :if={is_nil(@purchase_reference)}
          field={@author_form[:wedging]}
          id="machine-wedging"
          type="select"
          label="Appoint the signed WEDGING for this TERM"
          options={TenthMaterial.regions()}
          required
        />
        <p
          :if={@purchase_reference}
          id="machine-appointed-wedging"
          data-reference={@purchase_reference["id"]}
        >
          Appointed HERE-HERE · {numbers(@purchase_reference["address"])}
        </p>
        <button id="machine-prepare" type="submit" class="machine-button">
          Retain this prospective TERM
        </button>
      </.form>
      <div :if={@role == :ft && @draft && @authoring} class="machine-staging">
        <div class="flex flex-wrap items-center gap-2">
          <button
            id="machine-qualify"
            type="button"
            class="machine-button"
            phx-click="material_furnish_fourteenth"
            phx-value-expected={@state["revision"]}
            phx-value-term={@draft["term"]}
            phx-value-material={@draft["material"]}
          >
            RE-STEP
          </button>
          <button
            id="machine-cancel"
            type="button"
            class="machine-button"
            phx-click="material_command"
            phx-value-action="cancel"
            phx-value-expected={@state["revision"]}
            phx-value-term={@draft["term"]}
            phx-value-material={@draft["material"]}
          >
            Cancel this prospect
          </button>
        </div>
        <.form
          for={@rehearsal_form}
          id="machine-rehearsal"
          phx-submit="material_rehearse"
          class="machine-form-grid"
        >
          <input type="hidden" name="expected" value={@state["revision"]} />
          <input type="hidden" name="term" value={@draft["term"]} />
          <input type="hidden" name="identity" value={@draft["material"]} />
          <.input
            :if={is_nil(get_in(@draft, ["wedging", "purchase"]))}
            field={@rehearsal_form[:wedging]}
            id="machine-rehearse-wedging"
            type="select"
            label="Prospective WEDGING"
            options={TenthMaterial.regions()}
            required
          />
          <.input
            field={@rehearsal_form[:words]}
            id="machine-rehearse-words"
            type="textarea"
            label="Prospective authored words"
            maxlength="64"
            required
            rows="2"
          />
          <button id="machine-confirm" type="submit" class="machine-button">
            PRETENDING FOR PRETENDING
          </button>
        </.form>
      </div>
      <p :if={@role == :tf && @draft && @draft["wedging"]} id="machine-b-prospective">
        Prospective on B · {@draft["term"]} · WEDGING {numbers(@draft["wedging"]["anchor"])}. {if @state[
                                                                                                    "phase"
                                                                                                  ] ==
                                                                                                    "confirmed",
                                                                                                  do:
                                                                                                    "PRETEND Projectioning is available.",
                                                                                                  else:
                                                                                                    "Awaiting the A appointment."}
      </p>
      <p
        :if={@fourteenth && @draft && @prospective_plane}
        id="machine-prospective-back-plane"
        data-origin={Jason.encode!(@prospective_plane["origin"])}
        data-tangent={Jason.encode!(@prospective_plane["tangent"])}
      >
        Prospective Back Plane FROM the exact WEDGING · {numbers(@prospective_plane["origin"])}.
      </p>
      <p
        :if={@passage}
        id="machine-fourteenth-clasp"
        data-course={Jason.encode!(@passage["course"])}
        data-origin={Jason.encode!(@passage["backPlane"]["origin"])}
        data-term={@passage["term"]}
      >
        The COB holds View B TOWARD View A in a CLASP. The same TERM retains its source and
        received Back Plane after the private computational passage.
      </p>
      <p
        :if={get_in(@standing || %{}, ["contraption", "appointedContact"])}
        id="machine-fifteenth-contact"
        data-course={Jason.encode!(@standing["contraption"]["crossCourse"])}
        data-contact={Jason.encode!(@standing["contraption"]["appointedContact"]["point"])}
        data-valve-closed={to_string(!@standing["contraption"]["valveClosure"]["incomingAfter"])}
        data-term={@standing["term"]}
      >
        The finite RE-STEP pedal reaches its appointed Seat Pan contact. The
        Groundward Selectioning Valve is closed for this computational RE-STEP.
      </p>
      <p :if={@notice} id="machine-material-notice" role="status">{@notice}</p>

      <div
        :if={@record}
        id="machine-material-readback"
        data-term={@record["term"]}
        data-turn={@record["turn"]}
        data-material={@record["material"]}
        data-source={@record["source"]}
      >
        <p id="machine-authored-words" class="whitespace-pre-wrap font-semibold">{@record["text"]}</p>
        <p>{@record["fieldside"]["name"]} · HERE HERE {@record["fieldside"]["hereHere"]}</p>
        <p
          :if={@record["placementing"]}
          id="machine-native-placementing"
          data-world={Jason.encode!(@record["placementing"]["nativeOrigin"])}
          data-thing={@record["placementing"]["thing"]}
        >
          STAGING through TWO and THREE · Little ROUNDING Footing opportunity 0.5 extent.
        </p>
        <details id="machine-material-accounts">
          <summary>Regard the material accounts</summary>
          <dl>
            <dt>TERM</dt><dd>{@record["term"]} · revision {@record["revision"]}</dd>
            <dt>TURN</dt><dd>{@record["turn"]}</dd>
            <dt>ROOMING / Pocketing</dt><dd>{@record["pocket"]}</dd>
            <dt :if={@record["wedging"]}>Signed WEDGING</dt>
            <dd :if={@record["wedging"]} id="machine-wedging-readback">
              TWO Cross {numbers(@record["wedging"]["anchor"])} · FOUR Crossing comparison {numbers(
                @record["wedging"]["crossing"]["anchor"]
              )} · {@record["wedging"]["bearing"]} · {@record["wedging"]["disposition"]}
            </dd>
            <dt>Diagonal B Road</dt>
            <dd>
              Index {inspect(@record["road"]["index"])} · {number(@record["road"]["length"])} extents available originally
            </dd>
            <dt>Head · interim Tail</dt>
            <dd>{numbers(@record["placement"]["head"])} · {numbers(@record["placement"]["tail"])}</dd>
            <dt>SIXTH</dt><dd>{@record["sixth"]["id"]} · invariant reference</dd>
            <dt>SEVENTH</dt><dd>
              {@record["seventh"]["chart"]["law"]} · {@record["seventh"]["material"]}
            </dd>
            <dt>IN-Stringing-Mentings</dt>
            <dd>{number(@record["placement"]["projected"])} projected extents</dd>
            <dt>Stringing</dt>
            <dd>
              COB · {number(@record["placement"]["developed"])} developed extents in this comparison. Physical Line quantities YELLOW.
            </dd>
            <dt>Chaining</dt>
            <dd>
              {length(@record["accounts"]["chaining"]["reservations"])} reservations · {@record[
                "accounts"
              ]["chaining"]["disposition"]}
            </dd>
            <dt>Acquisition</dt><dd>0 · receipt held</dd>
          </dl>
        </details>
        <p :if={@standing} id="machine-seat-pan-refusal" class="machine-material-refusal">
          Actual passage YELLOW · the occupied-profile witness refuses at native Seat Pan station {@standing[
            "physicalPassage"
          ]["station"]} (signed margin {number(@standing["physicalPassage"]["margin"])} extent).
        </p>
      </div>
      <p :if={@standing && @draft} id="machine-prior-standing">
        The earlier qualified TERM {@standing["term"]} remains in this ROOMING.
      </p>
      <.link
        :if={@role == :ft && @record}
        id="machine-regard-tf"
        patch="/machine/tf#machine-story"
        class="machine-button"
      >
        Regard ZEROETH from the reciprocal Bearing
      </.link>
      <.link
        :if={@role == :tf}
        id="machine-pending-unbuttoning"
        patch="/machine#machine-story"
        class="machine-button"
      >
        {if @standing, do: "PENDING UN-BUTTONING · Return to Fashioning", else: "Return to Fashioning"}
      </.link>
    </section>
    """
  end

  defp phase_text(%{"standing" => standing}, :tf) when is_map(standing),
    do: "FIVE · Tail TOWARD Head. The same qualified PRETEND Standing."

  defp phase_text(%{"draft" => draft}, :tf) when is_map(draft),
    do: "JUST FOR PRETENDING · A may deliberately rehearse or elect RE-STEP."

  defp phase_text(%{"phase" => "staging"}, _role), do: "JUST FOR PRETENDING · prospective TERM"

  defp phase_text(%{"phase" => "confirmed"}, _role),
    do: "PRETENDING FOR PRETENDING · prospective STAGING UPON the Table."

  defp phase_text(%{"phase" => "qualified"}, _role),
    do: "PRETENDING FOR REAL · qualified computational Standing."

  defp phase_text(_, _role), do: "Available for Fashioning in the registered ROOMING."

  defp pretending(%{"phase" => "confirmed"}), do: "pretending-for-pretending"
  defp pretending(%{"phase" => "qualified"}), do: "pretending-for-real"
  defp pretending(_), do: "just-for-pretending"

  defp rehearsal_form(nil), do: to_form(%{}, as: :rehearsal)

  defp rehearsal_form(draft) do
    to_form(
      %{"words" => draft["text"], "wedging" => get_in(draft, ["wedging", "choice"]) || "center"},
      as: :rehearsal
    )
  end

  defp command_notice(%{"action" => "cancel"}),
    do: "Prospect withdrawn. The ROOMING and prior Standing continue."

  defp command_notice(%{"action" => "rehearse"}),
    do: "Prospective Back Plane appointed. The prior Standing and TURN continue."

  defp command_notice(%{"action" => "furnish"}),
    do: "Qualified computational PRETEND through the signed SEAM. Physical receipt remains held."

  defp command_notice(_), do: nil

  defp prospective_plane(draft) do
    case Passage.back_plane(draft) do
      {:ok, plane} -> plane
      _ -> nil
    end
  end

  defp notice(:fields), do: "Furnish a name, HERE HERE and up to 64 authored marks for this TERM."
  defp notice(:field_source), do: "Refused an unregistered originating Thing."
  defp notice(:region), do: "Appoint a region on the registered Projectioning Cross."
  defp notice(:pocketing), do: "Refused without the elected and particularized ROOMING opening."

  defp notice(:pedal_contact),
    do:
      "The particular pedal missed its appointed finite receiving contact. The Valve and prior B are held."

  defp notice(:grounding_stale),
    do: "Groundward Standing changed. Regard its current Valve before another RE-STEP."

  defp notice(:pittoning_changed),
    do:
      "The draft holds an earlier PITTONING. You may retain it for Regarding or withdraw the draft and Fashion FROM the new appointment."

  defp notice(:reference_changed),
    do:
      "The appointed HERE-HERE has changed. The pinned Tail, held TERM and previous B continue; withdraw this prospect to Fashion from the succeeding reference."

  defp notice(:reference_origin),
    do:
      "The retained HERE-HERE belongs to a previous PITTONING. Appoint the reference FROM the current File File."

  defp notice(:holding_source_changed),
    do: "The scoped incoming source of this Holding changed. The Valve and material remain held."

  defp notice(:wall_pin),
    do:
      "The authored Tail and pinned RE-STEP Wall must refer to the same TERM, source and TURN. The Valve and previous B remain held."

  defp notice(:seam),
    do: "Refused outside the appointed directed SEAM operation. The prior B continues."

  defp notice(:wedging), do: "Refused WEDGING outside the signed appointed choices."
  defp notice(:stale), do: "Refused stale authoritative revision. Regard the current Standing."
  defp notice(:unauthorized), do: "Refused outside the FT Fashioning office."

  defp notice(:reverse_held),
    do: "Refused material reversal. An explicit Human appointment is HELD."

  defp notice(:unrelated), do: "Refused an unrelated TERM or material identity."
  defp notice(:phase), do: "Refused outside the appointed phase. The prior Standing is retained."

  defp notice(:road_limit),
    do:
      "The developed Diagonal B Road has insufficient remaining extent for this particular TERM."

  defp notice(:pocket_limit),
    do: "The interim Tail would exceed the signed Pocketing limit and its 0.10 extent reserve."

  defp notice(:source),
    do:
      "The exact registered source or signed course is unavailable. The prior Standing continues."

  defp notice(_), do: "The private authoritative Standing is unavailable."

  defp material_form(params) do
    retained =
      params
      |> Map.take(~w(name where words region wedging field))
      |> Map.filter(fn {_key, value} -> is_binary(value) && byte_size(value) <= 1024 end)
      |> Map.put_new("wedging", "center")

    to_form(retained, as: :material)
  end

  defp next_fields(%{"standing" => %{"fieldside" => fieldside} = standing}) do
    fields = %{
      "name" => fieldside["name"],
      "where" => fieldside["hereHere"],
      "region" => fieldside["inputRegion"]
    }

    if fieldside["observation"] == "seat" do
      fields
      |> Map.put("field", "seat")
      |> Map.put("wedging", get_in(standing, ["wedging", "choice"]) || "center")
    else
      fields
    end
  end

  defp next_fields(_), do: %{}

  defp number(value),
    do:
      :erlang.float_to_binary(value / 1, decimals: 4)
      |> String.trim_trailing("0")
      |> String.trim_trailing(".")

  defp numbers(values), do: Enum.map_join(values, ", ", &number/1)
end
