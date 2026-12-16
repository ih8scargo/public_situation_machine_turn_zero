unless Code.ensure_loaded?(PublicSituationMachineTurnZero.Architecture.SeatRegistration),
  do: Code.require_file("registration.exs", __DIR__)

defmodule Bill134.RegistrationTest do
  use ExUnit.Case, async: false

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestScene,
    CardRelationings,
    CardThreshold,
    ConjointZero,
    HelicalNext,
    NinthPerch,
    TraversalingPurchase,
    SeatRegistration,
    CivicInstrument,
    EmbodiedRegarding,
    CardMotor,
    WorkshopNeedleCollar,
    NeedleMixingRegarding
  }

  alias PublicSituationMachineTurnZero.Workshop.{RoomToyBox, RoomRibbon}

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, sub: 2, norm: 1, scale: 2]

  defp load(path), do: File.read!(path) |> Jason.decode!()
  defp same(a, b), do: assert(norm(sub(a, b)) < 1.0e-10)

  setup_all do
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    medium = TraversalingPurchase.medium()
    {:ok, a} = SeatRegistration.read(sources, "A")
    {:ok, b} = SeatRegistration.read(sources, "B")
    {:ok, s: sources, a: a, b: b, m: medium}
  end

  test "pan upper extent, three-quarter pivot, underside and independent workshop", %{
    a: a,
    b: b,
    s: s,
    m: m
  } do
    op = load("docs/architecture/inspectioning/one-working-machine/operating-witness.json")
    stock = op["route"]["stock"]
    [[lo, base, rear], [hi, top, front]] = stock["cb:seat"]["bounds"]
    same(a.from, [(lo + hi) / 2, top, front + (rear - front) * 3 / 4])
    same(a.xt, [hi, top, rear])
    same(a.yt, [lo, top, rear])
    same(a.under, [hi, base, rear])
    assert a.under in s["seat-underside"].registration.corners
    assert a.axle == stock["cb:square-axle"]["bounds"]
    toy = RoomToyBox.model(RoomToyBox.new())
    assert toy.one == a.seat and toy.zero == a.world_zero and a.foot == op["datum"]["axleFoot"]
    assert a.foot != a.world_zero
    assert a.from != op["datum"]["sacral"]
    same(a.seat_local, [(hi - lo) / 2, (front - rear) / 4, 0])
    assert norm(a.offset) > 0
    assert a.source == b.source
    assert String.contains?(a.office, "Regarding only")
    law = CardRelationings.source()
    assert Enum.find(law["cards"], &(&1["thing"] == "sacral"))["from"] == m["sacral"]

    for pose <- ~w(rest seated groundward-foundations clasping un-clasping common-onward) do
      corners = law["frozen"][pose]["paths"]["seat"] |> Enum.concat()
      assert a.xt in corners and a.yt in corners and a.under in corners
    end
  end

  test "body moves around the pin while Seat, Groundward and signed reservation persist", %{
    s: s,
    a: a,
    m: m
  } do
    for chart <- ~w(A B), degrees <- [-90, 0, 45, 90] do
      {:ok, r} = SeatRegistration.read(s, chart, degrees)
      same(CardRelationings.native_point(r.xt, chart), a.xt)
      same(CardRelationings.native_point(add(r.from, r.offset), chart), a.xt)
      axis = m["gimbalizing"]["axis"]
      [u, v, w] = r.body_local
      same(RoomRibbon.rotate([u, w, -v], axis, degrees * :math.pi() / 180), a.offset)

      for {k, p} <- [{:left, a.left}, {:right, a.right}] do
        moved = add(a.from, RoomRibbon.rotate(sub(p, a.from), axis, degrees * :math.pi() / 180))
        same(CardRelationings.native_point(r[k], chart), moved)
      end

      parts = EmbodiedRegarding.read(degrees, "monitorPlane", nil, chart)["hipSections"]
      assert length(parts) == 3
      assert hd(parts)["vertices"] |> Enum.at(1) == r.left
      same(Enum.at(List.last(parts)["vertices"], 2), r.right)
    end
  end

  test "the Seat reading persists through taking, leaving, and RE-SEATING without a TURN", %{
    a: a,
    s: s
  } do
    alias PublicSituationMachineTurnZero.Architecture.{
      SeatEqualization,
      ResponsiveApproach,
      TheatreStanding
    }

    cards = CardMotor.initial()
    seated = SeatEqualization.command(cards, "take_seat")
    released = SeatEqualization.command(seated, "leave_seat")
    assert SeatEqualization.read(seated)["taken"]
    refute SeatEqualization.read(released)["taken"]

    for state <- [cards, seated, released] do
      reading = SeatEqualization.read(state)
      assert reading["sacral"] == a.from and reading["seat"] == a.seat
      refute reading["physicalTransmission"]
      refute reading["airCourse"]["occupiedDisplacement"]
      refute TheatreStanding.current_turn(state)
    end

    data = %{"id" => "lower-door"}
    initial = ResponsiveApproach.initial()
    assert ResponsiveApproach.command(initial, "advance", data) == initial
    next = Enum.reduce(~w(elect lock advance), initial, &ResponsiveApproach.command(&2, &1, data))
    assert next.phase == "re-seated"
    assert next.lock.id == data["id"]
    assert ResponsiveApproach.command(next, "return", %{}) == initial
    assert {:ok, ^a} = SeatRegistration.read(s, "A")
  end

  test "refuse signed and source losses", %{s: s, a: a, b: b} do
    for invalid <- [
          %{a | left: a.right, right: a.left},
          %{a | xt: a.yt},
          %{a | offset: scale(a.offset, -1)},
          %{a | offset: [0, 0, 0]},
          %{a | from: add(a.from, [0, 0, 0.175])},
          %{a | from: a.xt},
          %{a | from: add(a.from, [0.001, 0, 0])},
          %{a | source: "stale"},
          %{a | loaded: true},
          %{a | mounted_ray: a.xt},
          %{b | chart: "A"}
        ] do
      assert {:error, :registration} = SeatRegistration.verify(invalid, s, "A", 0)
    end

    assert {:error, :registration} = SeatRegistration.verify(a, s, "B", 0)
    assert {:error, :registration} = SeatRegistration.verify(a, s, "A", 90)
    wrong = Map.put(s, "left-xt-hip", s["right-yt-hip"])
    assert {:error, :registration} = SeatRegistration.read(wrong, "A")
    moved = put_in(s, ["seat-axle", :registration, :bounds], [])
    assert {:error, :registration} = SeatRegistration.read(moved, "A")
  end

  test "preserve physical refusal and both ZERO offices", %{a: a, b: b, m: m, s: s} do
    cards = CardMotor.initial()

    support =
      WorkshopNeedleCollar.read(cards, "A", NeedleMixingRegarding.read(cards, "A")).active_fitment.conjoint_investigation.support

    assert support.inside_cushion_face
    refute support.inside_projected_support
    assert support.support_minimum < 0 and support.parameter > 1
    assert is_nil(support.actual_contact) and is_nil(support.pressure_law)
    civic = CivicInstrument.source()
    historic = load("docs/architecture/inspectioning/machine-atlas/third/human/body-witness.json")
    assert civic["registration"]["hips"] == m["hips"]
    refute historic["landmarks"]["Lhip"] == a.left
    refute historic["landmarks"]["Rhip"] == a.right
    assert civic["cup"]["point"] == a.from

    zeros =
      for r <- [a, b] do
        z = ConjointZero.regard(m, HelicalNext.reference(), NinthPerch.read(), %{}, nil, r.chart)
        assert z.lower.bodily.left_hip == r.left and z.lower.bodily.right_hip == r.right
        assert z.lower.through_sacral == [z.lower.native_mouth, r.from, r.foot]
        assert z.upper.pretend.degrees == 45 and is_nil(z.upper.mounted_ray_origin)
        assert z.lower.native_mouth != r.xt
        assert hd(z.upper.pretend.reference) == z.lower.native_mouth

        %{
          chart: r.chart,
          lower: z.lower.native_mouth,
          upper: z.upper.native_eye,
          pretend: z.upper.pretend
        }
      end

    assert hd(zeros).lower == hd(hd(CardThreshold.source()["paths"]["c-voice"]))

    poses =
      for angle <- [-90, 0, 45, 90], chart <- ~w(A B) do
        {:ok, r} = SeatRegistration.read(s, chart, angle)
        returned = CardRelationings.native_point(add(r.from, r.offset), chart)

        %{
          chart: chart,
          degrees: angle,
          body_local: r.body_local,
          left: r.left,
          right: r.right,
          error: norm(sub(a.xt, returned))
        }
      end

    if path = System.get_env("BILL134_OUTPUT") do
      File.write!(
        path,
        Jason.encode!(
          %{
            a: a,
            b: b,
            poses: poses,
            zeros: zeros,
            hip_span: norm(sub(a.left, a.right)),
            offset_length: norm(a.offset),
            xt_gap: norm(sub(a.xt, a.left)),
            yt_gap: norm(sub(a.yt, a.right)),
            card_datum: civic["card"]["datum"],
            cup: civic["cup"],
            patches: historic["contactPatches"],
            neutral: Map.take(historic["landmarks"], ~w(Lhip Rhip)),
            support: support
          },
          pretty: true
        ) <> "\n"
      )
    end
  end
end
