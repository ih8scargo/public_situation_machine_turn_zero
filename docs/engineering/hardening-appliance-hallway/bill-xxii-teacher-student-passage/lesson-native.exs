alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  CardRelationings,
  Computatorium,
  EmbodiedRegarding,
  FurnishingSurface,
  HeadTailRegistration,
  InauguralComingAboard,
  NativeNeedleLoading,
  NinthPerch,
  ProjectioningManifold,
  ResponsiveApproach,
  SameMaterialSource,
  SeatEqualization,
  TheatreStanding,
  TransverseRegarding,
  TraversalingPurchase
}

alias PublicSituationMachineTurnZero.Grounding
alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

"psm_thirtieth_restep_" <> _ = System.fetch_env!("PSM_DEV_DATABASE")
false = AtRestRestep.synthetic?()
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
alias CR058HarborFixture, as: Fixture

holding = "personal"
password = "synthetic-private-passphrase"
lesson = "Order C A B. A precedes B; C follows B."
progress = "I placed A before B."
cards = fn token -> Grounding.diorama_standing(token).cards end
fixture_path = System.fetch_env!("BILL_LESSON_FIXTURE")

case System.argv() do
  ["setup"] ->
    roles =
      Map.new(~w(teacher student control), fn role ->
        profile = Fixture.profile()
        native = cards.(profile.token)
        binding = InauguralComingAboard.successor_candidate(native)

        {:ok, prospect} =
          InauguralComingAboard.successor_prospect(
            native,
            Map.merge(binding, %{"address" => [0, 0], "placement" => "from-within"})
          )

        {:ok, _} =
          Fixture.event(profile.token, "inaugural_successor", %{
            "lock" => prospect,
            "face" => "A",
            "expected_sequence" => native["sequence"],
            "expected_holding" => holding
          })

        {role, profile.name}
      end)

    File.write!(fixture_path, Jason.encode!(roles))

  ["read", output] ->
    fixture = fixture_path |> File.read!() |> Jason.decode!()
    private = "BILL_LESSON_PRIVATE" |> System.fetch_env!() |> File.read!() |> Jason.decode!()
    teacher_text = lesson <> " WITHHELD TEACHER KEY: " <> Map.fetch!(private, "teacher")
    student_text = progress <> " PRIVATE STUDENT NOTES: " <> Map.fetch!(private, "student")

    tokens =
      Map.new(fixture, fn {role, name} ->
        {:ok, token} = CoStewardingProfile.authenticate(name, password)
        {role, token}
      end)

    a = tokens["teacher"]
    b = tokens["student"]
    c = tokens["control"]

    expected = fn token ->
      {:ok, state} = Grounding.read(token)
      [state["scope"], state["revision"], state["cardMotor"]["sequence"]]
    end

    exchange = fn token, action, attrs ->
      Grounding.harbor_exchange(
        token,
        holding,
        expected.(token),
        action,
        Map.put(attrs, "purpose", "harbor-regard")
      )
    end

    request = %{"kind" => "saved", "chart" => "A"}

    select = fn actor, excerpt, count ->
      {:ok, %{harbor: own}} = exchange.(actor, "own", request)

      attrs =
        Map.merge(request, %{
          "binding" => own.source,
          "occasion" => own.occasion,
          "bearing" => "provision",
          "start" => 1,
          "count" => count
        })

      {:error, _} = exchange.(actor, "inquire", %{attrs | "count" => own.extent + 1})

      {:ok, %{proposed: %{particular: ^excerpt}, guard: guard}} =
        exchange.(actor, "inquire", attrs)

      {:ok, %{harbor: selected}} = exchange.(actor, "fashion", Map.put(attrs, "guard", guard))
      ^excerpt = selected.selected.particular
      {selected, attrs}
    end

    offer = fn actor, recipient, h ->
      attrs =
        Map.merge(request, %{
          "binding" => h.source,
          "occasion" => h.occasion,
          "pupil" => fixture[recipient]
        })

      {:error, _} = exchange.(actor, "prepare", Map.put(attrs, "includeSection", true))

      {:ok, %{preview: preview, guard: guard, includesSection: false}} =
        exchange.(actor, "prepare", attrs)

      {:ok, %{invitation: invitation}} =
        exchange.(actor, "hail", Map.put(attrs, "guard", guard))

      {preview, invitation}
    end

    read_owner = fn token, text, own_chart, excerpt ->
      native = cards.(token)
      nil = TheatreStanding.current_turn(native)
      nil = SameMaterialSource.read(native)
      plan = FurnishingSurface.ordinary_proposal(native)

      %{
        "text" => ^text,
        "authoredMarks" => %{"marks" => marks},
        "draftSource" => %{"path" => path, "descriptor" => file}
      } = FurnishingSurface.read(native)

      road = FurnishingSurface.road_registration(plan)

      signed =
        Map.new(~w(A B), &{&1, Grounding.here_engaging(token, holding, expected.(token), &1)})

      owner = signed[own_chart]
      nil = owner.material_receipt
      nil = owner.holding_zeroes.tail.actual_pinning
      0 = owner.new_occupancy
      nil = Grounding.here_engaging(token, "work", expected.(token), own_chart)

      selected_marks =
        marks
        |> Enum.take(String.length(excerpt))
        |> Enum.map(&Map.take(&1, ~w(identity mark address cumulativeCount)))

      ^excerpt = Enum.map_join(selected_marks, & &1["mark"])
      string = HeadTailRegistration.read(plan, road, nil)
      issuing = Grounding.zeroth_issuing(token, holding, native, expected.(token))
      %{} = issuing
      0 = map_size(issuing)
      first_mark = hd(selected_marks)

      loading =
        NativeNeedleLoading.read(
          native,
          holding,
          %{
            chart: own_chart,
            receiver: expected.(token),
            file: file,
            path: path,
            standing: owner.turn,
            issuing: issuing[own_chart],
            occurrence: first_mark["identity"]
          },
          []
        )

      %{standing: "refused", registered_extent: nil, material_transfer: nil} = loading
      pose = ResponsiveApproach.restore(get_in(native, ["native", "A"]))

      reframe = fn {key, plane} ->
        point = &CardRelationings.point(&1, own_chart)
        origin = point.([0, 0, 0])

        {key,
         %{
           center: point.(plane["center"]),
           basis:
             Enum.map(plane["basis"], &Enum.zip_with(point.(&1), origin, fn x, y -> x - y end)),
           corners: Enum.map(plane["corners"], point),
           extent: plane["extent"]
         }}
      end

      baseline = ProjectioningManifold.reliable()

      local_planes =
        [
          real_here: baseline["here"],
          seam_projection: baseline["monitor"],
          prospective_there: plan["plane"]
        ]
        |> Map.new(reframe)

      bodily = EmbodiedRegarding.read(pose.human_pivot, pose.seated_plane, nil, own_chart)
      seat = SeatEqualization.read(native)
      ninth = NinthPerch.read()
      seat_position = TraversalingPurchase.medium()["seat"]
      point = &CardRelationings.point(&1, own_chart)
      surface = FurnishingSurface.geometry(-1)

      gauges =
        for station <- [-2, 0, 2] do
          current =
            ResponsiveApproach.command(pose, "bar-regarding", %{"station" => "#{station}"})

          view = TransverseRegarding.read(Computatorium.reference(), current, plan, own_chart)

          Map.take(
            view,
            ~w(position grip foldDegrees fromNinth projectedWedging projectedSquares)
          )
        end

      [down, centered, up] = gauges
      true = down["foldDegrees"] != up["foldDegrees"]
      restored = ResponsiveApproach.command(pose, "bar-regarding", %{"station" => "0"})
      previous = ResponsiveApproach.command(restored, "bar-regarding", %{"station" => "-2"})
      ^restored = ResponsiveApproach.command(previous, "bar-regarding", %{"station" => "0"})
      true = centered["position"] == 0

      perimeter = Enum.map(ResponsiveApproach.perimeter(pose), point)

      cob_samples =
        for {x, y} <- [{0, 0}, {600, 0}, {300, 300}, {600, 600}, {0, 600}] do
          %{pointer: %{cob: cob, tip: tip, extent: extent}} =
            ResponsiveApproach.command(pose, "point", %{"x" => x, "y" => y})

          %{input: [x, y], cob: point.(cob), tip: point.(tip), extent: extent}
        end

      ^pose = ResponsiveApproach.command(pose, "point", %{"x" => 601, "y" => 300})

      optical =
        for {name, corners} <- [
              upper: surface.pivot_upper,
              lower: surface.pivot_lower,
              screen: ninth.readable.corners,
              prospective: plan["plane"]["corners"]
            ],
            into: %{} do
          signed_corners = Enum.map(corners, point)
          target = point.(List.last(road["path"]))
          eye = bodily["eye"]["origin"]
          light = bodily["light"]["origin"]
          difference = fn from -> Enum.zip_with(target, from, fn x, y -> x - y end) end

          {name,
           %{
             corners: signed_corners,
             regard_origin: eye,
             light_origin: light,
             target: target,
             regard: ProjectioningManifold.incidence(signed_corners, eye, difference.(eye)),
             projection:
               ProjectioningManifold.incidence(signed_corners, light, difference.(light))
           }}
        end

      %{
        file: owner.file,
        folder_path: path,
        scope: holding,
        authored_revision: plan["draftDigest"],
        selected_marks: selected_marks,
        carrier: Map.take(string, ~w(head tail carrier receiving)),
        needle_loading: loading,
        exact_candidate_mark: first_mark,
        zeroth_issuing_registered: false,
        four_squares: %{
          source_planes: local_planes,
          owner_saved_receiver: owner.receiver,
          seat: point.(seat_position),
          groundward: point.(ninth.groundward.origin),
          seat_prepared: seat["taken"] and seat["puffed"],
          wall_frame: %{
            shared_seam: Enum.map(surface.seam, point),
            upper: Enum.map(surface.pivot_upper, point),
            lower: Enum.map(surface.pivot_lower, point)
          },
          body_optics: Map.take(bodily, ~w(eye light)),
          pointer_perimeter: perimeter,
          pointer_samples: cob_samples,
          out_of_range_pointer_preserved: true,
          prospective_tail_pin: owner.holding_zeroes.tail,
          regarding: optical,
          curving_bar: gauges,
          exact_centered_return: true,
          inherited_cob_placements_registered: nil,
          appointed_height_references: %{machine_piece_cube: [2, 2, 2], full_height: 3}
        },
        surveyed_shaft: TraversalingPurchase.medium()["needle"],
        chart: own_chart,
        frame: owner.frame,
        locally_prepared_road: Map.take(road, ~w(path developed fromFrame receivingAddress)),
        signed:
          Map.new(signed, fn {chart, packet} ->
            {chart,
             Map.take(packet, [
               :here,
               :two,
               :receiver,
               :seventh,
               :fifth,
               :ninth,
               :bearing,
               :holding_zeroes
             ])}
          end),
        turn: owner.turn,
        material_receipt: owner.material_receipt,
        new_occupancy: owner.new_occupancy
      }
    end

    teacher = read_owner.(a, teacher_text, "A", lesson)
    student = read_owner.(b, student_text, "B", progress)
    true = teacher.frame != student.frame and teacher.file["id"] != student.file["id"]

    {chosen, selection} = select.(a, lesson, String.length(lesson))
    {meta, invitation} = offer.(a, "student", chosen)
    invitation_request = %{"invitation" => invitation}
    {:error, _} = exchange.(a, "metadata", invitation_request)
    {:error, _} = exchange.(c, "metadata", invitation_request)

    {:ok, preview} = exchange.(b, "metadata", invitation_request)
    shareable = fn reading -> Map.drop(reading, [:guard, :ticket]) end

    %{
      metadata: ^meta,
      visitor: visitor,
      review: nil,
      receipt: nil,
      includesSection: false,
      hailingReceived: false,
      order: ["light", "eye"]
    } = preview

    %{chart: "B", toward: student_two} = visitor
    true = student_two == student.signed["B"].two.point
    true = visitor.eye != visitor.light
    true = meta.file == Map.take(teacher.file, ~w(id revision))
    true = meta.extent == [1, String.length(lesson)]
    true = meta.turn == 0 and is_nil(meta.phase)

    false =
      String.contains?(Jason.encode!(shareable.(preview)), [
        "WITHHELD TEACHER KEY",
        "PRIVATE STUDENT NOTES"
      ])

    respond = fn actor, reference, data, answer ->
      exchange.(actor, "respond", %{
        "invitation" => reference,
        "guard" => data.guard,
        "answer" => answer
      })
    end

    {:error, _} = respond.(b, invitation, preview, "receive-hailing")
    {:error, _} = respond.(b, invitation, %{preview | guard: nil}, "returned")
    {:ok, %{response: "returned"}} = respond.(b, invitation, preview, "returned")
    {:error, _} = respond.(b, invitation, preview, "returned")
    {:error, _} = exchange.(b, "metadata", invitation_request)

    {^meta, resumed} = offer.(a, "student", chosen)
    {:ok, unseen_again} = exchange.(b, "metadata", %{"invitation" => resumed})
    {:ok, %{response: "declined"}} = respond.(b, resumed, unseen_again, "declined")
    {:error, _} = exchange.(b, "metadata", %{"invitation" => resumed})

    {^meta, revoked} = offer.(a, "student", chosen)
    {:ok, %{withdrawn: true}} = exchange.(a, "withdraw", %{"invitation" => revoked})
    {:error, _} = exchange.(b, "metadata", %{"invitation" => revoked})

    {^meta, stale} = offer.(a, "student", chosen)
    same_selection = %{selection | "occasion" => chosen.occasion}
    {:ok, %{guard: guard}} = exchange.(a, "inquire", same_selection)

    {:ok, %{harbor: renewed}} =
      exchange.(a, "fashion", Map.put(same_selection, "guard", guard))

    true = renewed.occasion != chosen.occasion
    {:error, _} = exchange.(b, "metadata", %{"invitation" => stale})

    {:ok, %{harbor: no_b_private}} = exchange.(a, "own", request)
    true = no_b_private.file == meta.file

    {:error, _} =
      exchange.(a, "inquire", %{
        "kind" => "saved",
        "chart" => "A",
        "binding" => student.frame,
        "occasion" => nil,
        "start" => 1,
        "count" => 4,
        "bearing" => "provision"
      })

    {b_selected, _} = select.(b, progress, String.length(progress))
    {b_meta, b_invitation} = offer.(b, "teacher", b_selected)
    b_request = %{"invitation" => b_invitation}
    {:ok, b_review} = exchange.(a, "metadata", b_request)
    ^b_meta = b_review.metadata
    ^progress = b_meta.particular

    false =
      String.contains?(Jason.encode!(shareable.(b_review)), [
        "WITHHELD TEACHER KEY",
        "PRIVATE STUDENT NOTES"
      ])

    {:error, _} = exchange.(c, "metadata", b_request)

    ^teacher = read_owner.(a, teacher_text, "A", lesson)
    ^student = read_owner.(b, student_text, "B", progress)

    record = %{
      executable: System.fetch_env!("PSM_APP_BUILD"),
      teacher: teacher,
      student: student,
      lesson_offer: shareable.(preview),
      independently_elected_progress_offer: shareable.(b_review),
      checks: %{
        included_section_refuses_at_saved_turn_zero: true,
        receipt_requires_a_registered_section: true,
        sender_and_uninvited_owner_refused: true,
        out_of_bounds_marks_refused: true,
        wrong_response_guard_refused: true,
        duplicate_response_refused: true,
        recipient_return_then_new_offer: true,
        recipient_decline: true,
        withdrawal_refused_replay: true,
        reselected_occasion_refused_old_grant: true,
        independent_progress_requires_b_election: true,
        private_contents_excluded: true,
        independent_sources_and_receivers_unchanged: true
      }
    }

    File.write!(output, Jason.encode!(record, pretty: true) <> "\n")
end
