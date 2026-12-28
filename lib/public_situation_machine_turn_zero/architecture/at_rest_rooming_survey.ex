defmodule PublicSituationMachineTurnZero.Architecture.AtRestRoomingSurvey do
  @moduledoc "Signed surveyed ROOMING readback and source-local Pocketing availability."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestGroundwardReciprocal,
    AtRestQuadrangling,
    CardRelationings,
    InauguralComingAboard,
    ProjectioningManifold
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, sub: 2]

  def opening(door) do
    case InauguralComingAboard.pockets(door) do
      [%{"key" => key} | _] -> %{door: door, receiver: key}
      [] -> nil
    end
  end

  def read(%{door: door, plan: plan, selected_plan: row} = gallery) do
    first = opening(door)
    [one, two] = gallery.pockets
    displacement = sub(two.center, one.center)
    source_normal = List.last(one.basis)

    {a, b} =
      {interval(one.footprint, one.center, source_normal),
       interval(two.footprint, one.center, source_normal)}

    native_pair = Enum.map(InauguralComingAboard.pockets(door), & &1["key"])

    reciprocal =
      if door in ~w(ROOMING/01 ROOMING/05), do: AtRestGroundwardReciprocal.roomings(plan)

    %{
      door: door,
      source: plan.source,
      door_height_trial: AtRestGroundwardReciprocal.door_height_trial(plan, door),
      reciprocal: reciprocal,
      scissoring: reciprocal && AtRestGroundwardReciprocal.scissoring(reciprocal.adjustments),
      opening: first,
      native_receivers: native_pair,
      survey: %{
        from_h: row.entered_azimuth,
        from_m: row.centered_azimuth,
        door_distance: row.door_distance,
        shell_distance: row.cut.distance,
        first: gallery.first,
        threshold: gallery.threshold,
        center: row.door_center
      },
      pair: %{
        qualification: if(first, do: :filed_prepared_pair, else: :transported_comparison),
        from_source: one.antecedent,
        toward_source: two.antecedent,
        displacement: displacement,
        face_clearance: max(elem(a, 0), elem(b, 0)) - min(elem(a, 1), elem(b, 1)),
        opening_margins: [one.pretend.opening_margins, two.pretend.opening_margins],
        shell_margins: [one.shell_margin, two.shell_margin],
        support: nil,
        next_receiver: Enum.at(native_pair, 1),
        further_receiver: Enum.at(native_pair, 2)
      },
      charts: Map.new(~w(A B), &{&1, re_reference(gallery, one, two, &1)}),
      repinning: %{
        qualification: :unregistered,
        originating_pin: nil,
        prepared: Map.new(~w(A B), &{&1, prepared_pin(&1)}),
        receiving_face: nil,
        support: nil,
        trigger:
          "Present the exact terminal XT→YT receipt P for this owner, ROOMING, Pocketing and TURN.",
        evidence:
          "Use its signed occurrence through the moving U13 axis, 135° and remaining 45°, then qualify the finite HERE face and inverse."
      }
    }
  end

  defp prepared_pin(chart) do
    square = AtRestQuadrangling.comparison(chart)

    [{_, _}, {_, terminal}, {origin, toward}, {_, _}] =
      Enum.zip(square.circuit, tl(square.circuit))

    %{normal: normal} = ProjectioningManifold.finite_basis(square.flat)
    cut = ProjectioningManifold.finite_incidence(square.flat, sub(terminal, normal), normal)

    %{
      source: "AtRestQuadrangling.comparison/1 · common FOUR",
      circuit: square.circuit,
      legs: square.legs,
      owning_occurrence: nil,
      trial_terminal: terminal,
      trial_origin: origin,
      normal: normal,
      uv: cut.uv,
      direction: sub(toward, origin),
      inverse: Enum.reverse(square.circuit),
      residual: norm(sub(origin, terminal))
    }
  end

  defp interval(points, origin, normal) do
    points
    |> Enum.map(&dot(sub(&1, origin), normal))
    |> Enum.min_max()
  end

  defp re_reference(gallery, one, two, chart) do
    sign = &CardRelationings.point(&1, chart)
    vector = &sub(sign.(&1), sign.([0, 0, 0]))
    angle = gallery.degrees * :math.pi() / 180

    unrotate = fn point ->
      add(
        gallery.pivot,
        RoomRibbon.rotate(sub(point, gallery.pivot), gallery.signed_axis, -angle)
      )
    end

    preceding = unrotate.(one.center)
    local_displacement = sub(two.center, one.center)
    recovered_parent = sub(two.center, local_displacement)
    recovered_origin = unrotate.(recovered_parent)
    wrong_order = sub(unrotate.(two.center), local_displacement)

    %{
      seat: sign.(gallery.pivot),
      parent_degrees: gallery.degrees,
      parent_axis: vector.(gallery.signed_axis),
      parent_inverse_degrees: gallery.inverse_degrees,
      parent_offset: vector.(sub(one.center, preceding)),
      local_offset: vector.(local_displacement),
      forward: Enum.map([preceding, one.center, two.center], sign),
      inverse: Enum.map([two.center, recovered_parent, recovered_origin], sign),
      inverse_residual: norm(sub(recovered_origin, preceding)),
      wrong_order_inverse: sign.(wrong_order),
      wrong_order_residual: norm(sub(wrong_order, preceding)),
      first_threshold_center:
        Enum.map([gallery.first, gallery.threshold, gallery.selected_plan.door_center], sign),
      eye: gallery.plan.charts[chart].eye,
      camera: gallery.plan.charts[chart].camera
    }
  end
end
