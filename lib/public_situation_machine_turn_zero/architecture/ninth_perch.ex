defmodule PublicSituationMachineTurnZero.Architecture.NinthPerch do
  @moduledoc "The Groundward mounting of the finite NINTH and its independent flat and optical registers."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CivicInstrument,
    Computatorium,
    EmbodiedRegarding,
    ProjectioningManifold,
    ResponsiveApproach
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @id "ninth-perch"
  @source "NinthPerch.read/0 · Thirty-First issued NINTH · mounting/1"

  defp mounting do
    world = Computatorium.native_world()
    stock = world["stock"]
    [[left, _, front], _, [right, crown, _], _] = ResponsiveApproach.source()["screens"]["perch"]
    [[axle_left, ground, _], [axle_right, _, _]] = stock["cb:square-axle"]["bounds"]
    [[_, _, monitor_front], [_, monitor_top, monitor_back]] = stock["cb:monitor"]["bounds"]
    stile = clean(axle_right - axle_left)
    backing = clean(monitor_back - monitor_front)
    back = clean(front + stile)
    plate_back = clean(front + backing)
    left_inside = clean(left + stile)
    right_edge = clean(right - 2 * stile)
    right_inside = clean(right_edge - stile)
    divider_left = clean(axle_left - stile)
    sill = clean(monitor_top + stile)
    read_bottom = clean(sill + stile)
    read_top = clean(crown - stile)

    supports = [
      section("left-stile", [left, ground, front], [left_inside, crown, back]),
      section("right-stile", [right_inside, ground, front], [right_edge, crown, back]),
      section("sill", [left_inside, sill, front], [right_inside, read_bottom, back]),
      section("header", [left_inside, read_top, front], [right_inside, crown, back]),
      section("divider", [divider_left, read_bottom, front], [axle_left, read_top, back])
    ]

    plate =
      section("presentationing-stock", [left_inside, read_bottom, front], [
        divider_left,
        read_top,
        plate_back
      ])

    readable = %{
      id: "ninth-flat",
      normal: [0, 0, -1],
      basis: [[-1, 0, 0], [0, 1, 0], [0, 0, -1]],
      corners: [
        [divider_left, read_bottom, front],
        [left_inside, read_bottom, front],
        [left_inside, read_top, front],
        [divider_left, read_top, front]
      ],
      thickness: backing
    }

    # Both finite openings must receive. The front drawing alone omits axial clearance.
    aperture = [
      rectangle(axle_left, right_inside, read_bottom, read_top, front),
      rectangle(axle_left, right_inside, read_bottom, read_top, back)
    ]

    %{
      supports: supports,
      plate: plate,
      readable: readable,
      aperture: aperture,
      origin: middle(readable.corners)
    }
  end

  def origin, do: mounting().origin

  def read do
    world = Computatorium.native_world()
    stock = world["stock"]

    %{supports: supports, plate: plate, readable: readable, aperture: aperture, origin: origin} =
      mounting()

    [_low, [_, _, eight_front]] = world["eight"]
    body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
    eye = body["eye"]["origin"]
    light = body["light"]["origin"]
    upper = Computatorium.ninth_join()
    eight = eight_section(aperture, eye, eight_front)
    table = Computatorium.registration().optics.structural_table
    five = add(table, scale(unit(sub(table, eye)), 1.5))
    geometric_rays = aperture ++ [eight]

    optics = %{
      eye: passage(eye, upper.opening, geometric_rays),
      aimed_light: passage(light, upper.opening, geometric_rays),
      reciprocal_eye: passage(upper.opening, eye, Enum.reverse(aperture)),
      upper_inherited: passage(upper.perch, upper.opening, geometric_rays),
      five_control: passage(five, upper.opening, geometric_rays)
    }

    [left_foot, right_foot | _] = supports
    ground_foot = hd(world["fixed"]["post"])
    [[table_left, table_bottom, _], [table_right, table_top, _]] = stock["cb:table"]["bounds"]

    %{
      id: @id,
      source: @source,
      origin: origin,
      readable: readable,
      plate: plate,
      supports: supports,
      aperture: aperture,
      eighth: eight,
      eighth_reference: upper.opening,
      optics: optics,
      groundward: %{
        origin: ground_foot,
        seat: body["seat"],
        eye: eye,
        contacts: Enum.map([left_foot, right_foot], &footprint/1),
        here: ProjectioningManifold.reliable()["here"],
        toward: ProjectioningManifold.reliable()["monitor"],
        seat_back: stock["cb:seat-back"]["bounds"]
      },
      reciprocal: reciprocal(readable, aperture, eight),
      protected: %{
        boxes:
          Map.take(stock, ~w(cb:seat cb:seat-back cb:monitor cb:glass cb:square-axle))
          |> Map.new(fn {id, datum} -> {id, datum["bounds"]} end),
        table: %{
          center: table,
          radius: (table_right - table_left) / 2,
          levels: [table_bottom, table_top]
        },
        inherited_cross: CivicInstrument.source()["cross"]["point"]
      },
      ancestry: %{
        flat: "responsive-registration.json#/screens/perch",
        groundward: "source-world.json#/fixed/post/0",
        stile: "source-world.json#/stock/cb:square-axle",
        plate: "source-world.json#/stock/cb:monitor",
        eighth: upper.reference,
        folder: "Grounding.read/1 · signed Holding",
        file: "Grounding.Cabinet · verified current material"
      }
    }
  end

  def reciprocal_regard do
    from = origin()
    [two, zero] = Enum.map([2, 0], &Enum.at(Computatorium.vertical_rail().stations, &1).point)
    direction = unit(sub(zero, two))
    signed_from = CardRelationings.point(from, "B")
    origin_b = CardRelationings.point([0, 0, 0], "B")

    %{
      from: from,
      away: two,
      toward: zero,
      direction: direction,
      fromB: signed_from,
      towardB: CardRelationings.point(zero, "B"),
      directionB: sub(CardRelationings.point(direction, "B"), origin_b),
      residual: norm(sub(from, CardRelationings.native_point(signed_from, "B"))),
      source: "NinthPerch.read/0 · Computatorium.vertical_rail/0 · CardRelationings.point/2"
    }
  end

  @doc "Keep the EIGHTH reference, the upper downward Regard and the FOUR face test distinct."
  def wharf_regard(perch, %{source: source, registration: %{"corners" => four}}, chart) do
    sign = &CardRelationings.point(&1, chart)
    eye = perch.optics.eye
    upper = perch.optics.upper_inherited

    incidence =
      case ProjectioningManifold.incidence(four, eye.from, sub(eye.toward, eye.from)) do
        nil -> nil
        hit -> Map.update!(hit, :point, sign)
      end

    %{
      chart: chart,
      outing: %{
        office: "OUTING AMONG WITH",
        tuple_position: 5,
        tuple_source: "priv/tuple/canonical_tuple_positions.md · Purchase Surface",
        eighth: sign.(perch.eighth_reference),
        source: perch.ancestry.eighth,
        outgoing_course: nil
      },
      through_four: %{
        from: sign.(eye.from),
        toward: sign.(eye.toward),
        face: source,
        incidence: incidence,
        finite_forward: match?(%{inside: true, parameter: t} when t > 0 and t <= 1, incidence)
      },
      down_from_ninth: %{
        from: sign.(upper.from),
        toward: sign.(upper.toward),
        source: perch.ancestry.eighth,
        rise: Enum.at(upper.toward, 1) - Enum.at(upper.from, 1),
        through: upper.through
      }
    }
  end

  defp eight_section([near, far], eye, z) do
    projected =
      Enum.map([near, far], fn corners ->
        [low, _, high, _] = Enum.map(corners, &at_depth(eye, &1, z))
        {low, high}
      end)

    lower = projected |> Enum.map(&elem(&1, 0)) |> Enum.zip_with(&Enum.max/1)
    upper = projected |> Enum.map(&elem(&1, 1)) |> Enum.zip_with(&Enum.min/1)
    [left, bottom, _] = lower
    [right, top, _] = upper
    rectangle(left, right, bottom, top, z)
  end

  defp at_depth(from, toward, z) do
    [_, _, depth] = from
    delta = sub(toward, from)
    fraction = (z - depth) / Enum.at(delta, 2)
    add(from, scale(delta, fraction))
  end

  defp passage(from, toward, sections) do
    delta = sub(toward, from)
    hits = Enum.map(sections, &ProjectioningManifold.incidence(&1, from, delta))

    %{
      from: from,
      toward: toward,
      hits: hits,
      through: Enum.all?(hits, &match?(%{inside: true, parameter: t} when t >= 0 and t <= 1, &1))
    }
  end

  defp reciprocal(readable, aperture, eight) do
    point = &CardRelationings.point(&1, "B")
    reverse = &CardRelationings.native_point(&1, "B")
    points = readable.corners ++ Enum.concat(aperture) ++ eight
    residual = points |> Enum.map(&norm(sub(&1, reverse.(point.(&1))))) |> Enum.max()

    %{
      readable: Enum.map(readable.corners, point),
      aperture: Enum.map(aperture, &Enum.map(&1, point)),
      eighth: Enum.map(eight, point),
      normal: sub(point.(readable.normal), point.([0, 0, 0])),
      residual: residual
    }
  end

  defp footprint(%{bounds: [[left, y, near], [right, _, far]]}),
    do: [[left, y, near], [right, y, near], [right, y, far], [left, y, far]]

  defp middle([low, _, high, _]), do: scale(add(low, high), 0.5)
  defp section(id, low, high), do: %{id: id, bounds: [low, high]}

  defp rectangle(left, right, bottom, top, z),
    do: [[left, bottom, z], [right, bottom, z], [right, top, z], [left, top, z]]

  defp clean(value), do: Float.round(value * 1.0, 12)
end
