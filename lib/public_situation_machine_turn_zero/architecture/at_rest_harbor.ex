defmodule PublicSituationMachineTurnZero.Architecture.AtRestHarbor do
  @moduledoc "Signed Harbor, Bellows and Knotting Rail comparisons for the ordinary aperture."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestAxleSection,
    AtRestRegarding,
    AtRestTableGauge,
    Bearingings,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    CollarRegistration,
    Computatorium,
    ConstitutionalAlignment,
    EmbodiedRegarding,
    FurnishingSurface,
    InauguralComingAboard,
    NinthPerch,
    OriginatingStanding,
    ProjectioningManifold,
    ResponsiveApproach,
    RetainedFifth,
    TheatreStanding,
    TransverseCircuit,
    TransverseRegarding,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.RailRecovery

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @operating Path.expand(
               "../../../docs/architecture/inspectioning/one-working-machine/operating-witness.json",
               __DIR__
             )
  @external_resource @operating
  @longhouse @operating
             |> File.read!()
             |> Jason.decode!()
             |> Map.fetch!("route")
             |> Map.take(~w(nativeRoute level actualCourseAuthorized receipt))
  @seam_tolerance 1.0e-9

  def read(sources) do
    world = Computatorium.native_world()
    perch = NinthPerch.read()
    body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
    gauge = AtRestTableGauge.gauge()
    r59 = sources["reciprocal-five"].registration.reciprocal_five
    seat = sources["seat-back"]
    tongue = CardThreshold.source()["tongue"]
    seam = ProjectioningManifold.reliable()["seam"]
    [pocket | _] = CardThreshold.source()["pockets"]
    two = ProjectioningManifold.square(pocket["center"], pocket["basis"], 2)

    %{
      source: "af3e49c5d8dace7fe781a0bd90dc013ab8966f00",
      harbor: harbor(r59, world, gauge, perch, body),
      bellows: bellows(world),
      rail: %{
        title: "KNOTTING RAIL",
        seat_back: seat.registration.corners,
        source: seat.source,
        stitching: "Inherited Stitching beyond present Regard",
        inscription_source: "c26e03c · TurnZeroLive · position TWO Knotting Rail",
        cross: seam,
        working_seam: Computatorium.reference().seam,
        tongue: Map.take(tongue, ~w(footing needle)),
        prepared_front: two["corners"],
        prepared_back: Enum.map(two["corners"], &sub(&1, scale(List.last(two["basis"]), 2))),
        gate: "PENDING UN-BUTTONING",
        acquired_exchange: nil,
        mounted_route: nil
      }
    }
  end

  def wall_source do
    wall = Enum.find(RailRecovery.apparatus(), &(&1.id == "RE-STEP-Wall-FOUR"))
    [width, height, depth] = wall.half
    origin = add(wall.center, [0, 0, depth])
    local = for {u, v} <- [{-1, -1}, {1, -1}, {1, 1}, {-1, 1}], do: [u * width, v * height, 0]

    %{
      id: wall.id,
      origin: origin,
      local: local,
      face: Enum.map(local, &add(&1, origin)),
      half_width: width
    }
  end

  @doc "Re-reference the existing circuit to this Holding's comparative ZERO."
  def seated_circuit(issuance, occurrence, plan, road) do
    source = ResponsiveApproach.source()
    medium = TraversalingPurchase.medium()
    body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
    frame = FurnishingSurface.geometry(0)
    reliable = ProjectioningManifold.reliable()
    valve = ClaspedSections.valve()
    table = Computatorium.registration().optics
    ground = medium["groundward"]
    [world | _] = Computatorium.native_world()["fixed"]["zero_one"]
    [rim, bore | _] = source["table"]["paths"]
    workshop_path = Enum.map(ClaspedSections.course("A").sections, & &1.center)
    longhouse_path = @longhouse["nativeRoute"]

    projectioning_marks =
      Enum.map([1, 2, 3], fn diameter ->
        points =
          Enum.map(
            rim,
            &add(table.finished_table, scale(sub(&1, table.finished_table), diameter / 3))
          )

        {"Projectioning #{diameter}", points,
         "Storybooking steering/closure.mjs · TABLE_DIVISION_DIAMETERS"}
      end)

    places = [
      {"Groundward ZERO", ground, "lawful-relationings.json#/groundward"},
      {"World ZERO", world, "source-world.json#/fixed/zero_one/0"},
      {"Seat ONE", issuance["seat"], "FirstXtLineage.issuing_origin/2 · signed Seat occasion"},
      {"Sacral PITTONING", issuance["sacral"], "lawful-relationings.json#/pivot"},
      {"Seated Eye", body["eye"]["origin"], "EmbodiedRegarding.read/4 · seated registration"},
      {"K", frame.seam_center, "FurnishingSurface.geometry/1 · seated seam"},
      {"W", reliable["guide"]["origin"], "ProjectioningManifold.reliable/0 · Guide origin"},
      {"Valve sample", List.last(valve.route.closure_rail), Enum.at(valve.route.addresses, 1)},
      {"Structural Table", table.structural_table, table.source},
      {"Sounding Cup", medium["soundCup"], "TraversalingPurchase.medium/0 · tongue cup"},
      {"Elected Pocketing", road["receivingFrame"]["center"], road["registration"]}
    ]

    paths =
      [
        {"Gallery Floor", source["floor"] ++ [hd(source["floor"])],
         "responsive-registration.json#/floor"},
        {"Table rim", rim, "responsive-registration.json#/table/paths/0"},
        {"Table bore", bore, "responsive-registration.json#/table/paths/1"},
        {"ON-ON Bar", frame.bar, "Computatorium.reference/0 · transverse Bar"},
        {"Reliable 1.30", [frame.seam_center, reliable["guide"]["origin"]],
         "ProjectioningManifold.reliable/0"},
        {"FIFTH Return", Enum.reverse(TheatreStanding.five_reference()),
         "TheatreStanding.five_reference/0"},
        {"Furnished Road", road["path"], road["registration"]},
        {"Workshop route", workshop_path, "operating-witness.json#/route/ribbon"},
        {"Longhouse route", longhouse_path, "operating-witness.json#/route/nativeRoute"}
      ] ++ projectioning_marks

    approaches =
      Enum.with_index(source["doors"], fn door, index ->
        %{
          id: door["id"],
          threshold: door["threshold"],
          bearing: door["bearing"],
          source: "responsive-registration.json#/doors/#{index}",
          elected:
            "responsive-registration.json#/doors/#{index}/threshold" == occurrence.opening_slice
        }
      end)

    crossing = reliable["monitor"]["corners"]
    road_trace = seam_trace(road["path"], crossing)
    workshop_trace = seam_trace(workshop_path, crossing)

    longhouse_traces =
      for {label, key} <- [{"HERE", "here"}, {"Monitor", "monitor"}, {"Staging", "staging"}] do
        %{face: label, crossings: seam_trace(longhouse_path, reliable[key]["corners"])}
      end

    [%{crossings: here_crossings} | _] = longhouse_traces
    here_contact = Enum.filter(here_crossings, & &1.finite)
    guide = reliable["guide"]["origin"]

    %{
      frame: occurrence.frame,
      opening_slice: occurrence.opening_slice,
      road: occurrence.road,
      turn: plan["from"],
      term: plan["draftDigest"],
      pocket: occurrence.pocket,
      address: occurrence.address,
      bearing: plan["bearing"],
      bearing_source: plan["bearingSource"],
      eye_pivot: get_in(plan, ["opticalPurchase", "pivot"]),
      longhouse: %{
        level: @longhouse["level"],
        authorized: @longhouse["actualCourseAuthorized"],
        receipt: @longhouse["receipt"]
      },
      charts:
        Map.new(["A", "B"], fn chart ->
          signed =
            circuit_chart(chart, ground, places, paths, approaches, %{
              road: road_trace,
              workshop: workshop_trace,
              longhouse: longhouse_traces
            })

          {chart,
           Map.put(
             signed,
             :here_to_guide,
             here_to_guide(here_contact, frame.seam_center, guide, chart)
           )}
        end),
      seam_source: "ProjectioningManifold.reliable/0 · finite Monitor face",
      material_transfer: nil
    }
  end

  defp here_to_guide([%{point: here} = hit], seam, guide, chart) do
    point = &CardRelationings.point(&1, chart)
    vector = &ClaspedSections.vector(&1, chart)

    %{
      here: point.(here),
      guide: point.(guide),
      from_guide: vector.(sub(here, guide)),
      return: vector.(sub(guide, here)),
      from_seam: vector.(sub(here, seam)),
      from_seam_extent: norm(sub(here, seam)),
      reference_extent: norm(sub(guide, seam)),
      station: hit.station,
      support: nil
    }
  end

  defp here_to_guide(_, _, _, _), do: nil

  defp circuit_chart(chart, ground, places, paths, approaches, traces) do
    origin = CardRelationings.point(ground, chart)
    point = &CardRelationings.point(&1, chart)
    trace = &Enum.map(&1, fn hit -> Map.update!(hit, :point, point) end)

    %{
      origin: origin,
      places:
        Enum.map(places, fn {id, native, source} ->
          %{id: id, point: point.(native), offset: sub(point.(native), origin), source: source}
        end),
      paths:
        Enum.map(paths, fn {id, points, source} ->
          %{id: id, points: Enum.map(points, point), source: source}
        end),
      approaches:
        Enum.map(approaches, fn row ->
          row
          |> Map.update!(:threshold, point)
          |> Map.update!(:bearing, &ClaspedSections.vector(&1, chart))
        end),
      road_crossings: trace.(traces.road),
      workshop_crossings: trace.(traces.workshop),
      longhouse_crossings: Enum.map(traces.longhouse, &Map.update!(&1, :crossings, trace))
    }
  end

  defp seam_trace(path, face) do
    segments = Enum.chunk_every(Enum.dedup(path), 2, 1, :discard)
    last = length(segments)

    {hits, extent} =
      Enum.map_reduce(Enum.with_index(segments, 1), 0, fn {[from, toward], ordinal}, station ->
        direction = sub(toward, from)
        length = norm(direction)
        hit = ProjectioningManifold.incidence(face, from, direction)

        crossing =
          case hit do
            %{parameter: raw}
            when raw >= -@seam_tolerance and
                   (raw < 1 - @seam_tolerance or
                      (ordinal == last and raw <= 1 + @seam_tolerance)) ->
              t = min(1, max(0, raw))

              %{
                point: add(from, scale(direction, t)),
                finite: hit.inside,
                segment: ordinal,
                parameter: t,
                return_parameter: 1 - t,
                station: station + t * length,
                direction: if(hit.signed > 0, do: :positive, else: :negative)
              }

            _ ->
              nil
          end

        {crossing, station + length}
      end)

    for %{} = hit <- hits, do: Map.put(hit, :return_station, extent - hit.station)
  end

  @doc "Read the flat Table and transverse Regard of the same elected native course."
  def reciprocal_regarding(cards, occurrence, plan, road, string, cob) do
    pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
    reference = Computatorium.reference()
    curve = TransverseRegarding.locked_curve(reference, pose, plan, "A")
    arc = Bearingings.arc(curve.approaching, "A")
    seat = occurrence.charts["A"].seat.from
    basis = plan["plane"]["basis"]
    axes = Computatorium.axes()
    finished = Computatorium.registration().optics.finished_table
    radius = ClaspedSections.table("A").radius
    marks = Enum.map(0..3, &add(finished, scale(axes.across, 2 * radius * &1 / 3 - radius)))
    rooms = AtRestRegarding.standings("A")
    [two, four | _] = rooms
    fifth = FurnishingSurface.geometry(0).fifth
    wall = TransverseCircuit.longhouse_wall()
    filed_circuit = TransverseCircuit.ordinary("A", "forward").legs
    rays = receiving_rays(plan, road, wall.face["corners"])
    collar = receiving_collar(cards, plan, road)
    material_yt = collar && collar["ytTowardYt"]

    locative =
      InauguralComingAboard.terminal_succession(cards, occurrence.holding, road, material_yt)

    seam = CardThreshold.source()["seam"]
    eighth = Enum.flat_map(seam["halfSections"], & &1["path"]) |> Enum.dedup()
    fifth_and_receiver = [fifth, road["receivingFrame"]["center"]]
    tail_contact = get_in(string, ["receiving", "finite", "contact"])
    ribbon = Enum.map(ClaspedSections.course("A").sections, & &1.center)
    ribbon_hits = seam_trace(ribbon, plan["plane"]["corners"])
    neutral = neutral_collar(seat)
    neutral_trial = CollarRegistration.ordered_comparison(neutral, "A")
    claim = %{seat: seat, pose: pose, occurrence: occurrence, neutral: neutral, elected: collar}
    pull = pulling_read(cards, plan, string, claim)

    %{
      frame: occurrence.frame,
      opening_slice: occurrence.opening_slice,
      pocket: occurrence.pocket,
      address: occurrence.address,
      road: road["registration"],
      term: plan["draftDigest"],
      turn: plan["from"],
      material_contact: nil,
      pulling: pull,
      purchase_comparison: purchase_comparison(neutral_trial, radius),
      terminal_succession: locative,
      charts:
        Map.new(["A", "B"], fn chart ->
          point = &CardRelationings.point(&1, chart)
          vector = &ClaspedSections.vector(&1, chart)
          path = &Enum.map(&1, point)
          optical = signed_receiving_rays(rays, chart)

          {chart,
           %{
             table: %{
               source: "Computatorium.registration/0 · finished Table across the filed THREE",
               marks: path.(marks),
               returning: path.(Enum.reverse(marks)),
               normal: vector.(axes.up),
               across: vector.(axes.across),
               native_tilt: pose.table_tilt
             },
             cob_rise: path.(cob.rise),
             half_ahead: cob.prospective && path.(cob.prospective),
             two: %{source: two.source, points: path.(two.corners), size: [two.width, two.height]},
             four: %{
               source: four.source,
               points: path.(four.corners),
               size: [four.width, four.height]
             },
             out_from_five: path.(fifth_and_receiver),
             filed_circuit:
               Enum.map(filed_circuit, fn leg ->
                 outbound = path.([leg.from, leg.toward])

                 %{
                   title: leg.title,
                   source: leg.source,
                   span: leg.span,
                   outbound: outbound,
                   returning: Enum.reverse(outbound)
                 }
               end),
             oag_axes: Map.new(axes, fn {id, axis} -> {id, vector.(axis)} end),
             transverse: %{
               source: curve.source,
               station: curve.station,
               degrees: curve.degrees,
               held: point.(curve.held),
               axis: vector.(curve.axis),
               developed: arc["developed"],
               chord: arc["chord"],
               approaching: path.(curve.approaching),
               returning: path.(curve.returning),
               seat_origin: point.(seat),
               receiving_basis: Enum.map(basis, vector),
               local: Enum.map(curve.approaching, &CardThreshold.chart(&1, seat, basis)),
               physical_traversal: nil
             },
             optical: optical,
             attachment:
               if(collar,
                 do: %{
                   comparison: CollarRegistration.ordered_comparison(collar, chart),
                   matched: collar["valve"]["matchedAttachment"],
                   cloth_source: collar["cupToCollar"]["sailclothSource"],
                   transport_residual: collar["cupToCollar"]["inverseResidual"]
                 }
               ),
             material_yt:
               if(material_yt,
                 do: %{
                   source: "CollarRegistration.prospective/3 · elected receiving YT",
                   outbound: path.(material_yt),
                   returning: path.(Enum.reverse(material_yt)),
                   mounted: nil
                 }
               ),
             seventh: %{
               office: "SEVENTH · prepared material-facing receiver",
               source: road["registration"],
               aperture: path.(plan["plane"]["corners"]),
               finite: string["receiving"]["finite"]["standing"],
               tail_contact: signed_contact(tail_contact, point),
               ribbon_source: "operating-witness.json#/route/ribbon · archival centerline",
               ribbon_crossings: Enum.map(ribbon_hits, &Map.update!(&1, :point, point)),
               head: point.(string["head"]["projected"]["point"]),
               tail: point.(string["tail"]["point"]),
               mounted: nil
             },
             eighth: %{
               office: "EIGHTH · continuing filed SEAM",
               source: "twentieth-c-relationings.json#/seam/halfSections",
               phase: seam["eighth"],
               points: path.(eighth),
               returning: path.(Enum.reverse(eighth))
             }
           }}
        end)
    }
  end

  defp neutral_collar(seat) do
    [first | _] = InauguralComingAboard.pockets(InauguralComingAboard.prepared())

    plane =
      ProjectioningManifold.receiving(
        first,
        [0, 0],
        0,
        ProjectioningManifold.inherited_plane(nil)
      )

    CollarRegistration.prospective(%{"plane" => plane}, %{"nativePin" => seat}, "A")
  end

  defp purchase_comparison(%{"planeSeparation" => normal, "finiteParallel" => finite}, radius)
       when is_map(finite) do
    half = ResponsiveApproach.source()["pointer"]["extent"]
    lateral = abs(finite["signedLateralExcess"])
    reliable_lateral = :math.sqrt(radius * radius - half * half)
    depth_shortfall = half - abs(normal)
    transverse_shortfall = radius - finite["parallelLineDistance"]
    change = transverse_shortfall - depth_shortfall
    inclination = :math.atan2(abs(normal), lateral) * 180 / :math.pi()
    reliable_inclination = :math.atan2(half, reliable_lateral) * 180 / :math.pi()

    %{
      one: %{reference: half, measured: abs(normal), shortfall: depth_shortfall, nominal: 0.01},
      seventh: %{
        reference: radius,
        measured: finite["parallelLineDistance"],
        shortfall: transverse_shortfall,
        nominal: 0.07
      },
      difference: change,
      nominal_difference: 0.06,
      residual: change - 0.06,
      lateral: lateral,
      reliable_lateral: reliable_lateral,
      inclination: inclination,
      reliable_inclination: reliable_inclination,
      inclination_difference: inclination - reliable_inclination
    }
  end

  defp purchase_comparison(_, _), do: nil

  defp pulling_read(cards, plan, string, claim) do
    reference = Computatorium.reference()
    waistband = TransverseRegarding.waistband(reference, claim.pose, plan)
    pointable = OriginatingStanding.read()["pointing"]
    guide = ProjectioningManifold.reliable()["guide"]["origin"]
    frame = FurnishingSurface.geometry(0)
    ray = plan["plane"]["materialTowardHERE"]
    structural_five = NinthPerch.read().optics.five_control.from
    finite = string["receiving"]["finite"]

    gauge_purchase =
      if finite["standing"] == "finite comparative contact", do: finite["contact"].point

    pointing_purchase =
      case claim.pose.pointer do
        %{cob: from, tip: toward} -> [from, toward]
        _ -> nil
      end

    turn = TheatreStanding.current_turn(cards)

    %{
      why:
        "The R62 Wall/PITON departure and a finite FIVE section signed to the retained Tail are required for an occupied pull. P1 needs the same carrier's bodily origin and thickness. P5 needs its supported Valve exit, ordered Collar entry and Horn continuation.",
      actual_pull: nil,
      neutral_reference: Map.take(claim.neutral["pocket"], ~w(source sourceTurn sourceAddress)),
      elected_reference:
        claim.elected && Map.take(claim.elected["pocket"], ~w(source sourceTurn sourceAddress)),
      grip_station: waistband.station,
      grip_degrees: waistband.fold,
      charts:
        Map.new(["A", "B"], fn chart ->
          point = &CardRelationings.point(&1, chart)
          path = &Enum.map(&1, point)
          mounted_five = RetainedFifth.read(cards, turn, chart)
          [bar_a, bar_b] = reference.bar

          {chart,
           %{
             neutral: CollarRegistration.ordered_comparison(claim.neutral, chart),
             elected: CollarRegistration.ordered_comparison(claim.elected, chart),
             zero: point.(claim.seat),
             ground: claim.occurrence.charts[chart].ground.from,
             toward_here: ray && path.(ray),
             toward_here_return: ray && path.(Enum.reverse(ray)),
             what_for_bar: path.([frame.seam_center, guide]),
             transverse_bar: path.(reference.bar),
             bar_extent: norm(sub(bar_b, bar_a)),
             grip: point.(waistband.grip),
             scissoring: Enum.map(waistband.squares, path),
             structural_five: point.(structural_five),
             filed_five: path.(TheatreStanding.five_reference()),
             purchasing_five_reference: point.(frame.fifth),
             gauge_purchase: gauge_purchase && point.(gauge_purchase),
             pointable: path.(pointable["outComparison"]),
             pointing_purchase: pointing_purchase && path.(pointing_purchase),
             pointable_source: pointable["source"],
             material_five: mounted_five && mounted_five.purchase["fifthPoint"]
           }}
        end)
    }
  end

  defp signed_contact(%{point: native, parameter: parameter, inside: inside}, point),
    do: %{point: point.(native), parameter: parameter, inside: inside}

  defp signed_contact(%{"point" => native, "parameter" => parameter, "inside" => inside}, point),
    do: %{point: point.(native), parameter: parameter, inside: inside}

  defp signed_contact(_, _), do: nil

  defp receiving_collar(cards, plan, road) do
    alignment = ConstitutionalAlignment.read(cards, "A")
    key = plan["pocket"]
    address = plan["address"]

    with %{
           "pocket" => %{"source" => ^key, "sourceAddress" => ^address},
           "ytTowardYt" => [terminal, _]
         } = collar <- CollarRegistration.prospective(plan, alignment, "A"),
         true <- norm(sub(terminal, road["receivingFrame"]["center"])) < @seam_tolerance do
      collar
    else
      _ -> nil
    end
  end

  defp receiving_rays(plan, road, wall) do
    key = plan["pocket"]
    address = plan["address"]

    with %{"pocket" => ^key, "address" => ^address, "face" => "A", "target" => target} = aim <-
           plan["opticalPurchase"],
         true <- norm(sub(target, road["receivingFrame"]["center"])) < @seam_tolerance do
      %{
        target: target,
        source: aim["source"],
        angle: aim["includedAngle"],
        eye: finite_ray(aim["eye"], target, wall),
        light: finite_ray(aim["projection"], target, wall)
      }
    else
      _ -> nil
    end
  end

  defp finite_ray(ray, target, wall) do
    origin = ray["origin"]
    hit = ProjectioningManifold.incidence(wall, origin, sub(target, origin))

    %{
      origin: origin,
      direction: ray["direction"],
      addressed_face: ray["receiving"],
      monitor: ray["aperture"],
      wall: hit,
      wall_on_segment: match?(%{inside: true, parameter: t} when t > 0 and t <= 1, hit)
    }
  end

  defp signed_receiving_rays(nil, _), do: nil

  defp signed_receiving_rays(%{eye: eye, light: light} = read, chart) do
    point = &CardRelationings.point(&1, chart)
    vector = &ClaspedSections.vector(&1, chart)
    target = point.(read.target)

    ray = fn source ->
      origin = point.(source.origin)

      %{
        path: [origin, target],
        returning: [target, origin],
        direction: vector.(source.direction),
        addressed_face:
          source.addressed_face && Map.update!(source.addressed_face, "point", point),
        monitor: source.monitor && Map.update!(source.monitor, "point", point),
        wall: source.wall && Map.update!(source.wall, :point, point),
        wall_on_segment: source.wall_on_segment
      }
    end

    %{
      target: target,
      source: read.source,
      angle: read.angle,
      eye: ray.(eye),
      light: ray.(light),
      source_separation: norm(sub(eye.origin, light.origin)),
      physical_passage: nil
    }
  end

  @doc "Regard the filed Eye and Light against the same finite Pocketing as the elected aim."
  def pretend_miss(
        %{"pocket" => key, "address" => address, "plane" => %{"center" => center}} = plan,
        %{"key" => key, "footprint" => face, "basis" => basis, "halfSpans" => spans},
        %{"source" => key, "sourceAddress" => address, "point" => point}
      ) do
    with %{"pocket" => ^key, "address" => ^address, "face" => "A", "target" => target} = aim <-
           plan["opticalPurchase"],
         true <- norm(sub(target, center)) < 1.0e-9 and norm(sub(point, center)) < 1.0e-9 do
      body = EmbodiedRegarding.read(aim["pivot"], aim["monitorDatum"], nil, "A")
      axle = AtRestAxleSection.read()

      %{
        office: "Oscillationing Airiness Gauge · Observationing Harbor",
        source: aim["source"],
        axle: Map.take(axle, [:source, :origin, :basis]),
        center: center,
        face: face,
        interval: Enum.map(spans, &[-&1, &1]),
        rays: %{
          eye: miss_ray(body["eye"], aim["eye"], face, center, basis),
          light: miss_ray(body["light"], aim["projection"], face, center, basis)
        },
        physical_passage: nil
      }
    else
      _ -> nil
    end
  end

  def pretend_miss(_, _, _), do: nil

  defp miss_ray(%{"origin" => origin, "direction" => direction}, aimed, face, center, basis) do
    hit = ProjectioningManifold.incidence(face, origin, direction)

    %{
      origin: origin,
      direction: direction,
      hit: hit,
      forward: match?(%{parameter: t} when t > 0, hit),
      received: match?(%{inside: true, parameter: t} when t > 0, hit),
      deviation: hit && CardThreshold.chart(hit.point, center, basis),
      aimed: aimed["receiving"]
    }
  end

  def four_reference([from, four, three]) do
    wall = wall_source()
    basis = ProjectioningManifold.chord_basis(unit(sub(from, three)))
    face = Enum.map(wall.local, &CardThreshold.resolve(&1, four, basis))

    returned =
      Enum.map(face, fn point ->
        point
        |> reciprocal()
        |> CardRelationings.native_point("B")
        |> CardThreshold.chart(four, basis)
        |> add(wall.origin)
      end)

    off = add(four, scale(hd(basis), wall.half_width + 0.1))

    %{
      source_id: wall.id,
      source_face: wall.face,
      face: face,
      basis: basis,
      center: ProjectioningManifold.incidence(face, from, sub(four, from)),
      off_face: ProjectioningManifold.incidence(face, from, sub(off, from)),
      inverse_residual: Enum.zip_with(returned, wall.face, &norm(sub(&1, &2))) |> Enum.max()
    }
  end

  @doc "Read the prepared Wall reference for the authorized Furnishing Tip inquiry."
  def issuing_reference(sources, chart) do
    structural = sources["reciprocal-five"]
    prepared_route = structural.registration.reciprocal_five
    [toward, _, from] = prepared_route
    wall = four_reference(prepared_route)
    project = &CardRelationings.point(&1, chart)
    reading = &Map.update!(&1, :point, project)
    through = ProjectioningManifold.incidence(wall.face, from, sub(toward, from))

    %{
      office: "Furnishing · YT TOWARD YT",
      appointment:
        "THROUGH THE CENTER of the RE-STEPPING WALL FROM HERE · TWO to FIVE BY WAY OF SEVEN",
      source: structural.source,
      chart: chart,
      wall: wall.source_id,
      wall_office: "THROUGHBY · along through toward Purchasing Surfacing",
      prepared_route: Enum.map(Enum.reverse(prepared_route), project),
      prepared_basis: Enum.map(wall.basis, &ClaspedSections.vector(&1, chart)),
      prepared_through: %{
        from: project.(from),
        wall: reading.(through),
        toward: project.(toward)
      },
      boundary: Enum.map(wall.face, project),
      center: reading.(wall.center),
      shifted: reading.(wall.off_face),
      inverse_residual: wall.inverse_residual,
      fitted_contact: nil,
      finite_passage: %{
        entrance: nil,
        through_section: nil,
        departure: nil,
        terminal_purchase: nil
      }
    }
  end

  defp harbor(r59, world, gauge, perch, body) do
    [g0, g1] = gauge.section
    axle = world["stock"]["cb:square-axle"]["bounds"]

    %{
      r59: r59,
      b: Enum.map(r59, &reciprocal/1),
      reverse: Enum.reverse(r59),
      four: four_reference(r59),
      axle: axle,
      axle_top: axle |> List.last() |> Enum.at(1),
      screen_mount: nil,
      gauge: %{
        source: gauge.source,
        section: gauge.section,
        bounds: gauge.stock["bounds"],
        seat_back: segment_interval(g0, g1, gauge.stock["bounds"])
      },
      ninth: %{
        from: perch.origin,
        eye: perch.optics.eye,
        light: perch.optics.aimed_light,
        direct_five: perch.optics.five_control
      },
      sacrum: body["sacral"],
      hips: [body["hips"]["left"], body["hips"]["right"]]
    }
  end

  defp segment_interval(from, to, [low, high]) do
    intervals =
      Enum.zip([from, sub(to, from), low, high])
      |> Enum.map(fn {origin, direction, lo, hi} ->
        Enum.sort([(lo - origin) / direction, (hi - origin) / direction])
      end)

    [
      Enum.max([0 | Enum.map(intervals, &hd/1)]),
      Enum.min([1 | Enum.map(intervals, &List.last/1)])
    ]
  end

  defp bellows(world) do
    [clear, stopped | _] = CardThreshold.source()["bellows"]
    [_, _, z] = clear["reference"]
    sections = for id <- ["eight", "six"], into: %{}, do: {id, slice(world[id], z)}
    edge = [hd(sections["eight"]), List.last(sections["eight"])]

    %{
      source: "twentieth-c-relationings.json#/bellows",
      clear: clear,
      blocked: stopped,
      sections: sections,
      outer_rim: %{
        source: "source-world.json#/eight",
        endpoints: edge,
        reciprocal: Enum.map(edge, &reciprocal/1),
        mounted_wedging: nil
      },
      four_join: nil
    }
  end

  defp slice([[left, bottom, _], [right, top, _]], z) do
    [[left, bottom, z], [right, bottom, z], [right, top, z], [left, top, z]]
  end

  defp reciprocal(point), do: CardRelationings.point(point, "B")
end
