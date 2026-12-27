defmodule PublicSituationMachineTurnZero.Architecture.SeventhPivot do
  @moduledoc "Source-addressed, reversible SEVENTH comparison with fixed SIX and EIGHT."

  alias Decimal, as: D

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestPipeFaces,
    AtRestRibbonRegistration,
    AtRestStationRegistration,
    CardRelationings,
    Computatorium,
    NinthPerch,
    ProjectioningManifold,
    RibbonSection
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @motor "docs/architecture/inspectioning/one-working-machine/motor-witness.json"
  @motor_path Path.expand("../../../" <> @motor, __DIR__)
  @external_resource @motor_path
  @course @motor_path
          |> File.read!()
          |> Jason.decode!(floats: :decimals)
          |> get_in(~w(composition tube course))
          |> Map.new(&{&1["id"], &1})
  @radial [1, 0, 0]
  @tangent [0, 0, 1]
  @tube_radius 0.055
  @comparison_angles [0, 45, 90]
  @precision 48

  def reference do
    ring = AtRestStationRegistration.ring("A")
    stations = Map.new(ring.stations, fn row -> {List.last(row.address), row} end)
    moving = Enum.map(24..28, &stations[&1])
    fixed_six = Enum.map(20..24, &stations[&1])
    fixed_eight = Enum.map(28..32, &stations[&1])
    hinge = stations[24].point
    world = Computatorium.native_world()
    decimals = decimal_read()
    faces = receiving_faces()
    root = NinthPerch.read().groundward

    %{
      source: %{ring: ring.revision, namespace: ring.namespace, motor: @motor},
      comparison_angles: @comparison_angles,
      expressions: %{
        length: "√(.49² + .94² + (−.40)²) = √1.2837",
        head: "C − .15(C − F)/√1.2837",
        x_remainder: "1.34 − .15 × .49/√1.2837 − 1.275",
        raised_26: "1.30 × sin(22.5°)",
        remaining_26: ".50 − 1.30 × sin(22.5°)",
        separate_28: "√2 × 1.30 × sin(45°)"
      },
      remainders: decimals,
      charts:
        Map.new(["A", "B"], fn chart ->
          signed = &CardRelationings.point(&1, chart)
          fixed = fn rows -> Enum.map(rows, &%{&1 | point: signed.(&1.point)}) end

          {chart,
           %{
             hinge: signed.(hinge),
             axes:
               if(chart == "A",
                 do: %{radial: @radial, tangent: @tangent, up: [0, 1, 0]},
                 else: %{radial: @radial, tangent: [0, 1, 0], up: [0, 0, -1]}
               ),
             six: fixed.(fixed_six),
             eight: fixed.(fixed_eight),
             post: Enum.map(world["fixed"]["post"], signed),
             eye: signed.(root.eye),
             ground: signed.(Enum.at(world["fixed"]["zero_one"], 1)),
             table_camera: signed.(Computatorium.registration().optics.invariant_camera),
             frames:
               Enum.map(@comparison_angles, fn angle ->
                 frame(moving, faces, hinge, angle, chart, decimals)
               end)
           }}
        end),
      swept_stock: swept_stock(moving, hinge, world["stock"]),
      return_arc: "cb:tail-return · inherited source, stationary in this comparison",
      fifth_available: "0.01",
      native_face_lock: nil,
      mounted_half: nil,
      effect: :none
    }
  end

  defp decimal_read do
    D.Context.with(%D.Context{precision: @precision}, fn ->
      floor = decimal_point("Gallery Floor")
      cage = decimal_point("CUBICAL Letter Cage")
      mouth = decimal_point("Cage mouth")
      exit = decimal_point("Cage jamb exit")
      delta = Enum.zip_with(cage, floor, &D.sub/2)
      length = delta |> Enum.map(&D.mult(&1, &1)) |> Enum.reduce(D.new(0), &D.add/2) |> D.sqrt()
      distance = D.div("0.15", length)
      head = Enum.zip_with(cage, delta, &D.sub(&1, D.mult(&2, distance)))
      midpoint = Enum.zip_with(mouth, exit, &D.div(D.add(&1, &2), 2))
      native_head = RibbonSection.head(AtRestRibbonRegistration.crossing("A").point, nil)
      actual = native_head["needle"]["point"]
      prime = Enum.zip_with(floor, [Enum.at(delta, 1), hd(delta), List.last(delta)], &D.add/2)
      center = Enum.zip_with(cage, prime, &D.div(D.add(&1, &2), 2))
      reference = List.replace_at(center, 1, D.new("0.40"))
      remainder = D.sub(D.sub(hd(head), 3), "1.275")

      %{
        precision: @precision,
        floor: strings(floor),
        cage: strings(cage),
        delta: strings(delta),
        reciprocal_delta: strings([hd(delta), List.last(delta), D.negate(Enum.at(delta, 1))]),
        length: format(length),
        head: strings(head),
        stored_head: actual,
        mouth: strings(mouth),
        mouth_four: source_face("Cage mouth"),
        mouth_mean: face_mean("Cage mouth"),
        exit: strings(exit),
        exit_four: source_face("Cage jamb exit"),
        midpoint: strings(midpoint),
        head_x_remainder: format(remainder),
        projected_travel_remainder: format(D.div(D.mult(remainder, length), hd(delta))),
        head_residual: norm(sub(actual, Enum.map(head, &D.to_float/1))),
        midpoint_residual: norm(sub(actual, Enum.map(midpoint, &D.to_float/1))),
        reciprocal_head_residual: signed_inverse(actual),
        collar_midpoint: format(D.div(D.add("1.23", "1.32"), 2)),
        nominal_projected_remainder: format(D.sub(3, "2.51")),
        stock_eye_remainder: format(D.sub(3, "1.99")),
        swapped_endpoint: strings(prime),
        support_center: strings(center),
        support_reference: strings(reference),
        opposite_half: strings(Enum.zip_with(reference, center, &D.sub(D.mult(&1, 2), &2))),
        decimal_reversals:
          for(from <- ["0.23", "0.34", "0.45", "0.56"], do: [from, format(D.add(from, "0.09"))]),
        scissors: Enum.map(0..12, &scissors/1)
      }
    end)
  end

  defp scissors(index) do
    a = D.add("0.49", D.mult("0.0375", index))
    b = D.sub("1.43", a)
    square = D.add(D.add(D.mult(a, a), D.mult(b, b)), "0.16")

    %{
      station: 20 + index,
      reciprocal: 32 - index,
      from_here: format(a),
      from_across: format(b),
      length: format(D.sqrt(square))
    }
  end

  defp frame(moving, faces, hinge, angle, chart, decimals) do
    rotate = &rotate(&1, hinge, @radial, angle)
    signed = &CardRelationings.point(&1, chart)
    signed_hinge = signed.(hinge)

    rows =
      Enum.map(moving, fn source ->
        raised = rotate.(source.point)
        original = signed.(source.point)
        peer = rotate(original, signed_hinge, @radial, angle)
        returned = rotate(peer, signed_hinge, @radial, -angle)

        %{
          address: source.address,
          id: source.id,
          original: original,
          raised: signed.(raised),
          signed_direct: peer,
          returned: returned,
          closure: norm(sub(returned, original)),
          commute: norm(sub(peer, signed.(raised)))
        }
      end)

    [hinge_row, _, middle, _, last] = rows
    p = floats(decimals.support_center)
    q = floats(decimals.support_reference)
    opposite = floats(decimals.opposite_half)
    [moved_p, moved_q, moved_other] = Enum.map([p, q, opposite], rotate)
    [p_signed, q_signed, other_signed] = Enum.map([moved_p, moved_q, moved_other], signed)
    tangent = RoomRibbon.rotate(@tangent, @radial, radians(angle))
    a28 = List.last(moving).point
    b28 = rotate.(a28)
    [x28, _, z28] = a28
    fixed_tangent = unit([z28 + 3, 0, 3 - x28])
    raised_tangent = RoomRibbon.rotate(fixed_tangent, @radial, radians(angle))
    direction = &sub(signed.(&1), signed.([0, 0, 0]))
    nearest = faces |> Enum.map(&distance_to_face(moved_p, &1)) |> Enum.min_by(& &1.distance)

    %{
      angle: angle,
      stations: rows,
      hinge_residual: norm(sub(hinge_row.raised, hinge_row.original)),
      tangent_departure: norm(sub(tangent, @tangent)),
      passage_24: if(angle == 0, do: :original_comparison, else: :tangent_miss),
      tangent_28: %{
        fixed: direction.(fixed_tangent),
        raised: direction.(raised_tangent),
        separation: norm(sub(fixed_tangent, raised_tangent))
      },
      passage_28: if(angle == 0, do: :original_comparison, else: :separated),
      common_face: nil,
      endpoint_28_separation: norm(sub(last.raised, last.original)),
      sweep_28_arc_length: abs(radians(angle)) * norm(cross(@radial, sub(a28, hinge))),
      tangent_control_28: signed.(rotate(a28, hinge, @tangent, angle)),
      rise_26: native_rise(middle, chart),
      first_fixed_face: Map.put(nearest, :point, signed.(nearest.point)),
      moving_end_native: b28,
      half: %{
        trial: p_signed,
        reference: q_signed,
        opposite: other_signed,
        vector: sub(p_signed, q_signed),
        opposite_vector: sub(other_signed, q_signed),
        separation: norm(sub(other_signed, p_signed)),
        inverse: signed.(rotate(moved_p, hinge, @radial, -angle)),
        original: signed.(p),
        inverse_residual: norm(sub(rotate(moved_p, hinge, @radial, -angle), p))
      },
      receiver: nil
    }
  end

  defp native_rise(row, chart) do
    original = CardRelationings.native_point(row.original, chart)
    raised = CardRelationings.native_point(row.raised, chart)
    rise = Enum.at(raised, 1) - Enum.at(original, 1)
    %{value: rise, remainder: 0.5 - rise}
  end

  defp receiving_faces do
    for sector <- 0..7 do
      AtRestPipeFaces.occurrence("cb:yt-pipe/cell/28/#{sector}/face/2")
    end
  end

  defp distance_to_face(p, %{id: id, corners: [a | _] = corners} = face) do
    %{basis: [_, _, normal]} = AtRestPipeFaces.native_frame(face)

    nearest =
      case ProjectioningManifold.finite_incidence(corners, p, normal) do
        %{inside: true, point: projection} ->
          projection

        _ ->
          corners
          |> Enum.zip(tl(corners) ++ [a])
          |> Enum.map(fn {from, to} -> closest(p, from, to) end)
          |> Enum.min_by(&norm(sub(p, &1)))
      end

    %{address: id, point: nearest, distance: norm(sub(p, nearest))}
  end

  defp closest(p, from, to) do
    vector = sub(to, from)
    portion = min(1, max(0, dot(sub(p, from), vector) / dot(vector, vector)))
    add(from, scale(vector, portion))
  end

  defp swept_stock(rows, hinge, stock) do
    arc =
      for row <- rows, angle <- [0, 90] do
        rotate(row.point, hinge, @radial, angle)
      end

    # The native chord z offsets from 24 are nonnegative and the source y is shared.
    # The radial sweep y and z are monotone between the two comparison ends.
    dimensions = Enum.zip_with(arc, & &1)
    low = Enum.map(dimensions, &(Enum.min(&1) - @tube_radius))
    high = Enum.map(dimensions, &(Enum.max(&1) + @tube_radius))

    %{
      source: "Computatorium.native_world/0#/stock · cb:yt-pipe outer radius .055",
      envelope: [low, high],
      comparison_radius: @tube_radius,
      local_bounds:
        Enum.map(Enum.sort(stock), fn {name, %{"bounds" => [other_low, other_high]}} ->
          axis_gaps =
            Enum.zip([low, high, other_low, other_high])
            |> Enum.map(fn {a, b, c, d} -> max(a - d, c - b) end)

          gap = Enum.max(axis_gaps)

          %{
            stock: name,
            signed_axis_clearance: gap,
            result: if(gap > 0, do: :clear, else: :overlap_unresolved)
          }
        end),
      occupied_passage: nil
    }
  end

  defp rotate(point, hinge, axis, angle) do
    add(hinge, RoomRibbon.rotate(sub(point, hinge), axis, radians(angle)))
  end

  defp radians(degrees), do: -degrees * :math.pi() / 180

  defp signed_inverse(point) do
    norm(sub(point, point |> CardRelationings.point("B") |> CardRelationings.native_point("B")))
  end

  defp face_mean(id) do
    @course[id]["vertices"]
    |> Enum.map(fn point -> Enum.map(point, &D.new/1) end)
    |> Enum.zip_with(fn axis -> axis |> Enum.reduce(D.new(0), &D.add/2) |> D.div(4) end)
    |> strings()
  end

  defp source_face(id), do: Enum.map(@course[id]["vertices"], &strings/1)
  defp decimal_point(id), do: Enum.map(@course[id]["point"], &D.new/1)
  defp floats(list), do: Enum.map(list, &(&1 |> D.new() |> D.to_float()))
  defp strings(list), do: Enum.map(list, &format/1)
  defp format(value), do: D.to_string(D.new(value), :normal)
end
