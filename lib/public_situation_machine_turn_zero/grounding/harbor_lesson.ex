defmodule PublicSituationMachineTurnZero.Grounding.HarborLesson do
  @moduledoc "The seated recipient's explicit, ordered encounters with one authorized Garden Notes lesson."

  alias PublicSituationMachineTurnZero.Architecture.DirectedHarbor

  @text "Order C A B. A precedes B; C follows B."
  @results ["I placed A before B.", "I placed C after B.", "I ordered A, B, C."]
  @comparison "Try placing A before B, then place C after B where both constraints hold."

  def offer(_, _, _, elected) when elected in [nil, false], do: {:ok, nil}

  def offer(
        %{kind: "acquired", id: id, term: term, index: turn, turn: native},
        %{extent: [1, 39], particular: @text, file: file, bearing: "provision"},
        %{} = section,
        true
      ) do
    with %{"revision" => ^term, "marks" => all_marks} when is_list(all_marks) <-
           get_in(native, ~w(reciprocalSuccession authoredMarks)),
         marks when length(marks) == 39 <- Enum.take(all_marks, 39),
         glyphs <- String.graphemes(@text),
         true <-
           Enum.zip_with(marks, Enum.with_index(glyphs, 1), fn
             %{"address" => address, "identity" => identity, "mark" => glyph}, {glyph, address} ->
               is_binary(identity)

             _, _ ->
               false
           end)
           |> Enum.all?(),
         true <- length(Enum.uniq_by(marks, & &1["identity"])) == 39 do
      first = mark(marks, "first", "A precedes B", 14, 25)
      second = mark(marks, "second", "C follows B", 28, 38)

      condition = %{
        "if" => "The Student explicitly asks at the first constraint",
        "then" => @comparison
      }

      {:ok,
       %{
         "revision" =>
           DirectedHarbor.seal({id, term, file, turn, section, first, second, condition}),
         "reference" => id,
         "file" => file,
         "turn" => turn,
         "first" => first,
         "second" => second,
         "condition" => condition
       }}
    else
      _ -> {:error, :lesson_marks_unavailable}
    end
  end

  def offer(_, _, _, _), do: {:error, :lesson_marks_unavailable}

  defp mark(marks, office, words, first, last) do
    %{
      "office" => office,
      "words" => words,
      "range" => [first, last],
      "identities" =>
        marks |> Enum.slice(first - 1, last - first + 1) |> Enum.map(& &1["identity"])
    }
  end

  @doc "Key only one issued grant, independent of the selected chart."
  def key(%{"nonce" => nonce, "lesson" => %{"revision" => revision}}),
    do: DirectedHarbor.seal({:harbor_lesson, nonce, revision})

  def initial(lesson, study) do
    %{
      "revision" => 0,
      "condition" => lesson["revision"],
      "study" => study,
      "phase" => "ready",
      "course" => 0,
      "events" => [],
      "result" => nil
    }
  end

  def read(record, lesson, stage, five) do
    authored = get_in(five, [:purchase_section, :engaging_menting])
    bridge = authored && authored[:seventh_bridge]
    mounted = authored && authored[:material_point]

    %{
      condition: lesson["revision"],
      revision: record["revision"],
      reference: %{
        file: lesson["file"],
        turn: lesson["turn"],
        first: lesson["first"],
        second: lesson["second"],
        condition: lesson["condition"]
      },
      actions: actions(record),
      courses: Enum.chunk_by(record["events"], & &1["course"]),
      location: location(record),
      answers: @results,
      returned_result: record["result"],
      chart: stage.chart,
      receiving: %{
        pathway: stage.path.receipt,
        five: five.receipt,
        screen: five.screen,
        authored_point: mounted,
        authored_datum: authored && authored[:material_datum],
        purchasing_angle: stage.path.bearing,
        prepared_seventh: bridge && Map.take(bridge.seventh, [:turn, :ordered_four, :variance]),
        prepared_u13: authored && not is_nil(authored[:bunting_reference]),
        point: five.retained_four.point,
        four: five.retained_four.corners,
        turn: five.receiving_turn
      },
      comparison:
        "Both routes end at the second constraint. A signed offset between owners awaits the corresponding native point and common frame. No measured lesson departure was supplied."
    }
  end

  def advance(
        %{"revision" => revision, "condition" => condition} = record,
        %{"revision" => condition} = lesson,
        %{"revision" => revision, "condition" => condition, "decision" => decision} = request
      ) do
    if decision in actions(record) do
      case decision do
        "furnish" ->
          case request["result"] do
            text when text in @results ->
              {:ok,
               %{
                 record
                 | "result" => %{"text" => text, "condition_revision" => condition},
                   "revision" => revision + 1
               }}

            _ ->
              {:error, :lesson_result_not_elected}
          end

        _ ->
          {:ok, encounter(record, lesson, decision)}
      end
    else
      {:error, :lesson_decision_not_available}
    end
  end

  def advance(_, _, _), do: {:error, :stale_lesson_decision}

  defp actions(%{"phase" => "ready"}), do: ["start"]
  defp actions(%{"phase" => "first"}), do: ["help", "continue"]
  defp actions(%{"phase" => "offer"}), do: ["enter", "decline", "cancel"]
  defp actions(%{"phase" => "comparison"}), do: ["resume"]
  defp actions(%{"phase" => "second", "result" => nil}), do: ["start", "furnish"]
  defp actions(%{"phase" => "second"}), do: ["start"]

  defp encounter(%{"revision" => prior, "course" => course} = record, lesson, decision) do
    {phase, mark, visit} =
      case decision do
        "start" -> {"first", "first", true}
        "help" -> {"offer", "first", false}
        "enter" -> {"comparison", "comparison", true}
        "decline" -> {"first", "first", false}
        "cancel" -> {"first", "first", false}
        "resume" -> {"first", "first", true}
        "continue" -> {"second", "second", true}
      end

    next = if decision == "start", do: course + 1, else: course
    first = hd(lesson["first"]["identities"])
    identity = if mark == "second", do: hd(lesson["second"]["identities"]), else: first

    event = %{
      "order" => prior + 1,
      "predecessor" => if(prior > 0, do: List.last(record["events"])["order"]),
      "course" => next,
      "decision" => decision,
      "mark" => mark,
      "mark_identity" => identity,
      "condition" => lesson["revision"],
      "visit" => visit,
      "resumed_at" => if(decision == "resume", do: first)
    }

    %{
      record
      | "revision" => prior + 1,
        "phase" => phase,
        "course" => next,
        "events" => record["events"] ++ [event]
    }
  end

  defp location(%{"events" => events, "course" => course}) do
    decisions =
      for %{"course" => ^course, "decision" => decision} <- events, do: decision

    declined = if "decline" in decisions, do: "You declined the comparison."
    cancelled = if "cancel" in decisions, do: "You returned to the constraint without entering."
    entered = if "enter" in decisions, do: "You opened the comparison at ‘A precedes B’."

    returned =
      if "resume" in decisions, do: "You came back to that mark before continuing."

    endpoint = if "continue" in decisions, do: "You reached ‘C follows B’."

    offered =
      if "help" in decisions and List.last(decisions) == "help",
        do: "You asked for the comparison. Your decision is still open."

    case Enum.reject([declined, cancelled, entered, returned, offered, endpoint], &is_nil/1) do
      [] when decisions == [] -> "No encounter has been recorded."
      [] -> "You are at ‘A precedes B’. No comparison visit has been recorded."
      details -> Enum.join(details, " ")
    end
  end

  @doc "A teacher's current directed read discloses only the elected result."
  def public_result(grant, saved, visitor) do
    with %{} = lesson <- grant["lesson"],
         %{"result" => %{"condition_revision" => revision, "text" => text}, "study" => study} <-
           get_in(saved, ["harborLessons", key(grant)]),
         true <- revision == lesson["revision"] and text in @results,
         true <- study == saved["harborStudy"] and study["sequence"] == visitor["sequence"],
         pathway when is_binary(pathway) <- study["pathway"],
         %{} <- get_in(saved, ["pathwayReceipts", pathway]) do
      %{text: text, condition_revision: revision}
    else
      _ -> nil
    end
  end
end
