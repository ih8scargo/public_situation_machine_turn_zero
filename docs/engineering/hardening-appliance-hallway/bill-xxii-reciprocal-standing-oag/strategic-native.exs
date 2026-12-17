alias PublicSituationMachineTurnZero.Architecture.{
  AtRestBodilySection,
  AtRestBoundedFurnishing,
  AtRestConjoint,
  AtRestFiniteRegistration,
  AtRestHarbor,
  AtRestNativeIII,
  AtRestRestep,
  AtRestScene,
  AtRestSuccessor,
  AtRestTableGauge,
  AtRestTheatre,
  Bearingings,
  BoundedStageOne,
  CardRelationings,
  CardThreshold,
  CollarRegistration,
  ConditionalCorrespondencing,
  Computatorium,
  ConstitutionalAlignment,
  ContinuityProduction,
  EmbodiedRegarding,
  FurnishingSurface,
  HelicalNext,
  HeldPurchase,
  OutingProjection,
  ProjectioningManifold,
  ResoundingReadiness,
  ResponsiveApproach,
  SameMaterialSource,
  TheatreStanding,
  TraversalingPurchase,
  TransverseRegarding,
  UpstandingRegarding,
  VolumetricStanding
}

alias PublicSituationMachineTurnZero.Grounding
alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, SteeringAccount}
alias PublicSituationMachineTurnZeroWeb.Endpoint
alias PublicSituationMachineTurnZero.Workshop.{SnailWeave, SnailWeaveGeometry}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2, dot: 2]

"psm_thirtieth_restep_" <> _ = System.fetch_env!("PSM_DEV_DATABASE")
false = AtRestRestep.synthetic?()
[output] = System.argv()
profiles = "BILL_LESSON_FIXTURE" |> System.fetch_env!() |> File.read!() |> Jason.decode!()
sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
helical = HelicalNext.reference()
world = Computatorium.native_world()
survey = ResponsiveApproach.source()
reference = Computatorium.reference()
registration = Computatorium.registration()
medium = TraversalingPurchase.medium()
bodily = AtRestBodilySection.pinning()
arch = SnailWeaveGeometry.model(SnailWeave.new())
crossing = sources["projectioning-crossing"]
optics = BoundedStageOne.phase_registration(sources)
[pin, far] = bodily.there
true = abs(norm(sub(far, pin)) - 6) < 1.0e-12
fifth = FurnishingSurface.fifth_projection()
native_five = TheatreStanding.five_reference()
staging = ProjectioningManifold.reliable()["staging"]
collar_source = CardThreshold.source()

seat_vector = fn vector, chart ->
  sub(CardRelationings.point(vector, chart), CardRelationings.point([0, 0, 0], chart))
end

defmodule BillStrategicCsv do
  def headers(exports) do
    Map.new(exports, fn {office, document} ->
      [header | rows] = String.split(document, "\n", trim: true)
      {office, %{header: header, physical_data_lines: length(rows)}}
    end)
  end
end

owners =
  for {role, chart, count} <- [{"teacher", "A", 39}, {"student", "B", 20}], into: %{} do
    {:ok, token} =
      CoStewardingProfile.authenticate(Map.fetch!(profiles, role), "synthetic-private-passphrase")

    {:ok, state} = Grounding.read(token)
    expected = [state["scope"], state["revision"], state["cardMotor"]["sequence"]]
    %{cards: cards} = Grounding.diorama_standing(token)
    nil = TheatreStanding.current_turn(cards)
    nil = SameMaterialSource.read(cards)

    a = Grounding.here_engaging(token, "personal", expected, "A")
    b = Grounding.here_engaging(token, "personal", expected, "B")
    nil = Grounding.here_engaging(token, "work", expected, chart)
    nil = Grounding.here_engaging(token, "personal", List.replace_at(expected, 2, -1), chart)
    nil = Grounding.here_engaging(token, "personal", List.replace_at(expected, 1, -1), chart)
    true = a.frame == b.frame and a.file == b.file
    nil = a.material_receipt
    nil = b.holding_zeroes.tail.actual_pinning
    0 = b.new_occupancy
    own = if chart == "A", do: a, else: b

    {:ok, folder, nil} =
      Grounding.ordinary_resources(token, "personal", [], nil, 0, standing: expected)

    build = System.fetch_env!("PSM_APP_BUILD")
    groundward = %{folder: Map.take(folder, ~w(id label)), file: own.file, acquired_file: nil}

    context =
      BoundedStageOne.context(build, crossing.source, token, %{turn: own.turn}, cards)

    reading = AtRestConjoint.read(cards, sources, chart, groundward, helical, context)
    support = AtRestFiniteRegistration.sacral(own, reading)
    nil = support.common_tunneling
    nil = support.acquired_landing
    nil = support.originating_pinning
    ledger = AtRestFiniteRegistration.ledger(cards, own, ["one", "two"])

    window =
      context
      |> Map.new(fn {key, value} -> {Atom.to_string(key), value} end)
      |> Map.merge(%{
        "action" => "opening",
        "chart" => chart,
        "source" => optics.source,
        "receiver" => optics.receiver,
        "pending" => true
      })

    {:error, :missing_election_or_assent} =
      BoundedStageOne.read(window, context, %{phase: optics})

    {:error, :foreign_owner} =
      BoundedStageOne.read(Map.put(window, "owner_scope", "unrelated"), context, %{phase: optics})

    {:error, :stale_revision} =
      BoundedStageOne.read(Map.put(window, "revision", "earlier"), context, %{phase: optics})

    {:ok, %{opened: false} = opening_control} =
      BoundedStageOne.read(Map.put(window, "elected", true), context, %{phase: optics})

    {:error, :unauthorized_pathway} =
      ConditionalCorrespondencing.mutual({nil, cards, %{}, nil}, {nil, cards, %{}, nil})

    {:error, outing} =
      OutingProjection.read(%{"holding" => role}, nil, nil, "uninvited owner", chart, 0)

    held = HeldPurchase.current(cards, chart, AtRestRestep.read(cards, "personal", nil))
    true = held.state != "acquired"

    plan = FurnishingSurface.ordinary_proposal(cards)
    road = FurnishingSurface.road_registration(plan)
    [a_five, antecedent] = native_five

    local_five =
      CardThreshold.chart(
        sub(a_five, antecedent),
        [0, 0, 0],
        ProjectioningManifold.reliable()["here"]["basis"]
      )

    center = plan["plane"]["center"]
    receiver_five = CardThreshold.resolve(local_five, center, plan["plane"]["basis"])
    pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
    view = TransverseRegarding.read(reference, pose, plan, chart)
    aligned = ConstitutionalAlignment.read(cards, chart)
    collar = CollarRegistration.prospective(plan, aligned, chart)
    body = EmbodiedRegarding.read(pose.human_pivot, pose.seated_plane, nil, chart)
    resounding = ResoundingReadiness.read(cards)
    nil = resounding.cloth.fitted_support
    nil = resounding.twist.signed_intermediate_handoff
    false = resounding.twist.applied
    nil = UpstandingRegarding.source(cards, pose)
    nil = AtRestTableGauge.treadmill_course(cards, "personal", "forward")
    nil = AtRestTableGauge.treadmill_course(cards, "personal", "reverse")
    nil = ContinuityProduction.source_line(cards, "personal", chart, token, expected)
    {:error, onward} = HelicalNext.onward(cards)
    %{} = issuing = Grounding.zeroth_issuing(token, "personal", cards, expected)
    0 = map_size(issuing)

    resolution = AtRestBoundedFurnishing.read("gauge", cards, sources, nil).resolution

    moved =
      for station <- [-2, 0, 2] do
        trial =
          put_in(
            cards,
            ["native", "A"],
            Map.put(get_in(cards, ["native", "A"]) || %{}, "bar_scan", station)
          )

        read = AtRestBoundedFurnishing.read("gauge", trial, sources, nil).resolution
        true = read.station == station
        Map.take(read, [:station, :degrees, :charts, :bar_contact, :revision])
      end

    comparisons =
      for face <- ["A", "B"], into: %{} do
        result = resolution.charts[face]
        [from, target] = result.toward_here
        interval = norm(sub(target, from))
        true = abs(interval - 6) < 1.0e-12

        {face,
         %{
           return_line: [from, target],
           extent: interval,
           charted_road: result.seven,
           held_road_from: result.held,
           native_purchasing_route: result.five
         }}
      end

    optical = %{eye: body["eye"], light: body["light"]}
    route = AtRestHarbor.issuing_reference(sources, chart)
    nil = route.fitted_contact
    rear_direction = seat_vector.([0, 0, -1], chart)
    seat = CardRelationings.point(medium["seat"], chart)
    cup = collar["cupToCollar"]["cup"]
    circular_read = VolumetricStanding.read(cards, plan, %{})
    nil = get_in(circular_read, ["oag", "gauge"])

    contour =
      Map.take(HelicalNext.regarding(helical, chart), [
        :station_step,
        :stations,
        :fixed_eye,
        :next_pitch
      ])

    {:ok, steering, _} = Grounding.steering_snapshot(token, "personal")

    csv =
      case SteeringAccount.snapshot(
             Endpoint,
             steering,
             %{
               "originatingStanding" => %{"volumes" => circular_read}
             },
             "primary",
             SteeringAccount.contemporary_schema()
           ) do
        {:ok, exports} ->
          %{
            disposition: "producer read with bounded TURN ZERO operands",
            offices: BillStrategicCsv.headers(exports)
          }

        {:error, reason} ->
          %{disposition: "held", reason: reason}
      end

    marks = Enum.take(FurnishingSurface.read(cards)["authoredMarks"]["marks"], count)
    control_state = Map.take(AtRestNativeIII.locative_receipts(cards), [:first, :successor])
    own_room = Enum.find(ResponsiveApproach.source()["doors"], &(&1["id"] == steering["door"]))
    consoling = Enum.find(Computatorium.joining_lines(), &(&1.id == "consoling"))

    {role,
     %{
       frame: own.frame,
       file: own.file,
       chart: chart,
       term: plan["draftDigest"],
       phase: "prepared TURN ZERO",
       unrelated_holding_stale_sequence_and_wrong_revision_refused: true,
       apprenticeship_surfacing: %{
         owner_local_sacral_pittoning:
           Map.take(support, [
             :office,
             :source,
             :phase,
             :left_hip,
             :right_hip,
             :sacral,
             :groundward,
             :groundward_extent,
             :voicing_mouth,
             :regarding_eye,
             :prepared_bearing,
             :support,
             :originating_pinning,
             :acquired_landing,
             :common_tunneling
           ]),
         second_and_seventh: %{
           ordered_owner_seventh: own.seventh,
           saved_two: own.two,
           seam: view["seam"],
           bar: view["bar"],
           position: view["position"],
           fold: view["foldDegrees"],
           from_ninth: view["fromNinth"],
           regarding: view["lockings"]
         },
         paired_eye_and_light_comparison: reading.conjoint_zero.paired_extent,
         prepared_optics: reading.optical,
         prepared_closed_facing: reading.ray_line,
         looked_furnished_phase: reading.phase.pending,
         author_opening_controls: %{
           unelected_refused: true,
           foreign_refused: true,
           stale_revision_refused: true,
           declared_election_without_fitted_assent: opening_control,
           bilateral_eighth_without_receipts_refused: true,
           uninvited_outing_result: outing
         },
         held_purchase: held.state,
         actual_eighth: nil,
         actual_mount: nil,
         source_budget: Map.take(ledger, [:source, :condition, :stringing, :chaining, :turn])
       },
       selected_marks: Enum.map(marks, &Map.take(&1, ~w(identity mark address cumulativeCount))),
       locative_receipts: control_state,
       authored_road:
         Map.take(road, ~w(registration path developed chord fromFrame receivingAddress)),
       signed_owners: %{
         "A" =>
           Map.take(a, [:here, :two, :receiver, :seventh, :ninth, :bearing, :holding_zeroes]),
         "B" => Map.take(b, [:here, :two, :receiver, :seventh, :ninth, :bearing, :holding_zeroes])
       },
       native_return: %{
         source: "AtRestBoundedFurnishing.read/4 · resolution · AtRestBodilySection.pinning/0",
         charts: comparisons,
         station: resolution.station,
         bar_contact: resolution.bar_contact,
         source_plane: resolution.plane,
         direct_five_sightline: resolution.direct,
         trials: moved,
         count: map_size(comparisons)
       },
       operative_five: %{
         structural_issuing: route,
         authored_receiver_four: CardRelationings.point(center, chart),
         receiver_frame_five_comparison: CardRelationings.point(receiver_five, chart),
         receiver_frame_basis: own.receiver.basis,
         structural_fifth_in_chart: CardRelationings.point(fifth.point, chart),
         authored_mark_loaded_at_five: nil
       },
       coiling: contour,
       gauge: %{native: AtRestTableGauge.gauge(), acquired: nil, on_on_refusal: onward},
       local_extent: %{
         frame: AtRestSuccessor.read(cards, "personal").frame,
         rooming_door: Map.take(own_room, ~w(id source threshold jamb opening bearing)),
         physical_rooming_interval: nil,
         native_cubical: Map.take(circular_read["landinging"], ~w(bounds base top height))
       },
       seat: seat,
       body_optics: optical,
       cup_to_collar: collar["cupToCollar"],
       valve: collar["valve"],
       seat_to_cup_rear_component: dot(sub(cup, seat), rear_direction),
       resounding: Map.take(resounding, [:source, :twist, :pending_unbuttoning, :continuity]),
       consoling_surface: %{
         source: consoling.source,
         points: Enum.map(consoling.points, &CardRelationings.point(&1, chart)),
         mounted: nil
       },
       outward_read: csv,
       received_material: nil,
       observed_student_footings: nil,
       acquired_yt_offset: nil,
       rooming_signed_interval: nil
     }}
  end

true = owners["teacher"].frame != owners["student"].frame

evidence = %{
  executable: System.fetch_env!("PSM_APP_BUILD"),
  owners: owners,
  common: %{
    native_cob_return_extent: norm(sub(far, pin)),
    archway_crossing: %{
      sampled_archways: Enum.filter(arch.lines, &String.starts_with?(&1.id, "zeroeth-")),
      sketch_relation:
        Map.take(arch.crossing, [:first, :second, :monitor_registration, :yt_through]),
      zeroeth_reference: Map.new(~w(A B), &{&1, Bearingings.zeroeth(&1)}),
      cubical_bounds: world["six"],
      native_crossing:
        Map.new(~w(A B), &{&1, ProjectioningManifold.corner_regard(crossing, "lower-left", &1)}),
      screen_filing: survey["screens"],
      detached_radical_comparator: AtRestTheatre.read(world, survey).cutaway,
      installed_conjoint_width: nil,
      installed_screen_offset: nil
    },
    seating: Map.take(medium, ~w(seat sacral groundward needle)),
    raw_native_five: native_five,
    structural_fifth: Map.drop(fifth, [:table]),
    native_gallery: %{
      stock: world["six"],
      station_data: helical.courses,
      source: helical.source,
      seat: helical.seat,
      fixed_eye: helical.eye,
      groundward_to_seam: helical.ground_to_seam,
      prepared_station_step: helical.station_step,
      directed_groundward: helical.groundward
    },
    native_stage: %{
      plane: staging,
      apron: reference.apron,
      staging_source:
        "ProjectioningManifold.reliable/0 · Computatorium.reference/0 · prepared arm"
    },
    native_footing: %{tongue_reference: collar_source["tongue"]["footing"], physical_support: nil},
    fixed_seat_eye_six: Map.take(registration.optics, [:structural_table, :finished_table]),
    mounted_curtain: nil,
    observed_consequence: nil,
    deferred_evaluation: nil,
    hand_memo: nil
  }
}

File.write!(output, Jason.encode!(evidence, pretty: true) <> "\n")
