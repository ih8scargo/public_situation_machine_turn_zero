defmodule PublicSituationMachineTurnZero.Architecture.AtRestOagRegarding do
  @moduledoc "Source-only N│E, Bar and directional Gagings for the existing conjoint Diorama."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestOnOn,
    Bearingings,
    CardMotor,
    AtRestCenterThrough,
    AtRestMaterialRegard,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    FurnishingSurface,
    ProjectioningManifold,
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

  @doc "Read the existing finite Bar records against the checked interim endpoints."
  def crossing_preview(cards, [%{reference: head}, %{reference: tail}], chart) do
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
        head: endpoint_read(head, working),
        tail: endpoint_read(tail, working)
      },
      registered: %{
        source: filing,
        endpoints: registered,
        head: endpoint_read(head, registered),
        tail: endpoint_read(tail, registered)
      },
      midpoint_delta: difference,
      midpoint_distance: norm(difference),
      opposite_receiver: nil,
      lock_receipt: nil
    }
  end

  def crossing_preview(_, _, _), do: nil

  defp endpoint_read(point, [from, toward]) do
    direction = sub(toward, from)
    parameter = dot(sub(point, from), direction) / dot(direction, direction)
    closest = add(from, scale(direction, max(0, min(1, parameter))))

    %{
      parameter: parameter,
      within_extent: parameter >= 0 and parameter <= 1,
      closest: closest,
      residual: norm(sub(point, closest))
    }
  end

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
