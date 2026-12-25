const measure = number => Number(number.toFixed(9)).toString()
const point = vector => "(" + vector.map(measure).join(", ") + ")"

export function renderZeroI(root, read, chart) {
  root.replaceChildren()
  if (!read) {
    root.textContent = "The same-occurrence 0–I source is unavailable."
    return
  }
  const {occurrence, offices, lexical} = read
  const signed = read.charts[chart]
  root.dataset.chart = chart
  root.dataset.phase = read.phase
  const names = document.createElement("ul")
  for (const [index,row] of offices.entries()) {
    const item = document.createElement("li")
    const mark = document.createElement("strong")
    mark.style.color = "#ff645c"
    mark.textContent = row.glyph
    item.append(mark, " · " + row.office + " · " + row.letter + " · Eye reference " + row.eye +
      (signed.endpoints ? " · " + point(signed.endpoints[index]) : " · signed point held"))
    names.append(item)
  }

  const report = document.createElement("pre")
  report.style.cssText = "white-space:pre-wrap;overflow-wrap:anywhere"
  const file = occurrence.file?.id ?? occurrence.file?.file?.id ?? occurrence.file
  const crossing = signed.crossing
  const endpoints = crossing ? ["working", "registered"].flatMap(kind => {
    const bar = crossing[kind]
    return [
      kind + " Bar · " + bar.source + " · " + bar.endpoints.map(point).join(" → "),
      ...["head","tail"].map(office => {
        const hit = bar[office]
        return hit ? office + " · parameter " + measure(hit.parameter) + " · " +
          (hit.within_extent ? "within finite extent" : "outside finite extent") +
          " · closest " + point(hit.closest) + " · residual " + measure(hit.residual) : office + " · finite comparison held"
      })
    ]
  }) : []
  report.textContent = [
    read.phase + " · " + occurrence.role + " · chart " + chart,
    "TURN " + occurrence.turn + " · TERM " + (occurrence.term ?? "held") +
      " · File " + (typeof file === "string" ? file : "held"),
    occurrence.road ? "Road " + occurrence.road : null,
    occurrence.screen ? "Same elected Screen " + occurrence.screen : null,
    signed.endpoint_source ? "Ordered endpoint source " + signed.endpoint_source : null,
    "I11 .40–.44 · U13 .48–.52 · I16 .60–.64",
    "Normalized start midpoint " + measure(lexical.boundary_midpoint) + " · center midpoint " +
      measure(lexical.center_midpoint) + " · difference " + measure(lexical.normalized_difference),
    "Four separately signed Toes and U13 residuals held.",
    ...endpoints,
    crossing ? "Registered minus working Bar midpoint " + point(crossing.midpoint_delta) +
      " · distance " + measure(crossing.midpoint_distance) : null,
    signed.reciprocal ? "Reciprocal endpoint order " + signed.reciprocal.map(point).join(" → ") : null,
    signed.endpoint_displacement ? "Signed endpoint displacement " + point(signed.endpoint_displacement) +
      " · chord " + measure(signed.endpoint_separation) +
      (signed.endpoint_separation < 1e-9 ? " · coincident at comparison tolerance; no directed line" : "") : null,
    read.aperture_source,
    "Near ordered boundary " + signed.near.map(point).join(" → "),
    "Near tangent / transverse / normal " + Object.values(signed.near_frame).map(point).join(" / "),
    "Far ordered boundary " + signed.far.map(point).join(" → "),
    "Far tangent / transverse / normal " + Object.values(signed.far_frame).map(point).join(" / "),
    "Near-to-Far axial separation " + measure(read.aperture_separation) +
      " · chart inverse " + signed.inverse_residual.toExponential(2),
    "Bar receiver and LOCK receipt held.",
    read.first_missing,
    read.aperture_hold
  ].filter(Boolean).join("\n")
  root.append(names,report)
}
