# Run with mix test at this review checkpoint. Only the geometry, bounded source selection,
# and quantity resolution are native. Owner, Seat election, and grants below are synthetic.
defmodule BillXXVICR271Witness do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    DirectedHarbor,
    FurnishingSurface,
    ProjectioningManifold
  }

  alias PublicSituationMachineTurnZero.Workshop.GroceryFurnishing

  @epsilon 1.0e-9

  test "A's bounded source meets B's particular prepared face in both chart orders" do
    b = receiver("b", 1, [4, 1, -3])
    a = receiver("a", 2, [3, 1, -3])

    for {from, here, lateral, charts} <- [{a, b, 1.25, ~w(A B)}, {b, a, -0.75, ~w(B A)}] do
      face = face_for(here)
      offered = offer(from, here.owner, lateral)
      grant = Map.take(offered, [:source, :toward, :extent])
      saved = {here, face, offered, grant}

      for chart <- charts do
        assert {:ok, hit} = regarded_gate(here, face, offered, grant, chart)
        [u, v] = hit.uv
        assert_in_delta u, 0.625, @epsilon
        assert_in_delta v, 0.25, @epsilon
        assert_in_delta hit.signed, 4.0, @epsilon
        assert_in_delta hit.parameter, 0.5, @epsilon
        assert hit.seat_offset == if(chart == "A", do: [0.25, -0.5, 1.0], else: [0.25, 1.0, 0.5])
        assert hit.native_point == add(here.seat, [0.25, -0.5, 1.0])
        assert hit.residual < @epsilon
        assert hit.operation_performed == false

        chart_point = &CardRelationings.point(&1, chart)
        corners = Enum.map(face.corners, chart_point)
        [start, finish] = Enum.map(offered.segment, chart_point)
        reverse = ProjectioningManifold.finite_incidence(corners, finish, sub(start, finish))
        assert reverse.point == hit.point
        assert_in_delta reverse.signed, -4.0, @epsilon
        assert_in_delta reverse.parameter, 1.0 - hit.parameter, @epsilon

        assert regarded_gate(here, nil, offered, grant, chart) == :selection_held

        invalid = [
          %{face | owner: from.owner},
          %{face | seat_occasion: here.seat_occasion - 1},
          %{face | locative_receipt: "previous-receipt"},
          %{face | pocket: "other-pocket"},
          %{face | confirmation: here.confirmation - 1},
          %{face | predecessor: "other-predecessor"},
          %{face | face: "reverse"},
          %{face | revision: "old-square-revision"},
          %{face | role: :ft},
          %{face | turn: 1}
        ]

        for candidate <- invalid do
          assert regarded_gate(here, candidate, offered, grant, chart) == :selection_held
        end

        assert regarded_gate(here, face, %{offered | role: :tf}, grant, chart) == :source_held

        assert regarded_gate(here, face, %{offered | extent: [1, 7]}, grant, chart) ==
                 :source_held

        assert regarded_gate(here, face, %{offered | source: "previous-source"}, grant, chart) ==
                 :source_held

        for offset <- [[0.75, 0, 0], [1, 0, 0]] do
          outside = %{offered | segment: Enum.map(offered.segment, &add(&1, offset))}
          assert regarded_gate(here, face, outside, grant, chart) == :incidence_held
        end

        reversed = %{offered | segment: Enum.reverse(offered.segment)}
        assert regarded_gate(here, face, reversed, grant, chart) == :incidence_held
        assert regarded_gate(here, face, offered, grant, chart) == {:ok, hit}
      end

      assert {here, face, offered, grant} == saved
    end
  end

  test "authored selections address both distinct preparations and the one own provision revision" do
    a = appointments("a")
    b = appointments("b")
    initial = read(a)

    assert row(initial, "tomatoes").unmet == 300_000
    assert row(initial, "spinach").unmet == 200_000
    assert row(read(b), "tomatoes").unmet == 0
    assert row(read(b), "spinach") == nil
    assert hd(a.preparations).source.id == hd(b.preparations).source.id
    refute hd(a.preparations).source.occurrence == hd(b.preparations).source.occurrence

    tomato = row(initial, "tomatoes")
    assert Enum.map(tomato.preparations, & &1.source.extent) == [[1, 17], [36, 52]]
    assert Enum.map(tomato.preparations, & &1.id) == ["p1/tomatoes", "p2/tomatoes"]
    assert Enum.map(tomato.preparations, & &1.amount) == [300, 200]
    assert Enum.map(tomato.provisions, & &1.amount) == [200]
    assert read(%{a | preparations: [hd(a.preparations) | a.preparations]}) == initial

    proposed = local_provision("a", "tomatoes", 350, "2")
    old = hd(tomato.provisions)
    change = %{id: "a/election/1", expected: old.source.revision, next: proposed}
    assert {:ok, a, preview} = elect(a, change, :preview)
    assert preview.before == 200 and preview.after == 350
    assert row(preview.reading, "tomatoes").unmet == 150_000
    assert preview.reading.operation_performed == false
    assert {:ok, a, :declined} = elect(a, change, :decline)
    assert read(a) == initial

    assert {:ok, current, receipt} = elect(a, change, :confirm)
    assert receipt == %{line: proposed.source.line, revision: "2", supersedes: "1"}
    assert {:ok, ^current, ^receipt} = elect(current, change, :confirm)
    assert elect(current, %{change | id: "a/other"}, :confirm) == :stale
    assert elect(current, %{change | next: %{proposed | amount: 351}}, :confirm) == :conflicting
    assert elect(a, %{change | next: %{proposed | owner: "b"}}, :confirm) == :ineligible
    assert elect(a, %{change | next: %{proposed | observed_as_of: nil}}, :confirm) == :ineligible

    # A fresh detached read reconstructs only the elected synthetic state and its receipt.
    restored = current |> :erlang.term_to_binary() |> :erlang.binary_to_term([:safe])
    next_reading = read(restored)
    assert next_reading == read(current)
    assert row(next_reading, "tomatoes").unmet == 150_000
    assert row(next_reading, "spinach") == row(initial, "spinach")
    assert current.preparations == a.preparations
    assert read(b) == read(appointments("b"))
    assert {:ok, ^restored, ^receipt} = elect(restored, change, :confirm)

    b_next = local_provision("b", "tomatoes", 125, "2")
    b_election = %{id: "b/election/1", expected: "1", next: b_next}
    assert {:ok, b_revised, _} = elect(b, b_election, :confirm)
    assert row(read(b_revised), "tomatoes").unmet == 175_000

    [first] = b.preparations
    duplicate = %{b | preparations: [first, first]}
    second = %{first | id: "p2/tomatoes"}
    assert read(duplicate) == read(b)
    assert row(read(%{b | preparations: [first, second]}), "tomatoes").unmet == 200_000
    assert read(%{b | preparations: [first, %{first | amount: 1}]}).status == :input_held
    assert read(%{a | preparations: a.preparations ++ b.preparations}).status == :input_held
    assert row(read(%{b | provisions: []}), "tomatoes").reason == :missing_provision

    [stock] = b.provisions

    for invalid <- [%{stock | unit: "ml"}, %{stock | amount: 0.125, unit: "kg"}] do
      assert row(read(%{b | provisions: [invalid]}), "tomatoes").reason ==
               :unknown_or_incompatible_provision
    end
  end

  test "identical returned text needs a new current occurrence and finite selection" do
    text = "p1 tomatoes 300 g"
    original = authored("shared-recipe", "1", text, 7)
    intervening = authored("shared-recipe", "2", "p1 tomatoes 301 g", 8)
    returned = authored("shared-recipe", "1", text, 9)
    selection = exact_selection(original, 1, String.length(text), "selection/7")
    saved = %{"harborLooking" => %{original.id => selection}}

    assert original.file == returned.file and original.text == returned.text
    assert original.id != returned.id
    assert DirectedHarbor.current(original, saved) == selection
    assert DirectedHarbor.current(intervening, saved) == nil
    assert DirectedHarbor.current(returned, saved) == nil
    assert DirectedHarbor.fashion(original, %{selection | "count" => 18}) == nil

    current = exact_selection(returned, 1, String.length(text), "selection/9")
    assert DirectedHarbor.metadata(returned, current).particular == text

    refute DirectedHarbor.metadata(returned, current).reference ==
             DirectedHarbor.metadata(original, selection).reference
  end

  test "only the explicitly furnished Notice extent survives both current grants" do
    a = appointments("a")
    reference = hd(a.preparations).source

    notice = %{
      id: "a/notice",
      revision: "1",
      extent: [1, 8],
      text: "tomatoes · private remainder",
      referent: reference
    }

    request = %{id: notice.id, revision: notice.revision, extent: notice.extent, recipient: "b"}
    notice_grant = Map.merge(request, %{expires: 30, withdrawn: false})
    source_grant = %{recipient: "b", referent: reference, expires: 30, withdrawn: false}
    receipt = %{which: notice.id, revision: "1", prior_lawful: true}

    assert notice_read(notice, request, notice_grant, source_grant, 20) ==
             %{notice: notice.id, revision: "1", extent: [1, 8], text: "tomatoes"}

    refute notice_read(notice, request, nil, source_grant, 20)
    refute notice_read(notice, request, notice_grant, nil, 20)
    refute notice_read(notice, %{request | recipient: "c"}, notice_grant, source_grant, 20)
    refute notice_read(notice, %{request | extent: [1, 9]}, notice_grant, source_grant, 20)
    refute notice_read(notice, request, notice_grant, source_grant, 30)
    refute notice_read(%{notice | revision: "2"}, request, notice_grant, source_grant, 20)
    refute notice_read(notice, request, %{notice_grant | withdrawn: true}, source_grant, 20)
    refute notice_read(notice, request, notice_grant, %{source_grant | withdrawn: true}, 20)

    other_row = a.preparations |> Enum.find(&(&1.ingredient == "spinach")) |> Map.fetch!(:source)
    refute notice_read(notice, request, notice_grant, %{source_grant | referent: other_row}, 20)
    assert receipt == %{which: notice.id, revision: "1", prior_lawful: true}
  end

  test "bounded PRETEND approach retains the arriving COB and needs a separate prospective grant" do
    arriving = %{reference: "prospective-b", cob: "b/own-cob", profile: nil, locality: nil}
    approach = %{source: "a/furnished-occurrence", framing: "a/finite-framing", extent: [1, 8]}
    grant = %{arriving: arriving.reference, approach: approach, expires: 30}
    named_hailing = %{recipient: "profile/b", purpose: :named_hailing}

    assert preview_arrival(arriving, approach, nil, 20) == {:held, arriving.cob}
    assert preview_arrival(arriving, approach, named_hailing, 20) == {:held, arriving.cob}
    assert preview_arrival(arriving, approach, grant, 30) == {:held, arriving.cob}

    assert preview_arrival(arriving, %{approach | extent: [1, 9]}, grant, 20) ==
             {:held, arriving.cob}

    assert preview_arrival(arriving, approach, grant, 20) ==
             {:pretend, %{cob: arriving.cob, eligible_extent: [1, 8], operation_performed: false}}
  end

  defp preview_arrival(
         arriving,
         approach,
         %{arriving: candidate, approach: entitled, expires: expires},
         now
       )
       when candidate == arriving.reference and entitled == approach and now < expires do
    {:pretend, %{cob: arriving.cob, eligible_extent: approach.extent, operation_performed: false}}
  end

  defp preview_arrival(arriving, _, _, _), do: {:held, arriving.cob}

  defp receiver(owner, occasion, seat) do
    %{
      owner: owner,
      role: :tf,
      holding: owner <> "/holding",
      seat: seat,
      seat_occasion: occasion,
      locative_receipt: owner <> "/receipt",
      confirmation: occasion + 3,
      pocket: owner <> "/pocket",
      predecessor: owner <> "/prepared",
      turn: 0,
      square: owner <> "/existing-square",
      face: "toward",
      revision: owner <> "/square-revision"
    }
  end

  defp face_for(here) do
    offsets = [[-1, -1, 1], [1, -1, 1], [1, 1, 1], [-1, 1, 1]]
    Map.put(here, :corners, Enum.map(offsets, &add(here.seat, &1)))
  end

  defp offer(from, toward, lateral) do
    %{
      source: from.owner <> "/furnished-occurrence",
      owner: from.owner,
      role: :ft,
      toward: toward,
      extent: [1, 8],
      segment: Enum.map([[lateral, -0.5, -1], [lateral, -0.5, 3]], &add(from.seat, &1))
    }
  end

  defp regarded_gate(here, election, offered, grant, chart) do
    cond do
      offered.role != :ft or offered.owner == here.owner or offered.toward != here.owner or
          Map.take(offered, [:source, :toward, :extent]) != grant ->
        :source_held

      is_nil(election) or Map.drop(election, [:corners]) != here ->
        :selection_held

      true ->
        project_gate(here, election, offered, chart)
    end
  end

  defp project_gate(here, election, offered, chart) do
    point = &CardRelationings.point(&1, chart)
    [start, finish] = Enum.map(offered.segment, point)
    corners = Enum.map(election.corners, point)

    case ProjectioningManifold.finite_incidence(corners, start, sub(finish, start)) do
      %{inside: true, parameter: t, signed: signed} = hit when t > 0 and t < 1 and signed > 0 ->
        native = CardRelationings.native_point(hit.point, chart)
        residual = point.(native) |> sub(hit.point) |> Enum.map(&abs/1) |> Enum.max()

        {:ok,
         Map.merge(hit, %{
           seat_offset: sub(hit.point, point.(here.seat)),
           native_point: native,
           residual: residual,
           operation_performed: false
         })}

      _ ->
        :incidence_held
    end
  end

  defp add(a, b), do: Enum.zip_with(a, b, &Kernel.+/2)
  defp sub(a, b), do: Enum.zip_with(a, b, &Kernel.-/2)

  defp authored(file, revision, text, occasion) do
    frame = %{
      "identity" => "frame/" <> file,
      "anchor" => %{},
      "two" => %{"source" => file, "address" => [0, 0]},
      "antecedent" => %{"turn" => 0}
    }

    draft = %{
      "id" => file,
      "text" => text,
      "digest" => FurnishingSurface.digest(text),
      "source" => file,
      "address" => [0, 0],
      "authored" => %{"descriptor" => %{"id" => file, "revision" => revision}}
    }

    source = DirectedHarbor.source(frame, "saved", draft, nil)
    %{source | id: DirectedHarbor.seal({source.id, occasion})}
  end

  defp exact_selection(source, start, count, occasion) do
    selected =
      DirectedHarbor.fashion(source, %{
        "start" => start,
        "count" => count,
        "bearing" => "provision"
      })

    Map.put(selected, "occasion", occasion)
  end

  defp record(owner, source, line, start, occurrence) do
    selection = exact_selection(source, start, String.length(line), occurrence)
    current = DirectedHarbor.current(source, %{"harborLooking" => %{source.id => selection}})
    meta = DirectedHarbor.metadata(source, current)
    [id, ingredient, amount, unit] = String.split(meta.particular)

    %{
      owner: owner,
      id: id <> "/" <> ingredient,
      ingredient: ingredient,
      amount: String.to_integer(amount),
      unit: unit,
      source: %{
        id: source.id,
        file: source.file["id"],
        revision: source.file["revision"],
        line: meta.reference,
        extent: meta.extent,
        occurrence: current["occasion"]
      }
    }
  end

  defp appointments(owner) do
    recipe = ["p1 tomatoes 300 g", "p1 spinach 100 g", "p2 tomatoes 200 g", "p2 spinach 150 g"]
    source = authored("shared-recipe", "1", Enum.join(recipe, "\n"), 1)
    lines = if owner == "a", do: recipe, else: Enum.take(recipe, 1)

    {preparations, _} =
      Enum.map_reduce(lines, 1, fn line, start ->
        {record(owner, source, line, start, owner <> "/selection/" <> Integer.to_string(start)),
         start + String.length(line) + 1}
      end)

    provisions =
      if owner == "a",
        do: [
          local_provision(owner, "tomatoes", 200, "1"),
          local_provision(owner, "spinach", 50, "1")
        ],
        else: [local_provision(owner, "tomatoes", 400, "1")]

    %{owner: owner, preparations: preparations, provisions: provisions, receipts: %{}}
  end

  defp local_provision(owner, ingredient, amount, revision) do
    line = "available #{ingredient} #{amount} g"

    source =
      authored(owner <> "/provision/" <> ingredient, revision, line, String.to_integer(revision))

    owner
    |> record(source, line, 1, owner <> "/own/" <> revision)
    |> Map.put(:observed_as_of, "2026-12-25 · synthetic")
  end

  defp read(state),
    do: GroceryFurnishing.resolve(state.owner, state.preparations, state.provisions)

  defp row(reading, ingredient), do: Enum.find(reading.rows, &(&1.ingredient == ingredient))

  defp elect(state, change, action) do
    case state.receipts[change.id] do
      {^change, receipt} when action == :confirm -> {:ok, state, receipt}
      {_other, _receipt} -> :conflicting
      nil -> act(state, change, action)
    end
  end

  defp act(state, change, action) do
    next = change.next
    previous = Enum.find(state.provisions, &(&1.id == next.id))

    cond do
      is_nil(previous) or next.owner != state.owner or not is_binary(next.observed_as_of) or
        next.source.file != previous.source.file or next.ingredient != previous.ingredient ->
        :ineligible

      previous.source.revision != change.expected or
          previous.source.revision == next.source.revision ->
        :stale

      action == :decline ->
        {:ok, state, :declined}

      true ->
        changed = %{
          state
          | provisions: Enum.map(state.provisions, &if(&1.id == next.id, do: next, else: &1))
        }

        receipt = %{
          line: next.source.line,
          revision: next.source.revision,
          supersedes: previous.source.revision
        }

        case action do
          :preview ->
            {:ok, state, %{before: previous.amount, after: next.amount, reading: read(changed)}}

          :confirm ->
            {:ok, put_in(changed.receipts[change.id], {change, receipt}), receipt}
        end
    end
  end

  defp notice_read(
         notice,
         request,
         %{withdrawn: false} = permission,
         %{withdrawn: false} = source,
         now
       ) do
    with true <- Map.take(permission, [:id, :revision, :extent, :recipient]) == request,
         true <-
           Map.take(notice, [:id, :revision, :extent]) ==
             Map.take(request, [:id, :revision, :extent]),
         true <- source.recipient == request.recipient and source.referent == notice.referent,
         true <- now < permission.expires and now < source.expires do
      [first, last] = request.extent

      %{
        notice: notice.id,
        revision: notice.revision,
        extent: request.extent,
        text: String.slice(notice.text, first - 1, last - first + 1)
      }
    else
      _ -> nil
    end
  end

  defp notice_read(_, _, _, _, _), do: nil
end
