const measure = number => Number(number.toFixed(9)).toString()
const point = vector => "(" + vector.map(measure).join(", ") + ")"

export function renderZeroI(root, read, chart, observationingFive) {
  root.replaceChildren()
  if (!read) {
    root.textContent = "The same-occurrence Head and Tail source is unavailable."
    return
  }
  const {occurrence, offices, lexical} = read
  const signed = read.charts[chart]
  root.dataset.chart = chart
  root.dataset.phase = read.phase
  const names = document.createElement("ul")
  for (const row of offices) {
    const item = document.createElement("li")
    item.dataset.stringOffice = row.id
    const mark = document.createElement("strong")
    mark.textContent = row.glyph
    mark.setAttribute("aria-label", row.office)
    const endpoint = row.endpoint === undefined ? null : signed.endpoints?.[row.endpoint]
    const detail = row.id === "projectioning-crossing"
      ? " · " + signed.registered_plus.illumination + " · " + signed.registered_plus.first_missing
      : row.reference
        ? " · source office " + row.reference + (row.passage ? " · finite Ribbon Passageway" : "")
        : " · " + row.letter + " · Eye reference " + row.eye +
          (endpoint ? " · " + point(endpoint) : " · signed point held")
    item.append(mark, " · " + row.codepoint + " · " + row.office + detail)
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
  const filed = signed.filed_toes
  const surface = signed.purchasing_surface
  const structural = signed.structural_five
  const source = read.purchasing_surface
  const observationing = observationingFive?.surface
  const aperture = name => {
    const {phase, incidence} = signed.aperture_comparison[name]
    const detail = incidence ? " · t " + measure(incidence.parameter) + " · " + point(incidence.point) : ""
    return name + " ordered segment · " + phase + detail
  }
  report.textContent = [
    read.phase + " · " + occurrence.role + " · chart " + chart,
    "TURN " + occurrence.turn + " · TERM " + (occurrence.term ?? "held") +
      " · File " + (typeof file === "string" ? file : "held"),
    occurrence.road ? "Road " + occurrence.road : null,
    occurrence.screen ? "Same elected Screen " + occurrence.screen : null,
    signed.endpoint_source ? "Ordered endpoint source " + signed.endpoint_source : null,
    observationing ? [
      observationing.office + " · signed chart " + observationingFive.chart,
      observationing.source,
      "Receipt " + observationingFive.receipt + " · Screen " + observationingFive.receiver,
      "Registration " + observationingFive.registration + " · TERM " + observationingFive.term +
        " · Pathway " + observationingFive.pathway,
      ...observationingFive.targets.map(target => target.id + " " + point(target.point)),
      "Basis " + observationing.basis.map(point).join(" / ") +
        " · inverse " + observationing.inverse.toExponential(2),
      "Use the Purchasing Point control to regard a particular point through CENTER."
    ].join("\n") : null,
    structural ? "Structural FIVE · " + structural.source + " · ZERO " + point(structural.zero) +
      " · Table " + point(structural.table) + " · signed offset " + point(structural.offset) +
      " · point " + point(structural.point) : null,
    source && surface ? [
      "Prepared owner-local FOUR Purchasing Surfacing · " + (source.phase?.office ?? source.phase),
      "Source " + source.source + " · Course " + source.course,
      "File " + source.file + " · TERM " + source.term + " · TURN " + source.turn + " · Road " + source.road,
      "Harbor registration " + source.registration + " · Screen " + source.screen,
      source.receipt ? "Existing FIVE receipt " + source.receipt + " · grant " + source.grant : null,
      source.five_mounting ? "FIVE mounting · " + source.five_mounting.phase +
        " · " + source.five_mounting.first_missing : null,
      source.five_mounting?.seat ? "Authenticated Seat occurrence " + source.five_mounting.seat.occasion +
        " · " + point(source.five_mounting.seat.signed) +
        " · Seat to Observationing CENTER " + point(source.five_mounting.seat.to_observationing_center) : null,
      source.five_mounting?.material_contract ?
        "Same B58 material evidence · " + source.five_mounting.material_contract.requirements.map(item => item.evidence).join(" / ") : null,
      "Own HERE " + point(surface.here) + " · CENTER " + point(surface.center),
      "Ordered corners " + surface.corners.map(point).join(" → "),
      "FROM " + surface.from_edge.map(point).join(" → ") + " · TOWARD " + surface.toward_edge.map(point).join(" → "),
      "Transverse course " + surface.transverse_course.map(point).join(" → "),
      "Tangent / transverse / normal " + [surface.tangent, surface.transverse, surface.normal].map(point).join(" / "),
      "Signed Bearing " + measure(surface.bearing) + "° · HERE to CENTER " + point(surface.here_to_center),
      "Prepared FOUR finite comparison · " + surface.segment_comparison.phase
    ].filter(Boolean).join("\n") : "Prepared owner-local FOUR source unavailable in this read.",
    "I11 .40–.44 · U13 .48–.52 · I16 .60–.64",
    "Normalized start midpoint " + measure(lexical.boundary_midpoint) + " · center midpoint " +
      measure(lexical.center_midpoint) + " · difference " + measure(lexical.normalized_difference),
    "Same-occurrence four signed Toes and U13 residuals held.",
    filed.phase,
    ...filed.ordered.map(toe => toe.letter + " · " + toe.office + " · " + toe.source +
      " · address " + measure(toe.address) + " · " + point(toe.point) +
      " · basis " + toe.basis.map(point).join(" / ")),
    filed.u.letter + " · " + filed.u.source + " · " + point(filed.u.point) +
      " · basis " + filed.u.basis.map(point).join(" / "),
    ...[["T1 − U13", "t1_u13"], ["L2 − U13", "l2_u13"], ["L2 − T1", "l2_t1"]].map(([label, key]) => {
      const residual = filed.residuals[key]
      return label + " · " + point(residual.vector) + " · distance " + measure(residual.distance)
    }),
    "Filed comparison chart inverse " + filed.inverse_residual.toExponential(2),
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
    aperture("near"),
    aperture("far"),
    "Same-occurrence Bar receiver and Crossing LOCK held.",
    read.first_missing,
    read.aperture_hold
  ].filter(Boolean).join("\n")
  root.append(names,report)
}
