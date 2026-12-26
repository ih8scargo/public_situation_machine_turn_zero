defmodule BillXXVCR284Witness do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestAxleRegarding,
    AtRestFoldSupport,
    AtRestNeedlePurchases,
    AtRestNativeIII,
    AtRestStagePlate,
    CardMotor,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    Computatorium,
    FurnishingSurface,
    ProjectioningManifold,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding
  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile
  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon
  alias PublicSituationMachineTurnZeroWeb.AtRestLive

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @endpoint PublicSituationMachineTurnZeroWeb.Endpoint
  @epsilon 1.0e-9

  def check_first_touch(conn) do
    owner = Ecto.UUID.generate()
    name = "xxv-first-touch-" <> String.slice(owner, 0, 8)
    assert {:ok, _} = Grounding.open_personal(owner, :ft)

    assert {:ok, token} =
             CoStewardingProfile.claim(owner, name, "synthetic-private-passphrase",
               preserve_standing: true
             )

    session = %{
      "appliance_presentation" => "thirtieth-at-rest",
      "appliance_build" => "cr284-review-fixture",
      "tenth_machine_owner" => token,
      "steward_profile_name" => name
    }

    assert {:ok, view, _} = live_isolated(conn, AtRestLive, session: session)
    before = Grounding.diorama_standing(token).cards
    assert AtRestNativeIII.read(before, AtRestNativeIII.initial()).phase == "rest"
    render_hook(view, "at-rest-context", %{})
    assert_reply(view, %{context: context})

    packet =
      context
      |> Map.take([:scope, :geometry_revision, :receiver_revision])
      |> Map.put(:action, "touch")

    render_hook(view, "at-rest-native-iii", packet)

    assert_reply(view, %{
      context:
        %{native_iii: %{phase: "seated", preparation: %{half_offices: halves}, token: nil}} =
          current
    })

    assert length(halves) == 2 and Enum.uniq_by(halves, & &1.office) == halves
    after_read = Grounding.diorama_standing(token).cards
    assert TheatreStanding.current_turn(before) == TheatreStanding.current_turn(after_read)
    assert TheatreStanding.current_turn(after_read) == nil
    touch = hd(after_read["events"])
    assert touch["operation"] == "inaugural_seat"
    assert touch["consequential"] == false
    refute Map.has_key?(touch["reading"], "screen")
    refute Map.has_key?(touch["reading"], "contact")

    retry =
      current
      |> Map.take([:scope, :geometry_revision, :receiver_revision])
      |> Map.put(:action, "touch")

    render_hook(view, "at-rest-native-iii", retry)
    assert_reply(view, %{refusal: reason})
    assert reason =~ "requires AT REST"
    assert Grounding.diorama_standing(token).cards == after_read
  end

  def check_source(cards, five, stage) do
    proposal = FurnishingSurface.ordinary_proposal(cards)

    assert %{
             "plane" => %{"center" => point, "basis" => basis},
             "region" => region,
             "revision" => revision
           } = frame = proposal["authoringFrame"]

    assert revision == proposal["draftDigest"]
    assert region["turn"] == 0
    assert length(basis) == 3

    assert_close(
      point,
      CardThreshold.resolve(CardThreshold.chart(point, point, basis), point, basis)
    )

    ledger = FurnishingSurface.read(cards)["authoredMarks"]
    assert [one, two | _] = ledger["marks"]
    assert one["mark"] == two["mark"] and one["identity"] != two["identity"]
    assert one["address"] == 1 and two["address"] == 2
    assert ledger["revision"] == revision

    assert five.purchase_section.engaging_menting.material_point == nil
    station = stage.station_registration
    assert station.actual_material.knowledge == :unknown

    assert station.actual_datum.first_missing ==
             "original_author_material_datum_through_this_placementing"

    assert station.ribbon_registration.passage.original_datum == nil

    assert station.ribbon_registration.passage.scope.road !=
             station.ribbon_registration.passage.scope.offering_road

    refute Map.has_key?(stage.path, :authoring_frame)
    assert stage.turn == 0

    assert {:error, _} =
             FurnishingSurface.ordinary_regarding(cards, %{
               "occasion" => "stale",
               "action" => "interpolate",
               "index" => 2
             })

    assert FurnishingSurface.ordinary_proposal(cards)["authoringFrame"] == frame
  end

  def check_here(view, request, stage) do
    params =
      Map.merge(request, %{action: "reference", phase: "preview", target: "monitor-reliable"})

    render_hook(view, "at-rest-center-clip", params)

    assert_reply(view, %{
      reference_phase: :preview,
      reference_stamp: preview,
      reference_read: monitor
    })

    here = [stage.center.point]
    assert monitor.out_reading.before == here and monitor.out_reading.return == here

    hold = Map.merge(params, %{phase: "hold", reference_stamp: preview})
    render_hook(view, "at-rest-center-clip", hold)
    assert_reply(view, %{reference_phase: :held, reference_stamp: held})

    render_hook(
      view,
      "at-rest-center-clip",
      Map.merge(hold, %{target: "finished-table", reference_stamp: held})
    )

    assert_reply(view, %{out_reading: %{after: nil, return: ^here}})

    render_hook(
      view,
      "at-rest-center-clip",
      Map.merge(params, %{phase: "regard", reference_stamp: held})
    )

    assert_reply(view, %{reference_phase: :regarded, reference_read: ^monitor})
    assert monitor.out_reading.effect == :none
    render_hook(view, "at-rest-center-clip", Map.put(params, :target, "finished-table"))
    assert_reply(view, %{reference_phase: :preview, reference_read: trial})
    assert trial.toward != monitor.toward
    assert trial.from == monitor.from
    assert trial.out_reading.return == here and trial.out_reading.effect == :none

    render_hook(
      view,
      "at-rest-center-clip",
      Map.merge(params, %{phase: "return", target: "four"})
    )

    assert_reply(view, %{
      reference_phase: :returned,
      reference_read: %{out_reading: %{return: ^here}}
    })
  end

  test "both HALF references retain signed direction; finite Monitor centerward and cut differ" do
    [here, across] =
      Enum.filter(
        Computatorium.registration().inscriptions,
        &(&1.id in ["half-here", "half-across"])
      )

    [start, joint] = here.points
    assert [^joint, end_point] = across.points
    assert_in_delta norm(sub(joint, start)), 0.5, @epsilon
    assert_in_delta norm(sub(end_point, joint)), 0.5, @epsilon
    assert_in_delta norm(sub(end_point, start)), :math.sqrt(0.5), @epsilon
    refute here.id == across.id

    read = AtRestStagePlate.first_touch_monitor()
    w = ProjectioningManifold.reliable()["here"]["center"]
    # The reliable optical W is read from the Monitor datum used in the PRINT.
    w_center = [hd(read.faces["A"].origin), Enum.at(read.faces["A"].origin, 1), -1]
    assert_close(sub(w_center, read.eye), [0, 0.77, 2])
    assert_close(read.centerward, sub(w_center, read.eye))
    refute w_center == read.faces["A"].origin

    for chart <- ~w(B A) do
      face = read.faces[chart]
      [u, v, n] = face.basis
      [width, height] = read.dimensions

      corners =
        for {x, y} <- [{-0.5, -0.5}, {0.5, -0.5}, {0.5, 0.5}, {-0.5, 0.5}],
            do: add(face.origin, add(scale(u, x * width), scale(v, y * height)))

      direction = sub(face.origin, face.eye)

      assert %{parameter: t, inside: true, point: p} =
               ProjectioningManifold.finite_incidence(corners, face.eye, direction)

      assert_in_delta t, 1, @epsilon
      assert_close(p, face.origin)
      shifted_eye = add(face.eye, scale(u, width))

      assert %{inside: false} =
               ProjectioningManifold.finite_incidence(corners, shifted_eye, direction)

      assert %{parameter: backward} =
               ProjectioningManifold.finite_incidence(corners, face.eye, scale(direction, -1))

      assert backward < 0
      assert_in_delta dot(sub(p, face.origin), n), 0, @epsilon
      assert_close(CardRelationings.native_point(face.origin, chart), read.faces["A"].origin)
    end

    IO.inspect(
      %{
        stock_center: read.center,
        centerward: read.centerward,
        model_here: w,
        halves: [here.points, across.points]
      },
      label: "CR-284 separate retained HALF and Monitor scope"
    )
  end

  test "proper B +90 around G retains SIX, carries C, and exactly returns the source" do
    source = File.read!("priv/grounding/twentieth/lawful-relationings.json") |> Jason.decode!()
    crossing = Enum.find(source["squares"], &(&1["id"] == "constitutional:HERE"))["center"]
    assert crossing == [3, 1.75, -2.0875]

    for chart <- ~w(B A) do
      signed = &CardRelationings.point(&1, chart)
      axle = AtRestAxleRegarding.yt_to_xt(chart)
      [g | _] = axle.occupied.axis
      up = ClaspedSections.vector([0, 1, 0], chart)
      assert g == signed.([3, 0, -3])
      six = Enum.reverse(axle.course)
      assert six == Enum.map([[3, 2.4, -3], [3, 8.4, -3]], signed)
      c = signed.(crossing)

      rotate = fn p, angle ->
        add(g, RoomRibbon.rotate(sub(p, g), up, angle * :math.pi() / 180))
      end

      assert_close(rotate.(c, 90), signed.([3.9125, 1.75, -3]))
      assert_close(rotate.(rotate.(c, 90), -90), c)

      for p <- [g | six],
          degrees <- [-90, -45, 0, 30, 45, 90],
          do: assert_close(rotate.(p, degrees), p)

      assert_in_delta norm(sub(c, rotate.(c, 180))), 1.825, @epsilon
      assert_in_delta dot(sub(hd(six), c), up), 0.65, @epsilon

      if chart == "B" do
        assert up == [0, 0, -1]
        assert_close(rotate.(c, 90), [6.9125, 2.02, -1.35])
        wrong = add(g, RoomRibbon.rotate(sub(c, g), [0, 0, 1], :math.pi() / 2))
        assert norm(sub(wrong, rotate.(c, 90))) > 1
      end
    end

    assert %{gap: gap, load_transfer: nil} = AtRestFoldSupport.handover([0, 0.45], [0.55, 1])
    assert_in_delta gap, 0.10, @epsilon
    assert %{gap: 0, load_transfer: nil} = AtRestFoldSupport.handover([0, 0.45], [0.40, 1])
  end

  test "signed .01 faces keep a finite first hit while the grazing second face refuses" do
    for chart <- ~w(B A) do
      sign = &CardRelationings.point(&1, chart)
      profile = AtRestNeedlePurchases.profile(CardMotor.initial(), chart)
      assert profile.actual_purchases == nil
      assert_in_delta profile.separation, 0.02, @epsilon
      [first, second] = profile.finite_pair.contacts
      assert [second.face, first.face] == profile.finite_pair.return_order
      assert_in_delta first.forward.parameter + first.reverse.parameter, 1, @epsilon
      assert_in_delta second.forward.parameter + second.reverse.parameter, 1, @epsilon

      faces =
        for {id, z} <- [{:first, -0.01}, {:second, 0.01}],
            do: %{
              id: id,
              corners:
                Enum.map([[-0.5, -0.5, z], [0.5, -0.5, z], [0.5, 0.5, z], [-0.5, 0.5, z]], sign)
            }

      slope = :math.sqrt(3)
      a = sign.([0.48 - slope * 0.01, 0, -0.02])
      b = sign.([0.48 + slope * 0.03, 0, 0.02])

      [near, far] =
        Enum.map(faces, &ProjectioningManifold.finite_incidence(&1.corners, a, sub(b, a)))

      assert near.inside and not far.inside

      assert_in_delta hd(CardRelationings.native_point(far.point, chart)),
                      0.514641016151,
                      @epsilon

      assert_in_delta norm(sub(far.point, near.point)), 0.04, @epsilon
      assert AtRestNeedlePurchases.finite_pair(faces, a, b) == nil
      assert AtRestNeedlePurchases.finite_pair(faces, b, a) == nil
    end
  end

  defp assert_close(left, right), do: assert(norm(sub(left, right)) < @epsilon)
end
