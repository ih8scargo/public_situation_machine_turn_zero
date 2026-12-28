defmodule PublicSituationMachineTurnZero.Architecture.AtRestFoldedSquare do
  @moduledoc "Read-only paired registration of the filed folded Square THROUGH FIVE."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBendingableOne,
    AtRestStagePlate,
    AtRestWobblingSquare,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    EncompassingCards,
    FirstXtLineage,
    FurnishingSurface,
    ProjectioningManifold
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, sub: 2, unit: 1]

  @missing "Signed same-occurrence Wheel → File → directed HEAD and finite receiving face."
  @seat_missing "This ROOMING requires its own directed FIRST and Holding."
  @roundabout 360
  @i_restraint 135

  def bounds, do: [-@roundabout, @roundabout]

  def read(cards, door, degrees)
      when is_binary(door) and is_number(degrees) and abs(degrees) <= @roundabout do
    folded = AtRestWobblingSquare.fold_image([0, 0, 0], "A", 1)
    [_, _, normal] = AtRestBendingableOne.fold("A", 0).basis
    angle = degrees * :math.pi() / 180
    pivot = folded.center

    rotate = fn point, radians ->
      add(pivot, RoomRibbon.rotate(sub(point, pivot), normal, radians))
    end

    native = Enum.map(folded.after, &rotate.(&1, angle))
    tip = Enum.find(folded.reference_marks, &(&1.office == :near_tip)).image
    moved_tip = rotate.(tip, angle)
    screen = AtRestStagePlate.first_touch_monitor()
    five = FurnishingSurface.fifth_projection("A")
    [u, v, _] = screen.faces["A"].basis
    display = Enum.map(native, fn point -> local(point, pivot, u, v) end)

    charts =
      Map.new(~w(A B), fn chart ->
        sign = &CardRelationings.point(&1, chart)

        {chart,
         %{
           pivot: sign.(pivot),
           screen_center: sign.(screen.center),
           screen_basis: screen.faces[chart].basis,
           ordered: Enum.map(native, sign),
           returned: Enum.map(native, &sign.(rotate.(&1, -angle))),
           tip: sign.(moved_tip),
           tip_return: sign.(rotate.(moved_tip, -angle)),
           five: sign.(five.point),
           approach: ClaspedSections.vector(sub(five.point, moved_tip), chart),
           first_stock: first_stock(moved_tip, five.point, chart),
           receiver: nil,
           tail: nil
         }}
      end)

    standing = cards["inaugural_coming_aboard"] || %{}

    owns_first =
      with %{"holding" => holding, "occasion" => occasion} <- standing["firstTouch"],
           true <- standing["phase"] == "confirmed" and standing["evidence"]["door"] == door,
           %{"seatOccasion" => ^occasion} <- FirstXtLineage.issuing_origin(cards, holding) do
        true
      else
        _ -> false
      end

    %{
      door: door,
      source: "AtRestWobblingSquare.fold_image/3 · constitutional:HERE",
      display_source: screen.source,
      five_source: five.source,
      degrees: degrees,
      bounds: bounds(),
      i_restraint: @i_restraint,
      before: folded.after,
      fold_degrees: folded.angle_degrees,
      fixed_axis: normal,
      crease_before: folded.diagonal_b,
      crease_now: Enum.map(folded.diagonal_b, &rotate.(&1, angle)),
      display: display,
      display_tip: local(moved_tip, pivot, u, v),
      display_five: local(five.point, pivot, u, v),
      inverse_residual:
        Enum.zip_with(folded.after, charts["A"].returned, &norm(sub(&1, &2))) |> Enum.max(),
      charts: charts,
      control: arithmetic(),
      relations: paired_relations(),
      motor_cards: EncompassingCards.index(),
      owns_first: owns_first,
      authored_head: standing["firstHead"],
      occasion: FurnishingSurface.ordinary_occasion(cards),
      refused: if(owns_first, do: @missing, else: @seat_missing),
      mounted: nil,
      directed_head: nil,
      directed_restep: nil
    }
  end

  def read(_, _, _), do: nil

  defp local(point, pivot, u, v) do
    offset = sub(point, pivot)
    [dot(offset, u), dot(offset, v)]
  end

  defp arithmetic do
    measures = Computatorium.measures()
    three = measures.footing
    four = measures.contiguous_square

    %{
      three: three,
      four: four,
      sum_of_squares: three * three + four * four,
      five: :math.sqrt(three * three + four * four),
      neighbor_2_3: :math.sqrt(2 * 2 + three * three),
      square_diagonal: :math.sqrt(2)
    }
  end

  defp paired_relations do
    Map.new(~w(A B), fn chart ->
      {chart, CardRelationings.square_office_binding(chart).relations}
    end)
  end

  defp first_stock(from, toward, chart) do
    [[x, y, near], [a, b, rear]] = Computatorium.native_world()["stock"]["cb:glass"]["bounds"]
    distance = norm(sub(toward, from))
    axis = unit(sub(toward, from))

    glass =
      for {name, z} <- [{"NEAR Glass", near}, {"REAR Glass", rear}],
          face = [[x, y, z], [a, y, z], [a, b, z], [x, b, z]],
          %{inside: true, parameter: depth, point: point} <-
            [ProjectioningManifold.finite_incidence(face, from, axis)],
          depth > 0 and depth <= distance do
        %{id: name, depth: depth, point: CardRelationings.point(point, chart)}
      end

    monitor =
      case ProjectioningManifold.monitor_between(from, toward) do
        %{point: point, distance: depth} ->
          [%{id: "Monitor", depth: depth, point: CardRelationings.point(point, chart)}]

        nil ->
          []
      end

    Enum.min_by(glass ++ monitor, & &1.depth, fn -> nil end)
  end
end
