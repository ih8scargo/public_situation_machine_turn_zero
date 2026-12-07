defmodule PublicSituationMachineTurnZeroWeb.SeventhReferenceView do
  use PublicSituationMachineTurnZeroWeb, :html

  attr :reading, :map, required: true
  attr :census, :map, required: true
  attr :addresses, :list, required: true
  attr :cell, :map, required: true
  attr :expandable, :boolean, default: false
  attr :compact, :boolean, default: false
  attr :operable, :boolean, default: false

  def account(assigns) do
    assigns =
      assign(assigns,
        wire: if(assigns.compact, do: compact_reference(assigns.reading), else: assigns.reading),
        form: to_form(%{"address" => assigns.cell["id"]}, as: :cage),
        bar: to_form(%{"station" => assigns.reading["bar"]["coordinate"]}),
        limit: PublicSituationMachineTurnZero.Architecture.TransverseRegarding.limit()
      )

    ~H"""
    <details
      id="seventh-reference"
      class="ordinary-upstanding-controls"
      data-reference={Jason.encode!(@wire)}
      data-census={Jason.encode!(@census)}
    >
      <summary>AT REST · CUBICAL cages and SEVEN reference</summary>
      <button
        :if={@expandable}
        type="button"
        id="seventh-exact-reading"
        phx-click="ordinary-reference-full"
        aria-expanded={to_string(!@compact)}
      >
        {if @compact, do: "Full signed reference", else: "Standard reference"}
      </button>
      <p>
        {@census["addresses"]} addresses · {@census["localFaces"]} local face charts · {@census[
          "interiorInterfaces"
        ]} shared interfaces
      </p>
      <p>{@census["curvedInscriptionPositions"]} curved inscription positions</p>
      <.form for={@form} id="seventh-cage-election" phx-change="cage-address">
        <.input field={@form[:address]} type="select" label="Cage address" options={@addresses} />
      </.form>
      <div id="seventh-cage-cell" data-cell={Jason.encode!(@cell)} class="grid gap-1">
        <p>{@cell["id"]} · {Enum.join(@cell["center"], ", ")}</p>
        <ul class="grid grid-cols-1 gap-1 sm:grid-cols-2">
          <li :for={face <- @cell["faces"]} data-cage-face={face["id"]}>
            {String.replace_prefix(face["id"], @cell["id"] <> "/face/", "")} · {face["neighbor"] ||
              "World boundary"}
          </li>
        </ul>
      </div>
      <details>
        <summary>Face appointments and source gaps</summary>
        <ul>
          <li :for={appointment <- Enum.filter(@census["officeAppointments"], & &1["office"])}>
            {appointment["office"]}
          </li>
        </ul>
        <p>
          Two further offices, signed local placement and Cage S-E-A-M stitching require source registrations.
        </p>
      </details>
      <dl class="grid gap-2">
        <div :for={key <- ["three", "four"]}>
          <dt>{@reading[key]["office"]}</dt>
          <dd>Ribbon width {Float.round(@reading[key]["carrier"]["width"], 2)}</dd>
        </div>
        <div>
          <dt>SEVENTH Bar · {@reading["bar"]["lock"]} lock</dt>
          <dd>{@reading["bar"]["coordinate"]} · {@reading["bar"]["degrees"]}°</dd>
        </div>
      </dl>
      <.form :if={@operable} for={@bar} id="seventh-bar-regarding" phx-change="responsive-control">
        <input type="hidden" name="operation" value="bar-regarding" />
        <.input
          field={@bar[:station]}
          id="seventh-bar-coordinate"
          type="range"
          label="Prospective SEVENTH Bar station"
          min={-@limit}
          max={@limit}
          step="1"
        />
      </.form>
      <p :for={inscription <- @reading["inscriptions"]}>
        {inscription["text"]} · {inscription["letters"]}
      </p>
    </details>
    """
  end

  defp compact_reference(reading) do
    reading
    |> Map.drop(~w(inherited seat receivingPan inscriptionAncestry))
    |> update_in(["bar"], &Map.drop(&1, ~w(approaching returning)))
    |> update_in(["bar", "seatedToFold", "constituents"], fn constituents ->
      Map.new(constituents, fn {id, item} ->
        {id, Map.take(item, ~w(source maximumInverseResidual))}
      end)
    end)
    |> update_in(
      ["table", "panelComparison"],
      &Map.take(&1, ~w(source panelIndex maximumInverseResidual))
    )
  end
end
