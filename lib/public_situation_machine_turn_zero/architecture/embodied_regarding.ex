defmodule PublicSituationMachineTurnZero.Architecture.EmbodiedRegarding do
  @moduledoc "Prepared embodied references and prospective Human PIVOTING in the native chart."

  alias PublicSituationMachineTurnZero.Architecture.{
    Bearingings,
    CardRelationings,
    CardThreshold,
    Computatorium,
    FurnishingSurface,
    ProjectioningManifold,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @tolerance 1.0e-10

  @doc "The registered FROM TWO body, issuing Letter and distinct NINTH and Nozzle references."
  def appointed(medium, origins, perch, chart) do
    geometry = origins.transverse
    screen = geometry.issue_monitor.native
    [eye, eye_tip] = hd(medium["machinePiece"]["fittings"]["human-bearing"])
    chest = origins.human.landmark.native
    [mouth | _] = hd(CardThreshold.source()["paths"]["c-voice"])
    [lower, upper] = Computatorium.native_world()["stock"]["cb:glass"]["bounds"]
    [x, y, z] = scale(add(lower, upper), 0.5)
    [left, bottom, _] = lower
    [right, top, _] = upper
    glass = [[left, bottom, z], [right, bottom, z], [right, top, z], [left, top, z]]
    point = &CardRelationings.point(&1, chart)

    screen_offset = fn from ->
      delta = sub(point.(screen), point.(from))
      %{signed: delta, extent: norm(delta)}
    end

    center = [x, y, z]
    issuing_hit = ProjectioningManifold.incidence(glass, eye, sub(screen, eye))
    fixed_hit = ProjectioningManifold.incidence(glass, eye, sub(eye_tip, eye))

    %{
      source:
        "TraversalingPurchase.medium/0 · Human body source; TwoZeroLocalities.read/3 · issuing chart",
      body: %{
        locality: "FROM TWO",
        seat: point.(medium["seat"]),
        sacral: point.(medium["sacral"]),
        hips: Map.new(medium["hips"], fn {office, native} -> {office, point.(native)} end),
        eye: point.(eye),
        chest: point.(chest),
        mouth: point.(mouth),
        to_screen: %{
          seat: screen_offset.(medium["seat"]),
          sacral: screen_offset.(medium["sacral"]),
          eye: screen_offset.(eye),
          chest: screen_offset.(chest)
        }
      },
      letter: %{
        address: [0, 0],
        orthogonal_steps: geometry.monitor.chart_corner,
        unit_chart: geometry.pocket.full_two_offset,
        stock: geometry.monitor.offset,
        stock_corner: geometry.monitor.lower_left.signed,
        finite_pocket: geometry.pocket.finite_offset,
        issuing_center: point.(screen)
      },
      glass: %{
        center: point.(center),
        issuing_ray: Enum.map([eye, screen], point),
        issuing_hit: signed_hit(issuing_hit, point),
        issuing_residual: sub(point.(issuing_hit.point), point.(center)),
        fixed_eye_hit: signed_hit(fixed_hit, point)
      },
      ninth: %{source: perch.source, origin: point.(perch.origin)},
      openings: %{
        human: Map.take(origins.human, [:office, :issue_point, :issue_basis, :embodied_to_axial]),
        machine: Map.drop(origins.machine, [:axial_comparison])
      }
    }
  end

  def receiving(pocket, address, degrees, face, datum \\ "monitorPlane") do
    body = read(degrees, datum, nil, "A")
    target = CardThreshold.pocket_reference(pocket, address, "A")["point"]
    reliable = ProjectioningManifold.reliable()
    slate = CardThreshold.source()["slate"]
    shift = [0, 0, slate[datum] - slate["monitorPlane"]]
    aperture = Enum.map(reliable["monitor"]["corners"], &add(&1, shift))
    eye = aimed(body["eye"]["origin"], target, pocket["footprint"], aperture)
    projection = aimed(body["light"]["origin"], target, pocket["footprint"], aperture)
    up = ProjectioningManifold.bearing_axis()
    eye_delta = sub(target, eye.origin)
    eye_level = sub(eye_delta, scale(up, dot(eye_delta, up)))
    guide = reliable["guide"]["axis"]
    bearing = Bearingings.signed_angle(cross(guide, up), eye_level, up)

    received = directed?(eye.receiving) && directed?(projection.receiving)
    monitor = monitor_obstruction(eye, projection, aperture, reliable, datum)

    sign = &CardRelationings.point(&1, face)

    %{
      "face" => face,
      "pivot" => degrees,
      "source" =>
        "twentieth-c-relationings.json#/pockets · civic-registration.json#/registration",
      "address" => address,
      "pocket" => pocket["key"],
      "target" => sign.(target),
      "eye" => signed_ray(eye, sign),
      "projection" => signed_ray(projection, sign),
      "sacral" => sign.(body["sacral"]),
      "invariantCamera" => sign.(body["camera"]),
      "bearing" => if(face == "A", do: bearing, else: -bearing),
      "includedAngle" => angle(eye.direction, projection.direction),
      "directedReceiving" => received,
      "monitorDatum" => datum,
      "monitorThrough" => monitor["geometricThrough"],
      "monitorObstruction" => monitor
    }
  end

  defp aimed(origin, target, footprint, aperture) do
    delta = sub(target, origin)

    %{
      origin: origin,
      direction: unit(delta),
      receiving: ProjectioningManifold.incidence(footprint, origin, delta),
      aperture: ProjectioningManifold.incidence(aperture, origin, delta)
    }
  end

  defp signed_ray(ray, sign) do
    %{
      "origin" => sign.(ray.origin),
      "direction" => sub(sign.(ray.direction), sign.([0, 0, 0])),
      "receiving" => signed_hit(ray.receiving, sign),
      "aperture" => signed_hit(ray.aperture, sign)
    }
  end

  defp signed_hit(nil, _), do: nil

  defp signed_hit(hit, sign) do
    for {key, value} <- %{hit | point: sign.(hit.point)}, into: %{} do
      {Atom.to_string(key), value}
    end
  end

  defp directed?(%{inside: true, signed: signed, parameter: parameter}),
    do: signed < 0 && abs(parameter - 1) < @tolerance

  defp directed?(_), do: false

  defp monitor_obstruction(eye, projection, [corner | _], reliable, datum) do
    normal = List.last(reliable["monitor"]["basis"])
    eye_side = dot(sub(eye.origin, corner), normal)
    light_side = dot(sub(projection.origin, corner), normal)
    separated = eye_side > @tolerance && light_side <= @tolerance
    eye_through = between?(eye.aperture)
    light_through = between?(projection.aperture)
    joint_through = eye_through && light_through

    %{
      "office" => "Appointed obstruction",
      "source" => "ProjectioningManifold.reliable/0 · monitor · CardThreshold.source/0 · slate",
      "datum" => datum,
      "eyeSignedDepth" => eye_side,
      "projectionSignedDepth" => light_side,
      "separatedOrigins" => separated,
      "eyeBetween" => eye_through,
      "projectionBetween" => light_through,
      "geometricThrough" => joint_through,
      "throughAvailable" => false,
      "verified" => separated && !joint_through
    }
  end

  defp between?(%{inside: true, parameter: t}), do: t > @tolerance && t < 1 - @tolerance
  defp between?(_), do: false

  defp angle(from, toward) do
    :math.atan2(norm(cross(from, toward)), dot(from, toward)) * 180 / :math.pi()
  end

  def read(degrees, datum, pin, face) do
    medium = TraversalingPurchase.medium()
    pivot = medium["sacral"]
    axis = medium["gimbalizing"]["axis"]
    angle = degrees * :math.pi() / 180
    rotate = &RoomRibbon.rotate(&1, axis, angle)
    swing = &add(pivot, rotate.(sub(&1, pivot)))

    fittings = medium["machinePiece"]["fittings"]
    hips = hip_sections(medium, swing)
    cup = medium["soundCup"]
    [[seated_eye, eye_tip] | _] = fittings["human-bearing"]
    [[light, light_tip]] = fittings["main-projection"]

    bar = sub(eye_tip, seated_eye)
    eye = ray(swing.(seated_eye), rotate.(bar))
    sacral = ray(pivot, rotate.(medium["wedging"]["sacralToCenter"]))
    light = ray(light, sub(light_tip, light))

    %{cross: locality, residual: residual, parameters: parameters} = resolve(eye, sacral)
    chart = &CardRelationings.point(&1, face)
    direction = &sub(chart.(&1), chart.([0, 0, 0]))
    slate = CardThreshold.source()["slate"]
    reliable = ProjectioningManifold.reliable()
    monitor = reliable["monitor"]
    [xt, yt, _] = reliable["here"]["basis"]
    [_, _, normal] = monitor["basis"]
    frame = FurnishingSurface.geometry(0)

    pane =
      if locality do
        offset = [0, 0, slate[datum] - slate["monitorPlane"]]
        center = add(locality, offset)
        square = ProjectioningManifold.square(center, monitor["basis"], monitor["extent"])

        %{
          "center" => chart.(center),
          "normal" => direction.(normal),
          "corners" => Enum.map(square["corners"], chart),
          "uprightDegrees" => 90,
          "seatedDistance" => abs(dot(sub(center, medium["seat"]), normal))
        }
      end

    ray_chart = fn %{origin: origin, direction: toward} ->
      %{"origin" => chart.(origin), "direction" => direction.(toward)}
    end

    %{
      "face" => face,
      "degrees" => degrees,
      "axis" => direction.(axis),
      "seat" => chart.(medium["seat"]),
      "sacral" => chart.(pivot),
      "hips" => Map.new(medium["hips"], fn {side, point} -> {side, chart.(swing.(point))} end),
      "hipSections" =>
        Enum.map(hips, &Map.update!(&1, "vertices", fn vertices -> Enum.map(vertices, chart) end)),
      "hipRegistration" => %{
        "source" =>
          "civic-registration.json#/registration/hips · thirds on the retained transverse segment",
        "axis" => direction.(axis),
        "groundward" => chart.(pivot),
        "seat" => chart.(medium["seat"]),
        "cup" => chart.(swing.(cup)),
        "reClasping" => [chart.(swing.(cup)), chart.(pivot), chart.(medium["seat"])]
      },
      "eye" => ray_chart.(eye),
      "eyeBar" => %{
        "source" => "TraversalingPurchase.medium/0#/machinePiece/fittings/human-bearing/0",
        "units" => "EX-TENT",
        "origin" => chart.(seated_eye),
        "tip" => chart.(eye_tip),
        "direction" => direction.(unit(bar)),
        "length" => norm(bar),
        "poseOffset" => direction.(sub(eye.origin, seated_eye)),
        "independentMotion" => "HELD"
      },
      "sacralRay" => ray_chart.(sacral),
      "light" => ray_chart.(light),
      "rayParameters" => parameters,
      "residual" => residual,
      "cross" => locality && chart.(locality),
      "seatedEyeComparison" => locality && Enum.map([locality, eye.origin], chart),
      "prospectiveReturn" =>
        locality &&
          %{
            "xtToXt" => Enum.map([locality, add(locality, scale(rotate.(xt), 6))], chart),
            "xtTowardYt" => Enum.map([locality, add(locality, scale(rotate.(yt), 6))], chart)
          },
      "reReferencedPlane" => pane,
      "quadrangularHeight" => %{
        "squares" => Enum.map([frame.upper, frame.lower], &Enum.map(&1, chart)),
        "sharedEdge" => Enum.map(frame.seam, chart),
        "resolution" => locality && chart.(locality)
      },
      "acquiredPin" => pin && chart.(pin),
      "prospectiveNeedle" => pin && Enum.map([pin, add(pin, scale(eye.direction, 6))], chart),
      "flatMonitor" => chart.(slate["center"]),
      "camera" => chart.(frame.camera)
    }
  end

  defp hip_sections(medium, swing) do
    pivot = medium["sacral"]
    left = medium["hips"]["left"]
    span = sub(medium["hips"]["right"], left)
    bases = for station <- 0..3, do: add(left, scale(span, station / 3))

    bases
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.with_index()
    |> Enum.map(fn {[from, toward], index} ->
      %{
        "id" => "hip-section-#{index + 1}",
        "materialAddress" => "/registration/hips · third/#{index}",
        "vertices" => Enum.map([pivot, from, toward, pivot], swing)
      }
    end)
  end

  @doc "Regard the finite native hip sections from registered TWO toward their common PITTONING."
  def toward_sacral(body, from, chart) when chart in ~w(A B) do
    pivot = body["sacral"]
    direction = sub(pivot, from)
    sections = Enum.map(body["hipSections"], &sacral_section(&1, from, direction))

    %{
      source: "EmbodiedRegarding.read/4 · ordered native hip thirds",
      from: from,
      toward: pivot,
      direction: direction,
      extent: norm(direction),
      inverse_a: %{
        from: CardRelationings.native_point(from, chart),
        toward: CardRelationings.native_point(pivot, chart)
      },
      sections: sections
    }
  end

  defp sacral_section(%{"vertices" => [pivot, a, b, pivot]} = section, from, direction) do
    first = sub(a, pivot)
    second = sub(b, pivot)
    normal = unit(cross(first, second))
    signed = dot(direction, normal)
    u = unit(first)

    incidence =
      if abs(signed) > @tolerance do
        parameter = dot(sub(pivot, from), normal) / signed
        point = add(from, scale(direction, parameter))

        if norm(sub(point, pivot)) < @tolerance and abs(parameter - 1) < @tolerance do
          %{parameter: parameter, point: point, signed: signed, locality: "shared finite vertex"}
        end
      end

    %{
      id: section["id"],
      source: section["materialAddress"],
      origin: pivot,
      vertices: [pivot, a, b],
      basis: [u, cross(normal, u), normal],
      area: norm(cross(first, second)) / 2,
      incidence: incidence
    }
  end

  defp ray(origin, direction), do: %{origin: origin, direction: unit(direction)}

  defp resolve(%{origin: eye, direction: u}, %{origin: sacral, direction: v}) do
    between = sub(sacral, eye)
    normal = cross(u, v)
    denominator = dot(normal, normal)

    if denominator > @tolerance do
      t = dot(cross(between, v), normal) / denominator
      s = dot(cross(between, u), normal) / denominator
      point = add(eye, scale(u, t))
      residual = norm(sub(point, add(sacral, scale(v, s))))

      %{
        cross: if(t >= 0 && s >= 0 && residual < @tolerance, do: point),
        residual: residual,
        parameters: [t, s]
      }
    else
      %{cross: nil, residual: norm(cross(between, u)), parameters: nil}
    end
  end
end
