# Run with the isolated synthetic CR130 harness on 3ec878c9.
defmodule ChairWitness do
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestSeatBack,
    CardRelationings,
    Computatorium,
    EmbodiedRegarding,
    FurnishingSurface,
    ProjectioningManifold,
    ResponsiveApproach,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, sub: 2, scale: 2, norm: 1, dot: 2, cross: 2, unit: 1]

  defp close(a, b) do
    true = norm(sub(a, b)) < 1.0e-9
  end

  defp turn(p, o, axis, theta), do: add(o, RoomRibbon.rotate(sub(p, o), axis, theta))
  defp at([a, b, _, d], u, v), do: add(a, add(scale(sub(b, a), u), scale(sub(d, a), v)))
  defp hit(c, o, p), do: ProjectioningManifold.incidence(c, o, sub(p, o))

  defp ray(r),
    do: %{origin: r["origin"], direction: r["direction"], source: "EmbodiedRegarding.read/4"}

  def test(c, sources, holding, id) do
    {unit_name, s, theta, location, glass_offset} =
      case id do
        :first -> {"ft", 1.0, 0.37, [2, 1, 4], 0.0}
        :second -> {"m", 0.5, -0.71, [-3, 0.5, 2], 0.85}
      end

    m = TraversalingPurchase.medium()
    seat = m["seat"]
    rot = fn p, t -> RoomRibbon.rotate(p, [0, 1, 0], t) end
    room = fn p -> add(location, scale(rot.(sub(p, seat), theta), s)) end
    back = fn p -> add(seat, rot.(scale(sub(p, location), 1 / s), -theta)) end
    [one, two] = AtRestSeatBack.read(c, sources).receivers

    for choice <- [one, two] do
      {:ok, %{reference: ref}} = AtRestSeatBack.elect(c, sources, holding, choice.key)

      {:ok, measured} =
        AtRestSeatBack.measure(ref, %{
          "unit" => unit_name,
          "six" => to_string(6 * s),
          "range" => ""
        })

      for side <- ~w(A B) do
        frame = ref.charts[side]
        native = &CardRelationings.native_point(&1, side)
        eye = native.(frame.eye["origin"])
        point = native.(measured.charts[side].native)
        close(point, choice.target)
        close(back.(room.(point)), point)
        close(room.(point), add(room.(eye), scale(rot.(sub(point, eye), theta), s)))
        nil = frame.cup_reference.placement

        IO.inspect(
          {id, side, choice.ordinal, frame.cup_reference.hit.parameter,
           frame.cup_reference.hit.inside, room.(point)},
          label: "seat"
        )
      end
    end

    wall = ProjectioningManifold.reliable()["monitor"]["corners"]
    # Synthetic finite Glass centered near the Chair perpendicular, with an independent depth.
    center = add(seat, [glass_offset, 0, 1.8])

    glass =
      ProjectioningManifold.square(center, [[1, 0, 0], [0, 1, 0], [0, 0, 1]], 1.2)["corners"]

    [a, b, _, d] = plane = Enum.map(glass, room)
    normal = unit(cross(sub(b, a), sub(d, a)))
    separation = dot(sub(a, location), normal)
    foot = add(location, scale(normal, separation))
    close(back.(foot), add(seat, [0, 0, 1.8]))
    %{inside: inside} = hit(plane, location, foot)
    true = inside == (id == :first)
    IO.inspect({id, unit_name, separation, foot, inside}, label: "perpendicular")

    for side <- ~w(A B) do
      signed = &CardRelationings.point(&1, side)
      boundary = Enum.map(wall, signed)
      cross_read = ProjectioningManifold.crossing_regard(sources["projectioning-crossing"], side)
      nil = cross_read.installed_crossing
      nil = cross_read.common_square_binding
      16 = Enum.sum(Enum.map(cross_read.local_squares, &length(&1.corners)))

      if id == :first do
        IO.inspect(
          {side, boundary, cross_read.circuit, Enum.map(cross_read.native_squares, & &1.id)},
          label: "crossing"
        )
      end

      for degrees <- 0..90 do
        body = EmbodiedRegarding.read(degrees, "monitorPlane", nil, "A")
        eye = body["eye"]["origin"]
        origin = signed.(eye)

        counts =
          for i <- 0..16, j <- 0..16, reduce: {0, 0, 0} do
            {inner, rim, through} ->
              target = at(wall, i / 16, j / 16)

              %{parameter: t, uv: [u, v], point: p, inside: strict} =
                hit(boundary, origin, signed.(target))

              true = abs(t - 1) < 1.0e-9 and abs(u - i / 16) < 1.0e-9 and abs(v - j / 16) < 1.0e-9
              close(CardRelationings.native_point(p, side), target)
              rh = hit(Enum.map(wall, room), room.(eye), room.(target))
              close(back.(rh.point), target)
              true = strict == (i in 1..15 and j in 1..15)
              g = hit(plane, room.(eye), room.(target))

              {inner + if(strict, do: 1, else: 0), rim + if(strict, do: 0, else: 1),
               through + if(g.inside and g.parameter > 0 and g.parameter < 1, do: 1, else: 0)}
          end

        {225, 64, _} = counts
        target = at(boundary, 0.5, 0.5)

        %{parameter: negative, inside: true} =
          hit(boundary, origin, sub(scale(origin, 2), target))

        true = negative < 0

        nil =
          ProjectioningManifold.incidence(
            boundary,
            origin,
            sub(hd(boundary), List.last(boundary))
          )

        %{inside: false, parameter: positive} = hit(boundary, origin, at(boundary, 1.1, 0.5))
        true = positive > 0

        if degrees in [0, 45, 90] and side == "A" do
          faces =
            ProjectioningManifold.aperture_widths(ray(body["eye"]), ray(body["light"]), side).faces

          IO.inspect(
            {id, degrees, eye, counts,
             Enum.map(faces, fn {k, f} ->
               {k, f.native_depth,
                for(r <- [:eye, :light], do: f.hits[r] && {f.hits[r].parameter, f.hits[r].inside})}
             end)},
            label: "sweep",
            limit: :infinity
          )
        end
      end
    end
  end

  def compare(sources) do
    alias PublicSituationMachineTurnZero.Architecture.{AtRestHarbor, InauguralComingAboard}
    native = AtRestHarbor.four_reference(sources["reciprocal-five"].registration.reciprocal_five)

    true =
      native.center.inside and not native.off_face.inside and native.inverse_residual < 1.0e-9

    IO.inspect({native.source_id, native.face, native.center.point}, label: "material reference")

    IO.inspect(Map.take(sources["pointingable"].registration, [:from, :toward, :axis, :extent]),
      label: "ruler"
    )

    IO.inspect(Computatorium.native_world()["stock"]["cb:monitor"]["bounds"], label: "stock")
    wall = ProjectioningManifold.reliable()["monitor"]["corners"]
    x = sources["projectioning-crossing"].registration["corners"]

    for plane <- [wall, x], side <- ~w(A B) do
      signed = &CardRelationings.point(&1, side)
      boundary = Enum.map(plane, signed)

      for degrees <- 0..90, source <- [:eye, :camera], i <- 0..4, j <- 0..4 do
        body = EmbodiedRegarding.read(degrees, "monitorPlane", nil, "A")
        o = signed.(if source == :eye, do: body["eye"]["origin"], else: body["camera"])
        q = signed.(at(plane, i / 4, j / 4))
        %{parameter: t, uv: [u, v]} = hit(boundary, o, q)
        true = abs(t - 1) < 1.0e-8 and abs(u - i / 4) < 1.0e-8 and abs(v - j / 4) < 1.0e-8
        %{parameter: back} = hit(boundary, q, o)
        true = abs(back) < 1.0e-8
      end
    end

    for datum <- ~w(nearPlane monitorPlane farPlane),
        p <- InauguralComingAboard.pockets(InauguralComingAboard.prepared()) do
      rows =
        for deg <- 0..90 do
          [a, b] =
            for side <- ~w(A B), do: EmbodiedRegarding.receiving(p, [0, 0], deg, side, datum)

          true = abs(a["bearing"] + b["bearing"]) < 1.0e-9
          close(a["target"], CardRelationings.native_point(b["target"], "B"))
          h = a["eye"]["aperture"]

          {a["directedReceiving"], a["monitorThrough"], h["inside"],
           h["parameter"] > 0 and h["parameter"] < 1}
        end

      IO.inspect({datum, p["key"], Enum.frequencies(rows)}, label: "pocket rays")
    end
  end

  def pivot do
    body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
    IO.inspect(Map.take(body, ~w(eye camera seat sacral hips light)), label: "body")
    IO.inspect(Computatorium.axes(), label: "axes")
    zero = ResponsiveApproach.initial()
    rest = ResponsiveApproach.table_section(zero, nil)
    wall = ProjectioningManifold.reliable()["monitor"]["corners"]
    IO.inspect({rest.point, rest.axis}, label: "table")

    for angle <- 0..90 do
      state = ResponsiveApproach.command(zero, "tip-table", %{"delta" => angle})
      moved = ResponsiveApproach.table_section(state, nil)
      rad = :math.pi() * angle / 180

      for {p, q} <- Enum.zip(rest.path, moved.path),
          do: close(p, turn(q, rest.point, rest.axis, -rad))

      ^rest =
        ResponsiveApproach.table_section(
          ResponsiveApproach.command(state, "tip-table", %{"delta" => -angle}),
          nil
        )
    end

    # Discrete workshop square controls only. No Table-to-Wall attachment presumed.
    for step <- [-1, 0, 1] do
      f = FurnishingSurface.geometry(step)

      for {p, q} <- Enum.zip(f.upper ++ f.lower, f.pivot_upper ++ f.pivot_lower) do
        close(p, turn(q, f.seam_center, f.axis, -f.pivot * :math.pi() / 180))
      end

      [a, b, _, d] = f.pivot_upper
      normal = unit(cross(sub(b, a), sub(d, a)))

      offsets =
        for p <- [body["seat"], body["sacral"], body["eye"]["origin"], body["camera"]] do
          {dot(sub(p, a), normal), hit(f.pivot_upper, p, add(p, normal)).uv}
        end

      IO.inspect({step, f.seam, f.pivot, offsets}, label: "prepared")
      ^wall = ProjectioningManifold.reliable()["monitor"]["corners"]
    end
  end
end

ChairWitness.pivot()

ChairWitness.compare(
  Map.new(PublicSituationMachineTurnZero.Architecture.AtRestScene.read().things, &{&1.id, &1})
)

marker = "    [r, other] = seat.receivers"

[before_text, after_text] =
  String.split(File.read!(Path.join(__DIR__, "earline-annex-xxv.exs")), marker)

Code.eval_string(
  before_text <>
    marker <>
    "\n    ChairWitness.test(c,sources,holding,if(p == issuer,do: :first,else: :second))\n" <>
    after_text
)
