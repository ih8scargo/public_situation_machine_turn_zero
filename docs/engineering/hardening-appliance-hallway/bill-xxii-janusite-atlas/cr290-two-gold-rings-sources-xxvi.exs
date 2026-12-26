defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR290SourcesTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestCenterRegarding,
    AtRestNativeIII,
    CardMotor,
    CardRelationings,
    HelicalNext,
    InauguralComingAboard,
    ProjectioningManifold,
    SeventhReference
  }

  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

  @door "ROOMING/01"
  @epsilon 1.0e-9

  test "synthetic millimetres: ordered Squares, off-center ring inverse and finite approach" do
    face = [[-50, -50, 0], [50, -50, 0], [50, 50, 0], [-50, 50, 0]]
    fingertip = [12, -8, 120]
    angle = :math.pi() / 6

    axes = [
      [1, 0, 0],
      [0, :math.cos(angle), :math.sin(angle)],
      [0, -:math.sin(angle), :math.cos(angle)]
    ]

    offset = [1, -0.5, 2]
    ring = place(offset, fingertip, axes)
    close(ring, [13, -9.433012701892219, 121.48205080756888])
    close(Enum.map(axes, &V.dot(V.sub(ring, fingertip), &1)), offset)

    square =
      Enum.map(
        [[-10, -10, 0], [10, -10, 0], [10, 10, 0], [-10, 10, 0]],
        &place(&1, fingertip, axes)
      )

    assert %{normal: normal} = ProjectioningManifold.finite_basis(square)
    close(normal, List.last(axes))
    assert %{normal: face_normal} = ProjectioningManifold.finite_basis(face)
    close(face_normal, [0, 0, 1])
    assert %{inside: true, point: hit, uv: [u, v], parameter: gap} = cut(face, ring, [0, 0, -1])
    close(hit, [13, -9.433012701892219, 0])
    close([u, v], [0.63, 0.4056698729810778])
    close([100 * u - 50, 100 * v - 50, gap], ring)
    assert_in_delta gap, 121.48205080756888, @epsilon
    assert_in_delta 50 - hd(hit) - 20.02 / 2, 26.99, @epsilon

    assert cut(face, ring, [1, 0, 0]) == nil
    assert %{inside: true, parameter: behind} = cut(face, ring, [0, 0, 1])
    assert behind < 0
    assert %{inside: false} = cut(face, [51, -8, 120], [0, 0, -1])
    assert %{inside: true} = cut(face, [45, -8, 120], [0, 0, -1])
    assert 50 - 45 - 20.02 / 2 < 0
    blocker = Enum.map(face, &V.add(&1, [0, 0, 20]))
    assert %{inside: true, parameter: blocked} = cut(blocker, ring, [0, 0, -1])
    assert 0 < blocked and blocked < gap
    assert_in_delta gap - blocked, 20, @epsilon

    first_eye = [0, 0, 500]
    moved_eye = [100, 0, 500]
    assert %{inside: true, point: first_image} = cut(face, first_eye, V.sub(ring, first_eye))
    assert %{inside: true, point: moved_image} = cut(face, moved_eye, V.sub(ring, moved_eye))
    assert V.norm(V.sub(moved_image, first_image)) > 30
    close(Enum.map(axes, &V.dot(V.sub(ring, fingertip), &1)), offset)
  end

  test "synthetic size decision distinguishes physical equality from equal apparent size" do
    worn = 20.02
    assert_in_delta 4 * worn, 80.08, @epsilon
    assert_in_delta 3.2 * worn, 64.064, @epsilon
    assert classify(20.08 - worn) == :within
    assert classify(20.00 - worn) == :within
    assert classify(20.20 - worn) == :inconclusive
    assert classify(20.48 - worn) == :outside
    near = angle(worn, 380)
    far = angle(worn, 500)
    assert near > far
    assert_in_delta near, 3.0178849959, @epsilon
    assert_in_delta far, 2.2938165902, @epsilon
    assert_in_delta angle(worn * 500 / 380, 500), near, @epsilon
    refute_in_delta angle(worn, 470), near, @epsilon
  end

  test "the native held Cross recovers after a failed preview in both chart orders" do
    {:ok, cards, _, _} = InauguralComingAboard.seat(CardMotor.initial(), %{"holding" => "own"})
    {:ok, cards, _, _} = InauguralComingAboard.within(cards, 1)
    {:ok, cards, _, _} = InauguralComingAboard.elect_rooming(cards, %{"door" => @door})
    act = &AtRestNativeIII.operate("owner", cards, &1, Map.put(&3, "action", &2), @door)
    read = &AtRestNativeIII.read(cards, &1, "owner", @door)
    start = AtRestNativeIII.initial()
    assert %{bar: nil, bar_cross: nil, first_touch: touch} = read.(start)

    for {first, other} <- [{"A", "B"}, {"B", "A"}] do
      proposal = %{"door" => @door, "chart" => first, "address" => [0, 0]}
      assert {:ok, center} = act.(start, "bar-preview", proposal)
      %{bar: zero, bar_cross: nil} = read.(center)
      close(zero.origin, zero.point)
      assert {:ok, draft} = act.(center, "bar-preview", %{proposal | "address" => [0.125, -0.1]})
      bar = read.(draft).bar
      ticket = %{"ticket" => bar.ticket}
      assert {:ok, bar_lock} = act.(draft, "bar-lock", ticket)
      assert {:ok, crossed} = act.(bar_lock, "bar-cross", ticket)
      held = read.(crossed)
      assert held.bar_cross.held.chart == first
      assert held.bar_cross.datum == bar.datum.reference
      assert held.bar_cross.occasion == touch["occasion"]
      assert_in_delta held.bar_cross.extent, 0.0425, @epsilon
      close(bar.wobbling.netting.pocketing.cut.uv, [0.625, 0.4])
      close(bar.wobbling.netting.pocketing.cut.point, bar.point)
      five = bar.wobbling.five
      close(V.sub(five.displaced_five, five.offset), five.structural_five)
      assert bar.wobbling.netting.mounted == nil
      assert {:ok, back} = act.(crossed, "bar-return", ticket)
      other_trial = %{proposal | "chart" => other, "address" => [0.25, -0.125]}
      assert {:ok, moved} = act.(back, "bar-preview", other_trial)
      trial = read.(moved)
      assert trial.bar_cross.held == held.bar_cross.held
      assert trial.bar_cross.chart == other
      assert trial.bar_cross.address == [0.125, -0.1] and trial.bar.address == [0.25, -0.125]

      assert_in_delta V.norm(V.sub(trial.bar.point, trial.bar_cross.point)),
                      0.037831864876,
                      @epsilon

      assert {:error, _} = act.(moved, "bar-preview", %{other_trial | "address" => [10, 0]})
      moving_ticket = %{"ticket" => trial.bar.ticket}
      assert {:ok, canceled} = act.(moved, "bar-return", moving_ticket)
      recover = %{"cross_token" => held.token, "chart" => other, "address" => [0, 0]}
      assert {:error, _} = act.(canceled, "bar-preview", %{recover | "cross_token" => "stale"})
      assert {:ok, returned} = act.(canceled, "bar-preview", recover)
      found = read.(returned)
      assert found.bar.phase == :preview and found.bar.ticket != trial.bar.ticket
      assert found.bar_cross == trial.bar_cross and found.token == held.token
      assert found.bar.datum.reference == bar.datum.reference
      close(CardRelationings.native_point(found.bar.point, other), bar.native_point)
      assert found.bar.turn == 0 and found.bar.wobbling.halves.extent == 1
      assert {:ok, released} = act.(returned, "unlock", %{"cross_token" => held.token})
      assert %{bar_cross: nil, token: nil, first_touch: ^touch} = read.(released)
    end
  end

  test "the coil and caging recover signed addresses while the common mount stays open" do
    reference = HelicalNext.reference()
    a = HelicalNext.regarding(reference, "A")
    b = HelicalNext.regarding(reference, "B")
    assert reference.courses.spatial.count == 145
    assert Enum.map(a.stations, & &1.index) == Enum.to_list(0..16)
    assert Enum.map(Enum.take(a.stations, 9), & &1.sample) == [96, 84, 72, 60, 48, 36, 24, 12, 96]
    assert_in_delta a.radius, 1.5, @epsilon

    for {witness, step, winding} <- [
          {a, [0, 0.125, 0], [0, 1, 0]},
          {b, [0, 0, -0.125], [0, 0, -1]}
        ] do
      close(witness.station_step.up, step)

      close(
        V.sub(
          Enum.at(witness.stations, 16).point.regarded,
          Enum.at(witness.stations, 8).point.regarded
        ),
        winding
      )
    end

    for {signed, native} <- Enum.zip(Enum.reverse(b.stations), Enum.reverse(a.stations)) do
      assert signed.index == native.index
      close(signed.point.inverse, native.point.regarded)
    end

    caging = AtRestCenterRegarding.caging_return(reference, "A")
    assert caging.u13.prepared_next.index == 2 and caging.u13.prepared_next.dense_sample == 72
    assert_in_delta caging.n18.centerline_seam_residual, 0, @epsilon
    assert caging.u13.mounted == nil and caging.n18.actual_finite_opening == nil
    assert reference.gauge_station_binding == nil and reference.mounted_wheel == nil
    assert SeventhReference.registered_zero(CardMotor.initial())["A"].zero.qualified
  end

  defp place([u, v, w], origin, [x, y, z]),
    do: origin |> V.add(V.scale(x, u)) |> V.add(V.scale(y, v)) |> V.add(V.scale(z, w))

  defp classify(delta) do
    uncertainty = 0.06 + 0.08
    tolerance = 0.25
    low = delta - uncertainty
    high = delta + uncertainty

    cond do
      low >= -tolerance and high <= tolerance -> :within
      low > tolerance or high < -tolerance -> :outside
      true -> :inconclusive
    end
  end

  defp cut(face, origin, ray), do: ProjectioningManifold.finite_incidence(face, origin, ray)
  defp angle(diameter, distance), do: 360 * :math.atan(diameter / (2 * distance)) / :math.pi()
  defp close(left, right), do: assert(V.norm(V.sub(left, right)) < @epsilon)
end
