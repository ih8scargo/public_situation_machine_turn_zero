# Load with the isolated native fixture. Supply the two authenticated card
# snapshots from its own independent owner courses and the shared fixture Holding.
defmodule WharfEighthRead do
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestConjoint,
    AtRestHarbor,
    AtRestScene,
    BoundedStageOne,
    CardRelationings,
    Computatorium,
    EmbodiedRegarding,
    HelicalNext,
    NinthPerch,
    ProjectioningManifold,
    ResoundingReadiness,
    TheatreStanding,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [sub: 2, dot: 2, norm: 1, unit: 1]

  def read(a, b, holding) do
    scene = AtRestScene.read()
    sources = Map.new(scene.things, &{&1.id, &1})
    perch = NinthPerch.read()
    roof_reference = Computatorium.ninth_join()
    shell = HelicalNext.reference()

    basis =
      Map.put(
        shell,
        :conjoint_references,
        AtRestConjoint.reference_reads(shell.roundabout, perch)
      )

    native = fn cards, chart ->
      turn = get_in(TheatreStanding.current_turn(cards), ["index"]) || 0

      context =
        BoundedStageOne.context(
          "isolated",
          scene.geometry_revision,
          holding,
          %{turn: turn},
          cards
        )

      packet =
        AtRestConjoint.read(cards, sources, chart, %{folder: nil, file: nil}, basis, context)

      layer = packet.placed_inscriptions
      axes = axes(chart)
      legs = Enum.filter(layer.particular, &String.ends_with?(&1.id, "-leg"))
      true = length(legs) == 4

      %{
        turn: turn,
        starting_body: layer.inaugural_points,
        chart: chart,
        axes: axes,
        placed_four: Enum.map(legs, &measured_row(&1, axes)),
        fixed_TO:
          Enum.map(
            layer.fixed,
            &Map.take(&1, [:id, :inscription, :source, :points, :standing, :measure])
          )
      }
    end

    structural = AtRestHarbor.read(sources).harbor
    openings = perch.aperture ++ [perch.eighth]

    proofs =
      Map.new(~w(A B), fn chart ->
        sign = &CardRelationings.point(&1, chart)
        signed_path = &Enum.map(&1, sign)
        directions = axes(chart)
        issue = AtRestHarbor.issuing_reference(sources, chart)
        r59 = structural.r59

        view =
          for {name, ray} <- perch.optics, into: %{} do
            {name,
             %{
               course: measured(signed_path.([ray.from, ray.toward]), directions, chart),
               through: ray.through,
               hits:
                 Enum.map(ray.hits, fn result ->
                   if result, do: Map.update!(result, :point, sign)
                 end)
             }}
          end

        body = EmbodiedRegarding.read(0, "monitorPlane", nil, chart)
        cup = sign.(TraversalingPurchase.medium()["soundCup"])

        [first, last] =
          Enum.map([List.first(shell.stations), List.last(shell.stations)], & &1.point)

        true = structural.four.center.inside
        false = structural.four.off_face.inside
        nil = issue.fitted_contact

        {chart,
         %{
           axes: directions,
           wall: %{
             outward_index_order: measured(signed_path.(r59), directions, chart),
             toward_purchasing: measured(issue.prepared_route, directions, chart),
             signed_read: issue
           },
           eighth: %{
             opening: sign.(roof_reference.opening),
             finite_polygon: signed_path.(perch.eighth),
             ordered_perch_sections: Enum.map(openings, signed_path)
           },
           ninth: %{
             inherited_down:
               measured(signed_path.(roof_reference.down_for_regarding), directions, chart),
             native_rail_down:
               measured(
                 signed_path.([
                   NinthPerch.reciprocal_regard().from,
                   NinthPerch.reciprocal_regard().toward
                 ]),
                 directions,
                 chart
               ),
             finite_flat: signed_path.(perch.readable.corners),
             optical_trials: view,
             shell_inherited_first_last: signed_path.([first, last]),
             elected_shell_target: nil
           },
           re_cupping: %{
             based_on: "TraversalingPurchase.medium/0 and EmbodiedRegarding.read/4",
             behind_seat: measured([body["seat"], cup], directions, chart),
             body: Map.take(body, ~w(seat sacral eye light)),
             elected_bearing_to_receiver: nil
           }
         }}
      end)

    a_native = native.(a, "A")
    b_native = native.(b, "A")
    b_chart = native.(b, "B")

    true =
      Enum.zip(b_native.placed_four, b_chart.placed_four)
      |> Enum.all?(fn {p, q} ->
        max_distance(p.points, Enum.map(q.points, &CardRelationings.native_point(&1, "B"))) <
          1.0e-9
      end)

    %{
      carrier_scope:
        "Two independently constituted native owner card courses, with B displayed in its own comparison chart",
      a: a_native,
      b_native: b_native,
      b_chart: b_chart,
      geometric_reference_charts: proofs,
      cupping_retained_a: ResoundingReadiness.cupping(a, a_native.turn).retained,
      cupping_retained_b: ResoundingReadiness.cupping(b, b_native.turn).retained,
      controls: %{
        wall_off_face: %{inside: structural.four.off_face.inside, uv: structural.four.off_face.uv},
        perpendicular_face_parallel:
          ProjectioningManifold.incidence(perch.eighth, roof_reference.perch, [1, 0, 0]) == nil,
        independent_physical_join: nil
      }
    }
  end

  defp axes(chart) do
    o = CardRelationings.point([0, 0, 0], chart)
    direction = &sub(CardRelationings.point(&1, chart), o)
    %{lateral: direction.([1, 0, 0]), up: direction.([0, 1, 0]), seat_out: direction.([0, 0, 1])}
  end

  defp measured_row(row, axes), do: Map.merge(row, measured(row.points, axes, row.chart))

  defp measured([from | _] = points, axes, chart) do
    toward = List.last(points)
    delta = sub(toward, from)

    %{
      points: points,
      from: from,
      toward: toward,
      signed_delta: delta,
      unit_axis: unit(delta),
      up_u: dot(delta, axes.up),
      seat_out_u: dot(delta, axes.seat_out),
      lateral_u: dot(delta, axes.lateral),
      chord_u: norm(delta),
      developed_polyline_u:
        Enum.sum_by(Enum.chunk_every(points, 2, 1, :discard), fn [a, b] -> norm(sub(b, a)) end),
      inverse_error_u:
        max_distance(
          points,
          Enum.map(points, fn pt ->
            CardRelationings.point(CardRelationings.native_point(pt, chart), chart)
          end)
        )
    }
  end

  defp max_distance(a, b), do: Enum.zip_with(a, b, &norm(sub(&1, &2))) |> Enum.max()
end
