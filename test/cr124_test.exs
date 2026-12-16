defmodule PublicSituationMachineTurnZero.CR124Test do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestOnOn,
    AtRestScore,
    AtRestScene,
    AtRestRestep,
    CardMotor,
    CardRelationings,
    CommonPittoning,
    DirectedHarbor,
    FurnishingSurface,
    HeldPurchase,
    ReceivedHailing,
    SameMaterialSource,
    InauguralComingAboard,
    ResponsiveApproach
  }

  defp signed_room(index \\ 0) do
    door = InauguralComingAboard.prepared()
    pocket = Enum.fetch!(InauguralComingAboard.pockets(door), index)

    {:ok, lock} =
      InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

    source = %{
      "path" => ["garden"],
      "descriptor" => %{"id" => "synthetic", "revision" => "fixture"}
    }

    for {event, args} <- [
          {"inaugural_seat", %{}},
          {"inaugural_within", %{"direction" => 1}},
          {"inaugural_rooming", %{"door" => door}},
          {"inaugural_confirm", %{"lock" => lock}},
          {"ordinary_aboard", %{}},
          {"ordinary_text",
           %{
             "draft_source" => source,
             "text" => "Synthetic authored signed Road for native Sounding",
             "turn" => "0"
           }}
        ],
        reduce: CardMotor.initial() do
      cards ->
        {:ok, next} = CardMotor.command(cards, :ft, event, Map.put(args, "holding", "personal"))
        next
    end
  end

  defp operate(state, operation, args) do
    AtRestOnOn.operate(
      state,
      :current,
      Map.merge(args, %{"operation" => operation, "token" => state.token})
    )
  end

  defp move(election, station, side) do
    bar = election.instrument.bar

    operate(election, "move", %{
      "source" => bar.source,
      "point" => bar.center,
      "station" => station,
      "side" => side
    })
  end

  @choice %{
    "pulse" => 300,
    "pattern" => "X.x.",
    "frames" => "1 2 4 2 1 7 6 0\n3 3 3 0 0 1 1 0\n2 1 2 1 1 3 2 -1"
  }

  test "an exact repeat preserves the distinct predecessor and still checks current authority" do
    cards = signed_room()
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    {:ok, initial} = AtRestOnOn.begin(cards, sources, "personal", :current)
    {:ok, plus, _} = move(initial, 3, "A")
    {:ok, minus, _} = move(initial, -3, "A")
    {:ok, reciprocal, _} = operate(plus, "reciprocal", %{"side" => "B"})
    tone = AtRestOnOn.tone_reference(cards)

    values = %{
      "turn" => plus.subject.turn,
      "draft" => plus.subject.revision,
      "profile_guard" => tone.guard,
      "hz" => 360,
      "level" => 4
    }

    {:ok, cards} = CardMotor.command(cards, :ft, "sounding_profile", values)
    read = fn c, state -> AtRestScore.read(c, "personal", state) end
    source = read.(cards, plus)

    data = %{
      :bar_session => plus,
      "guard" => source.guard,
      "holding" => "personal",
      "choice" => @choice
    }

    save = fn c, d -> CardMotor.command(c, :ft, "sounding_profile", d) end
    assert {:ok, saved} = save.(cards, data)
    assert Map.delete(saved, "barScore") == cards
    assert read.(saved, reciprocal).choice == @choice
    refute read.(saved, minus).choice
    retimed = %{@choice | "pulse" => 420}

    replacement = %{
      data
      | :bar_session => minus,
        "guard" => read.(saved, minus).guard,
        "choice" => retimed
    }

    assert {:ok, other} = save.(saved, replacement)
    assert read.(other, minus).choice == retimed
    refute read.(other, minus).earlier
    assert read.(other, plus).earlier == @choice
    assert read.(other, reciprocal).earlier == @choice

    duplicate = %{replacement | "guard" => read.(other, minus).guard}
    assert {:ok, repeated} = save.(other, duplicate)
    assert read.(repeated, plus).earlier == @choice
    assert repeated == other
    assert {:error, _} = save.(other, replacement)

    # A different signed key remains a new choice even with identical music.
    back = Map.merge(duplicate, %{:bar_session => plus, "guard" => read.(other, plus).guard})
    assert {:ok, changed} = save.(other, back)
    assert read.(changed, minus).earlier == retimed
    refute read.(changed, plus).earlier
    assert read.(changed, plus).choice == retimed
    assert {:error, _} = save.(changed, duplicate)
  end

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2, add: 2]

  defp acquired do
    cmd = fn c, op, d ->
      {:ok, n} = CardMotor.command(c, :ft, op, Map.put(d, "holding", "personal"))
      n
    end

    c = cmd.(signed_room(1), "ordinary_square", %{"index" => 3})

    c =
      cmd.(c, "ordinary_regarding", %{
        "occasion" => FurnishingSurface.ordinary_occasion(c),
        "action" => "point",
        "along" => 0,
        "pivot" => 9
      })

    cmd.(c, "surface_open", %{
      "token" => FurnishingSurface.token(c, FurnishingSurface.ordinary_proposal(c))
    })
  end

  test "signed Regarding holds both ends and the phase, whereas Pointing changes the election" do
    room =
      ResponsiveApproach.command(ResponsiveApproach.initial(), "arrive", %{"id" => "ROOMING/01"})

    point = fn n -> ResponsiveApproach.command(room, "roundabout", %{"delta" => n}) end
    c = put_in(acquired(), ["native", "A"], point.(0))
    %{binding: %{token: token}, turn: t} = SameMaterialSource.read(c)
    a = HeldPurchase.read(c, "A", token)
    b = HeldPurchase.read(c, "B", token)
    assert_in_delta a.pointer.margin, -0.5, 1.0e-8
    assert_in_delta a.comparison.bar_distance, 2.175, 1.0e-9
    assert a.comparison.wrong_order > 1
    assert a.comparison.inverse < 1.0e-9 and b.comparison.inverse < 1.0e-9
    assert is_nil(a.pivot) and is_nil(a.comparison.table_axis)

    for h <- [a, b] do
      [o, p] = h.comparison.trial_endpoints
      assert_in_delta norm(sub(o, p)), 0.5, 1.0e-9
    end

    for {x, y} <-
          Enum.zip(
            [a.pointer.origin, a.pointer.tip | a.comparison.trial_endpoints],
            [b.pointer.origin, b.pointer.tip | b.comparison.trial_endpoints]
          ) do
      assert norm(sub(CardRelationings.point(x, "B"), y)) < 1.0e-9
    end

    {:ok, view} = CardMotor.command(c, :ft, "regard", %{"delta" => 24})
    assert HeldPurchase.read(view, "A", token) == a
    {:ok, back} = CardMotor.command(view, :ft, "regard", %{"delta" => -24})
    assert HeldPurchase.read(back, "B", token) == b
    assert SameMaterialSource.read(back).turn == t
    refute HeldPurchase.read(c, "A", "wrong")
    refute HeldPurchase.read(c, "other", token)

    for {yaw, expected} <- [{-24, 1.864329653}, {24, 1.373417347}] do
      moved = put_in(c, ["native", "A"], point.(yaw))
      refute HeldPurchase.read(moved, "A", token)
      %{binding: fresh} = SameMaterialSource.read(moved)
      next = HeldPurchase.read(moved, "A", fresh.token)
      assert_in_delta norm(sub(a.pointer.origin, next.pointer.origin)), expected, 1.0e-8
      assert next.pointer.margin < -0.48
    end

    restep = AtRestRestep.read(c, "personal", nil)
    assert HeldPurchase.current(c, "A", restep).state == "acquired"

    for field <- [
          :tail,
          :marks,
          :stringing_custody,
          :material,
          :turn,
          :address,
          :pocket,
          :seventh_phase,
          :plane,
          :draft_revision
        ] do
      wrong = put_in(restep, [:acquired, field], "wrong")
      assert HeldPurchase.current(c, "A", wrong).state == "unavailable"
    end

    staged = %{prepared: %{preceding: 0}, acquired: nil}
    assert HeldPurchase.current(c, "A", staged).state == "prospective"
    assert HeldPurchase.current(c, "B", staged).state == "unavailable"
  end

  test "the transverse cut clips both finite rectangles and rejects displaced or unsupported stock" do
    screen = [[-3, -2, 0], [3, -2, 0], [3, 2, 0], [-3, 2, 0]]
    seventh = [[-2, 0, -2], [2, 0, -2], [2, 0, 2], [-2, 0, 2]]
    line = [[0, -2, 0], [0, 2, 0]]
    a = CommonPittoning.read(screen, seventh, line)
    assert a.ends == [[-2, 0, 0], [2, 0, 0]]
    assert a.purchase.hit == [0, 0, 0] and a.purchase.area == 0
    assert a.purchase.local == [[0, 0, 2], [0, 0, -2]]
    refute a.supported_pivot
    chart = fn points -> Enum.map(points, &CardRelationings.point(&1, "B")) end
    b = CommonPittoning.read(chart.(screen), chart.(seventh), chart.(line))
    assert_in_delta CommonPittoning.compare(a, b).degrees, 0.0, 1.0e-9
    flipped = CommonPittoning.read(chart.(screen), chart.(Enum.reverse(seventh)), chart.(line))
    assert norm(sub(b.center, flipped.center)) < 1.0e-9
    refute CommonPittoning.compare(a, flipped)
    refute CommonPittoning.compare(a, nil)
    assert CommonPittoning.read(seventh, screen).length == 4
    refute CommonPittoning.read(screen, screen)
    refute CommonPittoning.read(screen, Enum.map(seventh, &add(&1, [0, 0, 0.01])))
    refute CommonPittoning.read(screen, List.replace_at(seventh, 2, hd(seventh)))

    for wrong <- [
          [[0, 1, 0], [0, 2, 0]],
          [[0, -2.01, 0], [0, 2, 0]],
          [[1, 0, 0], [-1, 0, 0]],
          [[0, -1, 1], [0, 1, -1]]
        ] do
      refute CommonPittoning.read(screen, seventh, wrong).purchase
    end
  end

  test "registration refuses a substituted VII at equal center, foreign grant, phase or receipt" do
    a = %{seventh: [[0, 1, 0], [1, 0, 0], [0, -1, 0], [-1, 0, 0]], phase: 1, source: "A"}
    b = %{source: "B"}
    grant = %{"section" => ReceivedHailing.binding(a), "binding" => "current"}

    r = %{
      issuing: a,
      receiving: b,
      purchase: nil,
      particular: "current",
      id: DirectedHarbor.seal({grant, a, b, nil})
    }

    for wrong <- [
          %{a | seventh: Enum.reverse(a.seventh)},
          %{a | phase: 0},
          %{a | source: "foreign"}
        ] do
      refute ReceivedHailing.read(%{r | issuing: wrong}, grant)
    end

    refute ReceivedHailing.read(%{}, grant)
    refute ReceivedHailing.read(r, nil)
    refute ReceivedHailing.read(%{r | id: "stale"}, grant)
    refute ReceivedHailing.read(r, Map.put(grant, "binding", "other"))
    refute ReceivedHailing.read(%{r | receiving: a}, grant)
  end
end
