Code.require_file("optics.exs", __DIR__)

defmodule Bill136.AtlasTest do
  use ExUnit.Case, async: true
  alias Bill136.Atlas
  alias PublicSituationMachineTurnZero.Architecture.{CommonPittoning, ProjectioningManifold}

  setup_all do
    {:ok, ledger: Atlas.read()}
  end

  test "three separate ordered eights", %{ledger: l} do
    assert Enum.map(l.bearings, & &1.id) == Enum.map(1..8, &"ROOMING/0#{&1}")
    assert length(l.generators) == 8 and length(l.optics) == 8

    for row <- l.bearings do
      assert_in_delta row.va.width, 0.84, 1.0e-9
      assert_in_delta row.va.height, 2.05, 1.0e-9
      [x, _, z] = row.va.normal
      assert_in_delta :math.atan2(x, z) * 180 / :math.pi(), row.degrees, 1.0e-9
      refute row.registration
    end

    assert_in_delta l.opening_minus_screen, 1.371964915, 1.0e-9

    for {x, t} <-
          Enum.zip(l.optics, [
            -10.022824007,
            -10.022824007,
            -4.890072893,
            0.957754494,
            5.097666524,
            5.097666524,
            6.007292768,
            11.192710590
          ]) do
      assert_in_delta x.hit.parameter, t, 1.0e-9
      refute x.hit.inside || x.bearing
    end

    for x <- l.generators do
      assert x.hit.inside and x.hit.parameter < 0 and x.depth < 2 and x.interval == "beyond"
    end

    assert l |> Jason.encode!() |> Jason.decode!() ==
             File.read!(Path.join(__DIR__, "ledger.json")) |> Jason.decode!()
  end

  test "reject reversed normal, arbitrary owner chart and infinite plane admission", %{ledger: l} do
    [a, b] = l.sides

    refute CommonPittoning.read(
             a.screen.vertices,
             b.seventh.vertices
             |> Enum.map(
               &PublicSituationMachineTurnZero.Architecture.CardRelationings.point(&1, "B")
             )
           )

    refute a.presented == b.presented
    one = hd(Atlas.source(:civic)["theatre"]["rooms"])
    earlier = hd(Atlas.source(:third)["reinspection"]["roomings"])

    assert_raise MatchError, fn ->
      Atlas.bearing(Map.update!(one, "path", &Enum.reverse/1), earlier)
    end

    s = Atlas.source(:frames)["b"]
    r = Atlas.source(:received)["receiving"]

    for bad <- [
          Map.put(s, "screen", a.screen.vertices),
          Map.put(s, "seventh", Enum.reverse(s["seventh"])),
          Map.put(s, "turn", 1),
          Map.put(s, "phase", a.phase)
        ] do
      assert_raise MatchError, fn -> Atlas.side("B", bad, r) end
    end

    x = Enum.at(l.optics, 3)
    assert x.forward and List.last(x.hit.uv) > 1
    assert ProjectioningManifold.incidence(a.seventh.vertices, x.origin, x.direction) == x.hit
    refute x.hit.inside
    # Only the centering control reaches the finite face.
    center = a.seventh.center
    d = Enum.zip_with(center, x.origin, &(&1 - &2))
    assert ProjectioningManifold.incidence(a.seventh.vertices, x.origin, d).inside
    refute d == x.direction
  end
end
