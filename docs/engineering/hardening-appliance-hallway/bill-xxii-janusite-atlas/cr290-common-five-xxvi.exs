defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR290CommonFiveTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBilateralPurchasing,
    AtRestCenteredCourse,
    AtRestCenterThrough,
    AtRestFiveAttachment,
    AtRestGoldRing,
    AtRestNativeIII,
    AtRestScene,
    AtRestStationRegistration,
    AuthoredPlacement,
    Bearingings,
    CardMotor,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    Computatorium,
    EncompassingCards,
    FurnishingSurface,
    InauguralComingAboard,
    NinthPerch,
    RetainedFifth
  }

  alias PublicSituationMachineTurnZero.Workshop.{MaterialRibbon, RoomRibbon}

  @tolerance 1.0e-9
  @door "ROOMING/01"

  setup_all do
    {:ok, cards, _, _} =
      InauguralComingAboard.seat(CardMotor.initial(), %{"holding" => "fixture"})

    {:ok, cards, _, _} = InauguralComingAboard.within(cards, 1)
    {:ok, cards, _, _} = InauguralComingAboard.elect_rooming(cards, %{"door" => @door})

    act = fn local, action, data ->
      AtRestNativeIII.operate(
        "fixture-owner",
        cards,
        local,
        Map.put(data, "action", action),
        @door
      )
    end

    read = &AtRestNativeIII.read(cards, &1, "fixture-owner", @door)
    address = %{"door" => @door, "chart" => "B", "address" => [0.125, -0.10]}
    {:ok, preview} = act.(AtRestNativeIII.initial(), "bar-preview", address)
    ticket = %{"ticket" => read.(preview).bar.ticket}
    {:ok, locked} = act.(preview, "bar-lock", ticket)
    {:ok, crossed} = act.(locked, "bar-cross", ticket)
    {:ok, back} = act.(crossed, "bar-return", ticket)

    {:ok, trial} =
      act.(back, "bar-preview", %{address | "chart" => "A", "address" => [0.25, -0.125]})

    %{
      cards: cards,
      act: act,
      read: read,
      locked: crossed,
      trial: trial,
      held: read.(crossed),
      comparison: read.(trial)
    }
  end

  test "seated NINTH admits the original optical paths and retains its finite control refusal",
       %{cards: cards, comparison: comparison} do
    perch = NinthPerch.read()
    %{eye: eye, aimed_light: light, reciprocal_eye: back, five_control: control} = perch.optics

    close(perch.groundward.seat, [3, 1, -3])
    close(eye.from, [3, 1.63, -3])
    close(light.from, [3, 3.63, -1])
    close(perch.eighth_reference, [4.5, 6.5, 1.5])
    close(perch.protected.table.center, [6, 3, -2])
    assert eye.through and light.through and back.through
    assert [false, false, true] == Enum.map(control.hits, & &1.inside)
    refute control.through

    for {forward, inverse} <- Enum.zip(Enum.take(eye.hits, 2), Enum.reverse(back.hits)) do
      close(forward.point, inverse.point)
      assert_in_delta forward.parameter + inverse.parameter, 1, @tolerance
    end

    p = comparison.bar_cross.point
    native = FurnishingSurface.fifth_projection("A")

    assert_in_delta MaterialRibbon.norm(MaterialRibbon.sub(control.from, p)),
                    3.767416948,
                    @tolerance

    assert_in_delta MaterialRibbon.norm(MaterialRibbon.sub(native.point, control.from)),
                    1.452356634,
                    @tolerance

    for chart <- ~w(A B) do
      five = FurnishingSurface.fifth_projection(chart)
      assert CardMotor.originating_bar(cards, chart, nil).five == five

      for ray <- [eye, light, back, control] do
        [from, toward] = Enum.map([ray.from, ray.toward], &CardRelationings.point(&1, chart))
        close(CardRelationings.native_point(from, chart), ray.from)
        close(CardRelationings.native_point(toward, chart), ray.toward)
      end
    end
  end

  test "both side frames and all ten prepared pairs recover the same FOUR but refuse a fabricated wrap",
       %{comparison: %{bar_cross: cross}} do
    local = cross.locality
    a_center = local.five.reference
    a_corners = local.face.corners
    scope = %{registration: "prepared-door-comparison", turn: 0}

    for chart <- ~w(A B) do
      sign = &CardRelationings.point(&1, chart)
      four = %{center: sign.(a_center), corners: Enum.map(a_corners, sign)}
      targets = AtRestCenterThrough.five_targets(four)

      assert Enum.map(targets, & &1.id) ==
               ~w(center lower-left lower-right upper-right upper-left)

      relation = AtRestBilateralPurchasing.centered(four.center, targets, scope, chart)
      assert [within, across] = relation.sides
      assert within.id == :within_voice and across.id == :across_cage
      assert relation.mounting == nil and relation.actual_tunneling == nil
      assert_in_delta relation.side_separation, 1.666191934, @tolerance

      for side <- [within, across] do
        assert length(side.arms) == 5
        refute Map.has_key?(side, :phase)
        refute Map.has_key?(side, :successor)

        for {arm, target} <- Enum.zip(side.arms, targets) do
          assert arm.target == target.id
          assert arm.return == target.point and arm.out_reading.return == [target.point]
          assert arm.out_reading.scope.side == side.id and arm.out_reading.effect == :none
          assert arm.forward.actual == nil and arm.reciprocal.actual == nil
          assert_in_delta arm.forward.parameter + arm.reciprocal.parameter, 1, @tolerance
          close(arm.forward.point, arm.reciprocal.point)
          face_local = CardThreshold.chart(arm.forward.point, side.face.center, side.face.basis)

          close(
            CardThreshold.resolve(face_local, side.face.center, side.face.basis),
            arm.reciprocal.point
          )
        end
      end

      assert Enum.all?(
               within.arms,
               &(&1.forward.status == :outside_face and &1.reciprocal.status == :behind_origin)
             )

      assert Enum.all?(
               across.arms,
               &(&1.forward.status == :at_origin and &1.reciprocal.status == :at_target)
             )

      assert within.original_through_alongs.regarding.forward.status == :outside_face
      assert across.original_through_alongs.regarding.forward.status == :behind_origin
      assert across.original_through_alongs.projectioning.forward.status == :behind_origin

      for side <- [within, across] do
        course = %{
          scope: Map.put(scope, :side, side.id),
          chart: chart,
          ordered_four: four.corners
        }

        first = hd(targets)
        last = List.last(targets)
        pivot = AtRestCenteredCourse.pivot(course, first, last, side.face.basis)
        returned = AtRestCenteredCourse.pivot(course, last, first, side.face.basis)
        assert pivot.exact_four == returned.exact_four and returned.current == first

        close(
          pivot.out_reading.offsets |> hd() |> Map.fetch!(:vector),
          returned.out_reading.offsets |> hd() |> Map.fetch!(:reciprocal)
        )
      end

      last = List.last(across.arms).return

      assert_in_delta MaterialRibbon.norm(MaterialRibbon.sub(last, within.from)),
                      1.492946541,
                      @tolerance

      assert_in_delta MaterialRibbon.norm(MaterialRibbon.sub(within.from, last)),
                      1.492946541,
                      @tolerance

      assert local.material_receipt == nil and local.five.mounted_contact == nil
    end
  end

  test "finite forward and reverse cuts retain boundary, range and domain in both charts" do
    face = [[0, 0, 0], [2, 0, 0], [2, 2, 0], [0, 2, 0]]

    cases = [
      {[1, 1, -1], [1, 1, 1], :finite_prepared_cut, :finite_prepared_cut, true},
      {[0, 1, -1], [0, 1, 1], :outside_face, :outside_face, false},
      {[1, 1, -2], [1, 1, -1], :outside_segment, :behind_origin, true},
      {[3, 1, -1], [3, 1, 1], :outside_face, :outside_face, false},
      {[1, 1, -1], [1, 1, 0], :at_target, :at_origin, true}
    ]

    for chart <- ~w(A B) do
      sign = &CardRelationings.point(&1, chart)
      corners = Enum.map(face, sign)

      for {from, toward, forward, backward, inside} <- cases do
        assert %{status: ^forward, inside: ^inside, actual: nil} =
                 a = AtRestBilateralPurchasing.bounded_cut(corners, sign.(from), sign.(toward))

        assert %{status: ^backward, inside: ^inside, actual: nil} =
                 b = AtRestBilateralPurchasing.bounded_cut(corners, sign.(toward), sign.(from))

        close(a.point, b.point)
        assert_in_delta a.parameter + b.parameter, 1, @tolerance
      end

      for depth <- [0, -1] do
        assert %{status: :parallel_or_coplanar, actual: nil} =
                 AtRestBilateralPurchasing.bounded_cut(
                   corners,
                   sign.([0, 0, depth]),
                   sign.([1, 1, depth])
                 )
      end
    end
  end

  test "structural rotation and the Line bisector have explicit domains and a spatial contrary",
       %{locked: locked, comparison: %{bar_cross: cross}} do
    appointment = locked.lock.bar_appointment

    for chart <- ~w(A B) do
      five = FurnishingSurface.fifth_projection(chart)
      axis = five.axis
      outward = five.outward
      rotated = MaterialRibbon.unit(five.offset)

      transverse =
        &MaterialRibbon.sub(&1, MaterialRibbon.scale(axis, MaterialRibbon.dot(&1, axis)))

      a = transverse.(outward)
      b = transverse.(rotated)
      assert_in_delta Bearingings.signed_angle(a, b, axis), 45, @tolerance
      assert_in_delta Bearingings.signed_angle(b, a, axis), -45, @tolerance
      close(RoomRibbon.rotate(rotated, axis, -five.angle), outward)

      assert_in_delta :math.acos(MaterialRibbon.dot(outward, rotated)) * 180 / :math.pi(),
                      31.399714810,
                      @tolerance

      vector = fn degrees ->
        angle = degrees * :math.pi() / 180
        ClaspedSections.vector([0, :math.cos(angle), :math.sin(angle)], chart)
      end

      assert_in_delta Bearingings.signed_angle(vector.(179), vector.(-179), axis), 2, @tolerance
      assert_in_delta Bearingings.signed_angle(vector.(-179), vector.(179), axis), -2, @tolerance

      opposite = %{datum: %{ordinates: [0.075, -0.075 * 7 / 23, 0]}}
      contrary = AtRestGoldRing.locality(appointment, chart, opposite).line_comparison
      assert_in_delta contrary.bisector, 22.5, @tolerance
      assert_in_delta contrary.held - contrary.preview, -0.034347826, @tolerance

      for ordinates <- [appointment.native_ordinates, [0, 0, 0], [-0.075, -0.025, 0]] do
        assert AtRestGoldRing.locality(appointment, chart, %{datum: %{ordinates: ordinates}}).line_comparison ==
                 nil
      end
    end

    ordinary = cross.locality.line_comparison
    assert_in_delta ordinary.bisector, 23.253717879, @tolerance
    assert_in_delta ordinary.held - ordinary.preview, -0.030, @tolerance
  end

  test "the two illustrative limits remain tied to their own origins after sign change and return" do
    for chart <- ~w(A B) do
      sign = &CardRelationings.point(&1, chart)
      basis = Enum.map([[1, 0, 0], [0, 1, 0], [0, 0, 1]], &ClaspedSections.vector(&1, chart))
      here = sign.([0, 0, 0])
      first = %{start: here, axis: List.last(basis), maximum: 2, appointed: 1.26}
      p = MaterialRibbon.add(first.start, MaterialRibbon.scale(first.axis, first.appointed))
      second = %{start: p, axis: Enum.at(basis, 1), maximum: 0.80, appointed: 0.40}
      q = MaterialRibbon.add(second.start, MaterialRibbon.scale(second.axis, second.appointed))
      recovered = MaterialRibbon.sub(q, MaterialRibbon.scale(second.axis, second.appointed))
      close(recovered, p)

      close(
        MaterialRibbon.sub(recovered, MaterialRibbon.scale(first.axis, first.appointed)),
        here
      )

      assert_in_delta first.appointed / first.maximum, 0.63, @tolerance
      assert_in_delta first.maximum - first.appointed, 0.74, @tolerance
      assert_in_delta second.appointed / second.maximum, 0.50, @tolerance
      assert_in_delta second.maximum - second.appointed, 0.40, @tolerance

      edge = CardThreshold.resolve([0.15, -0.08, 0], here, basis)

      for {trial, component} <- [{-0.05, -0.030}, {-0.08, 0}, {-0.09, 0.010}] do
        start = CardThreshold.resolve([0.15, trial, 0], here, basis)
        delta = AtRestStationRegistration.offset(chart, start, edge)
        assert_in_delta MaterialRibbon.dot(delta.vector, Enum.at(basis, 1)), component, @tolerance
        close(MaterialRibbon.add(start, delta.vector), edge)
        close(MaterialRibbon.add(edge, delta.reciprocal), start)
      end
    end
  end

  test "TWO and FIVE retain their reference reads while the original Door lacks the authored binding",
       %{cards: cards, held: held, comparison: current, trial: trial, act: act, read: read} do
    things = Map.new(AtRestScene.read().things, &{&1.id, &1})
    crossing = current.bar_cross
    assert crossing.held == held.bar_cross.held
    assert crossing.datum == held.bar_cross.datum
    assert current.first_touch == held.first_touch
    assert crossing.locality.five.residual < @tolerance

    assert_in_delta MaterialRibbon.norm(MaterialRibbon.sub(current.bar.point, crossing.point)),
                    0.037831865,
                    @tolerance

    guard = %{
      revision: "exact-executable",
      owner_scope: "synthetic-owner",
      scope: "current-door",
      receiver_revision: [1, 2],
      generation: 4,
      draft_order: "current-order",
      draft_digest: "same-text",
      geometry_revision: 1,
      turn: 0
    }

    for chart <- ~w(A B), ordinal <- [2, 5] do
      card = CardMotor.face(ordinal, chart)

      request =
        Map.new(guard, fn {key, value} -> {to_string(key), value} end)
        |> Map.merge(%{
          "chart" => chart,
          "ordinal" => ordinal,
          "mode" => "thing",
          "source" => card["id"],
          "elected" => true
        })

      assert {:ok, observed} = EncompassingCards.read(request, guard, things)
      assert observed.native_return_to == card["returnTo"]
      assert observed.shared_seat.turn == 0 and observed.shared_seat.supported_join == nil

      assert Enum.map(observed.observations, & &1.label) ==
               if(ordinal == 2,
                 do: ["Originating Eye", "Civic X", "FOUR Projectioning Crossing"],
                 else: ["Structural FIVE → FOUR → THREE"]
               )

      refute Map.has_key?(observed, :bar_cross)

      assert {:error, :stale_receiver} =
               EncompassingCards.read(%{request | "generation" => 3}, guard, things)

      assert {:error, :foreign_owner} =
               EncompassingCards.read(%{request | "owner_scope" => "foreign"}, guard, things)

      assert RetainedFifth.read(cards, nil, chart) == nil
    end

    prospective = %{
      "apertureOffice" => "new",
      "opticalPurchase" => %{"pivot" => 1, "directedReceiving" => true},
      "plane" => %{"corners" => crossing.locality.face.corners}
    }

    assert %{"phase" => "prospective", "fifthPoint" => nil} =
             RetainedFifth.prospective(cards, prospective)

    assert %{first_missing: "selected_section_or_seat_binding", restep: :held} =
             AtRestFiveAttachment.course(nil, nil, nil)

    close(crossing.locality.ten.reference, hd(Computatorium.native_world()["fixed"]["zero_one"]))
    assert crossing.locality.ten.first_missing =~ "ordered TEN seam"
    assert crossing.locality.zero.first_missing =~ "separately filed ZERO"
    assert {:error, _} = act.(trial, "bar-find-cross", %{"ticket" => "stale-cross"})
    assert {:ok, ^trial} = act.(trial, "bar-find-cross", %{"ticket" => held.token})
    assert {:ok, released} = act.(trial, "unlock", %{"cross_token" => held.token})
    assert read.(released).bar_cross == nil
    assert {:error, _} = act.(released, "bar-find-cross", %{"ticket" => held.token})
  end

  test "XXV's prepared Door bound survives A-first Return with its own maximum and signed limit",
       %{comparison: %{bar_cross: cross}} do
    local = cross.locality
    center = local.five.reference
    p = cross.point
    offset = MaterialRibbon.sub(p, center)
    [u, v, normal] = local.face.basis
    along = MaterialRibbon.dot(offset, u)
    half_span = hd(local.face.sides) / 2
    scale = half_span / along
    boundary = MaterialRibbon.add(center, MaterialRibbon.scale(offset, scale))

    assert_in_delta MaterialRibbon.dot(MaterialRibbon.sub(boundary, center), v),
                    -0.080,
                    @tolerance

    max_extent = MaterialRibbon.norm(MaterialRibbon.sub(boundary, center))
    s = MaterialRibbon.norm(offset)
    assert_in_delta max_extent, 0.170, @tolerance
    assert_in_delta s, 0.0425, @tolerance
    assert_in_delta max_extent - s, 0.1275, @tolerance
    assert_in_delta s / max_extent, 0.25, @tolerance
    close(CardRelationings.point(boundary, "B"), [7.065950280, 3.085950280, -1.150])

    for chart <- ~w(A B) do
      sign = &CardRelationings.point(&1, chart)
      edge = sign.(boundary)
      signed_normal = ClaspedSections.vector(normal, chart)
      corners = Enum.map(local.face.corners, sign)

      assert %{status: :outside_face, actual: nil} =
               AtRestBilateralPurchasing.bounded_cut(
                 corners,
                 MaterialRibbon.sub(edge, signed_normal),
                 MaterialRibbon.add(edge, signed_normal)
               )

      close(
        MaterialRibbon.sub(
          edge,
          ClaspedSections.vector(MaterialRibbon.scale(offset, scale - 1), chart)
        ),
        sign.(p)
      )
    end

    assert local.material_receipt == nil
  end

  test "an unchanged coordinate refuses a substituted datum or equal glyph under the original binding" do
    original = %{
      "point" => [3, 2, -1],
      "datum" => "fixture-first-datum",
      "frame" => %{"plane" => %{"basis" => [[1, 0, 0], [0, 1, 0], [0, 0, 1]]}},
      "mark" => %{"identity" => "first-glyph", "address" => 1, "mark" => "A"}
    }

    binding = AuthoredPlacement.original_reference(original)

    for chart <- ~w(A B) do
      assert %{point: point, datum: %{reference: "fixture-first-datum"}} =
               AuthoredPlacement.reference(original, binding, chart)

      close(CardRelationings.native_point(point, chart), original["point"])
      substituted = %{original | "datum" => "fixture-other-datum"}

      repeated = %{
        original
        | "mark" => %{"identity" => "second-glyph", "address" => 2, "mark" => "A"}
      }

      assert AuthoredPlacement.reference(substituted, binding, chart) == nil
      assert AuthoredPlacement.reference(repeated, binding, chart) == nil
      assert AuthoredPlacement.reference(nil, binding, chart) == nil
    end
  end

  defp close(a, b), do: assert(MaterialRibbon.norm(MaterialRibbon.sub(a, b)) < @tolerance)
end
