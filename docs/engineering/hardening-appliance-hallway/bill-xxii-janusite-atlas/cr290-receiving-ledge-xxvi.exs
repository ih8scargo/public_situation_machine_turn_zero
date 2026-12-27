defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR290ReceivingLedgeTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBendingableOne,
    AtRestNativeIII,
    AtRestWobblingSquare,
    CardMotor,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    Computatorium,
    InauguralComingAboard,
    ProjectioningManifold
  }

  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

  @door "ROOMING/01"
  @face [[-60, 60, 100], [60, 60, 100], [60, 0, 100], [-60, 0, 100]]
  @here [0, 10, 0]
  @ring [0, 10, 100]
  @out [0, 0, 1]
  @up [0, 1, 0]
  @grip [1, -0.5, 2]
  @epsilon 1.0e-9

  test "three synthetic Squares preserve local grip, finite aim and the hidden rise adverse" do
    apart = approach(@here, 0)
    raised = approach([0, 20, 0], -:math.atan(10 / 100))
    tipped = approach(@here, 5 * :math.pi() / 180)
    virtual_b = &ClaspedSections.vector(&1, "B")

    for transform <- [&Function.identity/1, virtual_b] do
      up = transform.(@up)
      face = Enum.map(@face, transform)

      for sample <- [apart, raised, tipped] do
        [u, v, n] = axes = Enum.map(sample.axes, transform)
        center = transform.(sample.center)
        grip = transform.(sample.grip)
        corners = Enum.map(sample.corners, transform)
        expected_local = [[-5, -5, 0], [5, -5, 0], [5, 5, 0], [-5, 5, 0]]
        assert %{normal: hand_normal} = ProjectioningManifold.finite_basis(corners)
        close(hand_normal, n)
        close(V.cross(u, v), n)
        close(CardThreshold.chart(grip, center, axes), @grip)

        for {corner, signed_local} <- Enum.zip(corners, expected_local) do
          close(CardThreshold.chart(corner, center, axes), signed_local)
          close(CardThreshold.resolve(signed_local, center, axes), corner)
          {foot, height} = groundward(corner, up)
          close(V.add(foot, V.scale(up, height)), corner)
        end

        assert %{parameter: t, uv: [s, r], point: landed} = cut(face, center, n)
        [origin, across, _, down] = face

        restored =
          origin
          |> V.add(V.scale(V.sub(across, origin), s))
          |> V.add(V.scale(V.sub(down, origin), r))

        close(restored, landed)
        close(V.sub(restored, V.scale(n, t)), center)
      end

      {first_foot, first_height} = groundward(transform.(apart.center), up)
      {raised_foot, raised_height} = groundward(transform.(raised.center), up)
      close(first_foot, raised_foot)
      assert_in_delta raised_height - first_height, 10, @epsilon
      fixed = transform.(@ring)
      close(cut(face, transform.(apart.center), transform.(List.last(apart.axes))).point, fixed)
      close(cut(face, transform.(raised.center), transform.(List.last(raised.axes))).point, fixed)

      sight = cut(face, transform.(tipped.center), transform.(List.last(tipped.axes)))
      assert_in_delta V.dot(V.sub(sight.point, fixed), up), 8.7488663526, @epsilon

      collapsed = Enum.map(apart.corners, fn p -> elem(groundward(transform.(p), up), 0) end)
      tilted = Enum.map(tipped.corners, fn p -> elem(groundward(transform.(p), up), 0) end)
      assert is_nil(ProjectioningManifold.finite_basis(collapsed))
      assert ProjectioningManifold.finite_basis(tilted)

      assert_in_delta V.norm(V.sub(Enum.at(tilted, 2), Enum.at(tilted, 1))),
                      0.8715574275,
                      @epsilon

      assert cut(face, transform.(@here), transform.([1, 0, 0])) == :parallel
      assert cut(face, transform.(@here), transform.([0, 0, -1])) == :backward
      assert cut(face, transform.([61, 10, 0]), transform.(@out)) == :finite_miss
    end
  end

  test "reach and signed slide move different operands, and locks mask only PRETEND response" do
    for {advance, draw, face_gap, ring_gap} <- [
          {0, 0, 100, 100},
          {10, 0, 90, 90},
          {0, 10, 100, 90},
          {10, 10, 90, 80}
        ] do
      hand = V.add(@here, V.scale(@out, advance))
      ghost_ring = V.sub(@ring, V.scale(@out, draw))
      assert V.dot(V.sub(@ring, hand), @out) == face_gap
      assert V.dot(V.sub(ghost_ring, hand), @out) == ring_gap
      close(V.add(ghost_ring, V.scale(@out, draw)), @ring)
    end

    for draw <- [0, 10, 0, -10, 0] do
      assert List.last(V.sub(@ring, V.scale(@out, draw))) == 100 - draw
    end

    raw = [3, 10, 7]

    for {axis, expected, difference} <- [
          {0, [0, 10, 7], [3, 0, 0]},
          {1, [3, 0, 7], [0, 10, 0]},
          {2, [3, 10, 0], [0, 0, 7]}
        ] do
      pretend = List.replace_at(raw, axis, 0)
      assert pretend == expected
      assert V.sub(raw, pretend) == difference
      assert V.add(pretend, difference) == raw
    end

    lateral_zero_gap = [3, 10, 100]
    assert V.dot(V.sub(@ring, lateral_zero_gap), @out) == 0
    assert V.norm(V.sub(@ring, lateral_zero_gap)) == 3

    guide = ProjectioningManifold.reliable()["guide"]
    axes = Computatorium.axes()
    assert guide["axis"] == axes.across
    assert_in_delta V.dot(axes.up, axes.out), :math.sqrt(0.5), @epsilon

    level_reach = [0, 0, 1]
    assert_in_delta V.dot(level_reach, axes.out), :math.sqrt(0.5), @epsilon
    close(V.sub(V.scale(axes.out, :math.sqrt(2)), axes.up), level_reach)
  end

  test "the native structural .010 tips agree in inclination but miss the finite stock Monitor" do
    native = AtRestBendingableOne.references("A").sections.tip.first
    [[l, low, z], [r, high, _]] = Computatorium.native_world()["stock"]["cb:monitor"]["bounds"]
    face_a = [[l, low, z], [r, low, z], [r, high, z], [l, high, z]]
    [dx, dy, dz] = native.delta
    close([dx, dy, dz], [0, -0.002071067811865475, 0.005])
    close([dx, 0, dz], [0, 0, 0.005])
    close([dx, dy, 0], [0, -0.002071067811865475, 0])
    assert_in_delta :math.atan2(dy, dz) * 180 / :math.pi(), -22.5, @epsilon

    for chart <- ~w(A B) do
      tip = AtRestBendingableOne.references(chart).sections.tip.first
      straight = tip.unrotated
      folded = tip.rotated
      facing = Enum.map(face_a, &CardRelationings.point(&1, chart))
      normal = ClaspedSections.vector([0, 0, -1], chart)
      span = V.sub(folded, straight)
      assert AtRestBendingableOne.references(chart).sections.tip.mounted == nil

      assert_in_delta V.norm(V.sub(straight, tip.from)) + V.norm(V.sub(folded, tip.from)),
                      0.020,
                      @epsilon

      assert_in_delta V.norm(span), 0.005411961, @epsilon
      close(span, ClaspedSections.vector(native.delta, chart))
      close(V.sub(straight, folded), V.scale(span, -1))
      close(CardRelationings.native_point(straight, chart), native.unrotated)

      for point <- [straight, folded] do
        assert %{parameter: t, inside: false, point: projected} =
                 ProjectioningManifold.finite_incidence(facing, point, normal)

        assert t > 0
        [x, y, _] = CardRelationings.native_point(projected, chart)
        assert x > r and y > high
        assert_in_delta x - r, 3.807071068, @epsilon
      end
    end
  end

  test "a saved held point and a separate preview can each be folded and returned at the same angle" do
    {:ok, cards, _, _} = InauguralComingAboard.seat(CardMotor.initial(), %{"holding" => "own"})
    {:ok, cards, _, _} = InauguralComingAboard.within(cards, 1)
    {:ok, cards, _, _} = InauguralComingAboard.elect_rooming(cards, %{"door" => @door})
    act = &AtRestNativeIII.operate("owner", cards, &1, Map.put(&3, "action", &2), @door)
    read = &AtRestNativeIII.read(cards, &1, "owner", @door)

    for {first, other} <- [{"A", "B"}, {"B", "A"}] do
      proposal = %{"door" => @door, "chart" => first, "address" => [0.125, -0.10]}
      initial = AtRestNativeIII.initial()
      assert {:ok, centered} = act.(initial, "bar-preview", %{proposal | "address" => [0, 0]})
      zero = read.(centered)
      assert {:ok, preview} = act.(initial, "bar-preview", proposal)
      draft = read.(preview)
      ticket = %{"ticket" => draft.bar.ticket}
      assert {:ok, bar} = act.(preview, "bar-lock", ticket)
      assert {:ok, cross} = act.(bar, "bar-cross", ticket)
      held = read.(cross)
      assert {:ok, back} = act.(cross, "bar-return", ticket)

      assert {:ok, moved} =
               act.(back, "bar-preview", %{
                 proposal
                 | "chart" => other,
                   "address" => [0.25, -0.125]
               })

      trial = read.(moved)
      assert trial.bar_cross.locality.fold == nil

      for sense <- [0, 1, 0, -1, 0] do
        original = AtRestWobblingSquare.read(held.bar, held.first_touch, sense).square
        changed = AtRestWobblingSquare.read(trial.bar, trial.first_touch, sense).square
        centered_fold = AtRestWobblingSquare.read(zero.bar, zero.first_touch, sense).square
        close(centered_fold.particular, centered_fold.center)
        assert original.diagonal_b == held.bar.wobbling.square.diagonal_b
        assert original.diagonal_a_reverse == Enum.reverse(original.diagonal_a)
        close(original.inverse, held.bar.wobbling.square.particular)
        close(changed.inverse, trial.bar.wobbling.square.particular)
        assert original.angle_degrees == changed.angle_degrees

        if sense != 0 do
          for {square, flat} <- [
                {original, held.bar.wobbling.square},
                {changed, trial.bar.wobbling.square}
              ] do
            [a, b, c, d] = square.after
            fixed = V.unit(V.cross(V.sub(b, a), V.sub(d, a)))
            moving = V.unit(V.cross(V.sub(c, b), V.sub(d, b)))
            assert V.norm(V.sub(fixed, moving)) > 0.001
            assert V.norm(V.sub(square.particular, flat.particular)) > 0
          end
        end
      end

      assert {:ok, ^moved} = act.(moved, "bar-find-cross", %{"ticket" => held.token})
      assert {:ok, ^moved} = act.(moved, "bar-reclasp", %{"ticket" => held.token})
      assert {:error, _} = act.(moved, "bar-preview", %{proposal | "address" => [10, 0]})
      assert trial.bar_cross.held == held.bar_cross.held
      assert trial.bar_cross.datum == held.bar_cross.datum
      assert trial.first_touch == held.first_touch
      assert trial.bar.wobbling.halves.extent == 1 and trial.bar.turn == 0
    end
  end

  defp approach(center, pitch) do
    axes = [
      [1, 0, 0],
      [0, :math.cos(pitch), -:math.sin(pitch)],
      [0, :math.sin(pitch), :math.cos(pitch)]
    ]

    corners =
      Enum.map(
        [[-5, -5, 0], [5, -5, 0], [5, 5, 0], [-5, 5, 0]],
        &CardThreshold.resolve(&1, center, axes)
      )

    %{
      center: center,
      axes: axes,
      corners: corners,
      grip: CardThreshold.resolve(@grip, center, axes)
    }
  end

  defp cut(face, p, v) do
    case ProjectioningManifold.finite_incidence(face, p, v) do
      nil -> :parallel
      %{parameter: t} when t <= 0 -> :backward
      %{inside: false} -> :finite_miss
      hit -> hit
    end
  end

  defp groundward(point, up) do
    height = V.dot(point, up)
    {V.sub(point, V.scale(up, height)), height}
  end

  defp close(first, other), do: assert(V.norm(V.sub(first, other)) < @epsilon)
end
