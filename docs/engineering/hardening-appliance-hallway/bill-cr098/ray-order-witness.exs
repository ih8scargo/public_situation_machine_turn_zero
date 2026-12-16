alias PublicSituationMachineTurnZero.Architecture.{
  AtRestStorybooking,
  CardRelationings,
  NinthPerch,
  ResponsiveApproach,
  StorybookingCourse,
  VisitingTupleShip
}

alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

{prior, 0} =
  System.cmd("git", [
    "show",
    "bb85f4b1b014d3bde7e9f154e06908aa479ba677:docs/engineering/hardening-appliance-hallway/bill-cr092/storybooking-witness.exs"
  ])

{_, context} = Code.eval_string(prior, [], file: "CR-092 pinned synthetic fixture")
cards = Keyword.fetch!(context, :cards)
turn = Keyword.fetch!(context, :current)
{:ok, retained} = AtRestStorybooking.replay(turn)
0 = retained["fraction"]
:unavailable = AtRestStorybooking.replay(put_in(turn, ["deformation", "fraction"], 1))
pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
perch = NinthPerch.read()
[near, far] = perch.aperture
axis = V.unit(V.sub(hd(far), hd(near)))
sign = &CardRelationings.point(&1, "B")
signed_vector = fn vector -> V.sub(sign.(vector), sign.([0, 0, 0])) end
epsilon = 1.0e-9

hits = fn sections ->
  Enum.map(sections, fn section ->
    [StorybookingCourse.position(section), section && section.parameter]
  end)
end

measurements =
  for degrees <- [0, 31] do
    moving =
      ResponsiveApproach.command(pose, "pivot-human", %{"delta" => degrees - pose.human_pivot})

    viewing = put_in(cards, ["native", "A"], moving)

    [here, there] =
      for chart <- ~w(A B),
          do: VisitingTupleShip.regard(viewing, chart, turn["plane"], retained["carried"])

    true = here.wedging.openings == there.wedging.openings
    [[left, _, _], [right, _, _] | _] = hd(here.wedging.openings)
    true = left < right
    eye = here.rays["eye"]
    light = here.rays["light"]
    separation = V.sub(light.origin, eye.origin)
    signed_separation = V.sub(there.rays["light"].origin, there.rays["eye"].origin)
    delta = V.dot(separation, axis)
    normal = V.cross(eye.direction, light.direction)
    triple = V.dot(separation, normal)
    true = abs(triple) > epsilon
    true = V.dot(V.sub(eye.origin, light.origin), axis) < -epsilon

    # Re-expressing both operands in B preserves the score.
    true = abs(V.dot(signed_separation, signed_vector.(axis)) - delta) < epsilon
    # The reverse directed comparison changes the axis; its office keys persist.
    true = abs(V.dot(signed_separation, signed_vector.(V.scale(axis, -1))) + delta) < epsilon
    true = delta > epsilon

    optical =
      for office <- ~w(eye light), into: %{} do
        a = here.rays[office]
        b = there.rays[office]
        true = V.norm(V.sub(sign.(a.origin), b.origin)) < epsilon
        true = V.norm(V.sub(signed_vector.(a.direction), b.direction)) < epsilon
        true = abs(a.seventh.parameter - 1) < epsilon
        true = abs(a.aimed.parameter - b.aimed.parameter) < epsilon
        true = not a.through_perch and not b.through_perch

        order = if(a.visible, do: a.visible.order)

        {office,
         %{
           a_origin: a.origin,
           b_origin: b.origin,
           a_direction: a.direction,
           b_direction: b.direction,
           retained: hits.([a.retained]),
           aimed: hits.([a.seventh | a.openings]),
           searched_order: order
         }}
      end

    ~w(seventh near far eighth) = optical["eye"].searched_order
    nil = optical["light"].searched_order

    %{
      degrees: degrees,
      a_separation: separation,
      b_separation: signed_separation,
      length: V.norm(separation),
      per_cut_axis: axis,
      a_forward: delta,
      b_same_axis: V.dot(signed_separation, signed_vector.(axis)),
      b_reversed_axis: V.dot(signed_separation, signed_vector.(V.scale(axis, -1))),
      a_seated_xt: hd(separation),
      a_seated_up: Enum.at(separation, 1),
      eye_direction_score: V.dot(separation, eye.direction),
      light_direction_score: V.dot(separation, light.direction),
      retained_triple: triple,
      retained_line_gap: abs(triple) / V.norm(normal),
      optical: optical
    }
  end

IO.puts(
  Jason.encode!(
    %{
      turn: turn["index"],
      phase: retained["fraction"],
      partition: turn["regarding"]["surfacing"]["partition"],
      poses: measurements
    },
    pretty: true
  )
)
