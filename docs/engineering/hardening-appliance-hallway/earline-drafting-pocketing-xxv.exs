defmodule EarlineDrafting do
  use ExUnit.Case

  alias PublicSituationMachineTurnZero.Workshop.{
    ComingAboardAppliance,
    StringRibbon,
    StringRibbonGeometry
  }

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    InauguralComingAboard,
    ResponsiveApproach,
    TheatreStanding,
    RoomingFashion
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [sub: 2, norm: 1]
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
        next
    end
  end

  test "eight historical Door drafts retain separate sources and no pin" do
    alias ComingAboardAppliance, as: A
    initial = A.new(:historical)
    doors = A.doors()
    assert Enum.map(doors, & &1.id) == Enum.to_list(0..7)
    assert length(Enum.uniq_by(doors, & &1.edge)) == 8

    saved =
      Enum.reduce(doors, initial, fn door, s ->
        viewed = A.operate(s, "door", %{"door" => to_string(door.id)})
        assert viewed.material == s.material
        staged = A.operate(viewed, "stage", %{"draft" => %{"text" => "Door #{door.id}"}})
        entry = staged.material[door.id]
        assert entry.door == door.id and entry.from == s.here and entry.ship == s.ship
        refute entry.acquired? or entry.pinned?
        assert A.operate(staged, "stage", %{"draft" => %{"text" => "overwrite"}}) == staged
        assert A.operate(staged, "approach", %{}).approach == entry
        staged
      end)

    assert map_size(saved.material) == 8
    assert length(Enum.uniq_by(Map.values(saved.material), & &1.pocket)) == 8
    assert A.new(:historical).material == %{}
  end

  test "one Bobbining marker is separate from occupied stock" do
    objects = StringRibbonGeometry.objects(StringRibbon.new())
    [b] = Enum.filter(objects, &(&1.id == "bobbin"))
    assert Enum.all?(b.points, fn [_, y, _] = p -> y == 0 and abs(norm(p) - 0.38) < 1.0e-10 end)
    assert b.material == nil and length(b.points) == 65
    IO.inspect(Map.take(b, [:name, :office, :status]))
  end

  test "ROOMING locative receipt binds chart addresses and scope without acquiring TURN" do
    s = signed_room()
    assert {:ok, x} = RoomingFashion.frame(s, "personal", "scope-A")
    assert {:ok, y} = RoomingFashion.frame(s, "personal", "scope-B")
    refute x["identity"] == y["identity"]
    assert {:error, _} = RoomingFashion.frame(s, "work", "scope-A")
    assert x["one"]["source"] != x["two"]["source"]

    for n <- ["one", "two"] do
      a = x[n]["pointA"]
      b = x[n]["pointB"]
      assert norm(sub(CardRelationings.native_point(b, "B"), a)) < 1.0e-9
      assert x[n]["address"] == [0, 0]
    end

    assert_in_delta norm(x["offsetA"]), 1.728035085, 1.0e-9
    assert x["antecedent"]["turn"] == 0
    IO.inspect(Map.take(x, ~w(one two offsetA offsetB room)))
  end

  test "one active purchase can be regarded from across but stays one contact" do
    alias PublicSituationMachineTurnZero.Architecture.{AtRestOnOn, AtRestScene, SeatEqualization}
    cards = signed_room()
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    {:ok, s} = AtRestOnOn.begin(cards, sources, "personal", 1)
    bar = s.instrument.bar
    [left, right] = bar.endpoints

    for {from, other, station} <- [{left, right, 1}, {right, left, -1}] do
      move = %{
        "operation" => "move",
        "token" => s.token,
        "station" => station,
        "source" => bar.source,
        "point" => from,
        "side" => "A"
      }

      assert {:error, _} = AtRestOnOn.operate(s, 1, %{move | "point" => [0, 0, 0]})
      assert {:error, _} = AtRestOnOn.operate(s, 1, %{move | "source" => "foreign"})
      assert {:error, _} = AtRestOnOn.operate(s, 2, move)
      assert {:ok, n, _} = AtRestOnOn.operate(s, 1, move)

      assert {:error, _} =
               AtRestOnOn.operate(n, 1, %{
                 move
                 | "point" => other,
                   "token" => n.token,
                   "station" => 0
               })

      assert {:ok, b, _} =
               AtRestOnOn.operate(n, 1, %{
                 "operation" => "reciprocal",
                 "side" => "B",
                 "token" => n.token
               })

      assert b.contact == from and b.subject == s.subject and b.side == "A" and
               b.regarding_side == "B"

      assert {:ok, z, _} =
               AtRestOnOn.operate(b, 1, %{"operation" => "return", "token" => b.token})

      assert is_nil(z.side) and is_nil(z.contact) and z.approach == s.prior
      assert {:error, _} = AtRestOnOn.operate(z, 1, move)

      IO.inspect(%{
        source: bar.source,
        station: station,
        held: from,
        second_contact: nil,
        subject_preserved: z.subject == s.subject
      })
    end

    assert SeatEqualization.read(cards)["sacral"] == CardRelationings.source()["pivot"]
    assert is_nil(TheatreStanding.current_turn(cards))
  end
end
