defmodule PublicSituationMachineTurnZero.GobbsFirstXtTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AcquiredTail,
    AtRestStorybooking,
    AtRestReceivingCourse,
    AtRestNativeIII,
    CardMotor,
    CardRelationings,
    FurnishingSurface,
    InauguralComingAboard,
    ResponsiveApproach,
    TheatreStanding
  }

  setup_all do
    door = InauguralComingAboard.prepared()
    [_, pocket] = InauguralComingAboard.pockets(door)

    {:ok, lock} =
      InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

    ready =
      CardMotor.initial()
      |> event("inaugural_seat")
      |> event("inaugural_within", %{"direction" => 1})
      |> event("inaugural_rooming", %{"door" => door})
      |> event("inaugural_confirm", %{"lock" => lock})
      |> event("ordinary_aboard")

    first = opening(ready, "FIRST synthetic File occurrence", 0)
    retained = opening(first, "SECOND synthetic File occurrence", 1)
    fresh = opening(first, "THIRD synthetic File occurrence", 1, -1.25)
    %{ready: ready, first: first, retained: retained, fresh: fresh}
  end

  test "inaugural event follows the signed Seat and Pocketing through retained and fresh SECOND XT",
       s do
    for {cards, aperture} <- [{s.first, 1}, {s.retained, 1}, {s.fresh, 2}] do
      a = AtRestStorybooking.cob(cards, "A")
      b = AtRestStorybooking.cob(cards, "B")
      assert a.opening == aperture
      assert a.first_xt_lineage.first_pocket == "rooming:pretend/01/pocketing/02"
      assert a.first_xt_lineage.first_address == [0, 0]
      assert a.first_xt_lineage.seat_occasion == 1
      assert a.first_xt_lineage.seat_occasion < a.first_xt_lineage.confirmation
      assert a.first_xt_lineage.confirmation < a.first_xt_lineage.receiver_occasion
      assert a.first_xt_lineage.receiver_occasion == cards["sequence"]
      assert a.first_xt_lineage.receiver_corners == a.reference
      assert b.first_xt_lineage.receiver_corners == b.reference
      assert a.first_xt_lineage.receiver_inverse < 1.0e-9
      assert b.first_xt_lineage.receiver_inverse < 1.0e-9
      assert a.first_xt_lineage.fold == nil
      assert a.mounting == nil and a.release == nil
      assert a.following.tip == nil

      for key <- [:first_xt, :zero_to_one, :receiver_corners] do
        assert Enum.map(a.first_xt_lineage[key], &CardRelationings.point(&1, "B")) ==
                 b.first_xt_lineage[key]
      end
    end
  end

  test "TURN ZERO closure retains its own inaugural Seat and signed Tongue Return", %{
    ready: cards
  } do
    %{first: %{sequence: occasion}} = AtRestNativeIII.locative_receipts(cards)
    wall = %{holding: "first-xt-test", turn: 0, wedge: %{from_occasion: occasion}}
    a = AtRestReceivingCourse.turn_zero_closure(cards, wall, "A")
    b = AtRestReceivingCourse.turn_zero_closure(cards, wall, "B")

    assert a.status == :reference
    assert a.source_revision == b.source_revision
    assert a.locative_occasion == occasion
    assert b.seat == CardRelationings.point(a.seat, "B")
    assert b.sacral == CardRelationings.point(a.sacral, "B")

    for read <- [a, b] do
      assert read.operation == :none
      assert read.tunnel_swing == nil
      assert read.tongue.engagement == nil
      assert read.tongue.seat_residual < 1.0e-9
      assert read.tongue.inverse_residual < 1.0e-9
      assert read.tongue.return_path == Enum.reverse(read.tongue.ordered_path)
    end

    for invalid <- [
          %{wall | holding: "foreign"},
          %{wall | turn: 1},
          put_in(wall.wedge.from_occasion, occasion + 1)
        ] do
      assert %{status: :held, operation: :none} =
               AtRestReceivingCourse.turn_zero_closure(cards, invalid, "A")
    end
  end

  test "the exact TURN ZERO Seat does not supply a TF Stanchion Square election", %{ready: cards} do
    %{first: first} = AtRestNativeIII.locative_receipts(cards)
    wall = %{holding: first.holding, turn: 0, wedge: %{from_occasion: first.sequence}}
    a = AtRestReceivingCourse.tf_aperture(cards, wall, "A")
    b = AtRestReceivingCourse.tf_aperture(cards, wall, "B")

    assert a.missing_operand == :own_directed_square_election
    assert a.square == nil and a.gate.standing == :held
    assert a.seat_binding.address == first.address
    assert a.seat_binding.pocket == first.pocket
    assert a.seat_binding.locative_occasion == first.sequence
    assert a.seat_binding.source_revision == b.seat_binding.source_revision

    mapped_offset =
      Enum.zip_with(
        CardRelationings.point(a.seat_binding.sacral, "B"),
        CardRelationings.point(a.seat_binding.seat, "B"),
        &Kernel.-/2
      )

    assert mapped_offset == b.seat_binding.seat_to_sacral

    assert a.closure.tunnel_swing == nil and a.closure.tongue.engagement == nil

    for invalid <- [
          %{wall | holding: "other"},
          put_in(wall.wedge.from_occasion, first.sequence + 1)
        ] do
      actual = AtRestReceivingCourse.tf_aperture(cards, invalid, "B")
      assert actual.missing_operand == :same_inaugural_seat_and_locative_receipt
      assert actual.seat_binding == nil and actual.square == nil
    end
  end

  test "forged FIRST XT, wrong inaugural Holding, and changed receiver or custody cannot qualify",
       s do
    for mutation <- [
          fn t -> put_in(t, ~w(reciprocalSuccession firstXt origin seatOccasion), 2) end,
          fn t -> update_in(t, ~w(plane corners), &Enum.reverse/1) end,
          fn t -> put_in(t, ~w(reciprocalSuccession revision), "foreign TERM") end,
          fn t ->
            put_in(t, ~w(reciprocalSuccession headTail head projected point), [0, 0, 0])
          end,
          fn t -> put_in(t, ~w(reciprocalSuccession headTail tail point), [0, 0, 0]) end
        ] do
      cards = replace(s.first, mutation)
      assert AtRestStorybooking.cob(cards, "A") == nil
      assert AtRestStorybooking.cob(cards, "B") == nil
    end

    foreign = put_in(s.first, ~w(inaugural_coming_aboard holding), "foreign Holding")
    assert AtRestStorybooking.cob(foreign, "A").first_xt_lineage == nil

    stale =
      update_in(s.first["events"], fn events ->
        Enum.map(events, fn
          %{"operation" => "surface_open"} = event -> put_in(event, ~w(reading material), "other")
          event -> event
        end)
      end)

    assert AtRestStorybooking.cob(stale, "B") == nil
  end

  test "a previously signed receipt remains readable without retroactive FIRST XT issuance", s do
    historical =
      replace(s.first, fn t ->
        receipt = Map.delete(t["reciprocalSuccession"], "firstXt")
        Map.put(t, "reciprocalSuccession", AcquiredTail.bind(nil, t, receipt))
      end)

    assert AcquiredTail.intact?(historical)
    assert AtRestStorybooking.cob(historical, "A").first_xt_lineage == nil
    assert AtRestStorybooking.cob(historical, "B").first_xt_lineage == nil
    assert TheatreStanding.current_turn(historical)["index"] == 1
  end

  defp replace(cards, change),
    do: update_in(cards, ["traversaling_purchase", "turns", Access.at(-1)], change)

  defp event(cards, type, data \\ %{}) do
    {:ok, next} = CardMotor.command(cards, :ft, type, Map.put(data, "holding", "first-xt-test"))
    next
  end

  defp opening(cards, text, turn, bearing \\ nil) do
    draft =
      cards
      |> event("ordinary_text", %{
        "text" => text,
        "turn" => to_string(turn),
        "draft_source" => %{
          "path" => ["synthetic"],
          "descriptor" => %{"id" => "first-xt-file", "revision" => "file-revision"}
        }
      })
      |> event("ordinary_square", %{"index" => 3})

    proposal = FurnishingSurface.ordinary_proposal(draft, bearing)

    event(draft, "surface_open", %{
      "token" => FurnishingSurface.token(draft, proposal),
      "bearing" => bearing
    })
  end
end
