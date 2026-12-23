defmodule PublicSituationMachineTurnZero.Architecture.AtRestConjoint do
  @moduledoc "One read-only NINTH Regard of the native Groundward apparatus and the held authored occasion."

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    AtRestAxleRegarding,
    AtRestAxleSection,
    AtRestBodilySection,
    AtRestFifthRegarding,
    AtRestNativeIII,
    AtRestOagRegarding,
    AtRestOutreading,
    AtRestSeamRegarding,
    AtRestTupleship,
    BoundedStageOne,
    CagingPassage,
    CardRelationings,
    CardThreshold,
    CivicInstrument,
    ClaspedSections,
    CollarRegistration,
    Computatorium,
    ConjointTurnRegard,
    ConjointZero,
    ConstitutionalAlignment,
    EighteenthFiling,
    EmbodiedRegarding,
    FurnishingSurface,
    HeadTailRegistration,
    HelicalNext,
    NinthPerch,
    NeedleMixingRegarding,
    PlacedInscriptions,
    ProjectioningLaw,
    ProjectioningManifold,
    RoundaboutRegarding,
    ResponsiveApproach,
    SixthReferences,
    TheatreMotor,
    TheatreStanding,
    TraversalingPurchase,
    TunnelingReference,
    TwoZeroLocalities,
    UpstandingRegarding,
    WorkshopNeedleCollar
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [dot: 2, sub: 2]

  alias PublicSituationMachineTurnZero.Grounding.AuthoredOrigin

  alias PublicSituationMachineTurnZero.Workshop.{
    CoBuildingGeometry,
    DoublePassageStudy,
    GalleryCourse,
    ThreeFourStudy
  }

  @authority "2616907bbdabf92cdf5fbf7cc8e45f71d0cf933f"
  @motor_authority "6d950a9f3b516980d0666461f2cc9ff65b57d9a4"
  @copper "docs/string-ribbon-workshop-reconciliation-2026-11-12.md"
  @medium "TraversalingPurchase.medium/0"
  @workshop_readback (
                       course = GalleryCourse.model()
                       offset = ThreeFourStudy.model(0, false, true, 360)
                       passage = DoublePassageStudy.model()
                       [departure, loop] = Enum.slice(course.segments, 2, 2)

                       %{
                         course: %{
                           id: course.id,
                           source: "GalleryCourse.model/0 · v8",
                           points: course.points,
                           next_pinning: course.pin,
                           endpoint_gap: course.endpoint_gap,
                           loop_collision:
                             CoBuildingGeometry.collision?(loop.geometry, departure.geometry),
                           attached: course.actual_join
                         },
                         offset: %{
                           id: offset.id,
                           source: "ThreeFourStudy.model/4 · v9 · native zero bend",
                           arc: offset.reference_arc,
                           material: offset.points,
                           projection: Map.take(offset.projection, [:matrix, :scope]),
                           references: offset.references,
                           events: offset.circuit.events,
                           terminal_four: nil,
                           attached: offset.physical_join
                         },
                         passage: %{
                           id: passage.id,
                           source: "DoublePassageStudy.model/0 · v10",
                           door: passage.door,
                           paths: Enum.map(passage.segments, &Map.take(&1, [:id, :points])),
                           incidence: passage.incidence,
                           quadranglementing: passage.quadranglementing,
                           central_corridor_clear: !passage.sightline.course_interference,
                           acquired: passage.lifecycle.acquired_next_footing
                         }
                       }
                     )

  def file_origin(cards) do
    case FurnishingSurface.read(cards)["draftSource"] do
      %{"descriptor" => descriptor, "path" => path} -> {:authored, descriptor, path}
      _ -> nil
    end
  end

  def acquired_file_origin(%{"record" => %{"descriptor" => descriptor, "folderPath" => path}}),
    do: {:acquired, descriptor, path}

  def acquired_file_origin(_), do: nil

  @doc "Read the prepared single course through the same historical Door in the elected chart."
  def roundabout_passage(chart) when chart in ["A", "B"] do
    %{passage: passage} = @workshop_readback

    phases =
      Enum.zip_with(passage.paths, passage.incidence, fn path, incidence ->
        %{
          source: path.id,
          from: CardRelationings.point(hd(path.points), chart),
          toward: CardRelationings.point(List.last(path.points), chart),
          inside: signed(incidence.inside_opening, chart),
          outside: signed(incidence.outside_opening, chart)
        }
      end)

    %{
      course: passage.id,
      source: passage.source,
      door: passage.door.id,
      door_boundary: signed(passage.door.frame_points, chart),
      phases: phases,
      central_corridor_clear: passage.central_corridor_clear,
      four_point_furnishing: passage.quadranglementing.appointed_four_points,
      material_receipt: passage.acquired
    }
  end

  def reliable_six(seat) do
    [seam | _] = hd(CardThreshold.source()["seam"]["halfSections"])["path"]
    AnchoredProjectioning.tongue(seam, seat)
  end

  def reference_reads(roundabout, perch) do
    fixed = fixed_references(perch)
    Map.new(["A", "B"], &{&1, Map.put(fixed, :placed, RoundaboutRegarding.read(roundabout, &1))})
  end

  defp fixed_references(perch) do
    body = AtRestBodilySection.read()
    %{body: body, reliable_six: reliable_six(body.seat), perch: perch}
  end

  def read(cards, sources, chart, groundward, basis, phase_context) when chart in ["A", "B"] do
    current = TheatreStanding.current_turn(cards)
    approach = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
    reference = UpstandingRegarding.source(cards, approach)

    %{body: body, reliable_six: reliable_six, perch: perch, placed: placed} =
      basis
      |> Map.get(:conjoint_references, %{})
      |> Map.get_lazy(chart, fn ->
        Map.put(
          fixed_references(NinthPerch.read()),
          :placed,
          RoundaboutRegarding.read(basis.roundabout, chart)
        )
      end)

    medium = TraversalingPurchase.medium()
    phase = BoundedStageOne.phase_registration(sources)
    valve = ClaspedSections.valve()
    waistband = AtRestBodilySection.waistband()
    filing = EighteenthFiling.fetch()
    native_computing = TwoZeroLocalities.computering("A", filing)

    computing =
      if chart == "A", do: native_computing, else: TwoZeroLocalities.computering(chart, filing)

    table = FurnishingSurface.ordinary_table(cards)
    alignment = ConstitutionalAlignment.read(cards, chart)
    native_collar = collar(cards, current, "A")
    signed_collar = if(chart == "A", do: native_collar, else: collar(cards, current, "B"))
    tunnel = TunnelingReference.read(AtRestNativeIII.locative_receipts(cards), chart)
    %{from: reciprocal_from, toward: reciprocal_toward} = perch.optics.reciprocal_eye
    law = ProjectioningLaw.read(phase)
    {:error, missing} = ProjectioningLaw.require_integrated(law)
    {:error, onward} = HelicalNext.onward(cards)
    needle = NeedleMixingRegarding.read(cards, chart, filing)
    string = string_regarding(cards, reference, medium, groundward, signed_collar, chart)

    crossing = sources["projectioning-crossing"]

    sixth =
      SixthReferences.read(cards, chart, @workshop_readback.offset, reliable_six, %{
        crossing: crossing,
        perch: perch,
        table: table
      })

    turn_regard = ConjointTurnRegard.read(cards, chart, @workshop_readback.offset, law.catalogue)

    %{
      authority: @authority,
      chart: chart,
      material:
        material(current, reference, chart, alignment, cards["piece"], AuthoredOrigin.read(cards)),
      groundward: groundward,
      reliable_six: reliable_six,
      caging_passage: CagingPassage.read(cards, chart),
      turn_regard: turn_regard,
      sixth_to: sixth,
      placed_inscriptions:
        PlacedInscriptions.read(cards, chart, sixth, turn_regard, crossing, perch),
      needle_mixing: needle,
      workshop_fitment: WorkshopNeedleCollar.read(cards, chart, needle),
      conjoint_zero: ConjointZero.regard(medium, basis, perch, groundward, signed_collar, chart),
      appointed_body:
        EmbodiedRegarding.appointed(
          medium,
          TwoZeroLocalities.read("origins", chart, nil),
          perch,
          chart
        ),
      indexing: indexing(chart),
      string_regarding: string,
      optical_origins: optical_origins(medium, chart),
      ray_line: ConjointZero.ray_line(phase, string, chart),
      cloth_wedgings: %{
        authority: "d891792e20bd96a361e2b0507d5a7afca722431c",
        appointment: "Sail Cloth · Pointingable Thing",
        source: "TransverseRegarding.waistband/3 · sections /0, /1, /4 and the exact receiver",
        squares: Enum.map(waistband.squares, &signed(&1, chart)),
        support: nil
      },
      workshop: workshop(chart),
      computing: computing,
      collar: signed_collar,
      optical: %{
        closed_eye: phase.closed_eye,
        closed_light: phase.closed_light,
        opened: phase.opened_yt_toward_yt
      },
      phase: %{
        posture: FurnishingSurface.standing_posture(cards),
        buttoning: TheatreMotor.stationary_rule(cards),
        source: phase.source,
        pending: pending(phase, phase_context, chart),
        pan_margin: phase.margin,
        seat_pan: ConjointZero.seat_pan(chart)
      },
      route: %{
        tunnel: tunnel,
        gallery: signed(ClaspedSections.gallery_passage(), chart),
        helical: Map.take(placed, [:spatial_source, :quarters, :junction])
      },
      regarding: %{reciprocal_from: reciprocal_from, reciprocal_toward: reciprocal_toward},
      sections:
        sections(
          sources,
          body,
          medium,
          valve,
          waistband,
          native_computing,
          table,
          native_collar,
          placed,
          reference,
          chart
        ),
      held: [
        %{
          office: "Fourth Leg and Foot-Restinging",
          source: body.source,
          required:
            "An attached FROM, receiving face and finite support. The File offset is a separate comparison.",
          evidence: %{contacts: body.feet, axle: AtRestAxleSection.read().stock}
        },
        %{
          office: "Valve, Collar and Sail Cloth",
          source: "ClaspedSections.valve/0 · CollarRegistration.acquired/3",
          required: "An attached Valve feed-through and observed loaded Cloth deformation.",
          evidence: %{
            installed: valve.installed_actuation,
            attachment: get_in(signed_collar, ["valve", "matchedAttachment"])
          }
        },
        %{
          office: "File, Tail and Camera",
          source: "UpstandingRegarding.source/2 · same acquired occasion",
          required:
            "The exact authored File, actual Tail PINNING and same-occasion Camera attachment and finite continuation.",
          evidence: %{camera_join: nil, fitted_tail: get_in(reference, ["tail", "fittedSupport"])}
        },
        %{
          office: "Bodily COB ONWARD",
          source: "HelicalNext.onward/1 · signed receiver",
          required: onward,
          evidence: %{entry: nil, roller_feet_and_line: nil, exit: nil}
        },
        %{
          office: "N18/M19 and RE-SOUNDING",
          source: "ProjectioningLaw.require_integrated/1 · CI-085/086/139",
          required: Enum.join(missing, " "),
          evidence: phase.opened_yt_toward_yt
        },
        %{
          office: "Hamburger RE-STEPPING",
          source: "TransverseRegarding.waistband/3 · Groundward Cylinder",
          required:
            "The intervening Squares, mutually signed incidence, a common Cylinder-to-NINTH frame and Door-to-Computer faces.",
          evidence: %{four_three_four_installed: nil, opened: false}
        }
      ]
    }
    |> with_motor_course(law, body, current)
    |> then(&Map.put(&1, :seam_regarding, AtRestSeamRegarding.read(&1)))
    |> then(&Map.put(&1, :oag_regarding, AtRestOagRegarding.read(&1, cards, sources)))
    |> then(&Map.put(&1, :fifth_regarding, AtRestFifthRegarding.read(&1, cards)))
    |> then(&Map.put(&1, :axle_regarding, AtRestAxleRegarding.read(&1)))
    |> then(&Map.put(&1, :tupleship, AtRestTupleship.read(&1, cards, basis, phase_context)))
  end

  defp with_motor_course(reading, law, body, current) do
    %{chart: chart, conjoint_zero: zero, workshop_fitment: workshop, groundward: groundward} =
      reading

    u13_chart = get_in(law.u13, [:charts, chart]) || %{}

    workshop_projection =
      case ProjectioningLaw.workshop_projection(law, chart) do
        {:ok, passage} -> %{passage: passage}
        {:error, reasons} -> %{refusal: reasons}
      end

    trial = workshop.active_fitment.conjoint_investigation
    directed = zero.directed_invariance
    [world_zero, _, _] = Computatorium.native_world()["fixed"]["zero_one"]

    interfaces = [
      motor_interface(
        "Appointed tip and EX-TENT",
        "U13 CENTER and four faces",
        "Signed geometry",
        "ProjectioningLawU13.read/2 · AtRestOutreading.face_references/2",
        %{
          center: u13_chart[:center],
          fixed_bearing: get_in(u13_chart, [:zeroeth, :direction]),
          tines: u13_chart[:tines],
          faces: AtRestOutreading.face_references(chart, law.u13),
          workshop_projection: workshop_projection,
          actual_return: get_in(u13_chart, [:mounting, :actual_return])
        },
        "One measured CENTER, independently oriented Bearing, transverse axis, two supported tines and one finite receiver."
      ),
      motor_interface(
        "Upper ZERO Ray",
        "Lower ZERO Voicing Boxing",
        "Differentiated reference",
        "ConjointZero.regard/6 · Human two-ZERO addendum",
        %{
          upper: zero.upper.native_eye,
          lower: zero.lower.native_mouth,
          comparison: zero.signed_resolution
        },
        "A signed same-occurrence connection that preserves the lower ZERO while the upper Regard pivots."
      ),
      motor_interface(
        "Sacral PITTONING and two hips",
        "Seat, Pan and Cushion",
        "Physical support",
        "ConjointZero.cushion_probe/2 · WorkshopNeedleCollar.read/3",
        %{
          landmarks: Map.take(zero.lower.bodily, [:left_hip, :right_hip, :sacral]),
          probe: trial.support,
          pan: reading.phase.seat_pan.closed_stock.refusal,
          occupied_travel: workshop.cushion.occupied_travel
        },
        "Surveyed contact surfaces, signed support reactions and occupied travel and pressure."
      ),
      motor_interface(
        "Voice, Needle and Valve",
        "Collar, Cloth and ordered XT/YT",
        "Signed transmission",
        directed.source <> " · WorkshopNeedleCollar.read/3",
        %{
          trial_forward: trial.trial.course.forward,
          trial_reverse: trial.trial.course.reverse,
          inverse_residual: trial.trial.signed_inverse_residual,
          radius_limit: trial.trial.stock.maximum_radius_from_faces,
          signed_relations: directed.signed_relations,
          xt: workshop.xt,
          cloth: workshop.cloth
        },
        "Loaded Needle support, two physical XT attachments, Valve–Collar coupling and measured Cloth travel."
      ),
      motor_interface(
        "Sacral support",
        "Groundward Standing",
        "Physical support",
        "AtRestBodilySection.read/0 · source-world.json#/fixed/zero_one/0 · ConjointZero.regard/6",
        %{
          world_zero: CardRelationings.point(world_zero, chart),
          foot: CardRelationings.point(body.foot, chart),
          through_sacral_comparison: zero.lower.through_sacral,
          gap: reading.ray_line.projectioning.hit
        },
        "A surveyed common datum and finite supported Groundward receiving surface, checked through load and reverse."
      ),
      motor_interface(
        "Groundward Standing",
        "Groundward Folder and File",
        "Provenance",
        "AtRestLive.conjoint_groundward/1 · Grounding.ordinary_resources/6",
        Map.take(groundward, [:folder, :acquired_file]),
        "Bind an authorized acquired File and its ordered Folder path to the same supported physical occurrence."
      ),
      motor_interface(
        "Entering Card Motor Standing",
        "Next FROM upon qualified RE-STEP",
        "Lawful succession",
        "CardMotor.command/4 · ConjointTurnRegard.read/4",
        %{
          entering_turn: current["index"] || 0,
          filed_preceding: current["preceding"],
          filed_succession:
            Map.take(reading.turn_regard.succession || %{}, [:turn, :anchored_address])
        },
        "A separately elected RE-STEP and qualified receiver before the existing writer advances the TERM or TURN."
      )
    ]

    Map.put(reading, :motor_course, %{
      authority: @motor_authority,
      chart: chart,
      mounting: nil,
      interfaces: interfaces
    })
  end

  defp motor_interface(from, toward, relation, source, reference, required) do
    %{
      from: from,
      toward: toward,
      relation: relation,
      source: source,
      reference: reference,
      fitted_joint: nil,
      required: required
    }
  end

  def with_local_opening(reading, nil), do: reading

  def with_local_opening(reading, %{road: road} = local) do
    opening =
      section("local-opening", "Local HERE · THE PUBLIC SITUATION MACHINE", road.source, [
        %{kind: :line, points: road.native, signed: road.signed}
      ])

    %{reading | sections: reading.sections ++ [opening | local_table_sections(local)]}
    |> Map.update!(:placed_inscriptions, &PlacedInscriptions.with_local(&1, local))
    |> Map.put(:local_opening, local)
  end

  defp local_table_sections(%{fifth: nil}), do: []

  defp local_table_sections(%{chart: chart, fifth: table}) do
    for {key, label} <- [entry: "Table entry boundary", exit: "Table exit boundary"] do
      boundary = Map.fetch!(table, key)
      lines = [boundary.outer, boundary.inner | Enum.map(boundary.rim_cut, & &1.ends)]

      geometry =
        Enum.map(lines, fn line ->
          %{
            kind: :line,
            points: Enum.map(line, &CardRelationings.native_point(&1, chart)),
            signed: line
          }
        end)

      section("local-table-#{key}", label, table.source["path"], geometry)
    end
  end

  defp optical_origins(medium, chart) do
    eye = medium["eye"]
    projectioning = medium["projectioning"]
    center = medium["wedging"]["center"]
    rail = Computatorium.vertical_rail().stations
    seat_y = Enum.at(medium["seat"], 1)
    table_y = Enum.at(rail, 3).elevation
    [x, up, forward] = sub(projectioning, eye)
    point = &CardRelationings.point(&1, chart)
    signed_eye = point.(eye)
    signed_projectioning = point.(projectioning)

    %{
      source: "TraversalingPurchase.medium/0 · continuing-relationings.json#/wedging",
      native: %{eye: eye, projectioning: projectioning, center: center},
      signed: %{eye: signed_eye, projectioning: signed_projectioning, center: point.(center)},
      offsets: %{
        eye: Enum.at(eye, 1) - seat_y,
        projectioning: Enum.at(projectioning, 1) - table_y
      },
      native_delta: [x, up, forward],
      signed_delta: sub(signed_projectioning, signed_eye),
      native_elevation: :math.atan2(up, :math.sqrt(x * x + forward * forward)) * 180 / :math.pi()
    }
  end

  defp authored_fashioning(cards, groundward, point) do
    with {:authored, descriptor, path} <- file_origin(cards),
         %{descriptor: authorized, path: ^path} <- groundward[:file],
         true <- Map.take(descriptor, ~w(id label source revision folder)) == authorized,
         %{"authoringFrame" => %{"revision" => revision, "plane" => %{"center" => target}}} =
           proposal <-
           FurnishingSurface.ordinary_proposal(cards) do
      %{
        file: Map.take(descriptor, ~w(id source revision label)),
        authored_revision: revision,
        pocketing: proposal["pocket"],
        address: proposal["address"],
        crossing_target: point.(target),
        originating_pinning: Enum.map(proposal["pinning"], point),
        directed_election: proposal["opticalPurchase"] != nil
      }
    else
      _ -> nil
    end
  end

  defp indexing(chart) do
    cob = %{id: "cob", point: CivicInstrument.source()["registration"]["cob"]["point"]}

    Enum.map(Computatorium.vertical_rail().stations ++ [cob], fn station ->
      %{
        id: station.id,
        point: station.point,
        signed: CardRelationings.point(station.point, chart)
      }
    end)
  end

  defp string_regarding(cards, reference, medium, groundward, signed_collar, chart) do
    here = ProjectioningManifold.reliable()["here"]
    road = (reference || %{})["road"]

    entered =
      if road,
        do: get_in(groundward, [:acquired_file, :descriptor]),
        else: get_in(groundward, [:file, :descriptor])

    piece = cards["piece"] || %{}
    zero = medium["zero"]
    point = &CardRelationings.point(&1, chart)
    tail = ProjectioningManifold.prospective_tail(nil)
    head = if road, do: hd(road["path"])
    pinning = get_in(reference || %{}, ["pin", "point"])

    %{
      source:
        "ProjectioningManifold.reliable/0 · TraversalingPurchase.medium/0 · UpstandingRegarding.source/2",
      chart: chart,
      here: %{center: point.(here["center"]), corners: signed(here["corners"], chart)},
      seat: point.(medium["seat"]),
      sacral: point.(medium["sacral"]),
      hips: Map.new(medium["hips"], fn {side, location} -> {side, point.(location)} end),
      zero: point.(zero),
      acquired_frame:
        if(road, do: HeadTailRegistration.acquired(TheatreStanding.current_turn(cards), chart)),
      entered_file: entered,
      pointer: TwoZeroLocalities.pointer(entered),
      slate: point.(CardThreshold.source()["slate"]["center"]),
      authored_fashioning: authored_fashioning(cards, groundward || %{}, point),
      acquired_pinning: if(pinning, do: point.(pinning)),
      head: if(head, do: point.(head)),
      ordered_road: if(road, do: signed(road["path"], chart)),
      point_out: true,
      draw_toward: head != nil,
      interim_interim_tail: %{
        source: tail["source"],
        width: tail["width"],
        center: point.(tail["center"]),
        edge: signed(tail["edge"], chart),
        retained_yt_from_there: (signed_collar || %{})["ytTowardYt"],
        retained_source: "CollarRegistration · YT TOWARD YT FROM THERE"
      },
      prospective_tail: if(is_map(piece["tail"]), do: piece["tail"]),
      acquired_terminal: if(road, do: point.(List.last(road["path"]))),
      material_identity: (reference || %{})["identity"],
      fitted_pinning: nil,
      geometry: %{
        here: here["corners"],
        points: [
          medium["seat"],
          medium["sacral"],
          medium["hips"]["left"],
          medium["hips"]["right"],
          zero
        ],
        pointing: if(head, do: [head, zero]),
        road: if(road, do: road["path"]),
        tail: tail["edge"]
      }
    }
  end

  defp workshop(chart) do
    %{course: course, offset: offset, passage: passage} = @workshop_readback

    projection =
      Enum.map(offset.material, fn point ->
        Enum.map(Enum.take(offset.projection.matrix, 3), &dot(point ++ [1], &1))
      end)

    geometry =
      Enum.map([path(course.points), path(course.next_pinning)], &Map.put(&1, :office, :course)) ++
        Enum.map([path(offset.arc), path(offset.material)], &Map.put(&1, :office, :offset)) ++
        [Map.put(path(projection), :office, :projection)] ++
        [path(passage.door.frame_points)] ++
        Enum.map(passage.paths, &path(&1.points)) ++
        Enum.map(passage.quadranglementing.measured_boundary_points, &point/1)

    Map.put(@workshop_readback, :geometry, Enum.map(geometry, &sign_shape(&1, chart)))
  end

  defp sign_shape(shape, chart), do: Map.put(shape, :signed, signed(shape.points, chart))

  defp pending(phase, current, chart) do
    packet =
      Map.new(current, fn {key, value} -> {Atom.to_string(key), value} end)
      |> Map.merge(%{
        "action" => "pending",
        "chart" => chart,
        "source" => phase.source,
        "receiver" => phase.receiver
      })

    {:ok, pending} = BoundedStageOne.read(packet, current, %{phase: phase})
    Map.put(pending, :return, "PENDING UN-BUTTONING")
  end

  defp material(current, %{} = reference, chart, alignment, piece, provenance) do
    state = UpstandingRegarding.initial()

    state =
      if chart == "B",
        do: UpstandingRegarding.apply(reference, state, "grip", %{"token" => reference["token"]}),
        else: state

    reading = UpstandingRegarding.read(reference, state)
    road = reference["road"]

    %{
      standing: "Receipt-bound computational Regard",
      identity: reading["identity"],
      inscription: piece["text"],
      provenance: provenance,
      native_bearing: current["bearing"],
      purchase: alignment["purchase"],
      pin: reading["pin"],
      tail: reference["tail"],
      table: Map.take(reading["table"], ~w(source presented)),
      optical_roles: Map.take(reading["crossing"], ~w(source eye projection qualification)),
      redistribution:
        Enum.map([0, 0.5, 1], &AnchoredProjectioning.lettering_chart(road["path"], &1)),
      material_receipt:
        FurnishingSurface.digest(
          :erlang.term_to_binary(current["reciprocalSuccession"], [:deterministic])
        ),
      ordinary_resource:
        Map.take(
          current["reciprocalSuccession"]["ordinaryResource"] || %{},
          ~w(id source revision folder)
        )
    }
  end

  defp material(_, nil, _, _, _, _),
    do: %{standing: "Prepared native references · no signed material TURN"}

  defp collar(cards, current, chart) do
    turns = get_in(cards, ["traversaling_purchase", "turns"]) || []

    CollarRegistration.acquired(turns, current, chart) ||
      CollarRegistration.prospective(
        FurnishingSurface.ordinary_proposal(cards),
        %{
          "nativePin" => Computatorium.reference().ground,
          "collar" => nil
        },
        chart
      )
  end

  defp sections(
         sources,
         body,
         medium,
         valve,
         waistband,
         computing,
         table,
         collar,
         placed,
         reference,
         chart
       ) do
    fittings = medium["machinePiece"]["fittings"]
    [[first, second, third, fourth | _]] = fittings["sail"]

    [
      section(
        "machine-piece",
        "Constitutioning Human’s Machine Piece",
        @medium,
        Enum.map(fittings["collar"], &path/1) ++ [outline([first, second, third, fourth])]
      ),
      section("foot", "Groundward · Seat and Foot-Restinging", body.source, [
        path(body.axial_comparison),
        point(medium["sacral"])
      ]),
      section(
        "mixing",
        "Mixing Region and Valve",
        "ClaspedSections.valve/0 · signed native route",
        [
          path([valve.route.origin, valve.flap.site, valve.route.toward]),
          outline(valve.flap.outline)
        ]
      ),
      section(
        "computering",
        "Three Terrestrial Computering offices",
        "TwoZeroLocalities.read/3 · Eighteenth Filing",
        Enum.flat_map([computing[:real_pretend], computing[:pretend_pretend]], fn
          %{point: %{native: native}} -> [point(native)]
          _ -> []
        end)
      ),
      section(
        "tunnels",
        "Copper Tunnel and passaging references",
        @copper,
        [path(ClaspedSections.gallery_passage())] ++ shapes(sources["tunneling-reference"])
      ),
      section(
        "table",
        "Table and FIFTH Purchasing Surfacing",
        table["tableSource"] || sources["table"].source,
        [path(table["tablePath"])]
      ),
      section(
        "sail",
        "Collar and Sail Cloth · Pointingable Thing",
        "CollarRegistration · /piece/fittings/sail/0/0–3",
        cloth_geometry(collar)
      ),
      section(
        "gallery",
        "ROUNDABOUT Gallery",
        sources["gallery-floor"].source,
        shapes(sources["gallery-floor"]) ++ [path(Enum.map(placed.stations, & &1.a))]
      ),
      section(
        "waistband",
        "Hamburger · WAISTBAND and retained curvature",
        waistband.sources.fold,
        [outline(waistband.outline), path(waistband.issued)]
      )
    ]
    |> Kernel.++(material_geometry(reference))
    |> Enum.map(fn section ->
      %{
        section
        | geometry:
            Enum.map(section.geometry, fn shape ->
              Map.put(shape, :signed, signed(shape.points, chart))
            end)
      }
    end)
  end

  defp material_geometry(nil), do: []

  defp material_geometry(%{"road" => road, "pin" => %{"point" => pin}}) do
    [
      section("authored-road", "Acquired Road and retained PINNING", road["registration"], [
        path(road["path"]),
        point(pin)
      ])
    ]
  end

  defp cloth_geometry(%{
         "cupToCollar" => %{"transported" => [_ | _] = points, "collar" => center}
       }),
       do: [outline(points), point(center)]

  defp cloth_geometry(_), do: []

  defp section(id, name, source, geometry),
    do: %{id: id, name: name, source: source, geometry: geometry}

  defp path(points), do: %{points: points, kind: :line}
  defp outline(points), do: %{points: points, kind: :face}
  defp point(center), do: %{points: [center], kind: :point}
  defp shapes(thing), do: Enum.map(thing.shapes, &Map.take(&1, [:kind, :points]))
  defp signed(points, chart), do: Enum.map(points, &CardRelationings.point(&1, chart))
end
