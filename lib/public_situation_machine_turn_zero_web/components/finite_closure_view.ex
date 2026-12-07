defmodule PublicSituationMachineTurnZeroWeb.FiniteClosureView do
  use PublicSituationMachineTurnZeroWeb, :html

  attr :reading, :map, required: true
  attr :probe, :any, required: true
  attr :operable, :boolean, required: true

  def account(assigns) do
    assigns = assign(assigns, :current_token, assigns.reading["token"])

    ~H"""
    <details
      id="finite-ribbon-closure"
      class="ordinary-upstanding-controls"
      open={@probe != nil}
      data-closure={Jason.encode!(@reading)}
    >
      <summary>Finite Ribbon passageway</summary>
      <p>
        {if(@reading["firstUnclosed"],
          do: "First unclosed handoff " <> @reading["firstUnclosed"],
          else: "Prepared reference"
        )} · {@reading["standing"]}
      </p>
      <ol class="grid gap-3">
        <li :for={row <- @reading["rows"]} id={"finite-handoff-" <> row["id"]}>
          <strong>{row["id"]} · {row["office"]}</strong>
          <p :if={row["qualification"]}>
            {row["disposition"]} · occupied {row["qualification"]["consequential"]}
          </p>
          <p>{row["refusal"]}</p>
          <details>
            <summary>Source, measurement and required registrations</summary>
            <p class="break-words">{row["source"]}</p>
            <p>{measurement(row["id"], row["result"])}</p>
            <ul class="list-disc ps-5">
              <li :for={field <- row["required"]} class="break-words">{field}</li>
              <li :for={check <- get_in(row, ["qualification", "checks"]) || []} class="break-words">
                {check["field"]} · {check["state"]}
              </li>
            </ul>
          </details>
          <button
            :if={@operable}
            id={"finite-check-" <> row["id"]}
            type="button"
            class="touch-manipulation"
            phx-click="finite-closure"
            phx-value-token={@reading["token"]}
            phx-value-station={row["id"]}
          >
            Check {row["id"]} purchase
          </button>
        </li>
      </ol>
      <%= case @probe do %>
        <% {token, {:ok, row}} when token == @current_token -> %>
          <p id="finite-probe-result" role="status" data-probe={Jason.encode!(row)}>
            {row["id"]} · {row["disposition"]} · {row["refusal"]}
          </p>
        <% {_, {:error, reason}} -> %>
          <p id="finite-probe-refusal" role="status">{reason}</p>
        <% _ -> %>
      <% end %>
    </details>
    """
  end

  defp measurement("P1", result),
    do:
      "Native Ribbon width #{coordinate(result["width"])}. The carrier thickness is unregistered."

  defp measurement("P2", result),
    do: "Distinct inherited quarter/Bellows contacts #{result["distinctContacts"]}."

  defp measurement("P3", result) do
    %{uv: [u, v], parameter: t} = result["nativeQuarterChart"]

    comparison =
      "Native quarter at (#{coordinate(u)}, #{coordinate(v)}), parameter #{coordinate(t)}."

    if result["acquiredTerminalDistance"] do
      comparison <>
        " Acquired terminal distance #{coordinate(result["acquiredTerminalDistance"])}."
    else
      comparison
    end
  end

  defp measurement("P4", result),
    do: "Native HALF extent #{coordinate(result["halfExtentReference"])}."

  defp measurement("P5", result),
    do: "Station 24 signed Pan margin #{coordinate(result["margin"])}."

  defp measurement("P6", result),
    do: "Native DOWN/OUT displacement #{coordinates(result["displacement"])}."

  defp measurement("P7", %{"clearances" => values}),
    do: "Point Footing margins #{coordinates(values)}."

  defp measurement("P7", _), do: "Elect the receiving Pocketing for its point Footing margins."

  defp measurement("P8", _),
    do: "The mounted section and its loaded axial transport are unregistered."

  defp coordinates(values), do: Enum.map_join(values, ", ", &coordinate/1)
  defp coordinate(number), do: Float.round(number * 1.0, 6)
end
