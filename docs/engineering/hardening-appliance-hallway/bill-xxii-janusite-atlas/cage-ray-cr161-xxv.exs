# Run with mix run --no-start --no-compile on the exact Gobbs executable.
import ExUnit.Assertions

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, sub: 2, norm: 1, scale: 2, dot: 2, cross: 2, unit: 1]

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRegarding,
  AtRestSeamAccounts,
  CardMotor,
  CardRelationings,
  EmbodiedRegarding,
  FurnishingSurface,
  HeadTailRegistration,
  InscriptionResolution,
  NinthPerch,
  OperativeStringing,
  ProjectioningManifold,
  RibbonSection,
  TheatreStanding,
  TransverseCircuit
}

eps = 1.0e-10
point = &CardRelationings.point/2
native = &CardRelationings.native_point/2
vector = fn direction, chart -> sub(point.(direction, chart), point.([0, 0, 0], chart)) end
wall = TransverseCircuit.longhouse_wall()
two = Enum.find(AtRestRegarding.standings("A"), &(&1.id == "two"))
[front, rear] = NinthPerch.read().aperture
h = [3, 2.40, -1.035]
w = [3, 2.40, -1]
assert norm(sub(sub(h, w), [0, 0, -0.035])) < eps
assert norm(sub(wall.face["center"], h)) > eps

probe = fn chart ->
  neutral = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
  local = EmbodiedRegarding.read(0, "monitorPlane", nil, chart)

  rays =
    Map.new(~w(eye light), fn name ->
      ray = local[name]
      assert norm(sub(neutral[name]["origin"], native.(ray["origin"], chart))) < eps
      assert norm(sub(vector.(neutral[name]["direction"], chart), ray["direction"])) < eps

      {String.to_atom(name),
       %{
         origin: neutral[name]["origin"],
         direction: neutral[name]["direction"],
         source: "EmbodiedRegarding.read/4"
       }}
    end)

  apertures = ProjectioningManifold.aperture_widths(rays.eye, rays.light, chart)
  signed = &point.(&1, chart)

  cuts =
    for {name, corners} <- [
          two: two.corners,
          longhouse: wall.face["corners"],
          ninth_front: front,
          ninth_rear: rear
        ],
        into: %{} do
      box = Enum.map(corners, signed)
      [o, q, _, r] = box

      hits =
        Map.new(~w(eye light), fn key ->
          local_ray = local[key]
          hit = ProjectioningManifold.incidence(box, local_ray["origin"], local_ray["direction"])

          ref_hit =
            ProjectioningManifold.incidence(
              corners,
              neutral[key]["origin"],
              neutral[key]["direction"]
            )

          assert_in_delta hit.parameter, ref_hit.parameter, eps
          assert norm(sub(ref_hit.point, native.(hit.point, chart))) < eps
          assert hit.inside == ref_hit.inside
          {key, hit}
        end)

      {name, %{corners: box, oriented_normal: unit(cross(sub(q, o), sub(r, o))), hits: hits}}
    end

  regarded = cuts.two.hits["eye"]
  assert regarded.inside and abs(regarded.parameter - 2) < eps
  refute cuts.ninth_front.hits["eye"].inside
  refute cuts.ninth_rear.hits["eye"].inside
  assert_in_delta cuts.ninth_front.hits["light"].parameter, 0, eps

  eye = local["eye"]
  light = local["light"]
  back = scale(eye["direction"], -1)
  returned = add(regarded.point, scale(back, regarded.parameter))
  assert norm(sub(eye["origin"], returned)) < eps

  delta = sub(regarded.point, light["origin"])
  light_parameter = dot(delta, light["direction"]) / dot(light["direction"], light["direction"])
  light_offset = norm(sub(delta, scale(light["direction"], light_parameter)))

  assert light_parameter > 0
  assert light_offset > eps

  forward = TransverseCircuit.ordinary(chart, "forward").legs
  reverse = TransverseCircuit.ordinary(chart, "reverse").legs

  for {out, incoming} <- Enum.zip(forward, Enum.reverse(reverse)) do
    assert out.id == incoming.id
    assert out.from == incoming.toward
    assert out.toward == incoming.from
  end

  %{
    body: Map.take(local, ~w(seat sacral eye light)),
    cuts: cuts,
    source_apertures: apertures.faces,
    longhouse_here: signed.(h),
    monitor_w: signed.(w),
    reverse_sightline: %{
      from: regarded.point,
      toward: returned,
      direction: back,
      opening_return_residual: norm(sub(eye["origin"], returned)),
      optical_closure: nil
    },
    existing_light_at_regarded_address: %{
      line_parameter: light_parameter,
      line_offset: light_offset
    },
    forward: forward,
    reverse: reverse,
    local_seam: AtRestSeamAccounts.local_roots(chart, nil, nil, nil).optics
  }
end

b = probe.("B")
a = probe.("A")
assert b == probe.("B")
assert norm(sub(b.cuts.two.hits["eye"].point, point.(a.cuts.two.hits["eye"].point, "B"))) < eps

operate = fn cards, action, params ->
  {:ok, result} = CardMotor.command(cards, :ft, action, Map.put(params, "holding", "personal"))
  result
end

cards = operate.(CardMotor.initial(), "ordinary_aboard", %{})
cards = operate.(cards, "ordinary_text", %{"text" => "G", "turn" => "0"})
cards = operate.(cards, "ordinary_square", %{"index" => 3})
proposal = FurnishingSurface.ordinary_proposal(cards)
road = FurnishingSurface.road_registration(proposal)
head = RibbonSection.head(proposal["plane"]["center"], nil)

cage_points = Enum.take(head["opening"], 4)
[c0, c1, _, c3] = cage_points
cage_b = Enum.map(cage_points, &point.(&1, "B"))

for {p_a, p_b} <- Enum.zip(cage_points, cage_b) do
  assert norm(sub(p_a, native.(p_b, "B"))) < eps
end

assert norm(sub(head["projectioningRay"]["slate"]["intersection"], h)) < eps

road_wall =
  for [from, toward] <- Enum.chunk_every(road["path"], 2, 1, :discard) do
    hit = ProjectioningManifold.incidence(wall.face["corners"], from, sub(toward, from))

    %{
      from: from,
      toward: toward,
      hit: hit,
      finite_segment_contact: match?(%{inside: true, parameter: t} when t >= 0 and t <= 1, hit)
    }
  end

cages =
  Enum.map(
    InscriptionResolution.curved_cages(),
    &Map.take(&1, ~w(id word letter index interval source))
  )

assert length(cages) == 25

prepared = HeadTailRegistration.read(proposal, road, nil)
budgets = OperativeStringing.read(proposal, road, prepared, nil)
pre = OperativeStringing.budget(budgets, road, :prepared)
held = OperativeStringing.budget(budgets, road, :held)
assert pre.receipt == nil and held.receipt == nil
assert Map.put(held, :phase, :prepared) == pre

token = FurnishingSurface.token(cards, proposal)
filed = operate.(cards, "surface_open", %{"token" => token})
turn = TheatreStanding.current_turn(filed)
receipt = turn["reciprocalSuccession"]
read_b = HeadTailRegistration.acquired(turn, "B")
read_a = HeadTailRegistration.acquired(turn, "A")
assert read_b == HeadTailRegistration.acquired(turn, "B")

assert read_b.turn == read_a.turn and read_b.material == read_a.material and
         read_b.term == read_a.term

assert read_b.inverse_error < eps
assert receipt == TheatreStanding.current_turn(filed)["reciprocalSuccession"]

assert {:error, _} =
         CardMotor.command(filed, :ft, "surface_open", %{
           "token" => token,
           "holding" => "personal"
         })

file_budget =
  OperativeStringing.read(proposal, road, receipt["headTail"], nil)
  |> OperativeStringing.budget(road, :filed)

assert file_budget.receipt == receipt["headTail"]["result"]
assert pre.stringing == file_budget.stringing

result = %{
  executable: "edab6bbe7c0249dbfe8ddeff48ec433657b7b58a",
  b: b,
  a: a,
  longhouse: wall,
  civic_cage: cages,
  cage_opening: %{
    a: cage_points,
    b: cage_b,
    dimensions: [norm(sub(c1, c0)), norm(sub(c3, c0))],
    projectioning_path_b: Enum.map(head["projectioningRay"]["path"], &point.(&1, "B")),
    installed_slate_to_screen_route: nil
  },
  road_wall: road_wall,
  h_signed_distance_from_wall_plane:
    dot(sub(h, wall.face["center"]), List.last(wall.face["basis"])),
  head:
    Map.take(
      head,
      ~w(cageSource voiceSource civicSource opening openingCenter voiceTerminus frame toe capSignedDepths inverseResidual sourceInverseResidual projectioningRay bodilyOrigin)
    ),
  ordinary_road: %{
    fixture: "Synthetic ordinary FT G, one TURN 0→1",
    authored: Map.take(receipt, ~w(authoredOrigin ribbonSection turn material revision)),
    road:
      Map.take(
        road,
        ~w(identity registration developed chord path receivingAddress receivingFrame)
      ),
    prospective: Map.take(prepared, ~w(head tail receiving acquisition)),
    filed: Map.take(receipt["headTail"], ~w(head tail receiving acquisition result)),
    b: read_b,
    a: read_a,
    duplicate_filing_refused: true,
    budgets: %{prepared: pre, held: held, filed: file_budget}
  }
}

ordered = fn walk, value ->
  cond do
    is_map(value) ->
      value
      |> Enum.sort_by(fn {key, _} -> to_string(key) end)
      |> Enum.map(fn {key, item} -> {to_string(key), walk.(walk, item)} end)
      |> Jason.OrderedObject.new()

    is_list(value) ->
      Enum.map(value, &walk.(walk, &1))

    true ->
      value
  end
end

[output] = System.argv()
File.write!(output, Jason.encode!(ordered.(ordered, result), pretty: true) <> "\n")
