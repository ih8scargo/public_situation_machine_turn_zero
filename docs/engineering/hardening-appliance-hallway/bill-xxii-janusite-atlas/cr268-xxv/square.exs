ExUnit.start()

defmodule CR268Square do
  use ExUnit.Case

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestFivePocketing,
    CardRelationings,
    ProjectioningManifold,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, sub: 2, scale: 2, norm: 1, dot: 2, cross: 2]

  @tolerance 1.0e-9

  test "the reliable HERE comparison is finite in B first and returns through both charts" do
    reliable = ProjectioningManifold.reliable()["here"]
    corners = reliable["corners"]
    center = Enum.zip_with(corners, &(Enum.sum(&1) / 4))
    seat = TraversalingPurchase.medium()["seat"]
    assert is_list(seat)

    for chart <- ["B", "A"] do
      signed = &CardRelationings.point(&1, chart)
      native = &CardRelationings.native_point(&1, chart)
      vertices = Enum.map(corners, signed)
      [a, b, _, d] = vertices
      edge = sub(b, a)
      transverse = sub(d, a)
      normal = cross(edge, transverse)
      normal = scale(normal, 1 / norm(normal))
      target = signed.(center)
      relative_offset = sub(target, signed.(seat))
      assert norm(sub(add(signed.(seat), relative_offset), target)) < @tolerance
      assert norm(sub(native.(target), center)) < @tolerance
      assert Enum.zip_with(vertices, corners, &norm(sub(native.(&1), &2)))
             |> Enum.all?(&(&1 < @tolerance))

      origin = sub(target, normal)
      assert %{inside: true, parameter: parameter, point: hit} =
               ProjectioningManifold.incidence(vertices, origin, normal)
      assert_in_delta parameter, 1, @tolerance
      assert norm(sub(hit, target)) < @tolerance
      assert %{inside: false} =
               ProjectioningManifold.incidence(vertices, add(origin, edge), normal)
      assert %{parameter: behind} =
               ProjectioningManifold.incidence(vertices, origin, scale(normal, -1))
      assert behind < 0
      refute dot(cross(transverse, edge), normal) > 0
      assert AtRestFivePocketing.read(chart).four_office_binding == nil
      IO.inspect({chart, relative_offset, normal, vertices}, label: "reliable HERE model comparison")
    end
  end
end
