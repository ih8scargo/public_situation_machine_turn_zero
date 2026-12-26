defmodule PublicSituationMachineTurnZero.Architecture.AtRestOagRegarding do
  @moduledoc "Source-only N│E, Bar and directional Gagings for the existing conjoint Diorama."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestOnOn,
    Bearingings,
    CardMotor,
    AtRestCenterThrough,
    AtRestCenteredCourse,
    AtRestMaterialRegard,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    FurnishingSurface,
    HeadTailRegistration,
    InscriptionResolution,
    NinthPerch,
    ProjectioningManifold,
    SameMaterialSource,
    SeamContacts,
    SeventhReference,
    TransverseRegarding,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.{BearingRegistrationStudy, MaterialRibbon}
  import MaterialRibbon, only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @authority "1782ba199180b277d5523bf4a90ac797ee473cd5"
  @stations_source "796f32226e0d0100975ac71136027cf0d746c907 · December 17 Body and Bar addendum"
  @directions ~w(xt-to-xt xt-toward-yt yt-toward-yt)

  @doc "Compare the source Bar and the two SEAM references to the acquired interval."
  def acquired_line(%{zero: zero, intervals: intervals}, chart) do
    path =
      Enum.map(
        [zero | Enum.map(intervals, & &1.point)],
        &CardRelationings.native_point(&1, chart)
      )

    groundward = Enum.find(Computatorium.joining_lines(), &(&1.id == "groundward-cubical"))
    monitor = TraversalingPurchase.seam()

    %{
      e14: %{
        lexical_address: 14,
        source: @authority,
        binding: nil,
        segment_addresses: nil,
        first_required:
          "Two ordered E segments attached to this Road occurrence and the retained Bar pivot"
      },
      additional_u: %{lexical_address: 17, office: "ZERO WITH BEARINGING", bar_binding: nil},
      bar: SeamContacts.finite_course(Computatorium.reference().bar, path, chart),
      groundward: %{
        reference: Enum.map(groundward.points, &CardRelationings.point(&1, chart)),
        source: groundward.source,
        mounted_seam: nil,
        ribbon_closure: nil
      },
      monitor: %{
        line: Enum.map(monitor["line"], &CardRelationings.point(&1, chart)),
        discrepancy: monitor["discrepancy"]
      }
    }
  end

  def acquired_line(nil, _), do: nil

  @doc "Read the corrected temporary offices and the scoped finite references in both signed charts."
  def zero_i(cards, strings, occurrence) do
    {surface, occurrence} = Map.pop(occurrence, :purchasing_surface)
    endpoints = zero_i_endpoints(strings)
    [near, far] = NinthPerch.read().aperture
    separation = norm(sub(hd(far), hd(near)))
    filed = filed_toes()

    %{
      phase: if(endpoints, do: occurrence.phase, else: "current endpoint pair unavailable"),
      occurrence: occurrence,
      purchasing_surface: if(surface, do: Map.delete(surface, :native)),
      inscription: SeventhReference.inscription_ancestry(),
      offices: [
        %{glyph: "0", office: "INTERIM HEAD OF STRING · standing UP", letter: "I11", eye: "I26"},
        %{
          glyph: "I",
          office: "INTERIM INTERIM TAIL OF STRING · toward PINNING DOWN",
          letter: "I16",
          eye: "I27"
        }
      ],
      lexical: %{
        i11: %{interval: [0.40, 0.44], center: 0.42},
        u13: %{interval: [0.48, 0.52], center: 0.50},
        i16: %{interval: [0.60, 0.64], center: 0.62},
        boundary_midpoint: 0.50,
        center_midpoint: 0.52,
        normalized_difference: 0.02
      },
      toes: %{ordered: nil, toe_to_u: nil, toe_to_toe: nil},
      receiver: nil,
      lock_receipt: nil,
      first_missing:
        if(endpoints,
          do:
            "The ordered four Toe placements and common U13 frame, then the same-occurrence Bar receiver, LOCK and Aperture refusal.",
          else: "An authorized same-occurrence Head and ordered Road Tail pair."
        ),
      aperture_source: "NinthPerch.read/0 · ordered finite Near and Far apertures",
      aperture_separation: separation,
      particular_refusal: nil,
      aperture_hold:
        "The known Near and Far apertures stand. Their same-occurrence 0–I passage correspondence and particular refusal remain held.",
      charts:
        Map.new(~w(A B), fn chart ->
          sign = &CardRelationings.point(&1, chart)
          signed = if(endpoints, do: Enum.map(endpoints, sign))

          {chart,
           %{
             endpoints: signed,
             reciprocal: if(signed, do: Enum.reverse(signed)),
             endpoint_displacement: if(signed, do: sub(List.last(signed), hd(signed))),
             endpoint_separation: if(signed, do: norm(sub(List.last(signed), hd(signed)))),
             endpoint_source: if(endpoints, do: strings.road),
             purchasing_surface: signed_surface(surface, chart, signed),
             structural_five: FurnishingSurface.fifth_projection(chart),
             crossing:
               if(signed,
                 do: crossing_preview(cards, Enum.map(signed, &%{reference: &1}), chart)
               ),
             filed_toes: signed_filed_toes(filed, chart),
             near: Enum.map(near, sign),
             far: Enum.map(far, sign),
             aperture_comparison: %{
               near: segment_opening(Enum.map(near, sign), signed),
               far: segment_opening(Enum.map(far, sign), signed)
             },
             near_frame: opening_axes(near, chart),
             far_frame: opening_axes(far, chart),
             inverse_residual:
               Enum.map(near ++ far ++ (endpoints || []), fn point ->
                 norm(sub(point, CardRelationings.native_point(sign.(point), chart)))
               end)
               |> Enum.max()
           }}
        end)
    }
  end

  defp signed_surface(nil, _, _), do: nil

  defp signed_surface(%{native: native, bearing: bearing}, chart, segment) do
    sign = &CardRelationings.point(&1, chart)
    [a, b, c, d] = corners = Enum.map(native.corners, sign)
    axes = opening_axes(native.corners, chart)
    center = sign.(native.center)
    here = sign.(native.here)

    %{
      corners: corners,
      center: center,
      here: here,
      from_edge: [a, b],
      toward_edge: [d, c],
      transverse_course: [scale(add(a, b), 0.5), center, scale(add(d, c), 0.5)],
      tangent: axes.tangent,
      transverse: axes.transverse,
      normal: axes.normal,
      here_to_center: sub(center, here),
      bearing: if(chart == "A", do: bearing, else: -bearing),
      segment_comparison: segment_opening(corners, segment),
      inverse_residual:
        Enum.zip_with(native.corners, corners, fn original, signed ->
          norm(sub(original, CardRelationings.native_point(signed, chart)))
        end)
        |> Enum.max()
    }
  end

  defp filed_toes do
    head = InscriptionResolution.curved_cage("inscription-letter-11")
    u = InscriptionResolution.curved_cage("inscription-letter-13")
    tail = InscriptionResolution.curved_cage("inscription-letter-16")

    %{
      ordered:
        for cage <- [head, tail],
            {office, key} <- [{"Leading", "from"}, {"Trailing", "toward"}] do
          native = cage["native"]
          toe = if key == "from", do: "leadingToe", else: "trailingToe"

          %{
            letter: cage["id"],
            source: cage["source"],
            office: office,
            address: native[key]["address"],
            point: native[toe],
            basis: native[key]["basis"]
          }
        end,
      u: %{
        letter: u["id"],
        source: u["source"],
        point: u["native"]["glyph"]["point"],
        basis: u["native"]["glyph"]["basis"]
      }
    }
  end

  defp signed_filed_toes(filed, chart) do
    sign = &CardRelationings.point(&1, chart)

    placement = fn row ->
      %{
        row
        | point: sign.(row.point),
          basis: Enum.map(row.basis, &ClaspedSections.vector(&1, chart))
      }
    end

    [_, t1, l2, _] = ordered = Enum.map(filed.ordered, placement)
    u = placement.(filed.u)
    residual = fn vector -> %{vector: vector, distance: norm(vector)} end

    %{
      phase: "Filed inscription cage comparison · PRETEND",
      ordered: ordered,
      u: u,
      residuals: %{
        t1_u13: residual.(sub(t1.point, u.point)),
        l2_u13: residual.(sub(l2.point, u.point)),
        l2_t1: residual.(sub(l2.point, t1.point))
      },
      inverse_residual:
        Enum.zip_with([filed.u | filed.ordered], [u | ordered], fn native, signed ->
          norm(sub(native.point, CardRelationings.native_point(signed.point, chart)))
        end)
        |> Enum.max()
    }
  end

  @doc "Compare a finite ordered segment with the interior of a registered opening."
  def segment_opening(_, nil), do: %{phase: "ordered segment unavailable", incidence: nil}

  def segment_opening(corners, [head, tail]) do
    displacement = sub(tail, head)

    if norm(displacement) <= 1.0e-9 do
      %{phase: "coincident endpoints", incidence: nil}
    else
      case ProjectioningManifold.finite_incidence(corners, head, displacement) do
        nil ->
          %{phase: "no planar incidence", incidence: nil}

        %{parameter: t, inside: inside} = hit ->
          phase =
            cond do
              t < 0 or t > 1 -> "outside ordered segment"
              not inside -> "outside finite opening"
              true -> "finite geometric hit · PRETEND"
            end

          %{phase: phase, incidence: hit}
      end
    end
  end

  def own_zero_i(cards, holding, %{prepared: %{draft_revision: term}}, occurrence) do
    with %{"draftDigest" => ^term} = proposal <- FurnishingSurface.ordinary_proposal(cards) do
      road = FurnishingSurface.road_registration(proposal)
      strings = HeadTailRegistration.read(proposal, road, nil)

      zero_i(
        cards,
        HeadTailRegistration.interim_strings(strings, "A"),
        Map.merge(occurrence, %{
          term: term,
          road: road["registration"],
          phase: "prepared owner-local 0–I"
        })
      )
    else
      _ -> own_zero_i(cards, holding, nil, occurrence)
    end
  end

  def own_zero_i(cards, holding, _, occurrence) do
    with %{binding: binding, turn: %{"ship" => ^holding, "reciprocalSuccession" => receipt}} <-
           SameMaterialSource.read(cards),
         %{
           "headTail" => %{
             "head" => %{"projected" => %{"point" => head}},
             "tail" => %{"point" => tail}
           }
         } <- receipt,
         ^tail <- get_in(receipt, ~w(stringingCustody chaining terminal)) do
      strings = %{
        chart: "A",
        road: binding.road["registration"],
        interim_head: %{point: head},
        interim_interim_tail: %{point: tail}
      }

      zero_i(
        cards,
        strings,
        Map.merge(occurrence, %{
          term: binding.term,
          road: binding.road["registration"],
          phase: "retained owner-local 0–I references"
        })
      )
    else
      _ -> zero_i(cards, nil, occurrence)
    end
  end

  defp zero_i_endpoints(%{
         chart: chart,
         interim_head: %{point: head},
         interim_interim_tail: %{point: tail}
       })
       when chart in ~w(A B) do
    if point?(head) and point?(tail),
      do: Enum.map([head, tail], &CardRelationings.native_point(&1, chart))
  end

  defp zero_i_endpoints(_), do: nil

  defp opening_axes([a, b, _, d], chart) do
    tangent = unit(sub(b, a))
    transverse = unit(sub(d, a))

    %{
      tangent: ClaspedSections.vector(tangent, chart),
      transverse: ClaspedSections.vector(transverse, chart),
      normal: ClaspedSections.vector(unit(MaterialRibbon.cross(tangent, transverse)), chart)
    }
  end

  @doc "Read the existing finite Bar records against the checked interim endpoints."
  def crossing_preview(cards, [%{reference: head}, %{reference: tail}], chart)
      when chart in ~w(A B) do
    %{
      bar: %{
        endpoints: registered,
        working: %{endpoints: working, source: source},
        registration: filing
      }
    } =
      CardMotor.originating_bar(cards, chart, nil)

    difference =
      Enum.zip_with(registered, working, &sub/2)
      |> Enum.reduce([0, 0, 0], &add/2)
      |> scale(0.5)

    %{
      working: %{
        source: source,
        endpoints: working,
        head: finite_bar_endpoint(head, working),
        tail: finite_bar_endpoint(tail, working)
      },
      registered: %{
        source: filing,
        endpoints: registered,
        head: finite_bar_endpoint(head, registered),
        tail: finite_bar_endpoint(tail, registered)
      },
      midpoint_delta: difference,
      midpoint_distance: norm(difference),
      opposite_receiver: nil,
      lock_receipt: nil
    }
  end

  def crossing_preview(_, _, _), do: nil

  @doc "Compare a signed endpoint to an ordered finite Bar without extrapolating its closest point."
  def finite_bar_endpoint(point, [from, toward]) do
    with true <- Enum.all?([point, from, toward], &point?/1),
         direction = sub(toward, from),
         squared = dot(direction, direction),
         true <- squared > 1.0e-18 do
      parameter = dot(sub(point, from), direction) / squared
      closest = add(from, scale(direction, max(0, min(1, parameter))))

      %{
        parameter: parameter,
        within_extent: parameter >= 0 and parameter <= 1,
        closest: closest,
        residual: norm(sub(point, closest))
      }
    else
      _ -> nil
    end
  end

  def finite_bar_endpoint(_, _), do: nil

  defp point?([x, y, z]), do: is_number(x) and is_number(y) and is_number(z)
  defp point?(_), do: false

  def read(%{chart: chart, seam_regarding: seam, motor_course: motor} = reading, cards, sources) do
    [tip, zero | _] = motor.interfaces
    instrument = AtRestOnOn.instrument(sources)
    reference = Computatorium.reference()
    [from, toward] = reference.seam
    basis = basis(chart)
    station = AtRestOnOn.initial_station(cards)

    pose =
      TransverseRegarding.move_section(reference, %{bar_scan: station}, instrument.bar.endpoints)

    bar = course(instrument.bar.endpoints, instrument.bar.source, chart, basis)

    projected = plate(seam, 5).projected_here
    face = Enum.take(projected.boundary, 4)

    lines =
      Computatorium.registration().inscriptions
      |> Enum.filter(&(&1.id in @directions))
      |> Enum.map(fn %{id: id, points: points, source: source} ->
        line = course(points, source, chart, basis)

        Map.merge(line, %{
          id: id,
          bar_angle: relation(bar.forward, line.forward, basis.up),
          bar_angle_reverse: relation(bar.forward, line.reverse, basis.up),
          comparator: projected.id,
          forward_cut: cut(face, line.endpoints, line.forward.vector),
          reverse_cut: cut(face, Enum.reverse(line.endpoints), line.reverse.vector),
          actual_support: nil
        })
      end)

    centerings = [
      SeventhReference.inscription_ancestry() | SeventhReference.inscription_references()
    ]

    bar_read = %{
      source: instrument.bar.source,
      course: bar,
      extent: bar.extent,
      seam_extent: norm(sub(toward, from)),
      station: station,
      limit: instrument.limit,
      pose_axis: ClaspedSections.vector(unit(sub(toward, from)), chart),
      fold: pose.fold,
      grip: CardRelationings.point(pose.grip, chart),
      posed_endpoints: Enum.map(pose.points, &CardRelationings.point(&1, chart)),
      inverse_residual:
        Enum.zip_with(pose.inverse, instrument.bar.endpoints, &norm(sub(&1, &2))) |> Enum.max(),
      lexical_stations: %{source: @stations_source, i11: [0.40, 0.44], i16: [0.60, 0.64]},
      grip_stations: grip_stations(reference, instrument.bar.endpoints, instrument.limit, chart),
      physical_hinge: nil
    }

    studies = [
      {"A", "THREE Centerings",
       %{
         inscriptions: centerings,
         n_e: %{n: 13, e: 14, added_u: 17, added_u_grapheme: 20, spatial_binding: nil},
         historical_u13: tip.reference.center
       }},
      {"B", "OAG polar plan from the seated Eye",
       %{
         origin: zero.reference.upper,
         basis: basis,
         guide: Bearingings.zeroeth(chart),
         controls: controls(basis, chart),
         right_hand_test: Bearingings.signed_angle(basis.east, basis.north, basis.up)
       }},
      {"C", "Directed XT and YT alongside the Pivoting Bar",
       %{
         bar: bar_read,
         courses: lines,
         historical_u13: tip.reference.fixed_bearing,
         separate_locking_angle: 135,
         operative_locking_axis: nil
       }},
      {"D", "E-Merging-Menting Road and Archway",
       %{
         lexical_address: 14,
         ordinary_road: road(cards, instrument.bar.endpoints, pose.points, chart, basis),
         gallery: reading.route.gallery,
         e_alignment: nil,
         swept_section: nil,
         fountaining_passage: nil
       }},
      {"E", ".04 finite SEAM and opposite signed course",
       %{stock: plate(seam, 6), historical_trials: historical_trials(), mounted_clearance: nil}},
      {"F", "EIGHT, two Computer Standings and Grounding Folder",
       %{
         computers: plate(seam, 4),
         folder: plate(seam, 3),
         independent_previews: folder_comparators(chart),
         actual_filing_support: nil
       }},
      {"G", "Floatationing and reciprocal Navigationing",
       %{
         eye_and_light: reading.optical_origins,
         gallery: reading.route.gallery,
         source_square: plate(seam, 3).grounded_here,
         return: plate(seam, 12),
         physical_pivot: nil
       }},
      {"H", "Ordinary Regarding Storybook",
       %{
         entering_turn: plate(seam, 16).entering_turn,
         read_only: true,
         physical_n_e_joint: nil,
         motor_turned: false
       }}
    ]

    %{
      authority: @authority,
      chart: chart,
      units: "EX-TENT and degrees",
      physical_alignment: nil,
      studies:
        Enum.map(studies, fn {id, title, evidence} ->
          %{id: id, title: title, evidence: evidence}
        end)
    }
  end

  @doc "Read the existing OAG basis from the same current authorized ordinary Harbor packet."
  def authorized_harbor(clip, %{holding: holding} = context, cards, stage, target) do
    %{chart: chart, grounded: grounded, surface: five, clip: selection, visual: visual} = clip
    basis = basis(chart)
    incidence = clip.groundward_incidence
    eye_bearing = bearing(sub(selection.tip, visual.toward), basis)

    bar =
      course(
        Computatorium.reference().bar,
        "Computatorium.reference/0 · working Bar",
        chart,
        basis
      )

    center_through = AtRestCenterThrough.read(clip, cards, holding, stage, target)
    advance = stage[:staged_advance]

    %{
      office: "Conjoint OAG · current accepted Harbor",
      source:
        "AtRestEmbodiedCob.harbor_clip/3 · same signed CENTER and AtRestLetterClosure.read/6",
      authority: "CR-207–209 · Human-appointed conjoint Plating",
      registration: clip.registration,
      receiver: clip.receiver,
      pathway: clip.pathway,
      holding: holding,
      chart: chart,
      term: clip.term,
      turn: clip.turn,
      groundward: grounded,
      five: five,
      selection: selection,
      eye: %{
        origin: visual.toward,
        basis: basis,
        toward_selected: eye_bearing
      },
      bar: %{
        course: bar,
        signed_eye_angle: relation(bar.forward, eye_bearing, basis.up),
        grip: get_in(incidence, [:closure, :trial, :frame, :origin]),
        lexical_choice: incidence.e.id
      },
      monitor: visual.center_finite,
      incidence: Map.take(incidence.selected, [:address, :source, :near, :far]),
      cob_pair: clip.cob_pair,
      groundward_registration: clip[:groundward_registration],
      table_reference: clip.wrist_trial.division,
      law_status: get_in(incidence, [:closure, :law]),
      material_regard: AtRestMaterialRegard.read(cards, context, clip, stage),
      center_through: center_through,
      centered_course: AtRestCenteredCourse.read(clip, stage, target, center_through),
      staged_advance: advance,
      bobbining_read:
        if(advance,
          do: %{
            comparison: center_through.cob.comparison,
            pitch: advance.helix.pitch,
            held: center_through.cob.refusal,
            interpolation_parameter: center_through.cob.parameter
          }
        ),
      terminal: terminal_offices(incidence[:closure], grounded, chart, basis)
    }
  end

  defp terminal_offices(%{trial: trial} = closure, ground, chart, basis) do
    from = trial.e25
    toward = ground.center
    return = sub(toward, from)

    inverse = fn point ->
      norm(
        sub(
          CardRelationings.native_point(point, chart) |> CardRelationings.point(chart),
          point
        )
      )
    end

    sources =
      Computatorium.registration().inscriptions
      |> Enum.filter(&(&1.id in ~w(xt-toward-yt yt-toward-yt yt-to-xt)))
      |> Map.new(fn row -> {row.id, course(row.points, row.source, chart, basis)} end)

    pin_course = sources["yt-toward-yt"]

    %{
      standing: "Source-appointed E25 terminal · PRETEND return · fitted PINNING held",
      from: %{
        office: "YT FROM HERE · end of RE-STEPPING Wall",
        cage: List.last(trial.seven).cage,
        source: trial.e25_source,
        endpoints: [trial.e25_preceding, from],
        tangent: trial.e25_incoming,
        sampled_tangent: trial.e25_sampled_incoming,
        normal: trial.e25_normal
      },
      turning: %{
        office: "XT TOWARD YT · turning back TOWARD HERE",
        source: ground.source,
        endpoints: [from, toward],
        bearing: bearing(return, basis),
        reverse: bearing(scale(return, -1), basis),
        reverse_endpoints: [toward, from],
        signed_angle:
          relation(bearing(trial.e25_incoming, basis), bearing(return, basis), basis.up),
        inverse: max(inverse.(from), inverse.(toward))
      },
      pinning: %{
        office: "YT TOWARD YT · PINNING FROM E25",
        from: from,
        independent_source: pin_course.source,
        independent_endpoints: pin_course.endpoints,
        independent_bearing: pin_course.forward,
        source_start_offset: sub(hd(pin_course.endpoints), from),
        seat: nil,
        face: nil,
        interval: nil,
        support: nil,
        refusal:
          "The source-preserving Bar-to-Cage registration and signed E25 PIN seat, face and support are required."
      },
      e14: %{
        source: trial.source,
        term: closure.term,
        turn: closure.turn,
        grip: trial.frame.origin,
        frame: trial.frame,
        post_center: trial.post_center,
        to_e25: trial.delta,
        separation: trial.separation,
        inverse: trial.inverse,
        material_head: nil
      },
      native_bar_and_courses: sources,
      cord:
        closure.cord &&
          Map.take(closure.cord, [
            :source,
            :term,
            :turn,
            :developed,
            :chord,
            :retained_prefix,
            :filed_after_prefix
          ]),
      law: closure.law.ordered_signed_measure
    }
  end

  defp terminal_offices(_, _, _, _) do
    %{
      standing:
        "Select the owner-local Bar E14 to read the current E25 terminal and PINNING FROM."
    }
  end

  defp plate(reading, id), do: Enum.find(reading.plates, &(&1.id == id)).evidence

  defp road(cards, bar, posed_bar, chart, basis) do
    with %{"wedgings" => [%{"center" => first}, _ | _] = wedges} <-
           FurnishingSurface.ordinary_proposal(cards) do
      path = Enum.map(wedges, & &1["center"])
      source = "FurnishingSurface.ordinary_proposal/1 · ordered wedging centers"
      reference = Bearingings.arc(path, chart)

      %{
        chord: course([first, List.last(path)], source, chart, basis),
        developed: reference["developed"],
        forward_path: reference["path"],
        reverse_path: Enum.reverse(reference["path"]),
        neutral_bar_nearest: SeamContacts.course(bar, path, chart),
        posed_bar_nearest: SeamContacts.course(posed_bar, path, chart),
        e14_binding: nil
      }
    else
      _ -> nil
    end
  end

  defp grip_stations(reference, [from, toward] = bar, limit, chart) do
    delta = sub(toward, from)
    axis = unit(delta)
    extent = norm(delta)

    for index <- -limit..limit do
      pose = TransverseRegarding.move_section(reference, %{bar_scan: index}, bar)
      coordinate = dot(sub(pose.grip, from), axis)

      %{
        station: index,
        grip: CardRelationings.point(pose.grip, chart),
        fold: pose.fold,
        within_bar_extent: coordinate >= 0 and coordinate <= extent
      }
    end
  end

  defp basis(chart) do
    [east, north, _] = ProjectioningManifold.reliable()["here"]["basis"]

    %{
      east: ClaspedSections.vector(east, chart),
      north: ClaspedSections.vector(north, chart),
      up: ClaspedSections.vector(ProjectioningManifold.bearing_axis(), chart),
      native_convention: "Plan atan2(south, east), increasing from native +X toward +Z",
      preview_convention:
        "Unelected local preview atan2(east, north), increasing from −Z toward +X"
    }
  end

  defp controls(basis, chart) do
    for {label, direction} <- [
          {"native +X", [1, 0, 0]},
          {"native −Z", [0, 0, -1]},
          {"native +Z", [0, 0, 1]},
          {"native −X", [-1, 0, 0]},
          {"native UP", [0, 1, 0]}
        ] do
      %{label: label, bearing: bearing(ClaspedSections.vector(direction, chart), basis)}
    end
  end

  defp course([from, toward], source, chart, basis) do
    a = CardRelationings.point(from, chart)
    b = CardRelationings.point(toward, chart)
    vector = sub(b, a)

    %{
      source: source,
      endpoints: [a, b],
      inverse: [b, a],
      extent: norm(vector),
      forward: bearing(vector, basis),
      reverse: bearing(scale(vector, -1), basis),
      inverse_residual:
        max(
          norm(sub(CardRelationings.native_point(a, chart), from)),
          norm(sub(CardRelationings.native_point(b, chart), toward))
        )
    }
  end

  defp bearing(vector, basis) do
    east = dot(vector, basis.east)
    north = dot(vector, basis.north)
    height = dot(vector, basis.up)
    horizontal = norm([east, north, 0])
    azimuth_defined = horizontal > 1.0e-12

    %{
      vector: vector,
      horizontal: add(scale(basis.east, east), scale(basis.north, north)),
      native_azimuth: if(azimuth_defined, do: bearing_degrees(-north, east)),
      preview_azimuth: if(azimuth_defined, do: bearing_degrees(east, north)),
      elevation: if(norm(vector) > 1.0e-12, do: degrees(:math.atan2(height, horizontal)))
    }
  end

  defp bearing_degrees(y, x) do
    angle = degrees(:math.atan2(y, x))

    cond do
      abs(angle) < 1.0e-12 -> 0.0
      angle < 0 -> angle + 360
      true -> angle
    end
  end

  defp degrees(radians), do: radians * 180 / :math.pi()

  defp relation(%{native_azimuth: nil}, _, _), do: nil
  defp relation(_, %{native_azimuth: nil}, _), do: nil

  defp relation(bar, bearing, axis),
    do: Bearingings.signed_angle(bar.horizontal, bearing.horizontal, axis)

  defp cut(face, [from, _], vector) do
    case ProjectioningManifold.incidence(face, from, vector) do
      %{parameter: t, inside: inside} = reading ->
        Map.put(reading, :within_signed_segment, inside and t >= 0 and t <= 1)

      nil ->
        nil
    end
  end

  defp historical_trials do
    Enum.map(BearingRegistrationStudy.model().trials, fn row ->
      Map.take(row, [
        :id,
        :bearing,
        :return,
        :plane_hit,
        :face_hit,
        :gap,
        :blue_fits,
        :yellow_fits,
        :overlap
      ])
    end)
  end

  defp folder_comparators(chart) do
    for {office, edge, offset} <- [
          {"Bill XXVI · Filing envelope", 0.80, [0, 0, -0.052]},
          {"Gobbs · Landinging diameter", 3 / :math.sqrt(2), [0, 0, 1]},
          {"Earline Tail B · prepared HALF/HALF", 0.50, [0.25, 1, -0.25]},
          {"Bill XXV · Gobbs perimeter control", 3 / :math.sqrt(2),
           [0, 0, 2 - 1.5 / :math.sqrt(2)]}
        ] do
      signed = ClaspedSections.vector(offset, chart)
      %{office: office, edge: edge, forward: signed, reverse: scale(signed, -1), support: nil}
    end
  end
end
