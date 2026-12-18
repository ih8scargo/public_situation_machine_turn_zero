defmodule PublicSituationMachineTurnZero.CR130Test do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRestep,
    AcquiredTail,
    CardMotor,
    CardRelationings,
    FurnishingSurface,
    InauguralComingAboard,
    ResponsiveApproach,
    ReciprocalOptics,
    SameMaterialSource,
    TheatreStanding
  }

  # CR-092 synthetic course at bb85f4b1. Both acquisitions use the ordinary writer.
  defp pair do
    holding = "test"

    command = fn cards, operation, attrs ->
      {:ok, next} = CardMotor.command(cards, :ft, operation, Map.put(attrs, "holding", holding))
      next
    end

    door = InauguralComingAboard.prepared()
    [_, pocket | _] = InauguralComingAboard.pockets(door)

    {:ok, prospect} =
      InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

    seated =
      Enum.reduce(
        [
          {"inaugural_seat", %{}},
          {"inaugural_within", %{"direction" => 1}},
          {"inaugural_rooming", %{"door" => door}},
          {"inaugural_confirm", %{"lock" => prospect}}
        ],
        CardMotor.initial(),
        fn {operation, data}, cards -> command.(cards, operation, data) end
      )

    file = %{
      "path" => ["garden"],
      "descriptor" => %{"id" => "synthetic", "revision" => "synthetic-file-revision"}
    }

    draft = fn cards, text, index ->
      cards
      |> command.("ordinary_text", %{
        "draft_source" => file,
        "text" => text,
        "turn" => Integer.to_string(index)
      })
      |> command.("ordinary_square", %{"index" => 3})
    end

    first_stage =
      seated |> command.("ordinary_aboard", %{}) |> draft.("FIRST · synthetic String", 0)

    first_stage =
      command.(first_stage, "ordinary_regarding", %{
        "occasion" => FurnishingSurface.ordinary_occasion(first_stage),
        "action" => "point",
        "along" => 0,
        "pivot" => 0
      })

    first_proposal = FurnishingSurface.ordinary_proposal(first_stage)

    first =
      command.(first_stage, "surface_open", %{
        "token" => FurnishingSurface.token(first_stage, first_proposal)
      })

    %{"index" => 1} = prior = TheatreStanding.current_turn(first)
    next_stage = draft.(first, "R SECOND · synthetic String", 1)

    %{prepared: %{preceding: 1}, acquired: %{turn: 1}} =
      AtRestRestep.read(next_stage, holding, nil)

    ^prior = TheatreStanding.current_turn(next_stage)
    true = first["piece"] == next_stage["piece"]
    nil = AtRestRestep.read(next_stage, "foreign", nil).prepared

    bearing = prior["bearing"] - 1.25
    proposal = FurnishingSurface.ordinary_proposal(next_stage, bearing)
    token = FurnishingSurface.token(next_stage, proposal)

    {:error, _} =
      CardMotor.command(next_stage, :ft, "surface_open", %{
        "token" => token,
        "holding" => "foreign",
        "bearing" => bearing
      })

    cards = command.(next_stage, "surface_open", %{"token" => token, "bearing" => bearing})
    %{"index" => 2} = TheatreStanding.current_turn(cards)

    {:error, _} =
      CardMotor.command(cards, :ft, "surface_open", %{
        "token" => token,
        "holding" => holding,
        "bearing" => bearing
      })

    {first, cards, file, command}
  end

  test "actual prior Tail supplies both signed FROMs, independently of the ordered Road" do
    {first, cards, _, command} = pair()
    old = AcquiredTail.read(first, "A")
    a = AcquiredTail.read(cards, "A")
    b = AcquiredTail.read(cards, "B")
    assert old.current == a.previous
    assert old.purchase_from == nil
    assert a.pin == a.purchase_from and a.pin == old.current.tail
    assert b.pin == CardRelationings.point(a.pin, "B") and b.pin == b.purchase_from
    assert a.current.here == old.current.here and old.pin == old.current.here
    assert a.pin != a.current.here
    assert a.current.extent == 27 and a.previous.extent == 24
    assert a.current.length == a.previous.length
    assert_in_delta a.current.length, 3.592112571, 1.0e-9
    assert a.same_path and not a.same_registration
    assert a.time.cob == %{standing: "held", re_zippering: nil}
    assert %{take_up: nil, relinquish: event} = a.time.human_aperture
    assert %{"operation" => "surface_open", "occasion" => occasion, "source" => _} = event
    assert occasion == cards["piece"]["occasion"]
    assert a.time.human_aperture == b.time.human_aperture
    assert a.time.operator_clock.pending == "COB completion with qualified Return"
    assert a.roundabout.occurrence == event
    assert a.roundabout.computational_pin == a.pin
    assert a.roundabout.roundabout_reference.predecessor == 1
    assert a.roundabout.return_inverse_residual < 1.0e-9
    assert a.roundabout.tail_closure.fitted_end == nil
    assert a.roundabout.supported_return == nil
    assert a.roundabout.seventh == a.current.phase

    replaced =
      update_in(cards["events"], fn events ->
        Enum.map(events, fn row ->
          if row["occasion"] == occasion, do: %{row | "operation" => "regard"}, else: row
        end)
      end)

    refute get_in(AcquiredTail.read(replaced, "A"), [:time, :human_aperture, :relinquish])
    refute get_in(AcquiredTail.read(replaced, "A"), [:roundabout])
    assert a.time.operator_clock == b.time.operator_clock
    assert a.time.operator_clock.occurrence.turn == 2

    assert a.time.operator_clock.occurrence.term ==
             TheatreStanding.current_turn(cards)["reciprocalSuccession"]["revision"]

    assert a.time.operator_clock.cob == %{turns: 1, office: "RE-ZIPPERING and qualified Return"}

    assert a.time.operator_clock.human == [
             %{office: "PIVOTING FOR Regarding", optional: true},
             %{office: "STAGING FOR STANDING", optional: true}
           ]

    assert a.time.operator_clock.standing == "held"
    assert a == AcquiredTail.read(Jason.decode!(Jason.encode!(cards)), "A")
    assert a == AcquiredTail.read(command.(cards, "regard", %{"delta" => 24}), "A")
    refute AcquiredTail.read(cards, "foreign")
  end

  test "changed former File, order, phase or registration cannot keep the current read" do
    {_, cards, _, _} = pair()
    key = ["traversaling_purchase", "turns", Access.at(-2)]
    r = key ++ ["reciprocalSuccession"]
    now = TheatreStanding.current_turn(cards)["reciprocalSuccession"]

    for {path, value} <- [
          {r ++ ["revision"], now["revision"]},
          {r ++ ~w(stringingCustody authoredSource descriptor revision), "other"},
          {r ++ ~w(authoredMarks source descriptor id), "other"},
          {r ++ ["material"], "other"},
          {r ++ ~w(road registration), "wrong"},
          {r ++ ~w(headTail tail point), [0, 0, 0]},
          {r ++ ["authoredMarks", "marks", Access.at(1), "identity"], "other"},
          {key ++ ~w(deformation fraction), 0.75},
          {key ++ ["deformation", "carried", Access.at(1)], [0, 0, 0]},
          {key ++ ["preceding"], 98},
          {key ++ ["ship"], "other"}
        ] do
      changed = put_in(cards, path, value)
      refute SameMaterialSource.read(changed)
      refute AcquiredTail.read(changed, "B")
    end

    # A rigid translation preserves every edge length.
    shifted =
      update_in(cards, r ++ ~w(road path), fn points ->
        Enum.map(points, fn [x, y, z] -> [x + 1, y, z] end)
      end)

    refute AcquiredTail.read(shifted, "A")
  end

  test "accepted revisions are ordered inside the local occasion without fabricating timestamps" do
    {first, _, file, command} = pair()

    write = fn cards, text ->
      command.(cards, "ordinary_text", %{"draft_source" => file, "text" => text, "turn" => "1"})
    end

    order = fn cards -> FurnishingSurface.read(cards)["authoredMarks"]["termOrder"] end
    a = write.(first, "One")
    assert order.(a)["count"] == 1
    assert order.(a) == order.(write.(a, "One"))
    b = write.(write.(a, "Two"), "One")
    assert order.(b)["count"] == 3
    assert order.(b)["digest"] != order.(a)["digest"]
    assert AcquiredTail.read(first, "A") == AcquiredTail.read(b, "A")
    refute order.(write.(b, "  "))
  end

  test "directed finite Light address distinguishes endpoint, departure and paired incidence" do
    line = %{kind: "line", boundary: [[1, -2, 0], [1, 2, 0]]}
    hit = fn p, d -> ReciprocalOptics.nearest(line, p, d) end
    a = hit.([0, 0, 0], [1, 0, 0])
    assert a.forward_hit and a.t == 1 and a.fraction == 0.5
    b = hit.([2, 0, 0], [-1, 0, 0])
    c = hit.([0, 1, 0], [1, 0, 0])
    depart = hit.([1, 0, 0], [0, 0, 1])
    assert depart.t == 0 and not depart.forward_hit
    refute hit.([0, 2.01, 0], [1, 0, 0]).forward_hit
    refute hit.([2, 0, 0], [1, 0, 0]).forward_hit
    assert_in_delta hit.([0, 0, 0], [0, 1, 0]).distance, 1, 1.0e-9
    side = fn x -> %{readings: %{"light" => %{interface: x}}} end
    assert ReciprocalOptics.interface(side.(a), side.(b)).same_forward_address

    for wrong <- [c, depart] do
      refute ReciprocalOptics.interface(side.(a), side.(wrong)).same_forward_address
    end
  end

  test "the local Table projection follows the elected phase independently of the other side" do
    {first, _, _, _} = pair()

    pose =
      ResponsiveApproach.command(ResponsiveApproach.initial(), "arrive", %{"id" => "ROOMING/01"})

    upright = ResponsiveApproach.command(pose, "tip-table", %{"delta" => 90})
    flat = ReciprocalOptics.local(first, pose)
    raised = ReciprocalOptics.local(first, upright)
    assert flat.degrees == 0 and raised.degrees == 90
    assert flat.pivot == raised.pivot and flat.path != raised.path

    body =
      PublicSituationMachineTurnZero.Architecture.EmbodiedRegarding.read(
        0,
        "monitorPlane",
        nil,
        "A"
      )

    ray = fn stock, name ->
      ReciprocalOptics.polygon(stock.path, body[name]["origin"], body[name]["direction"])
    end

    refute ray.(flat, "eye")
    eye = ray.(raised, "eye")
    assert eye.forward
    assert_in_delta eye.t, 2.982295147, 1.0e-9
    assert_in_delta eye.margin, 0.528619148, 1.0e-9
    assert_in_delta ray.(raised, "light").margin, -1.065508781, 1.0e-9
    assert ReciprocalOptics.local(first, pose) == flat
  end
end
