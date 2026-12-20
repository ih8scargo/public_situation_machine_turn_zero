alias PublicSituationMachineTurnZero.Architecture.{
  AtRestGlass,
  CardMotor,
  CardRelationings,
  ConstitutionalAlignment,
  FurnishingSurface,
  InauguralComingAboard,
  ProjectioningLaw,
  ResoundingReadiness,
  ResponsiveApproach,
  SameMaterialSource,
  TerminalBearinging,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Workshop.RoomRibbon
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [add: 2, norm: 1, sub: 2]

distance = fn a, b -> norm(sub(a, b)) end
near = fn a, b -> true = distance.(a, b) < 1.0e-8 end
to_b = &CardRelationings.point(&1, "B")
vector_b = fn value -> sub(to_b.(value), to_b.([0, 0, 0])) end

rotate = fn point, origin, axis, radians ->
  add(origin, RoomRibbon.rotate(sub(point, origin), axis, radians))
end

room = InauguralComingAboard.prepared()
pockets = InauguralComingAboard.pockets(room)

# Run two separate synthetic TURNs. No material record is borrowed across them.
local_turns =
  for {pocket, index} <- Enum.with_index(pockets, 1) do
    holding = "moving-reference-#{index}"

    {:ok, lock} =
      InauguralComingAboard.prospect(room, pocket["key"], [0, 0], ResponsiveApproach.initial())

    act = fn cards, operation, attrs ->
      {:ok, result} = CardMotor.command(cards, :ft, operation, Map.put(attrs, "holding", holding))
      result
    end

    draft = fn cards, turn ->
      cards
      |> act.("ordinary_text", %{
        "turn" => to_string(turn),
        "text" => "Two independent moving-reference readings · #{index} · #{turn}",
        "draft_source" => %{
          "path" => ["garden"],
          "descriptor" => %{"id" => holding, "revision" => "synthetic"}
        }
      })
      |> act.("ordinary_square", %{"index" => 3})
    end

    open = fn cards, bearing ->
      plan = FurnishingSurface.ordinary_proposal(cards, bearing)

      act.(cards, "surface_open", %{
        "token" => FurnishingSurface.token(cards, plan),
        "bearing" => bearing
      })
    end

    first =
      CardMotor.initial()
      |> act.("inaugural_seat", %{})
      |> act.("inaugural_within", %{"direction" => 1})
      |> act.("inaugural_rooming", %{"door" => room})
      |> act.("inaugural_confirm", %{"lock" => lock})
      |> act.("ordinary_aboard", %{})
      |> draft.(0)
      |> then(fn cards ->
        act.(cards, "ordinary_regarding", %{
          "occasion" => FurnishingSurface.ordinary_occasion(cards),
          "action" => "point",
          "along" => 0,
          "address" => [0, 0],
          "pivot" => 0
        })
      end)
      |> open.(nil)

    current = first |> draft.(1) |> open.(TheatreStanding.current_turn(first)["bearing"] - 1.25)
    %{"index" => 2, "ship" => ^holding} = TheatreStanding.current_turn(current)
    %{mounted_terminal: nil, landing_receipt: nil} = transfer = TerminalBearinging.read(current)

    %{degrees: 180, applied: false, signed_intermediate_handoff: nil, supported_cup: nil} =
      twist = ResoundingReadiness.twist(current)

    near.(twist.receiving_axis.a.origin, transfer.charts["A"].head)
    near.(twist.receiving_axis.b.origin, transfer.charts["B"].head)
    near.(twist.receiving_axis.a.direction, [0, 1, 0])
    near.(twist.receiving_axis.b.direction, [0, 0, -1])

    for {_, hand} <- twist.midpoint_comparisons do
      true = distance.(hand.positive_midpoint, hand.negative_midpoint) > 1.0
      true = hand.inverse_residual < 1.0e-8
    end

    for chart <- ["A", "B"] do
      %{mounted_e3_transform: nil, mounted_independent_receiver: nil} =
        AtRestGlass.engagingmenting(current, chart)
    end

    collar = ConstitutionalAlignment.read(current, "B")["collar"]

    %{
      pocket: collar["pocket"],
      material_source_resolved: !!SameMaterialSource.read(current),
      xt: collar["ytToXt"],
      yt: collar["ytTowardYt"],
      head_axis: twist.receiving_axis,
      midpoint_comparisons: twist.midpoint_comparisons
    }
  end

[one, two] = local_turns
false = one.material_source_resolved
true = two.material_source_resolved
true = one.yt != two.yt

material_start = [7.160935949, 2.969856685, -7.23]
material_axis = [0, 0, 1]
near.(hd(one.xt), material_start)
near.(List.last(one.xt), [7.160935949, 2.969856685, -1.23])
near.(sub(List.last(one.yt), hd(one.yt)), [0, 0, -6])
near.(sub(List.last(two.yt), hd(two.yt)), [0, 0, -6])

screen = FurnishingSurface.geometry(1)
screen_origin = to_b.(screen.seam_center)
screen_axis = vector_b.(screen.axis)
near.(screen_origin, [6, 4.02, -0.7])
near.(screen_axis, [1, 0, 0])

quarter = :math.pi() / 2
screen_step = :math.pi() / 4
marker = [7.485921392, 2.589877131, -7.23]
move = &rotate.(&1, material_start, material_axis, &2)
pivot = &rotate.(&1, screen_origin, screen_axis, &2)

positive_midpoint = move.(marker, quarter)
negative_midpoint = move.(marker, -quarter)
half_endpoint = move.(marker, :math.pi())
near.(positive_midpoint, [7.540915503, 3.294842129, -7.23])
near.(negative_midpoint, [6.780956394, 2.644871242, -7.23])
near.(half_endpoint, [6.835950506, 3.349836240, -7.23])
near.(half_endpoint, move.(marker, -:math.pi()))
material_then_screen = marker |> move.(quarter) |> pivot.(screen_step)
screen_then_material = marker |> pivot.(screen_step) |> move.(quarter)
correct_inverse = material_then_screen |> pivot.(-screen_step) |> move.(-quarter)
wrong_order_inverse = material_then_screen |> move.(-quarter) |> pivot.(-screen_step)
near.(correct_inverse, marker)
true = distance.(material_then_screen, screen_then_material) > 1.0
true = distance.(wrong_order_inverse, marker) > 1.0

for index <- [-1, 1] do
  prepared = FurnishingSurface.geometry(index)
  signed_step = index * screen_step

  for {before, after_pivot} <-
        Enum.zip(prepared.upper ++ prepared.lower, prepared.pivot_upper ++ prepared.pivot_lower) do
    near.(pivot.(to_b.(before), signed_step), to_b.(after_pivot))
    near.(pivot.(to_b.(after_pivot), -signed_step), to_b.(before))
  end
end

address =
  "b912c1570e34c945c1e4e6b92dd1e6887972b45a:docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/reciprocal-workshop/approved-seat-operative-seam-witness.json"

{blob, 0} = System.cmd("git", ["show", address])
%{"A" => %{"offered_vertices_B" => offered, "receiver_vertices_B" => fixed}} = Jason.decode!(blob)
8 = length(offered)
4 = length(fixed)
offered_min = offered |> Enum.map(&hd/1) |> Enum.min()
fixed_max = fixed |> Enum.map(&hd/1) |> Enum.max()
gap = offered_min - fixed_max
true = abs(gap - 0.241178470237) < 1.0e-9

for angle <- [-quarter, quarter, :math.pi()], vertex <- offered do
  true = abs(hd(pivot.(vertex, angle)) - hd(vertex)) < 1.0e-9
end

receiver = %{receiver: "prepared"}

refusals =
  for attrs <- [
        %{"receiver" => "prepared", "ship" => "approaching", "hand" => 1},
        %{"receiver" => "prepared", "ship" => "approaching", "hand" => -1},
        %{"receiver" => "foreign", "ship" => "approaching", "hand" => 1},
        %{"already_rolled" => true}
      ] do
    {:error, reason} = ProjectioningLaw.horn_release(receiver, attrs)
    reason
  end

IO.puts(
  Jason.encode!(
    %{
      local_turns: local_turns,
      detached_fixed_face: %{offered_min_x: offered_min, receiver_max_x: fixed_max, gap: gap},
      detached_order_control: %{
        material_axis: %{origin: material_start, direction: material_axis},
        screen_axis: %{origin: screen_origin, direction: screen_axis},
        positive_midpoint: positive_midpoint,
        negative_midpoint: negative_midpoint,
        half_endpoint: half_endpoint,
        opposite_order_separation: distance.(material_then_screen, screen_then_material),
        ordered_inverse_residual: distance.(correct_inverse, marker),
        wrong_order_inverse_residual: distance.(wrong_order_inverse, marker)
      },
      actual: %{
        mounted_receiver: nil,
        installed_transform: nil,
        signed_handoff: nil,
        refusals: refusals
      }
    },
    pretty: true
  )
)
