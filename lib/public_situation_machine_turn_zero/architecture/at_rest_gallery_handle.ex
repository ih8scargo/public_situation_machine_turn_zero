defmodule PublicSituationMachineTurnZero.Architecture.AtRestGalleryHandle do
  @moduledoc "Two owner-local body references, the surveyed Gallery and appointed Handle."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRegarding,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    ProjectioningManifold,
    ReciprocalRegistration,
    ResponsiveApproach,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.{RoomRibbon, WedgingGeometry}

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @authority "a77f6ed5f78b8c9cc459d45476d7c27f438644a3"
  @body "docs/architecture/inspectioning/machine-atlas/third/human/body-witness.json"
  @body_path Path.expand("../../../" <> @body, __DIR__)
  @external_resource @body_path
  @anatomy @body_path |> File.read!() |> Jason.decode!()
  @survey "priv/grounding/eighteenth/responsive-registration.json#/doors"

  def read(reading, tuple) do
    chart = tuple.chart
    sign = &CardRelationings.point(&1, chart)
    eye = CardRelationings.native_point(tuple.zeros.upper, chart)
    old_outline = WedgingGeometry.outline()
    wedges = historical_wedges(old_outline)
    doors = ResponsiveApproach.source()["doors"]
    body = body_model(reading, tuple)

    %{
      authority: @authority,
      chart: chart,
      bodies: %{
        a: body,
        b: %{
          body
          | presented_landmarks:
              Map.new(body.local_landmarks, fn {key, point} -> {key, opposed(point)} end)
        },
        appointed_opposition: %{
          degrees: 180,
          axis_local: [0, 1, 0],
          pivot_local: [0, 0, 0],
          transported_origin: nil
        },
        chart_transform: tuple.frame,
        supported_world_join: nil,
        roles:
          "Either owner may stand for originating or receiving. Recover the particular independently authorized Holding."
      },
      gallery: %{
        source: @survey,
        source_eye: sign.(eye),
        surveyed: Enum.map(doors, &door(&1, doors, wedges, eye, chart)),
        legacy: %{
          source: "ComingAboardAppliance.doors/0 · WedgingGeometry.outline/0",
          wedges: wedges
        },
        legacy_to_survey_transform: nil,
        registration:
          "A reads its own HERE toward the survey. Reciprocal Regard exchanges the same signed endpoints.",
        current_authorization:
          "ROOMING/01 has the filed pair of Pocketing prospects. Other surveyed Door addresses require a matching signed Pocketing."
      },
      handle: handle(tuple, reading.placed_inscriptions.crossing.center),
      rays: rays(tuple),
      dispositions: %{
        recoverable: "The ordered Handle endpoint and its issuing PRETEND YT are registered.",
        unregistered:
          "Provide each loaded Seat/Screen pose and signed supported Handle section and receiver.",
        adverse: "The measured Eye numerical two lands outside the finite Near Aperture.",
        conditional:
          "A selected authorized source, finite receiver and guarded origin may furnish one occurrence.",
        purposeful: "Ordinary comparison leaves physical issue and debit unset."
      }
    }
  end

  @doc "Sweep the filed crossing and ordered basis around the same stationary Groundward axis."
  def axial_sweep(stock, chart, degrees)
      when chart in ~w(A B) and is_number(degrees) and abs(degrees) <= 90 do
    plane =
      Enum.find(ReciprocalRegistration.source()["planes"], &(&1["id"] == "constitutional:HERE"))

    [origin, cap] = stock.occupied_axis
    axis = unit(sub(cap, origin))
    center = CardRelationings.point(plane["center"], chart)
    corners = Enum.map(Enum.take(plane["boundary"], 4), &CardRelationings.point(&1, chart))
    basis = Enum.map(~w(u v normal), &ClaspedSections.vector(plane[&1], chart))
    radians = degrees * :math.pi() / 180

    rotate = fn point, angle ->
      add(origin, RoomRibbon.rotate(sub(point, origin), axis, angle))
    end

    before = [center | corners]
    after_read = Enum.map(before, &rotate.(&1, radians))
    restored = Enum.map(after_read, &rotate.(&1, -radians))

    table =
      CardRelationings.point(
        get_in(CardThreshold.source(), ~w(tongue cup centers tableSurface)),
        chart
      )

    %{
      source: "ReciprocalRegistration.source/0 · constitutional:HERE",
      axis_source: stock.source,
      chart: chart,
      qualification: :pretend,
      origin: origin,
      cap: cap,
      seat: List.last(stock.foot_to_seat),
      axis: axis,
      six: Enum.reverse(stock.yt_to_xt.course),
      center: center,
      corners: corners,
      basis: basis,
      current_basis: Enum.map(basis, &RoomRibbon.rotate(&1, axis, radians)),
      current_center: hd(after_read),
      current_corners: tl(after_read),
      transverse_radius: norm(cross(sub(center, origin), axis)),
      table_comparison: %{point: add(center, scale(unit(sub(table, center)), 1.5)), extent: 1.5},
      degrees: degrees,
      inverse_degrees: -degrees,
      before: before,
      after: after_read,
      return: before,
      inverse_residual: Enum.max(Enum.zip_with(before, restored, &norm(sub(&1, &2)))),
      mounted_coupling: nil,
      actual_clearance: nil,
      material_effect: :none
    }
  end

  def axial_sweep(_, _, _), do: nil

  defp body_model(reading, tuple) do
    chart = tuple.chart
    signed = &CardRelationings.point(&1, chart)
    seat = TraversalingPurchase.medium()["seat"]
    [left, sacral, right] = tuple.akimbo.body.points

    native =
      @anatomy["landmarks"]
      |> Map.merge(%{
        "Lhip" => CardRelationings.native_point(left, chart),
        "Rhip" => CardRelationings.native_point(right, chart),
        "sacral" => CardRelationings.native_point(sacral, chart),
        "eye" => CardRelationings.native_point(tuple.zeros.upper, chart),
        "seat" => seat
      })

    local = Map.new(native, fn {label, point} -> {label, sub(point, seat)} end)
    monitor = CardRelationings.native_point(tuple.transverse.across.center, chart)

    %{
      source: @body,
      landmarks: Map.new(native, fn {label, point} -> {label, signed.(point)} end),
      local_landmarks: local,
      presented_landmarks: local,
      segments: @anatomy["segments"],
      hip_order: ["Lhip", "sacral", "Rhip"],
      here: %{
        seat: signed.(seat),
        eye: tuple.zeros.upper,
        ninth: reading.appointed_body.ninth.origin
      },
      inaugural: tuple.ninth_crossing.body.offset,
      screen_local: sub(monitor, seat),
      screen_opposed: opposed(sub(monitor, seat)),
      screen_inverse: opposed(opposed(sub(monitor, seat))),
      bar: tuple.akimbo.holding.bar,
      mounted_pose: nil
    }
  end

  defp historical_wedges(outline) do
    for {{x, z}, index} <- Enum.with_index(outline) do
      {xx, zz} = Enum.at(outline, rem(index + 1, length(outline)))
      %{id: index, bearing: unit([x + xx, 0, z + zz]), edge: [[x, 0, z], [xx, 0, zz]]}
    end
  end

  defp door(door, doors, wedges, eye, chart) do
    sign = &CardRelationings.point(&1, chart)
    direction = door["bearing"]
    opposite = scale(direction, -1)
    nearest = Enum.max_by(doors, &dot(opposite, &1["bearing"]))
    wedge = Enum.max_by(wedges, &dot(direction, &1.bearing))
    rooming = ResponsiveApproach.rooming(door["id"])
    first = door["first"]
    threshold = door["threshold"]
    toward = sub(threshold, eye)
    [x, _, z] = direction
    finite = ProjectioningManifold.incidence(door["points"], eye, toward)

    %{
      id: door["id"],
      source: door["source"],
      bearing: ClaspedSections.vector(direction, chart),
      angle_deg: :math.atan2(x, z) * 180 / :math.pi(),
      first: sign.(first),
      threshold: sign.(threshold),
      opening: Enum.map(door["points"], sign),
      floor: Enum.map(rooming["floor"], sign),
      eye_to_first: norm(sub(first, eye)),
      eye_to_threshold: norm(toward),
      native_inverse_residual:
        norm(sub(CardRelationings.native_point(sign.(threshold), chart), threshold)),
      outward: Enum.map([eye, first, threshold], sign),
      reciprocal: Enum.map([threshold, first, eye], sign),
      finite: signed_hit(finite, sign),
      nearest_opposite: %{
        id: nearest["id"],
        mismatch_degrees: difference_degrees(opposite, nearest["bearing"])
      },
      nearest_legacy_wedge: %{
        index: wedge.id,
        mismatch_degrees: difference_degrees(direction, wedge.bearing)
      },
      installed: door["installed"]
    }
  end

  defp handle(tuple, center) do
    pinning = tuple.ninth_crossing.pinning
    crossing = tuple.planes.interpolation.three_four_toward_seventh.four_entrances
    table = tuple.reseating_purchase.holding.table
    delta = sub(table, center)
    axis = unit(delta)

    %{
      source: pinning.source,
      ordered_line: pinning.standing_from,
      reciprocal: pinning.return,
      issuing_yt: pinning.pretend_continuation,
      retained_yt: pinning.native_continuation,
      retained_yt_offset: pinning.native_endpoint_residual,
      placement: %{
        source:
          "CR-161 · Crossing purchase toward ROOMING Table · appointed comparative placement",
        origin: center,
        toward_table: table,
        at_1_50: add(center, scale(axis, 1.5)),
        axis: axis,
        extent: 1.5,
        distinct_footing_purchase: tuple.ninth_crossing.allocations.here.toward,
        native_crossing_entrances: crossing,
        fitted_endpoint_transfer: nil
      },
      pointings: tuple.akimbo.elections,
      section: nil,
      actual_mount: nil
    }
  end

  defp rays(tuple) do
    chart = tuple.chart
    sign = &CardRelationings.point(&1, chart)
    aperture = tuple.ninth_crossing.aperture
    eye = tuple.zeros.eye
    light = tuple.zeros.light
    two = Enum.find(AtRestRegarding.standings("A"), &(&1.id == "two"))

    %{
      appointment: "opening from ray for regarding and closure of ray for regarding at 2",
      architectural_two: %{
        source: "AtRestRegarding.standings/1 · TWO · ReciprocalOptics.projected_two",
        seam: Enum.map(ProjectioningManifold.reliable()["seam"], sign),
        opening: Enum.map(two.corners, sign),
        eye_cut: cut(eye, Enum.map(two.corners, sign))
      },
      numerical_two: %{
        source: "NinthPerch.read/0 · independent front and rear finite apertures",
        eye_at_two: add(eye.origin, scale(unit(eye.direction), 2)),
        front: cut(eye, aperture.near),
        rear: cut(eye, aperture.far)
      },
      independent_light: %{
        origin: light.origin,
        direction: light.direction,
        front: cut(light, aperture.near)
      },
      elected_closure: nil
    }
  end

  defp cut(ray, corners) do
    forward = ProjectioningManifold.incidence(corners, ray.origin, unit(ray.direction))
    reverse = ProjectioningManifold.incidence(corners, ray.origin, scale(unit(ray.direction), -1))
    %{forward: forward, reverse: reverse, signed_unit_bearing: unit(ray.direction)}
  end

  defp signed_hit(nil, _sign), do: nil
  defp signed_hit(hit, sign), do: %{hit | point: sign.(hit.point)}
  defp opposed([x, y, z]), do: [-x, y, -z]
  defp difference_degrees(a, b), do: :math.atan2(norm(cross(a, b)), dot(a, b)) * 180 / :math.pi()
end
