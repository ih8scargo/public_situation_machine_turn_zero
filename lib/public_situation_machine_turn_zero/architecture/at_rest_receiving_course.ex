defmodule PublicSituationMachineTurnZero.Architecture.AtRestReceivingCourse do
  @moduledoc "The signed prepared Receiving Bar course of the current seated FOUR election."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestCenterThrough,
    AtRestCenteredCourse,
    AtRestConjoint,
    AtRestFiveAttachment,
    AtRestEmbodiedCob,
    AtRestFootings,
    AtRestNeedlePurchases,
    AtRestNativeIII,
    AtRestOagRegarding,
    AtRestPurchaseComparison,
    AtRestOnOn,
    AtRestRegarding,
    AtRestStationRegistration,
    AtRestTableGauge,
    CardRelationings,
    CardThreshold,
    ClaspedPassage,
    CollarRegistration,
    Computatorium,
    ConstitutionalAlignment,
    DirectedHarbor,
    FirstXtLineage,
    FurnishingSurface,
    GroundwardUpstanding,
    HeadTailRegistration,
    NinthPerch,
    ProjectioningManifold,
    ReciprocalOptics,
    ResponsiveApproach,
    SameNeedleAssembly,
    SeamContacts,
    TheatreMotor,
    TransverseRegarding
  }

  alias PublicSituationMachineTurnZero.Grounding.SteeringAccount

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @five_mount_missing "The Human's particular Purchasing Point through CENTER, the ordered finite FIVE face, and its native Seat/Stanchion attachment are unavailable for this receipt."

  @doc "Compose existing owner-local reads without an election, material operation or private visit."
  def read(%{wall_facing: %{} = wall, chart: chart} = opening, cards, proposal, road) do
    bar = Computatorium.reference().bar
    gauge = AtRestTableGauge.gauge()
    head_tail = HeadTailRegistration.read(proposal, road, nil)
    perch = NinthPerch.read()
    pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
    positions = receiving_positions(wall, opening.fifth)
    sequence = sequence(cards, proposal, road, head_tail, opening)

    %{
      reference: DirectedHarbor.seal({opening.reference, wall.reference, :receiving_bar}),
      chart: chart,
      binding: Map.take(wall, [:reference, :frame, :holding, :authored_revision, :phase, :turn]),
      file_framing: %{
        office: "The File is the Projectioning Framing FOR THIS ONE discrete TURN",
        from: %{folder: opening.folder_path, source: wall.source, holding: wall.holding},
        toward: %{
          file: opening.file,
          term: wall.authored_revision,
          revision: opening.saved_revision
        },
        turn: wall.turn,
        phase: wall.phase,
        chart: chart,
        predecessor: wall.wedge.from_occasion,
        occasion: wall.wedge.toward_occasion,
        projectioning: %{opening: opening.reference, wall: wall.reference},
        direction: Map.take(positions, [:forward, :reverse_regarding]),
        locality: wall.groundward,
        pending_operation: wall.next_operation
      },
      road: opening.road.registration,
      interim_strings: HeadTailRegistration.interim_strings(head_tail, chart),
      eligibility: eligibility(opening, wall, cards),
      positions: positions,
      upper_monitor: upper_monitor(opening.aperture_facing),
      ninth_optics: ninth_optics(perch, cards, pose, chart),
      issuing: issuing(cards, wall, head_tail, chart),
      sequence: sequence,
      pinning: prepared_pinning(opening, wall, sequence.ordered),
      here_here:
        here_here(opening, wall, road, sequence.offset_reference.directed_reference_difference),
      bar: bar_read(bar, cards, road, chart),
      regard: regard(wall, cards, pose, chart),
      standing: standing_references(cards, chart),
      squares: squares(opening, wall, perch),
      gauge: %{
        source: gauge.source,
        office: gauge.office,
        fixed_reference: gauge.fixed,
        section: signed(gauge.section, chart),
        road_comparison: SeamContacts.finite_course(gauge.section, road["path"], chart),
        realized_arrival: nil
      },
      tf_aperture: tf_aperture(cards, wall, chart),
      aperture_disposition: wall.disposition,
      receipt: wall.receipt,
      new_occupancy: wall.new_occupancy
    }
  end

  def read(_, _, _, _), do: nil

  @doc "Return the owner-local TURN ZERO source and the unmet finite Square election."
  def tf_aperture(cards, wall, chart) do
    closure = turn_zero_closure(cards, wall, chart)

    {missing_operand, first_missing, seat_binding} =
      case closure do
        %{status: :reference} ->
          {:own_directed_square_election,
           "Elect one existing directed finite Horse Stanchion Square for this TF Seat occasion.",
           Map.take(closure, [
             :holding,
             :seat_occasion,
             :locative_occasion,
             :address,
             :pocket,
             :source_revision,
             :seat,
             :sacral,
             :seat_to_sacral,
             :signed_chart
           ])}

        _ ->
          {:same_inaugural_seat_and_locative_receipt,
           "Recover the original TURN ZERO Seat and its matching first locative receipt.", nil}
      end

    %{
      standing: :held,
      seat_binding: seat_binding,
      square: nil,
      first_missing: first_missing,
      missing_operand: missing_operand,
      required_election: [
        :seat_binding,
        :square_source_revision,
        :ordered_corners,
        :directed_face
      ],
      gate: %{standing: :held, direction: "TOWARD HERE FROM OVER ACROSS THERE"},
      closure: closure,
      hailing: :requires_separate_current_grant,
      sounding: SteeringAccount.sounding_resource_disposition()
    }
  end

  @doc "Read the retained own TURN ZERO Seat and the non-operative Tongue reference."
  def turn_zero_closure(
        cards,
        %{holding: holding, turn: 0, wedge: %{from_occasion: confirmation}},
        chart
      )
      when is_binary(holding) and is_integer(confirmation) and chart in ~w(A B) do
    with %{
           "seat" => [_, _, _] = seat,
           "sacral" => [_, _, _] = sacral,
           "seatOccasion" => occasion,
           "confirmation" => ^confirmation,
           "pocket" => pocket,
           "address" => address,
           "pocketSource" => source
         } <- FirstXtLineage.issuing_origin(cards, holding),
         %{
           first: %{
             holding: ^holding,
             sequence: ^confirmation,
             pocket: ^pocket,
             address: ^address
           }
         } <-
           AtRestNativeIII.locative_receipts(cards) do
      taken = CardRelationings.point(seat, chart)
      pivot = CardRelationings.point(sacral, chart)

      %{
        status: :reference,
        seat: taken,
        holding: holding,
        address: address,
        seat_occasion: occasion,
        locative_occasion: confirmation,
        pocket: pocket,
        signed_chart: chart,
        source_revision:
          DirectedHarbor.seal(
            {holding, source, address, pocket, occasion, confirmation, seat, sacral}
          ),
        sacral: pivot,
        seat_to_sacral: sub(pivot, taken),
        tongue: tongue_reference(seat, chart),
        tunnel_swing: nil,
        operation: :none
      }
    else
      _ -> turn_zero_closure(nil, nil, nil)
    end
  end

  def turn_zero_closure(_, _, _), do: %{status: :held, operation: :none}

  @doc "Read the ordered native SIX from a qualifying signed Seat."
  def tongue_reference([x, y, z] = seat, chart) when chart in ~w(A B) do
    [%{"path" => [[seam_x, _, _] = seam | _]} | _] =
      CardThreshold.source()["seam"]["halfSections"]

    # The existing transport is defined in the native Y/Z section.
    if x == seam_x and norm(sub(seat, seam)) > 1.0e-9 do
      comparison = AtRestConjoint.reliable_six([seam_x, y, z])
      path = signed(comparison["path"], chart)
      return = Enum.reverse(path)

      %{
        source: "AtRestConjoint.reliable_six/1 · CardThreshold native SEAM and anchored Tongue",
        from: hd(path),
        toward: List.last(path),
        ordered_path: path,
        return_path: return,
        developed: comparison["developed"],
        seat_residual: comparison["seatResidual"],
        inverse_residual:
          Enum.zip_with(path, comparison["path"], fn point, native ->
            norm(sub(CardRelationings.native_point(point, chart), native))
          end)
          |> Enum.max(),
        engagement: nil
      }
    end
  end

  def tongue_reference(_, _), do: nil

  @doc "Relate the locally elected FOUR to a current authorized prepared CENTER without taking an election."
  def staged_four(
        %{chart: chart, turn: turn, center: center} = stage,
        %{
          chart: chart,
          turn: turn,
          receiver: receiver,
          receiving_course: %{interim_strings: strings} = course
        } = opening,
        %{term: term, road: road}
      ) do
    with %{term: ^term, road: ^road} <- strings,
         corners = receiver.corners,
         %{} <- ProjectioningManifold.finite_basis(corners),
         %{} <- ProjectioningManifold.finite_basis(center.corners) do
      residual = Enum.zip_with(corners, center.corners, &norm(sub(&1, &2))) |> Enum.max()

      %{
        phase: "signed owner-local FOUR",
        course: course.reference,
        wall: course.binding.reference,
        ordered_center_residual: residual,
        ordered_center_matches: residual < 1.0e-9,
        interim_strings: strings,
        filed_reference: Map.take(course[:file_framing] || %{}, [:toward, :phase]),
        purchasing_surface: if(residual < 1.0e-9, do: prepared_surface(stage, opening, strings)),
        five: %{phase: "prepared local comparison", ordinary_change: nil, receipt: nil}
      }
    else
      _ -> nil
    end
  end

  def staged_four(_, _, _), do: nil

  defp prepared_surface(
         %{
           direction: %{toward: frame},
           chart: chart,
           registration: registration,
           center: %{screen: screen},
           receiving_here: %{center: here}
         },
         %{
           frame: frame,
           turn: turn,
           file: %{"id" => file},
           receiver: %{corners: corners, origin: center},
           wall_facing: %{source: source, authored_revision: term, seat: seat, bearing: bearing},
           receiving_course: %{reference: course, file_framing: %{phase: phase}}
         } = opening,
         %{term: term, road: road}
       )
       when is_binary(file) and is_binary(source) and is_binary(term) and is_binary(road) and
              is_binary(registration) and is_binary(screen) do
    native = &CardRelationings.native_point(&1, chart)

    %{
      source: source,
      frame: frame,
      course: course,
      file: file,
      file_revision: opening.file["revision"],
      saved_revision: opening[:saved_revision],
      holding: opening[:holding],
      address: get_in(opening, [:wall_facing, :wedge, :address]),
      term: term,
      road: road,
      turn: turn,
      phase: phase,
      bearing: bearing,
      seat: seat,
      registration: registration,
      screen: screen,
      native: %{corners: Enum.map(corners, native), center: native.(center), here: native.(here)}
    }
  end

  defp prepared_surface(_, _, _), do: nil

  def zero_i(cards, %{ordered_center_matches: true, interim_strings: strings} = four, stage) do
    AtRestOagRegarding.zero_i(cards, strings, %{
      role: "receiving owner · signed FOUR and existing FIVE",
      phase: "prospective 0–I references through signed FOUR",
      reference: four.course,
      file: get_in(four, [:filed_reference, :toward, :file]),
      term: strings.term,
      road: strings.road,
      turn: stage.turn,
      screen: stage.center.screen,
      purchasing_surface: four[:purchasing_surface]
    })
  end

  def zero_i(_, _, _), do: nil

  @doc "Bind one incoming Selectioning to the current grant, signed local FOUR and its retained Screen."
  def incoming_selection(
        %{
          center: %{screen: screen},
          path: %{term: term, road: road},
          direction: direction,
          paired_cob: %{ft: %{}, tf: %{}}
        },
        %{
          ordered_center_matches: true,
          course: local_course,
          interim_strings: %{term: local_term, road: local_road}
        },
        %{reference: grant, extent: [first, last]},
        %{"nonce" => nonce, "term" => term} = binding
      )
      when is_binary(screen) and is_binary(grant) and is_binary(local_course) and
             is_binary(local_term) and is_binary(local_road) and first > 0 and last >= first do
    record = %{
      "nonce" => nonce,
      "binding" => binding,
      "grant" => grant,
      "screen" => screen,
      "road" => road,
      "receiving" => %{"course" => local_course, "term" => local_term, "road" => local_road},
      "extent" => [first, last]
    }

    Map.put(record, "id", DirectedHarbor.seal({record, direction}))
  end

  def incoming_selection(_, _, _, _), do: nil

  def incoming_status(%{}, nil), do: %{available: true}
  def incoming_status(%{} = election, election), do: %{available: true, elected: true}
  def incoming_status(_, _), do: nil

  # The selected marks are read again from the live grant. No text is copied into the receipt.
  def incoming_read(record, stage, meta, cards) do
    profile = AtRestNeedlePurchases.profile(cards, stage.chart)
    zero_i = selected_surface(stage[:zero_i], record, stage, cards)
    mounting = get_in(zero_i, [:purchasing_surface, :five_mounting])

    %{
      receipt: record["id"],
      phase: "FIVE · Consoling Surfacing",
      source: Map.take(meta, [:reference, :file, :extent, :particular, :turn]),
      term: stage.path.term,
      road: stage.path.road,
      chart: stage.chart,
      screen: stage.center.screen,
      retained_four: Map.take(stage.center, [:point, :corners]),
      cob: stage.paired_cob,
      receiving_turn: stage.turn,
      purchase_section: %{
        zero_i: zero_i,
        engaging_menting: AtRestFiveAttachment.course(record, stage, mounting),
        station_registration: station_at_five(stage[:station_registration], mounting),
        observationing_five: observationing_five(stage, record["id"]),
        structural: AtRestCenterThrough.fifth_endpoint_comparison(stage.chart),
        comparison: profile,
        independent:
          AtRestPurchaseComparison.read(profile, "Current receiving FIVE · existing grant", %{
            role: "receiving FIVE",
            reference: record["id"],
            file: meta[:file],
            term: stage.path.term,
            turn: stage.turn
          }),
        elected_face: nil,
        ordered_toes: nil,
        fold: nil,
        directed_e: nil,
        first_missing: if(mounting, do: mounting.first_missing, else: @five_mount_missing)
      }
    }
  end

  defp station_at_five(
         %{
           scope: %{
             screen: screen,
             registration: registration,
             extent: extent,
             seat_occasion: seat
           }
         } =
           read,
         %{
           recipient: %{screen: screen, registration: registration},
           seat: %{occasion: seat},
           receipt: receipt,
           extent: extent
         } = attachment
       ) do
    read
    |> Map.take([
      :scope,
      :chart,
      :local_four,
      :station_24,
      :w_m,
      :monitor_reference,
      :quarter_comparison,
      :cross_registration,
      :out_readings,
      :first_missing,
      :actual_material,
      :actual_datum
    ])
    |> Map.merge(%{
      receipt: receipt,
      material_point: attachment.material_point,
      material_datum: attachment.material_datum,
      first_missing: attachment.material_contract.first_missing,
      actual_material: attachment.material_contract.disposition,
      actual_datum: attachment.material_contract.datum_disposition
    })
    |> Map.put(:head_first, AtRestCenteredCourse.head_first(read, attachment, read.chart))
  end

  defp station_at_five(_, _), do: nil

  def signed_reference_refusal(
        %{center: center, chart: chart, registration: registration} = stage,
        target
      ) do
    reason = "Choose a registered datum in this signed Harbor stage."
    scope = %{registration: registration, screen: center.screen, turn: stage.turn}

    %{
      refusal: reason,
      disposition:
        AtRestStationRegistration.datum_disposition(stage[:station_registration], target),
      out_reading:
        AtRestStationRegistration.held_read(scope, chart, :signed_regard, [center.point], reason)
    }
  end

  defp observationing_five(
         %{center: %{point: center, corners: corners, screen: screen}} = stage,
         receipt
       ) do
    with %{receiver: ^screen, surface: %{center: ^center, corners: ^corners} = surface} = clip <-
           AtRestEmbodiedCob.harbor_clip(stage, "center") do
      clip
      |> Map.take([:chart, :registration, :receiver, :term, :turn, :pathway, :surface])
      |> Map.merge(%{
        receipt: receipt,
        pointing_origin: Map.take(clip.grounded, [:source, :center]),
        targets: AtRestCenterThrough.five_targets(surface),
        particular_point: nil
      })
    else
      _ -> nil
    end
  end

  defp selected_surface(%{purchasing_surface: %{} = surface} = reading, record, stage, cards) do
    %{
      reading
      | purchasing_surface:
          Map.merge(surface, %{
            grant: record["grant"],
            receipt: record["id"],
            extent: record["extent"],
            five_mounting:
              AtRestFiveAttachment.read(surface, record, stage, cards, @five_mount_missing)
          })
    }
  end

  defp selected_surface(reading, _, _, _), do: reading

  @doc "Read a registered 3D datum in the already revalidated Harbor stage."
  def signed_reference(
        %{chart: chart, center: center, receiving_here: here, path: path} = stage,
        target
      ) do
    optics = Computatorium.registration().optics

    [[_, _, _] = low, [_, _, _] = high] =
      Computatorium.native_world()["stock"]["cb:monitor"]["bounds"]

    monitor = scale(add(low, high), 0.5)

    references = %{
      "four" => {center.native, "Accepted Harbor CENTER of signed FOUR"},
      "here" => {CardRelationings.native_point(here.center, chart), "Filed HERE square"},
      "table" => {optics.structural_table, optics.source},
      "finished-table" => {optics.finished_table, optics.source},
      "monitor" => {monitor, "Computatorium.native_world/0 · cb:monitor stock bounds"},
      "camera" => {optics.invariant_camera, optics.source}
    }

    addressed =
      case references[target] do
        {native, source} -> {native, source, %{}}
        nil -> registered_reference(stage[:station_registration], target, chart)
      end

    with {native, source, address} <- addressed do
      point = CardRelationings.point(native, chart)
      offset = sub(point, center.point)
      affine = AtRestStationRegistration.chart_frame(chart)

      current_scope = get_in(stage, [:station_registration, :scope]) || %{}

      scope =
        current_scope
        |> Map.merge(address)
        |> Map.merge(%{
          registration: stage.registration,
          screen: center.screen,
          term: path.term,
          turn: stage.turn,
          target: target,
          source: source
        })

      %{
        chart: chart,
        target: target,
        source: source,
        term: path.term,
        from: center.point,
        toward: point,
        vector: offset,
        linear_columns: affine.linear_columns,
        translation: affine.translation,
        out_reading:
          AtRestStationRegistration.out_read(scope, chart, :signed_regard, [center.point], [point]),
        native_up: Enum.at(sub(native, center.native), 1),
        chord: norm(offset),
        inverse: norm(sub(CardRelationings.native_point(point, chart), native)),
        units: "EX-TENT",
        feet_per_extent: nil
      }
    end
  end

  defp registered_reference(%{monitor_reference: monitor}, "monitor-reliable", chart) do
    {CardRelationings.native_point(monitor.point, chart), monitor.source,
     %{
       face: monitor.address,
       face_normal: monitor.normal,
       face_basis: monitor.basis,
       ordered_corners: monitor.corners,
       from_monitor_to_own_sacral: monitor.from_monitor_to_own_sacral,
       first_missing: monitor.comparison_run
     }}
  end

  defp registered_reference(%{cross_registration: cross}, "seam-perch", chart) do
    {CardRelationings.native_point(cross.perch.point, chart), cross.perch.source,
     %{revision: cross.quarter_revision, related_w: cross.reliable_w, relation: cross.disposition}}
  end

  defp registered_reference(registration, target, _chart),
    do: AtRestStationRegistration.datum(registration, target)

  defp here_here(opening, wall, road, %{from: from, toward: toward} = comparison) do
    here = ProjectioningManifold.reliable()["here"]
    chart = opening.chart
    reverse = reference_difference(toward, from, opening.receiver.basis)

    %{
      reference:
        DirectedHarbor.seal({opening.reference, wall.reference, road["registration"], :here_here}),
      file: opening.file,
      receiving: %{source: opening.two.source, address: wall.wedge.address},
      road: road["registration"],
      comparison: %{
        source: "CollarRegistration.prospective/3 · signed station origins in saved TWO",
        forward: comparison,
        reverse: reverse
      },
      fixed_here: %{
        source: "ProjectioningManifold.reliable/0 · native HERE Square",
        center: CardRelationings.point(here["center"], chart),
        corners: signed(here["corners"], chart)
      },
      installed_disk: nil
    }
  end

  defp here_here(_, _, _, _), do: nil

  defp prepared_pinning(opening, wall, [medium, little | _]) do
    %{
      source: opening.two.source,
      address: opening.two.address,
      signed_wall: %{
        xt_toward_yt:
          SameNeedleAssembly.opening_incidence(medium.directed_reference, wall.wall.corners),
        reverse_regarding:
          SameNeedleAssembly.opening_incidence(medium.inverse_regarding, wall.wall.corners),
        yt_toward_yt:
          SameNeedleAssembly.opening_incidence(little.directed_reference, wall.wall.corners)
      },
      receiving_face: %{
        xt_toward_yt:
          SameNeedleAssembly.opening_incidence(
            medium.directed_reference,
            opening.receiver.corners
          ),
        reverse_regarding:
          SameNeedleAssembly.opening_incidence(medium.inverse_regarding, opening.receiver.corners),
        yt_toward_yt:
          SameNeedleAssembly.opening_incidence(
            little.directed_reference,
            opening.receiver.corners
          )
      },
      directed_yt_toward_xt: nil,
      fitted_opening: nil
    }
  end

  # The saved receiver is TURN ZERO. Its owner-local Regard can read the
  # invariant center and prepared stock; it carries no acquired succession.
  defp standing_references(cards, chart) do
    center = ClaspedPassage.frame(nil)["center"]
    projected = CardRelationings.point(center, chart)
    [from, toward] = signed(Computatorium.native_world()["fixed"]["post"], chart)

    footings =
      Enum.map(AtRestFootings.read(cards).footings, fn footing ->
        %{
          source: footing.id,
          station: footing.station,
          reference_point: footing.native.point,
          acquired: footing.acquired
        }
      end)

    %{
      return: %{
        center_source: "ClaspedPassage.frame/1 · original HERE",
        center: projected,
        appointed_extent: 6,
        inverse_residual: norm(sub(CardRelationings.native_point(projected, chart), center)),
        registered_endpoints: nil
      },
      groundward_to_ceiling: %{
        source: "source-world.json#/fixed/post",
        from: from,
        toward: toward,
        axis: unit(sub(toward, from)),
        extent: norm(sub(toward, from))
      },
      surfacing: %{
        reference_frame: "SnailBody.reference_arc/0",
        prepared_footings: footings,
        acquired: nil
      }
    }
  end

  defp upper_monitor(facing) do
    %{
      source: facing.source,
      corners: facing.squares.standing.corners,
      shared_seam: facing.facing.seam,
      pivot_degrees: facing.facing.degrees,
      chord: facing.approach.upper_monitor,
      road: facing.authored.upper_monitor
    }
  end

  defp ninth_optics(perch, cards, pose, chart) do
    point = &CardRelationings.point(&1, chart)
    rail = NinthPerch.reciprocal_regard()

    readings =
      perch.optics
      |> Map.take([:eye, :aimed_light, :reciprocal_eye])
      |> Map.new(fn {office, ray} ->
        hits = Enum.map(ray.hits, fn hit -> if hit, do: Map.update!(hit, :point, point) end)
        {office, %{from: point.(ray.from), toward: point.(ray.toward), hits: hits}}
      end)

    %{
      source: "NinthPerch.read/0 · NinthPerch.reciprocal_regard/0",
      reference: point.(perch.origin),
      rail: signed([rail.away, rail.toward], chart),
      prepared: readings,
      owner_local:
        ReciprocalOptics.read(
          %{
            chart: chart,
            rays: ReciprocalOptics.posed_rays(pose),
            projection: ReciprocalOptics.local(cards, pose)
          },
          nil
        ),
      mounted_camera: nil,
      same_occurrence_seventh: nil
    }
  end

  defp issuing(cards, wall, head_tail, chart) do
    origin = FirstXtLineage.issuing_origin(cards, wall.holding)

    %{
      source: "FirstXtLineage.issuing_origin/2 · HeadTailRegistration.read/3",
      inaugural:
        if(origin,
          do: %{pocket: origin["pocket"], seat: CardRelationings.point(origin["seat"], chart)}
        ),
      prepared_cage: head_tail["head"]["source"],
      receiving_pocket: head_tail["receiving"]["pocket"],
      thickness: head_tail["carrier"]["thickness"],
      same_occurrence_joint: nil
    }
  end

  defp eligibility(opening, wall, cards) do
    facing = opening.aperture_facing
    authored = facing.authored.aperture

    %{
      height_domain: facing.horizontal_height_domain,
      pivot_degrees: facing.facing.degrees,
      road: authored,
      saved_two: Map.take(wall.through.aperture, [:wall, :two, :through_along, :above_wall]),
      geometry: if(authored.through_along, do: :prepared_horizontal, else: :refused),
      authorization: :saved_owner_regard,
      reciprocal_registration: facing.inter_ship_passage,
      custody: :held,
      authored_marks: get_in(FurnishingSurface.read(cards), ["authoredMarks", "count"])
    }
  end

  defp receiving_positions(wall, table) do
    from = wall.through.from
    toward = wall.through.toward
    path = [from, toward]

    %{
      forward: path,
      reverse_regarding: Enum.reverse(path),
      walls: Map.take(wall.through.aperture, [:wall, :two, :through_along]),
      table_stock: table_stations(table, from)
    }
  end

  defp table_stations(%{entry: entry, exit: exit, direction: inward} = table, here) do
    first = hd(entry.outer)
    last = hd(exit.outer)

    offsets =
      Enum.zip([:entry, :midpoint, :exit], [first, midpoint(first, last), last])
      |> Enum.map(fn {station, point} ->
        %{station: station, offset: dot(sub(here, point), inward)}
      end)

    %{
      source: table.source,
      axis: inward,
      depth: table.depth,
      offsets: offsets,
      alignment: table.here_to_two_alignment,
      transverse: table.transverse_pair
    }
  end

  defp table_stations(_, _), do: nil

  defp sequence(cards, proposal, road, %{"tail" => tail}, opening) do
    chart = opening.chart
    alignment = ConstitutionalAlignment.read(cards, chart)
    collar = CollarRegistration.prospective(proposal, alignment, chart)
    terminal = get_in(tail, ["charts", chart])
    medium = collar["xtTowardYt"]
    little = collar["ytTowardYt"]

    %{
      ordered: [
        %{
          station: :medium_bump,
          directed_reference: medium,
          road_contact: reference_contact(medium, road, chart),
          inverse_regarding: collar["ytToXt"]
        },
        %{
          station: :little_bump,
          directed_reference: little,
          road_contact: reference_contact(little, road, chart)
        },
        %{
          station: :tail,
          directed_reference: if(terminal, do: [terminal["from"], terminal["point"]]),
          provisional: opening.holding_zeroes.tail.point
        }
      ],
      collar_source: "CollarRegistration.prospective/3 · current saved TWO",
      tail_source: "HeadTailRegistration.read/3 · current authored Road terminal",
      offset_reference: %{
        xt_to_xt: collar["xtToXt"],
        directed_reference_difference:
          if(medium && little,
            do: reference_difference(hd(medium), hd(little), opening.receiver.basis)
          )
      },
      calibration_comparison: GroundwardUpstanding.calibration(),
      bound_intervals: nil,
      missing: "Two directed same-occurrence boundary contacts on the elected receiving Line."
    }
  end

  defp reference_contact([_, _] = line, %{"path" => [first | _] = path} = road, chart) do
    native = Enum.map(line, &CardRelationings.native_point(&1, chart))
    comparison = SeamContacts.finite_course(native, path, chart)
    start = CardRelationings.point(first, chart)
    finish = CardRelationings.point(List.last(path), chart)

    case comparison do
      %{"distinctContacts" => 0} ->
        %{disposition: :miss, developed: nil}

      %{"distinctContacts" => 1, "nearest" => %{point: p}} ->
        cond do
          norm(sub(p, start)) < 1.0e-9 -> %{disposition: :road_start, developed: 0.0}
          norm(sub(p, finish)) < 1.0e-9 -> %{disposition: :road_end, developed: road["developed"]}
          true -> %{disposition: :reference_contact, developed: nil}
        end

      _ ->
        %{disposition: :reference_contacts, developed: nil}
    end
  end

  defp reference_contact(_, _, _), do: nil

  defp bar_read([left, right] = bar, cards, road, chart) do
    %{
      source: "Computatorium.reference/0 · transverse Bar",
      points: signed([left, midpoint(left, right), right], chart),
      extent: norm(sub(right, left)),
      station: AtRestOnOn.initial_station(cards),
      station_limit: TransverseRegarding.limit(),
      retained_contacts: SeamContacts.read(bar, chart),
      road_comparison: SeamContacts.finite_course(bar, road["path"], chart)
    }
  end

  defp regard(wall, cards, pose, chart) do
    upper = CardRelationings.continuing()["pivot"]["upper"]

    %{
      center: wall.receiver.origin,
      circuit: wall.circuit,
      reverse_circuit: Enum.reverse(wall.circuit),
      four_squares: wall.four_squares,
      upper_zero: %{
        source: "CardRelationings.continuing/0 · upper pivot · current seated Regarding",
        axis:
          sub(
            CardRelationings.point(upper["axis"], chart),
            CardRelationings.point([0, 0, 0], chart)
          ),
        degrees: pose.human_pivot
      },
      table_degrees: pose.table_tilt,
      condition: condition(cards),
      forward_operation: wall.next_operation
    }
  end

  defp squares(opening, wall, perch) do
    chart = opening.chart
    reliable = ProjectioningManifold.reliable()
    projected = Enum.find(AtRestRegarding.standings(chart), &(&1.id == "monitor"))

    %{
      here: %{
        source: "ProjectioningManifold.reliable/0 · HERE and near Monitor seam",
        corners: signed(reliable["here"]["corners"], chart),
        monitor_seam: signed(reliable["seam"], chart),
        lower_wall_seam: wall.pivot.seam
      },
      there: %{
        table: table_halves(opening.aperture_facing.stock, chart),
        counterpart: "Existing separately authorized reciprocal Hailing"
      },
      groundward_here: %{
        origin: CardRelationings.point(perch.groundward.origin, chart),
        contacts: Enum.map(perch.groundward.contacts, &signed(&1, chart)),
        source: perch.ancestry.groundward
      },
      projectioning: Map.take(projected, [:source, :signed, :basis])
    }
  end

  defp table_halves(%{placed_anchor: point, width: width, source: source}, chart)
       when is_list(point) do
    native = CardRelationings.native_point(point, chart)
    half = scale(unit(Computatorium.axes().across), width / 2)
    [first, last] = ends = [sub(native, half), add(native, half)]
    [from, toward] = signed(ends, chart)

    %{
      source: source,
      center: point,
      here: [from, point],
      over_across: [point, toward],
      width: width,
      here_extent: norm(sub(point, from)),
      over_across_extent: norm(sub(toward, point)),
      inverse_residual:
        max(
          norm(sub(CardRelationings.native_point(from, chart), first)),
          norm(sub(CardRelationings.native_point(toward, chart), last))
        )
    }
  end

  defp table_halves(_, _), do: nil

  defp condition(cards) do
    if rule = TheatreMotor.stationary_rule(cards) do
      Map.take(rule, ~w(station source count if branch then status result revision antecedent))
    end
  end

  defp reference_difference(from, toward, basis) do
    delta = sub(toward, from)

    %{
      from: from,
      toward: toward,
      signed: delta,
      in_receiving_axes: Enum.map(basis, &dot(delta, &1))
    }
  end

  defp midpoint(a, b), do: scale(add(a, b), 0.5)
  defp signed(points, chart), do: Enum.map(points, &CardRelationings.point(&1, chart))
end
