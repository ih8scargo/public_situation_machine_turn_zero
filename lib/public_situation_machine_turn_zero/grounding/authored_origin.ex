defmodule PublicSituationMachineTurnZero.Grounding.AuthoredOrigin do
  @moduledoc "Immutable provenance of the authored String at the locked ordinary acquisition."

  alias PublicSituationMachineTurnZero.Architecture.{FurnishingSurface, TheatreStanding}

  def prepare(cards, owner_scope, scope, holding, claim, resolve) do
    draft = FurnishingSurface.read(cards)
    previous = TheatreStanding.current_turn(cards)
    turn = (previous && previous["index"]) || 0

    with {:ok, origin} <- resolve_origin(draft["draftSource"], claim, resolve) do
      {:ok,
       Map.merge(origin, %{
         "scope" => scope,
         "ownerScope" => owner_scope,
         "holding" => holding,
         "authoredRevision" => FurnishingSurface.digest(draft["text"]),
         "authoredSequence" => cards["sequence"],
         "originatingRegion" => draft["draftRegion"],
         "predecessor" => %{
           "turn" => turn,
           "material" => get_in(cards, ["piece", "id"]),
           "revision" => get_in(previous, ["reciprocalSuccession", "revision"])
         }
       })}
    end
  end

  defp resolve_origin(nil, nil, _resolve), do: {:ok, %{"kind" => "local-string"}}

  defp resolve_origin(%{"descriptor" => descriptor, "path" => path} = selection, claim, resolve)
       when is_list(path) and length(path) <= 4 do
    with true <- is_nil(claim) || claim == selection,
         {:ok, ^descriptor} <- resolve.(path, descriptor) do
      {:ok, %{"kind" => "groundward-file", "folderPath" => path, "descriptor" => descriptor}}
    else
      _ -> refused()
    end
  end

  defp resolve_origin(_, _, _), do: refused()

  defp refused,
    do: {:error, "The claimed origin and exact authorized authored File no longer agree."}

  def bind(next, origin, identity) when is_map(origin) do
    expected_turn = origin["predecessor"]["turn"] + 1
    expected_revision = origin["authoredRevision"]

    case TheatreStanding.current_turn(next) do
      %{
        "index" => ^expected_turn,
        "reciprocalSuccession" => %{"material" => material, "revision" => ^expected_revision}
      } ->
        record =
          Map.merge(origin, %{
            "material" => material,
            "acquisition" => %{"turn" => expected_turn, "identity" => identity}
          })

        bound =
          update_in(next, ["traversaling_purchase", "turns"], fn turns ->
            List.update_at(turns, -1, fn current ->
              update_in(current, ["reciprocalSuccession"], fn receipt ->
                receipt
                |> Map.put("authoredOrigin", record)
                |> Map.put("ordinaryResource", record["descriptor"])
              end)
            end)
          end)

        {:ok, bound}

      _ ->
        {:error, "The acquired TURN and signed authored revision do not agree."}
    end
  end

  def bind(next, nil, _), do: {:ok, next}

  def for_material(cards, material) do
    turns = get_in(cards, ["traversaling_purchase", "turns"]) || []

    Enum.find_value(turns, fn turn ->
      case get_in(turn, ["reciprocalSuccession", "authoredOrigin"]) do
        %{"material" => ^material} = record -> record
        _ -> nil
      end
    end)
  end

  def request_identity(%{"token" => token} = data, owner_scope) when is_binary(token) do
    command = Map.take(data, ~w(token bearing staging framing expected_holding expected_sequence))
    FurnishingSurface.digest(:erlang.term_to_binary({owner_scope, command}, [:deterministic]))
  end

  def request_identity(_, _), do: nil

  def read(cards) do
    case TheatreStanding.current_turn(cards) do
      nil ->
        %{"standing" => "unacquired"}

      turn ->
        case get_in(turn, ["reciprocalSuccession", "authoredOrigin"]) do
          %{} = origin ->
            %{"standing" => "bound", "record" => origin}

          _ ->
            %{
              "standing" => "historical-origin-unresolved",
              "legacySelection" => get_in(turn, ["reciprocalSuccession", "ordinaryResource"])
            }
        end
    end
  end

  def replay?(cards, identity, claim) when is_binary(identity) do
    case read(cards)["record"] do
      %{"acquisition" => %{"identity" => ^identity}} = origin ->
        is_nil(claim) ||
          (origin["kind"] == "groundward-file" &&
             claim == %{"descriptor" => origin["descriptor"], "path" => origin["folderPath"]})

      _ ->
        false
    end
  end

  def replay?(_, _, _), do: false
end
