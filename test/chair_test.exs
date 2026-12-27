defmodule PublicSituationMachineTurnZero.ChairTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    ResponsiveApproach,
    AtRestScene,
    AtRestWall,
    ProjectioningManifold,
    CardRelationings,
    EmbodiedRegarding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [sub: 2, norm: 1, add: 2, scale: 2]

  test "Groundward preserves ZERO, the post and the offset sacral foot in both charts" do
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    course = AtRestWall.seated(sources).ground_course

    for chart <- ~w(A B) do
      r = course[chart]
      assert r.receiver == "grounded-HERE"
      assert r.hit.inside
      assert_in_delta r.hit.parameter, 1, 1.0e-9
      assert_in_delta r.nominal, 1, 1.0e-9
      assert_in_delta r.offset, 0.175, 1.0e-9
      assert norm(sub(r.post, r.center)) < 1.0e-9
      assert norm(sub(r.hit.point, r.foot)) < 1.0e-9
      assert is_nil(r.mounted)

      for key <- ~w(zero center seat sacral foot)a do
        native = CardRelationings.native_point(r[key], chart)
        assert norm(sub(native, course["A"][key])) < 1.0e-9
      end
    end
  end

  test "registered FOUR, Crossing and swing keep distinct ordered frames through both charts" do
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})

    wall =
      AtRestWall.read(
        sources,
        %{charts: %{"A" => %{pivot: 0, monitor: "monitorPlane"}}},
        ResponsiveApproach.initial()
      )

    assert wall.extent == 4
    assert wall.fixed.eye.hit.inside
    refute wall.fixed.light.hit.inside
    assert wall.table_poses.current == wall.table_poses.flat
    assert wall.table_poses.raised.degrees == 90
    assert wall.table_poses.raised.axis == wall.table_poses.flat.axis
    assert wall.table_poses.raised.point == wall.table_poses.flat.point

    for {a, b} <- Enum.zip(wall.table_poses.flat.path, wall.table_poses.raised.path) do
      pivot = wall.table_poses.flat.point
      assert_in_delta norm(sub(a, pivot)), norm(sub(b, pivot)), 1.0e-9
    end

    refute wall.table_hinge
    refute wall.station_arrival
    assert wall.seam == Enum.take(wall.faces.reliable_four, 2)
    assert Enum.map(wall.poses, & &1.degrees) == [-45, 0, 45]

    for p <- wall.poses do
      assert norm(sub(hd(p.lower), hd(p.upper))) < 1.0e-9
      assert norm(sub(hd(p.lower), hd(p.seam))) < 1.0e-9
    end

    for side <- ~w(A B) do
      circuit = wall.circuits[side]
      assert length(circuit.local_squares) == 4
      assert length(Enum.flat_map(circuit.local_squares, & &1.corners)) == 16
      assert hd(circuit.circuit) == List.last(circuit.circuit)
      assert length(circuit.common_square_binding.ordered_four) == 4
      assert circuit.common_square_binding.inverse_residual < 1.0e-9
      refute circuit.common_square_binding.installed_crossing

      for angle <- [0, 30, 60, 90] do
        body = EmbodiedRegarding.read(angle, "monitorPlane", nil, side)

        for origin <- [body["eye"]["origin"], body["camera"]],
            face <-
              [wall.faces.reliable_four, wall.crossing.corners] ++
                Enum.map(wall.poses, & &1.lower) do
          [a, b, _, d] = signed = Enum.map(face, &CardRelationings.point(&1, side))

          for i <- 0..8, j <- 0..8 do
            target = a |> add(scale(sub(b, a), i / 8)) |> add(scale(sub(d, a), j / 8))
            hit = ProjectioningManifold.incidence(signed, origin, sub(target, origin))
            assert_in_delta hit.parameter, 1, 1.0e-8
            assert_in_delta hd(hit.uv), i / 8, 1.0e-8
            assert_in_delta List.last(hit.uv), j / 8, 1.0e-8
            assert hit.inside == (i in 1..7 and j in 1..7)
          end
        end
      end
    end
  end
end
