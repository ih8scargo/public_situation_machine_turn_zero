defmodule PublicSituationMachineTurnZero.Architecture.NeedleMixingRegarding do
  @moduledoc "Signed native sections of the Needle, seated Bar and Mixing Region. Mounting remains held."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestNativeIII,
    CardMotor,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    Computatorium,
    EighteenthFiling,
    FurnishingSurface,
    InauguralComingAboard,
    ResponsiveApproach,
    SeatEqualization,
    TheatreStanding,
    TransverseRegarding,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @authority "fe10484e8b8c13ca042d53c4b620afa842d22a6d"
  @needle "priv/grounding/twentieth/twentieth-c-relationings.json#/tongue/needle"
  @seam "priv/grounding/twentieth/twentieth-c-relationings.json#/seam"
  @pivot "priv/grounding/twentieth/continuing-relationings.json#/pivot"
  @ring "docs/engineering/hardening-appliance-hallway/final-readiness/elevation-half/README.md#terminal-elevation-over-across-and-through-seventh"
  @inscription "THIS ONE GIMBALIZINGINGINGABLE PITTONINGING PIVOTING ON-ON THING"
  @turn_delta -0.125

  def read(cards, chart) when chart in ["A", "B"],
    do: read(cards, chart, EighteenthFiling.fetch())

  def read(cards, chart, filing) when chart in ["A", "B"] do
    medium = TraversalingPurchase.medium()
    section = CardThreshold.source()
    valve = ClaspedSections.valve()
    [needle_from, needle_tip] = medium["needle"]

    [mixing_from, valve_point, mixing_toward] = [
      valve.route.origin,
      valve.flap.site,
      valve.route.toward
    ]

    mixing = [mixing_from, valve_point, mixing_toward]
    point = &CardRelationings.point(&1, chart)
    vector = &ClaspedSections.vector(&1, chart)
    datum = CardRelationings.continuing()["pivot"]
    span = norm(sub(needle_tip, needle_from))
    shaft_axis = unit(sub(needle_tip, needle_from))
    upper = sub(mixing_toward, valve_point)
    lower = sub(valve_point, mixing_from)
    [_, seat_y, _] = datum["sacral"]
    seam = Computatorium.reference().seam
    bar = Enum.map(seam, fn [x, _, z] -> [x, seat_y, z] end)
    flange = valve.flap.outline

    %{
      authority: @authority,
      chart: chart,
      standing: :prepared,
      medium: %{
        appointments: medium["standing"],
        seat: point.(medium["seat"]),
        sacral: point.(medium["sacral"]),
        hips: Map.new(medium["hips"], fn {id, native} -> {id, point.(native)} end),
        regarding_eye: point.(medium["eye"]),
        projectioning_light: point.(medium["projectioning"]),
        foot_rest: point.(hd(medium["tongue"]["axle"]))
      },
      stations: [
        station("needle-upper", "Needle upper tip", needle_tip, @needle <> "/shaft/1", chart),
        station("needle-lower", "Needle lower FROM", needle_from, @needle <> "/shaft/0", chart),
        station(
          "mixing-upstanding",
          "SIXTH AT REST · Mixing UPSTANDING",
          mixing_toward,
          List.last(valve.route.addresses),
          chart
        ),
        station(
          "valve",
          "Groundward Selectioning Valve",
          valve_point,
          Enum.at(valve.route.addresses, 1),
          chart
        ),
        station(
          "mixing-onward",
          "SEVENTH · Mixing ONWARD",
          mixing_from,
          hd(valve.route.addresses),
          chart
        )
      ],
      chains: %{
        needle: %{path: Enum.map(medium["needle"], point), span: span, axis: vector.(shaft_axis)},
        sixth: %{
          path: Enum.map([valve_point, mixing_toward], point),
          extent: norm(upper),
          vector: vector.(upper)
        },
        seventh: %{
          path: Enum.map([mixing_from, valve_point], point),
          extent: norm(lower),
          vector: vector.(lower)
        },
        seventh_reverse: %{
          path: Enum.map([valve_point, mixing_from], point),
          vector: vector.(scale(lower, -1)),
          continuation_through_five: nil
        },
        developed_mixing: norm(lower) + norm(upper)
      },
      cushion: cushion(cards, medium["needle"], chart),
      valve: %{
        source: "ClaspedSections.valve/0 · operating-witness.json#/route/ribbon",
        face: Enum.map(flange, point),
        native_pan: ClaspedSections.seat_pan(valve.references["Station 24"], chart),
        enclosure: Enum.at(List.last(valve.native_pan), 1) - valve.upper,
        lower_closure: valve.interval,
        installed_actuation: valve.installed_actuation,
        native_needle: hit(flange, needle_from, shaft_axis, span, chart),
        native_lower: hit(flange, mixing_from, unit(lower), norm(lower), chart),
        native_upper_reverse:
          hit(flange, mixing_toward, unit(scale(upper, -1)), norm(upper), chart)
      },
      bar: %{
        inscription: @inscription,
        source: @pivot,
        seated: Enum.map(bar, point),
        issued_seam: Enum.map(seam, point),
        held: [:out, :up],
        free: :across,
        signed_axis: vector.(datum["upper"]["axis"]),
        fold_limit: datum["upper"]["step"],
        body_lower: %{axis: vector.(datum["lower"]["axis"]), degrees: datum["lower"]["step"]},
        body_upper: %{axis: vector.(datum["upper"]["axis"]), degrees: datum["upper"]["step"]},
        terminal: terminal_roll(vector),
        mounted_joint: nil
      },
      seam: seam_sections(section["seam"], chart),
      origin: originating_course(cards, medium, section, chart, filing),
      comparisons: comparisons([needle_tip, needle_from], mixing, datum, bar, flange, chart),
      shapes: [
        %{office: :needle, points: medium["needle"]},
        %{office: :mixing, points: mixing},
        %{office: :flap, points: flange},
        %{office: :bar, points: bar}
      ],
      prerequisite:
        "The prepared Needle misses the appointed Seat Cushion. Recover the mounted section and both XT supports before qualifying the Valve or independent inverse.",
      ready_for_reclasping: false
    }
  end

  defp cushion(cards, [[x, first_y, z], [x, second_y, z]], chart) do
    air = SeatEqualization.read(cards)["airCourse"]
    [[min_x, min_y, min_z], [max_x, max_y, max_z]] = bounds = air["cushionTrial"]
    nearest_x = max(min_x, min(max_x, x))
    nearest_z = max(min_z, min(max_z, z))
    offset = [nearest_x - x, 0, nearest_z - z]
    overlap = [max(min(first_y, second_y), min_y), min(max(first_y, second_y), max_y)]
    point = &CardRelationings.point(&1, chart)
    [first, opposite] = Enum.map(bounds, point)

    signed_bounds = [
      Enum.zip_with(first, opposite, &min/2),
      Enum.zip_with(first, opposite, &max/2)
    ]

    %{
      appointment: "The Needle pivots ON the Seat Cushion.",
      authority: "12821bd4c151322b8133832e03c69e11844aeae3",
      source: "SeatEqualization.read/1#/airCourse/cushionTrial",
      bounds: signed_bounds,
      pan: air["seatPan"] |> Enum.map(point),
      prepared_pan_interface_area: (max_x - min_x) * (max_z - min_z),
      shaft_vertical_overlap_native: overlap,
      plan_offset: ClaspedSections.vector(offset, chart),
      plan_separation: norm(offset),
      fitted_contact: nil,
      fitted_support: nil,
      permitted_loaded_sweep: nil
    }
  end

  defp station(id, office, native, source, chart) do
    signed = CardRelationings.point(native, chart)

    %{
      id: id,
      office: office,
      source: source,
      point: signed,
      inverse: CardRelationings.native_point(signed, chart),
      eligibility: :prepared_comparison
    }
  end

  defp hit(face, from, toward, span, chart) do
    read = ClaspedSections.incidence(face, from, toward, chart)
    parameter = read["parameter"]
    finite = read["forwardInsideSection"] && parameter <= span + 1.0e-10
    Map.merge(read, %{"signedSpan" => span, "finiteContact" => finite})
  end

  def terminal_orientation(chart) when chart in ["A", "B"],
    do: terminal_roll(&ClaspedSections.vector(&1, chart))

  defp terminal_roll(vector) do
    across = unit([-1, 1, 0])
    along = unit([1, 1, 1])
    transverse = cross(along, across)

    %{
      source: @ring,
      over_across: %{degrees: 135, bearing: vector.(across)},
      roll: %{
        degrees: 180,
        start: Enum.map([across, transverse, along], vector),
        toward: Enum.map([scale(across, -1), scale(transverse, -1), along], vector)
      },
      angular_interchange: :refused
    }
  end

  defp seam_sections(seam, chart) do
    seam["halfSections"]
    |> Enum.with_index(fn section, index ->
      %{
        extent: section["extent"],
        address: @seam <> "/halfSections/#{index}",
        sample_spans: length(section["path"]) - 1,
        points: Enum.map(section["path"], &CardRelationings.point(&1, chart))
      }
    end)
  end

  defp originating_course(cards, medium, section, chart, filing) do
    native = AtRestNativeIII.read(cards, AtRestNativeIII.initial())
    draft = FurnishingSurface.read(cards)
    phase = InauguralComingAboard.phase(cards)
    approach = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
    current = TheatreStanding.current_turn(cards)
    founder = SeatEqualization.read(cards)
    point = &CardRelationings.point(&1, chart)
    under_seat = ResponsiveApproach.source()["cylinder"]

    terrestrial =
      case filing do
        {:ok, filing} -> point.(get_in(filing, ["things", "computer", "point"]))
        _ -> nil
      end

    %{
      groundward: medium["groundward"],
      first_xt: %{
        source: "InauguralComingAboard.seat",
        phase: phase,
        seat_taken: founder["taken"],
        signed_seat: point.(medium["seat"]),
        lateral_door_reference: point.(under_seat["threshold"]),
        filed_terrestrial_comparison: terrestrial,
        mounted: nil
      },
      second_xt: %{
        source: "InauguralComingAboard · exact Door/Pocketing",
        receipt: native.receipt,
        mounted: nil
      },
      roomings:
        Enum.map(
          ResponsiveApproach.doors(%{locality: nil}),
          &Map.take(&1, ~w(id source threshold))
        ),
      current_rooming: approach.locality,
      em_placementing: %{
        reference: draft["draftRegion"],
        held_clasp: draft["clasp"],
        staged: is_map(cards["seventh_staging"])
      },
      slate: %{
        source: "twentieth-c-relationings.json#/slate",
        center: section["slate"]["center"],
        native: section["slate"]["native"],
        keyboard: "Ordinary Stringing",
        cob: "Head/Tail Registrationing"
      },
      term: FurnishingSurface.ordinary_occasion(cards),
      turn: current && current["index"],
      inaugural_half: section["seam"]["half"],
      appointed_needle_increment: @turn_delta,
      installed_needle_increment: nil
    }
  end

  defp comparisons([tip, foot] = shaft, [floor, valve, _], datum, [bar, _], face, chart) do
    center = Enum.at(valve, 1)
    [high, low] = Enum.map(shaft, &Enum.at(&1, 1))
    [low_receiver, upper_receiver] = Enum.map([floor, valve], &Enum.at(&1, 1))
    receiver = [floor, valve]
    reflect = fn pivot -> [2 * pivot - high - low_receiver, 2 * pivot - low - upper_receiver] end
    balanced = (high + low_receiver + low + upper_receiver) / 4
    sign = if chart == "A", do: 1, else: -1
    axis = datum["upper"]["axis"]

    rigid = fn axis, pivot, degrees ->
      mapped = Enum.map(shaft, &rotate(&1, pivot, axis, degrees))
      [mapped_tip, mapped_foot] = mapped

      %{
        mapped: Enum.map(mapped, &CardRelationings.point(&1, chart)),
        errors: Enum.zip_with(mapped, receiver, fn point, target -> norm(sub(point, target)) end),
        finite_valve:
          hit(face, mapped_foot, unit(sub(mapped_tip, mapped_foot)), norm(sub(tip, foot)), chart),
        fitted: false
      }
    end

    [a, b] = receiver
    collar = collar_fold_comparisons(chart)

    %{
      valve_scalar_reflection: %{
        pivot: center,
        errors: Enum.map(reflect.(center), &(&1 * sign)),
        appointed: false
      },
      balanced_scalar_reflection: %{
        pivot: balanced,
        errors: Enum.map(reflect.(balanced), &(&1 * sign)),
        appointed: false
      },
      single_end_mates:
        Enum.map([(high + low_receiver) / 2, (low + upper_receiver) / 2], fn pivot ->
          %{pivot: pivot, errors: Enum.map(reflect.(pivot), &(&1 * sign)), appointed: false}
        end),
      rigid_endpoint_lower_bound: abs(norm(sub(tip, foot)) - norm(sub(a, b))) / 2,
      trial_half_turn_x: rigid.(axis, valve, 180),
      trial_half_turn_z: rigid.([0, 0, 1], valve, 180),
      seated_bar_limit: rigid.(axis, bar, datum["upper"]["step"]),
      seated_bar_out_of_range: rigid.(axis, bar, 180),
      collar_fold: collar
    }
  end

  defp collar_fold_comparisons(chart) do
    reference = Computatorium.reference()
    proposal = FurnishingSurface.ordinary_proposal(CardMotor.initial())

    for scan <- [-2, 2] do
      state = %{ResponsiveApproach.initial() | bar_scan: scan}
      read = TransverseRegarding.read(reference, state, proposal, chart)
      %{degrees: read["foldDegrees"], sight: get_in(read, ["valve", "prospective"])}
    end
  end

  defp rotate(point, origin, axis, degrees),
    do: add(origin, RoomRibbon.rotate(sub(point, origin), axis, degrees * :math.pi() / 180))
end
