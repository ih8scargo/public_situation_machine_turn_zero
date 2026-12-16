defmodule PublicSituationMachineTurnZero.Cr078Test do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRegarding,
    CardRelationings,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  test "four approaches transport all HERE addresses independently of facing" do
    rows = AtRestRegarding.standings("A")
    assert Enum.map(rows, & &1.id) == ~w(two monitor flat inscribed)

    for {a, b} <- Enum.zip(rows, AtRestRegarding.standings("B")) do
      assert_in_delta a.diagonal, if(a.id == "flat", do: 23.52320902046, else: 45), 1.0e-9
      assert a.corners == b.corners

      for row <- [a, b] do
        assert row.from.hit.inside and row.toward.hit.inside and row.interior.hit.inside
        refute row.through.hit.inside
        assert row.through.signed_focus == Enum.at(row.signed, 2)
        assert row.from.eye == row.through.eye
        refute row.toward.eye == row.from.eye

        for {control, corner} <- Enum.zip(row.correspondence, row.signed) do
          assert control.inverse < 1.0e-10
          assert norm(sub(control.target, corner)) < 1.0e-10
        end
      end

      assert CardRelationings.point(a.through.focus, "B") == b.through.signed_focus
    end
  end

  test "the same finite plane has separate centered YT and receipt axes, even in B" do
    plane = ProjectioningManifold.reliable()["monitor"]
    source = %{plane: plane, turn: 2, draft_revision: "signed"}

    for chart <- ~w(A B) do
      r = AtRestRegarding.receiver(source, chart)
      assert r.phase == "acquired"
      assert r.identity.turn == 2
      assert r.inverse < 1.0e-10
      assert r.forward.parameter > 0 and r.forward.inside
      assert r.backward.parameter < 0 and r.backward.inside
      refute r.outside.inside
      refute r.axes.yt == r.axes.receipt_normal
      assert Enum.at(r.toward_yt, 1) == CardRelationings.point(plane["center"], chart)

      refute AtRestRegarding.receiver(
               put_in(source, [:plane, "corners"], Enum.reverse(plane["corners"])),
               chart
             )
    end

    refute AtRestRegarding.receiver(nil, "B")
    refute AtRestRegarding.receiver(source, "other")
  end

  test "Gauge traces EIGHT SIX FOUR and the same held SEVENTH through the signed inverse" do
    alias PublicSituationMachineTurnZero.Architecture.{
      AtRestScene,
      AtRestBoundedFurnishing,
      CardMotor,
      ResponsiveApproach
    }

    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})

    for idx <- [-5, 0, 5] do
      pose =
        ResponsiveApproach.command(ResponsiveApproach.initial(), "bar-regarding", %{
          "station" => to_string(idx)
        })

      state = %{approach: pose, contact: [3, 1.1, -1]}

      route =
        AtRestBoundedFurnishing.read("gauge", CardMotor.initial(), sources, state).resolution

      a = route.charts["A"]
      b = route.charts["B"]
      assert Enum.map(a.rail, & &1.index) == [8, 6, 4]
      assert route.station == idx
      assert route.degrees == idx * 9
      assert hd(a.seven) == a.held
      assert List.last(a.seven) == List.last(a.toward_here)
      assert_in_delta norm(sub(hd(a.toward_here), List.last(a.toward_here))), 6, 1.0e-10
      refute route.direct

      for key <- [:five, :seven, :toward_here], {p, q} <- Enum.zip(a[key], b[key]) do
        assert norm(sub(p, CardRelationings.native_point(q, "B"))) < 1.0e-10
      end
    end
  end

  test "historical Glass endpoints agree without licensing a tip or an acquired Road" do
    alias PublicSituationMachineTurnZero.Architecture.{AtRestGlass, CardMotor}

    for chart <- ~w(A B) do
      arcs = AtRestGlass.paired_arcs(CardMotor.initial(), chart)
      refute arcs.acquired
      p = arcs.pocketing
      assert p.fit == :finite_tip_and_fold_unqualified
      assert hd(p.samples).gap == 0
      assert List.last(p.samples).gap == 0
      assert Enum.at(p.samples, 2).gap > 0
      assert_in_delta p.terminal_comparison.extent, 0.01, 1.0e-10
      assert length(p.stations) == 17
      for s <- p.stations, do: assert(norm(sub(s.point.a, s.point.inverse)) < 1.0e-10)
    end
  end
end
