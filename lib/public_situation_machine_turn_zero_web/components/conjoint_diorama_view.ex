defmodule PublicSituationMachineTurnZeroWeb.ConjointDioramaView do
  use PublicSituationMachineTurnZeroWeb, :html

  attr :model, :map, required: true
  attr :side, :string, required: true
  attr :primary, :boolean, required: true
  attr :furnishing, :map, required: true
  attr :active, :map, default: nil
  attr :publication, :map, default: nil
  attr :next, :map, default: nil
  attr :turn, :integer, required: true

  def standing(assigns) do
    history = assigns.model.history
    piece = if history, do: history.piece
    record = if history, do: history.record

    assigns =
      assign(assigns,
        piece: piece,
        record: record
      )

    ~H"""
    <section
      id="conjoint-standing"
      class="conjoint-standing"
      data-machine="CLASPED"
      data-phase={@model.phase}
      data-occupied={to_string(@model.seat["taken"])}
      data-valve={@model.valve}
      data-posture={@furnishing.posture}
      data-material={@piece && @piece["id"]}
      data-digest={@piece && @piece["conjoint"]["digest"]}
      data-aperture={@record && get_in(@record, ["aperture", "aperture"])}
    >
      <header>
        <h3>CLASPED · {@model.phase}</h3>
        <p>
          {if @model.seat["taken"], do: "You are clasped WITHIN.", else: "Seat available."} Valve {@model.valve}.
        </p>
      </header>

      <div class="diorama-actions" aria-label="Reciprocal Regardings">
        <button
          :for={face <- ["A", "B"]}
          id={"conjoint-face-" <> face}
          type="button"
          phx-click="theatre-face"
          phx-value-face={face}
          aria-pressed={to_string(@side == face)}
        >{if face == "A", do: "Appointed Regarding", else: "Reciprocal Bearing"}</button>
      </div>

      <div :if={@primary} class="diorama-actions">
        <button
          :if={!@model.seat["taken"]}
          id="theatre-take-seat"
          type="button"
          phx-click="card-motor"
          phx-value-operation="take_seat"
        >Take the Seat</button>
        <button
          :if={@model.seat["taken"]}
          id="theatre-leave-seat"
          type="button"
          phx-click="card-motor"
          phx-value-operation="leave_seat"
        >Leave the Seat</button>
        <button
          :if={@model.seat["taken"] && !@model.seat["puffed"]}
          id="theatre-puff"
          type="button"
          phx-click="card-motor"
          phx-value-operation="puff_seat"
        >Furnish PUFFING</button>
        <button
          :if={@model.seat["taken"] && @model.valve == "CLOSED"}
          id="conjoint-valve-open"
          type="button"
          phx-click="card-motor"
          phx-value-operation="conjoint_valve_open"
        >Reopen Valve</button>
      </div>

      <div :if={@primary} class="diorama-actions">
        <button
          :if={@model.phase == "STANDING FOR STAGING"}
          id="theatre-stage"
          type="button"
          phx-click="card-motor"
          phx-value-operation="stage_clasped"
          phx-value-id={@piece["id"]}
        >Stage this exact String</button>
        <button
          :if={@active && @active["receivingPurchase"] && !@active["purchaseTaken"]}
          id="theatre-receive"
          type="button"
          phx-click="card-motor"
          phx-value-operation="take_receiving_purchase"
          phx-value-id={@active["material"]}
        >COB takes up the receiving Purchase Angle</button>
        <button
          :if={@publication && @active}
          id="theatre-re-step"
          type="button"
          phx-click="card-motor"
          phx-value-operation="open_pocket"
          phx-value-id={@next["key"]}
          phx-value-preceding={@turn}
        >
          {if @active["standing"] == "PROVISIONALLY PINNED",
            do: "Confirm and RE-ZIPPER",
            else: "PRETEND RE-STEP"}
        </button>
      </div>

      <figure :if={@piece} id="conjoint-material">
        <figcaption>THE SAME STRING · Gallery WEDGING and Table</figcaption>
        <p>{@piece["text"]}</p>
        <p :if={@record && @record["aperture"]}>ROUNDABOUT · FROM DOWN UNDER · qualified PRETEND</p>
      </figure>

      <PublicSituationMachineTurnZeroWeb.FurnishingSurfaceView.table
        model={@furnishing}
        primary={@primary}
      />

      <details id="conjoint-valve" phx-mounted={JS.ignore_attributes("open")}>
        <summary>Little flap · Valve · lawful ROUNDABOUT way</summary>
        <p>
          The Valve closes upon seating. The curving Gallery WEDGING can appear closed.
          The established upper passage through it remains available to the qualified PRETEND Motor.
        </p>
        <p>
          Little flap at the native Valve {@side} {vector(@model.valve_site)}. Physical hinge, loaded clearance and airflow are unqualified.
        </p>
        <p>
          Tongue ONE → ZERO · DOWN AND ACROSS · from sacral PITTONING toward the same Cushion–COB UP ON the Table.
          The local Station 24 margin is {number(@model.local.native_margin)} extent.
        </p>
        <p>
          Airiness Gauge · {airiness(@piece, @model.seat)}.
          VOICING BOXING through Mixing and the Inkwell at {vector(@model.inkwell)} toward the Slate furnishes the String's relief correspondence.
          Physical transmission and pressure remain unmeasured.
        </p>
        <p>
          Footing loaded margins {vector(@model.footing.loaded)}.
          Table contact is {number(@model.support.contact)} extent from its support plane and {number(
            @model.support.bore_exclusion
          )} outside the bore. THROUGH fit remains YELLOW.
        </p>
      </details>

      <details id="conjoint-understage" phx-mounted={JS.ignore_attributes("open")}>
        <summary>Understage · exact String, segmentationing and geometry</summary>
        <p :if={@model.all == []}>Furnish a String in this Diorama to recover it here.</p>
        <article
          :for={entry <- @model.all}
          id={"conjoint-understage-" <> to_string(entry.piece["occasion"])}
          data-material={entry.piece["id"]}
          data-digest={entry.piece["conjoint"]["digest"]}
        >
          <h4>FROM TURN {entry.piece["conjoint"]["from"]} · {entry.piece["id"]}</h4>
          <p>{entry.piece["text"]}</p>
          <p>FROM {inspect(entry.piece["conjoint"]["anchor"])}</p>
          <section
            :for={held <- entry.turns}
            id={"conjoint-turn-#{held["index"]}"}
            data-anchor={Jason.encode!(held["anchored"]["index"])}
            data-needle={Jason.encode!(held["plane"]["needle"])}
          >
            <h5>TURN {held["index"]} · {held["aperture"]} · AT {vector(held["address"])}</h5>
            <p>
              PIN {vector(held["plane"]["needle"]["pin"])} toward {vector(held["origin"])} · Square {held[
                "plane"
              ]["needle"]["square"] + 1}.
            </p>
            <p :if={held["surface"]} data-surface={Jason.encode!(held["surface"])}>
              FOUR {vector(held["surface"]["four"])} · Regarded FROM FIVE {vector(
                held["surface"]["five"]
              )} · {String.upcase(held["surface"]["order"])} · locked {String.upcase(
                held["surface"]["pair"]
              )}.
            </p>
            <p>
              Inherited Purchase {number(held["plane"]["needle"]["purchase"]["signedDegrees"])}° · SIX {number(
                held["anchored"]["six"]
              )} extent.
            </p>
          </section>
          <button
            :if={entry.record && entry.record["confirmation"]}
            type="button"
            id={"conjoint-reference-#{entry.piece["occasion"]}"}
            phx-click="card-motor"
            phx-value-operation="conjoint_reference"
            phx-value-id={entry.piece["id"]}
          >RE-Reference this confirmed String</button>
          <button
            :if={@primary && !@active && entry.record && entry.record["confirmation"]}
            type="button"
            id={"surface-refashion-#{entry.piece["occasion"]}"}
            phx-click="card-motor"
            phx-value-operation="surface_refashion"
            phx-value-id={entry.piece["id"]}
          >Refashion this exact String</button>
        </article>
      </details>

      <details id="conjoint-framing" phx-mounted={JS.ignore_attributes("open")}>
        <summary>NINTH and ELEVENTH · accumulated Footings</summary>
        <div class="diorama-actions">
          <button
            :for={
              {id, label} <- [{"ordinary", "Ordinary"}, {"ninth", "NINTH"}, {"eleventh", "ELEVENTH"}]
            }
            id={"conjoint-regard-" <> id}
            type="button"
            phx-click="card-motor"
            phx-value-operation="theatre_regarding"
            phx-value-office={id}
            aria-pressed={to_string(@model.reading == id)}
          >{label}</button>
        </div>
        <p
          id="conjoint-recursion"
          data-zero={Jason.encode!(@model.recursion.zero)}
          data-camera={Jason.encode!(@model.recursion.camera)}
          data-completed={length(@model.recursion.completed)}
        >
          COB ZERO {vector(@model.recursion.zero)} · NINTH camera {vector(@model.recursion.camera)}.
          Originating floor {vector(@model.recursion.floor)} · ceiling {vector(
            @model.recursion.ceiling
          )}.
          Highest registered Footing {vector(@model.recursion.maximum.point)} at TURN {@model.recursion.maximum.turn}.
          Approaching floor {vector(@model.recursion.approaching_floor)} FOR the next framing. {if @model.recursion.completed ==
                                                                                                     [],
                                                                                                   do:
                                                                                                     "Acquisition of the whole-framing ceiling remains open.",
                                                                                                   else:
                                                                                                     "The attained ceiling furnishes the next floor FOR Regarding."}
        </p>
      </details>
    </section>
    """
  end

  defp airiness(%{"text" => _}, %{"equalized" => true}),
    do: "PUFF furnished and Words in correspondence"

  defp airiness(_, %{"equalized" => true}), do: "PUFF furnished FOR VOICING BOXING"
  defp airiness(%{"text" => _}, _), do: "Words retained from the material occasion"
  defp airiness(_, _), do: "AT REST"

  defp number(n) when is_number(n), do: :erlang.float_to_binary(n * 1.0, decimals: 6)
  defp vector(p), do: Enum.map_join(p, ", ", &number/1)

  attr :model, :map, required: true
  attr :state, :map, required: true
  attr :primary, :boolean, required: true

  def groundward_voice(assigns) do
    assigns =
      assign(assigns,
        active: PublicSituationMachineTurnZero.Architecture.ClaspedPassage.active(assigns.state),
        turn: assigns.model.turn,
        voice: to_form(%{"text" => assigns.model.furnishing.state["text"]}, as: :voice)
      )

    ~H"""
    <.form
      :if={
        @primary && !@active &&
          @model.conjoint.phase != "STANDING FOR STAGING"
      }
      id="conjoint-voice"
      for={@voice}
      phx-change="surface-text"
      phx-submit="conjoint-voice"
    >
      <input type="hidden" name="voice[turn]" value={@turn} />
      <.input
        field={@voice[:text]}
        type="textarea"
        label="VOICING BOXING · STAGING"
        maxlength="4096"
        phx-debounce="150"
        required
      />
      <button type="submit" disabled={!@model.conjoint.seat["equalized"]}>Furnish this String</button>
    </.form>
    """
  end
end
