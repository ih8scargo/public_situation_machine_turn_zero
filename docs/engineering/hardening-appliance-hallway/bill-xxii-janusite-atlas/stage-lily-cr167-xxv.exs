import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint,
  AtRestEmbodying,
  AtRestOnOn,
  AtRestRestep,
  AtRestScene,
  BoundedStageOne,
  CardMotor,
  CardThreshold,
  Computatorium,
  HelicalNext,
  NinthPerch,
  TheatreStanding,
  TransverseRegarding
}

alias PublicSituationMachineTurnZero.Workshop.GalleryCourse

[output] = System.argv()
{build, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(build)
cards = CardMotor.initial()
scene = AtRestScene.read()
things = Map.new(scene.things, &{&1.id, &1})
context = BoundedStageOne.context(build, scene.geometry_revision, "test", %{turn: 0}, cards)
reference = HelicalNext.reference()
scope = %{folder: nil, file: nil, acquired_file: nil}
perch = NinthPerch.read()
bar = Computatorium.reference()
bar_instrument = AtRestOnOn.instrument(things)
workshop = GalleryCourse.model()
[pocket, second | _] = CardThreshold.source()["pockets"]

views =
  Map.new(~w(A B), fn chart ->
    r = AtRestConjoint.read(cards, things, chart, scope, reference, context)
    t = r.tupleship

    {chart,
     %{
       frame: t.frame,
       groundward: Map.take(t.groundward_gallery, [:lily, :hips, :levels, :ring, :elevations]),
       gallery: t.reciprocal_gallery.views[chart],
       inscription: Map.take(t.reciprocal_gallery.letter, [:id, :glyph, :source, :charts]),
       aperture: t.cage_ray.longhouse,
       bodily_ray: t.cage_ray.ray.opening_reference,
       seam: t.cage_ray.ray.seam,
       prepared_two: CardThreshold.pocket_reference(pocket, [0, 0], chart),
       second_pocket: CardThreshold.pocket_reference(second, [0, 0], chart),
       mounted_stage: t.gallery.mounted_transfer,
       shared_workshop_guide:
         Map.take(hd(t.toe_curvature.letters), [:guide, :frame, :toes, :mounting]),
       shelf: r.sixth_to.xt_to_xt.seated_bar.signed,
       connected_stage: Map.get(t, :stage_plate),
       pathway: t.pathway
     }}
  end)

[_, _, _, _] = monitor = bar.upper
deltas = [-2, -1, 0, 1, 2]

poses =
  Enum.map(deltas, fn station ->
    read = TransverseRegarding.move_section(bar, %{bar_scan: station}, monitor)
    Map.put(read, :station, station)
  end)

[_, _, neutral | _] = poses
equal = AtRestOnOn.wall_registration(bar, 1, 1, monitor, bar_instrument.eye.origin)
split = AtRestOnOn.wall_registration(bar, -1, 1, monitor, bar_instrument.eye.origin)

paired = %{
  corners: split.corners,
  prior: neutral.points,
  station: 0,
  contacts: [%{delta: -1}, %{delta: 1}]
}

pretend_pair = AtRestRestep.paired_line(paired, nil)
assert pretend_pair.elected == nil and pretend_pair.result == nil
assert TheatreStanding.current_turn(cards) == nil

sweep = %{
  "token" => "synthetic-comparison",
  "face" => "A",
  "from" => [300, 60],
  "toward" => [302, 120]
}

lock = %{token: "synthetic-comparison", command: %{}}
{:error, missing} = AtRestRestep.sweep(nil, cards, nil, nil, sweep)
{:error, stale} = AtRestRestep.sweep(nil, cards, nil, lock, %{sweep | "token" => "stale"})
{:error, reciprocal} = AtRestRestep.sweep(nil, cards, nil, lock, %{sweep | "face" => "B"})

File.write!(
  output,
  Jason.encode!(%{
    build: build,
    views: views,
    doors:
      Enum.map(1..8, fn number ->
        id = "ROOMING/0#{number}"

        Map.put(
          Map.take(CardThreshold.gallery_rotation(id), [
            :pivot,
            :signed_axis,
            :source_bearing,
            :bearing,
            :degrees,
            :inverse_degrees,
            :mounted
          ]),
          :id,
          id
        )
      end),
    selected_pocket: Map.take(pocket, ~w(key center footprint basis halfSpans)),
    floor_source: Map.take(Computatorium.native_world(), ["six", "stock"]),
    seats: Map.take(perch.groundward, [:seat, :eye, :origin]),
    readable_perch: %{origin: perch.origin, corners: perch.readable.corners},
    heritage_lily: AtRestEmbodying.read(cards).lily,
    workshop: %{
      source: workshop.id,
      sections: Enum.map(workshop.segments, &Map.take(&1, [:id, :points, :yellow])),
      upper_loop: workshop.upper_loop,
      pin: workshop.pin,
      actual_join: workshop.actual_join
    },
    bar: %{
      source: bar_instrument.bar.source,
      native: bar.bar,
      axis: bar.seam,
      initial_face: monitor,
      poses: poses,
      equal: equal,
      split: split,
      pretend_pair: pretend_pair
    },
    gate: %{
      valid_shape: AtRestRestep.upper_sweep?(sweep["from"], sweep["toward"]),
      upside_down: AtRestRestep.upper_sweep?(sweep["toward"], sweep["from"]),
      missing: missing,
      stale: stale,
      reciprocal: reciprocal,
      actual_turn: TheatreStanding.current_turn(cards)
    }
  })
)
