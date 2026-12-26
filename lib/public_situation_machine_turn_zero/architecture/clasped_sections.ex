defmodule PublicSituationMachineTurnZero.Architecture.ClaspedSections do
  @moduledoc "Source-backed finite tests and reciprocal readings for the CLASPED passage."

  alias PublicSituationMachineTurnZero.Architecture.{
    Bearingings,
    CardRelationings,
    ClaspedPassage,
    InscriptionResolution,
    ProjectioningManifold
  }

  alias PublicSituationMachineTurnZero.Workshop.{RailRecovery, Steeling}

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @inspection Path.expand("../../../docs/architecture/inspectioning/one-working-machine", __DIR__)
  @operating Path.join(@inspection, "operating-witness.json")
  @bridge_source Path.join(@inspection, "seventeenth-f-ledger.json")
  @external_resource @operating
  @external_resource @bridge_source
  @route File.read!(@operating) |> Jason.decode!() |> Map.fetch!("route")
  @bridge File.read!(@bridge_source) |> Jason.decode!() |> Map.fetch!("bridge")

  def references do
    %{
      "Tongue return" => [3.0, 1.0, -3.0],
      "Pan axle underside" => @bridge["mount"]["support"]["pivot"],
      "Station 24" => [3.18, 1.04, -3.02],
      "Valve site" => @route["valve"],
      "Gallery Floor (native trial)" => @route["floor"]
    }
  end

  def valve do
    refs = references()
    [_, lower, _] = refs["Tongue return"]
    [_, upper, _] = refs["Pan axle underside"]

    [onward, valve, upstanding] = valve_sections()

    %{
      references: refs,
      lower: lower,
      upper: upper,
      interval: upper - lower,
      lead_intersection: swept_section(onward, valve, lower),
      station_section: swept_section(onward, valve, upper),
      native_pan: @route["stock"]["cb:seat"]["bounds"],
      relieved_pan: @route["panRelief"],
      native_margin: @route["native"]["minimumSeparatingMargin"],
      relieved_margin: @route["installed"]["minimumSeparatingMargin"],
      relief: [0.30, 0.30],
      gallery_open: true,
      flap: %{
        site: valve["point"],
        lower_edges: swept_section(onward, valve, lower),
        outline: swept_section(onward, valve, Enum.at(valve["point"], 1))
      },
      route: %{
        origin: onward["point"],
        toward: upstanding["point"],
        direction: unit(sub(upstanding["point"], onward["point"])),
        closure_rail: [onward["point"], valve["point"]],
        addresses: Enum.map([onward, valve, upstanding], &ribbon_address(&1["id"]))
      },
      installed_actuation: nil
    }
  end

  @doc "Read the appointed lower closure in the native PAN chart and retain the measured occupied refusal."
  def seat_pan(point, face), do: seat_pan(point, face, valve())

  @doc "Locate the scalar closure divisions on the existing finite /15→/16 witness rail."
  def valve_partition(valve, offsets) do
    [from, toward] = endpoints = valve.route.closure_rail
    [_, height, _] = from
    [_, rise, _] = direction = sub(toward, from)
    [_, [_, pan_top, _]] = valve.native_pan
    parameter = &((&1 - height) / rise)

    cuts =
      Enum.map(offsets, fn offset ->
        t = parameter.(valve.lower + offset)
        %{point: add(from, scale(direction, t)), forward: t, returning: 1 - t}
      end)

    %{
      endpoints: endpoints,
      source: Enum.take(valve.route.addresses, 2),
      cuts: cuts,
      pan_interval: [parameter.(valve.upper), parameter.(pan_top)],
      mounted: nil
    }
  end

  @doc "Read the exact R58 section ONWARD through Valve, beside the original occupied stock."
  def r58_along_axle(chart) do
    valve = valve()
    [onward, _, _] = stations = valve_sections()
    [_, [axle_side, cap, _]] = @route["stock"]["cb:square-axle"]["bounds"]
    partition = valve_partition(valve, [cap - valve.lower, 0, valve.interval])
    sign = &CardRelationings.point(&1, chart)

    %{
      source: "operating-witness.json#/route/ribbon",
      from_to: Enum.map(partition.endpoints, sign),
      return: partition.endpoints |> Enum.reverse() |> Enum.map(sign),
      ordered_sections:
        Enum.zip_with(stations, valve.route.addresses, fn row, address ->
          %{
            id: row["id"],
            address: address,
            center: sign.(row["point"]),
            ordered_four: Enum.map(row["vertices"], sign),
            width_axis: vector(row["width"], chart),
            thickness_axis: vector(row["up"], chart),
            normal: vector(row["normal"], chart)
          }
        end),
      axial_cuts: Enum.map(partition.cuts, &Map.update!(&1, :point, sign)),
      transverse_comparison: %{
        source: "R58 /15 minimum +X edge against cb:square-axle +X face",
        gap: Enum.min_by(onward["vertices"], &hd/1) |> hd() |> Kernel.-(axle_side),
        axis: vector([1, 0, 0], chart)
      },
      pan: seat_pan(valve.references["Station 24"], chart, valve),
      actual_course_authorized: false,
      actual_receipt: nil
    }
  end

  defp valve_sections do
    Enum.filter(
      @route["ribbon"],
      &(&1["id"] in ["Mixing · ONWARD", "Groundward Selectioning Valve", "Mixing · UPSTANDING"])
    )
  end

  @doc "Read the three appointed sections and the distinct projected and occupied conditions."
  def landing_section(face) do
    valve = valve()
    [[_, _, _], [_, axle_top, _]] = @route["stock"]["cb:square-axle"]["bounds"]
    [_, [_, pan_top, _]] = valve.native_pan
    [x, _, z] = valve.references["Tongue return"]

    intervals = [
      {"Mixing Region", axle_top, valve.lower},
      {"Valve closure · LANDING", valve.lower, valve.upper},
      {"Seat Pan", valve.upper, pan_top}
    ]

    %{
      intervals:
        Enum.map(intervals, fn {office, lower, upper} ->
          %{
            office: office,
            from: CardRelationings.point([x, lower, z], face),
            toward: CardRelationings.point([x, upper, z], face),
            extent: upper - lower
          }
        end),
      total_extent: pan_top - axle_top,
      approach: seat_pan(valve.route.origin, face, valve),
      boundary: seat_pan(valve.references["Station 24"], face, valve),
      above: seat_pan(valve.flap.site, face, valve),
      mounted_opening: valve.installed_actuation
    }
  end

  defp seat_pan([_, y, _] = point, face, valve) do
    height = y - valve.lower
    beyond = y - valve.upper

    disposition =
      cond do
        beyond > 1.0e-10 -> "opening above the lower closure"
        beyond < -1.0e-10 -> "appointed lower closure"
        true -> "on the closure boundary"
      end

    %{
      "point" => CardRelationings.point(point, face),
      "source" => "ClaspedSections.references/0 · Tongue return and Pan axle underside",
      "lowerReference" => CardRelationings.point(valve.references["Tongue return"], face),
      "upperReference" => CardRelationings.point(valve.references["Pan axle underside"], face),
      "heightFromTongue" => height,
      "closureExtent" => valve.interval,
      "marginAboveClosure" => beyond,
      "standing" => disposition,
      "projectedContinuationAvailable" => beyond > 1.0e-10 && valve.gallery_open,
      "nativeStation24" => %{
        "point" => CardRelationings.point(valve.references["Station 24"], face),
        "margin" => valve.native_margin,
        "occupiedPassageAvailable" => false,
        "source" => "operating-witness.json#/route/native/refusals/0"
      },
      "independentRelief" => %{"margin" => valve.relieved_margin, "extent" => valve.relief}
    }
  end

  defp ribbon_address(id) do
    index = Enum.find_index(@route["ribbon"], &(&1["id"] == id))
    "/route/ribbon/#{index}"
  end

  def incidence([a, b, _, d], from, toward, face) do
    normal = unit(cross(sub(b, a), sub(d, a)))
    incidence = dot(toward, normal)
    parameter = if abs(incidence) > 1.0e-10, do: dot(sub(a, from), normal) / incidence
    hit = if parameter, do: add(from, scale(toward, parameter))
    chart = &CardRelationings.point(&1, face)

    within =
      if hit do
        Enum.all?([sub(b, a), sub(d, a)], fn edge ->
          coordinate = dot(sub(hit, a), edge) / dot(edge, edge)
          coordinate >= 0 and coordinate <= 1
        end)
      else
        false
      end

    %{
      "origin" => chart.(from),
      "direction" => vector(toward, face),
      "signedIncidence" => incidence,
      "parameter" => parameter,
      "intersection" => hit && chart.(hit),
      "forwardInsideSection" => within && parameter >= 0
    }
  end

  defp swept_section(from, toward, y) do
    Enum.zip_with(from["vertices"], toward["vertices"], fn a, b ->
      ay = Enum.at(a, 1)
      by = Enum.at(b, 1)
      add(a, scale(sub(b, a), (y - ay) / (by - ay)))
    end)
  end

  def gallery_passage do
    @route["nativeRoute"]
    |> Enum.drop_while(&(&1 != @route["floor"]))
    |> Enum.take_while(&(&1 != @route["longhouse"]))
  end

  def course(side) do
    %{
      profile: @route["profile"],
      sections: Enum.map(@route["ribbon"], &section(&1, side)),
      bridge: Enum.map(@bridge["sections"], fn points -> Enum.map(points, &point(&1, side)) end),
      bridge_receiver_difference: @bridge["receiver"]["difference"],
      bridge_supported: @bridge["supports"]["clear"],
      leading_toe: @route["securing"]["leadingToe"]["id"],
      trailing_toe: @route["securing"]["trailingToe"]["id"],
      qualification: "Historical comparison · fitted transitions YELLOW"
    }
  end

  @doc "Read the two addressed Operating Ribbon sections in their filed order."
  def operating_stationings(chart) do
    with [%{"id" => "Above native Pan"} = first, %{"id" => "Far approach"} = last] <-
           Enum.slice(@route["ribbon"], 27, 2) do
      Enum.map([{27, first}, {28, last}], fn {index, row} ->
        signed = section(row, chart)

        Map.merge(signed, %{
          address: "/route/ribbon/#{index}",
          opposite_normal: scale(signed.onward, -1)
        })
      end)
    else
      _ -> []
    end
  end

  defp section(section, side) do
    %{
      id: section["id"],
      center: point(section["point"], side),
      vertices: Enum.map(section["vertices"], &point(&1, side)),
      up: vector(section["up"], side),
      onward: vector(section["normal"], side)
    }
  end

  def footing do
    trial = ProjectioningManifold.one_tenth()
    [a, b] = trial["groundward"]
    [c, d] = trial["mapped"]

    %{
      here: trial["groundward"],
      projection: trial["projected"],
      mapped: trial["mapped"],
      residual: max(norm(sub(a, c)), norm(sub(b, d))),
      native: ProjectioningManifold.projected_footing(ProjectioningManifold.reliable()["here"]),
      native_separation: trial["historicalSeparation"],
      edge: 0.064597105,
      loaded: [-0.008828349, 0.008828349]
    }
  end

  def table(side) do
    measure = @route["support"]
    final_sections = Enum.take(@route["ribbon"], -3)

    %{
      center: point(@route["table"]["center"], side),
      top: @route["table"]["top"],
      underside: 2.98,
      bore: @route["table"]["boreRadius"],
      radius: @route["table"]["radius"],
      contact: measure["lowest"] - measure["top"],
      rim_margin: measure["marginAtRim"],
      bore_exclusion: measure["marginFromBore"],
      levels: @route["level"],
      sections: Enum.map(final_sections, &section(&1, side)),
      cob: point(@route["cobAtTable"], side),
      cob_up: norm(sub(@route["cobAtTable"], @route["tableRim"])),
      upright: 0.008,
      twisted: -0.016,
      raised_twist: 0.007573593
    }
  end

  def receiving_purchase(prior) do
    %{"leadingToe" => first, "trailingToe" => last} = @route["securing"]
    up = first["up"]
    previous = hd(prior["plane"]["basis"])
    inherited = unit(sub(previous, scale(up, dot(previous, up))))
    onward = unit(sub(last["point"], first["point"]))
    origin = [hd(first["point"]), @route["table"]["top"], List.last(first["point"])]

    %{
      "preceding" => prior["index"],
      "precedingAnchor" => get_in(prior, ["anchored", "index"]),
      "precedingBearing" => prior["bearing"],
      "contact" => first["id"],
      "departure" => last["id"],
      "throughFit" => nil,
      "charts" =>
        Map.new(["A", "B"], fn side ->
          from = vector(inherited, side)
          toward = vector(onward, side)
          axis = vector(up, side)
          guide = Bearingings.zeroeth(side)

          {side,
           %{
             "fromHERE" => point(origin, side),
             "toward" => point(add(origin, onward), side),
             "inherited" => from,
             "direction" => toward,
             "axis" => axis,
             "signedDegrees" => Bearingings.signed_angle(from, toward, axis),
             "bearingFromZeroeth" => Bearingings.signed_angle(guide["axis"], toward, axis),
             "zeroeth" => guide
           }}
        end)
    }
  end

  def return_reading(turn, side) do
    square = Steeling.model(Steeling.defaults())
    inscription = InscriptionResolution.model()
    u = square["u_return"]["point"]
    n = RailRecovery.source_sample(inscription, 17.5)
    m = RailRecovery.source_sample(inscription, 18.5)
    zero = Bearingings.zeroeth(side)
    frame = ClaspedPassage.frame(turn)
    reference = frame["center"]

    %{
      letters: Enum.map_join(inscription["letters"], & &1["letter"]),
      u: u,
      n: n.point,
      m: m.point,
      displacement: sub(m.point, n.point),
      zero: zero,
      opposite: scale(zero["axis"], -1),
      frame: Map.new(Map.take(frame, ~w(xt center yt)), fn {k, v} -> {k, point(v, side)} end),
      one_center: point(reference, side),
      exact_return: point(reference, side),
      arc: get_in(turn || %{}, ["anchored", "seven"]),
      projection: get_in(turn || %{}, ["anchored", "wordStanding", side]),
      rest: [6, 8],
      reserved: "U toward the particular opening · Projectioning OVER ACROSS MACHINE"
    }
  end

  def orientation(side) do
    source = InscriptionResolution.model()

    for hand <- [1, -1] do
      candidate = RailRecovery.ribbon(source, hand)
      [first | _] = candidate.twist
      middle = Enum.find(candidate.twist, &(&1.purchase == 18.0))
      last = List.last(candidate.twist)

      %{
        hand: hand,
        frames: Enum.map([first, middle, last], &marker(&1, side)),
        margin: candidate.clearance.minimum_identity_overlay_gallery_margin
      }
    end
  end

  defp marker(frame, side) do
    up = unit(cross(frame.tangent, frame.across))

    %{
      purchase: frame.purchase,
      center: point(frame.point, side),
      leading_toe: point(add(frame.point, scale(frame.tangent, 0.06)), side),
      trailing_toe: point(add(frame.point, scale(frame.tangent, -0.06)), side),
      stationary_up: vector(unit(cross(frame.tangent, frame.base)), side),
      up: vector(up, side),
      down: vector(scale(up, -1), side),
      roll: frame.roll * 180 / :math.pi()
    }
  end

  def point(p, side), do: CardRelationings.point(p, side)
  def vector(v, side), do: sub(point(v, side), point([0, 0, 0], side))

  def footprint(view, side, vertices) do
    # Common signed orthographic charts for each locality. Inputs stay in native World.
    Enum.map(vertices, fn p ->
      [x, y, z] = sub(point(p, side), point(references()["Station 24"], side))

      case view do
        "above" -> [x, z]
        "side" -> [z, -y]
        "below" -> [x, -z]
        "station" -> [x, -y]
      end
    end)
  end
end
