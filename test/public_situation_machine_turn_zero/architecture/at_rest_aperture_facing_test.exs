defmodule PublicSituationMachineTurnZero.Architecture.AtRestApertureFacingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestApertureFacing,
    CardRelationings,
    ProjectioningManifold,
    ResponsiveApproach
  }

  @basis [[1, 0, 0], [0, 1, 0], [0, 0, 1]]

  defp facing(from, toward, path, chart, opts \\ []) do
    receiver = %{
      here: from,
      plane:
        ProjectioningManifold.square(
          toward,
          Keyword.get(opts, :basis, @basis),
          Keyword.get(opts, :width, 4)
        ),
      phase: %{office: "prepared", carried: nil}
    }

    road = %{"path" => path, "registration" => "finite-fixture", "bearing" => 0}
    cards = %{"furnishing_surface" => %{"pivot" => Keyword.get(opts, :pivot, 0)}}
    AtRestApertureFacing.read(cards, receiver, road, Keyword.get(opts, :table), chart)
  end

  test "the signed upper Monitor separates authored Road, chord, seam and reverse direction" do
    from = [4.1609359488049815, 1.63, -2.0501433146141057]
    toward = [5.498361316135508, 1.63, -0.9558861958891294]

    road = [
      [3, 2.4, -3],
      [3.459013423462734, 2.614208282968721, -2.490463056130661],
      [3.9788823931769075, 2.6392377215706224, -1.9953320975813427],
      [4.519750077955546, 2.4731790671944003, -1.552563716375612],
      [5.039645899706738, 2.127460040406896, -1.1970654125734312],
      toward
    ]

    basis = [
      [0.6332378449822625, 0, -0.7739576567068218],
      [0, 1, 0],
      [0.7739576567068218, 0, 0.6332378449822625]
    ]

    for chart <- ~w(A B) do
      hit = facing(from, toward, road, chart, basis: basis, pivot: -1)

      assert %{entry: %{uv: [chord_u, chord_v], address: chord_s}, seated_up_to_two: chord_up} =
               hit.approach.upper_monitor

      assert %{entry: %{uv: [road_u, road_v], address: road_s}, seated_up_to_two: road_up} =
               hit.authored.upper_monitor

      assert_in_delta chord_u, 0.949166667, 1.0e-9
      assert_in_delta chord_v, 0.187383297, 1.0e-9
      assert_in_delta road_u, 0.610988434, 1.0e-9
      assert_in_delta road_v, 0.532868727, 1.0e-9
      assert_in_delta road_s, 0.694902739, 1.0e-9
      assert road_s < chord_s
      assert_in_delta chord_up, 0.0, 1.0e-9
      assert_in_delta road_up, -0.977180362, 1.0e-9
      assert hit.authored.aperture.through_along == nil
      assert hit.inter_ship_passage == nil

      reverse = facing(from, toward, Enum.reverse(road), chart, basis: basis, pivot: -1)
      assert reverse.authored.upper_monitor.entry == nil

      assert Enum.any?(
               reverse.authored.upper_monitor.intersections,
               &(&1.status == :wrong_direction)
             )

      for pivot <- -1..1 do
        seam = [[3, 1.1, -2], [3, 1.1, 0]]
        edge = facing(from, toward, seam, chart, basis: basis, pivot: pivot)
        assert [%{status: :edge}] = edge.authored.upper_monitor.intersections
        assert edge.authored.upper_monitor.entry == nil
      end

      neutral = facing(from, toward, road, chart, basis: basis)
      assert [%{status: :outside_face}] = neutral.approach.upper_monitor.intersections
      assert neutral.authored.upper_monitor.entry == nil

      positive = facing(from, toward, road, chart, basis: basis, pivot: 1)
      assert [%{status: :outside_interval}] = positive.approach.upper_monitor.intersections
      assert positive.authored.upper_monitor.entry == nil
    end
  end

  test "an ordered horizontal path through the two finite FOUR faces has its local inverse" do
    from = [3, 0.4, -2]
    toward = [3, 0.4, 0]
    a = facing(from, toward, [from, toward], "A")
    b = facing(from, toward, [from, toward], "B")

    assert a.width_preserved

    assert %{entry: %{point: [3.0, 0.4, -1.0]}, exit: %{point: [3.0, 0.4, z]}} =
             a.approach.aperture.through_along

    assert_in_delta z, 0, 1.0e-9

    pair = b.approach.aperture.through_along
    assert pair.entry.point == CardRelationings.point([3, 0.4, -1], "B")

    for {actual, expected} <- [
          {pair.inverse.from, [3, 0.4, 0]},
          {pair.inverse.toward, [3, 0.4, -1]}
        ],
        {value, reference} <- Enum.zip(actual, expected) do
      assert_in_delta value, reference, 1.0e-9
    end

    assert a.inter_ship_passage == nil
  end

  test "an above-wall, reversed, rising or resized path supplies no THROUGH ALONG pair" do
    from = [3, 0.4, -2]
    toward = [3, 0.4, 0]

    assert facing(from, toward, [toward, from], "A").authored.aperture.through_along == nil

    high = facing([3, 1.63, -2], [3, 1.63, 0], [[3, 1.63, -2], [3, 1.63, 0]], "A")
    assert [%{status: :outside_face}] = high.approach.aperture.wall

    slope = facing(from, [3, 0.8, 0], [from, [3, 0.8, 0]], "A")
    assert slope.approach.aperture.through_along == nil

    mismatch = facing(from, toward, [from, toward], "A", width: 3)
    refute mismatch.width_preserved
    assert mismatch.approach.aperture.through_along == nil

    for index <- [-1, 1] do
      pivoted = facing(from, toward, [from, toward], "A", pivot: index)
      assert pivoted.facing.degrees == index * 45
      assert pivoted.facing.pivot == [3, 1.0999999999999999, -1]
      assert pivoted.width_preserved
      assert_in_delta pivoted.squares.wall.width, 4, 1.0e-9

      high_pivoted =
        facing([3, 1.63, -2], [3, 1.63, 0], [[3, 1.63, -2], [3, 1.63, 0]], "A", pivot: index)

      assert high_pivoted.approach.aperture.through_along == nil
      assert_in_delta high_pivoted.approach.aperture.above_wall, 0.53, 1.0e-9
    end
  end

  test "annular stock independently refuses bore, parallel, reverse and beyond-end contacts" do
    rim = fn x, z ->
      [[-x, -x, z], [x, -x, z], [x, x, z], [-x, x, z], [-x, -x, z]]
    end

    table = %{
      entry: %{outer: rim.(2, 0), inner: rim.(0.5, 0), outward: [0, 0, -1]},
      exit: %{outer: rim.(2, 0.04), inner: rim.(0.5, 0.04), outward: [0, 0, 1]}
    }

    from = [1, 0, -1]
    toward = [1, 0, 1]

    assert %{entry: %{status: :inside}, exit: %{status: :inside}} =
             facing(from, toward, [from, toward], "A", table: table).approach.stock.pair

    bore = facing([0, 0, -1], [0, 0, 1], [from, toward], "A", table: table)
    assert [%{status: :bore}] = bore.approach.stock.entry
    assert bore.approach.stock.pair == nil

    reversed = facing(toward, from, [from, toward], "A", table: table)
    assert [%{status: :wrong_direction}] = reversed.approach.stock.entry
    assert reversed.approach.stock.pair == nil

    parallel = facing(from, [1, 1, -1], [from, toward], "A", table: table)
    assert [%{status: :parallel}] = parallel.approach.stock.entry

    short = facing(from, [1, 0, 0.02], [from, toward], "A", table: table)
    assert [%{status: :outside_interval}] = short.approach.stock.exit
    assert short.approach.stock.pair == nil
  end

  test "equal-height entry and exit still require a horizontal subpath" do
    from = [3, 0.4, -2]
    toward = [3, 0.4, 0]
    flat = [from, [3, 0.4, -0.75], [3, 0.4, -0.25], toward]
    rising_between = [from, [3, 0.4, -0.75], [3, 0.9, -0.25], [3, 0.4, -0.1], toward]

    for chart <- ~w(A B) do
      assert facing(from, toward, flat, chart).authored.aperture.through_along
      assert facing(from, toward, rising_between, chart).authored.aperture.through_along == nil

      assert facing([3, 0.4, -1], toward, [[3, 0.4, -1], toward], chart).approach.aperture.through_along ==
               nil
    end
  end

  test "the current TWO necessary band comes from the native Wall at all three quarter poses" do
    from = [4.160935948805, 1.63, -2.050143314614]
    toward = [5.498361316136, 1.63, -0.955886195889]

    for pivot <- -1..1, chart <- ~w(A B) do
      reading = facing(from, toward, [from, toward], chart, pivot: pivot)

      %{seated_up_u: [bottom, top], two_normalized_v: [lower, upper]} =
        reading.horizontal_height_domain

      assert_in_delta bottom, -0.37, 1.0e-9
      assert_in_delta top, 1.10, 1.0e-9
      assert lower == 0
      assert_in_delta upper, 0.3675, 1.0e-9
      assert reading.approach.aperture.through_along == nil
    end
  end

  test "the isolated native +90 Table tip leaves both intersections beyond saved TWO" do
    base = %{ResponsiveApproach.initial() | locality: "ROOMING/01"}
    room = ResponsiveApproach.rooming_section(base)
    tipped = ResponsiveApproach.command(base, "tip-table", %{"delta" => 90})
    %{upper: upper, lower: lower} = ResponsiveApproach.table_boundaries(tipped, room)
    [_, _, upper_z] = hd(upper.outer)
    [_, _, lower_z] = hd(lower.outer)
    from = room.landinging

    assert_in_delta upper_z, -0.017704852809403, 1.0e-9
    assert_in_delta lower_z, -0.057704852809403, 1.0e-9
    [_x, _y, from_z] = from
    toward = [5.498361316135508, 1.63, -0.9558861958891294]
    [_x, _y, toward_z] = toward
    entry = (upper_z - from_z) / (toward_z - from_z)
    exit = (lower_z - from_z) / (toward_z - from_z)
    assert entry > exit and exit > 1
  end
end
