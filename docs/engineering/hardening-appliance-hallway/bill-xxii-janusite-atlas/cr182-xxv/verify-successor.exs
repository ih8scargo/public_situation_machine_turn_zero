defmodule CR182Successor do
  alias PublicSituationMachineTurnZero.Grounding

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestOpening,
    CardRelationings,
    DirectedHarbor,
    DirectedSleeve,
    FurnishingSurface,
    ReceivedHailing
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  def check(receipt, profile, issuing, room, cards, native_guard, row, packet, exchange) do
    state = room.(profile)
    frame = state["frame"]
    current = cards.(profile)
    source = DirectedHarbor.source(frame, "saved", state["record"]["two"], nil)
    before = row.(profile)
    other_before = row.(issuing)
    %{} = a = ReceivedHailing.local_receiver(source, frame, current, "A")
    %{} = b = ReceivedHailing.local_receiver(source, frame, current, "B")
    true = a.side.term == b.side.term and b.side.term == receipt.receiving_term
    true = b.side.address == receipt.projected_hailing.toward.address
    true = receipt.receiving.turn == source.index
    true = a.side.here == b.side.here and frame["identity"] == b.side.frame
    true = a.side.plane == b.side.plane

    true =
      receipt.receiving.screen ==
        Enum.map(b.side.plane["corners"], &CardRelationings.point(&1, "B"))

    nil = ReceivedHailing.local_receiver(%{source | index: source.index + 1}, frame, current, "B")
    nil = ReceivedHailing.local_receiver(%{source | term: "wrong-term"}, frame, current, "B")

    nil =
      ReceivedHailing.local_receiver(
        %{source | file: Map.put(source.file, "revision", "wrong-revision")},
        frame,
        current,
        "B"
      )

    nil =
      ReceivedHailing.local_receiver(
        source,
        put_in(frame, ["holding"], "wrong-holding"),
        current,
        "B"
      )

    nil =
      ReceivedHailing.local_receiver(
        source,
        put_in(frame, ["antecedent", "turn"], source.index + 1),
        current,
        "B"
      )

    other = room.(issuing)["frame"]
    true = other["identity"] != frame["identity"]

    if source.index > 0 do
      nil =
        ReceivedHailing.local_receiver(
          source,
          put_in(frame, ["antecedent", "revision"], "wrong-revision"),
          current,
          "B"
        )

      nil = ReceivedHailing.local_receiver(source, other, current, "B")
    end

    {:error, :unauthorized_pathway} =
      Grounding.harbor_exchange(
        profile.token,
        "wrong-holding",
        native_guard.(profile),
        "metadata",
        Map.put(packet, "purpose", "harbor-regard")
      )

    {:ok, %{receipt: ^receipt}} = exchange.(profile, "metadata", packet)
    ^before = row.(profile)
    ^other_before = row.(issuing)

    assert_stop(receipt)
    road = FurnishingSurface.road_registration(b.proposal)
    opening = AtRestOpening.read(source, frame, current, state["revision"], "B")

    if source.index < 2 do
      %{turn: turn, route: ~w(NINTH SEVENTH FIFTH TWO), material_receipt: nil} = opening
      true = turn == source.index and road["developed"] > 1.0e-9
      %{receiving: %{facing: %{}}, office: _} = receipt.reseating

      %{stopping: stop, authored_what_for: nil, actual_tail_pinning: nil, seams: seams} =
        receipt.seam_accounts

      true = stop == receipt.receiving_gap
      true = Enum.all?(seams, &is_nil(&1.accepted_interval))
    else
      nil = opening
      nil = receipt[:reseating]
      true = road["developed"] == 0
      true = road["fromFrame"]["center"] == road["receivingFrame"]["center"]
    end

    %{
      issuing_turn: receipt.issuing.turn,
      receiving_turn: receipt.receiving.turn,
      signed_stop: receipt.receiving_gap,
      saved_file_term_and_owner_frame_match: true,
      adverse_frame_holding_term_revision_refused: true,
      prepared_road_developed: road["developed"],
      opening_bound: not is_nil(opening),
      all_three_cuts:
        Map.new(receipt.optical_approach.finite_following.cuts, fn {name, value} ->
          {name, %{standing: value.standing, hit: value.hit}}
        end)
    }
  end

  def assert_stop(receipt) do
    %{traces: traces, section: section} = receipt.receiving
    native = &CardRelationings.native_point(&1, "B")
    in_a = Enum.map(section, native)

    reversed =
      Enum.map(traces, fn t ->
        read = DirectedSleeve.trace(native.(t.toward), native.(t.from), in_a, "A")
        true = abs(read.hit.parameter + t.hit.parameter - 1) < 1.0e-9
        true = norm(sub(read.hit.point, native.(t.hit.point))) < 1.0e-9
        read
      end)

    %{side: "after", distance: distance} = ReceivedHailing.depth_gap(reversed, receipt.bounds)
    true = abs(distance - receipt.receiving_gap.distance) < 1.0e-9
    true = receipt.selectioning.stopping == receipt.receiving_gap
    nil = receipt.selectioning.accepted_interval
    nil = receipt.optical_approach.finite_following.common_forward_point
  end
end

fixture = System.fetch_env!("CR182_GOBBS_SUCCESSOR_FIXTURE")
marker = "  %{
    issuing: receipt.issuing.turn,"
[before, after_check] = fixture |> File.read!() |> String.split(marker, parts: 2)

hooks = """
  verified = CR182Successor.check(receipt, recipient, from, room, cards, guard, row, packet, exchange)
  Process.put(:cr182_checks, [verified | Process.get(:cr182_checks, [])])
"""

{_, vars} = Code.eval_string(before <> hooks <> marker <> after_check, [], file: fixture)
get = &Keyword.fetch!(vars, &1)
"ed91a07d515c38f8c0e4f6dfb5bdb8ad5d9d765e" = build = get.(:build)
[a_one, b_one, b_two] = Enum.map([:a_one, :b_one, :b_two], get)
true = b_one.xt["origin"] == b_two.xt["origin"]
true = b_one.head_tail["tail"]["point"] == b_two.pin
[1, 1, 0] = Enum.map([a_one, b_one, b_two], & &1.balance)
checks = Enum.reverse(Process.get(:cr182_checks))
[{1, 0}, {1, 1}, {1, 1}, {1, 2}] = Enum.map(checks, &{&1.issuing_turn, &1.receiving_turn})
[true, true, true, false] = Enum.map(checks, & &1.opening_bound)

get.(:write).("xxv-successor.json", %{
  executable: build,
  checks: checks,
  final_balances_a_and_b: [1, 0],
  b_xt_lineage_and_prior_tail_pin_equal: true,
  authenticated_turn_2_reload: Map.take(get.(:browser), ["turn", "equal", "sequence"])
})

IO.puts("CR-182 successor independent checks completed")
