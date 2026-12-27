defmodule PublicSituationMachineTurnZero.Grounding.HarborLessonTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Grounding.HarborLesson

  @text "Order C A B. A precedes B; C follows B."

  setup do
    marks =
      @text
      |> String.graphemes()
      |> Enum.with_index(1)
      |> Enum.map(fn {glyph, i} ->
        %{"address" => i, "mark" => glyph, "identity" => "fixture-mark-#{i}"}
      end)

    source = %{
      kind: "acquired",
      id: "directed-source",
      term: "authored-term",
      index: 1,
      turn: %{
        "reciprocalSuccession" => %{
          "authoredMarks" => %{"revision" => "authored-term", "marks" => marks}
        }
      }
    }

    meta = %{
      extent: [1, 39],
      particular: @text,
      file: %{"revision" => "file"},
      bearing: "provision"
    }

    assert {:ok, lesson} = HarborLesson.offer(source, meta, %{transformation: "elected"}, true)
    study = %{"pathway" => "verified-pathway", "sequence" => 9}

    %{
      source: source,
      meta: meta,
      lesson: lesson,
      study: study,
      record: HarborLesson.initial(lesson, study)
    }
  end

  test "the offered range carries distinct authored identities and requires the chosen Transformationing",
       s do
    assert s.lesson["first"]["range"] == [14, 25]
    assert s.lesson["second"]["range"] == [28, 38]
    assert hd(s.lesson["first"]["identities"]) == "fixture-mark-14"
    assert hd(s.lesson["second"]["identities"]) == "fixture-mark-28"
    assert {:ok, nil} = HarborLesson.offer(s.source, s.meta, nil, false)
    assert {:error, _} = HarborLesson.offer(s.source, s.meta, nil, true)
    assert {:error, _} = HarborLesson.offer(s.source, %{s.meta | extent: [1, 38]}, %{}, true)

    duplicated =
      update_in(
        s.source,
        [:turn, "reciprocalSuccession", "authoredMarks", "marks", Access.at(13)],
        &Map.put(&1, "identity", "fixture-mark-9")
      )

    assert {:error, _} = HarborLesson.offer(duplicated, s.meta, %{}, true)

    changed =
      put_in(s.source, [:turn, "reciprocalSuccession", "authoredMarks", "revision"], "other")

    assert {:error, _} = HarborLesson.offer(changed, s.meta, %{}, true)
  end

  test "same endpoint preserves direct, declined, help, cancellation and real revisits in order",
       s do
    decisions =
      ~w(start continue start help decline continue start help enter resume continue start help cancel help decline help enter resume continue)

    record = Enum.reduce(decisions, s.record, &step(&2, s.lesson, &1))
    trails = record["events"] |> Enum.chunk_by(& &1["course"])

    paths =
      Enum.map(trails, fn events ->
        for %{"visit" => true, "mark" => mark} <- events, do: mark
      end)

    assert paths == [
             ~w(first second),
             ~w(first second),
             ~w(first comparison first second),
             ~w(first comparison first second)
           ]

    assert Enum.map(trails, fn events -> List.last(events)["mark_identity"] end) ==
             List.duplicate("fixture-mark-28", 4)

    assert Enum.count(record["events"], &(&1["decision"] == "decline")) == 2

    assert Enum.all?(
             Enum.filter(record["events"], &(&1["decision"] == "resume")),
             &(&1["resumed_at"] == "fixture-mark-14")
           )

    assert Enum.map(trails |> Enum.drop(1) |> List.first(), & &1["decision"]) ==
             ~w(start help decline continue)
  end

  test "stale requests refuse and the teacher sees only a current elected result", s do
    started = step(s.record, s.lesson, "start")
    packet = packet(started, s.lesson, "help")
    assert {:ok, asked} = HarborLesson.advance(started, s.lesson, packet)
    assert {:error, :stale_lesson_decision} = HarborLesson.advance(asked, s.lesson, packet)

    assert {:error, :stale_lesson_decision} =
             HarborLesson.advance(
               asked,
               s.lesson,
               Map.put(packet(asked, s.lesson, "enter"), "condition", "another-condition")
             )

    result = Enum.reduce(~w(enter resume continue), asked, &step(&2, s.lesson, &1))
    grant = %{"nonce" => "one", "lesson" => s.lesson}
    key = HarborLesson.key(grant)

    saved = %{
      "harborStudy" => s.study,
      "pathwayReceipts" => %{"verified-pathway" => %{}},
      "harborLessons" => %{key => result}
    }

    assert is_nil(HarborLesson.public_result(grant, saved, %{"sequence" => 9}))

    furnish = Map.put(packet(result, s.lesson, "furnish"), "result", "I placed A before B.")
    assert {:ok, elected} = HarborLesson.advance(result, s.lesson, furnish)
    assert {:error, :stale_lesson_decision} = HarborLesson.advance(elected, s.lesson, furnish)
    saved = put_in(saved, ["harborLessons", key], elected)

    assert HarborLesson.public_result(grant, saved, %{"sequence" => 9}) ==
             %{text: "I placed A before B.", condition_revision: s.lesson["revision"]}

    assert is_nil(HarborLesson.public_result(grant, saved, %{"sequence" => 10}))

    assert is_nil(
             HarborLesson.public_result(grant, Map.delete(saved, "pathwayReceipts"), %{
               "sequence" => 9
             })
           )

    assert is_nil(
             HarborLesson.public_result(%{grant | "nonce" => "other"}, saved, %{"sequence" => 9})
           )
  end

  defp packet(record, lesson, action),
    do: %{
      "revision" => record["revision"],
      "condition" => lesson["revision"],
      "decision" => action
    }

  defp step(record, lesson, action) do
    assert {:ok, next} = HarborLesson.advance(record, lesson, packet(record, lesson, action))
    next
  end
end
