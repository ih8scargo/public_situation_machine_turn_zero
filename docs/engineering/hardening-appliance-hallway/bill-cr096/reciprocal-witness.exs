alias PublicSituationMachineTurnZero.Architecture.{
  AtRestStorybooking,
  CardRelationings,
  ConditionalCorrespondencing,
  NinthPerch,
  ReciprocalWedging,
  ResponsiveApproach,
  StorybookingCourse,
  VisitingTupleShip
}

alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

{fixture, 0} =
  System.cmd("git", [
    "show",
    "bb85f4b1b014d3bde7e9f154e06908aa479ba677:docs/engineering/hardening-appliance-hallway/bill-cr092/storybooking-witness.exs"
  ])

{_, bound} = Code.eval_string(fixture, [], file: "CR-092 pinned native witness")
cards = Keyword.fetch!(bound, :cards)
turn = Keyword.fetch!(bound, :current)
{:ok, seventh} = AtRestStorybooking.replay(turn)
sleeve = seventh["carried"]
pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))

positions = fn hits ->
  Enum.map(hits, fn hit ->
    if hit, do: %{t: hit.parameter, uv: hit.uv, position: StorybookingCourse.position(hit)}
  end)
end

poses =
  for degrees <- [0, 31], into: %{} do
    local =
      ResponsiveApproach.command(pose, "pivot-human", %{"delta" => degrees - pose.human_pivot})

    viewing = put_in(cards, ["native", "A"], local)
    a = VisitingTupleShip.regard(viewing, "A", turn["plane"], sleeve)
    b = VisitingTupleShip.regard(viewing, "B", turn["plane"], sleeve)
    true = a.wedging.openings == b.wedging.openings
    true = a.wedging.inverse < 1.0e-9 and b.wedging.inverse < 1.0e-9

    for [[left, _, _], [right, _, _] | _] <- b.wedging.openings, do: true = left < right

    rays =
      for name <- ~w(eye light), into: %{} do
        here = a.rays[name]
        there = b.rays[name]
        true = V.norm(V.sub(CardRelationings.point(here.origin, "B"), there.origin)) < 1.0e-9

        {name,
         %{
           origin: here.origin,
           aimed: positions.([here.aimed]),
           retained: positions.([here.retained]),
           cuts: positions.([here.seventh | here.openings]),
           visible_order: here.visible && here.visible.order
         }}
      end

    {degrees,
     %{here: a.wedging.here, basis: a.wedging.basis, openings: a.wedging.openings, rays: rays}}
  end

perch = NinthPerch.read()
[near, far] = perch.aperture
offset = V.sub(hd(far), hd(near))
origin = perch.optics.eye.from

control =
  for {label, sleeve} <- [
        {:seventh_first, Enum.map(near, &V.sub(&1, offset))},
        {:seventh_after_far, Enum.map(far, &V.add(&1, offset))}
      ],
      into: %{} do
    sight = StorybookingCourse.visible(origin, sleeve, [near, far, perch.eighth], "A")
    result = ReciprocalWedging.reciprocal(origin, sight, [sleeve, near, far, perch.eighth], "A")
    nil = StorybookingCourse.visible(origin, sleeve, [far, near, perch.eighth], "A")
    nil = ReciprocalWedging.reciprocal(origin, sight, [sleeve, far, near, perch.eighth], "A")
    true = result.reverse == Enum.reverse(result.forward)

    {label,
     %{
       forward: result.forward,
       reverse: result.reverse,
       parameters: Enum.map(sight.hits, & &1.parameter),
       inverse: result.inverse,
       geometric_area: result.region.area,
       ordered_area: result.passage && result.passage.area
     }}
  end

story = %{phase: "prepared", chart: "A", term: "synthetic", turn: 0}
plain = %{token: "current", pending_buttoning: nil}
ticket = %{plain | pending_buttoning: %{"pending" => "synthetic"}}

own =
  for {label, lock, request} <- [
        {:neither, plain, nil},
        {:button_only, ticket, nil},
        {:request_only, plain, "current"},
        {:both, ticket, "current"},
        {:stale, ticket, "stale"}
      ],
      into: %{} do
    {label, ConditionalCorrespondencing.own(story, lock, request, cards)}
  end

nil = own.neither.twist
nil = own.button_only.twist
nil = own.request_only.twist
%{degrees: 180, applied: false} = own.both.twist
nil = own.stale

source = Keyword.fetch!(bound, :binding)

same =
  PublicSituationMachineTurnZero.Architecture.SameMaterialCourse.read(cards, "A", source.token, 1)

directed = same.directed
nil = directed.mounted

IO.puts(
  Jason.encode!(
    %{
      poses: Map.new(poses, fn {deg, data} -> {Integer.to_string(deg), data} end),
      ordered_controls: control,
      own: own,
      directed: %{
        fashioning:
          Enum.map(
            directed.fashioning,
            &{&1.office, &1.seventh.position, &1.seventh_first, &1.finite && &1.finite.area}
          )
          |> Enum.map(&Tuple.to_list/1),
        regarding: Enum.map(directed.regarding, & &1.position),
        center: directed.center.position,
        road: directed.road.position,
        lattice: Enum.map(directed.lattice, & &1.position),
        toes: Enum.map(directed.toes, & &1.position)
      }
    },
    pretty: true
  )
)
