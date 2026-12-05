defmodule PublicSituationMachineTurnZero.Grounding.SixteenthApproach do
  @moduledoc """
  Conjoint preparation and explicitly exercised originating PITTONING.

  The native chart stands available at every TURN. A private Human appointment
  binds a registered Folder File and its particular File File to the complete
  chart and retains the immediately preceding appointment in that lane.
  """

  alias PublicSituationMachineTurnZero.Grounding.Resources

  @authority Path.expand(
               "../../../docs/architecture/inspectioning/one-working-machine/sixteenth-approach.json",
               __DIR__
             )
  @external_resource @authority
  @approach @authority |> File.read!() |> Jason.decode!()
  @bearings ["XT TOWARD YT", "OVER ACROSS"]
  @file_kinds ["text", "structured"]

  def approach, do: Map.put(@approach, "disposition", "prepared")

  def file_choices(%{"children" => children}),
    do: Enum.filter(children, &(&1["kind"] in @file_kinds))

  def file_choices(_), do: []

  def active(%{"scope" => scope, "lanes" => lanes}), do: get_in(lanes, [scope, "pittoning"])

  def appoint(lane, scope, %{"file" => file_id, "bearing" => bearing, "expected" => expected})
      when bearing in @bearings and is_integer(expected) do
    with %{"id" => folder_id} <- lane["folder"],
         {:ok, folder} <- Resources.select(scope, folder_id, folder_id),
         {:ok, %{"kind" => kind} = file} when kind in @file_kinds <-
           Resources.select(scope, folder_id, file_id) do
      previous = lane["pittoning"]

      if match?(%{"folder" => ^folder, "file" => ^file, "bearing" => ^bearing}, previous) do
        {:error, :same_pittoning}
      else
        record = record(scope, folder, file, bearing, expected + 1, previous)
        trail = Map.get(lane, "earlierPittonings", []) ++ List.wrap(previous)
        {:ok, Map.merge(lane, %{"pittoning" => record, "earlierPittonings" => trail})}
      end
    else
      _ -> {:error, :pittoning_file}
    end
  end

  def appoint(_lane, _scope, _command), do: {:error, :pittoning_bearing}

  defp record(scope, folder, file, bearing, revision, previous) do
    predecessor = if previous, do: previous["id"]
    version = @approach["revision"]

    digest =
      [
        version,
        revision,
        scope,
        folder["revision"],
        file["id"],
        file["revision"],
        bearing,
        predecessor
      ]
      |> Jason.encode!()
      |> then(&:crypto.hash(:sha256, &1))
      |> Base.encode16(case: :lower)

    %{
      "id" => "pittoning:" <> digest,
      "revision" => revision,
      "scope" => scope,
      "folder" => folder,
      "file" => file,
      "bearing" => bearing,
      "predecessor" => predecessor,
      "approach" => @approach,
      "authority" => "explicit FT Groundward PITTONING",
      "disposition" => "appointed computational Standing"
    }
  end
end
