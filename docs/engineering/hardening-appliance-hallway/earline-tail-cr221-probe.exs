alias PublicSituationMachineTurnZero.{Grounding, Repo}
alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

alias PublicSituationMachineTurnZero.Architecture.{
  AcquiredTail,
  AtRestConjoint,
  AtRestObservationaryNetting,
  AtRestNativeIII,
  OperativeAtRest,
  AtRestRecursive,
  BoundedStageOne,
  HelicalNext,
  HeldPurchase,
  TwoZeroLocalities,
  AtRestEmbodiedCob,
  AtRestPlaneRegister,
  AtRestRestep,
  AtRestScene,
  AtRestStorybooking,
  AtRestSuccessor,
  Computatorium,
  ConjointZero,
  FurnishingSurface,
  ProjectioningManifold,
  RetainedFifth,
  CardRelationings,
  ClaspedSections,
  ContinuityProduction,
  EmbodiedRegarding,
  ResponsiveApproach,
  SameMaterialSource,
  TerminalBearinging,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Workshop.RoomRibbon
import Ecto.Query

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, dot: 2, norm: 1, sub: 2]

candidate = "772fac800a6f8641ffab4d183e9d80b0f2223fb3"
{revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^candidate = String.trim(revision)
app = :public_situation_machine_turn_zero
database = "psm_thirtieth_restep_earline_cr210_native"
^database = System.fetch_env!("PSM_TEST_DATABASE")
Application.put_env(app, :dev_routes, true)

Application.put_env(
  app,
  Repo,
  Keyword.put(Application.fetch_env!(app, Repo), :pool, DBConnection.ConnectionPool)
)

Application.put_env(app, :private_machine,
  database: database,
  presentation: "thirtieth-at-rest",
  constitutional_shell: true,
  constitutional_succession: true,
  two_zero_localities: true,
  encompassing_cards: true,
  synthetic_restep: true,
  fixture_extents: 2
)

Logger.configure(level: :warning)
{:ok, _} = Application.ensure_all_started(app)
^database = Repo.config()[:database]

tolerance = 1.0e-9
fit = fn left, right -> norm(sub(left, right)) < tolerance end
b_inverse = &CardRelationings.native_point(&1, "B")
b_up = ClaspedSections.vector([0, 1, 0], "B")
true = fit.(b_up, [0, 0, -1])

{:error, {:probe, result}} =
  Repo.transaction(
    fn ->
      names = Repo.all(from p in CoStewardingProfile, select: p.name)
      2 = length(names)
      true = Enum.all?(names, &String.starts_with?(&1, "cr058-harbor-"))
      credentials = System.fetch_env!("PSM_TAIL_B_FIXTURE_PASSPHRASE")

      profiles =
        for name <- names do
          {:ok, token} = CoStewardingProfile.authenticate(name, credentials)
          {:ok, row} = Grounding.read(token)
          %{token: token, row: row}
        end

      {[%{token: owner, row: before}], [%{token: peer, row: peer_before}]} =
        Enum.split_with(
          profiles,
          &match?(%{"index" => 1}, TheatreStanding.current_turn(&1.row["cardMotor"]))
        )

      cards = before["cardMotor"]
      holding = before["folder"]["id"]
      guard = [before["scope"], before["revision"], cards["sequence"]]
      %{turn: turn, binding: binding} = source = SameMaterialSource.read(cards)
      1 = turn["index"]
      own = Grounding.groundward_registration(owner, holding, guard)

      other =
        Grounding.groundward_registration(peer, holding, [
          peer_before["scope"],
          peer_before["revision"],
          peer_before["cardMotor"]["sequence"]
        ])

      true = own.owner_scope != other.owner_scope and own.folder != other.folder
      nil = Grounding.groundward_registration(owner, holding, [before["scope"], -1, -1])
      nil = TerminalBearinging.read(cards)
      nil = ContinuityProduction.source_line(cards, holding, "B", peer, guard)
      nil = ContinuityProduction.source_line(cards, holding, "wrong", owner, guard)

      {:ok, %{acquired: %{turn: 1}, prepared_refusal: prepared_refusal}} =
        AtRestRestep.interpolation_read(cards, holding, nil)

      {:ok, replayed} = AtRestStorybooking.replay(turn)
      4 = length(replayed["carried"])

      :unavailable =
        AtRestStorybooking.replay(update_in(turn, ["deformation", "carried"], &Enum.reverse/1))

      :unavailable = AtRestStorybooking.replay(put_in(turn, ["regarding", "interpolation"], 42))

      native_pose = ResponsiveApproach.restore(cards["native"]["A"])

      occurrence = %{
        turn: turn["index"],
        preceding_turn: turn["preceding"],
        door: native_pose.locality,
        pocketing: binding.pocket,
        address: binding.address,
        file: Map.take(binding.file, ~w(id revision)),
        term: binding.term,
        road: binding.road["registration"]
      }

      acquired =
        for chart <- ~w(B A) do
          %{turn: 1} =
            line = ContinuityProduction.source_line(cards, holding, chart, owner, guard)

          %{} = local = AtRestStorybooking.local(cards, chart, nil, source)

          %{pin: pin, current: %{tail: tail}, roundabout: %{supported_return: nil}} =
            tail_read = AcquiredTail.read(cards, chart)

          %{"hips" => %{"left" => left, "right" => right}, "sacral" => sacral} =
            body =
            EmbodiedRegarding.read(native_pose.human_pivot, native_pose.seated_plane, nil, chart)

          [_, _, _] = local.optics.sections
          4 = length(local.signed)
          true = local.term == binding.term and local.road == line.registration
          true = fit.(tail_read.roundabout.computational_pin, pin)

          %{
            chart: chart,
            exact: line.exact_return,
            interval: line.course.interval,
            full_road: line.course.filed.developed,
            seventh: local.signed,
            hip_order: [left, sacral, right],
            seat: body["seat"],
            camera: body["camera"],
            eye: body["eye"]["origin"],
            lower_pivot: body["degrees"],
            lower_axis: body["axis"],
            optical_hip_inverse: Enum.max(Enum.map(local.optics.sections, & &1.inverse)),
            bearing: turn["reciprocalSuccession"]["bearing"],
            seventh_election:
              Map.take(turn["regarding"], ~w(waist cross bearing_offset interpolation)),
            seventh_phase: tail_read.current.phase,
            pin: pin,
            tail: tail,
            filed_return: tail_read.roundabout.filed_return,
            supported_return: nil
          }
        end

      [b, a] = acquired
      true = b.exact == a.exact

      for key <- [:seat, :camera, :eye, :pin, :tail, :filed_return] do
        true = fit.(b_inverse.(Map.fetch!(b, key)), Map.fetch!(a, key))
      end

      for key <- [:hip_order, :seventh] do
        matches =
          Enum.zip_with(Map.fetch!(b, key), Map.fetch!(a, key), fn bp, ap ->
            fit.(b_inverse.(bp), ap)
          end)

        true = Enum.all?(matches)
      end

      [b_left, _, b_right] = b.hip_order
      [a_left, _, a_right] = a.hip_order
      relative = dot(sub(b_right, b_left), b_up)
      true = abs(relative - dot(sub(a_right, a_left), [0, 1, 0])) < tolerance

      regards =
        for delta <- [-24, 24] do
          pose = ResponsiveApproach.command(native_pose, "roundabout", %{"delta" => delta})
          ephemeral = put_in(cards, ["native", "A"], pose)
          %{} = result = AtRestStorybooking.local(ephemeral, "B", nil, source)
          true = result.signed == b.seventh
          true = result.receiver == AtRestStorybooking.local(cards, "B", nil, source).receiver

          %{"seat" => seat, "camera" => camera, "eye" => %{"origin" => eye}} =
            EmbodiedRegarding.read(pose.human_pivot, pose.seated_plane, nil, "B")

          true = seat == b.seat and camera == b.camera and eye == b.eye
          true = AcquiredTail.read(ephemeral, "B") == AcquiredTail.read(cards, "B")
          %{yaw: pose.yaw, separate_lower_pivot: pose.human_pivot, retained_bearing: b.bearing}
        end

      true = Enum.uniq_by(regards, & &1.yaw) == regards
      {:ok, ^before} = Grounding.read(owner)
      {:ok, ^peer_before} = Grounding.read(peer)
      %{} = successor = AtRestSuccessor.read(cards, holding)

      # Reproduce the PRINT's signed +/-45 comparison, independently of the acquired election.
      %{
        "upper" => %{"axis" => axis, "step" => step},
        "sacral" => center,
        "seat" => registered_seat
      } =
        CardRelationings.continuing()["pivot"]

      registration =
        Jason.decode!(File.read!("priv/grounding/eighteenth/civic-registration.json"))[
          "registration"
        ]

      ^registered_seat = registration["seat"]

      trials =
        for degrees <- [-step, step] do
          rotate = fn p ->
            add(center, RoomRibbon.rotate(sub(p, center), axis, degrees * :math.pi() / 180))
          end

          [l, r] = Enum.map(~w(left right), &rotate.(registration["hips"][&1]))
          lb = CardRelationings.point(l, "B")
          rb = CardRelationings.point(r, "B")
          true = fit.(b_inverse.(lb), l) and fit.(b_inverse.(rb), r)
          signed = dot(sub(rb, lb), b_up)
          true = abs(signed - dot(sub(r, l), [0, 1, 0])) < tolerance

          %{
            trial_degrees: degrees,
            a_hips: [l, r],
            b_hips: [lb, rb],
            signed_right_minus_left: signed
          }
        end

      angles = ConjointZero.signed_resolution()
      45 = round(angles.prepared)

      true =
        abs(angles.appointed_seventh - :math.atan(1 / :math.sqrt(2)) * 180 / :math.pi()) <
          tolerance

      nil = angles.material_head_confirmation
      nil = angles.material_tail_pinning

      crossing = Enum.find(AtRestScene.read().things, &(&1.id == "projectioning-crossing"))
      inscriptions = Computatorium.registration().inscriptions
      source_halves = Enum.filter(inscriptions, &(&1.id in ["half-here", "half-across"]))
      2 = length(source_halves)

      filed_road = FurnishingSurface.acquired_road(turn)
      true = filed_road["registration"] == binding.road["registration"]
      road_measures = Computatorium.ordinary_road_measures(filed_road)
      [left_half, road_center, right_half] = road_measures.re_step.points
      true = abs(norm(sub(left_half, road_center)) - 0.5) < tolerance
      true = abs(norm(sub(right_half, road_center)) - 0.5) < tolerance

      for office <- successor.offices do
        true = fit.(b_inverse.(office.b.center), office.a.center)
        true = fit.(office.b.normal, ClaspedSections.vector(office.a.normal, "B"))

        true =
          Enum.zip(office.b.corners, office.a.corners)
          |> Enum.all?(fn {signed, native} -> fit.(b_inverse.(signed), native) end)
      end

      scene_sources = Map.new(AtRestScene.read().things, &{&1.id, &1})

      archive =
        for pose <- ~w(filed forearm) do
          [b_trial, a_trial] =
            for chart <- ~w(B A) do
              params = %{
                "target" => "projectioning-crossing",
                "chart" => chart,
                "side" => "right",
                "pose" => pose,
                "pivot" => 0
              }

              report = AtRestEmbodiedCob.read(scene_sources, %{}, params)
              nil = report.wrist.sleeve_clearance
              nil = report.sleeve.radius
              :visual_regarding = report.receiving.modality
              ^report = AtRestEmbodiedCob.read(scene_sources, %{}, params)
              Map.take(report, [:chart, :target, :wrist, :sleeve, :comparison, :receiving])
            end

          for key <- [:from, :toward] do
            true = fit.(b_inverse.(b_trial.wrist[key]), a_trial.wrist[key])
          end

          true = fit.(ClaspedSections.vector(a_trial.wrist.axis, "B"), b_trial.wrist.axis)
          true = fit.(b_inverse.(b_trial.sleeve.entry), a_trial.sleeve.entry)
          true = abs(b_trial.comparison.bend - a_trial.comparison.bend) < tolerance
          [b_trial, a_trial]
        end

      phases =
        for chart <- ~w(B A) do
          plane = AtRestPlaneRegister.local_groundward(own, chart)
          true = plane.occurrence == own.occurrence
          nil = plane.there
          fifth = FurnishingSurface.fifth_projection(chart)
          retained = RetainedFifth.read(cards, turn, chart)
          retained_fifth = get_in(retained || %{}, [:purchase, "fifthPoint"])
          nil = retained_fifth
          diagonal = ProjectioningManifold.crossing_regard(crossing, chart)
          nil = diagonal.common_square_binding

          %{
            chart: chart,
            planes: Map.take(plane, [:grounded_here, :raised_reference, :inclined_reference]),
            structural_fifth: fifth,
            retained_fifth:
              if(retained,
                do: %{
                  phase: retained.phase,
                  four: retained.purchase["four"],
                  fifth_point: retained_fifth
                }
              ),
            crossing_diagonals: diagonal.diagonals
          }
        end

      [bp, ap] = phases
      true = fit.(b_inverse.(bp.structural_fifth.point), ap.structural_fifth.point)

      true =
        fit.(bp.structural_fifth.offset, ClaspedSections.vector(ap.structural_fifth.offset, "B"))

      duplicate = CardRelationings.point(bp.structural_fifth.point, "B")
      duplicate_map_error = norm(sub(b_inverse.(duplicate), ap.structural_fifth.point))
      true = duplicate_map_error > tolerance

      for key <- [:a, :b] do
        [first, following] = bp.crossing_diagonals[key].halves
        true = fit.(first.toward, following.from)
        true = abs(first.extent - :math.sqrt(8)) < tolerance
        true = abs(following.extent - :math.sqrt(8)) < tolerance
      end

      current_restep = AtRestRestep.read(cards, holding, nil)
      receipt = turn["reciprocalSuccession"]
      %{material_pinning: "held"} = file_pointer = TwoZeroLocalities.pointer(binding.file)
      nil = HeldPurchase.resolve(cards, "B", "foreign-token")
      nil = HeldPurchase.resolve(cards, "foreign", binding.token)
      actual = for chart <- ~w(B A), do: HeldPurchase.current(cards, chart, current_restep, true)
      [actual_b, actual_a] = actual
      "acquired" = actual_b.state
      "acquired" = actual_a.state
      nil = actual_b.pivot
      true = actual_b.seventh == b.seventh

      ephemeral_regards =
        for delta <- [24, -24, 0] do
          pose = ResponsiveApproach.command(native_pose, "roundabout", %{"delta" => delta})
          inspected = put_in(cards, ["native", "A"], pose)
          held = HeldPurchase.current(inspected, "B", current_restep, true)
          true = held.seventh == actual_b.seventh
          true = held.cap == actual_b.cap
          true = held.continuity == actual_b.continuity
          %{yaw: pose.yaw, held_turn: held.turn, retained_pointer: held.pointer}
        end

      pivoted_pose = ResponsiveApproach.command(native_pose, "roundabout", %{"delta" => 24})
      restored_pose = ResponsiveApproach.command(pivoted_pose, "roundabout", %{"delta" => -24})
      true = abs(restored_pose.yaw - native_pose.yaw) < tolerance
      restored_cards = put_in(cards, ["native", "A"], restored_pose)
      restored_held = HeldPurchase.current(restored_cards, "B", current_restep, true)
      true = restored_held.seventh == actual_b.seventh
      true = restored_held.continuity == actual_b.continuity
      native_phase = AtRestNativeIII.read(cards, AtRestNativeIII.initial()).phase

      [seat_b, seat_a] =
        for chart <- ~w(B A) do
          seated = OperativeAtRest.seated_groundward(cards, native_phase, chart)
          nil = seated.seat.downward_engagement
          nil = seated.mixing.mounted_clearance
          seated
        end

      for {p_b, p_a} <- Enum.zip(seat_b.seat.pan, seat_a.seat.pan) do
        true = fit.(b_inverse.(p_b.regarded), p_a.regarded)
      end

      %{} = held_pointer = HeldPurchase.pointer(pivoted_pose, "B")
      wrong_length = put_in(pivoted_pose, [:pointer, :extent], held_pointer.extent + 0.1)
      nil = HeldPurchase.pointer(wrong_length, "B")

      scene = AtRestScene.read()

      packet =
        BoundedStageOne.context(
          candidate,
          scene.geometry_revision,
          "tail-b-cr221",
          %{turn: 1},
          cards
        )

      root = %{folder: nil, file: nil, acquired_file: nil, registration: own}

      [cube_b, cube_a] =
        for chart <- ~w(B A) do
          conjoint =
            AtRestConjoint.read(
              cards,
              scene_sources,
              chart,
              root,
              HelicalNext.reference(),
              packet
            )

          report = conjoint.tupleship.cubical
          8 = length(report.cubical.vertices)
          6 = length(report.cubical.faces)
          12 = report.cubical.edge_count
          16 = report.crossing.intervals
          17 = length(report.crossing.positions)
          nil = report.cubical.actual_fit
          nil = report.segmentationing.bound_course
          false = report.motor_advanced

          for cmp <- report.comparisons do
            true = cmp.forward.through and cmp.reverse.through
            false = cmp.offset_trial.through or cmp.swapped_order.through
          end

          [face | _] = report.cubical.faces
          [p0, _, p2, _] = face.corners
          face_diagonal = norm(sub(p2, p0))
          true = abs(face_diagonal / report.cubical.edge - :math.sqrt(2)) < tolerance

          %{
            chart: chart,
            origin: report.center,
            seated: report.seated_datum,
            solid: report.cubical,
            face_diagonal: face_diagonal,
            opposite: report.comparisons,
            crossing_intervals: report.crossing.intervals,
            crossing_positions: report.crossing.positions,
            course_binding: report.segmentationing.bound_course
          }
        end

      for {p_b, p_a} <- Enum.zip(cube_b.solid.vertices, cube_a.solid.vertices) do
        true = fit.(b_inverse.(p_b), p_a)
      end

      macaroni = AtRestRecursive.atlas(scene_sources, cards).macaroni
      nil = macaroni.mounting

      mf =
        for chart <- ~w(B A) do
          rec = macaroni.charts[chart]
          true = rec.bellows_return == Enum.reverse(rec.bellows)
          true = rec.candidate_return == Enum.reverse(rec.candidate)

          %{
            chart: chart,
            frames: Enum.map(rec.frames, &Map.take(&1, [:center, :corners, :basis])),
            bellows: rec.bellows,
            reversed: rec.bellows_return
          }
        end

      [m_b, m_a] = mf

      for {p_b, p_a} <- Enum.zip(m_b.reversed, m_a.reversed) do
        true = fit.(b_inverse.(p_b), p_a)
      end

      nil = Grounding.netting_receipt(owner, holding, guard, "unfiled-election")
      nil = Grounding.netting_receipt(peer, holding, guard, "unfiled-election")
      field_ref = AtRestObservationaryNetting.reference(crossing, "field-side")

      fields =
        for chart <- ~w(B A) do
          read =
            AtRestObservationaryNetting.preview(
              cards,
              current_restep,
              field_ref,
              chart,
              "center",
              0
            )

          false = read.crossing.cut.finite
          true = read.crossing.cut.parameter < 0
          %{chart: chart, cut: read.crossing.cut}
        end

      {:ok, ^before} = Grounding.read(owner)
      {:ok, ^peer_before} = Grounding.read(peer)

      Repo.rollback(
        {:probe,
         %{
           candidate: candidate,
           held_pointer_b_first:
             Enum.map(actual, &Map.take(&1, [:chart, :turn, :phase, :pointer, :pivot])),
           authored_selection: %{
             folder: binding.folder,
             file_pointer: file_pointer,
             near_pointer_source: ResponsiveApproach.source()["pointer"],
             saved_rooming:
               Map.take(
                 receipt["savedRooming"] || %{},
                 ~w(frame receiver address predecessor authoredRevision)
               ),
             origin:
               Map.take(
                 receipt["authoredOrigin"] || %{},
                 ~w(kind folderPath descriptor predecessor)
               ),
             ordered_marks:
               Enum.map(receipt["authoredMarks"]["marks"], &Map.take(&1, ~w(identity address))),
             head:
               Map.take(
                 receipt["headTail"]["head"],
                 ~w(source originating projected draftRevision)
               ),
             tail: Map.take(receipt["headTail"]["tail"], ~w(source from point signed))
           },
           fixed_regard_roundtrip: ephemeral_regards,
           reverse_regard: %{
             from_yaw: pivoted_pose.yaw,
             restored_yaw: restored_pose.yaw,
             retained: restored_held.turn,
             pointer: restored_held.pointer
           },
           native_seated_b_first: [seat_b, seat_a],
           wrong_pointer_extent_refused: true,
           native_cubical_b_first: [cube_b, cube_a],
           caterpillar_source_comparison: %{
             bend: macaroni.bend,
             source: macaroni.curve_source,
             separate_course_gap: macaroni.separate_course_gap,
             mounting: nil,
             frames_b_first: mf
           },
           unfiled_acquired_netting: nil,
           genuine_field_side_miss: fields,
           authenticated_profiles: 2,
           holding: holding,
           signed_resolution_comparator: angles,
           commissioned_half_sources: source_halves,
           commissioned_b_first:
             Enum.map(source_halves, fn half ->
               %{half | points: Enum.map(half.points, &CardRelationings.point(&1, "B"))}
             end),
           filed_road_frame_comparison: %{
             source: road_measures.re_step.source,
             a: road_measures.re_step.points,
             b: Enum.map(road_measures.re_step.points, &CardRelationings.point(&1, "B")),
             extent: road_measures.re_step.extent,
             opening_native: road_measures.opening,
             from_frame_native: filed_road["fromFrame"],
             receiving_frame_native: filed_road["receivingFrame"]
           },
           ordered_floor_and_ceiling_comparators: successor.offices,
           archived_wrist_visual_comparison: archive,
           own_root_and_distinct_peer: true,
           owner_local_comparisons: phases,
           duplicate_map_error: duplicate_map_error,
           exact_file_and_term_match: true,
           synthetic_occurrence: occurrence,
           b_first_charts: Enum.map(acquired, &Map.delete(&1, :exact)),
           signed_b_up: b_up,
           acquired_right_minus_left: relative,
           regard_controls: regards,
           approximate_upper_trials_only: trials,
           unchanged_authorized_rows: true,
           prepared_refusal: prepared_refusal,
           successor_opening: successor.opening,
           terminal_transport: nil,
           seventh_inverse: replayed["inverse"],
           adverse: %{
             foreign_owner: true,
             wrong_chart: true,
             swapped_seventh: true,
             invalid_phase: true
           }
         }}
      )
    end,
    timeout: 60_000
  )

IO.puts(Jason.encode!(result, pretty: true))
