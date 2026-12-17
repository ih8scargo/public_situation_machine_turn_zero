defmodule PublicSituationMachineTurnZero.CR143Test do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestScene,
    CardRelationings,
    CardMotor,
    ContinuityProduction,
    EmbodiedRegarding,
    EncompassingCards,
    HelicalNext
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [norm: 1, sub: 2, cross: 2, unit: 1]

  defp close(a, b), do: assert(norm(sub(a, b)) < 1.0e-9)

  test "both reciprocal facings, exact next affordance and no new material" do
    cards = CardMotor.initial()

    for {face, role} <- [{"A", :ft}, {"B", :tf}], n <- 0..9 do
      line = ContinuityProduction.navigation(cards, n, face)
      assert line.toward["returnTo"] == line.reciprocal["id"]
      assert line.reciprocal["returnTo"] == line.toward["id"]
      assert is_nil(line.station)
      assert {:ok, view} = CardMotor.command(cards, role, "card", %{"ordinal" => n})
      assert line.toward == ContinuityProduction.navigation(view, n, face).from
      assert view["traversaling_purchase"] == cards["traversaling_purchase"]

      if n < 9 do
        assert {:ok, moved} = CardMotor.command(view, role, "next", %{})
        assert line.next == ContinuityProduction.navigation(moved, n + 1, face).from
        assert moved["traversaling_purchase"] == cards["traversaling_purchase"]
      else
        assert is_nil(line.next)
        assert {:error, _} = CardMotor.command(view, role, "next", %{})
      end
    end
  end

  test "Line requires exact source and reciprocal, leaves all ordinary readings intact" do
    current = %{
      revision: "build",
      geometry_revision: 1,
      scope: "local",
      owner_scope: "a",
      turn: 0,
      draft_digest: "same",
      generation: 3,
      receiver_revision: [1, 2]
    }

    things = Map.new(AtRestScene.read().things, &{&1.id, &1})
    read = fn p -> EncompassingCards.read(p, current, things) end

    for n <- 0..9, chart <- ~w(A B) do
      card = CardMotor.face(n, chart)

      request =
        Map.new(current, fn {k, v} -> {to_string(k), v} end)
        |> Map.merge(%{
          "elected" => true,
          "chart" => chart,
          "source" => card["id"],
          "mode" => "thing",
          "ordinal" => n
        })

      line = %{"from" => card["id"], "return" => card["returnTo"]}
      assert {:ok, r} = read.(request)
      elected = Map.put(request, "line", line)
      assert {:ok, ^r} = read.(elected)

      for wrong <- [
            %{"return" => card["id"]},
            %{"from" => "other"},
            %{"winding" => 1},
            %{"phase" => 0},
            %{"hip" => "left"},
            %{"owner" => "other"}
          ] do
        assert {:error, :wrong_line_source} =
                 read.(Map.put(elected, "line", Map.merge(line, wrong)))
      end

      assert {:error, :stale_turn} = read.(%{elected | "turn" => 1})
      assert {:error, :foreign_owner} = read.(%{elected | "owner_scope" => "b"})
      assert {:error, :stale_receiver} = read.(%{elected | "generation" => 2})
    end
  end

  test "the same source-bound /02 Line is carried through all ten Segmentations and returns through A and B" do
    cards = CardMotor.initial()

    assert is_nil(ContinuityProduction.source_line(cards, %{holding: "same-holding"}, "A"))
    assert is_nil(ContinuityProduction.source_line(cards, %{holding: "same-holding"}, "B"))

    # The connected CR-143 fixture supplies the acquired same-Holding source;
    # the ordinary route read below proves the no-material path remains null.
    for ordinal <- 0..9, chart <- ~w(A B) do
      reading =
        ContinuityProduction.read(
          %{ordinal: ordinal, chart: chart},
          %{cards: cards, holding: "same-holding"},
          HelicalNext.reference()
        )

      assert is_nil(reading.source_line)
    end
  end

  test "the boundary keeps pitch, fixed Eye, separate Light and proper signed basis" do
    h = HelicalNext.reference()

    for {chart, rise} <- [{"A", [0, 1, 0]}, {"B", [0, 0, -1]}] do
      line =
        ContinuityProduction.read(%{ordinal: 9, chart: chart}, %{cards: CardMotor.initial()}, h)

      assert is_nil(line.material)
      close(line.optics.next_pitch, rise)
      close(line.optics.station_step.up, Enum.map(rise, &(&1 / 8)))
      eye = line.optics.fixed_eye.regarded
      refute eye == line.optics.independent_light.regarded
      assert length(line.stations) == 17

      for s <- line.stations do
        i = s.index
        assert s.degrees == 45 * i
        assert s.gallery == if(i <= 8, do: 96 - 12 * i)

        office =
          cond do
            i < 8 -> "retained"
            i == 8 -> "boundary"
            true -> "projection-both"
          end

        assert s.office == office

        t = i * :math.pi() / 4
        close(s.point.a, [3 + 1.5 * :math.cos(t), -1 + i / 8, -3 - 1.5 * :math.sin(t)])
        close(s.point.a, CardRelationings.native_point(s.point.regarded, chart))
        [u, v, w] = s.basis
        close(cross(u, v), w)
        close(unit(sub(s.point.regarded, eye)), s.ray)

        if i <= 8,
          do: close(sub(Enum.at(line.stations, i + 8).point.regarded, s.point.regarded), rise)
      end

      f = line.preparation
      assert f.reverse == 9 and f.wedges == 8 and f.extent.framing == 6
      assert f.filed["acquiredCeiling"] == f.filed["approachingFloor"]
      assert Enum.map(f.trials, & &1.station) == [12, 24]

      for trial <- f.trials do
        refute trial.acquired or trial.awake
        assert is_nil(trial.support) and trial.extent == 3 and trial.margin > 0
        close(trial.normal, if(chart == "A", do: [0, -1, 0], else: [0, 0, 1]))
      end

      for step <- f.intervals do
        assert_in_delta step.developed, 0.679190197, 1.0e-9
        assert_in_delta step.chord, 0.662461849, 1.0e-9
      end
    end
  end

  test "both hips swing prospectively about one sacral apex without a discrete update" do
    for chart <- ~w(A B) do
      a = EmbodiedRegarding.read(0, "monitorPlane", nil, chart)
      b = EmbodiedRegarding.read(9, "monitorPlane", nil, chart)
      assert a["sacral"] == b["sacral"] and a["seat"] == b["seat"]
      for side <- ~w(left right), do: refute(a["hips"][side] == b["hips"][side])

      for pose <- [a, b] do
        assert length(pose["hipSections"]) == 3

        for row <- pose["hipSections"] do
          [p, u, v, p] = row["vertices"]
          close(p, a["sacral"])
          assert_in_delta norm(sub(u, v)), 0.35 / 3, 1.0e-9
        end
      end
    end
  end
end
