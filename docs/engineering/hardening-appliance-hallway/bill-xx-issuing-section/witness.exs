defmodule BillIssuingSectionWitness do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestStorybooking,
    CardMotor,
    CardRelationings,
    CollarRegistration,
    Computatorium,
    HeadTailRegistration,
    GroundwardUpstanding,
    NeedleMixingRegarding,
    NinthPerch,
    ProjectioningManifold,
    FurnishingSurface,
    InauguralComingAboard,
    ResponsiveApproach,
    SameMaterialSource,
    SeamContacts,
    TheatreStanding,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, sub: 2]

  test "an issued receiving address changes the signed section and refuses a stale prospect" do
    draft = draft(ready(), "FIRST · issuing witness", 0)
    a = directed(draft, [0, 0])
    b = directed(draft, [0.05, 0])
    assert TheatreStanding.current_turn(a) == nil
    assert TheatreStanding.current_turn(b) == nil

    assert {:error, _} =
             CardMotor.command(b, :ft, "surface_open", %{
               "holding" => "bill-issuing-witness",
               "token" => token(a)
             })

    for {cards, address} <- [{open(a), [0, 0]}, {open(b), [0.05, 0]}] do
      source = SameMaterialSource.read(cards)
      assert source.binding.address == address
      assert source.turn["address"] == address
      event = hd(cards["events"])
      assert event["operation"] == "surface_open"
      assert {event["occasion"], source.binding.turn} == {8, 1}
      assert event["reading"]["address"] == address

      for chart <- ~w(A B) do
        lineage = AtRestStorybooking.cob(cards, chart).first_xt_lineage
        assert lineage.receiver_occasion == event["occasion"]
        assert lineage.receiver_inverse < 1.0e-9
        assert lineage.fold == nil
      end
    end

    refute AtRestStorybooking.cob(open(a), "A").reference ==
             AtRestStorybooking.cob(open(b), "A").reference
  end

  test "a native Point changes the live Tip while the issued folded section stays empty" do
    staged = draft(ready(), "FIRST · same File and TERM", 0)
    left = point(staged, 175, 180)
    right = point(staged, 400, 390)
    refute pointer(left).tip == pointer(right).tip
    assert token(left) == token(right)
    assert token(staged) == token(left)

    left = open(left)
    right = open(right)
    bare = open(staged)
    assert AtRestStorybooking.cob(bare, "A").following.tip == nil
    pose = ResponsiveApproach.restore(get_in(left, ["native", "A"]))
    %{cob: origin, tip: [x, y, z] = tip, extent: extent} = pose.pointer
    assert ResponsiveApproach.cob_base(pose, true) == tip
    assert ResponsiveApproach.cob_base(pose, false) == origin
    refute tip == origin

    for chart <- ~w(A B) do
      assert AtRestStorybooking.cob(left, chart).following.tip ==
               CardRelationings.point(tip, chart)
    end

    substituted =
      put_in(left, ["native", "A"], %{pose | pointer: %{pose.pointer | cob: [x, y, z - extent]}})

    absent = put_in(left, ["native", "A"], %{pose | pointer: nil})
    assert AtRestStorybooking.cob(substituted, "A").following.tip == tip
    assert AtRestStorybooking.cob(absent, "A").following.tip == nil
    assert TheatreStanding.current_turn(substituted) == TheatreStanding.current_turn(left)
    assert TheatreStanding.current_turn(absent) == TheatreStanding.current_turn(left)

    for chart <- ~w(A B) do
      [a, b, c] = Enum.map([left, right, bare], &AtRestStorybooking.cob(&1, chart))
      assert a.reference == b.reference and b.reference == c.reference
      assert a.seventh == b.seventh and b.seventh == c.seventh
      # The native Point adds a Motor observation. Compare the same lineage
      # fields apart from that genuine difference in event numbering.
      assert Map.delete(a.first_xt_lineage, :receiver_occasion) ==
               Map.delete(c.first_xt_lineage, :receiver_occasion)

      assert AtRestStorybooking.cob(substituted, chart).first_xt_lineage == a.first_xt_lineage
      assert AtRestStorybooking.cob(absent, chart).first_xt_lineage == a.first_xt_lineage
      assert a.first_xt_lineage.fold == nil
      assert b.first_xt_lineage.fold == nil
      assert c.first_xt_lineage.fold == nil
      assert a.mounting == nil and b.mounting == nil and c.mounting == nil
    end
  end

  test "retention preserves the opening while a fresh bearing issues a different section" do
    first = ready() |> draft("FIRST · signed witness", 0) |> open()
    next = draft(first, "SECOND · new TERM", 1)
    retained = open(next)
    fresh = open(next, -1.25)
    first_binding = SameMaterialSource.read(first).binding
    retained_binding = SameMaterialSource.read(retained).binding
    assert first_binding.term != retained_binding.term
    assert first_binding.turn + 1 == retained_binding.turn

    for chart <- ~w(A B) do
      [a, b, c] = Enum.map([first, retained, fresh], &AtRestStorybooking.cob(&1, chart))
      assert {a.opening, b.opening, c.opening} == {1, 1, 2}
      assert a.seventh == b.seventh
      assert a.yt_toward_yt == b.yt_toward_yt
      refute b.reference == c.reference
      assert a.first_xt_lineage.fold == nil
      assert b.first_xt_lineage.fold == nil
      assert c.first_xt_lineage.fold == nil
    end
  end

  test "the registered SEAM has one spatial contact in both charts" do
    bar = NeedleMixingRegarding.read(CardMotor.initial(), "A").bar.seated
    a = SeamContacts.read(bar, "A")
    b = SeamContacts.read(bar, "B")
    assert a["quarterSegmentCount"] == 33
    assert a["bellowsSegmentCount"] == 8
    assert a["distinctContacts"] == 1
    assert b["distinctContacts"] == 1
    [site] = a["contacts"] |> Enum.map(& &1.point) |> Enum.uniq()

    for {observed, expected} <- Enum.zip(site, [3.0, 1.1, -1.0]) do
      assert_in_delta observed, expected, 1.0e-10
    end

    for contact <- b["contacts"],
        {observed, expected} <- Enum.zip(contact.point, CardRelationings.point(site, "B")) do
      assert_in_delta observed, expected, 1.0e-10
    end

    assert_in_delta a["closestSubsequentQuarterSegment"].residual, 0.087942731381, 1.0e-9
    assert GroundwardUpstanding.calibration().stations == [0, 1, 4, 5]
  end

  test "Needle FROM and successive Fashioning preserve the computational Tail without a Table pivot" do
    first = ready() |> draft("Alpha synthetic Needle String", 0) |> open()
    previous = SameMaterialSource.read(first)
    assert first["piece"]["head"] == "A"
    assert first["reservation"]["head"] == "A"

    assert {:error, _} =
             CardMotor.command(first, :ft, "appoint_needle_from", %{
               "holding" => "bill-issuing-witness",
               "preceding" => 0
             })

    held = event(first, "appoint_needle_from", %{"preceding" => 1})
    needle = held["needle_from"]
    assert needle["nativeShaft"] == TraversalingPurchase.medium()["needle"]
    assert needle["material"]["id"] == previous.binding.material
    assert TheatreStanding.current_turn(held) == previous.turn

    assert norm(
             sub(needle["reference"], CardRelationings.native_point(needle["reciprocal"], "B"))
           ) < 1.0e-9

    staged = draft(held, "Beta synthetic Needle String", 1)
    plan = FurnishingSurface.ordinary_proposal(staged)

    prospective =
      HeadTailRegistration.read(plan, FurnishingSurface.road_registration(plan), previous.turn)

    assert staged["piece"]["head"] == "A"
    assert prospective["acquisition"] == "prospective"
    assert prospective["result"] == nil

    optical = FurnishingSurface.ordinary_proposal(directed(staged, [0, 0]))
    assert get_in(optical, ["receivingFitment", "needle", "retainedFrom"]) == needle

    retained = open(staged)
    next = SameMaterialSource.read(retained)
    receipt = next.turn["reciprocalSuccession"]
    assert retained["piece"]["head"] == "B"
    assert retained["reservation"]["head"] == "B"
    assert retained["needle_from"] == needle
    assert next.binding.predecessor == previous.binding.turn

    assert receipt["pinning"] ==
             previous.turn["reciprocalSuccession"]["headTail"]["tail"]["point"]

    assert receipt["headTail"]["tail"]["point"] == List.last(receipt["road"]["path"])
    assert receipt["headTail"]["head"] == prospective["head"]

    assert receipt["headTail"]["head"]["authoredPredecessor"] ==
             %{"character" => "A", "revision" => previous.binding.term}

    assert receipt["headTail"]["acquisition"] == "qualified computational"
    assert receipt["stringingCustody"]["chaining"]["physicalSecuring"] == nil
    assert AtRestStorybooking.cob(retained, "A").following.degrees == 0
    assert AtRestStorybooking.cob(retained, "A").opening == 1

    tilted = observe(retained, "tip-table", %{"delta" => 30})
    assert tilted["needle_from"] == needle
    assert TheatreStanding.current_turn(tilted) == next.turn
    assert AtRestStorybooking.cob(tilted, "A").following.degrees == 30
    assert FurnishingSurface.geometry(0).camera == FurnishingSurface.geometry(0.5).camera
    assert FurnishingSurface.geometry(0).camera == [6, 6, -2]

    assert AtRestStorybooking.following(retained, "A").fifth ==
             FurnishingSurface.geometry(0).fifth
  end

  test "TAMPING is transverse and the signed Collar half-turn is a reversible comparison" do
    cards = ready() |> draft("Cloth diagnostic only", 0) |> open()
    turns = cards["traversaling_purchase"]["turns"]
    turn = TheatreStanding.current_turn(cards)

    for yaw <- [-27, 0, 9] do
      tamp = ResponsiveApproach.tamping(%{ResponsiveApproach.initial() | yaw: yaw})
      assert tamp.degrees == 90
      assert_in_delta dot(tamp.reading, tamp.transverse), 0.0, 1.0e-12
      assert_in_delta norm(tamp.transverse), 1.0, 1.0e-12
    end

    for chart <- ~w(A B) do
      cloth = CollarRegistration.acquired(turns, turn, chart)["cupToCollar"]
      axis = cloth["approach"]
      assert length(cloth["transported"]) == 4

      for point <- cloth["transported"] do
        origin = cloth["collar"]
        offset = sub(point, origin)
        half_turn = fn angle -> add(origin, RoomRibbon.rotate(offset, axis, angle)) end
        ahead = half_turn.(:math.pi())
        opposed = half_turn.(-:math.pi())
        assert norm(sub(ahead, opposed)) < 1.0e-9
        back = add(origin, RoomRibbon.rotate(sub(ahead, origin), axis, -:math.pi()))
        assert norm(sub(back, point)) < 1.0e-9
        assert_in_delta dot(sub(ahead, origin), axis), dot(offset, axis), 1.0e-9
      end
    end

    plane = turn["plane"]
    from = NinthPerch.origin()
    direction = sub(plane["center"], from)

    assert %{inside: true, uv: [0.5, 0.5], parameter: parameter} =
             ProjectioningManifold.incidence(plane["corners"], from, direction)

    assert_in_delta parameter, 1.0, 1.0e-9

    assert_in_delta dot(direction, List.last(plane["basis"])) / norm(direction),
                    0.8211455391385319,
                    1.0e-9

    assert Computatorium.measures().footing_here + Computatorium.measures().footing_there == 3
    assert AtRestStorybooking.cob(cards, "A").first_xt_lineage.fold == nil
  end

  defp ready do
    door = InauguralComingAboard.prepared()
    [_, pocket] = InauguralComingAboard.pockets(door)

    {:ok, lock} =
      InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

    CardMotor.initial()
    |> event("inaugural_seat")
    |> event("inaugural_within", %{"direction" => 1})
    |> event("inaugural_rooming", %{"door" => door})
    |> event("inaugural_confirm", %{"lock" => lock})
    |> event("ordinary_aboard")
  end

  defp draft(cards, text, turn) do
    cards
    |> event("ordinary_text", %{
      "text" => text,
      "turn" => Integer.to_string(turn),
      "draft_source" => %{
        "path" => ["synthetic"],
        "descriptor" => %{"id" => "bill-issuing-file", "revision" => "synthetic-r1"}
      }
    })
    |> event("ordinary_square", %{"index" => 3})
  end

  defp directed(cards, address) do
    event(cards, "ordinary_regarding", %{
      "action" => "point",
      "along" => 0,
      "address" => address,
      "pivot" => 0,
      "occasion" => FurnishingSurface.ordinary_occasion(cards)
    })
  end

  defp point(cards, x, y) do
    observe(cards, "point", %{"x" => x, "y" => y})
  end

  defp observe(cards, operation, parameters) do
    prior = get_in(cards, ["native", "A"])
    next = ResponsiveApproach.command(prior, operation, parameters)

    event(cards, "observe", %{
      "thing" => "Responsive Gallery · " <> operation,
      "reading" => %{"from" => prior, "toward" => next}
    })
  end

  defp pointer(cards), do: ResponsiveApproach.restore(get_in(cards, ["native", "A"])).pointer

  defp token(cards, bearing \\ nil),
    do: FurnishingSurface.token(cards, FurnishingSurface.ordinary_proposal(cards, bearing))

  defp open(cards, bearing \\ nil),
    do: event(cards, "surface_open", %{"token" => token(cards, bearing), "bearing" => bearing})

  defp event(cards, operation, data \\ %{}) do
    {:ok, next} =
      CardMotor.command(cards, :ft, operation, Map.put(data, "holding", "bill-issuing-witness"))

    next
  end
end
