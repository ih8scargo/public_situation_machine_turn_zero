# From the exact ordinary worktree: MIX_ENV=test mix run --no-start this_file output.json
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRibbonRegistration,
  AtRestStationRegistration,
  CardRelationings,
  CardThreshold,
  CivicInstrument,
  Computatorium,
  EmergingLine,
  EncompassingCards,
  FurnishingSurface,
  GroundwardUpstanding,
  ProjectioningLaw,
  SeventhPivot
}
alias PublicSituationMachineTurnZero.Workshop.{CoBuilding, GalleryCourse}

[output] = System.argv()
model = CoBuilding.model(CoBuilding.new())
pipe = CoBuilding.selected(model, "cb:yt-pipe")
eight = CoBuilding.selected(model, "cb:EIGHT")
return = CoBuilding.selected(model, "cb:tail-return")
course = GalleryCourse.model()
signed = &CardRelationings.point/2
native = &CardRelationings.native_point/2
world = Computatorium.native_world()
reg = Computatorium.registration()
office = CivicInstrument.source()["registration"]
pivot = SeventhPivot.reference()
emerging = EmergingLine.reference()

all =
  for {a, i} <- Enum.with_index(pipe.points) do
    b = signed.(a, "B")
    %{ordinal: i, A: a, B: b, A_from_B: native.(b, "B")}
  end

ordinary =
  Map.new(~w(A B), fn chart ->
    {chart, AtRestStationRegistration.ring(chart) |> Map.take([:namespace, :revision, :stations, :physical_join])}
  end)

rooms =
  for i <- 1..8 do
    name = "ROOMING/0#{i}"
    row = CardThreshold.gallery_rotation(name)
    %{id: name, degrees: row.degrees,
      signed_axis: row.signed_axis, inverse_error: row.post_inverse_residual,
      pockets: Enum.map(row.pockets, &Map.take(&1, [:ordinal, :center]))}
  end

result = %{
  executable: System.cmd("git", ["rev-parse", "HEAD"]) |> elem(0) |> String.trim(),
  ring: %{
    id: pipe.id,
    revision: pipe.source_hash,
    outer_radius: pipe.outer_radius,
    bore_radius: pipe.inner_radius,
    addresses: all,
    region_sources: eight.regions,
    ordinary: ordinary
  },
  fixed: %{
    post: world["fixed"]["post"],
    seated: office["seat"],
    eye: office["eye"],
    monitor_stock: office["monitor"],
    camera: reg.optics.invariant_camera,
    house_six: world["six"],
    prior_return: %{id: return.course_id, historical: return.historical_v7_points}
  },
  returned_course: %{
    id: course.id,
    version: course.version,
    segments: Enum.map(course.segments, &Map.take(&1, [:id, :label, :points, :first, :count, :yellow])),
    pin: course.pin
  },
  worldly_sources: %{
    world_bounds: world["eight"],
    measures: reg.measures,
    local_world: reg.world,
    rail: reg.vertical_rail.stations,
    observations: Computatorium.addresses(),
    native_ninth: reg.ninth_join,
    optics: reg.optics,
    structural_five: FurnishingSurface.fifth_projection("A"),
    steering_column: ProjectioningLaw.steering_column("A"),
    groundward: GroundwardUpstanding.plate("A").circle,
    cards: EncompassingCards.index(),
    rooming: rooms
  },
  native_pivot: Map.take(pivot, [
    :source, :charts, :expressions, :remainders, :ring_stock_trials, :return_arc,
    :fifth_available, :native_face_lock, :mounted_half, :effect
  ]),
  ribbon: %{
    offices: AtRestRibbonRegistration.offices(),
    crossing: AtRestRibbonRegistration.crossing("A"),
    emerging: %{source: emerging.source, letters: emerging.count, word: emerging.sit,
      charts: Map.new(emerging.charts, fn {key, data} ->
        {key, Map.take(data, [:u13, :four_i, :n18, :first_missing])}
      end)}
  }
}

File.write!(output, Jason.encode!(result))
