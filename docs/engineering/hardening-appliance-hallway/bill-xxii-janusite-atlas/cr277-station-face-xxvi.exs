defmodule PublicSituationMachineTurnZero.Architecture.BillXXVIStationFaceWitness do
  @moduledoc false

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestCenterThrough,
    AtRestConjoint,
    AtRestGaugeStationing,
    AtRestGlass,
    AtRestOutreading,
    AtRestRestep,
    AtRestScene,
    AtRestSeventhBridge,
    AtRestStagedAdvance,
    AtRestTableGauge,
    BoundedStageOne,
    CageCensus,
    CardMotor,
    CardRelationings,
    ClaspedSections,
    CollarRegistration,
    ConstitutionalAlignment,
    FurnishingSurface,
    HeadTailRegistration,
    HelicalNext,
    NeedleMixingRegarding,
    ProjectioningManifold,
    ResponsiveApproach,
    TheatreStanding,
    TraversalingPurchase,
    WorkshopNeedleCollar
  }

  alias PublicSituationMachineTurnZero.Floatationing.{Diorama, DimensionalRegarding}
  alias PublicSituationMachineTurnZero.Workshop.{CoBuilding, CoBuildingGeometry, RoomRibbon}

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, sub: 2, unit: 1]

  @executable "1ce832779574720709c4da32e72e73d0639ae3c3"
  @axes [[1, 0, 0], [0, 1, 0], [0, 0, 1]]
  @point_zero [0, 0, 0]

  def read do
    model = CoBuilding.model(CoBuilding.new())
    world = Diorama.build()
    dimensional = DimensionalRegarding.read(world)
    cards = CardMotor.initial()
    scene = AtRestScene.read()
    sources = Map.new(scene.things, &{&1.id, &1})

    context =
      BoundedStageOne.context(@executable, scene.geometry_revision, "test", %{turn: 0}, cards)

    helical = HelicalNext.reference()
    groundward = %{folder: nil, file: nil, acquired_file: nil}

    charts =
      Map.new(~w(A B), fn chart ->
        reading = AtRestConjoint.read(cards, sources, chart, groundward, helical, context)
        {chart, machine_piece(cards, chart, reading, helical)}
      end)

    ring = circular_source(model, world)

    %{
      executable: @executable,
      scope:
        "A-first native acceptance witness. Public prepared geometry and isolated event comparisons. No owner, grant, material receipt or fitted contact is supplied by this packet.",
      units: %{coordinates: "EX-TENTS", angle: "degrees", calibration_to_physical_distance: nil},
      chart_transform:
        Map.new(~w(A B), fn chart ->
          translation = point(@point_zero, chart)

          {chart,
           %{
             translation: translation,
             basis_columns: Enum.map(@axes, &vector(&1, chart)),
             native_origin: @point_zero
           }}
        end),
      circular_source: ring,
      dimensional_consumer: %{
        source:
          "DimensionalRegarding.read/1 · existing /workshop/diorama-at-rest dimensional Surfacing",
        world_revision: dimensional.digest,
        published_outer_faces: Enum.map(dimensional.eighth.facets, & &1.id),
        wall: dimensional.wall,
        six_edges: dimensional.six,
        stage_floor: dimensional.floor,
        gallery_ceiling_reference: dimensional.rim,
        world_wall: world.fixed.wall,
        inward_eight: dimensional.throughing.stationings,
        cage: %{
          source: "CageCensus.inventory/0 · ordered EIGHT/x/y/z · six faces per address",
          summary: CageCensus.summary(),
          lattice_to_own_seat_or_carrier: nil
        },
        until_next: dimensional.eighth.refusal
      },
      machine_piece: charts,
      events: events(cards, ring, helical),
      authorized_bridge: %{
        source:
          "ReSeatingThroughSix.stage/4 → AtRestSeventhBridge.read/2 → AtRestFiveAttachment.course/3",
        connected_evidence:
          "https://github.com/ih8scargo/public_situation_machine_turn_zero/issues/35#issuecomment-8082596112",
        native_scope:
          "Current selected mark order, signed Gauge, originating filed SEVENTH and current recipient Seat travel together; source and recipient offices stay independent.",
        first_missing_material:
          "original Human-authored material_point and datum through authorized CENTER of the same Line, occurrence, Placementing and B58/FIVE",
        station_24_mount: nil,
        same_owner_pinning: nil,
        supported_landing: nil
      }
    }
  end

  defp circular_source(model, world) do
    pipe = CoBuilding.selected(model, "cb:yt-pipe")
    outer = CoBuilding.selected(model, "cb:EIGHT")
    mesh = CoBuildingGeometry.pipe(pipe.points, pipe.outer_radius, pipe.inner_radius, 8)
    sections = for i <- 20..32, into: %{}, do: {Integer.to_string(i), Enum.at(mesh.sections, i)}

    corners =
      for i <- 20..32,
          {vertex, index} <- Enum.with_index(sections[Integer.to_string(i)]),
          into: %{},
          do: {vertex, [i, index]}

    exposed = MapSet.new(mesh.faces, &Enum.sort/1)
    published = Map.new(world.facets, &{{hd(&1.stations), hd(&1.sectors)}, &1})

    %{
      source:
        "CoBuilding.model/1 · cb:yt-pipe points/20–32; CoBuildingGeometry.pipe/4 · ordered native cell faces",
      revision: pipe.source_hash,
      ordered_face_convention:
        "A-native cell order. A/B comparison uses the common chart transform. Mesh-internal cell faces retain oriented occurrences without justifying physical joins.",
      stations:
        for(
          i <- 20..32,
          do: %{address: i, point: Enum.at(pipe.points, i), section: Integer.to_string(i)}
        ),
      sections_a: sections,
      regions: for(region <- Enum.slice(outer.regions, 5, 3), do: Map.drop(region, [:points])),
      intervals:
        for i <- 20..31 do
          from = Enum.at(pipe.points, i)
          toward = Enum.at(pipe.points, i + 1)

          cells =
            for sector <- 0..7 do
              cell = Enum.at(mesh.cells, i * 8 + sector)
              filed = Map.get(published, {i, sector})

              %{
                sector: sector,
                faces:
                  Enum.with_index(cell.faces, fn [a, b, _, d] = face, index ->
                    normal = unit(cross(sub(b, a), sub(d, a)))

                    %{
                      native_cell_face: index,
                      corners: Enum.map(face, &Map.fetch!(corners, &1)),
                      winding_normal_a: normal,
                      center_a: CoBuildingGeometry.centroid(face),
                      edges: Enum.zip_with(face, tl(face) ++ [a], &norm(sub(&2, &1))),
                      planar_departure: Enum.max(Enum.map(face, &abs(dot(sub(&1, a), normal)))),
                      native_mesh_boundary: MapSet.member?(exposed, Enum.sort(face)),
                      published_ordinary_outer_id: if(index == 2 && filed, do: filed.id),
                      published_frames:
                        if(index == 2 && filed,
                          do: %{active: filed.frame, original: filed.original.frame}
                        )
                    }
                  end)
              }
            end

          %{
            from: i,
            toward: i + 1,
            delta_a: sub(toward, from),
            chord_extent: norm(sub(toward, from)),
            cells: cells
          }
        end,
      boundary: world.seventh.common_station,
      section_owner_binding: nil,
      physical_join: nil
    }
  end

  defp machine_piece(cards, chart, reading, helical) do
    akimbo = reading.tupleship.akimbo
    [xt, sacrum, yt] = akimbo.body.points
    zero = reading.conjoint_zero
    up = akimbo.seam.axes.up
    seat = akimbo.seam.seat
    w = akimbo.seam.w
    reference = TraversalingPurchase.medium()
    origin = CardRelationings.native_point(seat, chart)
    proposal = FurnishingSurface.ordinary_proposal(cards)

    collar =
      CollarRegistration.prospective(proposal, ConstitutionalAlignment.read(cards, chart), chart)

    native_collar =
      CollarRegistration.prospective(proposal, ConstitutionalAlignment.read(cards, "A"), "A")

    transport = collar["cupToCollar"]
    mixing = NeedleMixingRegarding.read(cards, chart)
    workshop = WorkshopNeedleCollar.read(cards, chart, mixing)

    gauge =
      AtRestGaugeStationing.read(chart, %{
        registration: "comparison",
        screen: "comparison",
        term: "comparison",
        road: "comparison",
        selected_section: nil
      })

    glass = AtRestGlass.engagingmenting(cards, chart)

    head_tail =
      HeadTailRegistration.read(proposal, FurnishingSurface.road_registration(proposal), nil)

    route = ClaspedSections.valve().route
    [valve_exit] = tl(route.closure_rail)
    bar_end = List.last(akimbo.seam.w_seam)
    stage = AtRestStagedAdvance.local(cards, %{retained: nil, phase: "prepared"}, chart)

    prepared_five = %{
      center: CoBuildingGeometry.centroid(List.last(stage.stages).corners),
      corners: List.last(stage.stages).corners
    }

    outreading = AtRestOutreading.face_references(chart)

    %{
      chart: chart,
      reference_revision: @executable,
      office: "public AT REST comparison · independent owner and actual receipt unbound",
      seat: %{
        source: "TraversalingPurchase.medium/0 and ordinary native body",
        point: seat,
        w: w,
        hip_three: [xt, sacrum, yt],
        signed_up: up,
        origin_basis: akimbo.body.basis,
        area: akimbo.body.area,
        installed_pose: akimbo.body.installed_pose,
        lower_pittoning: %{
          source: "CardRelationings.continuing/0#/pivot/lower",
          origin: sacrum,
          axis: vector(CardRelationings.continuing()["pivot"]["lower"]["axis"], chart),
          step_degrees: CardRelationings.continuing()["pivot"]["lower"]["step"]
        }
      },
      offsets: [
        delta("medium#/groundward → seat", point(reference["groundward"], chart), seat, up),
        delta("medium#/seat → sacral", seat, sacrum, up),
        delta("medium#/sacral → left XT", sacrum, xt, up),
        delta("medium#/sacral → right YT", sacrum, yt, up),
        delta("medium#/left XT → right YT", xt, yt, up),
        delta("medium#/sacral → W", sacrum, w, up),
        delta("reliable W → straight W end", w, bar_end, up),
        delta("Cup → Collar", transport["cup"], transport["collar"], up),
        delta("Seat → Cup", seat, transport["cup"], up),
        delta("sacral → Collar", sacrum, transport["collar"], up),
        delta("Seat → archived Valve exit", seat, point(valve_exit, chart), up),
        delta(
          "Seat → finished Table",
          seat,
          point(AtRestTableGauge.table().finished_table, chart),
          up
        ),
        delta("Seat → separate native Eye", seat, zero.upper.native_eye, up),
        delta("independent Eye → Light", glass.current.eye.origin, glass.current.light.origin, up)
      ],
      pinning: %{
        source: "AtRestStagedAdvance.local/3 and HeadTailRegistration.interim_strings/2",
        staging:
          Map.take(stage, [
            :source,
            :reference_tail,
            :working_chord,
            :stages,
            :return_order,
            :supported_receiver,
            :eligible_restep
          ]),
        five_targets: AtRestCenterThrough.five_targets(prepared_five),
        prospective_string: HeadTailRegistration.interim_strings(head_tail, chart),
        actual_retained_tail: stage.retained_tail,
        confirmation: nil
      },
      cup_collar_sail: %{
        nominal: transport,
        transported_offsets:
          Enum.zip_with(
            transport["purchases"],
            transport["transported"],
            &delta(transport["sailclothSource"], &1, &2, up)
          ),
        valve: collar["valve"],
        directed_miss: CollarRegistration.ordered_comparison(native_collar, chart),
        source_purchases: CollarRegistration.sail_cloth(chart),
        active_cloth_comparisons: workshop.active_fitment.cloth_elevation_trials,
        bounding_sections: workshop.active_fitment.support_sections,
        xt_candidates:
          Enum.map(workshop.active_fitment.candidates, fn candidate ->
            Map.take(candidate, [
              :name,
              :first_xt,
              :first_xt_axis,
              :second_xt,
              :second_xt_face,
              :signed_inverse_residual,
              :qualified
            ])
          end),
        fitted: workshop.active_fitment.qualified_candidate
      },
      distinct_address_families: %{
        card_faces: outreading,
        pan_24: gauge.axial.landing.boundary["nativeStation24"],
        axial: gauge.axial,
        operating: gauge.stationings,
        assembly: gauge.bellows,
        gauge_monitor: gauge.monitor_entry,
        helical:
          Enum.map([0, 2, 4, 8, 16], &HelicalNext.regarding_station(helical, chart, &1).station),
        glass_e: Map.take(glass, [:current, :mounted_e3_transform, :mounted_independent_receiver])
      },
      w_m: %{
        source: akimbo.seam.source,
        w_seam: akimbo.seam.w_seam,
        working_waistband: akimbo.seam.working_waistband,
        bar_push_pull: akimbo.seam.bar_course,
        pitch_comparison: hip_pitch([xt, sacrum, yt], chart, origin),
        complete_strokes: nil,
        coupled_bar_purchase: akimbo.seam.hip_offices.coupled_bar_purchase,
        finite_receiver: nil
      },
      filed_seventh_without_acquired_source: AtRestSeventhBridge.read(nil, gauge)
    }
  end

  defp hip_pitch([_, sacrum, _] = hips, chart, seat) do
    %{"axis" => axis, "step" => degrees} = CardRelationings.continuing()["pivot"]["upper"]
    up = vector([0, 1, 0], chart)

    for angle <- [-degrees, degrees] do
      rotate = fn point, sign ->
        add(
          sacrum,
          RoomRibbon.rotate(
            sub(point, sacrum),
            vector(axis, chart),
            sign * angle * :math.pi() / 180
          )
        )
      end

      [xt, _, yt] = after_pose = Enum.map(hips, &rotate.(&1, 1))
      returned = Enum.map(after_pose, &rotate.(&1, -1))
      repeated = Enum.map(after_pose, &rotate.(&1, 1))

      %{
        status: "PRETEND",
        degrees: angle,
        axis: vector(axis, chart),
        before: hips,
        after: after_pose,
        seat: point(seat, chart),
        delta: Enum.zip_with(after_pose, hips, &sub/2),
        relative_up: dot(sub(yt, xt), up),
        return: returned,
        inverse_residual: max_distance(hips, returned),
        repeat_error: max_distance(after_pose, repeated)
      }
    end
  end

  defp events(cards, ring, helical) do
    {:ok, baseline} = CardMotor.command(cards, :ft, "card", %{"ordinal" => 2})
    {:ok, pitched} = CardMotor.command(baseline, :ft, "cross", %{"delta" => -45})
    {:ok, returned} = CardMotor.command(pitched, :ft, "cross", %{"delta" => 45})
    [return_event, pitch_event | _] = returned["events"]
    {:error, refusal} = CardMotor.command(pitched, :ft, "waist", %{"delta" => 45})
    pose = ResponsiveApproach.initial()
    gallery = ResponsiveApproach.command(pose, "roundabout", %{"delta" => 24})
    gallery_return = ResponsiveApproach.command(gallery, "return", %{})
    groundward = [3, 0, -3]
    segment = Enum.find(ring.intervals, &(&1.from == 27))
    sector = hd(segment.cells)
    wall = Enum.at(sector.faces, 2)

    corners =
      Enum.map(wall.corners, fn [station, index] ->
        Enum.at(ring.sections_a[Integer.to_string(station)], index)
      end)

    candidate = Enum.map(corners, &add(&1, segment.delta_a))

    pair = %{
      station: 27,
      prior: corners,
      corners: candidate,
      contacts: [%{delta: 0}, %{delta: 1}]
    }

    cross =
      AtRestRestep.paired_line(pair, %{plane: %{"corners" => corners}, pocket: "comparison"})

    {:error, land} =
      AtRestRestep.sweep(nil, cards, nil, nil, %{
        "token" => "missing-current-lock",
        "face" => "A",
        "from" => [300, 60],
        "toward" => [302, 120]
      })

    %{
      card_pitch: %{
        baseline: baseline["sequence"],
        source: pitch_event["source"],
        elected: pitch_event,
        returned: return_event,
        recovered_reference: pitch_event["from"] == return_event["toward"],
        material_turn: TheatreStanding.current_turn(returned),
        refused_axis: refusal
      },
      gallery_regard: %{
        source: "ResponsiveApproach.fixed_gallery_plan/2",
        from: pose.yaw,
        toward: gallery.yaw,
        returned: gallery_return.yaw,
        exact_return:
          ResponsiveApproach.fixed_gallery_plan(pose, groundward) ==
            ResponsiveApproach.fixed_gallery_plan(gallery_return, groundward)
      },
      helical_regard: %{
        source: "AtRestOutreading.interpolate/3 · signed chord and filed sample",
        before: Map.new(~w(A B), &{&1, AtRestOutreading.interpolate(helical, 7, &1)}),
        particular: Map.new(~w(A B), &{&1, AtRestOutreading.interpolate(helical, 7.5, &1)}),
        toward: Map.new(~w(A B), &{&1, AtRestOutreading.interpolate(helical, 8, &1)}),
        repeated_a: AtRestOutreading.interpolate(helical, 7.5, "A"),
        outside_address: 16.5,
        outside_result: AtRestOutreading.interpolate(helical, 16.5, "A"),
        material_turn: TheatreStanding.current_turn(cards)
      },
      unsupported_landing: %{
        source:
          "AtRestRestep.paired_line/2 & sweep/6 · unrelated ring face translated for an adverse comparison",
        named_region: [27, 28],
        before: corners,
        after: candidate,
        chart_read: cross,
        specific_guard: land,
        supported_receipt: nil,
        material_turn: TheatreStanding.current_turn(cards)
      }
    }
  end

  defp delta(source, from, toward, up) do
    change = sub(toward, from)

    %{
      source: source,
      from: from,
      toward: toward,
      forward: change,
      reverse: sub(from, toward),
      extent: norm(change),
      signed_up: dot(change, up),
      inverse_residual: norm(sub(add(toward, sub(from, toward)), from))
    }
  end

  defp point(p, chart), do: CardRelationings.point(p, chart)
  defp vector(v, chart), do: ClaspedSections.vector(v, chart)
  defp max_distance(a, b), do: Enum.zip_with(a, b, &norm(sub(&1, &2))) |> Enum.max()
end

defmodule PublicSituationMachineTurnZero.Architecture.BillXXVIStationFaceTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestOutreading,
    BillXXVIStationFaceWitness,
    CageCensus,
    CardRelationings,
    ClaspedSections,
    ProjectioningManifold
  }

  alias PublicSituationMachineTurnZero.Floatationing.ThroughingSection

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @epsilon 1.0e-9

  setup_all do
    packet = BillXXVIStationFaceWitness.read()

    if System.get_env("PSM_CR277_WRITE_PACKET") == "1" do
      File.write!(
        Path.join(__DIR__, "cr277-station-face-xxvi.json"),
        Jason.Formatter.pretty_print(Jason.encode!(packet), indent: " ") <> "\n"
      )
    end

    %{packet: packet}
  end

  test "20–32 retain native cell sectors, winding, known ordinary face addresses and exact chart transport",
       %{packet: packet} do
    ring = packet.circular_source
    assert Enum.map(ring.stations, & &1.address) == Enum.to_list(20..32)
    assert length(ring.intervals) == 12

    assert Enum.map(ring.regions, & &1.id) ==
             ~w(cb:EIGHT-region-6 cb:EIGHT-region-7 cb:EIGHT-region-8)

    assert Enum.all?(ring.regions, &is_nil(&1.physical_join))
    assert ring.boundary == 28
    assert_close(find_station(ring, 24), [1.7, 3.6, -3])
    assert_close(find_station(ring, 28), [2.0807611844574883, 3.6, -2.0807611844574883])
    chords = ring.intervals |> Enum.slice(4, 4) |> Enum.sum_by(& &1.chord_extent)
    assert_delta(chords, 1.019378259427)
    assert_delta(norm(sub(find_station(ring, 28), find_station(ring, 24))), 0.994976924149)
    assert Enum.all?(ring.intervals, &(dot(&1.delta_a, [0, 1, 0]) == 0.0))
    refute ring.section_owner_binding
    refute ring.physical_join

    faces = for interval <- ring.intervals, cell <- interval.cells, face <- cell.faces, do: face
    assert length(faces) == 576
    cited = Enum.filter(faces, & &1.published_ordinary_outer_id)
    assert length(cited) == 32

    assert Enum.map(cited, & &1.published_ordinary_outer_id) ==
             packet.dimensional_consumer.published_outer_faces

    assert Enum.count(faces, & &1.native_mesh_boundary) >= 192

    for face <- faces do
      assert_delta(norm(face.winding_normal_a), 1)

      corners =
        Enum.map(face.corners, fn [station, index] ->
          Enum.at(ring.sections_a[Integer.to_string(station)], index)
        end)

      assert Enum.all?(face.edges, &(&1 > 0))
      [a, b, c, d] = corners
      assert norm(cross(sub(b, a), sub(d, a))) > @epsilon
      assert length(Enum.uniq([a, b, c, d])) == 4

      for p <- corners,
          do: assert_close(CardRelationings.native_point(CardRelationings.point(p, "B"), "B"), p)

      if face.planar_departure < @epsilon do
        for chart <- ~w(A B) do
          ordered = Enum.map(corners, &CardRelationings.point(&1, chart))
          center = CardRelationings.point(face.center_a, chart)
          ray = ClaspedSections.vector(face.winding_normal_a, chart)
          hit = ProjectioningManifold.finite_incidence(ordered, sub(center, ray), ray)
          assert hit.inside
          assert_delta(hit.parameter, 1)
          assert_delta(hit.signed, 1)
          # The reverse test keeps the same native plane and flips incidence.
          reverse =
            ProjectioningManifold.finite_incidence(ordered, add(center, ray), scale(ray, -1))

          assert reverse.inside
          assert_delta(reverse.signed, -1)
          assert_close(hit.point, reverse.point)
        end
      else
        assert face.planar_departure > 0
      end
    end

    for face <- cited do
      %{active: active, original: original} = face.published_frames
      assert_delta(dot(cross(active.u, active.v), active.normal), 1)
      assert_delta(dot(cross(original.u, original.v), original.normal), 1)
      assert dot(active.normal, original.normal) < 0
    end
  end

  test "an equivalent coordinate refuses the wrong source or station family", %{packet: packet} do
    ring = packet.circular_source
    a = find_station(ring, 24)
    b = find_station(ring, 28)
    from = %{chart: "A", source: "cb:yt-pipe", point: a}
    toward = %{from | point: b}

    assert {:ok, %{"A" => %{forward: [^a, ^b]}, "B" => across}} =
             ThroughingSection.detached_segment(from, toward)

    assert across.inverse < @epsilon

    assert {:error, :mixed_source_or_chart} =
             ThroughingSection.detached_segment(from, %{toward | source: "other"})

    assert {:error, :mixed_source_or_chart} =
             ThroughingSection.detached_segment(from, %{toward | chart: "B"})

    assert {:error, :coincident_endpoints} = ThroughingSection.detached_segment(from, from)
    assert packet.dimensional_consumer.cage.summary["addresses"] == 512
    assert length(packet.dimensional_consumer.inward_eight) == 24
    refute CageCensus.resolve("cb:yt-pipe/24")
    refute AtRestOutreading.boundary(32, 24)
  end

  test "signed Machine Piece offsets, native Collar miss and separate Head/Tail survive their proper inverse",
       %{packet: packet} do
    a = packet.machine_piece["A"]
    b = packet.machine_piece["B"]
    assert_close(a.seat.point, [3, 1, -3])
    assert_close(b.seat.signed_up, [0, 0, -1])

    for {a_offset, b_offset} <- Enum.zip(a.offsets, b.offsets) do
      assert a_offset.source == b_offset.source
      assert_close(CardRelationings.point(a_offset.from, "B"), b_offset.from)
      assert_close(ClaspedSections.vector(a_offset.forward, "B"), b_offset.forward)
      assert_delta(a_offset.extent, b_offset.extent)
      assert_delta(a_offset.signed_up, b_offset.signed_up)
      assert a_offset.inverse_residual < @epsilon and b_offset.inverse_residual < @epsilon
    end

    assert Enum.map(a.pinning.staging.stages, & &1.reference_height) == [2.63, 2.76, 2.89, 3.02]
    assert a.pinning.staging.return_order == [3, 2, 1, 0]

    assert Enum.all?(
             a.pinning.staging.stages,
             &(&1.tail == a.pinning.staging.reference_tail.endpoints)
           )

    assert Enum.map(a.pinning.five_targets, & &1.id) ==
             ~w(center lower-left lower-right upper-right upper-left)

    assert a.pinning.prospective_string.interim_head.point !=
             a.pinning.prospective_string.interim_interim_tail.point

    refute a.pinning.prospective_string.interim_interim_tail.confirmation
    refute a.pinning.actual_retained_tail
    refute a.pinning.staging.supported_receiver
    refute a.filed_seventh_without_acquired_source

    for read <- [a, b] do
      collar = read.cup_collar_sail
      assert collar.nominal["inverseResidual"] < @epsilon
      assert length(collar.transported_offsets) == 4
      assert collar.nominal["recovered"] == collar.nominal["purchases"]
      assert_delta(collar.valve["nativeThrough"]["valve"]["signedIncidence"], 1.0)
      assert collar.valve["nativeThrough"]["valve"]["forwardInsideSection"]
      miss = collar.directed_miss
      assert miss["standing"] == "parallel-miss"
      assert_delta(miss["planeSeparation"], -0.49023398720124556)
      assert_delta(miss["finiteParallel"]["segmentDistance"], 1.4300281393031007)

      assert miss["finiteParallel"]["return"] ==
               Enum.reverse(miss["finiteParallel"]["nearestSegment"])

      refute miss["parameter"]
      refute miss["loadedSection"]
      refute miss["support"]
      refute collar.fitted

      for candidate <- collar.xt_candidates do
        assert length(candidate.first_xt) == 2 and length(candidate.second_xt) == 1
        assert Enum.all?(candidate.first_xt ++ candidate.second_xt, &is_nil(&1.mounted_face))
        assert candidate.signed_inverse_residual < @epsilon
        refute candidate.second_xt_face.mounted
        refute candidate.qualified
      end

      refute read.w_m.complete_strokes
      refute read.w_m.finite_receiver

      for pitch <- read.w_m.pitch_comparison do
        assert pitch.inverse_residual < @epsilon
        assert_delta(pitch.repeat_error, 0.106653113186)
      end
    end

    assert a.distinct_address_families.pan_24["occupiedPassageAvailable"] == false
    assert a.distinct_address_families.pan_24["point"] != find_station(packet.circular_source, 24)
    assert a.distinct_address_families.axial.wall.axial_gap == 1.46
    assert a.distinct_address_families.operating.native_elevation_change < 0
    refute a.distinct_address_families.glass_e.mounted_e3_transform
  end

  test "elected, reversed and refused readings retain their event ancestry and no material TURN",
       %{packet: packet} do
    events = packet.events
    pitch = events.card_pitch
    assert pitch.elected["reading"]["office"] == "PRETEND embodied Deformationing"
    assert pitch.elected["rest"] == pitch.returned["rest"]
    assert pitch.elected["toward"] == pitch.returned["from"]
    assert pitch.elected["reading"]["signedQuarterDegrees"] == -45
    assert pitch.returned["reading"]["signedQuarterDegrees"] == 45
    assert pitch.recovered_reference
    assert pitch.refused_axis =~ "other purchasing reference"
    refute pitch.elected["consequential"]
    refute pitch.material_turn
    assert events.gallery_regard.exact_return
    assert events.gallery_regard.toward != events.gallery_regard.from
    assert events.gallery_regard.returned == events.gallery_regard.from
    helical = events.helical_regard
    assert helical.particular["A"] == helical.repeated_a
    assert helical.particular["A"].neighbors == [7, 8]
    assert_delta(helical.particular["B"].return_address, 7.5)
    assert_close(helical.particular["B"].reverse, scale(helical.particular["B"].direction, -1))
    assert helical.particular["A"].filed.chord_gap > 0
    refute helical.outside_result
    refute helical.material_turn
    landing = events.unsupported_landing
    assert landing.before != landing.after
    assert landing.chart_read.charts["A"].return == landing.before
    refute landing.chart_read.comparison.ordered_equal
    refute landing.chart_read.result
    refute landing.supported_receipt
    refute landing.material_turn
    assert is_binary(landing.specific_guard)
    assert BillXXVIStationFaceWitness.read() == packet

    filed = Path.join(__DIR__, "cr277-station-face-xxvi.json")

    assert filed |> File.read!() |> Jason.decode!() ==
             packet |> Jason.encode!() |> Jason.decode!()
  end

  defp find_station(ring, address), do: Enum.find(ring.stations, &(&1.address == address)).point
  defp assert_delta(a, b), do: assert_in_delta(a, b, @epsilon)
  defp assert_close(a, b), do: assert(norm(sub(a, b)) < @epsilon)
end
