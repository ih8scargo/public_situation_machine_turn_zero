defmodule PublicSituationMachineTurnZero.Architecture.AtRestStationRegistration do
  @moduledoc "Signed source addresses and event reads of the existing authorized AT REST course."

  alias PublicSituationMachineTurnZero.Architecture.{
    AcquiredTail,
    AtRestCenterThrough,
    AtRestForeEdge,
    AtRestOutreading,
    AtRestPipeFaces,
    AtRestRibbonRegistration,
    AtRestStanchion,
    AtRestWedgingNeedle,
    CardRelationings,
    CardThreshold,
    CivicInstrument,
    ClaspedSections,
    CollarRegistration,
    Computatorium,
    ConstitutionalAlignment,
    DirectedHarbor,
    FirstXtLineage,
    FurnishingSurface,
    ProjectioningManifold,
    ReciprocalRegistration,
    ResponsiveApproach,
    RoundaboutPlan,
    TheatreStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @pipe_revision AtRestPipeFaces.revision()
  @stations AtRestPipeFaces.points()
  @facets AtRestPipeFaces.outer()
  @namespace "cb:yt-pipe"
  @epsilon 1.0e-9

  def read(
        %{
          chart: chart,
          registration: registration,
          center: %{screen: screen, corners: corners, point: center},
          receiving_here: %{holding: holding},
          turn: turn,
          path: %{
            term: term,
            file: file,
            road: road,
            selected_section: %{authored_extent: extent}
          },
          oag_station: %{stationing: gauge}
        } = stage,
        %{
          chart: chart,
          there: %{receiver: screen, point: center, ordered_receiver: corners},
          receiving: %{holding: holding, turn: turn, occurrence: occurrence} = receiving
        },
        %{regarding: regarding, stages: stages, retained_tail: offering_tail} = advance,
        cards
      )
      when chart in ~w(A B) do
    with {:seat,
          %{
            "seat" => native,
            "sacral" => sacral,
            "seatOccasion" => occasion,
            "confirmation" => pin
          } = origin} <- {:seat, FirstXtLineage.issuing_origin(cards, holding)},
         {:locative, %{sequence: ^pin}} <- {:locative, receiving.locative},
         {:face, %{} = face} <- {:face, finite_face(screen, center, corners, chart)} do
      frame = chart_frame(chart)

      scope = %{
        registration: registration,
        screen: screen,
        file: file,
        term: term,
        road: road,
        extent: extent,
        turn: turn,
        receiving_occurrence: occurrence,
        receiving_holding: holding,
        local_term: advance.current.term,
        predecessor: receiving.predecessor,
        seat_occasion: occasion,
        locative_occasion: pin,
        office: :tf
      }

      scope = Map.put(scope, :reference, DirectedHarbor.seal({scope, origin["pocketSource"]}))
      seat = CardRelationings.point(native, chart)
      signed_sacral = CardRelationings.point(sacral, chart)
      locative = Map.take(origin, ~w(pocket address pocketSource))
      own_24 = station_crosswalk(receiving, face, locative, seat, signed_sacral, chart)
      quarters = CardThreshold.quarter_comparison(chart)
      monitor = reliable_monitor(scope, chart, seat, signed_sacral, center)

      %{
        scope: scope,
        chart: chart,
        affine: frame,
        station_24: own_24,
        ring: ring(chart),
        fore_edge: AtRestForeEdge.read(chart, scope, face),
        ribbon_registration:
          AtRestRibbonRegistration.read(chart, scope, stage, face, own_24.own_groundward, advance),
        ancillary: ancillary(own_24, gauge, advance, chart),
        local_four:
          Map.merge(face, %{
            points: AtRestCenterThrough.five_targets(%{center: center, corners: corners}),
            disposition: known(:authorized_prepared_geometry, :held)
          }),
        w_m: reciprocal_frames(regarding, signed_sacral, chart),
        bodies: body_references(stage[:seventh_bridge], gauge, seat, chart),
        monitor_reference: monitor,
        quarter_comparison: quarters,
        cross_registration: seam_perch(scope, quarters, chart),
        collar_sail: collar_sail(cards, advance.current.term, chart),
        head_tail: %{
          ft_disclosed_tail: offering_tail,
          tf_prepared: prepared_strings(stage, chart),
          tf_acquired_tail: own_tail(cards, holding, chart),
          common_supported_pin: nil
        },
        out_readings: %{
          staged_advances: advance_reads(stages, scope, chart),
          filed_seventh: seventh_read(stage[:seventh_bridge], scope, chart),
          landinging:
            scope
            |> held_read(
              chart,
              :landinging,
              face.corners,
              "Missing finite receiving face, same-occurrence support and eligible LOCK."
            )
            |> Map.put(:station, [@namespace, 27, 28])
        },
        material_point: nil,
        actual_material: unknown_operand("material_point", :held),
        actual_datum:
          unknown_operand("original_author_material_datum_through_this_placementing", :held),
        first_missing: "material_point"
      }
    else
      {:seat, _} -> registration_held(screen, center, "authenticated_seat")
      {:locative, _} -> registration_held(screen, center, "same_seat_locative_receipt")
      {:face, _} -> registration_held(screen, center, "ordered_current_screen_face")
    end
  end

  def read(_, _, _, _), do: nil

  defp registration_held(screen, center, first_missing) do
    %{
      status: :held,
      known_center: %{
        screen: screen,
        point: center,
        disposition: known(:authorized_prepared_geometry, :held)
      },
      first_missing: first_missing
    }
  end

  defp reliable_monitor(scope, chart, own_seat, own_sacral, center) do
    %{"monitor" => civic, "seat" => seat, "eye" => eye} = CivicInstrument.source()["registration"]
    reliable = ProjectioningManifold.reliable()["monitor"]
    source = "ProjectioningManifold.reliable/0#/monitor"
    sign = &CardRelationings.point(&1, chart)
    origin = sign.(reliable["center"])
    basis = Enum.map(reliable["basis"], &ClaspedSections.vector(&1, chart))
    normal = List.last(basis)
    corners = Enum.map(reliable["corners"], sign)
    civic_origin = sign.(civic["origin"])
    from_sacral = offset(chart, origin, own_sacral)

    %{
      source: source,
      address: "monitor/reliable-four",
      point: origin,
      basis: basis,
      normal: normal,
      corners: corners,
      filed_seat_to_eye: offset(chart, sign.(seat), sign.(eye)),
      civic_monitor: %{
        source: "civic-registration.json#/registration/monitor",
        address: civic["id"],
        point: civic_origin,
        finite_stock: civic["stock"],
        filed_monitor_to_eye: offset(chart, civic_origin, sign.(eye)),
        filed_seat_normal_offset: civic["seatOffset"]
      },
      from_monitor_to_own_seat: offset(chart, origin, own_seat),
      from_monitor_to_own_sacral: from_sacral,
      monitor_normal_component_to_own_sacral: dot(from_sacral.vector, normal),
      out_reading:
        out_read(
          Map.merge(scope, %{source: source, face: "monitor/reliable-four", corners: corners}),
          chart,
          :reliable_monitor_reference,
          [origin, origin, origin],
          [own_seat, own_sacral, center]
        ),
      comparison_run: unknown_operand("same_original_monitor_to_cob_horizontal_run", :held)
    }
  end

  defp seam_perch(scope, quarters, chart) do
    perch = CardRelationings.point(CardThreshold.source()["seam"]["perch"], chart)
    [a, b] = Enum.map(AtRestWedgingNeedle.wedge().seam, &CardRelationings.point(&1, chart))
    w = scale(add(a, b), 0.5)
    residual = norm(sub(w, perch))

    %{
      perch: %{source: "twentieth-c-relationings.json#/seam/perch", point: perch},
      reliable_w: %{source: "AtRestWedgingNeedle.wedge/0 · seam midpoint", point: w},
      current_road: Map.take(scope, [:term, :road, :extent, :receiving_occurrence, :turn]),
      quarter_revision: quarters.revision,
      residual: residual,
      disposition: if(residual < @epsilon, do: :known_prepared_reference, else: :discrepancy),
      out_reading:
        out_read(Map.put(scope, :source, quarters.source), chart, :card_perch_to_w, [perch], [w]),
      authored_cage_helix_toe:
        unknown_operand("authored_letter_card_directed_cage_face_to_current_helix_toe", :held)
    }
  end

  defp station_crosswalk(receiving, face, locative, seat, sacral, chart) do
    [foot, reference_seat] = line = AtRestStanchion.reference_line(chart)
    ring_point = station(24, chart)
    known_source = "AtRestStanchion.reference_line/1 · TraversalingPurchase.medium/0"

    %{
      address: [@namespace, 24],
      regime: :prepared,
      own_locative: locative,
      own_groundward: receiving.grounded_here,
      seat: seat,
      sacral: sacral,
      seat_to_sacral: offset(chart, seat, sacral),
      seat_to_center: offset(chart, seat, face.center),
      from_seat_to_ring: offset(chart, seat, ring_point),
      horse_stanchion: %{
        source: known_source,
        source_points: line,
        from_reference_seat_to_own_seat: offset(chart, reference_seat, seat),
        from_reference_foot_to_ring: offset(chart, foot, ring_point),
        from_ring_to_center: offset(chart, ring_point, face.center),
        own_locative_receipt: receiving.locative,
        disposition: known(:prepared_reference, :held)
      },
      mounted_stanchion: nil,
      mount: unknown_operand("owner_local_seat_stanchion_to_station_24_attachment", :held),
      first_required: "Signed owner-local Seat/Stanchion-to-Stationing 24 attachment."
    }
  end

  defp ancillary(own_24, gauge, advance, chart) do
    [foot, point] = own_24.horse_stanchion.source_points
    [wall_foot, wall_toward] = gauge.axial.wall.course

    markers = [
      %{id: "horse-stanchion/reference/foot", point: foot, source: own_24.horse_stanchion.source},
      %{
        id: "horse-stanchion/reference/seat",
        point: point,
        source: own_24.horse_stanchion.source
      },
      %{id: "yt-to-xt/wall/from", point: wall_foot, source: gauge.axial.wall.source},
      %{id: "yt-to-xt/wall/toward", point: wall_toward, source: gauge.axial.wall.source}
    ]

    helix =
      Enum.map(advance.helix.stations, fn station ->
        %{
          id: "assembly:coil/station/#{station.index}",
          point: station.point.regarded,
          basis: station.basis,
          source: advance.helix.source
        }
      end)

    squares =
      Enum.map(AtRestOutreading.face_references(chart), fn face ->
        %{
          id: "card-square/#{face.id}",
          point: face.origin,
          basis: face.basis,
          corners: Enum.take(face.boundary, 4),
          source: face.source
        }
      end)

    markers ++ helix ++ squares ++ glazing(chart) ++ floor_and_rim(chart)
  end

  defp glazing(chart) do
    paths = CardThreshold.source()["paths"]

    for id <- ~w(c-slate c-pane-near c-pane-far),
        corners =
          paths[id] |> hd() |> Enum.take(4) |> Enum.map(&CardRelationings.point(&1, chart)),
        %{u: u, v: v, normal: normal} <- [ProjectioningManifold.finite_basis(corners)] do
      %{
        id: "glass/#{id}",
        point: corners |> Enum.reduce([0, 0, 0], &add/2) |> scale(0.25),
        corners: corners,
        basis: [u, v, normal],
        source: "twentieth-c-relationings.json#/paths/#{id}"
      }
    end
  end

  defp floor_and_rim(chart) do
    plan = RoundaboutPlan.read()

    for {address, points, source} <- [
          {"stage-floor", ResponsiveApproach.source()["floor"],
           "ResponsiveApproach.source/0#/floor"},
          {"gallery-rim", plan.rim, plan.source}
        ],
        {point, index} <- Enum.with_index(points) do
      %{
        id: "#{address}/point/#{index}",
        point: CardRelationings.point(point, chart),
        source: source
      }
    end
  end

  @doc "Return common source rows for the three existing ring regions through signed charts."
  def ring(chart) when chart in ~w(A B) do
    points = Enum.map(20..32, &station(&1, chart))

    %{
      namespace: @namespace,
      revision: @pipe_revision,
      interval_degrees: 360 / 32,
      regions:
        Enum.map([{"SIX", 20}, {"SEVEN", 24}, {"EIGHT", 28}], fn {office, first} ->
          %{
            office: office,
            source: "cb:EIGHT-region-#{div(first, 4) + 1}",
            stations: [first, first + 4]
          }
        end),
      stations:
        Enum.zip_with(20..32, points, fn index, point ->
          %{
            id: "#{@namespace}/station/#{index}",
            address: [@namespace, index],
            point: point,
            azimuth: index * 360 / 32
          }
        end),
      edges:
        Enum.zip_with(20..31, Enum.chunk_every(points, 2, 1, :discard), fn index, [a, b] ->
          %{address: [@namespace, index, index + 1], offset: offset(chart, a, b)}
        end),
      faces: Enum.map(@facets, &pipe_face(&1, chart)),
      cell_face_census: AtRestPipeFaces.census(),
      additional_face_addresses: AtRestPipeFaces.additional_boundary_ids(),
      physical_join: nil
    }
  end

  @doc "Resolve only a namespaced Stationing or face already registered on this accepted read."
  def datum(%{ring: ring, chart: chart, scope: %{reference: reference}} = current, id) do
    ribbon_datums = get_in(current, [:ribbon_registration, :datums]) || []

    fore_edge_datums = get_in(current, [:fore_edge, :datums]) || []

    found =
      Enum.find(fore_edge_datums, &(&1.id == id)) ||
        Enum.find(ribbon_datums, &(&1.id == id)) ||
        Enum.find(ring.stations, &(&1.id == id)) ||
        Enum.find(ring.faces, &(&1.address == id)) ||
        Enum.find(Map.get(current, :ancillary, []), &(&1.id == id))

    scope = %{reference: reference}

    case found do
      %{point: point, source: source} = ancillary ->
        {CardRelationings.native_point(point, chart), source,
         Map.merge(
           scope,
           Map.take(ancillary, [
             :basis,
             :corners,
             :revision,
             :re_reference,
             :passage,
             :ribbon_occurrence,
             :variation
           ])
         )}

      %{point: point} ->
        {CardRelationings.native_point(point, chart), id,
         Map.put(scope, :revision, ring.revision)}

      %{center: center, basis: basis} ->
        native = AtRestPipeFaces.occurrence(id)

        {CardRelationings.native_point(center, chart), id,
         Map.merge(scope, %{
           revision: ring.revision,
           face_basis: basis,
           face: id,
           native_occurrence: native.id
         })}

      _ ->
        boundary_datum(AtRestPipeFaces.occurrence(id), scope, chart)
    end
  end

  def datum(_, _), do: nil

  defp boundary_datum(%{id: id, boundary: true} = occurrence, scope, chart) do
    frame = AtRestPipeFaces.native_frame(occurrence)

    {frame.center, id,
     Map.merge(scope, %{
       revision: @pipe_revision,
       native_occurrence: id,
       existing_outer_address: occurrence.outer_id,
       face_basis: Enum.map(frame.basis, &ClaspedSections.vector(&1, chart)),
       ordered_corners: Enum.map(frame.corners, &CardRelationings.point(&1, chart)),
       ordered_edge_extents: frame.ordered_edge_extents,
       planar_departure: frame.planar_departure
     })}
  end

  defp boundary_datum(_, _, _), do: nil

  def datum_disposition(%{scope: %{}}, target) do
    case AtRestPipeFaces.occurrence(target) do
      %{boundary: false} ->
        %{
          knowledge: :known,
          registration: :native_only,
          qualification: :internal_mesh_interface,
          consequence: :ineligible,
          reason:
            "This native cell face is internal to the filed mesh and has no ordinary surface office."
        }

      _ ->
        Map.put(
          unknown_operand("registered_datum_address", :refused),
          :reason,
          "This address has no matching registration in the current authorized scope."
        )
    end
  end

  def datum_disposition(_, _),
    do: %{knowledge: :unavailable, registration: :unavailable, consequence: :refused}

  defp station(index, chart), do: CardRelationings.point(Enum.at(@stations, index - 20), chart)

  defp pipe_face(facet, chart) do
    signed = &CardRelationings.point(&1, chart)
    vectors = &ClaspedSections.vector(&1, chart)
    corners = Enum.map(facet.face, signed)
    %{origin: origin, u: u, v: v, normal: normal} = facet.frame
    original = facet.original

    %{
      address: facet.id,
      stations: facet.stations,
      sectors: facet.sectors,
      corners: corners,
      center: signed.(origin),
      basis: Enum.map([u, v, normal], vectors),
      source_order: Enum.map(original.face, signed),
      source_basis:
        Enum.map([original.frame.u, original.frame.v, original.frame.normal], vectors),
      enclosure: :prepared_pipe_facet,
      inverse_residual: residual(facet.face, corners, chart)
    }
  end

  @doc "Register only a finite ordered sheet with a center in its source plane."
  def finite_face(address, [x, y, z] = center, corners, chart)
      when is_number(x) and is_number(y) and is_number(z) and chart in ~w(A B) do
    with %{u: u, v: v, normal: normal} <- ProjectioningManifold.finite_basis(corners),
         %{inside: true} <-
           ProjectioningManifold.finite_incidence(corners, sub(center, normal), normal) do
      if abs(dot(sub(center, hd(corners)), normal)) < @epsilon do
        %{
          address: address,
          center: center,
          corners: corners,
          basis: [u, v, normal],
          edges:
            corners
            |> Enum.zip(tl(corners) ++ [hd(corners)])
            |> Enum.map(fn {a, b} -> sub(b, a) end),
          inverse_residual: Enum.max(Enum.map(corners, &offset(chart, &1, &1).inverse_residual))
        }
      end
    else
      _ -> nil
    end
  end

  def finite_face(_, _, _, _), do: nil

  defp reciprocal_frames(%{furnishing: furnishing, approaching: approaching}, sacral, chart) do
    with %{} = ft <- directed_face(furnishing, chart),
         %{} = tf <- directed_face(approaching, chart) do
      wedge = AtRestWedgingNeedle.wedge()
      [a, b] = w = Enum.map(wedge.seam, &CardRelationings.point(&1, chart))
      waist = Enum.map(Computatorium.reference().seam, &CardRelationings.point(&1, chart))
      m_axis = hd(tf.basis)

      raise_m = fn point ->
        relative = sub(point, tf.center)
        add(tf.center, add(cross(m_axis, relative), scale(m_axis, dot(m_axis, relative))))
      end

      risen = Enum.map(tf.corners, raise_m)

      inverse =
        Enum.map(risen, fn point ->
          relative = sub(point, tf.center)
          add(tf.center, add(cross(relative, m_axis), scale(m_axis, dot(m_axis, relative))))
        end)

      %{
        ft: ft,
        tf: tf,
        from_ft_to_tf: offset(chart, ft.center, tf.center),
        from_sacral_to_reliable_w: offset(chart, sacral, scale(add(a, b), 0.5)),
        reliable_w: w,
        prepared_waistband: waist,
        re_reference: %{
          approach_w: %{
            from: sacral,
            toward: ft.center,
            ordered_points: ft.corners,
            axis: unit(sub(ft.center, sacral)),
            normal: List.last(ft.basis)
          },
          raised_m: %{
            from: ft.center,
            toward: tf.center,
            axis: m_axis,
            degrees: 90,
            source_order: tf.corners,
            ordered_points: risen,
            inverse_residual: Enum.max(Enum.zip_with(inverse, tf.corners, &norm(sub(&1, &2)))),
            exact_return: tf.corners
          },
          disposition: :prepared_face_comparison,
          mounted_strokes: nil
        },
        disposition: known(:prepared_directed_faces, :held),
        mounted_strokes: nil,
        mounted_stroke_source: unknown_operand("same_occurrence_ordered_w_m_five_strokes", :held),
        first_required: "Ordered same-source W/M stroke endpoints and supported common receiver."
      }
    else
      _ -> %{status: :held, first_required: "Ordered finite signed W and M source faces."}
    end
  end

  defp reciprocal_frames(_, _, _), do: nil

  defp directed_face(%{corners: corners, source: source, normal: normal} = office, chart) do
    center = corners |> Enum.reduce([0, 0, 0], &add/2) |> scale(0.25)

    with %{basis: [_, _, signed]} = face <- finite_face(source, center, corners, chart),
         true <- dot(signed, normal) > 1 - @epsilon do
      Map.merge(face, Map.take(office, [:office, :role, :turn, :phase]))
    end
  end

  defp directed_face(_, _), do: nil

  defp body_references(
         %{hip: hip, helix: helix, cushioning: cushioning, caging: caging},
         gauge,
         seat,
         chart
       ) do
    [xt, _, yt] = hip.points
    relation = up_over(hip, chart)
    ground_up = ClaspedSections.vector([0, 1, 0], chart)

    here =
      Enum.find(ReciprocalRegistration.source()["planes"], &(&1["id"] == "constitutional:HERE"))

    here_normal = ClaspedSections.vector(here["normal"], chart)

    sections =
      for {office, point} <- [xt: xt, yt: yt] do
        signed = offset(chart, seat, point)

        %{
          office: office,
          from_own_seat: signed,
          groundward_up: dot(signed.vector, ground_up),
          along_here: dot(signed.vector, relation.axis),
          normal_to_here: dot(signed.vector, here_normal),
          signed_return: signed.reciprocal
        }
      end

    %{
      hip:
        Map.merge(hip, %{
          from_own_seat: Enum.map(hip.points, &offset(chart, seat, &1)),
          up_over: relation,
          sections: sections
        }),
      cushioning_table: cushioning,
      helix: helix,
      caging: caging,
      gauge: gauge.reference,
      wall: gauge.axial.wall,
      mixing: gauge.mixing,
      operating_ribbon: gauge.stationings,
      bellows: gauge.bellows
    }
  end

  defp body_references(_, _, _, _), do: nil

  defp up_over(%{points: [xt, sacral, yt], reliable_w_seam: [a, b]}, chart) do
    here =
      Enum.find(ReciprocalRegistration.source()["planes"], &(&1["id"] == "constitutional:HERE"))

    w = scale(add(a, b), 0.5)
    from_p = offset(chart, sacral, w)
    axis = unit(from_p.vector)
    delta = offset(chart, xt, yt)
    filed_v = ClaspedSections.vector(here["v"], chart)

    %{
      source: "Hip–Sacral THREE and reliable W · constitutional:HERE.v",
      axis: axis,
      filed_axis_residual: norm(sub(axis, filed_v)),
      from_sacral_to_w: from_p,
      xt_to_yt: delta,
      along_reliable_v: dot(delta.vector, axis),
      reciprocal_along_reliable_v: dot(delta.reciprocal, axis),
      along_inclined_normal: dot(delta.vector, ClaspedSections.vector(here["normal"], chart)),
      groundward_up: dot(delta.vector, ClaspedSections.vector([0, 1, 0], chart)),
      mounted_hinge: nil
    }
  end

  defp collar_sail(cards, term, chart) when is_binary(term) do
    with %{"draftDigest" => ^term} = proposal <- FurnishingSurface.ordinary_proposal(cards),
         %{"cupToCollar" => %{"transported" => transported} = transport, "valve" => valve} <-
           CollarRegistration.prospective(
             proposal,
             ConstitutionalAlignment.read(cards, chart),
             chart
           ) do
      native_collar =
        %{
          "cupToCollar" => %{
            "transported" => Enum.map(transported, &CardRelationings.native_point(&1, chart))
          }
        }

      %{
        source:
          "CollarRegistration.prospective/3 · current receiving draft and four Sail Cloth purchases",
        term: term,
        transport: transport,
        native_through: valve["nativeThrough"],
        valve_face: CollarRegistration.ordered_comparison(native_collar, chart),
        disposition: known(:prepared_finite_comparison, :held),
        mounted_support: nil
      }
    else
      _ -> nil
    end
  end

  defp collar_sail(_, _, _), do: nil

  defp prepared_strings(stage, chart) do
    case get_in(stage, [:hairpin, :traversaling, :interim_strings]) do
      %{interim_head: %{point: head}, interim_interim_tail: %{point: tail}} = strings ->
        strings
        |> Map.take([:term, :road, :originating_turn, :interim_head, :interim_interim_tail])
        |> Map.put(:head_to_tail, offset(chart, head, tail))

      %{} = strings ->
        Map.take(strings, [:term, :road, :originating_turn, :interim_head, :interim_interim_tail])

      _ ->
        nil
    end
  end

  defp own_tail(cards, holding, chart) do
    with %{"ship" => ^holding} = turn <- TheatreStanding.current_turn(cards),
         %{pin: pin, current: %{tail: tail}, roundabout: roundabout} <-
           AcquiredTail.course(cards, turn, chart) do
      %{
        pin: pin,
        tail: tail,
        turn: turn["index"],
        source: "AcquiredTail.course/3",
        out_reading: tail_return(roundabout, pin, tail, chart)
      }
    else
      _ -> nil
    end
  end

  defp tail_return(
         %{occurrence: occurrence, material: material, filed_return: returned},
         pin,
         tail,
         chart
       ) do
    %{occurrence: occurrence, material: material, source: "AcquiredTail.course/3 · filed Return"}
    |> out_read(chart, :filed_tail_return, [pin], [tail])
    |> Map.put(:return, [returned])
  end

  defp tail_return(_, _, _, _), do: nil

  defp advance_reads(stages, scope, chart) do
    for [
          %{comparative_station: first, corners: before},
          %{comparative_station: last, corners: after_read}
        ] <-
          Enum.chunk_every(stages, 2, 1, :discard) do
      out_read(
        Map.merge(scope, %{
          station: [@namespace, first, last],
          geometry_source: "AtRestBodilySection.pinning/0 · prepared signed advance"
        }),
        chart,
        :prepared_interpolation,
        before,
        after_read
      )
    end
  end

  defp seventh_read(%{seventh: seventh}, scope, chart) do
    provenance =
      Map.take(seventh, [
        :source,
        :preceding,
        :turn,
        :fraction,
        :variance,
        :inverse_residual,
        :fraction_reference,
        :named_comparisons
      ])

    out_read(
      Map.put(scope, :filed_seventh, provenance),
      chart,
      :filed_deformation,
      seventh.original_four,
      seventh.ordered_four
    )
  end

  defp seventh_read(_, _, _), do: nil

  @doc "Derive the signed delta and exact Return from admitted before/after points."
  def out_read(scope, chart, operation, before, after_read) do
    %{
      scope: scope,
      chart: chart,
      operation: operation,
      status: :read_only,
      before: before,
      after: after_read,
      return: before,
      offsets: Enum.zip_with(before, after_read, &offset(chart, &1, &2)),
      disposition: known(:source_bound_read, :none),
      effect: :none
    }
  end

  def held_read(scope, chart, operation, before, reason) do
    %{
      scope: scope,
      chart: chart,
      operation: operation,
      status: :refused,
      reason: reason,
      before: before,
      after: nil,
      return: before,
      disposition: known(:source_bound_return, :held),
      effect: :none
    }
  end

  def known(qualification, consequence) do
    %{
      knowledge: :known,
      registration: :registered,
      qualification: qualification,
      consequence: consequence
    }
  end

  def unknown_operand(id, consequence) do
    %{knowledge: :unknown, registration: :unbound, first_missing: id, consequence: consequence}
  end

  def offset(chart, from, toward) do
    native = &CardRelationings.native_point(&1, chart)
    inverse = fn p -> norm(sub(p, CardRelationings.point(native.(p), chart))) end

    %{
      from: from,
      toward: toward,
      vector: sub(toward, from),
      reciprocal: sub(from, toward),
      extent: norm(sub(toward, from)),
      units: "EX-TENT",
      inverse_residual: max(inverse.(from), inverse.(toward))
    }
  end

  def chart_frame(chart) do
    axes = [[1, 0, 0], [0, 1, 0], [0, 0, 1]]
    columns = Enum.map(axes, &ClaspedSections.vector(&1, chart))

    %{
      source_chart: "A",
      chart: chart,
      linear_columns: columns,
      translation: CardRelationings.point([0, 0, 0], chart),
      inverse_linear_columns: Enum.map(axes, fn axis -> Enum.map(columns, &dot(axis, &1)) end),
      inverse_translation: CardRelationings.native_point([0, 0, 0], chart)
    }
  end

  defp residual(native, signed, chart) do
    native
    |> Enum.zip_with(signed, &norm(sub(&1, CardRelationings.native_point(&2, chart))))
    |> Enum.max()
  end
end
