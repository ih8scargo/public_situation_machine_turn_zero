Code.require_file("predicate.exs", __DIR__)
ExUnit.start()

defmodule Bill.SeventhQualificationTest do
  use ExUnit.Case, async: true
  alias Bill.SeventhQualification

  @axes [[1, 0, 0], [0, 1, 0], [0, 0, 1]]

  setup do
    source = %{
      holding: "issuing holding",
      file_revision: "authored revision",
      term: "local TERM",
      material: "one authored piece",
      turn: 3,
      opening: 2,
      needle: "filed Needle",
      head: "current Head",
      tail: %{point: [0, 0, 0], direction: [0, 0, 1]},
      phase: :carried
    }

    issue = %{
      occurrence: source,
      frame_id: "issuing frame",
      tip_patch: %{
        id: "terminal patch",
        occurrence: source,
        boundary: [[0, 0, -1], [0.01, 0, -1], [0.01, 0.01, -1], [0, 0.01, -1]],
        measured_edge: 0,
        tangent: [1, 0, 0],
        normal: [0, 0, 1]
      },
      traversaling_subarc: %{
        id: "developed arc",
        occurrence: source,
        points: [[0, 0, -1], [0, 0.004, -1], [0.006, 0.004, -1]],
        parameters: [1.0, 1.004, 1.01],
        tangents: [[0, 1, 0], [1, 0, 0]]
      }
    }

    pairing = %{
      occurrence: source,
      source_frame: issue.frame_id,
      fold_event: "authorized synthetic fold",
      from: %{origin: [0, 0, 0], basis: @axes},
      to: %{origin: [0.1, 0.2, 0], basis: [[0, 1, 0], [-1, 0, 0], [0, 0, 1]]},
      travel: [0, 0, 3],
      tip_patch: issue.tip_patch.id,
      traversaling_subarc: issue.traversaling_subarc.id
    }

    plane = fn z ->
      %{direction_sign: 1, corners: [[-1, -1, z], [1, -1, z], [1, 1, z], [-1, 1, z]]}
    end

    receiver = %{
      owner: "receiving holding",
      mode: :independent,
      phase: :receiving,
      frame_id: "own B frame",
      incoming: source,
      authorization: %{
        event: "current grant",
        owner: "receiving holding",
        source: "own B frame",
        incoming: source
      },
      entry: plane.(0),
      exit: plane.(1)
    }

    %{issue: issue, pairing: pairing, receiver: receiver}
  end

  test "both measured offices pass separately and conjointly in each expression", f do
    for chart <- ["A", "B"] do
      assert {:ok, result} = SeventhQualification.check(f.issue, f.pairing, f.receiver, chart)
      assert length(result.tip_patch) == 4
      assert length(result.traversaling_subarc) == 3

      for hits <- Map.values(result), hit <- hits do
        assert_in_delta hit.entry.parameter, 1 / 3, 1.0e-12
        assert_in_delta hit.exit.parameter, 2 / 3, 1.0e-12
      end
    end
  end

  test "absence, prepared material, missing fold and changed source refuse", f do
    assert {:error, :missing_issuing_source} =
             SeventhQualification.check(nil, f.pairing, f.receiver, "A")

    assert {:error, :missing_carried_correspondence} =
             SeventhQualification.check(
               put_in(f.issue, [:occurrence, :phase], :prepared),
               f.pairing,
               f.receiver,
               "A"
             )

    assert {:error, :missing_fold} =
             SeventhQualification.check(f.issue, %{f.pairing | fold_event: nil}, f.receiver, "A")

    assert {:error, :different_material_occurrence} =
             SeventhQualification.check(
               f.issue,
               put_in(f.pairing, [:occurrence, :tail, :direction], [0, 0, -1]),
               f.receiver,
               "B"
             )
  end

  test "the same .01 number from a foreign Needle, or a swapped role, is insufficient", f do
    assert {:error, :foreign_office_source} =
             SeventhQualification.check(
               put_in(f.issue, [:traversaling_subarc, :occurrence, :needle], "other"),
               f.pairing,
               f.receiver,
               "B"
             )

    assert {:error, :distinct_ordered_offices_required} =
             SeventhQualification.check(
               f.issue,
               %{f.pairing | tip_patch: f.pairing.traversaling_subarc},
               f.receiver,
               "A"
             )

    assert {:error, :terminal_patch_measure_or_order} =
             SeventhQualification.check(
               put_in(f.issue, [:tip_patch, :measured_edge], 1),
               f.pairing,
               f.receiver,
               "A"
             )

    assert {:error, :subarc_measure_or_order} =
             SeventhQualification.check(
               put_in(f.issue, [:traversaling_subarc, :tangents], [[1, 0, 0], [0, 1, 0]]),
               f.pairing,
               f.receiver,
               "A"
             )
  end

  test "chart B does not qualify a borrowed independent frame or grant", f do
    borrowed = %{f.receiver | frame_id: f.issue.frame_id}
    borrowed = put_in(borrowed.authorization.source, borrowed.frame_id)

    assert {:error, :receiving_authority} =
             SeventhQualification.check(f.issue, f.pairing, borrowed, "B")

    assert {:error, :receiving_authority} =
             SeventhQualification.check(
               f.issue,
               f.pairing,
               put_in(f.receiver, [:authorization, :event], nil),
               "B"
             )
  end

  test "finite limits, order, normal, parallel and wrong-way all refuse", f do
    for receiver <- [
          %{f.receiver | entry: f.receiver.exit, exit: f.receiver.entry},
          put_in(f.receiver, [:exit, :direction_sign], -1),
          put_in(f.receiver, [:exit, :corners], [[2, 2, 1], [3, 2, 1], [3, 3, 1], [2, 3, 1]])
        ] do
      assert {:error, {:finite_material_passage, _}} =
               SeventhQualification.check(f.issue, f.pairing, receiver, "A")
    end

    for travel <- [[0, 0, -3], [1, 0, 0], [0, 0, 0.5]] do
      assert {:error, {:finite_material_passage, _}} =
               SeventhQualification.check(f.issue, %{f.pairing | travel: travel}, f.receiver, "B")
    end

    assert {:error, :missing_or_invalid_finite_frame} =
             SeventhQualification.check(
               f.issue,
               put_in(f.pairing, [:to, :basis], [[0, 1, 0], [1, 0, 0], [0, 0, 1]]),
               f.receiver,
               "B"
             )
  end

  test "a valid Tip does not supply passage for a separate arc", f do
    displaced =
      update_in(f.issue, [:traversaling_subarc, :points], fn points ->
        Enum.map(points, fn [x, y, z] -> [x + 2, y, z] end)
      end)

    for chart <- ["A", "B"] do
      assert {:error, {:finite_material_passage, checks}} =
               SeventhQualification.check(displaced, f.pairing, f.receiver, chart)

      assert Enum.all?(checks.tip_patch, &is_map/1)
      assert checks.traversaling_subarc == [nil, nil, nil]
    end
  end

  test "completed closure has its own carried extent, selected Tone and once-only key", f do
    closure = %{
      id: "synthetic completed closure",
      occurrence: f.issue.occurrence,
      outcome: :completed,
      extent: %{chord: 1.0, developed: 1.1, resolved: 0.05}
    }

    tone = %{
      guard: "current synthetic Tone",
      elected: true,
      occurrence: f.issue.occurrence,
      hz: 440,
      level: 0.05
    }

    assert {:ok, %{event_key: key, comparison: sound}} =
             SeventhQualification.closure_tone(closure, tone, MapSet.new())

    assert_in_delta sound["endpoint"], 440 / 1.05, 1.0e-12

    assert {:error, :closure_already_emitted} =
             SeventhQualification.closure_tone(closure, tone, MapSet.new([key]))

    assert {:error, :no_eligible_resolved_extent} =
             SeventhQualification.closure_tone(
               put_in(closure.extent.resolved, 0),
               tone,
               MapSet.new()
             )

    assert {:error, :missing_completed_closure_or_elected_tone} =
             SeventhQualification.closure_tone(%{closure | outcome: :filed}, tone, MapSet.new())

    assert {:error, :missing_completed_closure_or_elected_tone} =
             SeventhQualification.closure_tone(
               closure,
               put_in(tone.occurrence.turn, 4),
               MapSet.new()
             )
  end
end
