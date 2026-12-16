defmodule Bill139.Camera do
  @moduledoc "Offline signed read on the CR-137 checkpoint. No owner, writer or election."
  alias PublicSituationMachineTurnZero.TupleProjectioning

  alias PublicSituationMachineTurnZero.Architecture.{
    ResponsiveApproach,
    ProjectioningManifold,
    Computatorium,
    SituatedCamera,
    TransverseRegarding,
    AtRestScene,
    HelicalNext,
    ConjointZero,
    TraversalingPurchase,
    NinthPerch,
    ReciprocalBearings,
    AtRestTableGauge
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [sub: 2, norm: 1, unit: 1, cross: 2]

  @commit "41bf43fc3f0b6fa96a3f478a50a3fb0d7c233a7f"
  defp command(s, k, p), do: ResponsiveApproach.command(s, k, p)
  defp close(p, q), do: norm(sub(p, q)) < 1.0e-9

  defp view(s),
    do:
      Map.merge(Map.take(s, [:yaw, :phase, :distance, :locality, :lock, :return_to]), %{
        basis: ResponsiveApproach.tamping(s),
        origin: ResponsiveApproach.origin(s)
      })

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRestep,
    CardRelationings,
    CardMotor,
    InauguralComingAboard,
    FurnishingSurface,
    SameMaterialSource,
    TheatreStanding,
    UpstandingRegarding,
    StorybookingCourse,
    HeldPurchase,
    ReciprocalRegistration,
    Bearingings,
    AnchoredProjectioning
  }

  # Replay the existing public CR-136 /02 test fixture in memory only.
  def pair do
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

    {first_stage, first, next_stage, cards, command}
  end

  def finite(origin, section, screen) do
    case StorybookingCourse.through_section(origin, section, screen) do
      nil -> nil
      result -> Map.take(result, [:polygon, :area, :transit, :endpoint, :inverse])
    end
  end

  defp capture(cards) do
    %{turn: t, binding: b} = SameMaterialSource.read(cards)
    r = t["reciprocalSuccession"]
    receipt = AtRestRestep.read(cards, "test", nil)
    custody = r["stringingCustody"]

    source =
      UpstandingRegarding.source(
        cards,
        ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
      )

    state = UpstandingRegarding.initial()
    held = UpstandingRegarding.apply(source, state, "grip", %{"token" => source["token"]})
    selected = UpstandingRegarding.apply(source, held, "elect", %{"wedging" => "SEVEN"})
    read = fn state -> UpstandingRegarding.read(source, state)["gauge"] end
    available = read.(selected)["available"]

    trials =
      for f <- [0.0, 0.5, 1.0] do
        x = Float.to_string(available * f)
        taken = UpstandingRegarding.apply(source, selected, "gauge", %{"extent" => x})
        true = is_nil(taken.refusal)
        refused = UpstandingRegarding.apply(source, taken, "gauge", %{"extent" => "-1"})
        true = refused.value == taken.value and is_binary(refused.refusal)
        returned = UpstandingRegarding.apply(source, refused, "return", %{})
        true = read.(returned) == nil
        Map.take(read.(taken), ~w(entered particular available cobPath))
      end

    views =
      for side <- ~w(A B), into: %{} do
        point = &CardRelationings.point(&1, side)

        %{state: "acquired", seventh: section, pivot: nil} =
          held = HeldPurchase.current(cards, side, receipt, true)

        screen = Enum.map(t["plane"]["corners"], point)
        terminal = point.(r["headTail"]["tail"]["point"])
        n = NinthPerch.reciprocal_regard()
        origin = point.(n.from)
        toward = point.(n.toward)
        ground = if side == "A", do: n.direction, else: n.directionB
        hit = fn face, d -> ProjectioningManifold.incidence(face, origin, d) end
        true = held.turn == b.turn and held.continuity.current.tail == terminal

        {side,
         %{
           ninth: origin,
           screen: screen,
           seventh: section,
           phase: held.phase,
           section: held.incidence,
           tail: terminal,
           pin: held.continuity.pin,
           purchase_from: held.continuity.purchase_from,
           here: held.continuity.current.here,
           through: finite(origin, section, screen),
           rail_direction: ground,
           rail_zero: toward,
           rail_seventh: hit.(section, ground),
           rail_screen: hit.(screen, ground),
           to_zero: hit.(section, sub(toward, origin)),
           to_terminal: hit.(section, sub(terminal, origin))
         }}
      end

    %{
      turn: b.turn,
      pocket: b.pocket,
      address: b.address,
      extent: b.reservation.extent,
      views: views,
      gauge: trials,
      road: r["road"]["path"],
      stringing: custody["stringing"],
      machine: Map.take(custody["machineDatum"], ~w(zeroA zeroB office)),
      chain: Map.take(custody["chaining"], ~w(terminal disposition physicalSecuring)),
      same_road: custody["chaining"]["road"]["registration"] == r["road"]["registration"],
      same_term: b.term == custody["term"],
      ordered: length(r["authoredMarks"]["marks"]),
      fitted: get_in(r, ~w(groundwardCoursing weaving file fittedSegmentPinning))
    }
  end

  defp earlier(id) do
    r = ReciprocalRegistration.initial() |> ReciprocalRegistration.command("door", %{"id" => id})

    if r.door == id do
      read = ReciprocalRegistration.read(r)
      Map.take(read, [:point_upon, :point_toward, :receiving_threshold, :pointer, :authority])
    end
  end

  defp atlas do
    {text, 0} =
      System.cmd("git", [
        "show",
        "82de8da29c37a1d898b61544a3b6be85a30e16d7:docs/engineering/hardening-appliance-hallway/gobbs-cr135/witness.json"
      ])

    g = Jason.decode!(text)
    true = g["a"]["term"] != g["b"]["term"]

    for id <- ~w(a b), into: %{} do
      s = g[id]
      arc = Bearingings.arc(s["road"]["path"], s["chart"])

      {id,
       %{
         turn: s["turn"],
         chart: s["chart"],
         phase: s["phase"],
         marks: s["extent"],
         bearing: s["road"]["bearing"],
         chord: arc["chord"],
         developed: arc["developed"],
         half: AnchoredProjectioning.variance(arc["developed"], arc["chord"], 0.5),
         scope: "conditional geometry only",
         through: finite(NinthPerch.origin(), s["seventh"], s["screen"])
       }}
    end
  end

  def room(d, eye) do
    id = d["id"]
    [x, _, z] = direction = d["bearing"]
    angle = :math.atan2(x, z) * 180 / :math.pi()
    initial = ResponsiveApproach.initial()
    # Two legal increments, including the bearings beyond the single sweep limit.
    aimed =
      Enum.reduce(1..2, initial, fn _, s -> command(s, "roundabout", %{"delta" => angle / 2}) end)

    lock = aimed |> command("elect", %{"id" => id}) |> command("lock", %{"id" => id})
    arrived = command(aimed, "arrive", %{"id" => id})
    auto = command(initial, "arrive", %{"id" => id})
    back = command(arrived, "return", %{})
    face = d["points"]
    [a, b, _, c] = face
    true = close(unit(cross(sub(b, a), sub(c, a))), direction)
    true = close(ResponsiveApproach.tamping(aimed).reading, direction)
    true = lock.lock == arrived.lock and arrived.lock == auto.lock and arrived.yaw == 0
    true = aimed.yaw == back.yaw and aimed.distance == back.distance
    hit = ProjectioningManifold.incidence(face, eye, direction)
    true = hit.inside and abs(hit.parameter - 4.6) < 1.0e-9
    room = ResponsiveApproach.rooming_section(arrived)

    %{
      id: id,
      degrees: angle,
      first: d["first"],
      threshold: d["threshold"],
      face: face,
      earlier: earlier(id),
      aligned: view(lock),
      arrival: view(arrived),
      unturned: view(auto),
      return: view(back),
      conditional: hit,
      retained_eye: ProjectioningManifold.incidence(face, eye, [0, 0, 1]),
      plan: room.floor,
      walls: room.sides,
      table_center: room.table_point,
      pixels: ResponsiveApproach.project(face, aimed),
      installed: d["installed"]
    }
  end

  def read do
    {sha, 0} = System.cmd("git", ["rev-parse", "HEAD"])
    true = String.trim(sha) == @commit
    {_, first, _, second, _} = pair()
    h = HelicalNext.reference()
    things = Map.new(AtRestScene.read().things, &{&1.id, &1})
    fixed = Computatorium.reference()
    limit = TransverseRegarding.limit()

    selection = %{
      "line" => "actual",
      "from" => "computatorium/0/0",
      "table" => "table",
      "via" => "projectioning-crossing",
      "toward" => "RE-STEP-Wall-FOUR"
    }

    charts =
      for side <- ~w(A B), into: %{} do
        bearing = ReciprocalBearings.attach(%{chart: side}, selection, things, h, %{}).bearings

        zero =
          ConjointZero.regard(TraversalingPurchase.medium(), h, NinthPerch.read(), %{}, nil, side)

        scans =
          for i <- -limit..limit do
            s =
              command(ResponsiveApproach.initial(), "bar-regarding", %{"station" => to_string(i)})

            SituatedCamera.read(fixed, s, side)
          end

        {side,
         %{
           scans: scans,
           zero: Map.take(zero, [:lower, :upper, :paired_extent, :signed_resolution]),
           bearings:
             Map.take(bearing, [
               :actual,
               :pretend,
               :table,
               :structural,
               :finished,
               :seat_xt,
               :pan,
               :hips,
               :sacral,
               :rays,
               :four,
               :gauge_station_binding,
               :receiving_rail
             ]),
           stations: HelicalNext.regarding(h, side).stations
         }}
      end

    %{
      checkpoint: @commit,
      synthetic: [capture(first), capture(second)],
      atlas: atlas(),
      ninth: NinthPerch.reciprocal_regard(),
      tuple:
        for(
          row <- TupleProjectioning.table().rows,
          do: row |> Enum.take(4) |> Enum.map(& &1.text)
        ),
      rooms: Enum.map(ResponsiveApproach.source()["doors"], &room(&1, h.eye)),
      charts: charts,
      eye: h.eye,
      light: h.light,
      pitch: h.next_pitch,
      step: h.station_step,
      gauge: AtRestTableGauge.gauge().section,
      gallery: Enum.map(h.roundabout.spatial, & &1.a)
    }
  end
end
