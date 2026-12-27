defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR290InterveningStandingsTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestFiveAttachment,
    AtRestNativeIII,
    AtRestSeventhBridge,
    CardMotor,
    CardRelationings,
    ClaspedSections,
    DirectedHarbor,
    InauguralComingAboard,
    ProjectioningLaw,
    ReceivedHailing,
    ReSeatingThroughSix,
    RetainedFifth
  }

  alias PublicSituationMachineTurnZero.Grounding.FourAReturn
  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

  @door "ROOMING/01"
  @epsilon 1.0e-9
  @first [4.137189531670334, 1.61, -2.021119915893981]
  @second [5.137189531670334, 1.61, -2.021119915893981]
  @delta [0, 0.125, 0.25]
  @lesson "Order C A B. A precedes B; C follows B."
  @lesson_file %{
    "id" => "garden-notes",
    "revision" => "sha256:08a3396a1ba0c65ee17471b4abab4b8bc11e75e2be19b4057a8a7b3a63887bf2"
  }

  test "one-based Garden Notes spans keep mark identity and refuse a saved-source section" do
    source = %{
      id: "garden-notes-fixture",
      kind: "saved",
      text: @lesson,
      extent: 39,
      file: @lesson_file,
      pocket: "pocketing/02",
      index: 0,
      phase: nil
    }

    assert length(String.graphemes(@lesson)) == 39

    for {start, count, text} <- [{14, 12, "A precedes B"}, {28, 11, "C follows B"}] do
      request = %{"start" => start, "count" => count, "bearing" => "provision"}
      assert selection = DirectedHarbor.fashion(source, request)
      metadata = DirectedHarbor.metadata(source, selection)
      assert metadata.file == @lesson_file and metadata.turn == 0
      assert metadata.extent == [start, start + count - 1] and metadata.particular == text
      refute Map.has_key?(metadata, :owner)
      refute Map.has_key?(metadata, :text)
    end

    assert String.at(@lesson, 24) == String.at(@lesson, 37)
    assert %{reference: first} = DirectedHarbor.metadata(source, %{"start" => 25, "count" => 1})
    assert %{reference: second} = DirectedHarbor.metadata(source, %{"start" => 38, "count" => 1})
    refute first == second

    assert DirectedHarbor.fashion(source, %{"start" => 38, "count" => 3, "bearing" => "provision"}) ==
             nil

    assert {:ok, nil} = ReceivedHailing.offer(false, source, nil, nil, CardMotor.initial())
    assert :unavailable = ReceivedHailing.offer(true, source, nil, nil, CardMotor.initial())
    assert {:error, :unauthorized_pathway} = ReSeatingThroughSix.stage(nil, source, nil, nil, %{})

    assert %{first_missing: "selected_section_or_seat_binding", restep: :held} =
             AtRestFiveAttachment.course(nil, nil, nil)
  end

  test "detached Student comparisons preserve different visit orders at the same endpoint" do
    authority = permit()
    assert {:ok, direct} = run([:continue], authority)
    assert {:ok, entered} = run([:ask, :enter, :resume, :continue], authority)
    assert {:ok, declined} = run([:ask, :decline, :continue], authority)
    assert {:ok, revisit} = run([:ask, :decline, :ask, :enter, :resume, :continue], authority)
    assert {:error, :wrong_transition} = run([:enter, :continue], authority)

    assert direct.legs == [@first, @second]
    assert entered.legs == [@first, V.add(@first, @delta), @first, @second]
    assert declined.legs == direct.legs
    assert revisit.history == [:ask, :decline, :ask, :enter, :resume, :continue]
    assert revisit.legs == entered.legs

    for row <- [direct, entered, declined, revisit], do: close(List.last(row.legs), @second)
    assert_in_delta developed(direct.legs), 1, @epsilon
    assert_in_delta developed(entered.legs), 1.559016994375, @epsilon
    assert_in_delta V.norm(@delta), 0.279508497187, @epsilon
    assert_in_delta V.norm(V.sub(List.last(entered.legs), hd(entered.legs))), 1, @epsilon

    assert {:ok, offered} = run([:ask], authority)
    event = %{serial: 2, action: :enter, scope: authority.scope}
    assert {:ok, visited} = accept(offered, event, authority)
    assert {:ok, ^visited} = accept(visited, event, authority)
    assert {:error, :reused_serial} = accept(visited, %{event | action: :decline}, authority)
    assert {:error, :offering_unavailable} = accept(visited, event, %{authority | current: false})

    assert {:error, :offering_unavailable} =
             accept(offered, event, %{authority | transformation: nil})

    assert {:error, :offering_unavailable} =
             accept(offered, event, %{authority | condition: :unknown})

    assert {:error, :wrong_scope} =
             accept(offered, %{event | scope: newer_revision(authority)}, authority)

    wrong_owner = put_in(event.scope.student, :uninvited)
    assert {:error, :wrong_scope} = accept(offered, wrong_owner, authority)
    assert visited.history == [:ask, :enter]

    for chart <- ~w(A B) do
      sign = &CardRelationings.point(&1, chart)
      a = %{source: authority.scope, anchor: :first, point: sign.(@first)}
      b = %{source: authority.scope, anchor: :first, point: sign.(Enum.at(entered.legs, 1))}
      assert {:ok, offset} = matched_offset(a, b)
      close(offset, ClaspedSections.vector(@delta, chart))
      close(V.add(a.point, offset), b.point)
      close(V.sub(b.point, offset), a.point)
      close(CardRelationings.native_point(b.point, chart), Enum.at(entered.legs, 1))
      assert :unmatched == matched_offset(a, %{b | anchor: :second})
      assert :unmatched == matched_offset(a, %{b | source: newer_revision(authority)})
      assert :unmatched == matched_offset(a, %{b | point: nil})
    end
  end

  test "the separately elected Four A projection carries a result with no visit or pose fields" do
    draft = %{"digest" => "lesson-term", "authored" => %{"descriptor" => @lesson_file}}
    condition = %{"resource" => "comparison", "threshold" => 6}
    assert {:ok, registered} = FourAReturn.condition(condition, draft)
    assert :error = FourAReturn.condition(condition, Map.put(draft, "course", %{}))

    assert :error =
             FourAReturn.election(%{"condition" => registered}, %{"identity" => "wrong"}, %{}, 0)

    binding = %{
      "occurrence" => "fixture-lesson",
      "pupil" => "student",
      "author" => "teacher",
      "condition" => registered,
      "sourceRevision" => @lesson_file["revision"],
      "term" => "lesson-term"
    }

    record = %{
      "output" => %{
        "turn" => 0,
        "value" => 9,
        "unit" => "comparison",
        "route" => ["private"],
        "notes" => ["private"],
        "pose" => [1, 2, 3],
        "help" => [:enter]
      }
    }

    result = FourAReturn.public_result(record, binding)
    assert result["from"] == "student" and result["toward"] == "teacher"
    assert result["result"] == %{"turn" => 0, "value" => 9, "unit" => "comparison"}
    refute Map.has_key?(result, "output")
  end

  test "the original Cross and prepared FIVE survive the different Bar, with the SEVENTH and U13 mount held" do
    {:ok, cards, _, _} = InauguralComingAboard.seat(CardMotor.initial(), %{"holding" => "own"})
    {:ok, cards, _, _} = InauguralComingAboard.within(cards, 1)
    {:ok, cards, _, _} = InauguralComingAboard.elect_rooming(cards, %{"door" => @door})
    act = &AtRestNativeIII.operate("student", cards, &1, Map.put(&3, "action", &2), @door)
    read = &AtRestNativeIII.read(cards, &1, "student", @door)

    for {first, other} <- [{"A", "B"}, {"B", "A"}] do
      packet = %{"door" => @door, "chart" => first, "address" => [0.125, -0.10]}
      assert {:ok, preview} = act.(AtRestNativeIII.initial(), "bar-preview", packet)
      ticket = %{"ticket" => read.(preview).bar.ticket}
      assert {:ok, appointed} = act.(preview, "bar-lock", ticket)
      assert {:ok, locked} = act.(appointed, "bar-cross", ticket)
      held = read.(locked)
      assert {:ok, back} = act.(locked, "bar-return", ticket)

      assert {:ok, trial} =
               act.(back, "bar-preview", %{packet | "chart" => other, "address" => [0.25, -0.125]})

      current = read.(trial)
      assert current.bar_cross.held == held.bar_cross.held
      assert current.bar_cross.datum == held.bar_cross.datum

      assert is_map(current.bar_cross.locality.fold)
      assert current.bar_cross.locality.material_receipt == nil

      close(current.bar_cross.locality.five.inverse, @first)
      assert_in_delta current.bar_cross.locality.five.residual, 0, @epsilon
      refute current.bar.point == current.bar_cross.point
      assert {:ok, ^trial} = act.(trial, "bar-find-cross", %{"ticket" => held.token})
      assert {:error, _} = act.(trial, "bar-preview", %{packet | "address" => [10, 0]})
      assert current.first_touch == held.first_touch and current.bar.turn == 0
      assert current.bar.wobbling.halves.extent == 1
      assert current.bar.wobbling.seventh.gauge.u13.dense_sample == 72
      assert current.bar.wobbling.five_stations.maximum == 26
      assert AtRestSeventhBridge.read(nil, %{}) == nil
      assert RetainedFifth.read(cards, nil, other) == nil

      law = ProjectioningLaw.read(%{opened_yt_toward_yt: nil})
      assert {:ok, trip} = ProjectioningLaw.workshop_projection(law, other)
      close(trip.forward.point, trip.reverse.point)
      assert_in_delta trip.forward.parameter + trip.reverse.parameter, 1, @epsilon
      assert law.u13.maximum_projectioning_height == nil
      assert law.u13.nesting_mount == nil
    end
  end

  defp permit do
    %{
      scope: %{
        student: :student,
        teacher: :teacher,
        purpose: :harbor_regard,
        file: @lesson_file,
        marks: [14, 25],
        lesson: :trial_one,
        condition_revision: :condition_one
      },
      current: true,
      transformation: :prepared_comparison,
      condition: :met
    }
  end

  defp newer_revision(authority),
    do: put_in(authority.scope.condition_revision, :condition_two).scope

  defp run(actions, authority) do
    start = %{phase: :first, events: %{}, history: [], legs: [@first]}

    actions
    |> Enum.with_index(1)
    |> Enum.reduce_while({:ok, start}, fn {action, serial}, {:ok, state} ->
      case accept(state, %{action: action, serial: serial, scope: authority.scope}, authority) do
        {:ok, next} -> {:cont, {:ok, next}}
        error -> {:halt, error}
      end
    end)
  end

  defp accept(_state, %{scope: scope}, %{scope: current}) when scope != current,
    do: {:error, :wrong_scope}

  defp accept(state, %{serial: serial, action: action} = event, %{
         current: true,
         transformation: :prepared_comparison,
         condition: :met
       }) do
    case Map.fetch(state.events, serial) do
      {:ok, ^event} ->
        {:ok, state}

      {:ok, _} ->
        {:error, :reused_serial}

      :error ->
        with {:ok, phase, segment} <- transition(state.phase, action) do
          {:ok,
           %{
             state
             | phase: phase,
               events: Map.put(state.events, serial, event),
               history: state.history ++ [action],
               legs: state.legs ++ segment
           }}
        end
    end
  end

  defp accept(_, _, _), do: {:error, :offering_unavailable}

  defp transition(:first, :ask), do: {:ok, :offered, []}
  defp transition(:offered, :enter), do: {:ok, :comparison, [V.add(@first, @delta)]}
  defp transition(:offered, :decline), do: {:ok, :first, []}
  defp transition(:comparison, :resume), do: {:ok, :first, [@first]}
  defp transition(:first, :continue), do: {:ok, :second, [@second]}
  defp transition(_, _), do: {:error, :wrong_transition}

  defp matched_offset(%{source: source, anchor: anchor, point: a}, %{
         source: source,
         anchor: anchor,
         point: [_ | _] = b
       }),
       do: {:ok, V.sub(b, a)}

  defp matched_offset(_, _), do: :unmatched

  defp developed(points),
    do:
      points
      |> Enum.chunk_every(2, 1, :discard)
      |> Enum.sum_by(fn [a, b] -> V.norm(V.sub(b, a)) end)

  defp close(left, right), do: assert(V.norm(V.sub(left, right)) < @epsilon)
end
