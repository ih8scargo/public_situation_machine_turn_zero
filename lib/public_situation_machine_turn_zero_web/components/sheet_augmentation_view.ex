defmodule PublicSituationMachineTurnZeroWeb.SheetAugmentationView do
  use PublicSituationMachineTurnZeroWeb, :html

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    SheetAugmentation,
    TheatreStanding
  }

  attr :state, :map, required: true
  attr :side, :string, required: true

  def instrument(assigns) do
    sheet = SheetAugmentation.current(assigns.state)
    profile = SheetAugmentation.profile(assigns.state)
    panel = profile["panel"] || 0

    assigns =
      assign(assigns,
        sheet: sheet,
        exchange: sheet && sheet["exchange"],
        panel: panel,
        appointed: SheetAugmentation.appointment(assigns.state),
        panels: SheetAugmentation.panels(assigns.side),
        form: to_form(fields(sheet), as: :sheet)
      )

    ~H"""
    <details id="theatre-en-voluming" phx-mounted={JS.ignore_attributes("open")}>
      <summary>EN-VOLUMING · inaugural Sheet</summary>
      <p>READY AUGMENTING · Three.js and local glTF / GLB exchange</p>
      <button
        :if={@side == "A" && !@appointed}
        type="button"
        id="sheet-appoint"
        phx-click="card-motor"
        phx-value-operation="sheet_appoint"
      >Appoint FOR USING</button>
      <p :if={@appointed} id="sheet-appointed">Appointed in this signed Holding.</p>
      <div class="diorama-actions" aria-label="Waistband Squares">
        <button
          :for={square <- @panels}
          :if={@side == "A"}
          id={"sheet-panel-#{square["index"]}"}
          phx-click="card-motor"
          phx-value-operation="sheet_panel"
          phx-value-index={square["index"]}
          aria-pressed={to_string(@panel == square["index"])}
          type="button"
        >
          Square {square["index"] + 1}
        </button>
      </div>
      <p id="sheet-panel-office" data-panel={@panel}>{Enum.at(@panels, @panel)["office"]}</p>
      <.form
        :if={@side == "A" && @appointed}
        id="sheet-fashioning"
        for={@form}
        phx-submit="fashion-sheet"
      >
        <input type="hidden" name="sheet[prior]" value={(@sheet && @sheet["id"]) || ""} />
        <div class="theatre-form-grid">
          <.input
            field={@form[:width]}
            type="number"
            label="Width · extents"
            min=".01"
            max="4"
            step="any"
            required
          />
          <.input
            field={@form[:length]}
            type="number"
            label="Length · extents"
            min=".01"
            max="4"
            step="any"
            required
          />
          <.input
            field={@form[:thickness]}
            type="number"
            label="Thickness · extents"
            min=".01"
            max="4"
            step="any"
            required
          />
          <.input
            field={@form[:out]}
            type="number"
            label="OUT BY THIS MUCH"
            min="-4"
            max="4"
            step="any"
            required
          />
          <.input
            field={@form[:up]}
            type="number"
            label="UP BY THIS MUCH"
            min="-4"
            max="4"
            step="any"
            required
          />
          <.input
            field={@form[:across]}
            type="number"
            label="OVER ACROSS BY THIS MUCH"
            min="-4"
            max="4"
            step="any"
            required
          />
          <.input
            field={@form[:pair]}
            type="select"
            label="LOCK two particularizations"
            options={[
              {"OUT and UP", "out-up"},
              {"UP and OVER ACROSS", "up-across"},
              {"OVER ACROSS and OUT", "across-out"}
            ]}
          />
          <.input field={@form[:color]} type="color" label="Sheet color" />
        </div>
        <button type="submit">Fashion a prospective Sheet</button>
      </.form>
      <article
        :if={@sheet}
        id="sheet-reading"
        data-sheet={@sheet["id"]}
        data-standing={@sheet["standing"]}
      >
        <p>{@sheet["id"]} · {@sheet["standing"]} · authored TURN {@sheet["turn"]}</p>
        <p>
          Signed stock {vector(@sheet["dimensions"])} extent · placement {vector(@sheet["placement"])}.
        </p>
        <p>
          Locked {Enum.join(@sheet["bar"]["pair"], " ↔ ")} · finite bar {number(
            @sheet["bar"]["extent"]
          )} extent. The third particularization remains available.
        </p>
        <details>
          <summary>Ordered OUT and UP paths</summary>
          <p>OUT then UP · {Enum.map_join(@sheet["ordered"]["out-up"], " → ", &vector/1)}</p>
          <p>UP then OUT · {Enum.map_join(@sheet["ordered"]["up-out"], " → ", &vector/1)}</p>
          <p>
            IF the local exchange matches and the Motor qualifies, the exact Sheet may continue through the Motor.
          </p>
        </details>
        <svg
          class="sheet-section"
          viewBox="0 0 200 100"
          role="img"
          aria-label="Finite registered Sheet section"
        >
          <polygon
            :for={face <- section(Enum.map(@sheet["vertices"], &CardRelationings.point(&1, @side)))}
            points={face}
            fill={@sheet["material"]["color"]}
            fill-opacity=".4"
            stroke="currentColor"
          />
        </svg>
        <div
          :if={@side == "A" && @sheet["standing"] == "STAGING FOR STANDING"}
          id="sheet-three-preview"
          phx-hook="SheetAugmentation"
          phx-update="ignore"
          data-sheet={Jason.encode!(Map.take(@sheet, ~w(id vertices material)))}
        >
          <canvas aria-label="Three.js view of the registered Sheet"></canvas>
          <p role="status"></p>
          <button type="button" id="sheet-exchange" data-sheet-exchange>Verify glTF and GLB return</button>
        </div>
        <p :if={@exchange["glb"]} id="sheet-exchange-result">
          Server-checked residuals · glTF {number(@exchange["gltf"])} · GLB {number(@exchange["glb"])} · tolerance {number(
            @exchange["tolerance"]
          )} extent
        </p>
        <div
          :if={@side == "A" && @sheet["standing"] == "STAGING FOR STANDING"}
          class="diorama-actions"
        >
          <button
            :if={@exchange["glb"]}
            type="button"
            id="sheet-offer"
            phx-click="card-motor"
            phx-value-operation="sheet_offer"
            phx-value-id={@sheet["id"]}
          >Offer exact Sheet to the Motor</button>
          <button
            type="button"
            id="sheet-withdraw"
            phx-click="card-motor"
            phx-value-operation="sheet_withdraw"
            phx-value-id={@sheet["id"]}
          >Relinquish prospect</button>
        </div>
      </article>
    </details>
    """
  end

  attr :face, :string, required: true
  attr :selected, :integer, required: true

  attr :signed_selection, :boolean, default: false

  def waistband(assigns) do
    %{squares: squares, wedges: wedges} = SheetAugmentation.waistband(assigns.face)
    {x, y} = TheatreStanding.screen(hd(squares)["center"], assigns.face)

    assigns =
      assign(assigns,
        squares: squares,
        colors:
          Enum.map(
            PublicSituationMachineTurnZero.Architecture.FurnishingSurface.squares(),
            &elem(&1, 2)
          ),
        wedges:
          for(wedge <- wedges, edge <- Enum.take(wedge["edges"], 4), do: {wedge["office"], edge}),
        x: x,
        y: y
      )

    ~H"""
    <g
      id="sheet-waistband"
      data-diorama-controls
      aria-label="Four waistband Squares and three transitions"
    >
      <polyline
        :for={square <- @squares}
        data-waistband-square={square["index"] + 1}
        points={
          Enum.map_join(square["waistband"], " ", fn p ->
            {x, y} = TheatreStanding.screen(p, @face)
            "#{x},#{y}"
          end)
        }
        stroke={Enum.at(@colors, square["index"])}
        fill="none"
      />
      <polyline
        :for={{office, [a, b]} <- @wedges}
        data-posture={office}
        points={
          Enum.map_join([a, b], " ", fn point ->
            {x, y} = TheatreStanding.screen(point, @face)
            "#{x},#{y}"
          end)
        }
        class="sheet-waistband-wedge"
      >
        <title>{office}</title>
      </polyline>
      <g transform={"translate(#{@x - 46} #{@y + 8})"}>
        <g
          :for={square <- @squares}
          data-surface-square={square["index"] + 1}
          style={"--square-color: #{Enum.at(@colors, square["index"])}"}
          transform={"translate(#{square["index"] * 24} 0)"}
        >
          <rect
            id={"sheet-globe-panel-#{square["index"]}"}
            width="19"
            height="19"
            rx="3"
            class={["sheet-globe-panel", square["index"] == @selected && "selected"]}
            role="button"
            tabindex="0"
            aria-label={
              Enum.at(
                [
                  "ONE · CLASPING",
                  "TWO · UN-CLASPING",
                  "THREE · RE-STEP",
                  "FOUR · Reciprocal Bearing"
                ],
                square["index"]
              )
            }
            aria-pressed={to_string(square["index"] == @selected)}
            phx-click={if @signed_selection, do: "card-motor", else: "shellhouse-square"}
            phx-keydown={if @signed_selection, do: "card-motor", else: "shellhouse-square"}
            phx-key="Enter"
            phx-value-operation="sheet_panel"
            phx-value-index={square["index"]}
          />
          <text x="6" y="13" pointer-events="none">{square["index"] + 1}</text>
        </g>
      </g>
    </g>
    """
  end

  defp section(vertices) do
    points = Enum.map(vertices, fn [x, y, z] -> {x + 0.6 * z, -y + 0.3 * z} end)
    {min_x, max_x} = points |> Enum.map(&elem(&1, 0)) |> Enum.min_max()
    {min_y, max_y} = points |> Enum.map(&elem(&1, 1)) |> Enum.min_max()
    scale = min(180 / max(max_x - min_x, 0.001), 80 / max(max_y - min_y, 0.001))

    for vertices <- [
          [0, 1, 3, 2],
          [0, 4, 5, 1],
          [1, 5, 7, 3],
          [4, 6, 7, 5],
          [2, 3, 7, 6],
          [0, 2, 6, 4]
        ] do
      Enum.map_join(vertices, " ", fn index ->
        {x, y} = Enum.at(points, index)
        "#{10 + (x - min_x) * scale},#{10 + (y - min_y) * scale}"
      end)
    end
  end

  defp fields(nil),
    do: %{
      "width" => "1",
      "length" => "1",
      "thickness" => "0.05",
      "out" => "0",
      "up" => "0",
      "across" => "0",
      "pair" => "out-up",
      "color" => "#86b7a6"
    }

  defp fields(sheet) do
    [width, length, thickness] = sheet["dimensions"]

    Map.merge(sheet["particularizations"], %{
      "width" => width,
      "length" => length,
      "thickness" => thickness,
      "pair" => Enum.join(sheet["bar"]["pair"], "-"),
      "color" => sheet["material"]["color"]
    })
  end

  defp vector(values), do: "(" <> Enum.map_join(values, ", ", &number/1) <> ")"
  defp number(value), do: :erlang.float_to_binary(value * 1.0, decimals: 7)
end
