ExUnit.start()

defmodule CR265XXVILineLanterning do
  @moduledoc false
  use ExUnit.Case, async: true

  @notice_fields [:id, :target, :span, :summary]
  @conditions [:quiet_until_asked, :example_on_request]

  test "A-first and independent reciprocal owners hold two authored revisions and elect one own effect" do
    for {actor, other} <- [{owner(:a), owner(:b)}, {owner(:b), owner(:a)}] do
      target = target()
      first = notice(actor, target, :n1, "Wait quietly.")
      second = notice(actor, target, :n2, "Wait until I ask.", :n1)

      assert {:ok, placed} = place(actor, target, first)
      assert placed.own_lanterns == [{:placement, :n1}]
      assert placed.active == :ordinary

      assert {:ok, quiet} = condition(placed, target, :n1, 0, :quiet_until_asked)
      assert {:ok, ^quiet} = condition(quiet, target, :n1, 0, :quiet_until_asked)
      assert {:error, :condition} = condition(quiet, target, :n1, 1, :arbitrary)
      assert {:error, :condition} = condition(quiet, target, :n1, 0, :example_on_request)
      assert {:ok, updated} = place(quiet, target, second)
      assert {:ok, ^updated} = place(updated, target, second)
      assert {:error, :conflict} = place(updated, target, %{second | summary: "Different"})
      assert updated.active == {:n1, :quiet_until_asked}
      assert updated.history.n1 == first
      assert updated.own_lanterns == [{:placement, :n1}, {:conditioning, :n1}, {:placement, :n2}]

      common = Map.take(target, [:id, :occurrence, :revision])
      assert public(updated, target) == public(actor, target)
      assert public(updated, target) == common
      assert other.condition_revision == 0 and other.history == %{}

      for chart <- actor.charts do
        view = %{chart: chart, floor: "flooring:0", inward: :line, focus: :surveyed_jamb}
        assert {:ok, ^view, ^updated} = return(view, actor, updated)
      end
    end
  end

  test "target and author custody require exact occurrence, grapheme span and Pocketing" do
    actor = owner(:a)
    target = target()
    good = notice(actor, target, :n1, "Wait quietly.")
    assert {:ok, placed} = place(actor, target, good)

    for adverse <- [
          %{good | author: :b},
          %{good | binding: owner(:b).binding},
          %{good | span: {0, 0}},
          %{good | span: {1, 999}},
          %{good | span: {-1, 4}},
          %{good | summary: "   "},
          %{good | supersedes: :absent}
        ] do
      assert {:error, :source} = place(actor, target, adverse)
    end

    same_text_new_occurrence = %{target | occurrence: :c9, revision: 9}
    assert {:error, :source} = place(actor, same_text_new_occurrence, good)

    assert {:error, :condition} =
             condition(placed, same_text_new_occurrence, :n1, 0, :quiet_until_asked)

    assert placed.history.n1.target == target_ref(target)

    signed_geometry = %{target | text: nil}
    assert {:error, :source} = place(actor, signed_geometry, good)
  end

  test "explicit scope and independent current referent entitlement gate all reads and receipts" do
    for {actor, recipient} <- [{owner(:a), :b}, {owner(:b), :a}] do
      target = target()
      {:ok, placed} = place(actor, target, notice(actor, target, :n1, "Wait quietly."))

      audience = %{
        id: recipient,
        frame: {recipient, :frame},
        entitled: target_ref(target),
        span: {5, 11}
      }

      permitted = %{recipient => audience}
      assert :unavailable == visible(placed, nil, audience, target, 20)

      {:ok, previewed, offer} = preview(placed, :n1, recipient, permitted, 20)
      assert :unavailable == visible(placed, offer, audience, target, 21)
      assert {:error, :audience} = preview(placed, :n1, :public, permitted, 20)
      assert {:ok, shared, grant} = dispatch(previewed, offer, target, permitted, 21)
      assert {:error, :audience} = dispatch(placed, offer, target, permitted, 21)

      assert {:error, :audience} =
               dispatch(previewed, offer, target, %{recipient => %{audience | span: {5, 10}}}, 21)

      assert {:error, :audience} =
               dispatch(previewed, offer, target, %{recipient => %{audience | entitled: nil}}, 21)

      assert {:error, :audience} =
               dispatch(previewed, %{offer | until: 999}, target, permitted, 21)

      assert {:error, :audience} =
               dispatch(%{previewed | source_access: nil}, offer, target, permitted, 21)

      assert {:error, :audience} = dispatch(placed, offer, target, %{}, 21)
      assert {:ok, payload} = visible(shared, grant, audience, target, 21)
      assert Map.keys(payload) |> Enum.sort() == Enum.sort(@notice_fields)
      assert payload.target == target_ref(target)
      assert payload.span == {5, 11}
      assert :unavailable == visible(shared, grant, %{audience | span: {5, 10}}, target, 21)
      assert :unavailable == visible(shared, grant, %{audience | entitled: nil}, target, 21)
      assert :unavailable == visible(shared, grant, %{audience | frame: :old}, target, 21)
      assert :unavailable == visible(shared, grant, %{audience | id: :wrong}, target, 21)
      assert :unavailable == visible(shared, grant, audience, target, 30)
      assert :unavailable == visible(shared, grant, audience, %{target | occurrence: :c9}, 21)

      assert {:declined, %{}} == receive_offer(shared, grant, audience, target, 21, %{}, :decline)

      assert {:accepted, received} =
               receive_offer(shared, grant, audience, target, 21, %{}, :accept)

      assert {:accepted, ^received} =
               receive_offer(shared, grant, audience, target, 21, received, :accept)

      assert received[grant.id] == payload
      assert :unavailable == visible(shared, %{grant | until: 999}, audience, target, 21)
      assert :unavailable == visible(%{shared | source_access: nil}, grant, audience, target, 21)

      {:ok, revised} = place(shared, target, notice(actor, target, :n2, "Still quietly.", :n1))
      assert :unavailable == visible(revised, grant, audience, target, 21)
      revoked = revoke(shared, grant.id)
      assert :unavailable == visible(revoked, grant, audience, target, 21)

      assert {:error, ^received} =
               receive_offer(revoked, grant, audience, target, 21, received, :accept)

      assert {:ok, proposal} = propose(placed, target, :n1)
      assert proposal == %{notice: :n1, target: target_ref(target), status: :pending}
      assert public(placed, target) == public(actor, target)
    end
  end

  defp owner(id) do
    %{
      id: id,
      binding: {id, :holding, :first_receipt, :pocket, :term, 0},
      charts: if(id == :a, do: ["A", "B"], else: ["B", "A"]),
      seat: [3, 1, -3],
      source_access: target_ref(target()),
      offers: %{},
      grants: %{},
      history: %{},
      latest: nil,
      own_lanterns: [],
      active: :ordinary,
      condition_revision: 0,
      last_election: nil
    }
  end

  defp target, do: %{id: :common_line, occurrence: :c7, revision: 7, text: "WAIT AT THE LINE."}
  defp target_ref(target), do: Map.take(target, [:id, :occurrence, :revision])
  defp public(_, target), do: target_ref(target)

  defp notice(actor, target, id, summary, prior \\ nil) do
    %{
      id: id,
      author: actor.id,
      binding: actor.binding,
      target: target_ref(target),
      summary: summary,
      span: {5, 11},
      supersedes: prior
    }
  end

  defp place(actor, target, notice) do
    case Map.fetch(actor.history, notice.id) do
      {:ok, ^notice} ->
        if current?(actor, target, notice), do: {:ok, actor}, else: {:error, :source}

      {:ok, _} ->
        {:error, :conflict}

      :error ->
        insert(actor, target, notice)
    end
  end

  defp insert(actor, target, notice) do
    with true <- current?(actor, target, notice),
         true <- notice.supersedes == actor.latest,
         true <- String.trim(notice.summary) != "",
         true <- span?(target.text, notice.span) do
      {:ok,
       %{
         actor
         | history: Map.put(actor.history, notice.id, notice),
           latest: notice.id,
           own_lanterns: actor.own_lanterns ++ [{:placement, notice.id}]
       }}
    else
      _ -> {:error, :source}
    end
  end

  defp span?(text, {start, count}) when is_binary(text) and start >= 0 and count > 0,
    do: start + count <= String.length(text)

  defp span?(_, _), do: false

  defp current?(actor, target, notice),
    do:
      notice.author == actor.id and notice.binding == actor.binding and
        actor.source_access == target_ref(target) and
        notice.target == target_ref(target)

  defp condition(actor, target, id, revision, value) do
    election = {id, revision, value, target_ref(target)}

    with %{id: ^id} = notice <- actor.history[id],
         true <- current?(actor, target, notice),
         true <- value in @conditions do
      cond do
        actor.last_election == election ->
          {:ok, actor}

        actor.condition_revision != revision or actor.latest != id ->
          {:error, :condition}

        true ->
          {:ok,
           %{
             actor
             | condition_revision: revision + 1,
               active: {id, value},
               last_election: election,
               own_lanterns: actor.own_lanterns ++ [{:conditioning, id}]
           }}
      end
    else
      _ -> {:error, :condition}
    end
  end

  defp preview(actor, id, recipient, grants, now) do
    with ^id <- actor.latest,
         %{target: target, span: span} <- actor.history[id],
         %{frame: frame, entitled: ^target, span: scope} <- grants[recipient],
         true <- span_covers?(scope, span) do
      offer = %{
        id: {actor.id, id, recipient},
        owner: actor.id,
        notice: id,
        target: target,
        span: span,
        recipient: recipient,
        frame: frame,
        status: :preview,
        until: now + 10
      }

      {:ok, %{actor | offers: Map.put(actor.offers, offer.id, offer)}, offer}
    else
      _ -> {:error, :audience}
    end
  end

  defp dispatch(actor, %{status: :preview} = offer, target, grants, now) do
    if actor.offers[offer.id] == offer and not Map.has_key?(actor.grants, offer.id) and
         actor.source_access == offer.target and offer.owner == actor.id and
         offer.notice == actor.latest and
         target_ref(target) == offer.target and
         eligible_recipient?(grants[offer.recipient], offer) and
         now < offer.until do
      grant = %{offer | status: :granted}
      {:ok, %{actor | grants: Map.put(actor.grants, offer.id, grant)}, grant}
    else
      {:error, :audience}
    end
  end

  defp eligible_recipient?(
         %{id: id, frame: frame, entitled: ref, span: scope},
         %{recipient: id, frame: frame, target: ref, span: span}
       ),
       do: span_covers?(scope, span)

  defp eligible_recipient?(_, _), do: false

  defp revoke(actor, id),
    do: update_in(actor.grants[id], &Map.put(&1, :status, :revoked))

  defp visible(actor, %{status: :granted} = grant, audience, target, now) do
    if actor.grants[grant.id] == grant and actor.source_access == grant.target and
         grant.owner == actor.id and actor.latest == grant.notice and
         grant.recipient == audience.id and grant.frame == audience.frame and
         grant.target == audience.entitled and grant.target == target_ref(target) and
         span_covers?(audience.span, grant.span) and
         now < grant.until do
      {:ok, Map.take(actor.history[grant.notice], @notice_fields)}
    else
      :unavailable
    end
  end

  defp visible(_, _, _, _, _), do: :unavailable

  defp span_covers?({allowed_at, allowed_count}, {at, count}),
    do: at >= allowed_at and at + count <= allowed_at + allowed_count

  defp span_covers?(_, _), do: false

  defp receive_offer(_, _, _, _, _, received, :decline), do: {:declined, received}

  defp receive_offer(actor, grant, audience, target, now, received, :accept) do
    case visible(actor, grant, audience, target, now) do
      {:ok, payload} -> {:accepted, Map.put_new(received, grant.id, payload)}
      :unavailable -> {:error, received}
    end
  end

  defp propose(actor, target, id) do
    with %{id: ^id} = notice <- actor.history[id], true <- current?(actor, target, notice) do
      {:ok, %{notice: id, target: target_ref(target), status: :pending}}
    else
      _ -> {:error, :source}
    end
  end

  defp return(view, previous, present) do
    if previous.binding == present.binding and previous.seat == present.seat,
      do: {:ok, view, present},
      else: {:error, :source}
  end
end
