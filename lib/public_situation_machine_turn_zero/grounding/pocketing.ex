defmodule PublicSituationMachineTurnZero.Grounding.Pocketing do
  @moduledoc "Read-only projections and immutable lineage of issued recursive Groundward Filing."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestNativeIII,
    CardMotor,
    DirectedHarbor,
    FurnishingSurface,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.{Cabinet, Resources}

  def folder(scope, lane, id) do
    inherited = Resources.folder(scope, id)
    filed = Enum.find(pairs(lane), &(&1["folder"]["id"] == id))
    current = inherited || (filed && filed["folder"])

    if current do
      links =
        for %{"folder" => %{"parent" => ^id} = child} <- pairs(lane),
            do: Map.take(child, ~w(id label kind))

      Map.update!(current, "children", &(&1 ++ links))
    end
  end

  def file(lane, folder, id) do
    Enum.find(pairs(lane), fn issued ->
      issued["folder"]["id"] == folder and issued["file"]["id"] == id
    end)
  end

  @doc "Read the issued links along an already authorized downward path."
  def registered_ancestry(lane, %{owner_scope: owner_scope, holding: holding, folder: root}, path) do
    issued = Map.new(pairs(lane), &{&1["folder"]["id"], &1})

    path
    |> Enum.reduce_while({:ok, [], []}, fn id, {:ok, prefix, ancestry} ->
      parent = List.last(prefix) || holding

      case issued[id] do
        nil ->
          {:cont, {:ok, prefix ++ [id], ancestry}}

        %{
          "receipt" => receipt,
          "file" => %{"revision" => revision} = file,
          "lineage" =>
            %{
              "ownerScope" => ^owner_scope,
              "holding" => ^holding,
              "parentPath" => ^prefix,
              "parent" => ^parent
            } = lineage
        } ->
          record = %{
            receipt: receipt,
            folder: DirectedHarbor.seal({:folder_file, root, prefix ++ [id]}),
            parent: DirectedHarbor.seal({:folder_file, root, prefix}),
            file: DirectedHarbor.seal({:file_file, root, prefix ++ [id], file}),
            antecedent: DirectedHarbor.seal({:file_file, root, prefix, lineage["antecedent"]}),
            file_revision: revision,
            turn: lineage["turn"],
            term: lineage["authoredRevision"],
            locative: Map.take(lineage["locativeReceipt"], ~w(door pocket address sequence))
          }

          {:cont, {:ok, prefix ++ [id], [record | ancestry]}}

        _ ->
          {:halt, :error}
      end
    end)
    |> case do
      {:ok, _, ancestry} -> {:ok, Enum.reverse(ancestry)}
      :error -> :error
    end
  end

  def prepare(owner_scope, scope, lane, path, parent, source)
      when is_list(path) and length(path) < 4 do
    cards = lane["cardMotor"] || CardMotor.initial()
    holding = lane["folder"]["id"]
    draft = FurnishingSurface.read(cards)
    pending = FurnishingSurface.ordinary_proposal(cards)
    authored = %{"path" => path, "descriptor" => source}
    receipt = AtRestNativeIII.locative_receipts(cards).first
    turn = to_string(pending["from"])
    digest = pending["draftDigest"]

    with %{door: "ROOMING/01", holding: ^holding, source: reference, sequence: sequence}
         when not is_nil(reference) and is_integer(sequence) <- receipt,
         true <- pending["pocket"] == receipt.pocket and pending["address"] == receipt.address,
         true <- draft["draftSource"] == authored,
         true <- is_binary(digest) and digest == FurnishingSurface.digest(draft["text"]),
         {:ok, _} <-
           CardMotor.command(cards, :ft, "ordinary_unbutton", %{
             "turn" => turn,
             "digest" => digest
           }) do
      lineage = %{
        "ownerScope" => owner_scope,
        "scope" => scope,
        "holding" => holding,
        "parentPath" => path,
        "parent" => parent["id"],
        "antecedent" => source,
        "locativeReceipt" =>
          Map.new(receipt, fn {name, value} -> {Atom.to_string(name), value} end),
        "authoredRevision" => digest,
        "authoredRegion" => draft["draftRegion"],
        "sequence" => cards["sequence"],
        "turn" => pending["from"],
        "material" => get_in(cards, ["piece", "id"]),
        "materialRevision" =>
          get_in(TheatreStanding.current_turn(cards), ["reciprocalSuccession", "revision"])
      }

      ticket = identify(lineage)
      prior = Enum.find(pairs(lane), &(&1["receipt"] == ticket and &1["lineage"] == lineage))

      {:ok,
       %{
         "lineage" => lineage,
         "ticket" => ticket,
         "expected" => if(prior, do: prior["issuedFrom"], else: length(pairs(lane))),
         "parentRevision" => if(prior, do: prior["parentRevision"], else: identify(parent))
       }}
    else
      {:error, reason} -> {:error, reason}
      _ -> {:error, "Recover the exact authored File File and signed ROOMING/01 Pocketing."}
    end
  end

  def prepare(_, _, _, _, _, _),
    do: {:error, "The prospective Folder exceeds the authorized Groundward path extent."}

  def replay(lane, %{
        "ticket" => token,
        "lineage" => lineage,
        "expected" => expected,
        "parentRevision" => parent_revision
      }) do
    Enum.find(pairs(lane), fn pair ->
      pair["receipt"] == token and pair["lineage"] == lineage and
        pair["issuedFrom"] == expected and pair["parentRevision"] == parent_revision
    end)
  end

  def replay(_, _), do: nil

  def publish(owner, lane, %{
        "ticket" => ticket,
        "lineage" => lineage,
        "expected" => expected,
        "parentRevision" => parent_revision
      }) do
    if length(pairs(lane)) == expected do
      child = "pocketing-" <> ticket
      ordinal = Enum.count(pairs(lane), &(&1["folder"]["parent"] == lineage["parent"])) + 1
      text = FurnishingSurface.read(lane["cardMotor"])["text"]

      with {:ok, digest} <-
             Cabinet.store_pocketing(owner, lineage["scope"], lineage["holding"], text, ticket) do
        file = %{
          "id" => "file-" <> ticket,
          "label" => "Inaugural File File",
          "kind" => "text",
          "scope" => lineage["scope"],
          "source" => "Groundward Pocketing receipt " <> ticket,
          "folder" => child,
          "revision" => "sha256:" <> digest,
          "authority" => "PENDING UN-BUTTONING",
          "audience" => "Only this signed private Human session"
        }

        folder = %{
          "id" => child,
          "kind" => "folder",
          "label" => "Pocketing #{ordinal}",
          "parent" => lineage["parent"],
          "ordinal" => ordinal,
          "children" => [Map.take(file, ~w(id label kind revision))]
        }

        pair = %{
          "receipt" => ticket,
          "standing" => "PENDING UN-BUTTONING · Filed",
          "lineage" => lineage,
          "parentRevision" => parent_revision,
          "issuedFrom" => expected,
          "folder" => folder,
          "file" => file,
          "digest" => digest
        }

        {:ok, pair, Map.put(lane, "pocketings", pairs(lane) ++ [pair])}
      end
    else
      {:error,
       "Groundward Filing advanced. Re-elect your pending occasion from the current parent."}
    end
  end

  defp pairs(lane), do: lane["pocketings"] || []

  defp identify(lineage),
    do: FurnishingSurface.digest(:erlang.term_to_binary(lineage, [:deterministic]))
end
