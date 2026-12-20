alias PublicSituationMachineTurnZero.Architecture.{
  AtRestTableGauge,
  CardMotor,
  CardRelationings,
  Computatorium,
  EmbodiedRegarding,
  FurnishingSurface,
  HelicalNext,
  InauguralComingAboard,
  NinthPerch,
  RoundaboutRegarding,
  OriginatingStanding,
  ProjectioningManifold,
  ResponsiveApproach,
  SameMaterialSource,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2]

close = fn a, b -> true = norm(sub(a, b)) < 1.0e-9 end

make_course = fn holding, third_turn ->
  command = fn cards, operation, params ->
    {:ok, next} = CardMotor.command(cards, :ft, operation, Map.put(params, "holding", holding))
    next
  end

  door = InauguralComingAboard.prepared()
  [_, pocket | _] = InauguralComingAboard.pockets(door)

  {:ok, prospect} =
    InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

  seated =
    CardMotor.initial()
    |> command.("inaugural_seat", %{})
    |> command.("inaugural_within", %{"direction" => 1})
    |> command.("inaugural_rooming", %{"door" => door})
    |> command.("inaugural_confirm", %{"lock" => prospect})
    |> command.("ordinary_aboard", %{})

  file = %{
    "path" => ["garden"],
    "descriptor" => %{"id" => "fixture-" <> holding, "revision" => "fixture-revision"}
  }

  draft = fn cards, index ->
    cards
    |> command.("ordinary_text", %{
      "draft_source" => file,
      "text" => "R origin #{holding} · #{index}",
      "turn" => to_string(index)
    })
    |> command.("ordinary_square", %{"index" => 3})
  end

  open = fn cards, attrs ->
    plan = FurnishingSurface.ordinary_proposal(cards, attrs["bearing"])
    command.(cards, "surface_open", Map.put(attrs, "token", FurnishingSurface.token(cards, plan)))
  end

  prepared = draft.(seated, 0)

  pointed =
    command.(prepared, "ordinary_regarding", %{
      "occasion" => FurnishingSurface.ordinary_occasion(prepared),
      "action" => "point",
      "along" => 0,
      "pivot" => 0
    })

  first = open.(pointed, %{})
  second = first |> draft.(1) |> open.(%{})
  inspected = command.(second, "inspect_whole_framing", %{})

  observe = fn current, op, args ->
    from = get_in(current, ["native", "A"])
    toward = ResponsiveApproach.command(from, op, args)

    command.(current, "observe", %{
      "thing" => "Responsive Gallery · " <> op,
      "reading" => %{"from" => from, "toward" => toward}
    })
  end

  third =
    inspected
    |> observe.("return", %{})
    |> observe.("arrive", %{"id" => door})
    |> draft.(2)

  bearing = TheatreStanding.current_turn(second)["bearing"] + third_turn
  plan = FurnishingSurface.ordinary_proposal(third, bearing)
  token = FurnishingSurface.token(third, plan)

  {:error, _} =
    CardMotor.command(third, :ft, "surface_open", %{
      "token" => token,
      "bearing" => bearing,
      "framing" => "whole",
      "holding" => "foreign"
    })

  current = open.(third, %{"bearing" => bearing, "framing" => "whole"})

  {:error, _} =
    CardMotor.command(current, :ft, "surface_open", %{
      "token" => token,
      "bearing" => bearing,
      "framing" => "whole",
      "holding" => holding
    })

  next = draft.(current, 3)
  prepared_next = FurnishingSurface.ordinary_proposal(next)
  true = prepared_next["from"] == TheatreStanding.current_turn(current)["index"]
  true = TheatreStanding.current_turn(next) == TheatreStanding.current_turn(current)
  {current, next}
end

courses =
  for {name, rotation} <- [{"pointing-A", -1.25}, {"pointing-B", -2.5}] do
    {cards, drafted} = make_course.(name, rotation)
    %{binding: origin} = SameMaterialSource.read(cards)
    {name, cards, drafted, origin}
  end

command = fn cards, holding, operation, payload ->
  CardMotor.command(cards, :ft, operation, Map.put(payload, "holding", holding))
end

regard = fn cards, holding, payload ->
  command.(
    cards,
    holding,
    "ordinary_regarding",
    Map.put(payload, "occasion", FurnishingSurface.ordinary_occasion(cards))
  )
end

open = fn cards, holding, token ->
  command.(cards, holding, "surface_open", %{"token" => token})
end

[e1, e2] = courses

cases =
  for {holding, cards, drafted, origin} <- courses do
    retained = TheatreStanding.current_turn(cards)

    unchanged = fn state ->
      true = TheatreStanding.current_turn(state) == retained
      true = state["piece"] == cards["piece"]
      true = state["traversaling_purchase"]["turns"] == cards["traversaling_purchase"]["turns"]
      true = SameMaterialSource.read(state).binding == origin
    end

    {other_holding, other, other_drafted, other_binding} =
      if holding == elem(e1, 0), do: e2, else: e1

    true = origin.term != other_binding.term

    # These are isolated ordinary Motor calls with synthetic source descriptors.
    results =
      for along <- [-1, 0] do
        request = %{"action" => "point", "along" => along, "pivot" => 90}
        {:error, _} = regard.(cards, holding, %{request | "pivot" => 91})

        {:error, _} =
          command.(
            cards,
            holding,
            "ordinary_regarding",
            Map.put(request, "occasion", FurnishingSurface.ordinary_occasion(other_drafted))
          )

        {:ok, preview} = regard.(cards, holding, request)
        unchanged.(preview)
        proposed = FurnishingSurface.ordinary_proposal(preview)
        optical = FurnishingSurface.read(preview)["prospect"]["optical"]
        false = optical["monitorThrough"]
        false = FurnishingSurface.ordinary_ready?(preview, proposed)
        withheld = FurnishingSurface.token(preview, proposed)
        {:error, _} = open.(preview, holding, withheld)

        {:ok, back} = regard.(preview, holding, %{"action" => "return"})
        unchanged.(back)
        nil = FurnishingSurface.read(back)["prospect"]

        true =
          FurnishingSurface.ordinary_proposal(back) == FurnishingSurface.ordinary_proposal(cards)

        {:error, _} = open.(back, holding, withheld)

        {:ok, staged_preview} = regard.(drafted, holding, request)
        staged_plan = FurnishingSurface.ordinary_proposal(staged_preview)
        unchanged.(staged_preview)
        old_region_ready = FurnishingSurface.ordinary_ready?(staged_preview, staged_plan)
        true = old_region_ready == (along == 0)

        source = FurnishingSurface.read(drafted)["draftSource"]

        {:ok, fresh_draft} =
          command.(preview, holding, "ordinary_text", %{
            "draft_source" => source,
            "text" => "Elected next String · " <> holding,
            "turn" => "3"
          })

        {:ok, fresh} = command.(fresh_draft, holding, "ordinary_square", %{"index" => 3})
        unchanged.(fresh)
        next = FurnishingSurface.ordinary_proposal(fresh)
        true = FurnishingSurface.ordinary_ready?(fresh, next)
        true = next["pocket"] == proposed["pocket"] and next["bearing"] == proposed["bearing"]
        token = FurnishingSurface.token(fresh, next)
        {:error, _} = open.(fresh, holding, withheld)
        {:error, _} = open.(fresh, other_holding, token)
        {:ok, advanced} = open.(fresh, holding, token)

        turn = TheatreStanding.current_turn(advanced)
        4 = turn["index"]
        3 = turn["preceding"]
        ^holding = turn["ship"]
        true = turn["plane"] == next["plane"] and turn["aperture"] == next["pocket"]

        true =
          Enum.take(advanced["traversaling_purchase"]["turns"], 3) ==
            cards["traversaling_purchase"]["turns"]

        {:error, _} = open.(advanced, holding, token)

        standing = FurnishingSurface.ordinary_proposal(advanced)
        true = standing["from"] == 4 and standing["apertureOffice"] == "retained"
        true = standing["plane"] == turn["plane"]
        file_read = SameMaterialSource.read(advanced)
        true = is_nil(file_read) == (along == -1)
        receipt = turn["reciprocalSuccession"]

        %{
          destination: proposed["pocket"],
          address: proposed["address"],
          prepared_bearing_degrees: proposed["bearing"],
          point: proposed["plane"]["center"],
          monitor_through: optical["monitorThrough"],
          old_region_ready: old_region_ready,
          preview_turn: 3,
          exact_cancel: true,
          elected: %{
            turn: 4,
            bearing_degrees: turn["bearing"],
            term: receipt["revision"],
            road: receipt["road"]["registration"],
            from_next: standing["from"],
            file_reader_present: !is_nil(file_read),
            terminal: get_in(receipt, ["headTail", "tail", "point"]),
            retained_head: get_in(receipt, ["headTail", "head", "authoredPredecessor"]) != nil
          }
        }
      end

    %{
      holding: holding,
      originating_turn: retained["index"],
      prior_bearing: retained["bearing"],
      prior_pocket: retained["aperture"],
      same_empty_ordinary_occasion:
        FurnishingSurface.ordinary_occasion(cards) == FurnishingSurface.ordinary_occasion(other),
      prior_source: origin.file,
      prior_term: origin.term,
      prior_road: origin.road["registration"],
      appointments: results
    }
  end

axes = Computatorium.axes()
up = axes.up
out = axes.out
table = AtRestTableGauge.table()
pointing = OriginatingStanding.read()["pointing"]
[one, two] = pointing["outComparison"]
out_delta = sub(two, one)
volume = dot(axes.across, cross(up, out))

coefficients = fn d ->
  %{
    up_by: dot(d, cross(out, axes.across)) / volume,
    out_by: dot(d, cross(axes.across, up)) / volume
  }
end

repo = "docs/architecture/inspectioning/one-working-machine/operating-witness.json"
route = Jason.decode!(File.read!(repo))["route"]
[lo, hi] = route["crossingEnvelope"]
cob_shift = sub(route["cob"], scale(add(lo, hi), 0.5))
close.(cob_shift, [0, 2.5, 2.5])
out_control = coefficients.(out_delta)
true = abs(out_control.up_by) < 1.0e-9 and abs(out_control.out_by - 0.5) < 1.0e-9
table_cob = add(table.structural_table, up)

helix = HelicalNext.reference()
17 = length(helix.stations)
nil = helix.gauge_station_binding
seam = ProjectioningManifold.reliable()["seam"]
seam_axis = axes.across

rotate = fn p, pivot, axis, d ->
  add(pivot, RoomRibbon.rotate(sub(p, pivot), axis, d * :math.pi() / 180))
end

signed_vector = fn d, chart ->
  sub(CardRelationings.point(d, chart), CardRelationings.point([0, 0, 0], chart))
end

line = sub(List.last(seam), hd(seam))
t_at = fn point -> max(0, min(1, dot(sub(point, hd(seam)), line) / dot(line, line))) end

table_controls =
  for {name, room} <- [
        {"World", nil},
        {"ROOMING/01 PRETEND",
         ResponsiveApproach.initial()
         |> ResponsiveApproach.command("arrive", %{"id" => "ROOMING/01"})
         |> ResponsiveApproach.rooming_section()}
      ] do
    initial = ResponsiveApproach.initial()
    fixed = ResponsiveApproach.table_section(initial, room)
    radius = Enum.max_by(fixed.path, &norm(sub(&1, fixed.point))) |> sub(fixed.point) |> norm()
    nearest = add(hd(seam), scale(line, t_at.(fixed.point)))
    clearance = norm(sub(nearest, fixed.point)) - radius
    true = clearance > 0

    for angle <- [-90, -45, 0, 45, 90] do
      tilt = ResponsiveApproach.table_section(%{initial | table_tilt: angle}, room)

      for {before, after_turn} <- Enum.zip(fixed.path, tilt.path) do
        close.(rotate.(after_turn, fixed.point, fixed.axis, -angle), before)
      end
    end

    %{
      scope: name,
      pivot: fixed.point,
      signed_b_pivot: CardRelationings.point(fixed.point, "B"),
      axis: fixed.axis,
      signed_b_axis: signed_vector.(fixed.axis, "B"),
      radius: radius,
      fixed_seam_clearance_lower_bound: clearance
    }
  end

world = ResponsiveApproach.table_section(ResponsiveApproach.initial(), nil)
mid = scale(add(hd(seam), List.last(seam)), 0.5)
world_advance = rotate.(rotate.(table_cob, mid, seam_axis, -90), world.point, world.axis, 90)
opposite_order = rotate.(rotate.(table_cob, world.point, world.axis, 90), mid, seam_axis, -90)

close.(
  rotate.(rotate.(world_advance, world.point, world.axis, -90), mid, seam_axis, 90),
  table_cob
)

true = norm(sub(world_advance, opposite_order)) > 1
360 = Enum.sum([180, 45, 45, 90])

chart = &CardRelationings.point/2

eye_checks =
  for side <- ~w(A B), into: %{} do
    origin = EmbodiedRegarding.read(0, "monitorPlane", nil, side)
    pivot = origin["sacral"]
    axis = origin["axis"]
    point = origin["eye"]["origin"]

    relative =
      for degrees <- [45, 90, 180] do
        actual = EmbodiedRegarding.read(degrees, "monitorPlane", nil, side)
        expected = rotate.(point, pivot, axis, degrees)
        close.(actual["eye"]["origin"], expected)
        close.(rotate.(expected, pivot, axis, -degrees), point)
        %{degrees: degrees, eye: expected}
      end

    {side, %{pivot: pivot, axis: axis, origin: point, comparisons: relative}}
  end

coil_center = [3, 0, -3]

coil_data =
  for side <- ~w(A B), into: %{} do
    pivot = chart.(coil_center, side)
    axis = signed_vector.(up, side)
    rise = signed_vector.(helix.station_step.up, side)

    for [first, next] <- Enum.chunk_every(helix.stations, 2, 1, :discard) do
      from = chart.(first.point, side)
      toward = chart.(next.point, side)
      close.(add(rotate.(from, pivot, axis, 45), rise), toward)
      close.(rotate.(sub(toward, rise), pivot, axis, -45), from)
    end

    rail = RoundaboutRegarding.read(helix.roundabout, side)
    nil = rail.next_landing.receiving
    nil = rail.occupation.roller_feet
    {side, %{axis: axis, rise: rise, intervals: 16, rail_receiving: nil}}
  end

down = NinthPerch.reciprocal_regard()
close.(down.direction, [0, -1, 0])
close.(down.directionB, [0, 0, 1])

IO.puts(
  Jason.encode!(
    %{
      appointments: cases,
      account_degrees: [180, 45, 45, 90],
      prepared_sacral_eye_comparisons: eye_checks,
      prepared_downward_regarding: down,
      signed_coil: coil_data,
      positions: %{
        structural_up: coefficients.(sub(table_cob, table.structural_table)),
        finished_up: coefficients.(sub(table_cob, table.finished_table)),
        crossing_to_cob: coefficients.(cob_shift),
        five_pointing: out_control
      },
      coil: %{stations: length(helix.stations), station_step: helix.station_step, arrival: nil},
      table: table_controls,
      quarter_order: %{
        world_delta: sub(world_advance, table_cob),
        reciprocal_delta: signed_vector.(sub(world_advance, table_cob), "B"),
        separation: norm(sub(world_advance, opposite_order))
      }
    },
    pretty: true
  )
)
