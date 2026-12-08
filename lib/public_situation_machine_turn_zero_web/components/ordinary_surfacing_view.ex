defmodule PublicSituationMachineTurnZeroWeb.OrdinarySurfacingView do
  use PublicSituationMachineTurnZeroWeb, :html

  attr :rows, :list, required: true
  attr :registration, :map, default: nil
  attr :cell, :map, default: nil
  attr :resource_open, :boolean, default: false
  attr :folder, :map, default: nil
  attr :refusal, :string, default: nil

  def account(assigns) do
    assigns =
      assign(assigns, :resource, get_in(Enum.at(assigns.rows, 1), ["forward", "resource"]))

    ~H"""
    <details
      id="ordinary-directed-standing"
      class="ordinary-upstanding-controls"
      open={@resource_open}
    >
      <summary>Ordinary Standing · Landinging, STAGING and Return</summary>
      <ol id="ordinary-staging-layers" class="grid gap-3">
        <li
          :for={row <- Enum.take(@rows, 3)}
          id={"ordinary-layer-#{row["id"]}"}
          data-reading={Jason.encode!(row["forward"])}
        >
          <strong>{row["office"]}</strong>
          <p>{row["for"]} · {row["toward"]}</p>
          <p :if={row["forward"]["angleDegrees"]}>
            Prepared Door {Float.round(row["forward"]["angleDegrees"], 2)}°
          </p>
          <p :if={row["forward"]["bearing"] != nil}>
            Bearing {row["forward"]["bearing"]}° · {row["forward"]["aperture"]}
          </p>
          <p :if={row["id"] == "situation" && @registration} id="ordinary-tail-purchase">
            {row["forward"]["tailOffice"]} held · {row["forward"]["closureStanding"]}
            {row["forward"]["closureRefusal"]}
          </p>
          <p :if={row["forward"]["prospectivePinning"]} id="ordinary-prospective-pinning">
            {@registration && row["forward"]["headOffice"]} · prospective PINNING {Enum.map_join(
              row["forward"]["prospectivePinning"],
              ", ",
              &to_string/1
            )}
          </p>
          <p :if={row["forward"]["reZippering"]} id="ordinary-re-zippering">
            {row["forward"]["reZippering"]["office"]} · {row["forward"]["reZippering"]["standing"]}
          </p>
          <p :if={row["id"] == "situation" && @registration}>
            Historical Road comparison · {row["forward"]["tailContact"]} {row["forward"][
              "tailRefusal"
            ]}
            <span :if={row["forward"]["tailPurchase"] != nil}>
              · {Float.round(row["forward"]["tailPurchase"], 2)}°
            </span>
          </p>
          <p :if={row["id"] == "situation" && @cell}>
            {@cell["id"]} · directed lattice-to-carrier correspondence awaiting source
          </p>
          <p :if={row["id"] == "situation" && row["forward"]["seamRefusal"]}>
            {row["forward"]["seamRefusal"]}
          </p>
          <p :if={row["id"] == "fresh"}>
            {if row["forward"]["ready"],
              do: "Fresh String staged",
              else: "Fresh String awaiting Fashioning"} · TURN {row["forward"]["precedingTurn"]}
          </p>
        </li>
      </ol>
      <div :if={@folder} id="ordinary-resource-folder" class="mt-3">
        <p>{@folder["label"] || "Groundward resource folder"}</p>
        <ul class="flex flex-wrap gap-2">
          <li :if={@folder["parent"]}>
            <button
              type="button"
              phx-click="ordinary-resource"
              phx-value-action="folder"
              phx-value-id={@folder["parent"]}
            >Parent folder</button>
          </li>
          <li :for={resource <- @folder["children"] || []} :if={resource["kind"] != "callable"}>
            <button
              type="button"
              id={"ordinary-resource-#{resource["id"]}"}
              phx-click="ordinary-resource"
              phx-value-action={if resource["kind"] == "folder", do: "folder", else: "read"}
              phx-value-id={resource["id"]}
            >{resource["label"]}</button>
          </li>
        </ul>
        <p :if={@resource} id="ordinary-resource-reading">
          {@resource["label"]} · {@resource["revision"]}
        </p>
        <p :if={@refusal} role="status">{@refusal}</p>
      </div>
      <dl id="ordinary-directed-surfacing" class="mt-3 grid gap-3">
        <div :for={row <- Enum.drop(@rows, 3)} id={"ordinary-surface-#{row["id"]}"}>
          <dt>{row["office"]}</dt>
          <dd class="text-sm">{row["for"]} · TOWARD {row["toward"]}</dd>
          <dd class="text-sm">{row["source"]}</dd>
          <dd :if={row["forward"]["hereHere"]} class="text-sm">
            HERE-HERE {Enum.map_join(row["forward"]["hereHere"], ", ", &to_string/1)} · chart {row[
              "towardFrame"
            ]}
          </dd>
          <dd :if={row["refusal"]} class="text-sm">{row["refusal"]}</dd>
        </div>
      </dl>
    </details>
    """
  end
end
