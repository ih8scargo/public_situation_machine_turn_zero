defmodule PublicSituationMachineTurnZero.Architecture.AtRestForeEdge do
  @moduledoc "Source-bound FORE EDGE projection and original signed Screen comparisons for ordinary Harbor."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestAxleRegarding,
    AtRestStationRegistration,
    CardRelationings,
    ClaspedSections,
    ProjectioningManifold
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @edge "square-axle/fore-edge"
  @source "lawful-relationings.json#/foot/comparison"
  @pretend "fore-edge-raising"
  @left "screen-left-unit-remainder"

  def read(chart, scope, face) do
    stock = AtRestAxleRegarding.foot_restinging(chart)
    course = ClaspedSections.r58_along_axle(chart)
    projection = project(stock, chart, scope, @edge, 90)
    screen = screen_comparison(face, chart, scope)

    %{
      stock: stock,
      historical_r58: course,
      projection: projection,
      screen: screen,
      framing: %{
        foot_station: foot_station(chart),
        appointed_twelve: %{
          source: "CR-197 · THREE OVER ACROSS FOUR through registered SEVENTH",
          role: :bilateral_at_rest_relations,
          actual_join: nil
        },
        distinct_from_acquired_turn: true
      },
      datums: [
        %{
          id: @edge,
          label: "FORE EDGE FROM TURN ZERO",
          point: hd(stock.fore_edge.forward),
          source: stock.source,
          revision: stock.revision,
          corners: stock.faces.upper.corners
        },
        %{
          id: @pretend,
          label: "FORE EDGE · +90° PRETEND",
          point: Enum.at(projection.raised, 3),
          source: stock.source,
          revision: stock.revision,
          variation: projection
        },
        %{
          id: @left,
          label: "Screen LEFT · prepared unit remainder",
          point: screen.comparison,
          source: @source,
          variation: screen
        }
      ]
    }
  end

  @doc "Apply the appointed reference pivot to the original edge. Other directions refuse."
  def project(
        %{fore_edge: %{id: @edge} = edge, dimensions: [width, top, _]} = stock,
        chart,
        scope,
        @edge,
        90
      ) do
    [a, b] = edge.forward
    origin = a
    axis = edge.axis
    flat = ClaspedSections.vector([0, 0, -1], chart)
    original = [a, b, add(b, flat), add(a, flat)]

    turn = fn point, degrees ->
      add(origin, RoomRibbon.rotate(sub(point, origin), axis, degrees * :math.pi() / 180))
    end

    raised = Enum.map(original, &turn.(&1, 90))
    returned = Enum.map(raised, &turn.(&1, -90))

    %{
      source: stock.source,
      revision: stock.revision,
      edge: @edge,
      turn: edge.turn,
      degrees: 90,
      return_degrees: -90,
      axis: axis,
      width: width,
      extent: 1,
      phase: :pretend,
      original: original,
      raised: raised,
      inverted: returned,
      return: original,
      inverse_residual: Enum.max(Enum.zip_with(original, returned, &norm(sub(&1, &2)))),
      stock_interval: [0, top],
      mixing_interval: [top, 1],
      cut_lines:
        Enum.map([0, top, 1], fn t ->
          [a, b] |> Enum.map(&(&1 |> add(scale(flat, t)) |> turn.(90)))
        end),
      actual_mechanical_hinge: nil,
      actual_occupied_passage: nil,
      out_reading:
        AtRestStationRegistration.out_read(scope, chart, :fore_edge_projection, original, raised)
    }
  end

  def project(%{fore_edge: edge}, chart, scope, _, _) do
    AtRestStationRegistration.held_read(
      scope,
      chart,
      :fore_edge_projection,
      edge.forward,
      "The signed +90 degree PRETEND read requires the ordered TURN ZERO FORE EDGE."
    )
  end

  defp screen_comparison(%{center: center, corners: corners, basis: [right, _, _]}, chart, scope) do
    [origin, end_point] = diagonal = CardRelationings.source()["foot"]["comparison"]
    unit_step = unit(sub(end_point, origin))
    remainder = -List.last(end_point)
    left = scale(right, -1)
    comparison = add(center, scale(left, remainder))

    %{
      source: @source,
      original_diagonal: Enum.map(diagonal, &CardRelationings.point(&1, chart)),
      original_direction: ClaspedSections.vector(unit_step, chart),
      axial_comparison: ProjectioningManifold.one_tenth(),
      unit_remainder: remainder,
      arithmetic_reference: %{axis: "native A Z", zero: 0},
      screen: scope.screen,
      own_center: center,
      ordered_four: corners,
      signed_screen_left: left,
      comparison: comparison,
      signed_offset: sub(comparison, center),
      actual_authored_material_point: nil,
      actual_authored_material_datum: nil,
      actual_left_offset: nil,
      phase: :prepared_comparison,
      out_reading:
        AtRestStationRegistration.out_read(scope, chart, :left_comparison, [center], [comparison])
    }
  end

  defp foot_station(chart) do
    foot = CardRelationings.source()["foot"]["coil"]

    %{
      source: "lawful-relationings.json#/foot/coil",
      address: foot["section"],
      station: foot["station"],
      phase: foot["phase"],
      index: foot["index"],
      point: CardRelationings.point(foot["contact"], chart),
      corners: Enum.map(foot["platform"], &CardRelationings.point(&1, chart)),
      mounted: nil
    }
  end
end
