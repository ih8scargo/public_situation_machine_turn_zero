defmodule PublicSituationMachineTurnZero.Architecture.ReciprocalOptics do
  @moduledoc """
  Two independently posed sets of seams. All intersections are evaluated
  in the respective local A chart before presentation. A receipt never
  redirects a ray, replays a control or installs a reverse grant.
  """
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRegarding,
    CardRelationings,
    CollarRegistration,
    EmbodiedRegarding,
    FurnishingSurface,
    NinthPerch,
    ProjectioningManifold,
    ResponsiveApproach,
    TerminalBearinging
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, sub: 2, scale: 2, dot: 2, norm: 1, cross: 2, unit: 1]

  @epsilon 1.0e-9

  def local(cards, pose) do
    table = get_in(cards, ["piece", "ordinaryTable"]) || FurnishingSurface.ordinary_table(cards)
    room = ResponsiveApproach.rooming_section(%{pose | locality: table["door"]})
    path = ResponsiveApproach.table_section(pose, room)
    %{degrees: pose.table_tilt, path: path.path, pivot: path.point, door: table["door"]}
  end

  def posed_rays(pose) do
    body = EmbodiedRegarding.read(pose.human_pivot, pose.seated_plane, nil, "A")
    Map.new(~w(eye light), &{&1, Map.take(body[&1], ~w(origin direction))})
  end

  def read(%{projection: projection} = side, purchase) do
    faces = Map.new(AtRestRegarding.standings("A"), &{&1.id, &1.corners})
    ninth = NinthPerch.read()
    [front, rear] = ninth.aperture
    planes = %{four: faces["monitor"], two: faces["two"], front: front, rear: rear}
    sign = &CardRelationings.point(&1, side.chart)
    unmap = &CardRelationings.native_point(&1, side.chart)

    [eye, light] =
      Enum.map(~w(eye light), fn name ->
        %{"origin" => origin, "direction" => direction} = side.rays[name]
        %{source: "EmbodiedRegarding.read/4 · #{name}", origin: origin, direction: direction}
      end)

    aperture_faces = ProjectioningManifold.aperture_widths(eye, light, side.chart).faces

    readings =
      for {name, ray} <- side.rays, into: %{} do
        origin = ray["origin"]
        direction = ray["direction"]
        endpoint = add(origin, direction)

        hits =
          Map.new(planes, fn {key, corners} -> {key, rectangle(corners, origin, direction)} end)

        {name,
         Map.merge(hits, %{
           origin: sign.(origin),
           direction: sub(sign.(endpoint), sign.(origin)),
           inverse_residual:
             max(
               norm(sub(unmap.(sign.(origin)), origin)),
               norm(sub(unmap.(sign.(endpoint)), endpoint))
             ),
           through_ninth_clearance: through_ninth_clearance?(hits),
           table: polygon(projection.path, origin, direction),
           interface: nearest(purchase, origin, direction)
         })}
      end

    %{
      chart: side.chart,
      table_degrees: projection.degrees,
      groundward: sign.(ninth.groundward.origin),
      ninth_flat: sign.(ninth.origin),
      table_pivot: sign.(projection.pivot),
      door: projection[:door],
      archways: TerminalBearinging.offices(),
      near_aperture: aperture_faces.near,
      monitor_stock_near: aperture_faces.monitor_near,
      projected_four: aperture_faces.reliable_four,
      ninth_clearance: %{
        source: ninth.source,
        faces: Enum.map([front, rear], fn corners -> Enum.map(corners, sign) end)
      },
      projected_two: %{
        source: "ProjectioningManifold.reliable/0 · Monitor S-E-A-M",
        seam: Enum.map(ProjectioningManifold.reliable()["seam"], sign)
      },
      sail_cloth: %{
        stock: CollarRegistration.sail_cloth(side.chart),
        regarding_from_ninth: %{
          source: ninth.source,
          corners: Enum.map(ninth.readable.corners, sign),
          normal: sub(sign.(ninth.readable.normal), sign.([0, 0, 0])),
          light_origin: readings["light"].origin
        },
        reciprocal_mount: nil
      },
      readings: readings
    }
  end

  def read(_, _), do: nil

  defp through_ninth_clearance?(%{
         front: %{forward: true, t: front},
         rear: %{forward: true, t: rear}
       }),
       do: abs(front - rear) > @epsilon

  defp through_ninth_clearance?(_), do: false

  defp rectangle(face, p, d) do
    if hit = ProjectioningManifold.incidence(face, p, d) do
      %{
        t: hit.parameter,
        uv: hit.uv,
        inside: hit.inside,
        forward: hit.inside and hit.parameter > @epsilon,
        departure: abs(hit.parameter) < @epsilon,
        signed: hit.signed
      }
    end
  end

  # Use all ordered edges of the local projected rim. The bounding box
  # alone cannot determine a finite crossing near a corner.
  def polygon([a, b, c | _] = path, p, d) do
    n = unit(cross(sub(b, a), sub(c, a)))
    denominator = dot(n, d)

    if abs(denominator) > @epsilon do
      t = dot(n, sub(a, p)) / denominator
      q = add(p, scale(d, t))

      margins =
        for [x, y] <- Enum.chunk_every(path ++ [a], 2, 1, :discard),
            norm(sub(y, x)) > @epsilon,
            do: dot(sub(q, x), unit(cross(n, sub(y, x))))

      margin = Enum.min(margins)

      %{
        t: t,
        margin: margin,
        inside: margin > @epsilon,
        forward: t > @epsilon and margin > @epsilon,
        signed: denominator
      }
    end
  end

  # Minimize over the forward half-ray and bounded segment. Test the
  # unconstrained stationary point plus all three finite boundaries.
  def nearest(%{kind: "line", boundary: [a, b]}, p, d) do
    v = sub(b, a)
    w = sub(p, a)
    dd = dot(d, d)
    vv = dot(v, v)
    dv = dot(d, v)
    dw = dot(d, w)
    vw = dot(v, w)
    determinant = dd * vv - dv * dv

    if dd > @epsilon and vv > @epsilon do
      edges = [
        {0.0, max(0.0, min(1.0, vw / vv))},
        {max(0.0, -dw / dd), 0.0},
        {max(0.0, (dv - dw) / dd), 1.0}
      ]

      candidates =
        if determinant > @epsilon do
          [{(dv * vw - vv * dw) / determinant, (dd * vw - dv * dw) / determinant} | edges]
        else
          edges
        end

      for {t, u} <- candidates, t >= 0 and u >= 0 and u <= 1 do
        distance = norm(sub(add(w, scale(d, t)), scale(v, u)))

        %{
          t: t,
          fraction: u,
          distance: distance,
          forward_hit: t > @epsilon and distance < @epsilon
        }
      end
      |> Enum.min_by(& &1.distance)
    end
  end

  def nearest(_, _, _), do: nil

  def interface(%{readings: %{"light" => %{interface: a}}}, %{
        readings: %{"light" => %{interface: b}}
      })
      when is_map(a) and is_map(b) do
    %{
      order: ~w(A.Eye A.Light B.Light B.Eye),
      same_forward_address:
        a.forward_hit and b.forward_hit and abs(a.fraction - b.fraction) < @epsilon
    }
  end

  def interface(_, _), do: nil
end
