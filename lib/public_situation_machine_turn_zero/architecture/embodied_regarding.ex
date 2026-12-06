defmodule PublicSituationMachineTurnZero.Architecture.EmbodiedRegarding do
  @moduledoc "Prepared embodied references and prospective Human PIVOTING in the native chart."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    FurnishingSurface,
    ProjectioningManifold,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @tolerance 1.0e-10

  def read(degrees, datum, pin, face) do
    medium = TraversalingPurchase.medium()
    pivot = medium["sacral"]
    axis = medium["gimbalizing"]["axis"]
    angle = degrees * :math.pi() / 180
    rotate = &RoomRibbon.rotate(&1, axis, angle)
    swing = &add(pivot, rotate.(sub(&1, pivot)))

    fittings = medium["machinePiece"]["fittings"]
    [[eye, eye_tip] | _] = fittings["human-bearing"]
    [[light, light_tip]] = fittings["main-projection"]

    eye = ray(swing.(eye), rotate.(sub(eye_tip, eye)))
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
      "eye" => ray_chart.(eye),
      "sacralRay" => ray_chart.(sacral),
      "light" => ray_chart.(light),
      "rayParameters" => parameters,
      "residual" => residual,
      "cross" => locality && chart.(locality),
      "fourTowardFive" => locality && Enum.map([locality, eye.origin], chart),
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
