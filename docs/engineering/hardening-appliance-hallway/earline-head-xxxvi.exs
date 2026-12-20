# Native 308797dc. mix run --no-start --no-compile THIS_FILE > export.json
alias PublicSituationMachineTurnZero.Architecture.{HelicalNext, FurnishingSurface,
  ProjectioningManifold, UpstandingRegarding, CardRelationings}
alias PublicSituationMachineTurnZero.Workshop.GeometryExploration, as: Workshop
h = HelicalNext.reference()
refs = Workshop.references() |> Map.new(&{&1.id, &1.points})
%{reason: :occupied_common_aperture_contact} = Workshop.interference(Workshop.coil(1), Workshop.coil(2))
for s <- h.stations, side <- ["A","B"] do
  p = CardRelationings.point(s.point,side)
  true = Enum.zip_with(s.point,CardRelationings.native_point(p,side),&Kernel.-/2)
    |> Enum.all?(&(abs(&1)<1.0e-9))
end
IO.puts(Jason.encode!(%{
  reliable: ProjectioningManifold.reliable(),
  there: UpstandingRegarding.prepared() |> Map.drop(["ninth"]),
  pair: FurnishingSurface.geometry(2) |> Map.take([:lower,:upper,:pivot_lower,:pivot_upper,:pivot,:seam_center,:wall]),
  references: Map.take(refs, ["HERE","NEXT","human-circle"]),
  helix: Map.take(h,[:eye,:seat,:stations,:ground_to_seam,:next_pitch,:opening,:groundward]),
  placed: Enum.map(h.roundabout.spatial,& &1.a),
  pitchB: HelicalNext.regarding(h,"B").next_pitch
}))
