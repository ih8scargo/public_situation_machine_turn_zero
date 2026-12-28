defmodule PublicSituationMachineTurnZero.Architecture.AtRestGalleryFraming do
  @moduledoc "Owner-local reversible two-Pocketing framing for the surveyed Gallery Doors."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBodilyReadiness,
    AtRestStagePlate,
    AtRestStanchion,
    CardRelationings,
    ClaspedSections,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @ceiling 1.75
  @epsilon 1.0e-9
  @up [0, 1, 0]
  @default %{
    "arrangement" => "within",
    "rule" => "both",
    "ceiling" => 1.75,
    "opening" => 1.85,
    "first" => %{"across" => 0, "up" => 0, "depth" => 0, "foot" => 1.70},
    "second" => %{"across" => 0, "up" => 0, "depth" => 0, "foot" => 1.72}
  }

  def read(cards, holding, gallery, params) when is_binary(holding) do
    touch = get_in(cards, ~w(inaugural_coming_aboard firstTouch))
    phase = params["view"]
    chart = params["chart"]

    with nil <- get_in(cards, ~w(inaugural_coming_aboard firstTouchRelease)),
         %{"holding" => ^holding, "occasion" => occasion} <- touch,
         ^holding <- params["holding"],
         ^occasion <- params["occasion"],
         true <- chart in ~w(A B),
         true <- phase in ~w(current succeeding),
         %{} <- gallery,
         {:ok, draft} <- draft(params["draft"]) do
      {:ok, frame(cards, touch, chart, gallery, draft, phase)}
    else
      {:error, _} = error -> error
      _ -> {:error, "Recover the current owner’s signed Door, Holding and original FIRST TOUCH."}
    end
  end

  def read(_, _, _, _), do: {:error, "Recover the current owner’s signed Door and Holding."}

  defp draft(nil), do: {:ok, @default}

  defp draft(
         %{
           "arrangement" => a,
           "rule" => r,
           "ceiling" => c,
           "opening" => o,
           "first" => first,
           "second" => second
         } = value
       )
       when a in ~w(within alongside) and r in ~w(first both) and
              is_number(c) and c >= 0 and c <= 3 and is_number(o) and o >= 0 and o <= 3 do
    if valid_pocket?(first) and valid_pocket?(second) do
      {:ok, value}
    else
      {:error,
       "Keep each Pocketing offset within ONE and each Footing elevation between ZERO and THREE."}
    end
  end

  defp draft(_),
    do: {:error, "Choose a documented PRETEND arrangement, closure rule and bounded elevations."}

  defp valid_pocket?(%{"across" => x, "up" => y, "depth" => z, "foot" => f}),
    do:
      Enum.all?([x, y, z], &(is_number(&1) and abs(&1) <= 1)) and is_number(f) and f >= 0 and
        f <= 3

  defp valid_pocket?(_), do: false

  defp frame(cards, touch, chart, g, draft, view) do
    [orig_first, orig_second] = g.pockets
    [u, v, n] = orig_first.basis
    sign = &CardRelationings.point(&1, chart)
    vector = &ClaspedSections.vector(&1, chart)
    first = pocket(g.door, orig_first, orig_first.center, draft["first"], 1, sign)
    within = draft["arrangement"] == "within"
    second_size = if within, do: 0.5, else: 1
    first_radius = norm(sub(Enum.at(orig_first.footprint, 1), hd(orig_first.footprint))) / 2
    second_radius = norm(sub(Enum.at(orig_second.footprint, 1), hd(orig_second.footprint))) / 2
    offset = if within, do: 0, else: first_radius + second_radius + 0.05
    second_origin = add(first.native_center, scale(u, offset))
    second = pocket(g.door, orig_second, second_origin, draft["second"], second_size, sign)
    closure = closure([first, second], draft["ceiling"], draft["rule"], sign)
    opening = opening([first, second], draft, sign)
    pose = AtRestStagePlate.standing_cob(cards, "A")

    [a, b] =
      Enum.map([first, second], &Map.drop(&1, [:native_center, :native_outline, :native_footing]))

    frame_axes = Enum.map([u, v, n], vector)
    square = g.own_aperture.charts["A"].four
    {:ok, bodily} = AtRestBodilyReadiness.read(touch, chart, nil, "zero")

    %{
      door: g.door,
      source: g.door_source,
      owner: "Current signed owner",
      occasion: touch["occasion"],
      chart: chart,
      view: view,
      draft: draft,
      bearing: g.selected_plan.entered_azimuth,
      local_seat: sign.(g.pivot),
      eye: sign.(g.regarding.eye),
      camera_target: sign.(g.regarding.toward),
      native_receiver: Enum.map(square, sign),
      fixed_stanchion: AtRestStanchion.reference_line(chart),
      fixed_axis: vector.(@up),
      axes: frame_axes,
      pivot_degrees: g.degrees,
      inverse_degrees: g.inverse_degrees,
      pivot_inverse: g.post_inverse_residual,
      inverse: %{
        first: a.original,
        second: b.original,
        stanchion: AtRestStanchion.reference_line(chart)
      },
      diagonal: diagonal(orig_first, orig_second, vector),
      first: a,
      second: b,
      relation: relation(first, second, [u, v, n], within),
      closure: Map.delete(closure, :native_mark),
      opening: Map.drop(opening, [:native_lines, :native_footings]),
      mark: %{
        source: pose.source,
        prepared: sign.(pose.tip),
        actual: if(pose.pointer_elected, do: sign.(pose.tip))
      },
      readiness: bodily.ready,
      midpoint: midpoint(bodily.body.pitch_difference),
      first_refusal:
        "A loaded or acquired Footing needs this Door’s signed receiving Square, two supported native Footings and one owner-local occurrence.",
      material: nil,
      render: %{
        outlines:
          if(view == "current",
            do: [first.native_outline, second.native_outline],
            else: opening.native_lines
          ),
        parent: [first.native_outline, second.native_outline],
        feet:
          if(view == "current",
            do: [first.native_footing, second.native_footing],
            else: opening.native_footings
          ),
        mark: closure.native_mark,
        next: List.last(opening.native_lines) |> Enum.reduce([0, 0, 0], &add/2) |> scale(0.25),
        source: [orig_first.footprint, orig_second.footprint]
      }
    }
  end

  defp pocket(door, original, origin, change, size, sign) do
    [u, v, n] = original.basis

    center =
      origin
      |> add(scale(u, change["across"]))
      |> add(scale(v, change["up"]))
      |> add(scale(n, change["depth"]))

    outline = Enum.map(original.footprint, &add(center, scale(sub(&1, original.center), size)))
    [x, _, z] = center
    foot = [x, change["foot"], z]
    radius = 0.025

    ring =
      for k <- 0..12,
          do:
            add(foot, [
              radius * :math.cos(k * :math.pi() / 6),
              0,
              radius * :math.sin(k * :math.pi() / 6)
            ])

    %{
      id: door <> "/PRETEND/Pocketing/" <> Integer.to_string(original.ordinal),
      source: original.antecedent,
      native_center: center,
      native_outline: outline,
      native_footing: ring,
      center: sign.(center),
      outline: Enum.map(outline, sign),
      original: Enum.map(original.footprint, sign),
      footprint: %{
        corners: Enum.map(ring, sign),
        point: sign.(foot),
        elevation: change["foot"],
        radius: radius,
        actual: nil
      },
      aperture_scale: size
    }
  end

  defp relation(first, second, [u, v, n], within) do
    [a, b] =
      Enum.map([first, second], fn item ->
        Enum.map([u, v], fn axis ->
          Enum.min_max(Enum.map(item.native_outline, &dot(&1, axis)))
        end)
      end)

    margins = Enum.zip_with(a, b, fn {a0, a1}, {b0, b1} -> min(b0 - a0, a1 - b1) end)
    overlap = Enum.zip_with(a, b, fn {a0, a1}, {b0, b1} -> min(a1, b1) - max(a0, b0) end)
    depth = dot(sub(second.native_center, first.native_center), n)

    %{
      arrangement: if(within, do: "WITHIN", else: "ALONGSIDE WITH"),
      margin: margins,
      separation: Enum.map(overlap, &(-&1)),
      depth: depth,
      enclosed: abs(depth) < @epsilon and Enum.all?(margins, &(&1 >= -@epsilon)),
      common_edge:
        abs(depth) < @epsilon and Enum.any?(overlap, &(abs(&1) < @epsilon)) and
          Enum.all?(overlap, &(&1 >= -@epsilon)),
      projected_overlap: Enum.all?(overlap, &(&1 > @epsilon)),
      loaded_interference: nil
    }
  end

  defp closure([first, second], ceiling, rule, sign) do
    a = ceiling - first.footprint.elevation
    b = ceiling - second.footprint.elevation
    arrived = [a <= @epsilon, b <= @epsilon]
    ready = if rule == "both", do: Enum.all?(arrived), else: Enum.any?(arrived)

    priority =
      cond do
        abs(a - b) < @epsilon -> "TOGETHER"
        a < b -> "ONE first"
        true -> "TWO first"
      end

    {target, mark_basis} =
      case {priority, rule} do
        {"TOGETHER", _} ->
          {scale(add(first.native_center, second.native_center), 0.5),
           "midpoint of simultaneous Footings"}

        {"ONE first", "first"} ->
          {first.native_center, "Footing ONE, first arrival"}

        {"ONE first", "both"} ->
          {second.native_center, "Footing TWO, joint condition"}

        {"TWO first", "first"} ->
          {second.native_center, "Footing TWO, first arrival"}

        {"TWO first", "both"} ->
          {first.native_center, "Footing ONE, joint condition"}
      end

    [x, _, z] = target
    prospective = [x, ceiling, z]

    %{
      elevation: ceiling,
      invariant_ceiling: @ceiling,
      distances: [a, b],
      reached: arrived,
      rule: rule,
      order: priority,
      ready: ready,
      prospective: sign.(prospective),
      mark_basis: mark_basis,
      displayed: if(ready, do: sign.(prospective)),
      native_mark: if(ready, do: prospective),
      actual_closure: nil
    }
  end

  defp opening(pockets, draft, sign) do
    gap = draft["opening"] - draft["ceiling"]

    lines =
      Enum.map(pockets, fn item -> Enum.map(item.native_outline, &add(&1, scale(@up, gap))) end)

    feet =
      Enum.map(pockets, fn item -> Enum.map(item.native_footing, &add(&1, scale(@up, gap))) end)

    %{
      elevation: draft["opening"],
      gap: gap,
      inverse: -gap,
      next_centers: Enum.map(pockets, &sign.(add(&1.native_center, scale(@up, gap)))),
      parents: Enum.map(pockets, & &1.id),
      native_lines: lines,
      native_footings: feet,
      preceding_purchase: nil,
      actual_stitching: nil
    }
  end

  defp diagonal(first, second, vector) do
    [u, v, _] = first.basis
    measured = sub(second.center, first.center)
    %{"corners" => [a, b | _]} = ProjectioningManifold.reliable()["here"]
    extent = norm(sub(b, a)) / 4
    delta = scale(unit(add(u, v)), extent)

    %{
      source: "Native HERE Square quarter-side, signed equal legs in the surveyed Pocket basis",
      one: extent,
      leg: extent / :math.sqrt(2),
      measured: vector.(measured),
      proposal: vector.(delta),
      controls:
        Enum.map(
          [{"omitted", 0}, {"signed", 1}, {"reversed", -1}, {"doubled", 2}],
          fn {kind, amount} ->
            %{kind: kind, residual: vector.(sub(measured, scale(delta, amount)))}
          end
        ),
      inverse: vector.(scale(delta, -1)),
      fitted: nil
    }
  end

  defp midpoint(pitch_difference) do
    radial = pitch_difference * 10

    %{
      center: 1.275,
      below: 1.270 + radial,
      above: 1.280 - radial,
      original_difference: pitch_difference,
      trial_each: radial,
      remaining_here: 1.275 - (1.270 + radial),
      remaining_across: 1.275 - (1.280 - radial),
      remaining_total: 0.010 - 2 * radial,
      printed_each: 0.000011270560,
      ceiling_seam: [1.230, 1.250, 1.270],
      purchase_seam: [1.255, 1.275, 1.295],
      seam_overlap: 0.015,
      cent_range: [1.270, 1.280],
      physical_fit: nil
    }
  end
end
