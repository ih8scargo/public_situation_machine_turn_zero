defmodule PublicSituationMachineTurnZero.Architecture.RoomingLinePlacement do
  @moduledoc "Private Quilling and elections at a current signed Line within the first Pocketing."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    DirectedHarbor,
    FirstXtLineage,
    FurnishingSurface,
    GeographicalBearinging,
    ResponsiveApproach
  }

  alias PublicSituationMachineTurnZero.Workshop.{
    ComingAboardAppliance,
    GroceryLine,
    SnailBody,
    Surfacing
  }

  require GeographicalBearinging

  @doc "Retain a new custody revision when the authenticated prepared File selection changes."
  def track_file_selection(lane, before_cards, after_cards) do
    keys = ~w(draftSource text)
    before = Map.take(FurnishingSurface.read(before_cards), keys)
    after_selection = Map.take(FurnishingSurface.read(after_cards), keys)

    if before == after_selection do
      lane
    else
      Map.update(lane, "lineFileRevision", 1, &(&1 + 1))
    end
  end

  def source(frame, cards, registration, file, params) do
    with %{"identity" => frame_id, "holding" => holding, "anchor" => anchor} <- frame,
         %{"door" => door, "pocket" => pocket, "address" => address} <- anchor,
         %{
           "level" => 0,
           "room" => ^door,
           "kind" => "door",
           "visibility" => "own",
           "chart" => chart
         }
         when chart in ~w(A B) <- params,
         %{status: "registered", folder: folder, file: occurrence, revision: file_revision} <-
           file,
         %{"seatOccasion" => seat, "pocket" => ^pocket, "address" => ^address} <-
           FirstXtLineage.issuing_origin(cards, holding),
         %{"source" => survey, "jamb" => [first, last]} when first != last <-
           ResponsiveApproach.rooming(door) do
      line = %{
        "source" => survey,
        "address" => door <> "/surveyed-jamb",
        "revision" => DirectedHarbor.seal({survey, door, first, last}),
        "ordered_points" => [first, last]
      }

      provenance = %{
        "owner" => registration.owner_scope,
        "holding" => holding,
        "frame" => frame_id,
        "first_locative" => anchor,
        "seat_occasion" => seat,
        "pocket" => pocket,
        "folder" => folder,
        "file" => occurrence,
        "file_revision" => file_revision,
        "file_selection_revision" => registration.file_selection_revision,
        "groundward_occurrence" => registration.occurrence,
        "term" => registration.term,
        "turn" => registration.turn
      }

      source = %{
        binding: DirectedHarbor.seal({:rooming_line_placement, line, provenance}),
        line: line,
        author: provenance,
        chart: chart
      }

      if params["election"] in ~w(grocery-own-read grocery-prepare grocery-preview grocery-elect) do
        {:ok, Map.put(source, :text_source, GroceryLine.source(source, file[:own_authored_text]))}
      else
        {:ok, source}
      end
    else
      _ -> {:error, :line_source_held}
    end
  end

  def apply(source, saved, %{"election" => "durable-read"}) do
    {:ok, saved, read(source, records(source, saved))}
  end

  def apply(source, saved, %{"election" => election} = request)
      when election in ~w(grocery-own-read grocery-prepare grocery-preview grocery-elect) do
    receipts = saved["pathwayReceipts"] || %{}

    with {:ok, selected} <- grocery_source(source, receipts, request["cartridge"]),
         {:ok, next, reading} <- grocery(selected, saved, request) do
      {:ok, next, Map.put(reading, :cartridges, cartridge_options(source, receipts))}
    end
  end

  def apply(source, saved, %{"election" => election} = params)
      when GeographicalBearinging.is_action(election),
      do: GeographicalBearinging.apply(source, saved, params)

  def apply(%{binding: binding} = source, saved, %{"binding" => binding} = params) do
    current = records(source, saved)

    if params["election"] == "durable-inquire",
      do: inquire(source, saved, current, params),
      else: elect(source, saved, current, params)
  end

  def apply(_, _, _), do: {:error, :line_source_held}

  defp grocery_source(source, _, nil), do: {:ok, source}

  defp grocery_source(source, receipts, id) when is_binary(id) and byte_size(id) == 64 do
    with %{"id" => ^id} = receipt <- receipts[id],
         %{} = selected <- GroceryLine.cartridge(source, receipt) do
      {:ok, selected}
    else
      _ -> {:error, :authored_line_held}
    end
  end

  defp grocery_source(_, _, _), do: {:error, :authored_line_held}

  defp cartridge_options(source, receipts) do
    for {id, %{"id" => id} = receipt} <- Enum.sort(receipts),
        %{text_source: %{recipes: recipes}} <- [GroceryLine.cartridge(source, receipt)] do
      %{id: id, recipes: recipes |> Map.keys() |> Enum.sort()}
    end
  end

  defp grocery(source, saved, %{"election" => "grocery-own-read"}),
    do: {:ok, saved, grocery_read(source, records(source, saved))}

  defp grocery(%{binding: binding} = source, saved, %{"binding" => binding} = request) do
    current = records(source, saved)

    if request["election"] == "grocery-preview" do
      with {:ok, draft} <- GroceryLine.preview(source, current, request) do
        {:ok, saved, Map.put(grocery_read(source, current), :preview, draft)}
      end
    else
      elect(source, saved, current, request)
    end
  end

  defp grocery(_, _, _), do: {:error, :line_source_held}

  defp records(source, saved) do
    get_in(saved, ["ownLinePlacement", source.binding]) ||
      %{"revision" => 0, "records" => [], "condition" => nil, "events" => [], "receipts" => %{}}
  end

  defp read(source, state) do
    placement = List.last(state["records"])
    condition = state["condition"]

    %{
      status: :ok,
      binding: source.binding,
      revision: state["revision"],
      placement: placement,
      history: state["records"],
      condition: condition,
      own_lanterning:
        Enum.any?(
          state["events"],
          &(&1["office"] == "own_lanterning" && &1["placement"] == placement["id"])
        ),
      proposal:
        Enum.find(
          Enum.reverse(state["events"]),
          &(&1["office"] == "proposed_revisioning" && &1["placement"] == placement["id"])
        ),
      can_inquire: applicable?(condition, placement, "inquire_on_request"),
      line: source.line,
      signed: Enum.map(source.line["ordered_points"], &CardRelationings.point(&1, source.chart)),
      native: source.line["ordered_points"],
      visibility: "Own HERE only",
      audience: "HELD · exact notice and independent recipient source entitlement required"
    }
  end

  defp grocery_read(source, state) do
    Map.merge(GroceryLine.read(source, state), %{
      binding: source.binding,
      revision: state["revision"],
      gallery_line: Map.take(source.line, ["address", "revision"])
    })
  end

  defp election_read(source, state, %{"election" => election})
       when election in ~w(grocery-prepare grocery-elect),
       do: grocery_read(source, state)

  defp election_read(source, state, _), do: read(source, state)

  defp elect(source, saved, current, params) do
    request =
      Map.take(
        params,
        ~w(election expected text antecedent placement setting condition_revision recipe ingredient amount unit preview)
      )

    key = DirectedHarbor.seal({source.binding, request})

    cond do
      receipt = current["receipts"][key] ->
        {:ok, saved,
         Map.merge(election_read(source, current, request), %{
           election_receipt: receipt,
           replayed: true
         })}

      request["expected"] != current["revision"] ->
        {:error, :line_revision_held}

      current["revision"] >= 128 ->
        {:error, :line_revision_held}

      true ->
        revision = current["revision"] + 1

        with {:ok, change, evidence} <- change(source, current, request, revision) do
          receipt = %{
            "id" => DirectedHarbor.seal({source.binding, revision, evidence}),
            "revision" => revision,
            "office" => evidence["office"]
          }

          next = change |> Map.put("revision", revision) |> put_in(["receipts", key], receipt)
          line_records = Map.put(saved["ownLinePlacement"] || %{}, source.binding, next)

          {:ok, Map.put(saved, "ownLinePlacement", line_records),
           Map.put(election_read(source, next, request), :election_receipt, receipt)}
        end
    end
  end

  defp change(
         source,
         state,
         %{"election" => "durable-place", "text" => text, "antecedent" => antecedent},
         revision
       )
       when is_binary(text) and byte_size(text) <= 240 do
    previous = List.last(state["records"])

    with true <- String.valid?(text) and String.trim(text) != "",
         true <- antecedent == previous["id"],
         {:ok, held} <- SnailBody.operate(SnailBody.new(), :take),
         {:ok, quilled} <- SnailBody.operate(held, {:quill, text}),
         {:ok, returned} <- SnailBody.operate(quilled, :return),
         surfacing <- Map.get_lazy(state, "surfacing", &Surfacing.new/0),
         {:ok, editing} <- revise(surfacing, previous),
         {:ok, draft} <- Surfacing.operate(editing, editing["revision"], {:quill, text}),
         {:ok, authored} <- Surfacing.operate(draft, draft["revision"], {:route, "staging"}) do
      record =
        authored["records"]
        |> List.last()
        |> Map.merge(%{
          "placement_revision" => revision,
          "line" => source.line,
          "own_provenance" => source.author,
          "source_binding" => source.binding,
          "needle" => %{
            "held" => held["held"],
            "quilling" => List.last(quilled["material"])["id"],
            "returned" => returned["needle"] == "inkwell"
          },
          "office" => "own_placement",
          "scope" => "own",
          "material_transfer" => nil
        })

      {:ok, state |> Map.put("surfacing", authored) |> Map.update!("records", &(&1 ++ [record])),
       record}
    else
      _ -> {:error, :line_placement_held}
    end
  end

  defp change(
         _,
         state,
         %{
           "election" => "durable-condition",
           "placement" => id,
           "setting" => setting,
           "condition_revision" => expected
         },
         revision
       )
       when setting in ~w(quiet inquire_on_request) and is_binary(id) do
    current = state["condition"]

    with %{"id" => ^id} <- List.last(state["records"]),
         ^expected <- current["revision"] || 0 do
      record = %{
        "office" => "own_conditioning",
        "placement" => id,
        "prior" => current["setting"],
        "setting" => setting,
        "revision" => expected + 1,
        "occasion" => revision
      }

      {:ok, append(%{state | "condition" => record}, record), record}
    else
      _ -> {:error, :line_revision_held}
    end
  end

  defp change(_, state, %{"election" => election, "placement" => id}, revision)
       when election in ~w(durable-lantern durable-propose) and is_binary(id) do
    office = if election == "durable-lantern", do: "own_lanterning", else: "proposed_revisioning"

    with %{"id" => ^id, "source_binding" => source, "placement_revision" => placed} <-
           List.last(state["records"]),
         false <- Enum.any?(state["events"], &(&1["office"] == office && &1["placement"] == id)) do
      record = %{
        "office" => office,
        "placement" => id,
        "placement_revision" => placed,
        "source_binding" => source,
        "scope" => "own",
        "occasion" => revision,
        "status" =>
          if(election == "durable-propose",
            do: "pending · common acceptance held",
            else: "retained"
          )
      }

      {:ok, append(state, record), record}
    else
      _ -> {:error, :line_placement_held}
    end
  end

  defp change(source, state, %{"election" => election} = request, revision)
       when election in ~w(grocery-prepare grocery-elect),
       do: GroceryLine.elect(source, state, request, revision)

  defp change(_, _, _, _), do: {:error, :line_placement_held}

  defp revise(surfacing, nil), do: {:ok, surfacing}

  defp revise(surfacing, %{"id" => id}),
    do: Surfacing.operate(surfacing, surfacing["revision"], {:revise, id})

  defp append(state, event), do: Map.update!(state, "events", &(&1 ++ [event]))

  defp applicable?(%{"placement" => id, "setting" => setting}, %{"id" => id}, setting), do: true
  defp applicable?(_, _, _), do: false

  defp inquire(source, saved, state, params) do
    placement = List.last(state["records"])

    if params["expected"] == state["revision"] and params["placement"] == placement["id"] and
         applicable?(state["condition"], placement, "inquire_on_request") do
      reply =
        ComingAboardAppliance.operate(
          %{line_open?: true, inquiry: nil, outreading: nil},
          "inquire",
          %{"inquiry" => %{"text" => placement["text"]}}
        )

      {:ok, saved, Map.put(read(source, state), :question, reply.outreading)}
    else
      {:error, :line_condition_held}
    end
  end
end
