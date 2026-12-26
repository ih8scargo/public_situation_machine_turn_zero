defmodule PublicSituationMachineTurnZeroWeb.CardThresholdView do
  use PublicSituationMachineTurnZeroWeb, :html

  alias PublicSituationMachineTurnZero.Architecture.CardThreshold

  attr :read, :map, required: true
  attr :folder, :map, default: nil
  attr :diorama, :boolean, default: false

  def compose(assigns) do
    active = assigns.read.threshold_c
    address = (active.reference && active.reference["sourceAddress"]) || ["", ""]
    [u, v] = address

    assigns =
      assign(assigns,
        active: active,
        source: CardThreshold.source(),
        ordinal: assigns.read.card["ordinal"],
        side: assigns.read.side,
        rooming: to_form(%{"name" => ""}, as: :rooming),
        purchase: to_form(%{"u" => u, "v" => v}, as: :purchase)
      )

    ~H"""
    <section
      :if={@ordinal in [2, 3, 5, 6, 7, 8, 9]}
      id="card-twentieth-c"
      aria-label="Originating HERE HERE and continuing Relationings"
    >
      <p id="card-originating-here" data-world={Jason.encode!(@source["here"]["center"])}>
        HERE HERE FROM UP UPON THIS HERE SQUARE · {signed(@source["here"]["center"])}.
        Groundward offset {signed(@source["here"]["fromGround"])}.
      </p>
      <p id="card-up-out">
        {@source["wording"]}. UP BY is FOR Standing. OUT BY is FOR Projectioning.
      </p>
      <p :if={@ordinal in [2, 5, 7, 8]} id="card-slate">
        <strong>Slate · Face of the TAMPING Thing.</strong>
        The Slate is the invariant Projectioning face through which material may be RE-Referenced.
        Native reference {signed(@source["slate"]["center"])}. The inherited .62 Square section retains the same plane.
        Near and far Glass faces and the actual Monitor retain their own planes.
      </p>

      <div :if={@ordinal in [2, 7, 8]} class="card-actions">
        <button
          id="card-slate-aperture"
          type="button"
          phx-click="card-motor"
          phx-value-operation="preview_aperture"
          aria-pressed={to_string(@active.bellows != nil)}
        >
          Regard the Bellows aperture · PRETEND
        </button>
        <p :if={@active.bellows} id="card-slate-window">
          Registered Bellows {@active.bellows["angle"]}°. The same Slate Face holds while the inherited sample stands ALONG THROUGH the compared window.
        </p>
      </div>

      <section :if={@ordinal in [2, 3, 5, 9]} id="card-pocketing" aria-labelledby="card-cob-questions">
        <h3 id="card-cob-questions">THIS ONE STEWARDLY CO-CAPTAIN COB</h3>
        <p :if={!@active.rooming && !@diorama} id="card-rooming-inquiry">
          {@source["questions"]["rooming"]}
        </p>
        <.form
          :if={!@active.rooming && @side == "A" && @folder && !@diorama}
          for={@rooming}
          id="card-rooming-form"
          phx-submit="card-rooming"
        >
          <.input
            field={@rooming[:name]}
            type="text"
            label="Standing FROM HERE"
            maxlength={160}
            required
          />
          <button type="submit">Furnish my ROOMING</button>
        </.form>
        <p :if={!@folder && @side == "A"}>
          Tap the Glass to recover or initiate your Groundward Holding.
        </p>
        <p :if={@active.rooming} id="card-rooming-standing">
          ROOMING · {@active.rooming["name"]}.
          <span :if={!@diorama}>{@source["questions"]["pocketing"]}</span>
        </p>
        <div :if={@side == "A"} class="card-actions" aria-label="Prospective Pocketings">
          <button
            :for={{pocket, index} <- Enum.with_index(@source["pockets"])}
            id={"card-pocket-#{index + 1}"}
            type="button"
            phx-click="card-motor"
            phx-value-operation="elect_pocket"
            phx-value-id={pocket["key"]}
            aria-pressed={to_string(@active.pocket != nil && @active.pocket["key"] == pocket["key"])}
          >Elect inherited Pocketing {index + 1} · PRETEND</button>
        </div>
        <div :if={@active.pocket} id="card-pocketing-standing" data-source={@active.pocket["key"]}>
          <p>{@active.pocket["key"]} · prospective Standing · {@active.pocket["road"]}</p>
          <button
            id="card-regard-pocket"
            type="button"
            phx-click="card-motor"
            phx-value-operation="regard_pocket"
          >
            Regard this Pocketing
          </button>
          <.form
            :if={@side == "A"}
            for={@purchase}
            id="card-particularize-form"
            phx-submit="card-particularize"
          >
            <.input field={@purchase[:u]} type="number" step="any" label="Signed TWO u" required />
            <.input field={@purchase[:v]} type="number" step="any" label="Signed TWO v" required />
            <button type="submit">Particularize HERE HERE</button>
          </.form>
          <p
            :if={@active.reference}
            id="card-particular"
            data-world={Jason.encode!(@active.reference["point"])}
          >
            Particular HERE HERE {signed(@active.reference["point"])}.
            Originating HERE coordinates {signed(@active.reference["inHereBasis"])}.
            View {@side} {signed(@active.reference["localView"])}.
            Inherited Pocketing chart TURN {@active.reference["sourceTurn"]}.
          </p>
          <p :if={@active.reference && @read.state["piece"]} id="card-slate-material">
            Held PRETEND material {@read.state["piece"]["id"]} · origin {@read.state["piece"][
              "source"
            ]}.
            The particular HERE HERE changes the comparison purchase.
          </p>
        </div>
        <details id="card-looking-inquiry" phx-mounted={JS.ignore_attributes("open")}>
          <summary>Looking FOR, Finding and Correspondencing · developing draft</summary>
          <p>{@source["questions"]["looking"]}</p>
        </details>
      </section>

      <div :if={@ordinal in [2, 7, 8]} id="card-interpolation">
        <div class="card-actions" aria-label="Embodied Interpolationing">
          <button
            :for={{member, index} <- Enum.with_index(@source["material"])}
            type="button"
            id={"card-interpolate-#{index}"}
            phx-click="card-motor"
            phx-value-operation="interpolate"
            phx-value-index={index}
            aria-pressed={
              to_string(
                @active.interpolation != nil &&
                  @active.interpolation["fraction"] == member["fraction"]
              )
            }
          >{round(member["fraction"] * 100)}%</button>
        </div>
        <p
          :if={@active.interpolation}
          id="card-interpolation-reading"
          data-fraction={@active.interpolation["fraction"]}
        >
          PRETEND Interpolationing · {round(@active.interpolation["fraction"] * 100)}% ·
          ordered corner span {quantity(hd(@active.interpolation["chordEdges"]))}.
          The Slate and the inherited geometry AT REST retain their references.
        </p>
      </div>

      <div :if={@ordinal in [3, 5, 6, 9]} id="card-threshold-c">
        <p>
          <strong>Tongue at the Threshold.</strong>
          Signed .90–ONE Footing interval ↔ signed .94–1.04 axle/Pan interval.
          Native Pan station {@source["tongue"]["pan"]["station"]} refuses at {@source["tongue"][
            "pan"
          ]["margin"]} extent.
        </p>
        <div class="card-actions" aria-label="Signed Tongue interval">
          <button
            :for={{sample, index} <- Enum.with_index(@source["tongue"]["chartSamples"])}
            id={"card-tongue-sample-#{index}"}
            type="button"
            phx-click="card-motor"
            phx-value-operation="tongue_sample"
            phx-value-index={index}
            aria-pressed={to_string(@active.tongue["t"] == sample["t"])}
          >
            {round(sample["t"] * 100)}%
          </button>
        </div>
        <p id="card-tongue-chart" data-parameter={@active.tongue["t"]}>
          Footing {signed(@active.tongue["footing"])} ↔ axle/Pan {signed(@active.tongue["axle"])}.
        </p>
        <p :if={@ordinal in [3, 5, 9]}>
          The far Glass Pane affords FROM Standing ({signed(@source["seam"]["far"])}).
          Look from NINTH at its registered Perch {signed(@source["seam"]["perch"])}.
          The exact TENTH Segmentationing corner is YELLOW.
        </p>
        <div :if={@ordinal in [3, 5, 9]} class="card-actions">
          <button
            id="card-seam-back"
            type="button"
            phx-click="card-motor"
            phx-value-operation="seam_half"
            phx-value-delta="-1"
            disabled={@active.seam_half == 0}
          >Return one HALF</button>
          <button
            id="card-seam-half"
            type="button"
            phx-click="card-motor"
            phx-value-operation="seam_half"
            phx-value-delta="1"
            disabled={@active.seam_half == length(@source["seam"]["halfSections"])}
          >Regard one HALF through the SEAM</button>
          <output
            id="card-seam-reading"
            data-halves={@active.seam_half}
            data-chart={@active.seam.scope.chart}
            data-revision={@active.seam.scope.revision}
            data-consumed={@active.seam.consumed}
            data-remaining={@active.seam.remaining}
            data-terminal={to_string(@active.seam.terminal)}
            aria-live="polite"
          >
            {@active.seam.consumed} of {Float.round(@active.seam.total, 9)} EX-TENT regarded · {Float.round(
              @active.seam.remaining,
              9
            )} EX-TENT remaining · PRETEND
          </output>
        </div>
        <button
          id="card-ready-threshold"
          type="button"
          phx-click="card-motor"
          phx-value-operation="ready_threshold"
        >
          Regard the Tongue in READYING-MENTING
        </button>
        <p :if={@active.ready} id="card-ready-reading">
          READYING-MENTING at the particular HERE HERE. The signed Needle direction is {signed(
            @source["tongue"]["needle"]["from"]
          )} and its proper reciprocal chart is {signed(@source["tongue"]["needle"]["reciprocal"])}.
          Qualified engagement, installed flip and secured next Landinging remain HELD.
        </p>
      </div>
      <p :if={@ordinal in [5, 8]} id="card-yt-mouthing">
        THIS ONE CONSTITUTIONING HUMAN is the field-side carrier FOR Appointmenting TOWARD YT.
        Voicing Boxing, Mouthing, Needle and CUBICAL Letter Cage retain their own offices.
        The Sounding Cup at {signed(@source["tongue"]["cup"]["center"])} retains the reciprocal Bearing {signed(
          @source["tongue"]["cup"]["signedBearing"]
        )} through its inherited acquisitions.
      </p>
    </section>
    """
  end

  defp quantity(number), do: :erlang.float_to_binary(number * 1.0, decimals: 3)
  defp signed(point), do: Enum.map_join(point, ", ", &quantity/1)
end
