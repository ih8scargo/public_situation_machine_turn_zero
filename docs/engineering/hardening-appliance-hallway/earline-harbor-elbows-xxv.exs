defmodule EarlineHarbor do
  use ExUnit.Case

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    HarborMouthing,
    ResponsiveApproach,
    SituatedCamera,
    TheatreStanding,
    AtRestBoundedFurnishing
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [sub: 2, norm: 1]

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestOnOn,
    AtRestScene,
    InauguralComingAboard
  }

  # Published CR117 signed ROOM fixture.
  defp signed_room do
    door = InauguralComingAboard.prepared()
    [pocket | _] = InauguralComingAboard.pockets(door)

    {:ok, lock} =
      InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

    for {event, args} <- [
          {"inaugural_seat", %{}},
          {"inaugural_within", %{"direction" => 1}},
          {"inaugural_rooming", %{"door" => door}},
          {"inaugural_confirm", %{"lock" => lock}},
          {"ordinary_aboard", %{}},
          {"ordinary_text",
           %{"text" => "Synthetic authored signed Road for native Sounding", "turn" => "0"}}
        ],
        reduce: CardMotor.initial() do
      cards ->
        {:ok, next} = CardMotor.command(cards, :ft, event, Map.put(args, "holding", "personal"))
        seat = PublicSituationMachineTurnZero.Architecture.SeatEqualization.read(next)
        assert norm(sub(seat["sacral"], [3, 1.10, -3.175])) < 1.0e-10
        assert is_nil(TheatreStanding.current_turn(next))
        IO.inspect({event, seat["taken"], next["reservation"], next["sequence"]})
        next
    end
  end

  test "the mark is present before appointment across all Card facings" do
    {source, wheel, inlet} = HarborMouthing.inlet_mark()
    assert wheel == [3, 1.5, -2.48]
    assert inlet == [3.42, 1.55, -2.18]
    c = CardMotor.initial()
    assert c["reservation"]["terminal"] == "YT far Wall"

    for i <- 0..9, side <- ["A", "B"] do
      state = %{c | "ordinal" => i}
      view = CardMotor.view(state, side)
      assert view.card["returnTo"] == view.counterpart["id"]
      r = HarborMouthing.read(state, side)
      assert r["source"] == source and r["inlet"] == CardRelationings.point(inlet, side)
      assert Enum.all?(~w(appointment occasion regardedNeedle tailPinning), &is_nil(r[&1]))
    end

    assert {:error, _} =
             HarborMouthing.appoint(c, %{
               "holding" => "personal",
               "material" => "foreign",
               "cabinet_entry" => "none"
             })

    IO.inspect({HarborMouthing.inlet_direction(), HarborMouthing.read(c, "B")})
  end

  test "separate finite endpoint trials and first movement without receipt" do
    cards = signed_room()
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    alias PublicSituationMachineTurnZero.Architecture.AtRestHarbor
    a = AtRestHarbor.issuing_reference(sources, "A")
    b = AtRestHarbor.issuing_reference(sources, "B")

    for ref <- [a, b] do
      assert ref.fitted_contact == nil
      assert Enum.all?(Map.values(ref.finite_passage), &is_nil/1)
      IO.inspect({ref.chart, ref.prepared_route, ref.prepared_through.wall.point})
    end

    assert b.prepared_route == Enum.map(a.prepared_route, &CardRelationings.point(&1, "B"))
    {:ok, s} = AtRestOnOn.begin(cards, sources, "personal", 1)
    assert s.contact == nil and s.side == nil
    assert is_nil(TheatreStanding.current_turn(cards))
    assert is_nil(HarborMouthing.candidate(cards))
    bar = s.instrument.bar
    [l, r] = bar.endpoints

    for {pt, opposite, i} <- [{l, r, -1}, {r, l, 1}] do
      move = fn state, point, station, token ->
        AtRestOnOn.operate(state, 1, %{
          "operation" => "move",
          "station" => station,
          "source" => bar.source,
          "point" => point,
          "side" => "A",
          "token" => token
        })
      end

      assert {:ok, n, _} = move.(s, pt, i, s.token)
      assert n.subject == s.subject and n.contact == pt
      assert {:error, _} = move.(n, opposite, 0, n.token)
      assert {:error, _} = move.(n, pt, 0, s.token)
      assert {:ok, z, _} = move.(n, pt, 0, n.token)
      assert z.approach.bar_scan == 0 and z.subject == s.subject
    end

    IO.inspect({bar.endpoints, AtRestBoundedFurnishing.toy_practice().registration.slate.point})
    t = SituatedCamera.tamping_reference(cards, sources, "personal")
    assert {:ok, "tamp"} = SituatedCamera.tamping_step(t, "square", "away")
    assert {:ok, "square"} = SituatedCamera.tamping_step(t, "tamp", "toward")
    assert {:error, _} = SituatedCamera.tamping_step(t, "square", "toward")
    assert {:error, _} = SituatedCamera.tamping_step(t, "tamp", "away")
    assert {:error, _} = SituatedCamera.tamping_step(%{t | out_is_away: false}, "square", "away")

    for side <- ["A", "B"] do
      x = SituatedCamera.tamping_comparison(t, "square", side)
      y = SituatedCamera.tamping_comparison(t, "tamp", side)
      assert_in_delta norm(sub(y.center, x.center)), 1, 1.0e-10
      assert is_nil(y.joint) and x.held_here == y.held_here
      IO.inspect({side, x.center, y.center})
    end
  end

  test "Slate needs both purchases and the current revision" do
    alias PublicSituationMachineTurnZero.Architecture.AtRestBoundedFurnishing, as: Toy
    s = Toy.toy_practice()
    take = fn p, action -> Toy.toy_purchase(p, p.revision, action, nil) end
    assert {:error, _} = take.(s, "slate")
    assert {:ok, n} = take.(s, "near")
    assert {:error, _} = take.(n, "slate")
    assert {:ok, c} = take.(n, "crossing")
    assert {:error, _} = Toy.toy_purchase(c, s.revision, "slate", nil)
    assert {:ok, h} = take.(c, "slate")
    assert h.hold and h.registration.slate == s.registration.slate
    assert h.purchase == nil
  end
end
