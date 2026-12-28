alias PublicSituationMachineTurnZero.Architecture.{
  AtRestCenterThrough,
  AtRestStanchion,
  AtRestSuccessor,
  CardMotor,
  CardRelationings,
  CardThreshold,
  Computatorium,
  HelicalNext,
  InscriptionResolution,
  ProjectioningLaw,
  ProjectioningLawU13,
  ResponsiveApproach,
  TraversalingPurchase
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(head)
[expected] = System.argv()
true = build == expected

world = Computatorium.native_world()
letters = InscriptionResolution.letters()
prior_law = ProjectioningLaw.read(%{opened_yt_toward_yt: nil}, letters)
u = prior_law.u13
true = u.ordinal == 13 and u.normalized_center == 0.5
nil = u.nesting_mount
nil = u.maximum_projectioning_height
{:error, _} = ProjectioningLaw.require_integrated(prior_law)

helix = HelicalNext.reference()
points = Enum.map(helix.roundabout.spatial, & &1.a)
length = Enum.sum(Enum.zip_with(points, tl(points), fn a, b -> norm(sub(a, b)) end))
before = InscriptionResolution.transport(points, length, 8)
reversed = InscriptionResolution.transport(Enum.reverse(points), length, 8)

keep =
  ~w(inscription-letter-8 inscription-letter-11 inscription-letter-13 inscription-letter-16 inscription-letter-23)

civic =
  for {source, target} <- Enum.zip(before, reversed), source["id"] in keep do
    true = source["id"] == target["id"]
    n = div(Kernel.length(source["samples"]), 2)
    a = Enum.at(source["samples"], n)
    b = Enum.at(target["samples"], n)

    %{
      source: Map.take(source, ~w(id index letter interval word)),
      forward: a,
      reverse: b,
      developed_length: length,
      displacement: norm(sub(a["point"], b["point"]))
    }
  end

native_stations =
  for chart <- ~w(A B), into: %{} do
    stations =
      for index <- [0, 6, 8, 14, 16] do
        HelicalNext.regarding_station(helix, chart, index)
      end

    {chart, stations}
  end

medium = TraversalingPurchase.medium()
framing = AtRestSuccessor.read(CardMotor.initial(), nil)

doors =
  for source <- ResponsiveApproach.source()["doors"] do
    room = CardThreshold.gallery_rotation(source["id"])

    %{
      id: room.door,
      direction_A: room.bearing,
      eye: room.regarding.eye,
      door: room.selected_plan.door_center,
      threshold: room.threshold,
      basis: room.pretend.opening,
      pockets: Enum.map(room.pockets, &Map.take(&1, [:center, :ordinal, :antecedent, :footprint]))
    }
  end

layer = Module.concat(PublicSituationMachineTurnZero.Architecture, AtRestElevations)

IO.puts(
  Jason.encode!(%{
    build: build,
    doors: doors,
    framing: Map.take(framing, [:frame, :offices, :local_up, :recorded_landing]),
    world: Map.take(world, ~w(six eight fixed)),
    stock:
      Map.take(
        world["stock"],
        ~w(cb:seat cb:seat-back cb:square-axle cb:monitor cb:glass cb:table)
      ),
    seat: medium["seat"],
    sacral: medium["sacral"],
    ground: medium["groundward"],
    horse: Map.new(~w(A B), &{&1, AtRestStanchion.reference_line(&1)}),
    helix: %{
      source: helix.source,
      seat: helix.seat,
      next_pitch: helix.next_pitch,
      radius: helix.radius,
      mechanism: helix.opening,
      stations: native_stations
    },
    u13:
      Map.take(u, [
        :ordinal,
        :id,
        :normalized_center,
        :center,
        :zeroeth,
        :actual_return,
        :historical_return,
        :civic_cage,
        :stitching,
        :nesting_mount,
        :maximum_projectioning_height
      ]),
    registered_u13_comparison: Map.new(~w(A B), fn chart ->
        {:ok, result} = ProjectioningLawU13.project_workshop(u, chart)
        {chart, result}
      end),
    civic_comparison: civic,
    extent_law: prior_law.extent_correspondence,
    deterministic_one: AtRestCenterThrough.maximum_offset("A", [0, 1, 0]).conditional.extent,
    rails: for(chart <- ~w(A B), id <- 0..9, do: CardMotor.nav_regard(id, chart).cob_course),
    reference_chart_B_ground: CardRelationings.point(medium["groundward"], "B"),
    successor_module_present: Code.ensure_loaded?(layer)
  })
)
