# The Seat, chart and Pointer rules are native. The ordered FOUR, selected
# authoring occasion and attachment below are PRETEND operands for comparison.
defmodule BillXXVICR272Witness do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestEmbodiedCob,
    CardRelationings,
    DirectedHarbor,
    FurnishingSurface,
    ProjectioningManifold,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.GroceryFurnishing
  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: Vector

  @epsilon 1.0e-9
  @center [4, 2, -0.5]
  @ordered [[2, 0, -0.5], [6, 0, -0.5], [6, 4, -0.5], [2, 4, -0.5]]
  @identity ~w(owner holding pocket seat_occasion registration screen face face_revision occurrence authored_revision)a

  test "seated HERE through current Pointer and ordered FIVE returns one particular signed point" do
    for chart <- ~w(A B) do
      sign = &CardRelationings.point(&1, chart)
      seat = sign.(TraversalingPurchase.medium()["seat"])
      clip = prepared_clip(chart)

      tip =
        Vector.add(
          clip.surface.center,
          Vector.scale(clip.clip.axis, 0.25 * clip.clip.finite_limit)
        )

      delta = Vector.sub(tip, seat)
      hit = ProjectioningManifold.finite_incidence(clip.surface.corners, seat, delta)
      assert clip.surface.corners == Enum.map(@ordered, sign)
      assert clip.clip.returned == clip.surface.center
      assert clip.clip.finite_limit > 0.25
      assert hit.inside
      assert_in_delta hit.parameter, 1.0, @epsilon
      assert_in_delta hit.signed, 2.5, @epsilon
      assert_in_delta Enum.at(hit.uv, 0), 0.375, @epsilon
      assert_in_delta Enum.at(hit.uv, 1), 0.45375, @epsilon

      assert Vector.norm(
               Vector.sub(CardRelationings.native_point(hit.point, chart), [3.5, 1.815, -0.5])
             ) <
               @epsilon

      assert Vector.norm(Vector.sub(hit.point, clip.surface.center)) > @epsilon
      assert clip.grounded.center != seat
      assert %{finite: true, parameter: parameter} = clip.visual.finite
      assert parameter > 0

      # Two different original points have this same finite projection along the Seat ray.
      deeper = Vector.add(seat, Vector.scale(delta, 1.5))

      overlap =
        ProjectioningManifold.finite_incidence(
          clip.surface.corners,
          seat,
          Vector.sub(deeper, seat)
        )

      assert overlap.inside
      assert Vector.norm(Vector.sub(overlap.point, hit.point)) < @epsilon
      refute deeper == hit.point
      assert_in_delta overlap.parameter, 2.0 / 3.0, @epsilon

      edge = sign.([6, 2, -0.5])

      miss =
        ProjectioningManifold.finite_incidence(clip.surface.corners, seat, Vector.sub(edge, seat))

      refute miss.inside

      opposite =
        ProjectioningManifold.finite_incidence(Enum.reverse(clip.surface.corners), seat, delta)

      assert opposite.inside
      assert_in_delta opposite.signed, -2.5, @epsilon
      refute AtRestEmbodiedCob.harbor_clip(stage(chart, @ordered), "outside")

      if System.get_env("PSM_CR272_REPORT") == "1" do
        [u, v, normal] = clip.surface.basis
        direction = Vector.unit(delta)
        [x, y, z] = Enum.map([u, v, normal], &Vector.dot(direction, &1))
        elevation = :math.atan2(z, :math.sqrt(x * x + y * y))
        grounded_delta = Vector.sub(hit.point, clip.grounded.center)

        IO.inspect(
          %{
            chart: chart,
            seat: seat,
            grounded_here: clip.grounded.center,
            pointer: clip.visual.via,
            signed_course: delta,
            extent: Vector.norm(delta),
            azimuth: :math.atan2(y, x) * 180 / :math.pi(),
            elevation: elevation * 180 / :math.pi(),
            grounded_course: grounded_delta,
            tip: hit.point,
            monitor_stop: clip.visual.finite,
            eligible_fraction: 0.25,
            finite_limit: clip.clip.finite_limit
          },
          label: "CR-272 prepared read"
        )
      end
    end
  end

  test "a coincident projection cannot elect the authored occurrence or reappoint it" do
    chosen = line("a", "stored-selection-1", "1", "available tomatoes 200 g")
    coincidence = line("a", "stored-selection-2", "1", "available tomatoes 200 g")
    assert chosen.projection == coincidence.projection
    assert chosen.original != coincidence.original
    assert chosen.source.particular == coincidence.source.particular
    assert chosen.identity.occurrence != coincidence.identity.occurrence
    assert chose([chosen, coincidence], nil) == :selection_held
    assert {:ok, ^chosen} = chose([chosen, coincidence], chosen.identity)
    assert {:ok, ^coincidence} = chose([chosen, coincidence], coincidence.identity)
    assert chosen.source.extent == [1, 24]

    for adverse <- [
          %{chosen.identity | owner: "b"},
          %{chosen.identity | face: "reverse"},
          %{chosen.identity | pocket: "other"},
          %{chosen.identity | holding: "foreign"},
          %{chosen.identity | registration: "different-FOUR"},
          %{chosen.identity | occurrence: "stale"},
          %{chosen.identity | face_revision: "old"},
          %{chosen.identity | authored_revision: "old"}
        ] do
      assert chose([chosen, coincidence], adverse) == :selection_held
    end

    # One appointment can continue through a passive read or a chart change.
    for chart <- ~w(A B) do
      visual = CardRelationings.point(chosen.original, chart)
      assert CardRelationings.native_point(visual, chart) == chosen.original
      assert chose([chosen, coincidence], chosen.identity) == {:ok, chosen}
    end

    previous = provision(chosen, 200)
    proposed = line("a", "stored-selection-3", "2", "available tomatoes 350 g")
    assert proposed.source.particular == "available tomatoes 350 g"

    demands = [
      %{
        previous
        | id: "prep-1",
          amount: 300,
          source: %{id: "recipe", revision: "1", line: "prep-1"}
      },
      %{
        previous
        | id: "prep-2",
          amount: 200,
          source: %{id: "recipe", revision: "1", line: "prep-2"}
      }
    ]

    initial = GroceryFurnishing.resolve("a", demands, [previous])
    preview = GroceryFurnishing.resolve("a", demands, [provision(proposed, 350)])
    assert [%{unmet: 300_000}] = initial.rows
    assert [%{unmet: 150_000}] = preview.rows
    assert initial.operation_performed == false and preview.operation_performed == false
    assert chose([chosen, coincidence], chosen.identity) == {:ok, chosen}
    assert proposed.identity.authored_revision != chosen.identity.authored_revision
  end

  defp stage(chart, ordered) do
    sign = &CardRelationings.point(&1, chart)

    %{
      chart: chart,
      center: %{point: sign.(@center), corners: Enum.map(ordered, sign), screen: "a/screen"},
      registration: "a/FOUR",
      path: %{term: "synthetic-term"},
      turn: 0,
      receiving_here: %{center: sign.(TraversalingPurchase.medium()["seat"])}
    }
  end

  defp prepared_clip(chart),
    do: AtRestEmbodiedCob.harbor_clip(stage(chart, @ordered), "toward-here")

  defp line(owner, occasion, revision, text) do
    frame = %{"identity" => owner <> "/frame", "anchor" => %{}, "antecedent" => %{"turn" => 0}}

    draft = %{
      "id" => "provision",
      "text" => text,
      "digest" => FurnishingSurface.digest(text),
      "authored" => %{"descriptor" => %{"id" => owner <> "/provision", "revision" => revision}}
    }

    source = DirectedHarbor.source(frame, "filed", draft, nil, occasion)

    selected =
      DirectedHarbor.fashion(source, %{
        "start" => 1,
        "count" => String.length(text),
        "bearing" => "provision"
      })

    identity = %{
      owner: owner,
      holding: owner <> "/holding",
      pocket: owner <> "/pocket",
      seat_occasion: 1,
      registration: owner <> "/FOUR",
      screen: owner <> "/screen",
      face: "ordered",
      face_revision: "1",
      occurrence: occasion,
      authored_revision: revision
    }

    original =
      if occasion == "stored-selection-2", do: [3.75, 2.2225, 0.75], else: [3.5, 1.815, -0.5]

    %{
      identity: identity,
      source: DirectedHarbor.metadata(source, Map.put(selected, "occasion", occasion)),
      original: original,
      projection: [3.5, 1.815, -0.5]
    }
  end

  defp chose(_, nil), do: :selection_held

  defp chose(candidates, authorized) do
    case Enum.filter(candidates, &(&1.identity == Map.take(authorized, @identity))) do
      [one] -> {:ok, one}
      _ -> :selection_held
    end
  end

  defp provision(line, amount) do
    %{
      owner: line.identity.owner,
      id: "available/tomatoes",
      ingredient: "tomatoes",
      amount: amount,
      unit: "g",
      source: %{
        id: line.source.file["id"],
        revision: line.identity.authored_revision,
        line: line.source.reference
      }
    }
  end
end
