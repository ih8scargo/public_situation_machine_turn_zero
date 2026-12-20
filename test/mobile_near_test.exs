defmodule PublicSituationMachineTurnZero.MobileNearTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRecursive,
    AtRestScene,
    CardMotor,
    CardRelationings,
    EncompassingCards
  }

  alias PublicSituationMachineTurnZero.Workshop.SnailBody
  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [sub: 2, norm: 1, dot: 2]

  test "Diorama binds the scene, all eight Bearing witnesses and every signed Card face" do
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    atlas = AtRestRecursive.atlas(sources)
    assert length(atlas.bearings) == 8

    for {id, ref} <- atlas.public_sources do
      assert ref.source == sources[id].source
      assert norm(sub(ref.a, CardRelationings.native_point(ref.b, "B"))) < 1.0e-9
    end

    assert length(atlas.cloth) == 4
    assert_in_delta Enum.at(hd(atlas.screen), 1) - Enum.at(atlas.hinge, 1), 1.3, 1.0e-9

    for d <- atlas.bearings do
      assert d.opening.inside
      refute d.prepared.inside
      assert d.prepared.parameter > 0 == d.index in [4, 5, 6]
      assert d.face == hd(sources[d.id].shapes).points
    end

    for side <- ~w(A B), n <- 0..9 do
      face = Enum.at(atlas.cards, n)[side]
      assert face.id == CardMotor.face(n, side)["id"]

      assert Enum.map(face.world, &CardRelationings.point(&1, side))
             |> Enum.zip(face.path)
             |> Enum.all?(fn {p, q} -> norm(sub(p, q)) < 1.0e-9 end)

      seat = EncompassingCards.shared_seat(n, side, nil)
      assert seat.material_delta == 0
      if n < 9, do: assert(seat.next.endpoint_gap < 1.0e-9)
      if n > 0, do: assert(seat.previous.endpoint_gap < 1.0e-9)
    end
  end

  test "quarter fold keeps the registered segmented mouth and inverse in its own frame" do
    state = SnailBody.new()

    for q <- 0..3, angle <- [0, 45, 90] do
      f = SnailBody.model(state, angle, q).fold
      assert f.center == SnailBody.arc_point(q / 6)
      assert f[:XT_to_YT] == Enum.reverse(f[:YT_to_XT])
      assert length(f.mouth) == 33

      for {p, r} <- Enum.zip(f.mouth, f.far) do
        assert_in_delta norm(sub(p, f.tunnel_axis)), 0.22, 1.0e-9
        assert_in_delta dot(sub(r, p), f.normal), 0.35, 1.0e-9
      end
    end
  end
end
