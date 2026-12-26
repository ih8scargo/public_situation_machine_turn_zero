defmodule PublicSituationMachineTurnZero.Architecture.CardThresholdTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    CardThreshold,
    InauguralComingAboard,
    ResponsiveApproach
  }

  test "each surveyed Door registers its own finite PRETEND pair with an exact source inverse" do
    sources = CardThreshold.source()["pockets"]
    pose = ResponsiveApproach.initial()

    for {door, index} <- Enum.with_index(ResponsiveApproach.source()["doors"]) do
      id = door["id"]
      gallery = CardThreshold.gallery_rotation(id)
      [first, second] = gallery.pockets
      [a, _, c, _] = door["points"]
      assert gallery.pretend.opening.center == Enum.zip_with(a, c, &((&1 + &2) / 2))

      assert gallery.pretend.opening.source ==
               "responsive-registration.json#/doors/#{index}/points"

      assert List.last(gallery.pretend.opening.axes) == door["bearing"]
      assert gallery.pivot == gallery.rotated_seat
      assert gallery.mounted == nil

      [u, v, advance] = gallery.pretend.offset
      assert_in_delta u, 0, 1.0e-12
      assert_in_delta v, 0, 1.0e-12
      assert_in_delta advance, 1.7280350850198265, 1.0e-12
      assert gallery.pretend.reverse_offset == Enum.map(gallery.pretend.offset, &(-&1))

      for {pair, inherited, depth} <- Enum.zip([[first, second], sources, [3.1, 1.371964915]]) do
        registered = pair.pretend
        assert registered.address == "#{id}/PRETEND/Pocketing/#{inherited["ordinal"]}"
        assert registered.antecedent == inherited["key"]
        assert registered.inside_opening
        assert registered.inverse_residual < 1.0e-12
        assert_in_delta registered.projection_extent, depth, 1.0e-9
        assert_in_delta registered.opening_margins.lateral, 0.27, 1.0e-12
        assert_in_delta registered.opening_margins.top, 0.32, 1.0e-12
        assert_in_delta registered.opening_margins.bottom, 1.53, 1.0e-12
        assert {:error, _} = InauguralComingAboard.prospect(id, registered.address, [0, 0], pose)
      end

      if index > 0, do: assert(InauguralComingAboard.pockets(id) == [])
    end

    assert CardThreshold.gallery_rotation("ROOMING/09") == nil
  end

  test "a named originating ROOMING precedes election, particularization and READYING-MENTING" do
    initial = CardMotor.initial()
    [one, two] = CardThreshold.source()["pockets"]

    assert CardMotor.command(initial, :ft, "elect_pocket", %{"id" => one["key"]}) ==
             {:error, CardThreshold.questions()["rooming"]}

    assert {:error, _} =
             CardMotor.command(initial, :tf, "originate_rooming", %{"name" => "other"})

    assert {:error, _} = CardMotor.command(initial, :ft, "originate_rooming", %{"name" => "..."})
    assert {:error, _} = CardMotor.command(initial, :ft, "ready_threshold", %{})

    {:ok, held} = CardMotor.command(initial, :ft, "fashion", %{"text" => "Held TERM"})
    {:ok, room} = CardMotor.command(held, :ft, "originate_rooming", %{"name" => "From my bench"})
    {:ok, elected} = CardMotor.command(room, :ft, "elect_pocket", %{"id" => one["key"]})
    assert elected["pocket_reference"] == nil
    assert {:error, _} = CardMotor.command(elected, :ft, "ready_threshold", %{})
    assert {:error, _} = CardMotor.command(elected, :ft, "particularize", %{"u" => 0.5, "v" => 0})

    {:ok, particular} =
      CardMotor.command(elected, :ft, "particularize", %{"u" => "0.18", "v" => "-0.1"})

    a = CardMotor.view(particular, "A")
    b = CardMotor.view(particular, "B")
    r = a.threshold_c.reference
    refute r["point"] == a.regarding.references["originatingHere"]
    refute r["point"] == r["pocketCenter"]
    assert r["reciprocal"] == b.threshold_c.reference["localView"]
    assert r["sourceAddress"] == [0.18, -0.1]
    [u, v, 0] = r["nativeOrdinates"]
    assert_in_delta u, 0.054, 1.0e-12
    assert_in_delta v, -0.02, 1.0e-12

    assert Enum.zip_with(r["point"], r["reciprocalReturn"], &(abs(&1 - &2) < 1.0e-12)) ==
             [true, true, true]

    assert Enum.zip_with(r["point"], r["recoveredPoint"], &(abs(&1 - &2) < 1.0e-12)) ==
             [true, true, true]

    {:ok, regarded} = CardMotor.command(particular, :tf, "regard_pocket", %{})
    assert CardMotor.view(regarded, "B").regarding.center == r["reciprocal"]
    {:ok, restored} = CardMotor.command(regarded, :tf, "return_reference", %{})
    assert CardMotor.view(restored, "B").regarding == b.regarding

    {:ok, ready} = CardMotor.command(restored, :ft, "ready_threshold", %{})
    assert CardMotor.view(ready, "A").threshold_c.ready
    assert hd(ready["events"])["reading"]["needle"]["installedFlip"] == nil
    assert hd(ready["events"])["reading"]["pan"]["margin"] == -0.15
    assert hd(ready["events"])["consequential"] == false

    for operation <- ~w(re-step flip_needle engage receipt acquisition) do
      assert {:error, _} = CardMotor.command(ready, :ft, operation, %{})
    end

    {:ok, later} = CardMotor.command(ready, :ft, "elect_pocket", %{"id" => two["key"]})
    refute CardMotor.view(later, "A").threshold_c.ready
    assert later["rooming"] == room["rooming"]
    assert later["piece"] == held["piece"]
    assert Enum.any?(later["events"], &(&1["reading"]["sourceAddress"] == [0.18, -0.1]))
  end

  test "Interpolationing and the Bellows hold the Slate, Seat and other face" do
    {:ok, card} = CardMotor.command(CardMotor.initial(), :ft, "card", %{"ordinal" => 2})
    native = CardMotor.view(card, "A")
    geometry = Map.new(CardMotor.geometry(native))
    {:ok, opened} = CardMotor.command(card, :ft, "preview_aperture", %{})
    {:ok, step} = CardMotor.command(opened, :ft, "interpolate", %{"index" => 2})
    compared = CardMotor.view(step, "A")
    next = Map.new(CardMotor.geometry(compared))

    assert compared.regarding == native.regarding
    assert CardMotor.view(step, "B").threshold_c.interpolation == nil

    assert Map.take(next, ~w(c-slate c-pane-far c-pane-near piece-seat c-two c-four)) ==
             Map.take(geometry, ~w(c-slate c-pane-far c-pane-near piece-seat c-two c-four))

    assert next["c-open-slate"] != nil
    assert next["c-interpolation"] != nil
    assert hd(compared.threshold_c.interpolation["chordEdges"]) < 3
    assert {:error, _} = CardMotor.command(step, :ft, "interpolate", %{"index" => 5})
    {:ok, returned} = CardMotor.command(step, :ft, "return", %{})
    assert CardMotor.geometry(CardMotor.view(returned, "A")) == CardMotor.geometry(native)
  end

  test "the signed Tongue midpoint and half-extent readbacks refuse substitutions" do
    {:ok, card} = CardMotor.command(CardMotor.initial(), :ft, "card", %{"ordinal" => 3})
    {:ok, sampled} = CardMotor.command(card, :ft, "tongue_sample", %{"index" => 1})
    half = CardMotor.view(sampled, "A").threshold_c.tongue
    assert_in_delta Enum.at(half["axle"], 1), 0.99, 1.0e-12
    assert hd(sampled["events"])["reading"] == half
    assert {:error, _} = CardMotor.command(sampled, :ft, "seam_half", %{"delta" => 2})
    {:ok, opened} = CardMotor.command(sampled, :ft, "seam_half", %{"delta" => 1})
    assert hd(opened["events"])["reading"]["toward"] == 0.5
    assert Map.new(CardMotor.geometry(CardMotor.view(opened, "A")))["c-half-course"] != nil
    assert CardMotor.view(opened, "B").threshold_c.seam_half == 0
    assert CardThreshold.source()["seam"]["tenthCorner"] == nil
  end

  test "both HALF directions retain the selected seam, sampled remainder and exact Return" do
    {:ok, card} = CardMotor.command(CardMotor.initial(), :ft, "card", %{"ordinal" => 3})
    seam = CardThreshold.source()["seam"]

    for chart <- ~w(A B) do
      {terminal, positions} =
        Enum.reduce(1..5, {card, []}, fn index, {prior, positions} ->
          before = CardMotor.view(prior, chart).threshold_c.seam

          {:ok, advanced, _, read} =
            CardThreshold.change(prior, chart, "seam_half", %{"delta" => 1})

          current = CardMotor.view(advanced, chart).threshold_c.seam
          assert read["before"] == before and read["return"] == before
          assert read["after"] == current
          assert read["out_reading"].return == [before.point]
          assert read["out_reading"].effect == :none
          assert current.index == index and current.consumed == index * seam["half"]
          assert current.remaining == seam["totalSampleLength"] - current.consumed
          {advanced, [before | positions]}
        end)

      current = CardMotor.view(terminal, chart).threshold_c.seam
      assert current.terminal and is_nil(current.tenth_corner)
      assert_in_delta current.remaining, 0.31416740417640465, 1.0e-12
      assert {:error, _} = CardThreshold.change(terminal, chart, "seam_half", %{"delta" => 1})
      assert CardMotor.view(terminal, chart).threshold_c.seam == current

      restored =
        Enum.reduce(positions, terminal, fn position, prior ->
          {:ok, restored, _, read} =
            CardThreshold.change(prior, chart, "seam_half", %{"delta" => -1})

          assert CardMotor.view(restored, chart).threshold_c.seam == position
          assert read["out_reading"].after == [position.point]
          restored
        end)

      assert CardMotor.view(restored, chart).threshold_c.seam ==
               CardMotor.view(card, chart).threshold_c.seam
    end

    a = CardThreshold.quarter_comparison("A")
    b = CardThreshold.quarter_comparison("B")
    assert Enum.map(a.toward, &CardRelationings.point(&1, "B")) == b.toward
    assert b.reciprocal == Enum.reverse(b.toward) and b.return == b.toward
    assert_in_delta a.analytic_developed, 3.2151666176302363, 1.0e-12
    assert_in_delta a.sum_local_excess, 0.32049965261407887, 1.0e-12
    assert_in_delta a.historical_half.remaining, 0.31416740417640465, 1.0e-12
  end
end
