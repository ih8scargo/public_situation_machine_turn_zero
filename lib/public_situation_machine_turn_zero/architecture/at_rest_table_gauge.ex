defmodule PublicSituationMachineTurnZero.Architecture.AtRestTableGauge do
  @moduledoc "The invariant Table, retained Gauge sources and reciprocal Flat comparisons."

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    CardMotor,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    Computatorium,
    ConjointZero,
    FurnishingSurface,
    HeadTailRegistration,
    NinthPerch,
    ProjectioningManifold,
    ResponsiveApproach,
    SameMaterialSource,
    SeamContacts,
    TheatreStanding,
    TwoArrows,
    UpstandingRegarding
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @office "docs/architecture/inspectioning/one-working-machine/fourteenth-gauge-office.json"
  @gauge_file Path.expand("../../../#{@office}", __DIR__)
  @external_resource @gauge_file
  @gauge @gauge_file |> File.read!() |> Jason.decode!()
  @eighth_source "docs/architecture/constitutional-invariants/eighth-geometry-expectations.json"
  @eighth_file Path.expand("../../../#{@eighth_source}", __DIR__)
  @external_resource @eighth_file
  @eighth @eighth_file |> File.read!() |> Jason.decode!()
  @sections_source "priv/grounding/twentieth/twentieth-c-relationings.json"
  @what_for "FOR REGARDING WHAT'S STANDING OUT-ABOUT THE TABLE FROM HERE, BY-WAY-OF STANDING UP UPON THE TABLE, FOR MY REGARDING FROM HERE."
  @rise 0.5

  def toy_station do
    %{
      station: "toy-box/rail/gauge/gauge",
      thing: "gauge",
      source: @office,
      purpose: "read-prepared-gauge"
    }
  end

  @tick 1 / 120
  @working_acceleration 0.9
  @max_speed 2.4
  @tick_tolerance 1.0e-10

  def treadmill_course(cards, holding, direction) when direction in ~w(forward reverse) do
    with %{turn: %{"ship" => ^holding} = turn, binding: binding} <-
           SameMaterialSource.read(cards),
         %{"developed" => length, "path" => [_, _ | _] = path, "registration" => revision}
         when length > 0 <- FurnishingSurface.acquired_road(turn) do
      reverse = direction == "reverse"
      segments = Enum.chunk_every(path, 2, 1, :discard)
      ordered = if reverse, do: Enum.reverse(segments), else: segments
      [from, toward] = Enum.find(ordered, fn [a, b] -> norm(sub(b, a)) > @tick_tolerance end)
      distance = if reverse, do: length, else: 0
      first_stop = if reverse, do: 0, else: length
      tangent = unit(sub(toward, from))
      origin = if reverse, do: toward, else: from
      gauge = gauge()
      motor_card = CardMotor.face(cards["ordinal"], "A")
      segment = [from, toward]
      [gauge_from, gauge_toward] = gauge.section
      filed_direction = if reverse, do: [toward, from], else: [from, toward]

      scope = %{
        holding: holding,
        turn: binding.turn,
        authored_revision: binding.term,
        file: binding.file,
        road_revision: revision
      }

      %{
        station: toy_station(),
        phase: Map.take(turn["deformation"], ~w(fraction carried)),
        source: Map.put(scope, :motor_card, Map.take(motor_card, ~w(id ordinal source))),
        tick_seconds: @tick,
        settings: %{working: @working_acceleration, maxSpeed: @max_speed},
        drive: %{distance: distance, velocity: 0, reverse: reverse},
        course: %{length: length, stations: [0, length]},
        first_stop: first_stop,
        road_pose: ordered_pose(origin, tangent),
        road_segment: segment,
        road_point: signed_road_point(origin, segment),
        filed_section_comparison: SeamContacts.finite_course(gauge.section, path, "A"),
        seat_back_comparison: %{
          stock: gauge.stock,
          fixed_ray: seat_back_hits(gauge.stock, gauge.section),
          filed_road: seat_back_hits(gauge.stock, filed_direction),
          station_binding: road_gauge(scope, filed_direction, :registered_road)
        },
        gauge_pose:
          Map.merge(ordered_pose(gauge_from, unit(sub(gauge_toward, gauge_from))), %{
            section: gauge.section,
            seat_back: gauge.stock,
            source: gauge.source
          })
      }
    else
      _ -> nil
    end
  end

  def treadmill_course(_, _, _), do: nil

  # The ordinary producer starts parked. A worker's effective tick begins
  # with the same constant acceleration and directed stop as the cab reducer.
  def treadmill_tick(
        %{drive: drive, course: course, first_stop: stop} = scope,
        %{
          "distance" => distance,
          "velocity" => velocity,
          "reverse" => reverse
        } = realized
      )
      when map_size(realized) == 3 and is_number(distance) and is_number(velocity) and
             reverse == drive.reverse do
    signed_acceleration = if reverse, do: -@working_acceleration, else: @working_acceleration
    raw = drive.distance + signed_acceleration * @tick * @tick / 2
    expected_distance = max(0, min(course.length, raw))
    expected_velocity = if expected_distance == stop, do: 0, else: signed_acceleration * @tick
    displacement = expected_distance - drive.distance

    if displacement != 0 and abs(distance - expected_distance) < @tick_tolerance and
         abs(velocity - expected_velocity) < @tick_tolerance do
      movement = scale(scope.road_pose.tangent, displacement)
      position = add(scope.road_pose.origin, movement)

      Map.merge(scope, %{
        realized: %{
          previous: drive.distance,
          current: expected_distance,
          displacement: displacement,
          velocity: expected_velocity,
          first_stop: stop,
          stop_reached: expected_distance == stop
        },
        realized_pose: %{
          scope.road_pose
          | origin: position
        },
        road_point: signed_road_point(position, scope.road_segment),
        displacement_components: displacement_components(movement),
        realized_seat_back:
          seat_back_hits(scope.gauge_pose.seat_back, [scope.road_pose.origin, position]),
        station_binding:
          road_gauge(scope.source, [scope.road_pose.origin, position], :realized_tick),
        station_arrival: nil,
        refusal:
          "The ordinary tick has a signed Gauge comparison. Arrival awaits a unique finite receiver and elected LOCK."
      })
    end
  end

  def treadmill_tick(_, _), do: nil

  defp road_gauge(scope, [_, point] = segment, phase) do
    cut = finite_station_course(segment, "A")

    %{
      source: scope,
      phase: phase,
      gauge: cut.source,
      charts:
        Map.new(~w(A B), fn chart ->
          signed = CardRelationings.point(point, chart)

          {chart,
           station_reference(signed, chart)
           |> Map.take([:point, :native, :control, :separation, :distance, :inverse_residual])}
        end),
      forward: cut.forward,
      inverse: cut.reciprocal,
      finite_crossing: cut.forward.crosses_both,
      arrival: nil,
      first_missing:
        if(cut.forward.crosses_both,
          do: :unique_elected_gauge_receiver_and_lock,
          else: :finite_gauge_crossing
        )
    }
  end

  defp signed_road_point(point, [from, toward]) do
    segment = sub(toward, from)
    parameter = dot(sub(point, from), segment) / dot(segment, segment)
    reciprocal = CardRelationings.point(point, "B")
    inverse = CardRelationings.native_point(reciprocal, "B")
    residual = norm(sub(point, add(from, scale(segment, parameter))))

    %{
      a: point,
      b: reciprocal,
      segment_parameter: parameter,
      on_segment:
        parameter >= -@tick_tolerance and parameter <= 1 + @tick_tolerance and
          residual < @tick_tolerance,
      segment_residual: residual,
      inverse_residual: norm(sub(point, inverse))
    }
  end

  defp displacement_components(movement) do
    %{across: across, up: up, out: out} = frame = Computatorium.axes()
    # UP and OUT are oblique. The reciprocal basis resolves coefficients;
    # the ordinary axis dot products serve a separate comparison.
    across_dual = cross(up, out)
    volume = dot(across, across_dual)

    %{
      frame: frame,
      world: movement,
      ordered: %{
        across: dot(movement, across_dual) / volume,
        up_by: dot(movement, cross(out, across)) / volume,
        out_by: dot(movement, cross(across, up)) / volume
      },
      dot_products: %{
        across: dot(movement, across),
        up: dot(movement, up),
        out: dot(movement, out)
      }
    }
  end

  defp seat_back_hits(%{"bounds" => [[left, low, near], [right, high, far]]}, [from, toward]) do
    direction = sub(toward, from)

    hits =
      for z <- [near, far] do
        face = [[left, low, z], [right, low, z], [right, high, z], [left, high, z]]
        ProjectioningManifold.incidence(face, from, direction)
      end

    %{
      from: from,
      toward: toward,
      hits: hits,
      crosses_both:
        case hits do
          [%{inside: true, parameter: a}, %{inside: true, parameter: b}] ->
            min(a, b) >= 0 and max(a, b) <= 1 and abs(a - b) > @tick_tolerance

          _ ->
            false
        end
    }
  end

  defp ordered_pose(origin, tangent) do
    %{up: up, across: across} = Computatorium.axes()
    reference = if abs(dot(up, tangent)) < 1 - @tick_tolerance, do: up, else: across
    side = unit(cross(reference, tangent))
    %{origin: origin, tangent: tangent, side: side, up: cross(tangent, side)}
  end

  def toy_read(proposal, instrument, cards) do
    gauge = gauge()
    perch = NinthPerch.read()
    [from, toward] = gauge.section
    road = if proposal["authoringFrame"], do: FurnishingSurface.road_registration(proposal)

    readings =
      case road do
        %{"developed" => developed, "chord" => chord} ->
          Map.new([{"held", nil}, {"half", 0.5}, {"full", 1}], fn {key, fraction} ->
            {key, AnchoredProjectioning.variance(developed, chord, fraction)}
          end)

        _ ->
          nil
      end

    %{
      station: toy_station(),
      title: gauge.title,
      section: gauge.section,
      seat_back: gauge.stock,
      a: section_components(from, toward, "A"),
      b: section_components(from, toward, "B"),
      perch: Map.take(perch, [:source, :origin, :readable, :eighth_reference, :optics]),
      table: table().finished_table,
      half: signed_half(),
      road: road && Map.take(road, ~w(identity registration)),
      readings: readings,
      table_regarding: table_regarding(instrument, proposal, road, cards),
      receipt: nil,
      mounted_gauge: nil
    }
  end

  defp table_regarding(instrument, proposal, road, cards) do
    centered = @eighth["frameAuthority"]["centered"]
    [outer_from, outer_toward] = centered["outer"]
    [inner_from, inner_toward] = centered["inner"]
    [center_x, _] = centered["center"]
    center = @eighth["frameAuthority"]["inner"]["center"]
    optics = @eighth["body"]
    frame = Computatorium.registration().optics
    up = Computatorium.axes().up
    stand = add(frame.finished_table, Enum.map(up, &(&1 * Computatorium.measures().cob_up)))
    preceding = TheatreStanding.current_turn(cards)
    approach = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
    acquired = UpstandingRegarding.source(cards, approach)

    positions =
      Enum.map(
        [
          {"FOUR · FROM edge", outer_from},
          {"TWO · FROM edge", inner_from},
          {"Cross · center", center_x},
          {"TWO · TOWARD edge", inner_toward},
          {"FOUR · TOWARD edge", outer_toward}
        ],
        fn {office, offset} ->
          native = add(center, [offset, 0, 0])

          %{
            office: office,
            offset: offset,
            native: native,
            reciprocal: CardRelationings.point(native, "B")
          }
        end
      )

    %{
      what_for: @what_for,
      bar: instrument.bar,
      transverse_frame: %{source: @eighth_source <> "#/frameAuthority", positions: positions},
      eighth_seam: eighth_seam(),
      regarding_from_here: instrument.from_here,
      table: frame.finished_table,
      cob_up_upon: stand,
      out_about: get_in(proposal, ["receiving", "point"]),
      optical_origins: %{
        source: @eighth_source <> "#/body",
        eye: optics["eye"],
        pointing_purchase: optics["pointingPurchase"],
        main_projectioning: optics["mainProjectioning"],
        elevation: ConjointZero.signed_resolution()
      },
      tail: tail_regarding(road, proposal, preceding, acquired, optics["eye"])
    }
  end

  defp eighth_seam do
    seam = CardThreshold.source()["seam"]

    sections =
      for {%{"extent" => extent, "path" => path}, index} <-
            Enum.with_index(seam["halfSections"]) do
        terminal = List.last(path)

        %{
          extent: extent,
          source: "#{@sections_source}#/seam/halfSections/#{index}/path/#{length(path) - 1}",
          path: path,
          native: terminal,
          reciprocal: CardRelationings.point(terminal, "B")
        }
      end

    %{phase: seam["eighth"], sections: sections}
  end

  defp prepared_eye_projection do
    [preceding, successor] = CardThreshold.source()["pockets"]
    eye = preceding["sourceEye"]
    center = successor["center"]
    basis = successor["basis"]
    [u, v, depth] = CardThreshold.chart(eye, center, basis)

    %{
      source: @sections_source <> "#/pockets",
      successor: successor["key"],
      previous_eye: eye,
      signed_chart: [u, v, depth],
      projected: CardThreshold.resolve([u, v, 0], center, basis),
      returned_eye: CardThreshold.resolve([u, v, depth], center, basis)
    }
  end

  defp tail_regarding(road, proposal, preceding, acquired, eye) do
    authored = if road, do: HeadTailRegistration.read(proposal, road, preceding)
    receiving = get_in(authored || %{}, ["receiving", "finite"])

    purchasing_point =
      case receiving do
        %{"standing" => "finite comparative contact", "contact" => %{point: point}} -> point
        _ -> nil
      end

    held_line = TwoArrows.held(if(acquired, do: preceding))
    closing = TwoArrows.closing_read(proposal, held_line)
    tail_pin = get_in(acquired || %{}, ["tail", "terminal"])

    previous_eye =
      if acquired,
        do: get_in(preceding, ["reciprocalSuccession", "opticalPurchase", "eye", "origin"])

    %{
      native_eye_reference: eye,
      prepared_eye_projection: prepared_eye_projection(),
      held_tail: Map.take(ProjectioningManifold.prospective_tail(nil), ~w(source center edge)),
      directed_prospect: if(authored, do: authored["tail"]),
      point_of_purchasing: purchasing_point,
      signed_purchase: get_in(authored || %{}, ["receiving", "signedTailPurchase"]),
      held_line: held_line,
      closing: closing,
      acquired_pinning: tail_pin,
      recorded_previous_eye: previous_eye,
      recorded_tail_to_eye: if(tail_pin && previous_eye, do: sub(previous_eye, tail_pin)),
      qualified_same_occasion_meeting: nil
    }
  end

  defp section_components(from, toward, side) do
    [x, y, z] = sub(toward, from)
    chart = &CardRelationings.point(&1, side)
    vector = &sub(chart.(&1), chart.([0, 0, 0]))

    %{
      from: chart.(from),
      toward: chart.(toward),
      horizontal: vector.([x, 0, z]),
      vertical: vector.([0, y, 0])
    }
  end

  def table do
    registration = Computatorium.registration()

    Map.merge(registration.optics, %{
      support: Enum.find(registration.joins, &(&1.id == "cubical-table")),
      relation: %{
        toward: "gauge",
        office: "Regard the Gauge from this Table",
        refusal: "THREE retains the Table, FOUR reads against SIX. The sensor fit remains open."
      }
    })
  end

  def gauge do
    section = @gauge["returnSection"]

    %{
      title: @gauge["canonicalInscriptioning"],
      source: @office,
      section: [section["fromThere"], section["towardTwo"]],
      stock: section["seatBack"],
      office: @gauge["sourceOffice"],
      fixed: @gauge["referenceOffice"]
    }
  end

  @doc "Compare an already-elected signed station against the finite filed Gauge section."
  def station_reference(point, chart) when chart in ~w(A B) do
    fixed = gauge()
    [from, toward] = endpoints = Enum.map(fixed.section, &CardRelationings.point(&1, chart))
    axis = sub(toward, from)
    parameter = dot(sub(point, from), axis) / dot(axis, axis)
    finite_parameter = min(1.0, max(0.0, parameter))
    closest = add(from, scale(axis, finite_parameter))
    native = CardRelationings.native_point(point, chart)
    separation = sub(point, closest)

    %{
      source: fixed.source,
      point: point,
      native: native,
      inverse_residual: norm(sub(point, CardRelationings.point(native, chart))),
      control: %{
        endpoints: endpoints,
        axis: axis,
        reverse_axis: scale(axis, -1),
        parameter: parameter,
        reciprocal_parameter: 1 - parameter,
        finite_parameter: finite_parameter,
        point: closest,
        native: CardRelationings.native_point(closest, chart)
      },
      separation: separation,
      distance: norm(separation),
      station_binding: nil,
      station_arrival: nil,
      first_required:
        "The same owner-local finite Gauge receiver, Road tangent and elected LOCK at this exact station."
    }
  end

  @doc "Compare an existing native segment with the two finite filed Seat-back faces."
  def finite_station_course([_, _] = native, chart) when chart in ~w(A B) do
    fixed = gauge()
    sign = &CardRelationings.point(&1, chart)

    read = fn course ->
      comparison = seat_back_hits(fixed.stock, course)

      Map.merge(comparison, %{
        from: sign.(comparison.from),
        toward: sign.(comparison.toward),
        hits: Enum.map(comparison.hits, fn hit -> hit && %{hit | point: sign.(hit.point)} end)
      })
    end

    %{
      source: fixed.source,
      forward: read.(native),
      reciprocal: read.(Enum.reverse(native)),
      station_binding: nil
    }
  end

  @wall_comparison "CR-227 §B · exact neutral Wall CENTER and Bill XXV false-LOCK witness"
  @wall_center [5.498361316135508, 1.63, -0.9558861958891294]
  @false_lock_road [5.039478625416741, 1.63, -1.3313356701135755]

  @doc "Read the appointed normalized THREE on the matching neutral S/H reference."
  def pretend_three(%{native: point}, chart) when chart in ~w(A B) do
    fixed = gauge()
    [there, seated] = fixed.section

    with true <- norm(sub(point, @wall_center)) < @tick_tolerance,
         %{crosses_both: true, hits: hits} <- seat_back_hits(fixed.stock, [seated, there]) do
      [near, far] = Enum.sort_by(hits, & &1.parameter)
      distances = [0.0, 3 * near.parameter, 3 * far.parameter, 3.0]
      forward = sub(point, seated)
      length = norm(forward)
      sign = &CardRelationings.point(&1, chart)
      far_gap = norm(sub(@false_lock_road, far.point))

      %{
        source: @wall_comparison,
        gauge_source: fixed.source,
        office: "PRETEND THREE · ONE TWO THREE RE-STEPPING",
        extent: 3,
        measured_extent: length,
        scale: 3 / length,
        native_wall_four: %{office: "native Wall face width", extent: 4, mounted: nil},
        direction: sub(sign.(point), sign.(seated)),
        stations:
          distances
          |> Enum.with_index()
          |> Enum.map(fn {distance, index} ->
            %{
              index: index,
              extent: distance,
              point: sign.(add(seated, scale(forward, distance / 3)))
            }
          end),
        return_order: [3, 2, 1, 0],
        gauge_thresholds:
          Enum.map([near, far], fn hit ->
            %{
              parameter: hit.parameter,
              point: sign.(hit.point),
              native_ordinate: Enum.at(hit.point, 1)
            }
          end),
        false_lock: %{
          parameter: far.parameter,
          road: sign.(@false_lock_road),
          gauge: sign.(far.point),
          separation: far_gap,
          mounted: nil
        },
        first_required:
          "An independently registered finite Road-to-Gauge receiver and matching signed tangent, phase and elected LOCK on the same occurrence.",
        arrival: nil
      }
    end
  end

  @doc "Fixed references from the filed Table and its separate support paths."
  def table_marks do
    center = Computatorium.registration().optics.finished_table
    [_, y, z] = center
    [[left, _, _], [right, _, _]] = Computatorium.native_world()["stock"]["cb:table"]["bounds"]
    table = "source-world.json#/stock/cb:table/bounds"
    supports = "composition.json#/things/table-supports/paths"

    [
      mark("table-center", "Finished Table center", center, "Computatorium.registration/0"),
      mark("table-left", "Left end of ACROSS", [left, y, z], table),
      mark(
        "table-diameter-one",
        "ONE from left along diameter",
        [left + 1, y, z],
        table <> " · derived"
      ),
      mark(
        "table-diameter-two",
        "TWO from left along diameter",
        [left + 2, y, z],
        table <> " · derived"
      ),
      mark("table-right", "Right end of ACROSS", [right, y, z], table)
    ] ++
      (Computatorium.table_support_marks()
       |> Enum.with_index()
       |> Enum.map(fn {point, i} ->
         mark("table-support-#{i + 1}", "Table support #{i + 1}", point, "#{supports}/#{i}/0")
       end))
  end

  @doc "Read a signed offset between two addressed marks without authoring or retaining a reference."
  def table_reference(cards, from, toward) do
    marks = table_marks()

    with %{} = first <- Enum.find(marks, &(&1.id == from)),
         %{} = last <- Enum.find(marks, &(&1.id == toward)) do
      %{frame: frame, ordered: offset} = displacement_components(sub(last.point, first.point))
      %{across: across, up_by: up, out_by: out} = offset

      restored = add(scale(frame.across, across), add(scale(frame.up, up), scale(frame.out, out)))
      read = FurnishingSurface.read(cards)
      descriptor = get_in(read, ["draftSource", "descriptor"])
      turn = TheatreStanding.current_turn(cards)
      perch = NinthPerch.read().origin

      {:ok,
       %{
         source: @office,
         phase: "Regarding",
         from: first.id,
         toward: last.id,
         marks: marks,
         offset: offset,
         from_ninth: displacement_components(sub(last.point, perch)).ordered,
         versus_return: Map.new(offset, fn {axis, value} -> {axis, -value} end),
         inverse_residual: norm(sub(add(first.point, restored), last.point)),
         charts:
           Map.new(~w(A B), fn chart ->
             chart_points =
               Enum.map(marks, &%{&1 | point: CardRelationings.point(&1.point, chart)})

             [a, b] = Enum.map([first, last], &CardRelationings.point(&1.point, chart))

             {chart,
              %{
                marks: chart_points,
                from: a,
                toward: b,
                ninth: CardRelationings.point(perch, chart),
                displacement: sub(b, a),
                basis:
                  Map.new(frame, fn {axis, v} -> {axis, ClaspedSections.vector(v, chart)} end)
              }}
           end),
         authored_file: descriptor && Map.take(descriptor, ~w(id revision name)),
         preceding_turn: (turn && turn["index"]) || 0,
         inscription_binding: nil,
         mounted_gauge: nil,
         why: "A persistent Table mark address in the authored TERM remains unregistered."
       }}
    else
      _ -> {:error, "Elect two registered invariant Table marks at NINTH."}
    end
  end

  defp mark(id, label, point, source), do: %{id: id, label: label, point: point, source: source}

  @doc "Place a regarded mark alongside the current authored occurrence without changing its ledger."
  def alongside_authorship(cards, holding, %{descriptor: file, path: path}, reference) do
    draft = FurnishingSurface.read(cards)
    turn = reference.preceding_turn

    with %{"path" => ^path, "descriptor" => %{"id" => id, "revision" => file_revision}} = source <-
           draft["draftSource"],
         %{"id" => ^id, "revision" => ^file_revision} <- file,
         %{"holding" => ^holding, "turn" => ^turn} = region <- draft["draftRegion"],
         %{
           "source" => ^source,
           "region" => ^region,
           "revision" => revision,
           "termOrder" => %{"count" => count, "digest" => digest}
         } <- draft["authoredMarks"],
         true <- revision == FurnishingSurface.digest(draft["text"]) do
      slate = CardThreshold.source()["slate"]

      %{
        from: reference.from,
        toward: reference.toward,
        file: file,
        term: %{revision: revision, ordinal: count, digest: digest, region: region},
        slate: %{
          source: "twentieth-c-relationings.json#/slate",
          writing_reference: FurnishingSurface.writing_reference(),
          centers: Map.new(~w(A B), &{&1, CardRelationings.point(slate["center"], &1)})
        }
      }
    else
      _ -> nil
    end
  end

  def alongside_authorship(_, _, _, _), do: nil

  def signed_half do
    origin = Computatorium.registration().optics.finished_table
    [[_, _, near], [_, _, far]] = Computatorium.native_world()["eight"]
    [x, y, z] = origin
    points = [origin, [x, y, (near + far) / 2]]

    %{
      source: "Finished Table to the EIGHT midplane",
      a: points,
      b: Enum.map(points, &CardRelationings.point(&1, "B")),
      extent: (near + far) / 2 - z
    }
  end

  def flats do
    native = ProjectioningManifold.reliable()
    from = native["here"]
    toward = native["monitor"]
    hinge = native["guide"]["origin"]
    axis = native["guide"]["axis"]

    points =
      Enum.map(from["corners"], fn original ->
        [u, v, n] = CardThreshold.chart(original, hinge, from["basis"])
        prospect = FurnishingSurface.coupled_corner([u, v, n], hinge, from["basis"], @rise)
        reciprocal = CardRelationings.point(prospect, "B")
        returned = CardRelationings.native_point(reciprocal, "B")
        [p, q, r] = CardThreshold.chart(returned, hinge, from["basis"])
        restored = CardThreshold.resolve([p, q, r - @rise * q / 2], hinge, from["basis"])

        %{
          original: original,
          toward: add(hinge, RoomRibbon.rotate(sub(original, hinge), axis, -:math.pi() / 2)),
          prospect: prospect,
          reciprocal: reciprocal,
          returned: restored,
          residual: norm(sub(restored, original))
        }
      end)

    %{from: from, toward: toward, common_edge: native["seam"], rise: @rise, points: points}
  end
end
