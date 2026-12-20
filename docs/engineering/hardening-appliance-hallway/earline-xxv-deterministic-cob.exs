defmodule EarlineCOB do
  use ExUnit.Case

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    Computatorium,
    FurnishingSurface,
    HeadTailRegistration,
    OperativeStringing,
    ResponsiveApproach,
    TransverseRegarding,
    TheatreStanding,
    AtRestRestep
  }

  alias PublicSituationMachineTurnZero.Workshop.{CoBuilding, RoomFromHere}
  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  defp cmd(c, op, data) do
    assert {:ok, n} = CardMotor.command(c, :ft, op, Map.put(data, "holding", "test"))
    n
  end

  test "two signed directions, stale standing and actual reappointment" do
    s = RoomFromHere.new()
    assert {:error, :select_permitted_pivot} = RoomFromHere.change(s, s.revision, :steer)
    {:ok, p} = RoomFromHere.change(s, s.revision, {:pivot, "seat"})
    {:ok, y} = RoomFromHere.change(p, p.revision, :steer)
    assert y.seat_angle == 5
    assert {:error, :stale} = RoomFromHere.change(y, p.revision, :steer)
    assert {:error, _} = RoomFromHere.change(y, y.revision, {:pivot, "table"})
    {:ok, x} = RoomFromHere.change(y, y.revision, {:gear, "XT"})
    {:ok, z} = RoomFromHere.change(x, x.revision, :steer)
    assert z.seat_angle == 0 and z.table_angle == 0
    assert List.last(z.events).acquired_delta == 0
  end

  test "finite stock versus model points and transverse SEAM" do
    f = FurnishingSurface.geometry(0)
    stock = Computatorium.native_world()["stock"]
    [[x, _, z], [xx, y, zz]] = stock["cb:square-axle"]["bounds"]
    b = CoBuilding.seat_bearing()
    gap = b.inner_radius * :math.cos(:math.pi() / b.sides) - norm([xx - x, 0, zz - z]) / 2
    assert_in_delta gap, 0.0132257143, 1.0e-9
    assert_in_delta Enum.at(hd(stock["cb:seat"]["bounds"]), 1) - y, 0.1, 1.0e-9
    [l, _, _, _, r] = f.body
    [lo, hi] = stock["cb:table"]["bounds"]

    distance = fn p ->
      Enum.zip([p, lo, hi]) |> Enum.map(fn {v, a, b} -> max(0, max(a - v, v - b)) end) |> norm()
    end

    for [kx, _, _] = k <- [l, r] do
      [[a, h, v], [u, _, _]] = f.bar
      assert a <= kx and kx <= u

      IO.inspect({k, distance.(k), norm(sub(k, [kx, h, v]))},
        label: "knee, Table box and Bar segment distances"
      )
    end

    assert f.axis == [1, 0, 0]
    assert f.bar != f.native_bar

    for p <- [-1, 0, 1] do
      m = FurnishingSurface.geometry(p)
      assert m.body == f.body and m.ground == f.ground and m.bar == f.bar
    end
  end

  test "signed Bar sweep, locks, inverse and single token" do
    c =
      CardMotor.initial()
      |> cmd("ordinary_aboard", %{})
      |> cmd("ordinary_text", %{"text" => "ROOM", "turn" => "0"})
      |> cmd("ordinary_square", %{"index" => 3})

    p = FurnishingSurface.ordinary_proposal(c)
    road = FurnishingSurface.road_registration(p)
    op = OperativeStringing.read(p, road, HeadTailRegistration.read(p, road, nil), nil)
    assert op["stringing"]["extent"] == 1.5
    assert is_nil(op["chaining"]["physicalSecuring"])
    IO.inspect(Map.take(road, ~w(interval developed)), label: "Chaining")
    ref = FurnishingSurface.geometry(0)
    state = ResponsiveApproach.initial()
    limit = TransverseRegarding.limit()

    set = fn s, i ->
      ResponsiveApproach.command(s, "bar-regarding", %{"station" => to_string(i)})
    end

    assert set.(state, limit + 1) == state

    residuals =
      for i <- -limit..limit, lock <- ~w(from toward) do
        s = set.(state, i) |> ResponsiveApproach.command("curvature-lock", %{"reference" => lock})
        assert set.(s, i) == s
        assert set.(s, 0).bar_scan == 0
        q = TransverseRegarding.move_section(ref, s, ref.upper ++ ref.lower)
        assert_in_delta q.fold, 45 * i / limit, 1.0e-10

        [a, b] =
          for chart <- ~w(A B) do
            w = TransverseRegarding.locked_curve(ref, s, p, chart)
            assert w.revision == p["draftDigest"]
            assert Enum.reverse(w.approaching) == w.returning
            assert_in_delta w.road.unscrolled + w.road.re_rolled, w.road.source_length, 1.0e-9
            w
          end

        for {x, y} <- Enum.zip(a.approaching, b.approaching),
            do: assert(norm(sub(x, CardRelationings.native_point(y, "B"))) < 1.0e-9)

        if lock == "from",
          do: IO.inspect({i, q.grip, q.fold, a.road.source_length, a.road.unscrolled})

        Enum.zip_with(q.inverse, ref.upper ++ ref.lower, fn x, y -> norm(sub(x, y)) end)
        |> Enum.max()
      end

    IO.inspect(Enum.max(residuals), label: "maximum inverse residual")
    assert Enum.max(residuals) < 1.0e-9
    assert is_nil(TheatreStanding.current_turn(c))
    token = FurnishingSurface.token(c, p)
    data = %{"token" => token, "holding" => "test"}
    assert {:error, _} = CardMotor.command(c, :tf, "surface_open", data)
    assert {:error, _} = CardMotor.command(c, :ft, "surface_open", %{data | "token" => "old"})
    {us, first} = :timer.tc(fn -> cmd(c, "surface_open", data) end)
    assert AtRestRestep.read(first, "test", nil).acquired.turn == 1
    assert {:error, _} = CardMotor.command(first, :ft, "surface_open", data)
    IO.inspect(us, label: "one synthetic confirmation microseconds")
  end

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
        next
    end
  end

  test "a selected SEAM position is not itself authorization for finite Bar contact" do
    cards = signed_room()
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    {:ok, s} = AtRestOnOn.begin(cards, sources, "personal", 1)
    bar = s.instrument.bar

    move = fn state, i, side, point, token ->
      AtRestOnOn.operate(state, 1, %{
        "operation" => "move",
        "station" => i,
        "source" => bar.source,
        "side" => side,
        "point" => point,
        "token" => token
      })
    end

    ref = Computatorium.reference()

    for side <- ~w(A B), i <- [-5, -4, 4, 5] do
      state =
        ResponsiveApproach.command(s.approach, "bar-regarding", %{"station" => to_string(i)})

      grip = TransverseRegarding.move_section(ref, state, ref.upper).grip
      assert {:error, _} = move.(s, i, side, grip, s.token)
      assert {:ok, n, _} = move.(s, i, side, bar.center, s.token)
      assert n.contact == bar.center and n.subject == s.subject
      assert {:error, _} = move.(n, 0, side, bar.center, s.token)
      assert {:error, _} = move.(n, i, side, bar.center, n.token)
      assert {:error, _} = move.(n, 0, if(side == "A", do: "B", else: "A"), bar.center, n.token)
      assert {:ok, restored, _} = move.(n, 0, side, bar.center, n.token)
      assert restored.approach.bar_scan == 0 and restored.subject == s.subject
    end
  end
end
