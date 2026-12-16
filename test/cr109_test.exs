defmodule PublicSituationMachineTurnZero.CR109Test do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    DirectedSleeve,
    ProjectioningManifold,
    ReceivedHailing
  }

  @basis [[1, 0, 0], [0, 1, 0], [0, 0, 1]]
  @origin [0, 0, 0]

  test "a finite transverse cut is clipped by both Screens and has no area" do
    a = ProjectioningManifold.square(@origin, @basis, 4)
    b = ProjectioningManifold.square(@origin, [[0, 0, 1], [0, 1, 0], [-1, 0, 0]], 2)
    assert %{kind: "line", boundary: [p, q], area: cut_area} = ReceivedHailing.common(a, b)
    assert cut_area == 0
    assert Enum.sort([p, q]) == [[0, -1, 0], [0, 1, 0]]
    assert ReceivedHailing.common(b, a).boundary == [q, p]
    assert %{kind: "coplanar", area: area} = ReceivedHailing.common(a, a)
    assert_in_delta area, 16, 1.0e-9
    refute ReceivedHailing.common(a, ProjectioningManifold.square([0, 0, 1], @basis, 4))
  end

  test "measure the nearest gap along the selected depth only for four finite hits on one side" do
    screen = ProjectioningManifold.square(@origin, @basis, 4)["corners"]
    trace = fn z -> DirectedSleeve.trace([0, 0, z], [0, 0, z + 8], screen, "A") end
    gap = fn zs -> ReceivedHailing.depth_gap(Enum.map(zs, trace), [2, 10]) end
    assert gap.([2, 1, 2, 3]) == %{side: "before", distance: 1, depth: 1}
    assert gap.([-10, -12, -11, -13]) == %{side: "after", distance: 2, depth: 12}
    for z <- [0, -8, -4, -10], do: refute(gap.([1, 1, 1, z]))

    for miss <- [
          DirectedSleeve.trace([0, 0, 1], [1, 0, 1], screen, "A"),
          DirectedSleeve.trace([5, 0, 1], [5, 0, 9], screen, "A")
        ] do
      refute ReceivedHailing.depth_gap([miss, trace.(1), trace.(1), trace.(1)], [2, 10])
    end

    refute gap.([1, 1, 1])
  end

  test "a metadata offer alone and an unacquired File cannot supply A's section" do
    assert {:ok, nil} = ReceivedHailing.offer(false, nil, nil, nil, nil)
    assert :unavailable = ReceivedHailing.offer(true, %{kind: "saved"}, nil, nil, nil)
  end
end
