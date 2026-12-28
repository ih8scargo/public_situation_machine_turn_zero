defmodule PublicSituationMachineTurnZero.Architecture.AtRestSeatContact do
  @moduledoc "Signed archival Seat contacts and the prepared U13 comparison."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestGroundwardReciprocal,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    HelicalNext,
    ProjectioningManifold
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @tolerance 1.0e-9

  def read(chart, readings, reciprocal, tenth) do
    {source, archive} = AtRestGroundwardReciprocal.body_archive()
    landmarks = archive["landmarks"]
    patches = archive["contactPatches"]
    refs = Map.new(readings, &{&1.id, &1.native})
    sign = &CardRelationings.point(&1, chart)
    stock = Computatorium.native_world()["stock"]
    pan = top_face(stock["cb:seat"]["bounds"])
    cap = reciprocal.cap.face.corners
    glass = top_face(stock["cb:glass"]["bounds"], :bottom) |> Enum.map(sign)
    [left, right] = Enum.map(~w(L R), &patch(patches[&1], pan, chart))
    [left_center, right_center] = Enum.map(~w(L R), &center(patches[&1]))
    midpoint = center([left_center, right_center])
    [pan_min, pan_max] = stock["cb:seat"]["bounds"]
    [lip, _, _, _] = patches["L"]
    [_, _, rear_z] = lip
    [_, contact_y, contact_z] = midpoint
    {segments, thighs} = segments(archive, refs, chart)

    %{
      source: source <> "#/contactPatches",
      owner_binding: nil,
      independently_filed_b: nil,
      pan: %{source: "source-world.json#/stock/cb:seat/bounds", corners: Enum.map(pan, sign)},
      patches: %{"L" => left, "R" => right},
      dimensions: %{
        side: norm(sub(Enum.at(patches["L"], 1), hd(patches["L"]))),
        centers: Enum.map([left_center, right_center], sign),
        center_spacing: norm(sub(left_center, right_center)),
        inner_gap: hd(hd(patches["L"])) - hd(Enum.at(patches["R"], 1)),
        outer_span: hd(Enum.at(patches["L"], 1)) - hd(hd(patches["R"])),
        pan_lateral_margins: [
          hd(hd(patches["R"])) - hd(pan_min),
          hd(pan_max) - hd(Enum.at(patches["L"], 1))
        ],
        midpoint: sign.(midpoint),
        sacral_to_rear: rear_z - Enum.at(refs["sacral"], 2),
        sacral_to_midpoint: contact_z - Enum.at(refs["sacral"], 2),
        midpoint_from_seat_axis: abs(contact_z - Enum.at(refs["seat"], 2)),
        hip_above_contact: Enum.at(landmarks["Lhip"], 1) - contact_y,
        cap_above_contact: Enum.at(CardRelationings.native_point(hd(cap), chart), 1) - contact_y,
        cap_above_eye:
          Enum.at(CardRelationings.native_point(hd(cap), chart), 1) -
            Enum.at(refs["seated-eye"], 1)
      },
      pitch: Enum.map([-45, 0, 45], &pose(patches, pan, refs, chart, :pitch, &1)),
      yaw: Enum.map([-45, 0, 45], &pose(patches, pan, refs, chart, :yaw, &1)),
      hip_halves: hip_halves(landmarks, patches, refs, chart),
      contact_pressure: nil,
      load: nil,
      wm: %{
        mounted_axis: nil,
        support: nil,
        trigger: "File the same occurrence’s W/M axis, load and supported contact."
      },
      segments: segments,
      thighs: thighs,
      hands: hands(archive, chart),
      head: head(landmarks, chart),
      prepared: prepared(patches, reciprocal, glass, tenth, chart)
    }
  end

  defp hip_halves(landmarks, patches, refs, chart) do
    sign = &CardRelationings.point(&1, chart)

    for {side, civic_id} <- [{"L", "left-hip"}, {"R", "right-hip"}] do
      contact = center(patches[side])
      hip = landmarks[side <> "hip"]
      civic = refs[civic_id]
      half = center([contact, hip])
      [dx, dy, dz] = sub(civic, contact)

      %{
        side: side,
        source:
          "body-witness.json#/contactPatches and /landmarks · civic comparison from EmbodiedRegarding",
        levels: Enum.map([contact, half, hip], sign),
        ascending:
          Enum.map([{contact, half}, {half, hip}], fn {from, toward} ->
            ClaspedSections.vector(sub(toward, from), chart)
          end),
        descending:
          Enum.map([{hip, half}, {half, contact}], fn {from, toward} ->
            ClaspedSections.vector(sub(toward, from), chart)
          end),
        native_inverse:
          Enum.map([hip, half, contact], &CardRelationings.native_point(sign.(&1), chart)),
        civic: sign.(civic),
        civic_from_contact: ClaspedSections.vector([dx, dy, dz], chart),
        civic_plan_residual: norm([dx, 0, dz]),
        civic_vertical: dy,
        civic_true_length: norm([dx, dy, dz]),
        owner_local_face: nil,
        appointed_half_offices: nil
      }
    end
  end

  defp patch(points, pan, chart) do
    sign = &CardRelationings.point(&1, chart)
    signed = Enum.map(points, sign)
    [a, b, _, d] = points
    area = norm(sub(b, a)) * norm(sub(d, a))
    [floor | _] = pan
    up = ClaspedSections.vector([0, 1, 0], chart)
    signed_pan = Enum.map(pan, sign)
    feet = for [x, _, z] <- points, do: sign.([x, Enum.at(floor, 1), z])
    incidence = Enum.map(feet, &ProjectioningManifold.finite_incidence(signed_pan, &1, up))

    %{
      corners: signed,
      winding: ProjectioningManifold.finite_basis(signed),
      corner_pan_reads: incidence,
      planar_area: area,
      finite_contact_area:
        if(
          Enum.all?(incidence, &(&1 && &1.inside)) and
            Enum.all?(points, &(abs(Enum.at(&1, 1) - Enum.at(floor, 1)) < @tolerance)),
          do: area,
          else: nil
        ),
      native_inverse: Enum.map(signed, &CardRelationings.native_point(&1, chart)),
      supported_occurrence: nil
    }
  end

  defp pose(patches, pan, refs, chart, kind, degrees) do
    {origin, axis} =
      case kind do
        :pitch -> {refs["sacral"], [1, 0, 0]}
        :yaw -> {refs["seat"], [0, 1, 0]}
      end

    sign = &CardRelationings.point(&1, chart)
    radians = degrees * :math.pi() / 180
    spin = fn point, angle -> add(origin, RoomRibbon.rotate(sub(point, origin), axis, angle)) end
    [_, pan_y, _] = hd(pan)
    heights = Enum.map(~w(left-hip right-hip), &(spin.(refs[&1], radians) |> Enum.at(1)))

    %{
      degrees: degrees,
      source:
        if(kind == :pitch,
          do: "Prepared Hip pitch about the Sacral X axis",
          else: "Seated yaw about UP"
        ),
      axis: ClaspedSections.vector(axis, chart),
      origin: sign.(origin),
      yt_minus_xt: List.last(heights) - hd(heights),
      patches:
        Map.new(patches, fn {face, points} ->
          turned = Enum.map(points, &spin.(&1, radians))
          margin = Enum.map(turned, &(Enum.at(&1, 1) - pan_y))
          signed = Enum.map(turned, sign)

          {face,
           %{
             corners: signed,
             corner_pan_heights: margin,
             classification: plane_position(margin),
             native_inverse:
               Enum.map(signed, &spin.(CardRelationings.native_point(&1, chart), -radians))
           }}
        end)
    }
  end

  defp plane_position(margin) do
    {lo, hi} = Enum.min_max(margin)

    cond do
      lo > @tolerance -> :separated
      hi < -@tolerance -> :below_plane
      lo < -@tolerance and hi > @tolerance -> :plane_crossing
      abs(lo) <= @tolerance and abs(hi) <= @tolerance -> :coplanar
      true -> :edge_contact
    end
  end

  defp segments(archive, refs, chart) do
    points = archive["landmarks"]
    sign = &CardRelationings.point(&1, chart)

    read =
      Enum.map(archive["segments"], fn [id, from, toward, radius] ->
        %{
          id: id,
          keys: [from, toward],
          endpoints: Enum.map([points[from], points[toward]], sign),
          length: norm(sub(points[toward], points[from])),
          radius: radius
        }
      end)

    left = norm(sub(refs["left-hip"], points["Lknee"]))
    right = norm(sub(refs["right-hip"], points["Rknee"]))
    difference = abs(left - right)

    {read,
     %{
       trial: [left, right],
       difference: difference,
       remainder_to_point_zero_four: 0.04 - difference,
       hip_delta: [sub(refs["left-hip"], points["Lhip"]), sub(refs["right-hip"], points["Rhip"])],
       rearticulated: nil
     }}
  end

  defp hands(archive, chart) do
    sign = &CardRelationings.point(&1, chart)
    shoulder = archive["landmarks"]["Rshoulder"]

    Map.new(archive["hands"], fn {key, read} ->
      signed = sign.(read["target"])
      d = norm(sub(read["target"], shoulder))

      {key,
       %{
         target: signed,
         shoulder: sign.(shoulder),
         shoulder_distance: d,
         reach: read["outer_reach"],
         margin: read["outer_reach"] - d,
         archived_posed_surface_distance: read["posed_surface_distance"],
         native_inverse: CardRelationings.native_point(signed, chart),
         contact: nil
       }}
    end)
  end

  defp head(points, chart) do
    sign = &CardRelationings.point(&1, chart)
    neck = points["neck"]

    for {axis, name} <- [{[0, 1, 0], :neck_yaw}, {[1, 0, 0], :neck_pitch}],
        degrees <- [-45, 0, 45] do
      angle = degrees * :math.pi() / 180

      %{
        role: name,
        degrees: degrees,
        axis: ClaspedSections.vector(axis, chart),
        neck: sign.(neck),
        references:
          Map.new(~w(head mouth eye Leye Reye Lear Rear), fn key ->
            turned = add(neck, RoomRibbon.rotate(sub(points[key], neck), axis, angle))
            signed = sign.(turned)
            native = CardRelationings.native_point(signed, chart)

            {key,
             %{
               signed: signed,
               inverse: add(neck, RoomRibbon.rotate(sub(native, neck), axis, -angle))
             }}
          end)
      }
    end
  end

  defp prepared(patches, reciprocal, glass, tenth, chart) do
    sign = &CardRelationings.point(&1, chart)
    reference = HelicalNext.reference()
    baseline = hd(reference.stations)
    highest = Enum.max_by(reference.stations, &Enum.at(&1.point, 1))
    origin = sign.(highest.point)
    up = reciprocal.up

    comparisons =
      for index <- [0, 8, 16] do
        row = Enum.at(reference.stations, index)

        %{
          degrees: row.degrees,
          point: sign.(row.point),
          elevation: dot(sub(sign.(row.point), sign.(baseline.point)), up)
        }
      end

    apertures = %{
      cap: reciprocal.cap.face.corners,
      lower_glass: glass,
      inclined_four: reciprocal.cap.inclined_four.corners
    }

    %{
      source: reference.source,
      stable_id: "inscription-letter-13",
      display: 14,
      center_comparison: 13 / 26,
      reserved_one: 1,
      height_datum: sign.(baseline.point),
      maximum: %{
        index: highest.index,
        degrees: highest.degrees,
        point: origin,
        elevation: dot(sub(origin, sign.(baseline.point)), up),
        inverse: CardRelationings.native_point(origin, chart)
      },
      prepared_heights: comparisons,
      seam_comparison: %{
        source: "ProjectioningManifold.reliable/0#/seam",
        forward: Enum.map(reference.seam, sign),
        inverse: Enum.map(Enum.reverse(reference.seam), sign),
        authenticated_wm_joint: nil
      },
      lower_corner_trials:
        Map.new(patches, fn {side, corners} ->
          {side,
           Enum.map(corners, fn point ->
             target = sign.(point)
             direction = sub(target, origin)

             %{
               corner: target,
               origin: origin,
               direction: direction,
               native_inverse: CardRelationings.native_point(target, chart),
               landings:
                 Map.new(apertures, fn {key, face} ->
                   cut = ProjectioningManifold.finite_incidence(face, origin, direction)

                   {key,
                    cut &&
                      Map.merge(cut, %{
                        forward: cut.parameter > 0,
                        on_segment: cut.parameter > 0 and cut.parameter < 1,
                        source_corner: target
                      })}
                 end)
             }
           end)}
        end),
      tenth_filed: tenth,
      fitted_tenth: nil,
      fifth_point: nil,
      highest_installed: nil,
      owner_local_join: nil,
      trigger:
        "File the authenticated Fifth Point with the same held source, ordered four receiving endpoints and finite W/M S-E-A-M support for that owner."
    }
  end

  defp top_face(bounds, level \\ :top)

  defp top_face([[x0, low, z0], [x1, high, z1]], level) do
    y = if level == :top, do: high, else: low
    [[x0, y, z0], [x0, y, z1], [x1, y, z1], [x1, y, z0]]
  end

  defp center(points) do
    points |> Enum.reduce([0, 0, 0], &add/2) |> scale(1 / length(points))
  end
end
