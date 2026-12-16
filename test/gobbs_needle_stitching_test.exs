defmodule PublicSituationMachineTurnZero.GobbsNeedleStitchingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AcquiredTail,
    AtRestScene,
    AtRestStorybooking,
    CardMotor,
    CardRelationings,
    Computatorium,
    FurnishingSurface,
    InauguralComingAboard,
    NeedleMixingRegarding,
    ResponsiveApproach,
    SituatedCamera,
    TheatreStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [dot: 2, norm: 1, scale: 2, sub: 2]

  @holding "needle-stitching-test"

  setup_all do
    door = InauguralComingAboard.prepared()
    [_, pocket] = InauguralComingAboard.pockets(door)

    {:ok, lock} =
      InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

    first =
      CardMotor.initial()
      |> event("inaugural_seat")
      |> event("inaugural_within", %{"direction" => 1})
      |> event("inaugural_rooming", %{"door" => door})
      |> event("inaugural_confirm", %{"lock" => lock})
      |> event("ordinary_aboard")
      |> draft("First synthetic File occurrence", 0)
      |> open()

    appointed = event(first, "appoint_needle_from", %{"preceding" => 1})
    continued = appointed |> draft("Second synthetic File occurrence", 1) |> open()
    %{first: first, appointed: appointed, continued: continued}
  end

  test "the signed Needle joins the current Stringing receipt through the actual prior Tail", s do
    prior = turn(s.first)
    current = turn(s.continued)
    old = prior["reciprocalSuccession"]
    receipt = current["reciprocalSuccession"]
    custody = receipt["stringingCustody"]
    needle = receipt["needleFrom"]

    assert AcquiredTail.valid?(s.continued, current)
    assert needle["appointment"] == s.appointed["needle_from"]
    assert needle["occasion"] == s.appointed["sequence"]
    assert needle["preceding"] == Map.take(old, ~w(turn material revision))
    assert needle["pinning"] == old["headTail"]["tail"]["point"]
    assert needle["pinning"] == receipt["pinning"]
    assert needle["pinningB"] == CardRelationings.point(receipt["pinning"], "B")
    assert receipt["needles"]["from"] == old["needles"]["toward"]

    assert needle["referenceToPinning"] ==
             sub(needle["pinning"], needle["appointment"]["reference"])

    assert needle["fittedContact"] == nil
    assert custody["stringing"]["physicalIssue"] == nil
    assert custody["chaining"]["physicalSecuring"] == nil

    tampered =
      update_in(s.continued, ["traversaling_purchase", "turns", Access.at(-1)], fn turn ->
        put_in(turn, ~w(reciprocalSuccession needleFrom pinning), [0, 0, 0])
      end)

    refute AcquiredTail.intact?(tampered)
  end

  test "the accepted first mark takes the Head office at opening and retains prior Head ancestry",
       s do
    old = turn(s.first)["reciprocalSuccession"]
    receipt = turn(s.continued)["reciprocalSuccession"]
    head = receipt["headTail"]["head"]
    first = hd(receipt["authoredMarks"]["marks"])

    assert old["authoredHead"]["identity"] != first["identity"]
    assert head["authoredPredecessor"] == old["ribbonSection"]["authoredHead"]
    assert head["projected"] != nil

    assert receipt["authoredHead"] == %{
             "address" => 1,
             "identity" => first["identity"],
             "material" => receipt["material"],
             "revision" => receipt["revision"]
           }

    altered =
      update_in(s.continued, ["traversaling_purchase", "turns", Access.at(-1)], fn turn ->
        put_in(turn, ~w(reciprocalSuccession authoredHead address), 2)
      end)

    refute AcquiredTail.intact?(altered)
  end

  test "wrong or stale Needle appointments do not promote and ordinary capture remains available",
       s do
    assert {:error, _} =
             CardMotor.command(s.first, :ft, "appoint_needle_from", %{
               "holding" => "foreign Holding",
               "preceding" => 1
             })

    altered_reading =
      Map.update!(s.appointed, "events", fn [event | prior] ->
        [put_in(event, ~w(reading address), [0.3, 0]) | prior]
      end)

    altered_source =
      Map.update!(s.appointed, "events", fn [event | prior] ->
        [Map.put(event, "source", "foreign source") | prior]
      end)

    for {cards, preceding} <- [
          {s.first, 1},
          {altered_reading, 1},
          {altered_source, 1},
          {s.continued, 2}
        ] do
      next = cards |> draft("Later synthetic File occurrence", preceding) |> open()
      assert turn(next)["index"] == preceding + 1
      assert AcquiredTail.intact?(next)
      refute get_in(turn(next), ~w(reciprocalSuccession needleFrom))
    end
  end

  test "held Regarding traverses another TERM with fixed Camera and a separate elected pivot",
       s do
    prior = turn(s.first)
    continued = turn(s.continued)

    assert prior["bearing"] == continued["bearing"]
    assert prior["aperture"] == continued["aperture"]

    assert prior["reciprocalSuccession"]["revision"] !=
             continued["reciprocalSuccession"]["revision"]

    refute Enum.any?(s.continued["events"], &(&1["operation"] == "ordinary_regarding"))

    elected_draft = draft(s.appointed, "Elected synthetic pivot occurrence", 1)

    elected =
      event(elected_draft, "ordinary_regarding", %{
        "occasion" => FurnishingSurface.ordinary_occasion(elected_draft),
        "action" => "point",
        "along" => 0,
        "pivot" => 30
      })
      |> open()

    pivoted = turn(elected)
    refute pivoted["bearing"] == prior["bearing"]
    assert pivoted["plane"] != continued["plane"]

    for cards <- [s.first, s.continued, elected] do
      approach = ResponsiveApproach.restore(get_in(cards, ~w(native A)))
      camera = SituatedCamera.read(Computatorium.reference(), approach, "A")
      assert camera.camera == [6, 6, -2]
      assert AtRestStorybooking.cob(cards, "A")
      assert AtRestStorybooking.cob(cards, "B")
    end
  end

  test "prepared TAMPING remains bounded and the 180-degree roll has its own inverse", s do
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    reference = SituatedCamera.tamping_reference(s.continued, sources, @holding)
    square = SituatedCamera.tamping_comparison(reference, "square", "A")
    assert {:ok, "tamp"} = SituatedCamera.tamping_step(reference, "square", "away")
    tamp = SituatedCamera.tamping_comparison(reference, "tamp", "A")
    assert {:ok, "square"} = SituatedCamera.tamping_step(reference, "tamp", "toward")
    refute square.center == tamp.center
    assert square.independent_camera.camera == tamp.independent_camera.camera
    assert tamp.joint == nil

    for chart <- ~w(A B) do
      orientation = NeedleMixingRegarding.terminal_orientation(chart)
      assert orientation.over_across.degrees == 135
      assert orientation.roll.degrees == 180
      assert orientation.angular_interchange == :refused
      [u, v, axis] = orientation.roll.start
      assert orientation.roll.toward == [scale(u, -1), scale(v, -1), axis]
      assert_in_delta dot(u, axis), 0, 1.0e-12
      assert_in_delta dot(v, axis), 0, 1.0e-12
      assert_in_delta norm(axis), 1, 1.0e-12

      assert Enum.map(orientation.roll.toward, fn vector ->
               [i, j, k] = [dot(u, vector), dot(v, vector), dot(axis, vector)]
               [round(i), round(j), round(k)]
             end) == [[-1, 0, 0], [0, -1, 0], [0, 0, 1]]
    end
  end

  defp turn(cards), do: TheatreStanding.current_turn(cards)

  defp event(cards, operation, data \\ %{}) do
    assert {:ok, next} =
             CardMotor.command(cards, :ft, operation, Map.put(data, "holding", @holding))

    next
  end

  defp draft(cards, text, preceding) do
    cards
    |> event("ordinary_text", %{
      "text" => text,
      "turn" => to_string(preceding),
      "draft_source" => %{
        "path" => ["synthetic"],
        "descriptor" => %{"id" => "needle-stitching-file", "revision" => "file-revision"}
      }
    })
    |> event("ordinary_square", %{"index" => 3})
  end

  defp open(cards) do
    proposal = FurnishingSurface.ordinary_proposal(cards)
    event(cards, "surface_open", %{"token" => FurnishingSurface.token(cards, proposal)})
  end
end
