defmodule PublicSituationMachineTurnZero.Architecture.TransverseCircuitTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    ApplianceShell,
    AtRestScene,
    CardRelationings,
    InscriptionResolution,
    PrimitiveRegistration,
    TransverseCircuit
  }

  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

  setup_all do
    shell = AtRestScene.read() |> ApplianceShell.read()

    %{
      context: %{build: "candidate", shell: shell},
      contract: TransverseCircuit.registration("candidate", shell)
    }
  end

  test "a current elected read requires the build, geometry, chart and native Seat address", %{
    context: c,
    contract: index
  } do
    seat = %{"office" => "seat", "id" => "seat", "source" => index.seat.source}
    query = query(c, seat)

    assert {:error, :stale_revision} = TransverseCircuit.read(%{query | "revision" => "old"}, c)

    assert {:error, :stale_geometry_revision} =
             TransverseCircuit.read(%{query | "geometry_revision" => "old"}, c)

    assert {:error, :stale_geometry_revision} =
             TransverseCircuit.read(Map.delete(query, "geometry_revision"), c)

    assert {:error, :unregistered_chart} = TransverseCircuit.read(%{query | "chart" => "VA"}, c)

    assert {:error, :unregistered_source} =
             TransverseCircuit.read(%{query | "source" => "drawn seat"}, c)

    assert {:ok, reading} = TransverseCircuit.read(query, c)
    assert reading.anchor == index.seat.origin
    assert reading.admission =~ "ADVANCING-MENTING"
    assert reading.signed["A"].relative_level == reading.signed["B"].relative_level
  end

  test "one signed circuit carries each operator, opposed hit and exact inverse", %{
    context: c,
    contract: index
  } do
    assert Enum.map(index.legs, & &1.id) == ~w(tunnel flat nozzle wall road-return)

    readings =
      for leg <- index.legs, into: %{} do
        result = read(c, "leg", leg.id)
        a = result.signed["A"]
        b = result.signed["B"]
        assert a.reverse == Enum.reverse(a.path)
        assert b.reverse == Enum.reverse(b.path)

        Enum.zip(a.path, b.path)
        |> Enum.each(fn {native, signed} ->
          close_point(native, CardRelationings.native_point(signed, "B"))
        end)

        assert a.relative_level == b.relative_level
        assert a.reference_camera != a.eye["origin"]
        assert a.eye["origin"] != a.light["origin"]
        refute a.monitor["throughAvailable"]
        {leg.id, result}
      end

    assert readings["tunnel"].evidence.diagonal_a.id == "diagonal-A"
    assert readings["tunnel"].evidence.diagonal_b.source_reference == "diagonal-B"
    assert readings["flat"].evidence.reversed == Enum.reverse(readings["flat"].evidence.forward)
    assert_in_delta readings["flat"].evidence.crossing.parameter, 1, 1.0e-12
    assert readings["flat"].evidence.crossing.inside
    assert_in_delta readings["flat"].evidence.cage.parameter, -4.5048201915, 1.0e-8
    refute readings["flat"].evidence.cage.inside
    assert_in_delta readings["nozzle"].evidence.chord, :math.sqrt(2), 1.0e-12
    assert_in_delta readings["wall"].evidence.one_overrun, 0.1, 1.0e-12
    assert readings["road-return"].evidence.right != readings["flat"].evidence.reversed
    assert readings["road-return"].evidence.terminal_transport == nil
  end

  test "both Glass addresses preserve ordered stock, reciprocal UV and physical refusal", %{
    context: c,
    contract: index
  } do
    assert Enum.map(index.glass, & &1.id) == ~w(from-here over-across)

    for entry <- index.glass do
      glass = read(c, "glass", entry.id)
      assert glass.title == entry.title
      assert glass.four == entry.four
      assert glass.four_corners == [[0, 0], [4, 0], [4, 4], [0, 4]]
      [x, y, thickness] = glass.dimensions
      assert_in_delta x, 1.6, 1.0e-12
      assert_in_delta y, 1.3, 1.0e-12
      assert_in_delta thickness, 0.009, 1.0e-12
      assert Enum.map(glass.relay, & &1.computational) == [true, true, false, false]
      refute Enum.any?(glass.relay, & &1.physical)
      assert Enum.all?(Enum.take(glass.relay, 2), &is_list(&1.stock_hit))

      for {role, vertices} <- glass.signed["A"].faces do
        Enum.zip(vertices, glass.signed["B"].faces[role])
        |> Enum.each(fn {a, b} -> close_point(a, CardRelationings.native_point(b, "B")) end)
      end
    end

    for office <- ~w(physical-glass road-collapse re-step literal-face) do
      assert {:error, :held_consequential_or_unqualified} =
               TransverseCircuit.read(query(c, %{"office" => office, "id" => "surface"}), c)
    end
  end

  test "framing and the supported LOCKINGS retain their exact directions", %{context: c} do
    framing = read(c, "framing", "what-for")
    assert framing.interval == [6.0, 0.0, 6.0]
    assert framing.opposed_normal_residual == 0.0
    refute framing.actual_acquisition
    assert framing.receipt == nil

    for endpoint <- ~w(from toward), station <- [-5, 0, 5] do
      locking = read(c, "lock", endpoint, %{"station" => station})
      assert locking.holdings == %{"OUT" => "held", "UP" => "held", "ACROSS" => "free"}

      for chart <- ["A", "B"] do
        curve = locking.signed[chart]
        assert curve.returning == Enum.reverse(curve.approaching)

        held =
          if endpoint == "from", do: hd(curve.approaching), else: List.last(curve.approaching)

        close_point(held, curve.held)

        assert_in_delta curve.road.unscrolled + curve.road.re_rolled,
                        curve.road.source_length,
                        1.0e-12
      end
    end

    lock = query(c, %{"office" => "lock", "id" => "from", "station" => 6})
    assert {:error, :outside_bar} = TransverseCircuit.read(lock, c)
    assert {:error, :unsupported_lock} = TransverseCircuit.read(%{lock | "id" => "both"}, c)
  end

  test "addressing one Letter returns the same native cage as the ordered producer", %{context: c} do
    for expected <- InscriptionResolution.curved_cages() do
      assert expected == InscriptionResolution.curved_cage(expected["id"])
    end

    assert nil == InscriptionResolution.curved_cage("inscription-letter-99")

    assert {:error, :stale_geometry_revision} =
             PrimitiveRegistration.read(
               %{
                 "id" => "inscription-letter-99",
                 "chart" => "A",
                 "revision" => c.build,
                 "geometry_revision" => "old"
               },
               Map.put(c, :geometry_revision, c.shell.revision)
             )
  end

  defp read(c, office, id, params \\ %{}) do
    {:ok, value} =
      TransverseCircuit.read(query(c, Map.merge(params, %{"office" => office, "id" => id})), c)

    value
  end

  defp query(c, params) do
    Map.merge(
      %{"revision" => c.build, "geometry_revision" => c.shell.revision, "chart" => "A"},
      params
    )
  end

  defp close_point(a, b), do: assert(V.norm(V.sub(a, b)) < 1.0e-12)
end
