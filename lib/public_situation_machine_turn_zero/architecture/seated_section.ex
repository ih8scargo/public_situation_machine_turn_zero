defmodule PublicSituationMachineTurnZero.Architecture.SeatedSection do
  @moduledoc "Finite native Seat stock and reciprocal XT/YT WEDGING comparisons."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    ClaspedSections,
    Computatorium,
    ProjectioningManifold,
    SeatEqualization,
    TraversalingPurchase,
    UpstandingRegarding
  }

  alias PublicSituationMachineTurnZero.Workshop.CoBuilding

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @authority "7bbd154be9959f0318971b26267b03c6fa813058"
  @tolerance 1.0e-9
  @refusal "The native stock has no registered ONE/TWO load path to ZERO or mounted THERE–HERE binding."

  def read(cards, proposal, regional, body, handle \\ nil) do
    seat = SeatEqualization.read(cards)
    medium = TraversalingPurchase.medium()
    stock = Computatorium.native_world()["stock"]
    pan = stock["cb:seat"]["bounds"]
    back = stock["cb:seat-back"]["bounds"]
    axle = stock["cb:square-axle"]["bounds"]
    cushion = seat["airCourse"]["cushionTrial"]
    [[x_min, lower, rear], [x_max, upper, _]] = pan
    [[ax, ay, az], [bx, by, bz]] = axle
    axle_base = [(ax + bx) / 2, ay, (az + bz) / 2]
    rear_edge = [[x_max, lower, rear], [x_min, lower, rear]]
    bearing = CoBuilding.seat_bearing()
    c = norm([bx - ax, 0, bz - az]) / 2
    inner_margin = bearing.inner_radius * :math.cos(:math.pi() / bearing.sides) - c

    annulus =
      bearing.sides * :math.sin(2 * :math.pi() / bearing.sides) *
        (bearing.outer_radius ** 2 - bearing.inner_radius ** 2) / 2

    sacrum = medium["sacral"]
    zero = medium["zero"]
    here = ProjectioningManifold.reliable()["here"]
    there = UpstandingRegarding.prepared()["preparedThere"]
    projection = regional["variance"]
    inverse = CardRelationings.native_point(projection["currentB"], "B")
    residual = norm(sub(inverse, projection["currentA"]))
    delta = sub(inverse, projection["preparedA"])
    delta = if norm(delta) <= @tolerance, do: [0, 0, 0], else: delta
    table = ClaspedSections.table("A")
    half = Computatorium.measures().footing_here
    axis = hd(here["basis"])
    triangles = Enum.map(rear_edge, &[&1, sacrum, zero])

    rays = %{
      "regarding" => get_in(proposal, ["opticalPurchase", "eye"]) || body["eye"],
      "projectioning" => get_in(proposal, ["opticalPurchase", "projection"]) || body["light"],
      "sacral" => body["sacralRay"]
    }

    %{
      "sourceRevision" => @authority,
      "source" =>
        "source-world.json#/stock · SeatEqualization.read/1 · Bill Fourteenth §§I, XV–XXI",
      "turn" => seat["turn"],
      "occupiedComputationally" => seat["taken"],
      "equalized" => seat["equalized"],
      "tolerance" => @tolerance,
      "seat" => signed(medium["seat"]),
      "sacrum" => signed(sacrum),
      "hips" => Map.new(medium["hips"], fn {side, point} -> {side, signed(point)} end),
      "zero" => signed(zero),
      "nativeStock" => %{
        "backOnPan" => horizontal_contact(pan, back),
        "cushionOnPanTrial" => horizontal_contact(pan, cushion),
        "panRearEdge" => Enum.map(rear_edge, &signed/1),
        "axleSection" => [bx - ax, bz - az],
        "axleToPanGap" => lower - by,
        "oneBearing" => %{
          "source" => "CoBuilding.seat_bearing/0 · cb:pivot-one",
          "from" => signed(bearing.from),
          "toward" => signed(bearing.toward),
          "panFaceArea" => annulus,
          "axleFaceArea" => if(inner_margin > @tolerance, do: 0),
          "axleBoreMargin" => inner_margin,
          "keyedCoupling" => nil
        },
        "axleBaseToZero" => sub(zero, axle_base),
        "panThickness" => upper - lower,
        "oneTwoMountedEdge" => nil,
        "occupiedTransmission" => seat["physicalTransmission"]
      },
      "table" => %{
        "center" => signed(table.center),
        "halves" => [half, half],
        "endpoints" =>
          Enum.map(
            [sub(table.center, scale(axis, half)), add(table.center, scale(axis, half))],
            &signed/1
          )
      },
      "projection" => %{
        "region" => regional["region"],
        "revision" => proposal["draftDigest"],
        "road" => regional["road"],
        "address" => projection["roadAddress"],
        "prepared" => signed(projection["preparedA"]),
        "current" => %{"A" => inverse, "B" => projection["currentB"]},
        "inverseResidual" => residual
      },
      "wedgings" =>
        Enum.zip_with(~w(XT YT), triangles, &side(&1, &2, rays, delta, residual, handle)),
      "preparedBinding" =>
        Enum.zip_with(there["corners"], here["corners"], fn from, toward ->
          %{
            "from" => signed(from),
            "toward" => signed(toward),
            "directedA" => sub(toward, from),
            "sectionTests" =>
              Enum.zip_with(~w(XT YT), triangles, fn side, triangle ->
                ray = %{"origin" => from, "direction" => sub(toward, from)}
                hit = incidence(triangle, ray)

                %{
                  "side" => side,
                  "hit" => hit,
                  "finiteInterior" =>
                    hit["disposition"] == "forward interior comparison" &&
                      hit["parameter"] < 1 - @tolerance
                }
              end)
          }
        end),
      "mountedBinding" => nil,
      "mountedSupport" => nil,
      "refusal" => @refusal
    }
  end

  defp horizontal_contact([[px, _, pz], [qx, top, qz]], [[rx, y, rz], [sx, _, sz]]) do
    {x0, x1} = {max(px, rx), min(qx, sx)}
    {z0, z1} = {max(pz, rz), min(qz, sz)}
    gap = y - top

    %{
      "normalGap" => gap,
      "area" => (x1 - x0) * (z1 - z0),
      "corners" => Enum.map([[x0, y, z0], [x1, y, z0], [x1, y, z1], [x0, y, z1]], &signed/1)
    }
  end

  defp side(name, [a, b, c] = triangle, rays, delta, residual, handle) do
    u = sub(b, a)
    v = sub(c, a)
    cross_product = cross(u, v)
    normal = unit(cross_product)

    %{
      "office" => name,
      "comparison" => Enum.map(triangle, &signed/1),
      "area" => norm(cross_product) / 2,
      "normalA" => normal,
      "normalB" =>
        sub(CardRelationings.point(normal, "B"), CardRelationings.point([0, 0, 0], "B")),
      "signedNormalChange" => if(residual <= @tolerance, do: dot(normal, delta)),
      "handleComparison" =>
        if(handle,
          do: %{
            "station" => handle.station,
            "degrees" => handle.fold,
            "from" => signed(handle.comparison.from),
            "toward" => signed(handle.comparison.toward),
            "signedNormalChange" =>
              dot(normal, sub(handle.comparison.toward, handle.comparison.from))
          }
        ),
      "rays" => Map.new(rays, fn {id, ray} -> {id, incidence(triangle, ray)} end)
    }
  end

  @doc "Classify a directed ray against the strict interior of a finite comparison triangle."
  def incidence([a, b, c], %{"origin" => origin, "direction" => direction}) do
    u = sub(b, a)
    v = sub(c, a)
    plane = cross(u, v)
    magnitude = norm(plane)
    signed = dot(plane, direction)

    cond do
      magnitude <= @tolerance ->
        %{"disposition" => "degenerate section"}

      abs(signed) <= @tolerance * magnitude ->
        %{"disposition" => "parallel or grazing section"}

      true ->
        parameter = dot(plane, sub(a, origin)) / signed
        point = add(origin, scale(direction, parameter))
        offset = sub(point, a)

        [s, t] =
          [cross(offset, v), cross(u, offset)] |> Enum.map(&(dot(&1, plane) / magnitude ** 2))

        disposition =
          cond do
            parameter <= @tolerance ->
              "behind or at origin"

            s <= @tolerance or t <= @tolerance or s + t >= 1 - @tolerance ->
              "outside the finite interior"

            true ->
              "forward interior comparison"
          end

        %{
          "parameter" => parameter,
          "signedIncidence" => signed / magnitude,
          "ordinates" => [s, t],
          "point" => signed(point),
          "disposition" => disposition
        }
    end
  end

  defp signed(point), do: %{"A" => point, "B" => CardRelationings.point(point, "B")}
end
