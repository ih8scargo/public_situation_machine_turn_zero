defmodule PublicSituationMachineTurnZero.Architecture.PrimitiveRegistrationTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    ApplianceShell,
    AtRestScene,
    CageCensus,
    CardMotor,
    CardRelationings,
    PrimitiveRegistration
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  @build "98d4c1040a9bc1f0f9d188003b0faec6ee75e169"

  setup_all do
    scene = AtRestScene.read()

    %{
      context: %{
        build: @build,
        geometry_revision: scene.geometry_revision,
        shell: ApplianceShell.read(scene),
        things: Map.new(scene.things, &{&1.id, &1}),
        standing: %{holding: false, sequence: 0, turn: 0, elected_locality: nil},
        cards: CardMotor.initial()
      }
    }
  end

  test "all appointed families have an addressed native payload and independent limit", %{
    context: c
  } do
    index = PrimitiveRegistration.index(c.build, c.geometry_revision)
    assert index.addresses == Enum.map(1..29, &("G" <> String.pad_leading(to_string(&1), 2, "0")))
    assert index.audit_rows == 306
    assert index.next_stage == "held"

    assert Enum.map(
             ~w(ac requirements witnesses earline invariants),
             &index.closures["closure-" <> &1]["count"]
           ) == [54, 69, 16, 22, 145]

    for id <- index.addresses do
      a = read(c, id, "A")
      b = read(c, id, "B")
      assert a.digest == b.digest
      assert a.geometry == b.geometry
      assert a.held_here == c.standing
      assert a.consequential.approved_by_this_read == false
      assert byte_size(Jason.encode!(a)) > 1000
      assert a.source["blob"] =~ ~r/^[a-f0-9]{40}$/

      if signed = a.frame.va_vb do
        assert norm(sub(signed.origin.a, signed.origin.inverse)) < 1.0e-12

        for {original, inverse} <- Enum.zip(a.frame.basis, signed.inverse_axes_to_a) do
          assert norm(sub(original, inverse)) < 1.0e-12
        end

        assert a.frame.selected.origin == signed.origin.a
        assert b.frame.selected.origin == signed.origin.b
      end
    end
  end

  test "the native local faces share exact interfaces and the SIX preserves its EIGHT identities",
       %{context: c} do
    eight = read(c, "G02").geometry
    six = read(c, "G03").geometry
    assert length(eight.ids) == 512 and length(six.ids) == 216
    assert MapSet.subset?(MapSet.new(six.ids), MapSet.new(eight.ids))
    assert eight.census["sourceDigest"] == CageCensus.summary()["sourceDigest"]

    interfaces =
      CageCensus.inventory() |> Enum.flat_map(& &1["faces"]) |> Enum.group_by(& &1["interface"])

    assert Enum.count(interfaces, fn {_, faces} -> length(faces) == 2 end) == 1344
    assert Enum.count(interfaces, fn {_, faces} -> length(faces) == 1 end) == 384

    for {_, [a, b]} <- interfaces do
      assert a["opposite"] == b["id"] and b["opposite"] == a["id"]
      assert Enum.sort(a["corners"]) == Enum.sort(b["corners"])
    end

    for faces <- Map.values(interfaces), face <- faces, point <- face["corners"] do
      returned = point |> CardRelationings.point("B") |> CardRelationings.native_point("B")
      assert norm(sub(returned, point)) < 1.0e-12
    end

    face = read(c, "EIGHT/1/0/1/face/Y/-1", "B")
    assert face.geometry["neighbor"] == nil
    assert face.geometry["stitch"] == nil
    assert face.frame.selected.origin == face.geometry["originB"]
  end

  test "letters retain their local intervals and Rail and Bar retain separate station addresses",
       %{context: c} do
    letters = read(c, "G07").geometry
    assert letters.order == ~w(THE PUBLIC SITUATION MACHINE)
    assert Enum.map_join(letters.cages, & &1["letter"]) == "THEPUBLICSITUATIONMACHINE"

    for {summary, ordinal} <- Enum.with_index(letters.cages, 1) do
      row = read(c, summary["id"], "B")
      cage = row.geometry
      assert row.frame.va_vb == nil
      assert cage["index"] == ordinal
      assert cage["interval"] == [(ordinal - 1) / 25, ordinal / 25]
      assert length(cage["native"]["faces"]) == 34
      assert length(cage["native"]["centerline"]) == 9
    end

    rail = read(c, "G06").geometry
    assert length(rail.rail) == 10 and length(rail.native_intervals) == 9
    assert length(rail.stations) == 6
    assert read(c, "vertical-rail-9").geometry.point == [3, 8, -3]
    assert read(c, "theatre-station/upper").geometry["provisional"]

    for ordinal <- -5..5 do
      row = read(c, "bar/#{ordinal}")
      assert row.geometry.ordinal == ordinal
      assert row.geometry.inverse_residual < 1.0e-12
    end
  end

  test "the finite FOURs and corner trials distinguish passage, opposed incidence and support", %{
    context: c
  } do
    four = read(c, "G04").geometry
    assert Enum.sort(Map.keys(four.faces)) == ~w(here monitor staging)
    assert_in_delta four.faces["here"].shared_area, 14.0, 1.0e-12
    assert_in_delta four.faces["here"].overhang_area, 2.0, 1.0e-12
    assert four.faces["staging"].shared_area < four.faces["here"].shared_area

    corners = read(c, "G23").geometry
    assert length(corners) == 4

    for corner <- corners do
      assert Enum.all?(corner.lower.finite_incidence, &(&1.parameter > 0 && &1.inside))
      assert Enum.all?(corner.upper.versus_lower_plane, &(&1.parameter < 0))
      refute Enum.all?(corner.literal_vertex.finite_incidence, & &1.inside)
      assert is_nil(corner.mounted_receiver)
    end

    station = read(c, "G12").geometry.needle.station
    assert_in_delta station["margin"], -0.15, 1.0e-12
    refute station["occupiedPassageAvailable"]
  end

  test "unknown, ambiguous, stale and wrong regional addresses refuse", %{context: c} do
    base = %{"revision" => @build, "chart" => "A", "id" => "G04"}

    for {change, reason} <- [
          {%{"revision" => "previous"}, :stale_revision},
          {%{"chart" => "C"}, :unregistered_chart},
          {%{"id" => ["G04", "G05"]}, :ambiguous_identity},
          {%{"id" => "G30"}, :unregistered_identity},
          {%{"id" => "inscription-letter-26"}, :unregistered_letter},
          {%{"id" => "EIGHT/8/0/0"}, :unregistered_cell_or_face},
          {%{"id" => "EIGHT/1/0/1/face/X/0"}, :unregistered_cell_or_face},
          {%{"id" => "EIGHT/0/0/0", "within" => "SIX"}, :outside_named_region},
          {%{"id" => "bar/6"}, :unregistered_station}
        ] do
      assert {:error, ^reason} = PrimitiveRegistration.read(Map.merge(base, change), c)
    end

    assert {:ok, %{family: "G03"}} =
             PrimitiveRegistration.read(
               %{base | "id" => "EIGHT/1/0/1"} |> Map.put("within", "SIX"),
               c
             )
  end

  defp read(c, id, chart \\ "A") do
    assert {:ok, row} =
             PrimitiveRegistration.read(%{"revision" => @build, "chart" => chart, "id" => id}, c)

    row
  end
end
