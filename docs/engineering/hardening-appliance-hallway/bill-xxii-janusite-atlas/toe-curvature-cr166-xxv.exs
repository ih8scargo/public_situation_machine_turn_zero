import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestHarbor,
  EmbodiedRegarding,
  GroundwardUpstanding,
  NinthPerch
}

alias PublicSituationMachineTurnZero.Workshop.{
  CoBuilding,
  GalleryCourse,
  JanusiteInheritance,
  LayeringZero
}

[output] = System.argv()
{build, 0} = System.cmd("git", ["rev-parse", "HEAD"])
specimen = JanusiteInheritance.model(JanusiteInheritance.new())
assert specimen.source_line.points == specimen.cob_course.points
assert specimen.cob_course.actual_craft == nil
assert length(specimen.letters) == 4
ninth = NinthPerch.read()
co_building = CoBuilding.model(CoBuilding.new())
layering = LayeringZero.model()
gallery = GalleryCourse.model()

letters =
  Enum.map(specimen.letters, fn row ->
    assert Enum.map(row.toes, & &1.id) == ["leading", "trailing"]
    refute row.loop.stitch

    Map.merge(Map.take(row, [:id, :letter, :address, :carriage, :joins]), %{
      toes: Enum.map(row.toes, &Map.take(&1, [:id, :point, :address])),
      wedge: Map.take(row.wedge, [:vertices, :material_id, :hinge, :width]),
      loop: Map.take(row.loop, [:id, :points, :stitch])
    })
  end)

File.write!(
  output,
  Jason.encode!(%{
    build: String.trim(build),
    source: specimen.source_line,
    cob_course: Map.take(specimen.cob_course, [:points, :actual_craft, :source_line_id]),
    material: specimen.id,
    offset: specimen.offset,
    scale: specimen.scale,
    letters: letters,
    crossing: specimen.crossing,
    clearance: specimen.clearance,
    acquired_index: specimen.acquired_index,
    harbor: AtRestHarbor.wall_source(),
    eye: ninth.groundward.eye,
    seat: ninth.groundward.seat,
    pivot_eye: EmbodiedRegarding.read(15, "monitorPlane", nil, "A")["eye"]["origin"],
    doll_bounds: GroundwardUpstanding.doll_bounds(),
    doll_source: GroundwardUpstanding.doll_source(),
    return: Enum.find(layering.pieces, &(&1.id == "cob:return")) |> Map.take([:id, :paths]),
    gallery: Map.take(gallery, [:id, :pin, :upper_loop, :endpoint_gap, :actual_join]),
    workshop: co_building.acquisition
  })
)
