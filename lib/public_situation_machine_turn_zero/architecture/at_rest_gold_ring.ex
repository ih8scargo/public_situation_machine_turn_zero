defmodule PublicSituationMachineTurnZero.Architecture.AtRestGoldRing do
  @moduledoc "Read the held Door ONE point and compare it with explicitly prepared ring geometry."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBodilySection,
    AtRestCenterThrough,
    AtRestObservationaryNetting,
    AtRestWobblingSquare,
    AtRestPurchasingSurfacing,
    AtRestStagePlate,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    Computatorium,
    ProjectioningManifold,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @monitor [[-120, -120, 0], [120, -120, 0], [120, 120, 0], [-120, 120, 0]]
  @eye [0, 0, 600]
  @epsilon 1.0e-8
  @return_tolerance 1.0e-9
  @gauge_source "docs/architecture/constitutional-invariants/ninth-geometry-witness.json"
  @gauge_file Path.expand("../../../" <> @gauge_source, __DIR__)
  @external_resource @gauge_file
  @gauge @gauge_file |> File.read!() |> Jason.decode!() |> Map.fetch!("gauge")

  def locality(appointment, chart, bar) do
    sign = &CardRelationings.point(&1, chart)
    point = sign.(appointment.native_point)

    ordinates =
      appointment[:native_ordinates] ||
        CardThreshold.chart(
          appointment.native_point,
          appointment.native_center,
          appointment.native_basis
        )

    [origin | _] = corners = Enum.map(appointment.native_four, sign)
    %{u: u, v: v, normal: normal} = ProjectioningManifold.finite_basis(corners)
    basis = [u, v, normal]
    local = CardThreshold.chart(point, origin, basis)
    restored = CardThreshold.resolve(local, origin, basis)
    [zero | _] = Computatorium.native_world()["fixed"]["zero_one"]
    center = sign.(appointment.native_center)
    line = Enum.map(appointment.native_line, sign)

    five =
      AtRestPurchasingSurfacing.door_one(%{
        chart: chart,
        origin: center,
        point: point,
        datum: %{source: appointment.pocket, line: line}
      })

    registered_eye = AtRestStagePlate.first_touch_monitor().eye |> sign.()
    forward = unit(sub(point, registered_eye))
    cut = ProjectioningManifold.finite_incidence(corners, registered_eye, forward)

    %{
      office: "SEVENTH S-E-A-M · held purchase for Regarding",
      five:
        Map.merge(five, %{
          local: local,
          inverse: CardRelationings.native_point(restored, chart),
          residual:
            norm(sub(appointment.native_point, CardRelationings.native_point(restored, chart)))
        }),
      prepared_ray: %{
        origin: registered_eye,
        direction: forward,
        incidence: cut,
        signed_gap: dot(sub(registered_eye, origin), normal)
      },
      face: %{
        source: appointment.pocket,
        origin: origin,
        corners: corners,
        basis: basis,
        units: "EX-TENT",
        sides: [norm(sub(Enum.at(corners, 1), origin)), norm(sub(List.last(corners), origin))]
      },
      ten: %{
        source: "OperativeStringing.read/4#/machineDatum",
        reference: sign.(zero),
        first_missing:
          "The directed, same-occurrence map from this Door FIVE Line to the ordered TEN seam."
      },
      zero: %{
        appointed_center: center,
        machine_reference: sign.(zero),
        first_missing:
          "The receiving registration from this marked Line to the separately filed ZERO."
      },
      fold: held_image(ordinates, chart, point, corners, bar),
      groundward_sources: groundward_sources(chart),
      structural_comparison: structural_comparison(),
      line_comparison: line_comparison(ordinates, bar),
      head_tail:
        prepared_head_tail(
          ordinates,
          chart,
          corners,
          get_in(bar || %{}, [:wobbling, :square, :sense]) || 0
        ),
      conditional_six: conditional_six(chart, point),
      synthetic: synthetic(),
      authority: :retained_owner_locative,
      material_receipt: nil
    }
  end

  @doc "Read the current owner-local Door purchase through an elected Motor Card."
  def card_purchase(
        %{
          bar_cross: %{door: "ROOMING/01", locality: locality} = cross,
          bar: bar,
          first_touch: touch
        },
        chart
      )
      when chart in ["A", "B"] do
    sign = &CardRelationings.point(&1, chart)
    from_held_face = &CardRelationings.native_point(&1, cross.chart)
    sign_point = &sign.(from_held_face.(&1))
    point = sign.(cross.native_point)
    center = sign_point.(cross.center)
    offset = sub(point, center)
    origin = sign_point.(locality.face.origin)
    corners = Enum.map(locality.face.corners, sign_point)
    %{u: u, v: v, normal: normal} = ProjectioningManifold.finite_basis(corners)
    inverse = sub(point, offset)
    native_inverse = CardRelationings.native_point(point, chart)

    %{
      state: :held,
      source: "AtRestNativeIII.read/4 · current authentic Door ONE Cross",
      door: cross.door,
      pocket: cross.pocket,
      occasion: cross.occasion,
      datum: cross.datum,
      address: cross.address,
      halves: Enum.map(touch["halves"] || [], &Map.take(&1, ~w(id extent actualEndpoint))),
      original_chart: cross.held.chart,
      chart: chart,
      units: locality.face.units,
      point: point,
      reference: center,
      offset: offset,
      inverse: inverse,
      residual: max(norm(sub(inverse, center)), norm(sub(native_inverse, cross.native_point))),
      tolerance: @return_tolerance,
      line: Enum.map(locality.five.line, sign_point),
      face: %{source: locality.face.source, origin: origin, basis: [u, v, normal], four: corners},
      trial: card_trial(bar, cross, chart, point),
      line_comparison: locality.line_comparison,
      head_tail: locality.head_tail,
      first_missing:
        "Your prepared Cross is held. I cannot yet verify the authored point for this Door."
    }
  end

  def card_purchase(%{cross_released: true}, _chart),
    do: %{
      state: :released,
      first_missing: "You released the Door ONE Cross. You can elect a new point."
    }

  def card_purchase(%{bar_available: true}, _chart),
    do: %{state: :open, first_missing: "Elect the current Door ONE Cross at your held Pocketing."}

  def card_purchase(_, _chart),
    do: %{
      state: :unavailable,
      first_missing: "Recover your own current Door ONE and FIRST TOUCH."
    }

  defp card_trial(%{door: door, pocket: pocket, occasion: occasion} = bar, cross, chart, held)
       when door == cross.door and pocket == cross.pocket and occasion == cross.occasion do
    point = CardRelationings.point(bar.native_point, chart)
    returned = CardRelationings.native_point(point, chart)
    difference = norm(sub(returned, cross.native_point))

    %{
      point: point,
      address: bar.address,
      datum: bar.datum.reference,
      phase: bar.phase,
      offset_from_held: sub(point, held),
      toward_held: sub(held, point),
      native_return: returned,
      wrong_mate_residual: difference,
      same_position: difference <= @return_tolerance
    }
  end

  defp card_trial(_, _, _, _), do: nil

  defp held_image(ordinates, chart, point, corners, bar) do
    sense = get_in(bar || %{}, [:wobbling, :square, :sense]) || 0
    square = AtRestWobblingSquare.fold_image(ordinates, chart, sense)

    netting =
      AtRestObservationaryNetting.door_one(
        %{chart: chart, point: point, datum: %{ordinates: ordinates, four: corners}},
        square.delta
      )

    %{
      fixed: square.before,
      bent: square.after,
      local: square.local,
      image: square.particular,
      inverse: square.inverse,
      face: square.face,
      normals: square.normals,
      incidence: netting.pocketing.cut,
      projected: netting.projectioning
    }
  end

  defp conditional_six(chart, point) do
    up = ClaspedSections.vector([0, 1, 0], chart)
    endpoint = add(point, scale(up, 6))

    %{
      from: point,
      along: up,
      toward: endpoint,
      inverse: sub(endpoint, scale(up, 6)),
      first_missing:
        "This point must be the verified preceding terminal and the received YT must be this signed UP before the calculated SIX can qualify."
    }
  end

  defp line_comparison([u, v, 0], %{datum: %{ordinates: [x, y, 0]}})
       when u > 0 and x > 0 and (u != x or v != y) do
    edge = 0.15
    from = :math.atan2(-v, u) * 180 / :math.pi()
    toward = :math.atan2(-y, x) * 180 / :math.pi()
    signed_change = :math.atan2(-y + v, x - u) * 180 / :math.pi() - from
    bisector = (from + toward) / 2

    %{
      edge: edge,
      held: edge * v / u,
      preview: edge * y / x,
      held_bearing: from,
      preview_bearing: toward,
      angle_from_center: toward - from,
      angle_through_held: signed_change,
      bisector: bisector,
      bisector_from_two: bisector - 22.5
    }
  end

  defp line_comparison(_, _), do: nil

  @doc "Read the filed CR-290 detents before any owner elects a signed Door purchase."
  def pre_reference(chart) when chart in ~w(A B),
    do: head_tail_course([0.0375, -0.020, 0], chart, 1)

  defp prepared_head_tail([u, v, z] = tail, chart, corners, sense)
       when abs(u - 0.0375) < @return_tolerance and abs(v + 0.020) < @return_tolerance and
              abs(z) < @return_tolerance do
    tail
    |> head_tail_course(chart, sense)
    |> Map.put(:finite_face, finite_boundary(corners))
  end

  defp prepared_head_tail(_, _, _, _), do: nil

  defp head_tail_course([u, v, _] = tail, chart, sense) do
    image = &AtRestWobblingSquare.fold_image(&1, chart, sense).local.folded_point

    %{
      tail: tail,
      folded_tail: image.(tail),
      sense: sense,
      samples:
        for fraction <- [0, 0.5, 1] do
          head = [0.075, -0.025 + fraction * (0.025 - 0.075 * 7 / 23), 0]
          lines = line_comparison([u, v, 0], %{datum: %{ordinates: head}})

          %{
            fraction: fraction,
            head: head,
            folded_head: image.(head),
            separation: norm(sub(head, tail)),
            edge_correction: lines.held - lines.preview,
            bisector: lines.bisector
          }
        end
    }
  end

  defp finite_boundary([origin, _, _, upper_left] = corners) do
    %{u: u, normal: normal} = ProjectioningManifold.finite_basis(corners)
    middle = scale(add(origin, upper_left), 0.5)

    for {label, point} <- [
          edge: middle,
          corner: origin,
          inside: add(middle, scale(u, 2.0e-9)),
          outside: sub(middle, scale(u, 2.0e-9))
        ] do
      %{uv: uv, inside: inside} =
        ProjectioningManifold.finite_incidence(corners, add(point, normal), scale(normal, -1))

      %{label: label, uv: uv, incidence: true, inside: inside}
    end
  end

  defp groundward_sources(chart) do
    source = ProjectioningManifold.reliable()
    sign = &CardRelationings.point(&1, chart)
    guide = source["guide"]

    %{
      guide: %{origin: sign.(guide["origin"]), axis: ClaspedSections.vector(guide["axis"], chart)},
      frames:
        for id <- ~w(here monitor staging) do
          frame = source[id]

          %{
            id: id,
            origin: sign.(frame["center"]),
            corners: Enum.map(frame["corners"], sign),
            basis: Enum.map(frame["basis"], &ClaspedSections.vector(&1, chart))
          }
        end
    }
  end

  def structural_comparison do
    tip = AtRestCenterThrough.fifth_endpoint_comparison("A")
    [x, y, z] = tip.delta

    [[left, low, _], [right, high, _]] =
      Computatorium.native_world()["stock"]["cb:monitor"]["bounds"]

    [_, _, face] = AtRestStagePlate.first_touch_monitor().faces["A"].origin
    corners = [[left, low, face], [right, low, face], [right, high, face], [left, high, face]]

    drops =
      Enum.map([tip.unrotated, tip.rotated], fn [_, _, depth] = point ->
        direction = [0, 0, face - depth]
        cut = ProjectioningManifold.finite_incidence(corners, point, direction)

        %{
          source: point,
          extension: cut.point,
          inside: cut.inside,
          inverse: sub(cut.point, direction)
        }
      end)

    %{
      source: tip.source,
      legs: [tip.extent, tip.extent],
      developed: tip.extent * 2,
      delta: tip.delta,
      inverse: tip.reciprocal,
      in_xz: [x, 0, z],
      in_xy: [x, y, 0],
      separation: tip.magnitude,
      below_positive_z: :math.atan2(-y, z) * 180 / :math.pi(),
      monitor: %{
        source: "native cb:monitor · Civic Instrument near face",
        corners: corners,
        x_span: [left, right]
      },
      perpendicular_drops: drops,
      first_missing:
        "Common axis, datum, signed inverse and installed mount between this inclination and SIX."
    }
  end

  def body(chart) do
    sign = &CardRelationings.point(&1, chart)
    medium = TraversalingPurchase.medium()
    [ground | _] = Computatorium.native_world()["fixed"]["post"]
    seat = sign.(medium["seat"])
    archived = AtRestBodilySection.resurfacing(chart)
    hip = Enum.find(archived.rows, &(&1.id == "hip"))
    sacral = sign.(medium["sacral"])
    eye = sign.(medium["eye"])
    light = sign.(medium["projectioning"])

    %{
      source: archived.source,
      ground: sign.(ground),
      seat: seat,
      ground_to_seat: sub(seat, sign.(ground)),
      eye: eye,
      eye_from_seat: sub(eye, seat),
      light: light,
      light_from_seat: sub(light, seat),
      archived_hip_from_sacral: sub(hip.point, sacral),
      landmarks:
        Enum.map(archived.rows, fn row ->
          offset = sub(row.point, seat)
          %{id: row.id, point: row.point, offset: offset, inverse: add(seat, offset)}
        end),
      holds: [
        "Seat and Stanchion need the same-occurrence load-bearing attachment.",
        "W/M needs the directed receiving mate. The anatomical wrist needs a loaded Seat-to-Wrist transform.",
        "The fingertip Square needs articulated endpoints, and the worn ring needs its own measured attachment and pose."
      ]
    }
  end

  def scissoring do
    addresses = get_in(@gauge, ~w(reading addresses))
    step = 90 / List.last(addresses)
    center = @gauge["referenceBearing"]

    %{
      source: @gauge_source <> "#/gauge",
      samples:
        Enum.map(
          [div(center, 2), center, center + div(center, 2)],
          &%{address: &1, degrees: &1 * step}
        ),
      first_missing:
        "A directed common datum, axes, pivot, phase and physical lever with a signed inverse."
    }
  end

  def synthetic do
    [
      {"same-size-near", [0, 0, 200], 20, 0, @eye, false},
      {"same-size-far", [0, 0, 0], 20, 0, @eye, false},
      {"unequal-same-image", [0, 0, 0], 30, 0, @eye, false},
      {"tilted", [0, 0, 200], 20, 35, @eye, false},
      {"oblique", [48, -12, 200], 20, 0, @eye, false},
      {"changed-eye", [48, -12, 200], 20, 0, [96, 0, 600], false},
      {"outside", [110, 0, 200], 20, 0, @eye, false},
      {"parallel", [48, 0, 600], 20, 0, @eye, false},
      {"backward", [0, 0, 650], 20, 0, @eye, false},
      {"interpenetration", [0, 0, 2], 20, 50, @eye, false},
      {"covered-corner", [0, 0, 200], 20, 0, @eye, true}
    ]
    |> Enum.map(fn {id, center, diameter, tilt, eye, covered} ->
      radians = tilt * :math.pi() / 180
      along = [:math.cos(radians), 0, -:math.sin(radians)]
      across = [0, 1, 0]
      radius = diameter / 2

      worn =
        for {a, b} <- [{-1, -1}, {1, -1}, {1, 1}, {-1, 1}] do
          center |> add(scale(along, a * radius)) |> add(scale(across, b * radius))
        end

      ray = unit(sub(center, eye))
      hit = ProjectioningManifold.finite_incidence(@monitor, eye, ray)
      [_, _, gap] = center
      depth_radius = abs(List.last(along)) * radius
      crossed_face = gap - depth_radius < -@epsilon and gap + depth_radius > @epsilon
      result = synthetic_result(hit, covered, crossed_face)
      miss = if result == :outside, do: %{uv: hit.uv, edge: nearest_edge(hit.uv)}
      projected = if result == :forward, do: synthetic_spans(eye, center, along, across, radius)

      inverse =
        if result == :forward,
          do: ProjectioningManifold.incidence(worn, hit.point, scale(ray, -1))

      %{
        id: id,
        units: "synthetic mm",
        eye: eye,
        ring_center: center,
        worn_square: %{
          corners: worn,
          basis: ProjectioningManifold.finite_basis(worn),
          side: diameter
        },
        monitor_square: %{
          corners: @monitor,
          basis: ProjectioningManifold.finite_basis(@monitor),
          side: 240
        },
        ring_diameter: diameter,
        tilt: tilt,
        ray: ray,
        signed_gap: dot(sub(center, hd(@monitor)), [0, 0, 1]),
        result: result,
        projected: projected,
        point: if(result == :forward, do: hit.point),
        uv: if(result == :forward, do: hit.uv),
        nearest_edge: if(result == :forward, do: nearest_edge(hit.uv)),
        miss: miss,
        inverse: if(inverse, do: inverse.point),
        inverse_residual: if(inverse, do: norm(sub(inverse.point, center)))
      }
    end)
  end

  defp nearest_edge(uv), do: Enum.min(uv ++ Enum.map(uv, &(1 - &1))) * 240

  defp synthetic_result(_, true, _), do: :covered_corner
  defp synthetic_result(%{inside: true}, false, true), do: :interpenetration
  defp synthetic_result(nil, _, _), do: :parallel

  defp synthetic_result(%{parameter: parameter}, _, _) when parameter <= @epsilon,
    do: :backward

  defp synthetic_result(%{inside: false}, _, _), do: :outside
  defp synthetic_result(_, _, _), do: :forward

  defp synthetic_spans(eye, center, along, across, radius) do
    Enum.map([along, across], fn axis ->
      [a, b] =
        for sense <- [-1, 1] do
          end_point = add(center, scale(axis, sense * radius))
          ProjectioningManifold.incidence(@monitor, eye, sub(end_point, eye)).point
        end

      norm(sub(b, a))
    end)
  end
end
