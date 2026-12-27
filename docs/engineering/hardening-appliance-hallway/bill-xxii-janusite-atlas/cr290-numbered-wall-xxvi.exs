defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR290NumberedWallTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBendingableOne,
    AtRestBilateralPurchasing,
    AtRestFiveAttachment,
    AtRestGoldRing,
    AtRestNativeIII,
    AtRestWobblingSquare,
    CageCensus,
    CardMotor,
    CardRelationings,
    CardThreshold,
    InauguralComingAboard,
    NinthPerch,
    ResponsiveApproach,
    RetainedFifth,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Workshop.{MaterialRibbon, RoomRibbon}

  @door "ROOMING/01"
  @tolerance 1.0e-9
  @held [0.0375, -0.020, 0]
  @trial [0.075, -0.025, 0]

  setup_all do
    {:ok, seated, _, _} =
      InauguralComingAboard.seat(CardMotor.initial(), %{"holding" => "wall-comparison-fixture"})

    {:ok, within, _, _} = InauguralComingAboard.within(seated, 1)
    {:ok, cards, _, _} = InauguralComingAboard.elect_rooming(within, %{"door" => @door})
    owner = "fixture-owner"

    act = &AtRestNativeIII.operate(owner, cards, &1, Map.put(&3, "action", &2), @door)
    read = &AtRestNativeIII.read(cards, &1, owner, @door)
    address = %{"door" => @door, "chart" => "B", "address" => [0.125, -0.10]}
    {:ok, preview} = act.(AtRestNativeIII.initial(), "bar-preview", address)
    ticket = %{"ticket" => read.(preview).bar.ticket}
    {:ok, locked} = act.(preview, "bar-lock", ticket)
    {:ok, crossed} = act.(locked, "bar-cross", ticket)
    {:ok, back} = act.(crossed, "bar-return", ticket)

    {:ok, trial} =
      act.(back, "bar-preview", %{address | "chart" => "A", "address" => [0.25, -0.125]})

    %{within: within, cards: cards, act: act, read: read, crossed: crossed, trial: trial}
  end

  test "all native Wall identities, shared edges, split faces and ordered normals survive the fold" do
    for chart <- ~w(A B) do
      flat = AtRestBendingableOne.fold(chart, 0)
      bent = AtRestBendingableOne.fold(chart, 30)
      assert bent.frame == "constitutional:HERE"
      assert bent.mounted_hinge == nil and bent.acquired_face == nil
      assert bent.inverse_residual < @tolerance and bent.unit_edge_error < @tolerance
      assert length(bent.vertices) == 25 and length(bent.edges) == 40 and length(bent.cells) == 16
      assert Enum.frequencies_by(bent.cells, & &1.side) == %{fixed: 6, moving: 6, split: 4}
      assert Enum.frequencies_by(bent.vertices, & &1.side) == %{fixed: 10, moving: 10, crease: 5}
      bench_creases = Enum.map(0..4, &"vertex/#{&1}/#{4 - &1}")
      assert bent.diagonals.b.vertices == bench_creases
      assert %{standing: :shared_crease, normal: nil} = bent.diagonals.b.control

      ownership = bent.cells |> Enum.flat_map(& &1.edges) |> Enum.frequencies()
      assert Enum.frequencies(Map.values(ownership)) == %{1 => 16, 2 => 24}
      assert Enum.all?(bent.edges, &Map.has_key?(ownership, &1.id))
      [_, _, normal] = bent.basis
      radians = :math.pi() / 6
      moving_normal = RoomRibbon.rotate(normal, bent.diagonals.b.axis, radians)
      [axis_origin | _] = bent.diagonals.b.directed

      for {b, a} <- Enum.zip(bent.vertices, flat.vertices) do
        assert b.id == a.id and b.exact_return == a.point

        reverted =
          if b.side == :moving do
            MaterialRibbon.add(
              axis_origin,
              RoomRibbon.rotate(
                MaterialRibbon.sub(b.point, axis_origin),
                bent.diagonals.b.axis,
                -radians
              )
            )
          else
            b.point
          end

        close(reverted, a.point)
      end

      for {b, a} <- Enum.zip(bent.cells, flat.cells) do
        assert b.id == a.id and b.edges == a.edges
        close(b.original_center, a.center)
        assert b.vertices == a.vertices and b.winding == :positive_u_then_v
        assert b.exact_return == a.ordered_boundary

        center =
          if b.side == :moving do
            MaterialRibbon.add(
              axis_origin,
              RoomRibbon.rotate(
                MaterialRibbon.sub(b.center, axis_origin),
                bent.diagonals.b.axis,
                -radians
              )
            )
          else
            b.center
          end

        close(center, a.center)

        for face <- b.faces do
          expected = if face.side == :fixed, do: normal, else: moving_normal
          assert face.finite
          close(face.normal, expected)
        end

        if b.side == :split do
          assert Enum.map(b.faces, &length(&1.ordered_vertices)) == [3, 3]

          assert Enum.all?(
                   b.faces,
                   &Enum.all?(b.shared_crease.vertices, fn v -> v in &1.ordered_vertices end)
                 )
        end
      end
    end
  end

  test "the numbered path returns through SIX's center while the direct path crosses a different address" do
    for chart <- ~w(A B) do
      for degrees <- [0, 30] do
        fold = AtRestBendingableOne.fold(chart, degrees)
        {five, six, two} = {numbered(fold, 5), numbered(fold, 6), numbered(fold, 2)}
        key = Enum.find(fold.vertices, &(&1.id == "vertex/1/3"))
        assert {five.id, six.id, two.id} == {"square/0/2", "square/1/2", "square/1/3"}
        assert five.side == :fixed and six.side == :split and two.side == :moving
        assert six.center == six.original_center and five.center == five.original_center
        refute key.point == six.center
        close(local(fold, five.center), [0.5, 2.5, 0])
        close(local(fold, six.center), [1.5, 2.5, 0])
        close(local(fold, key.point), [1, 3, 0])

        onward = MaterialRibbon.sub(six.center, five.center)
        return = MaterialRibbon.sub(two.center, six.center)
        assert_in_delta MaterialRibbon.norm(onward), 1, @tolerance
        assert_in_delta MaterialRibbon.norm(return), 1, @tolerance
        close(MaterialRibbon.sub(MaterialRibbon.sub(two.center, return), onward), five.center)

        [u, v, _depth] = local(fold, five.original_center)
        close(local(fold, two.original_center), [4 - v, 4 - u, 0])

        if degrees == 0 do
          close(MaterialRibbon.scale(MaterialRibbon.add(five.center, two.center), 0.5), key.point)

          assert_in_delta MaterialRibbon.norm(MaterialRibbon.sub(two.center, five.center)),
                          :math.sqrt(2),
                          @tolerance
        else
          close(local(fold, two.center), [1.43301270189222, 3.43301270189222, 0.353553390593274])

          assert_in_delta MaterialRibbon.norm(MaterialRibbon.sub(two.center, five.center)),
                          :math.sqrt(2) * :math.cos(:math.pi() / 12),
                          @tolerance
        end

        assert numbered(fold, 5, :from_right).id == "square/3/2"
        assert numbered(fold, 6, :from_right).id == "square/2/2"
        refute numbered(fold, 6, :from_right).side == :split
      end
    end
  end

  test "moving Q reduces the native gap and increases the flat canvas gap through the same return",
       %{crossed: crossed} do
    appointment = crossed.lock.bar_appointment
    t_values = [0, 0.5, 1, 0.5, 0]

    targets = %{
      0 => [23.253717879, -0.030000000, 0.037831865, 1.324398448],
      0.5 => [22.878439104, -0.032173913, 0.037703606, 1.336899141],
      1 => [22.5, -0.034347826, 0.037606339, 1.350092659]
    }

    for chart <- ~w(A B) do
      ref = AtRestWobblingSquare.fold_image(@held, chart, 0)

      assert_in_delta screen_norm(screen([2, 2, 0]), screen(ref.local.folded_point)),
                      1.232135241,
                      1.0e-6

      for t <- t_values do
        q = [0.075, -0.025 + t * (0.025 - 0.075 * 7 / 23), 0]

        line =
          AtRestGoldRing.locality(appointment, chart, %{datum: %{ordinates: q}}).line_comparison

        preview = AtRestWobblingSquare.fold_image(q, chart, 0)
        expected = Map.fetch!(targets, t)

        measured = [
          line.bisector,
          line.held - line.preview,
          MaterialRibbon.norm(MaterialRibbon.sub(preview.particular, ref.particular)),
          screen_norm(screen(ref.local.folded_point), screen(preview.local.folded_point))
        ]

        Enum.zip_with(measured, expected, fn a, b -> assert_in_delta a, b, 1.0e-6 end)
        close(preview.inverse, preview.particular)
      end

      for {sense, display} <- [{-1, 1.327112033}, {0, 1.324398448}, {1, 1.322092241}] do
        p = AtRestWobblingSquare.fold_image(@held, chart, sense)
        q = AtRestWobblingSquare.fold_image(@trial, chart, sense)
        close(p.inverse, ref.particular)
        close(q.inverse, AtRestWobblingSquare.fold_image(@trial, chart, 0).particular)

        assert_in_delta screen_norm(screen(p.local.folded_point), screen(q.local.folded_point)),
                        display,
                        @tolerance
      end
    end
  end

  test "shared Cage stock keeps the two depths and rejects boundary and continued optical passage",
       %{read: read, trial: trial} do
    native = read.(trial)
    cage = CageCensus.resolve("EIGHT/3/1/4")
    face = Enum.find(cage["faces"], &(&1["id"] == "EIGHT/3/1/4/face/Y/1"))
    [p, q] = [native.bar_cross.point, native.bar.point]

    for point <- [p, q] do
      assert Enum.all?(MaterialRibbon.sub(point, cage["center"]), &(abs(&1) < 0.5))
    end

    for {chart, origin, basis} <- [{"A", "origin", "basis"}, {"B", "originB", "basisB"}] do
      sign = &CardRelationings.point(&1, chart)
      normal = List.last(face[basis])

      for {point, depth} <- [{p, 0.390}, {q, 0.395}] do
        delta = MaterialRibbon.sub(sign.(point), face[origin])
        assert_in_delta MaterialRibbon.dot(delta, normal), -depth, @tolerance

        assert_in_delta MaterialRibbon.dot(delta, MaterialRibbon.scale(normal, -1)),
                        depth,
                        @tolerance
      end

      corners = Enum.map([[0, 0, 0], [2, 0, 0], [2, 2, 0], [0, 2, 0]], sign)

      for {x, y, status} <- [
            {0, 1, :outside_face},
            {0, 0, :outside_face},
            {-0.5e-9, 1, :outside_face},
            {0.5e-9, 1, :outside_face},
            {2.0e-9, 1, :finite_prepared_cut}
          ] do
        cut = AtRestBilateralPurchasing.bounded_cut(corners, sign.([x, y, -1]), sign.([x, y, 1]))
        assert cut.status == status and cut.actual == nil
        assert_in_delta cut.parameter, 0.5, @tolerance
        close(cut.point, sign.([x, y, 0]))
      end
    end

    net = native.bar.wobbling.netting
    assert net.eye_courses.forward.visible_glass == [:near, :far]
    assert net.eye_courses.forward.opaque_stop == :monitor_near
    assert net.eye_courses.reverse.visible_glass == []
    assert net.eye_courses.reverse.opaque_stop == :monitor_far
    assert net.light_courses.forward.hits == [] and net.light_courses.reverse.hits == []
    assert net.mounted == nil

    optics = NinthPerch.read().optics
    assert optics.eye.through and optics.aimed_light.through and optics.reciprocal_eye.through
    refute optics.five_control.through
  end

  test "changed Card read holds the original Door and verifies only a conditional SIX and the first receiving refusal",
       %{cards: cards, read: read, trial: trial, act: act, crossed: crossed} do
    native = read.(trial)
    held = read.(crossed)
    touch = native.first_touch

    for chart <- ~w(A B) do
      card = AtRestGoldRing.card_purchase(native, chart)
      assert card.state == :held and card.door == @door and card.original_chart == "B"
      assert card.datum == held.bar_cross.datum
      assert card.residual < @tolerance
      close(MaterialRibbon.sub(card.point, card.offset), card.reference)
      assert_in_delta card.trial.wrong_mate_residual, 0.037831865, @tolerance
      assert length(card.halves) == 2

      signed = %{native | bar: %{native.bar | chart: chart}}
      p = AtRestGoldRing.locality(crossed.lock.bar_appointment, chart, signed.bar)
      up = if chart == "A", do: [0, 1, 0], else: [0, 0, -1]
      close(p.conditional_six.from, card.point)

      close(
        MaterialRibbon.sub(p.conditional_six.toward, p.conditional_six.from),
        MaterialRibbon.scale(up, 6)
      )

      close(p.conditional_six.inverse, card.point)
      assert p.conditional_six.first_missing =~ "verified preceding terminal"
      assert p.material_receipt == nil and RetainedFifth.read(cards, nil, chart) == nil
      assert TheatreStanding.current_turn(cards) == nil

      receipt = "synthetic-five"

      section = %{
        engaging_menting: %{},
        zero_i: %{
          purchasing_surface: %{
            five_mounting: %{
              receipt: receipt,
              recipient: %{holding: touch["holding"]},
              seat: %{occasion: touch["occasion"]}
            }
          }
        }
      }

      elected = %{chart: chart, receipt: receipt, purchase_section: section}

      assert %{fifth_point: nil, first_missing: :authorized_material_point_and_datum} =
               AtRestFiveAttachment.door_read(elected, native)

      prepared =
        put_in(elected.purchase_section.engaging_menting, %{
          material_point: card.point,
          material_datum: "illustrative-datum",
          section: %{source: "illustrative-section"},
          authored_placement: %{scope: %{kind: :fixture}, authored_occurrence: :illustrative_mark}
        })

      assert %{fifth_point: nil, first_missing: :signed_door_receiving_transform} =
               AtRestFiveAttachment.door_read(prepared, native)

      stale =
        update_in(
          prepared.purchase_section.zero_i.purchasing_surface.five_mounting.seat.occasion,
          &(&1 + 1)
        )

      assert %{fifth_point: nil, first_missing: :same_seat_occasion} =
               AtRestFiveAttachment.door_read(stale, native)
    end

    other = AtRestNativeIII.read(cards, trial, "separate-fixture-owner", @door)
    assert other.bar_cross == nil
    assert {:error, _} = act.(trial, "bar-find-cross", %{"ticket" => native.bar.ticket})
    assert {:ok, ^trial} = act.(trial, "bar-find-cross", %{"ticket" => held.token})
  end

  test "each Gallery Door has two reversible PRETEND comparisons and only ONE reaches the native Pocketings",
       %{within: within} do
    for index <- 1..8 do
      door = "ROOMING/0#{index}"

      assert {:ok, room, _, %{"id" => ^door}} =
               InauguralComingAboard.elect_rooming(within, %{"door" => door})

      assert InauguralComingAboard.elected_rooming(room)["id"] == door
      preview = CardThreshold.gallery_rotation(door)
      assert length(preview.pockets) == 2 and preview.mounted == nil
      approach = ResponsiveApproach.restore(get_in(room, ["native", "A"]))

      for pocket <- preview.pockets do
        assert pocket.pretend.inside_opening and pocket.pretend.inverse_residual < @tolerance

        case door do
          @door ->
            assert {:ok, %{"door" => ^door, "pocket" => key}} =
                     InauguralComingAboard.prospect(door, pocket.antecedent, [0, 0], approach)

            assert key == pocket.antecedent

          _ ->
            assert InauguralComingAboard.pockets(door) == []

            assert {:error, _} =
                     InauguralComingAboard.prospect(door, pocket.antecedent, [0, 0], approach)
        end
      end

      assert {:ok, back, _, _} = InauguralComingAboard.close_rooming(room)
      assert InauguralComingAboard.elected_rooming(back) == nil
    end
  end

  defp numbered(fold, n, winding \\ :from_left) do
    across = rem(n - 1, 4)
    column = if winding == :from_left, do: across, else: 3 - across
    row = 3 - div(n - 1, 4)
    Enum.find(fold.cells, &(&1.column == column and &1.row == row))
  end

  defp local(fold, point), do: CardThreshold.chart(point, fold.origin, fold.basis)
  defp screen([u, v, d]), do: [304 + 37 * u + 14 * v, 174 - 27 * v - 140 * d]
  defp screen_norm([x, y], [u, v]), do: :math.sqrt((x - u) ** 2 + (y - v) ** 2)
  defp close(a, b), do: assert(MaterialRibbon.norm(MaterialRibbon.sub(a, b)) < @tolerance)
end

defmodule PublicSituationMachineTurnZeroWeb.BillXXVICR290WallGalleryTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  import Phoenix.LiveViewTest

  alias PublicSituationMachineTurnZero.{Grounding, Repo}
  alias PublicSituationMachineTurnZero.Architecture.CardMotor
  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile
  alias PublicSituationMachineTurnZeroWeb.AtRestLive

  @executable "7f76d47d9dbe244e653fce5116ae72c3b78cbddc"

  test "ordinary Gallery opens Door TWO independently and preserves each native receiver refusal",
       %{conn: conn} do
    app = :public_situation_machine_turn_zero
    routes = Application.fetch_env(app, :dev_routes)
    database = System.get_env("PSM_COMPOSITION_FIXTURE_DB")
    Application.put_env(app, :dev_routes, true)
    System.put_env("PSM_COMPOSITION_FIXTURE_DB", Repo.config()[:database])

    on_exit(fn ->
      case routes do
        {:ok, value} -> Application.put_env(app, :dev_routes, value)
        :error -> Application.delete_env(app, :dev_routes)
      end

      if database do
        System.put_env("PSM_COMPOSITION_FIXTURE_DB", database)
      else
        System.delete_env("PSM_COMPOSITION_FIXTURE_DB")
      end
    end)

    owner = Ecto.UUID.generate()
    name = "wall-" <> String.slice(owner, 0, 16)
    assert {:ok, _} = Grounding.open_personal(owner, :ft)

    for {operation, data} <- [{"inaugural_seat", %{}}, {"inaugural_within", %{"direction" => 1}}] do
      assert {:ok, _} = Grounding.card_event(owner, :ft, operation, data, CardMotor.initial())
    end

    assert {:ok, token} =
             CoStewardingProfile.claim(owner, name, "synthetic-wall-reader-passphrase",
               preserve_standing: true
             )

    session = %{
      "appliance_presentation" => "thirtieth-at-rest",
      "appliance_build" => @executable,
      "tenth_machine_owner" => token,
      "steward_profile_name" => name
    }

    assert {:ok, view, _} = live_isolated(conn, AtRestLive, session: session)

    for index <- 2..8 do
      door = "ROOMING/0#{index}"
      render_hook(view, "at-rest-regard", %{"address" => door})
      assert_reply view, %{context: %{selected: %{id: ^door}, standing: %{turn: 0}} = context}
      request = native_request(context)

      render_hook(
        view,
        "at-rest-native-iii",
        Map.merge(request, %{
          "action" => "regard-rooming",
          "source" => context.selected.source
        })
      )

      assert_reply view, %{rooming_regard: %{gallery: %{pockets: [_, _], mounted: nil}}}

      render_hook(view, "at-rest-native-iii", Map.put(request, "action", "door"))

      assert_reply view, %{
        refusal: refusal,
        context: %{selected: %{id: ^door}, native_iii: %{door: nil, bar_cross: nil}}
      }

      assert refusal =~ "no directed receiver"
    end

    assert {:ok, reopened, _} = live_isolated(conn, AtRestLive, session: session)
    render_hook(reopened, "at-rest-regard", %{"address" => "ROOMING/02"})

    assert_reply reopened, %{
      context:
        %{
          selected: %{id: "ROOMING/02"},
          native_iii: %{door: nil, bar_cross: nil},
          standing: %{turn: 0}
        } = second
    }

    render_hook(reopened, "at-rest-native-iii", Map.put(native_request(second), "action", "door"))
    assert_reply reopened, %{refusal: refusal}
    assert refusal =~ "no directed receiver"

    render_hook(reopened, "at-rest-regard", %{"address" => "ROOMING/01"})
    assert_reply reopened, %{context: %{selected: %{id: "ROOMING/01"}} = first}
    render_hook(reopened, "at-rest-native-iii", Map.put(native_request(first), "action", "door"))

    assert_reply reopened, %{
      context: %{native_iii: %{door: %{"id" => "ROOMING/01"}}, standing: %{turn: 0}} = elected
    }

    render_hook(
      reopened,
      "at-rest-native-iii",
      Map.merge(native_request(elected), %{
        "action" => "pocket",
        "address" => [0, 0]
      })
    )

    assert_reply reopened, %{
      context: %{native_iii: %{prospect: %{"door" => "ROOMING/01", "address" => [u, v]}}}
    }

    assert u == 0 and v == 0
  end

  defp native_request(context) do
    Map.new(Map.take(context, [:scope, :geometry_revision, :receiver_revision]), fn {key, value} ->
      {to_string(key), value}
    end)
  end
end
