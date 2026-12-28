defmodule PublicSituationMachineTurnZero.Architecture.AtRestRoomingSurveyTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestNativeIII,
    AtRestRoomingSurvey,
    CardRelationings,
    CardThreshold,
    InauguralComingAboard,
    ResponsiveApproach
  }

  test "all surveyed Doors preserve their signed bearings while only the native room has receivers" do
    for {%{"id" => door}, ordinal} <- Enum.with_index(ResponsiveApproach.source()["doors"], 1) do
      regard = door |> CardThreshold.gallery_rotation() |> AtRestRoomingSurvey.read()
      assert regard.door == door
      assert_in_delta regard.survey.door_distance, 4.60, 1.0e-10
      [first, second] = CardThreshold.source()["pockets"]
      assert_in_delta regard.pair.face_clearance, second["distance"] - first["distance"], 1.0e-12
      assert regard.repinning.originating_pin == nil
      assert regard.pair.support == nil

      for chart <- ["A", "B"] do
        signed = regard.charts[chart]
        assert signed.inverse_residual < 1.0e-12
        assert regard.repinning.prepared[chart].residual == 0
        assert regard.repinning.prepared[chart].owning_occurrence == nil

        assert Enum.zip_with(hd(signed.forward), List.last(signed.inverse), &abs(&1 - &2))
               |> Enum.max() < 1.0e-12

        returned = CardRelationings.native_point(hd(signed.first_threshold_center), chart)
        assert Enum.zip_with(returned, regard.survey.first, &abs(&1 - &2)) |> Enum.max() < 1.0e-12
      end

      if ordinal == 1 do
        assert length(regard.native_receivers) == 2
        assert regard.opening.receiver == hd(regard.native_receivers)
        assert regard.pair.qualification == :filed_prepared_pair
      else
        assert regard.pair.qualification == :transported_comparison
        assert regard.opening == nil
        assert regard.native_receivers == []
      end

      assert regard.pair.further_receiver == nil
    end
  end

  test "POOF previews the elected room's own first receiver without fabricating confirmation" do
    one = InauguralComingAboard.prepared()
    two = "ROOMING/02"
    first = AtRestRoomingSurvey.opening(one).receiver
    cards = %{"inaugural_coming_aboard" => %{"phase" => "within"}}
    {:ok, selected, _, _} = InauguralComingAboard.elect_rooming(cards, %{"door" => one})
    assert InauguralComingAboard.phase(selected) == "within"
    assert AtRestNativeIII.locative_receipts(selected).first == nil
    initial = AtRestNativeIII.initial()

    request = %{
      "action" => "poof-opening",
      "door" => one,
      "receiver" => first,
      "address" => [0, 0]
    }

    assert {:ok, prepared} = AtRestNativeIII.operate(nil, selected, initial, request, one)
    assert prepared.prospect["pocket"] == first
    assert prepared.lock == nil

    for {parameters, selected_door} <- [
          {request, two},
          {%{request | "door" => two}, two},
          {%{request | "receiver" => "rooming:pretend/01/pocketing/02"}, one},
          {%{request | "address" => [2, 0]}, one}
        ] do
      assert {:error, _} =
               AtRestNativeIII.operate(nil, selected, initial, parameters, selected_door)
    end

    assert {:error, _} = AtRestNativeIII.operate(nil, cards, initial, request, one)
  end
end
