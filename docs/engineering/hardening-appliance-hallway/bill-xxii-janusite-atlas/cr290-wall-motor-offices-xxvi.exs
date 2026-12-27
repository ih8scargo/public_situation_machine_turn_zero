defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR290WallMotorOfficesTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestGoldRing,
    AtRestNativeIII,
    AtRestScene,
    CageCensus,
    CardMotor,
    CardRelationings,
    EncompassingCards,
    HelicalNext,
    InauguralComingAboard,
    InscriptionResolution
  }

  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon

  @door "ROOMING/01"
  @tolerance 1.0e-9

  test "the changed TWO, FIVE and NINTH Card offices retain the exact held Cross and their first refusals" do
    {:ok, cards, _, _} =
      InauguralComingAboard.seat(CardMotor.initial(), %{"holding" => "offices-fixture"})

    {:ok, cards, _, _} = InauguralComingAboard.within(cards, 1)
    {:ok, cards, _, _} = InauguralComingAboard.elect_rooming(cards, %{"door" => @door})

    act =
      &AtRestNativeIII.operate("synthetic-reader", cards, &1, Map.put(&3, "action", &2), @door)

    read = &AtRestNativeIII.read(cards, &1, "synthetic-reader", @door)
    address = %{"door" => @door, "chart" => "B", "address" => [0.125, -0.10]}
    assert {:ok, preview} = act.(AtRestNativeIII.initial(), "bar-preview", address)
    ticket = %{"ticket" => read.(preview).bar.ticket}
    assert {:ok, locked} = act.(preview, "bar-lock", ticket)
    assert {:ok, crossed} = act.(locked, "bar-cross", ticket)
    held = read.(crossed)

    things = Map.new(AtRestScene.read().things, &{&1.id, &1})

    stock = %{
      census: CageCensus.summary(),
      invariant_basis: %{
        letter: InscriptionResolution.curved_cage("inscription-letter-13"),
        helical: HelicalNext.reference()
      }
    }

    context = %{
      revision: "exact",
      geometry_revision: 1,
      owner_scope: "synthetic-reader",
      scope: "own-cross",
      turn: 0,
      draft_digest: "same"
    }

    assert {:ok, released} = act.(crossed, "unlock", %{"cross_token" => held.token})
    assert read.(released).cross_released

    for ordinal <- [2, 5, 9], chart <- ~w(A B) do
      card = CardMotor.face(ordinal, chart)

      parameters =
        Map.new(context, fn {key, value} -> {to_string(key), value} end)
        |> Map.merge(%{
          "ordinal" => ordinal,
          "chart" => chart,
          "mode" => "thing",
          "elected" => true,
          "source" => card["id"],
          "winding" => 8
        })

      assert {:ok, reading} = EncompassingCards.read(parameters, context, things)
      original = AtRestGoldRing.card_purchase(held, chart)

      connected =
        EncompassingCards.localities(
          Map.put(reading, :held_door, original),
          parameters,
          held,
          stock
        )

      ordinary = connected.door_bilateral
      assert ordinary.first_missing == :same_occurrence_ordered_transfer_to_ten
      assert ordinary.mounting == nil and ordinary.filed_zero_receiving == nil
      assert ordinary.held == original.point and ordinary.four == original.face.four
      assert [within, across] = ordinary.sides

      assert Enum.map(ordinary.targets, & &1.id) ==
               ~w(center lower-left lower-right upper-right upper-left)

      assert length(within.arms) == 5 and length(across.arms) == 5
      assert Enum.all?(within.arms, &(&1.forward.status == :outside_face))

      assert Enum.all?(
               across.arms,
               &(&1.forward.status == :at_origin and &1.reciprocal.status == :at_target)
             )

      assert_in_delta ordinary.prepared_wrap.extent, 1.492946541, @tolerance

      limit = ordinary.door_limit
      assert limit.scope == :prepared_door_one and limit.authorized_wall_maximum == nil
      assert_in_delta limit.maximum, 0.170, @tolerance
      assert_in_delta limit.appointed, 0.0425, @tolerance
      assert_in_delta limit.available, 0.1275, @tolerance
      assert_in_delta limit.appointed_share, 0.25, @tolerance
      signed_edge = CardRelationings.native_point(limit.boundary, chart)

      assert_in_delta MaterialRibbon.norm(
                        MaterialRibbon.sub(signed_edge, [4.065950280, 1.55, -1.934049720])
                      ),
                      0,
                      @tolerance

      if ordinal == 5 do
        assert connected.prepared_stations.maximum == 26
      end

      if ordinal == 9 do
        assert connected.winding_addressing.signed.station.sample == 96
        assert connected.winding_addressing.signed.adjacent.prior.toward == 7

        assert connected.cage_addressing.first_missing ==
                 :same_occurrence_letter_face_seam_stitch_and_carrier
      end

      assert %{state: :released} = AtRestGoldRing.card_purchase(read.(released), chart)
      closed = EncompassingCards.localities(reading, parameters, read.(released), stock)
      assert closed.door_bilateral.first_missing == :held_door_cross
    end
  end
end
