alias PublicSituationMachineTurnZero.Architecture.{CardRelationings, Computatorium, InscriptionResolution, ProjectioningManifold}
alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon
rail = Enum.at(Computatorium.vertical_rail().stations, 3)
reg = ProjectioningManifold.reliable()
seam = reg["seam"]
middle = reg["guide"]["origin"]
here = reg["here"]["center"]
chart_pair = fn point ->
  b = CardRelationings.point(point, "B")
  a = CardRelationings.native_point(b, "B")
  %{a: point, b: b, inverse_residual: MaterialRibbon.norm(MaterialRibbon.sub(point, a))}
end
[glyph_one | _] = cages = InscriptionResolution.curved_cages()
glyph_n = Enum.at(cages, 17)
glyph_m = Enum.at(cages, 18)
frame_read = fn item ->
  [t, u, n] = item["native"]["glyph"]["basis"]
  %{id: item["id"], interval: item["interval"],
    handedness: MaterialRibbon.dot(MaterialRibbon.cross(t, u), n),
    transverse_dot: MaterialRibbon.dot(t, u)}
end
report = %{
  rail_three: rail,
  rail_chart: chart_pair.(rail.point),
  here: chart_pair.(here),
  seam_middle: chart_pair.(middle),
  seam_endpoints: Enum.map(seam, chart_pair),
  here_to_seam: MaterialRibbon.norm(MaterialRibbon.sub(here, middle)),
  rail_to_seam: MaterialRibbon.norm(MaterialRibbon.sub(rail.point, middle)),
  rail_to_here: MaterialRibbon.norm(MaterialRibbon.sub(rail.point, here)),
  cages: length(cages),
  examples: Enum.map([glyph_one, glyph_n, glyph_m], frame_read)
}
IO.puts(Jason.encode!(report, pretty: true))
