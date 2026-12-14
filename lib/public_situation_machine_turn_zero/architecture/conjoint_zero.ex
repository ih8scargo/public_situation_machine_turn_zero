defmodule PublicSituationMachineTurnZero.Architecture.ConjointZero do
  @moduledoc "Source-bound bodily, optical and discrete comparisons for the two ZERO offices."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    Computatorium,
    FurnishingSurface,
    ProjectioningManifold,
    RibbonSection
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @authority "7953d0b8385b65b36c61ff1910e95ed0fc9b1429"
  @pretend 45
  @seventh 35.264389683

  def cushion_probe(air, medium) do
    [[left, _, far], [right, top, near]] = air["cushionTrial"]
    foot = medium["groundward"]
    sacral = medium["sacral"]

    points = [medium["hips"]["left"], medium["hips"]["right"], sacral]
    outlines = Enum.map(points, fn [x, _, z] -> [x, top, z] end)
    [a, b, c] = outlines
    orientation = unit(cross(sub(b, a), sub(c, a)))
    direction = sub(sacral, foot)
    penetration = (top - Enum.at(foot, 1)) / Enum.at(direction, 1)
    point = add(foot, scale(direction, penetration))

    margins =
      outlines
      |> Enum.zip(tl(outlines) ++ [a])
      |> Enum.map(fn {from, toward} ->
        inward = unit(cross(orientation, sub(toward, from)))
        dot(sub(point, from), inward)
      end)

    [x, _, z] = point

    %{
      point: point,
      grounding_line: [foot, sacral],
      three_native_pittons: points,
      projected_support: outlines,
      support_edge_margins: margins,
      support_minimum: Enum.min(margins),
      inside_projected_support: Enum.all?(margins, &(&1 >= 0)),
      inside_cushion_face: x >= left and x <= right and z >= far and z <= near,
      parameter: penetration,
      source:
        "TraversalingPurchase.medium/0 · Groundward and sacral line at SeatEqualization upper Cushion",
      pressure_law: nil,
      actual_contact: nil
    }
  end

  def regard(medium, helical, perch, groundward, collar, chart) when chart in ["A", "B"] do
    [mouth | _] = hd(CardThreshold.source()["paths"]["c-voice"])
    out = Computatorium.axes().out
    axis = CardRelationings.continuing()["pivot"]["upper"]["axis"]
    eye = perch.optics.eye.from
    light = perch.optics.aimed_light.from
    span = norm(sub(eye, mouth))
    tilted = RoomRibbon.rotate(unit(out), axis, @pretend * :math.pi() / 180)
    point = &CardRelationings.point(&1, chart)

    lower = nearby_standing(mouth, medium, groundward, point)

    upper = %{
      office: "Ray for Regarding FROM HERE",
      native_eye: point.(eye),
      pretend: %{
        degrees: @pretend,
        reference: Enum.map([mouth, add(mouth, scale(tilted, span))], point)
      },
      regarding_updates: "Pivoting retains lower ZERO Standing.",
      mounted_ray_origin: nil
    }

    %{
      authority: @authority,
      chart: chart,
      lower: lower,
      upper: upper,
      paired_extent: paired_extent(helical, eye, light, point, chart),
      signed_resolution: signed_resolution(),
      directed_invariance: %{
        source: "CollarRegistration · ordered native XT TO XT, XT TOWARD YT and YT TOWARD XT",
        signed_relations: Map.take(collar || %{}, ~w(xtToXt xtTowardYt ytToXt)),
        originating_basis:
          Enum.map(hd(helical.stations).basis, &ClaspedSections.vector(&1, chart))
      }
    }
  end

  def signed_resolution do
    %{
      sixth: "invariant SIXTH",
      prepared: @pretend,
      appointed_seventh: @seventh,
      difference: @seventh - @pretend,
      reciprocal: @pretend - @seventh,
      material_head_confirmation: nil,
      material_tail_pinning: nil
    }
  end

  def ray_line(phase, string, chart) do
    side = if chart == "A", do: :a, else: :b
    eye = phase.closed_eye[side]
    light = phase.closed_light[side]

    %{
      authority: "5cbc1c80ce7f4ca6953cff4f7da46f358fdda6f3",
      invariants: ~w(CI-125 CI-130 CI-131 CI-142),
      regarding: Map.put(eye, :office, "Ray FOR Regarding stands UP"),
      projectioning: Map.put(light, :office, "Ray FOR Projectioning stands THROUGH as the Line"),
      closed_crossing_witness:
        match?(%{inside: true, parameter: t} when t > 0, eye.hit) and
          match?(%{inside: false, parameter: t} when t > 0, light.hit),
      line: %{
        office: "UP FROM DOWN UNDER, FROM HERE",
        source: string.source,
        authored_road: string.ordered_road,
        material_identity: string.material_identity,
        mounted_transfer: nil
      },
      mounted_common_pittoning: nil,
      material_permission: nil
    }
  end

  def seat_pan(chart) do
    valve = ClaspedSections.valve()
    [[left, depth, rear], [right, upper, front]] = valve.native_pan
    [_left, _right, rear_stock, front_stock] = valve.relieved_pan
    [[inner_left, ^depth, _], [inner_right, ^upper, inner_rear]] = rear_stock
    [[^inner_left, ^depth, inner_front], [^inner_right, ^upper, _]] = front_stock
    station = valve.references["Station 24"]
    native = ClaspedSections.seat_pan(station, chart)["nativeStation24"]
    point = &CardRelationings.point(&1, chart)

    lower_face = fn lo, hi, back, fore ->
      Enum.map(
        [[lo, depth, back], [hi, depth, back], [hi, depth, fore], [lo, depth, fore]],
        point
      )
    end

    %{
      invariant: "CI-123",
      authority: "3a1a80bceee4adecca74e6d45af2cb435175bb03",
      office: "YT TOWARD XT FROM HERE, FROM OVER ACROSS THERE",
      closed_stock: %{
        face: lower_face.(left, right, rear, front),
        bounds: Enum.map(valve.native_pan, point),
        outward: ClaspedSections.vector([0, -1, 0], chart),
        refusal: native
      },
      detached_relief: %{
        aperture: lower_face.(inner_left, inner_right, inner_rear, inner_front),
        upper:
          Enum.map(
            [
              [inner_left, upper, inner_rear],
              [inner_right, upper, inner_rear],
              [inner_right, upper, inner_front],
              [inner_left, upper, inner_front]
            ],
            point
          ),
        margin: valve.relieved_margin,
        source: "operating-witness.json#/route/panRelief"
      },
      conditional_opening: "PENDING UN-BUTTONING preserves the separately appointed opening.",
      mounted_opening: nil,
      material_release: nil
    }
  end

  def head_comparison(frame, draft) do
    source = RibbonSection.head(frame["two"]["pointA"], nil)

    fixed = %{
      "phase" => "Prepared Head comparison · separate discrete piece of time",
      "roomingFrame" => frame["identity"],
      "authoredRevision" => draft["digest"],
      "draft" => draft["id"],
      "draftBinding" => draft["binding"],
      "prepared" => @pretend,
      "appointed" => @seventh,
      "directedDifference" => @seventh - @pretend,
      "reciprocalDifference" => @pretend - @seventh,
      "headSource" => Map.take(source, ~w(needle cageSource civicSource frame)),
      "materialConfirmation" => nil
    }

    Map.put(fixed, "comparisonReceipt", sealed(fixed))
  end

  def tail_comparison(frame, pending) do
    ribbon = ProjectioningManifold.prospective_tail(frame["antecedent"]["material"])
    [from, toward] = ribbon["edge"]
    direction = unit(sub(toward, from))

    fixed = %{
      "phase" => "Prepared Tail comparison · subsequent material PINNING and UN-BUTTONING held",
      "roomingFrame" => frame["identity"],
      "headComparison" => pending["headComputation"]["comparisonReceipt"],
      "antecedent" => frame["antecedent"],
      "source" => ribbon["source"],
      "fromA" => from,
      "towardA" => toward,
      "directionA" => direction,
      "directionB" => ClaspedSections.vector(direction, "B"),
      "materialTailAngle" => nil,
      "materialTailReceipt" => nil
    }

    Map.put(fixed, "comparisonReceipt", sealed(fixed))
  end

  defp nearby_standing(mouth, medium, groundward, point) do
    origin = medium["groundward"]
    sacral = medium["sacral"]
    left = medium["hips"]["left"]
    right = medium["hips"]["right"]

    %{
      office: "Voicing Boxing TOWARD · Standing FOR Standing",
      native_mouth: point.(mouth),
      bodily: %{
        left_hip: point.(left),
        right_hip: point.(right),
        sacral: point.(sacral),
        vertical_rises: Enum.map([left, right, sacral], &(Enum.at(mouth, 1) - Enum.at(&1, 1))),
        sides: [norm(sub(left, right)), norm(sub(right, sacral)), norm(sub(sacral, left))]
      },
      source: "CardThreshold.source/0#/paths/c-voice · TraversalingPurchase.medium/0",
      through_sacral: Enum.map([mouth, sacral, origin], point),
      groundward_folder: groundward[:folder],
      originating_pinning: nil,
      update: "Optional through the first qualified RE-STEP toward the new locality."
    }
  end

  defp paired_extent(helical, eye, light, point, chart) do
    offset = sub(light, eye)

    stations =
      Enum.map(helical.stations, fn station ->
        center = station.point
        translated = add(center, offset)
        direction = station.ray
        transverse = sub(offset, scale(direction, dot(offset, direction)))

        %{
          index: station.index,
          degrees: station.degrees,
          native_sample: station.sample,
          ray_target: point.(center),
          offset_target: point.(translated),
          regarding_extent: norm(sub(center, eye)),
          offset_extent: norm(sub(translated, light)),
          same_target_optical_extent: norm(sub(center, light)),
          transverse: ClaspedSections.vector(transverse, chart),
          toward_ray: ClaspedSections.vector(sub(center, translated), chart)
        }
      end)

    intervals =
      stations
      |> Enum.chunk_every(2, 1, :discard)
      |> Enum.map(fn [previous, current] ->
        regard = sub(current.ray_target, previous.ray_target)
        lantern = sub(current.offset_target, previous.offset_target)

        %{
          to: current.index,
          ray_step: norm(regard),
          lantern_step: norm(lantern),
          residual: norm(sub(regard, lantern))
        }
      end)

    %{
      source:
        "HelicalNext.reference/0 · signed Snail Shell stations; NinthPerch.read/0 · independent Eye and aimed Light origins",
      ray_origin: point.(eye),
      lantern_reference_origin: point.(light),
      offset: ClaspedSections.vector(offset, chart),
      qualification:
        "Matched-rate offset comparison. Mounted Lanterning and same-target finite range require their own evidence.",
      stations: stations,
      intervals: intervals,
      max_rate_residual: intervals |> Enum.map(& &1.residual) |> Enum.max(),
      mounted_lanterning: nil,
      installed_transverse_section: nil
    }
  end

  defp sealed(fixed),
    do: FurnishingSurface.digest(:erlang.term_to_binary(fixed, [:deterministic]))
end
