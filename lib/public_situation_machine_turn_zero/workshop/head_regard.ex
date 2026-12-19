defmodule PublicSituationMachineTurnZero.Workshop.HeadRegard do
  @moduledoc "Detached, signed Head Regarding in the existing ROOM rehearsal."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestTableGauge,
    CardRelationings,
    Computatorium,
    ProjectioningManifold,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.{RoomFromHere, RoomRibbon}

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @source "docs/architecture/inspectioning/machine-atlas/third/human/body-witness.json"
  @body_path Path.expand("../../../" <> @source, __DIR__)
  @external_resource @body_path
  @body @body_path |> File.read!() |> Jason.decode!()
  @up [0, 1, 0]
  @step 7.5
  @limit 15

  def initial, do: %{"A" => 0, "B" => 0}

  def change(angles, side, action) when side in ~w(A B) do
    angle = Map.fetch!(angles, side)

    next =
      case action do
        "pull" -> angle - @step
        "push" -> angle + @step
        "return" -> 0
        _ -> nil
      end

    if is_number(next) and abs(next) <= @limit do
      {:ok, Map.put(angles, side, next)}
    else
      {:error, :outside_head_regard}
    end
  end

  def change(_, _, _), do: {:error, :outside_head_regard}

  def read(angles) do
    fixed = ProjectioningManifold.reliable()["here"]
    gauge = AtRestTableGauge.gauge()
    medium = TraversalingPurchase.medium()
    [[light, light_tip]] = medium["machinePiece"]["fittings"]["main-projection"]

    [[left, low, near], [right, high, far]] =
      Computatorium.native_world()["stock"]["cb:glass"]["bounds"]

    depth = (near + far) / 2
    glass = [[left, low, depth], [right, low, depth], [right, high, depth], [left, high, depth]]
    center = scale(add(hd(glass), Enum.at(glass, 2)), 0.5)
    a = side(@body["landmarks"], [0, 0, 1], angles["A"], "A", glass, center)
    b = side(@body["reciprocalLandmarks"], [0, 0, -1], angles["B"], "B", glass, center)

    %{
      source: @source,
      held: %{
        square: fixed,
        gauge: gauge,
        seat: medium["seat"],
        sacral: medium["sacral"],
        hips: medium["hips"]
      },
      sides: [a, b],
      forward_ray_angle: separation(a.direction, b.direction),
      glass: %{center: center, corners: glass},
      light: %{from: light, toward: light_tip},
      pretend_relay:
        Enum.find(RoomFromHere.projection_offices(), &(&1.id == "apparatus:pretend-projection"))
    }
  end

  defp side(body, direction, degrees, chart, glass, glass_center) do
    pivot = body["neck"]
    angle = degrees * :math.pi() / 180
    rotate = &RoomRibbon.rotate(&1, @up, angle)

    moved =
      Map.new(~w(head eye Lear Rear mouth), &{&1, add(pivot, rotate.(sub(body[&1], pivot)))})

    ray = rotate.(direction)
    sign = &CardRelationings.point(&1, chart)
    ray_origin = moved["eye"]
    hit = ProjectioningManifold.incidence(glass, ray_origin, ray)

    %{
      chart: chart,
      degrees: degrees,
      pivot: sign.(pivot),
      lower: sign.(body["hip"]),
      axis: sub(sign.(add(pivot, @up)), sign.(pivot)),
      eye: sign.(ray_origin),
      glass_origin: sign.(glass_center),
      signed_direction: sub(sign.(add(ray_origin, ray)), sign.(ray_origin)),
      direction: ray,
      incidence:
        if(hit, do: %{point: sign.(hit.point), forward: hit.parameter > 0, inside: hit.inside}),
      plan: %{
        pivot: plan(pivot, pivot),
        head: plan(moved["head"], pivot),
        eye: plan(ray_origin, pivot),
        mouth: plan(moved["mouth"], pivot),
        ears: Enum.map(~w(Lear Rear), &plan(moved[&1], pivot)),
        ray_tip: plan(add(ray_origin, scale(ray, 0.19)), pivot)
      }
    }
  end

  defp plan([x, _, z], [px, _, pz]), do: %{x: 110 + 340 * (x - px), y: 110 - 340 * (z - pz)}

  defp separation(a, b), do: :math.atan2(norm(cross(a, b)), dot(a, b)) * 180 / :math.pi()
end
