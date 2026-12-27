defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR290PurchaseGalleryAtlasTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestCenterRegarding,
    AtRestFiveAttachment,
    AtRestNativeIII,
    AuthoredMarkAddresses,
    AuthoredPlacement,
    CardMotor,
    CardRelationings,
    CardThreshold,
    FurnishingSurface,
    HelicalNext,
    InauguralComingAboard,
    InscriptionResolution,
    ProjectioningLaw,
    ResponsiveApproach
  }

  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

  @tolerance 1.0e-9
  @door "ROOMING/01"
  @native_axes [[1, 0, 0], [0, 1, 0], [0, 0, 1]]

  test "explicit ZERO and off-center authoring preserve sealed occurrence and point across both chart orders" do
    text = "AA"
    revision = FurnishingSurface.digest(text)

    region = %{
      "holding" => "fixture-source",
      "turn" => 0,
      "pocket" => "source",
      "predecessor" => nil
    }

    plane = %{
      "center" => [3, 2, -1],
      "basis" => @native_axes,
      "corners" => [[2, 1, -1], [4, 1, -1], [4, 3, -1], [2, 3, -1]]
    }

    frame = %{
      "region" => region,
      "revision" => revision,
      "address" => [0, 0],
      "bearing" => 0,
      "optical" => nil,
      "plane" => Map.take(plane, ~w(center basis))
    }

    records = AuthoredMarkAddresses.revise(text, nil, region, nil)

    cards = %{
      "sequence" => 4,
      "furnishing_surface" => %{"text" => text, "authoredMarks" => records}
    }

    proposal = %{"authoringFrame" => frame, "plane" => plane}
    assert %{stamp: stamp, original: nil, marks: marks} = AuthoredPlacement.draft(cards, proposal)

    for {mark, local} <- Enum.zip(marks, [[0, 0, 0], [0.25, -0.5, 0]]) do
      election = %{"placement_stamp" => stamp, "mark" => mark["identity"], "local" => local}
      assert {:ok, original} = AuthoredPlacement.elect(cards, proposal, election)
      binding = AuthoredPlacement.original_reference(original)

      for order <- [~w(A B A), ~w(B A B)], chart <- order do
        assert %{point: point, datum: datum, occurrence: occurrence, inverse_residual: error} =
                 scoped = AuthoredPlacement.reference(original, binding, chart)

        assert error < @tolerance
        assert datum.reference == original["datum"] and occurrence["identity"] == mark["identity"]

        close(
          CardRelationings.native_point(point, chart),
          CardThreshold.resolve(local, plane["center"], @native_axes)
        )

        refute Map.has_key?(scoped, :frame)
        assert AuthoredPlacement.reference(original, "withdrawn-or-foreign", chart) == nil
        assert AuthoredPlacement.reference(Map.delete(original, "datum"), binding, chart) == nil
      end

      retained = put_in(cards, ["furnishing_surface", "originalPlacement"], original)
      stale = put_in(proposal, ["authoringFrame", "optical"], %{"pivot" => 10})
      assert %{original: nil} = AuthoredPlacement.draft(retained, stale)
      assert {:error, _} = AuthoredPlacement.elect(retained, stale, election)
    end
  end

  test "receiving FIVE distinguishes missing original, foreign Seat, absent signed transform and release" do
    {:ok, seated, _, _} =
      InauguralComingAboard.seat(CardMotor.initial(), %{"holding" => "fixture-receiver"})

    {:ok, within, _, _} = InauguralComingAboard.within(seated, 1)
    {:ok, room, _, _} = InauguralComingAboard.elect_rooming(within, %{"door" => @door})
    owner = "fixture-owner"
    act = &AtRestNativeIII.operate(owner, room, &1, Map.put(&3, "action", &2), @door)
    read = &AtRestNativeIII.read(room, &1, owner, @door)

    for chart <- ~w(A B) do
      params = %{"door" => @door, "chart" => chart, "address" => [0.125, -0.10]}
      assert {:ok, preview} = act.(AtRestNativeIII.initial(), "bar-preview", params)
      ticket = %{"ticket" => read.(preview).bar.ticket}
      assert {:ok, locked} = act.(preview, "bar-lock", ticket)
      assert {:ok, crossed} = act.(locked, "bar-cross", ticket)
      local = read.(crossed)
      touch = local.first_touch

      five = %{
        chart: chart,
        receipt: "scoped-fixture",
        purchase_section: %{
          engaging_menting: %{},
          zero_i: %{
            purchasing_surface: %{
              five_mounting: %{
                receipt: "scoped-fixture",
                recipient: %{holding: touch["holding"]},
                seat: %{occasion: touch["occasion"]}
              }
            }
          }
        }
      }

      assert %{first_missing: :authorized_material_point_and_datum, fifth_point: nil} =
               AtRestFiveAttachment.door_read(five, local)

      with_source =
        put_in(five.purchase_section.engaging_menting, %{
          material_point: local.bar_cross.point,
          material_datum: "independent-place",
          section: %{frame: "prepared-comparison"},
          authored_placement: %{
            scope: %{purpose: :fixture_comparison},
            authored_occurrence: :fixture_mark
          }
        })

      assert %{first_missing: :signed_door_receiving_transform, fifth_point: nil, held: held} =
               AtRestFiveAttachment.door_read(with_source, local)

      close(held.point, local.bar_cross.point)
      refute held.datum == with_source.purchase_section.engaging_menting.material_datum

      mismatch =
        put_in(
          with_source.purchase_section.zero_i.purchasing_surface.five_mounting.recipient.holding,
          "other-owner"
        )

      assert %{first_missing: :same_seat_occasion, fifth_point: nil} =
               AtRestFiveAttachment.door_read(mismatch, local)

      foreign_door = AtRestNativeIII.read(room, crossed, owner, "ROOMING/02")
      other_owner = AtRestNativeIII.read(room, crossed, "other-profile", @door)
      assert {:ok, release} = act.(crossed, "unlock", %{"cross_token" => local.token})

      assert %{
               held: %{door: "ROOMING/01"},
               fifth_point: nil,
               first_missing: :signed_door_receiving_transform
             } =
               AtRestFiveAttachment.door_read(with_source, foreign_door)

      assert {:error, _} =
               AtRestNativeIII.operate(
                 owner,
                 room,
                 crossed,
                 %{
                   "action" => "bar-find-cross",
                   "ticket" => local.token
                 },
                 "ROOMING/02"
               )

      for unavailable <- [other_owner, read.(release)] do
        assert %{held: nil, fifth_point: nil, first_missing: :held_door_cross} =
                 AtRestFiveAttachment.door_read(with_source, unavailable)
      end
    end
  end

  test "Door TWO first look, Door THREE optical miss and Door FOUR shell limit retain their own inverses" do
    expected = %{
      "ROOMING/02" => {1.405456737853, 0.653086181300},
      "ROOMING/03" => {1.525278539405, 0.708764851945}
    }

    for door <- ResponsiveApproach.source()["doors"] do
      id = door["id"]
      survey = CardThreshold.gallery_rotation(id)
      assert [first, second] = survey.pockets
      assert survey.mounted == nil
      close(survey.pivot, survey.rotated_seat)

      for [p, q] <- [[first, second], [second, first]] do
        assert p.inverse_residual < @tolerance and q.pretend.inverse_residual < @tolerance

        close(
          V.add(p.pretend.ordinates, V.sub(q.pretend.ordinates, p.pretend.ordinates)),
          q.pretend.ordinates
        )
      end

      if example = expected[id] do
        for chart <- ~w(A B) do
          refute first.optics[chart]["directedReceiving"]
          assert second.optics[chart]["directedReceiving"]
          assert first.optics[chart]["eye"]["aperture"]["inside"]
          assert first.optics[chart]["eye"]["receiving"]["signed"] < 0
          assert first.optics[chart]["projection"]["receiving"]["signed"] > 0
          assert second.optics[chart]["projection"]["receiving"]["signed"] < 0

          assert_in_delta first.optics[chart]["eye"]["aperture"]["parameter"],
                          elem(example, 0),
                          @tolerance

          assert_in_delta second.optics[chart]["eye"]["aperture"]["parameter"],
                          elem(example, 1),
                          @tolerance
        end
      end

      if id == "ROOMING/04" do
        assert first.shell_margin > 0 and second.pretend.inside_opening
        assert_in_delta second.shell_margin, -0.678525328223, @tolerance
      end

      if id != @door do
        assert InauguralComingAboard.pockets(id) == []

        for pocket <- [first, second] do
          assert {:error, _} =
                   InauguralComingAboard.prospect(
                     id,
                     pocket.antecedent,
                     [0, 0],
                     ResponsiveApproach.initial()
                   )
        end
      end
    end
  end

  test "Opening and Bunting preserve ordered source precision and separate the prepared and mounted returns" do
    letters = InscriptionResolution.letters()
    assert length(letters) == 25
    assert Enum.map(letters, & &1["letter"]) |> Enum.join() == "THEPUBLICSITUATIONMACHINE"
    e3 = Enum.at(letters, 2)
    p4 = Enum.at(letters, 3)
    c9 = Enum.at(letters, 8)

    close(List.last(e3["samples"])["point"], [0.8, 0, 0.214359353945])
    close(List.last(e3["samples"])["point"], hd(p4["samples"])["point"])
    close(List.last(e3["samples"])["tangent"], [0.866025403784, 0, 0.5])
    close(List.last(e3["samples"])["tangent"], hd(p4["samples"])["tangent"])
    close(List.last(c9["samples"])["point"], [1.6, 0, 1.6])
    close(List.last(c9["samples"])["tangent"], [0, 0, 1])

    for {range, extent} <- [
          {0..2, 0.837741426753},
          {3..8, 1.675482853506},
          {0..8, 2.513224280260}
        ] do
      developed =
        letters
        |> Enum.slice(range)
        |> Enum.sum_by(fn letter ->
          letter["samples"]
          |> Enum.chunk_every(2, 1, :discard)
          |> Enum.sum_by(fn [a, b] ->
            V.norm(V.sub(b["point"], a["point"]))
          end)
        end)

      assert_in_delta developed, extent, @tolerance
    end

    coil = HelicalNext.reference()

    for chart <- ~w(A B) do
      reading = AtRestCenterRegarding.caging_return(coil, chart)
      assert %{u13: %{purchase: 0.5, mounted: nil, prepared_next: %{dense_sample: 72}}} = reading
      assert reading.u13.centerline_residual < @tolerance
      assert reading.n18.trailing.purchase == 0.72
      close(reading.n18.trailing.point, reading.n18.m19.point)
    end

    law = ProjectioningLaw.read(%{opened_yt_toward_yt: nil})
    assert length(law.u13.tines) == 2 and law.u13.maximum_projectioning_height == nil
    assert {:error, [bar, sweep, turn, mount, height]} = ProjectioningLaw.require_integrated(law)
    assert bar =~ "26-to-25" and sweep =~ "sweep" and turn =~ "ASSENT"
    assert mount =~ "Gallery" and height =~ "maximum UP"
  end

  defp close(a, b), do: assert(V.norm(V.sub(a, b)) < @tolerance)
end
