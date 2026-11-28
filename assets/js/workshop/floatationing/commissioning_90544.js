import {look, onward} from "./renderer.js"

const clear = "Clear · finite zero-gauge sample"
const hit = value => value?.id ?? clear
const facetId = "cb:yt-pipe/outer/28-29/2-3"
const digestScope = "Rigid SIX, fixed Post, ZERO→ONE and inherited held String"

export const comparisonLabels = {
  "EIGHTH/Groundward": "Groundward",
  "EIGHTH/UPSTANDING": "UPSTANDING",
  "EIGHTH/reciprocal": "Opposed facet bearing",
}

export function comparisonRecords(c) {
  return [
    {id: "90544:Post/EIGHTH", label: "Post THROUGH EIGHTH · candidate", path: c.post.through_EIGHTH_candidate,
      fields: [["Office", "Extension of fixed Post · mounting YELLOW"]], raw: c.post},
    {id: "90544:EIGHTH/ZERO", label: "EIGHTH TOWARD ZERO · reference", path: c.post.EIGHTH_toward_ZERO_reference,
      fields: [["Horizontal miss of fixed axis", c.post.horizontal_post_axis_miss]], raw: c.post},
    ...[...c.gallery, ...c.planes, c.next_square].map(part => ({
      id: part.id, label: part.id, point: part.origin,
      raw: {...part, frame: {origin: part.origin, u: part.u, v: part.v, normal: part.n}},
      fields: [["Material or reference", "Addressed comparison · mounting YELLOW"],
        ["Original witness", part.source], ["Signed U / V", [part.u, part.v]],
        ["Comparison plane normal", part.n], ["Half-spans", part.half_spans],
        ...(part.face_on_eye ? [["FROM TWO", hit(part.REGARDING_from_TWO)],
          ["Face-on finite probe", hit(part.face_on_first_opaque)], ["Scope", part.finite_clearance_scope]] : [])],
    })),
    ...c.standings.filter(s => s.id in comparisonLabels).map(s => ({
      id: s.id, label: comparisonLabels[s.id], point: s.target, raw: s,
    })),
    ...c.seams.map(s => ({
      id: s.id, label: `Native ribbon seam /${s.index}`, point: s.point, raw: s,
      fields: [["Source", s.source], ["Arriving material face", s.arriving.id],
        ["Departing material face", s.departing.id], ["Signed course tangent", s.tangent],
        ["Arriving / departing normals", [s.arriving.normal, s.departing.normal]],
        ["Cross-section", s.arriving.section], ["Scope", s.qualification]],
    })),
    ...c.lighting.Bug_purchases.map(b => ({
      id: b.id, label: `Bug · ${b.rail.split("/").at(-1)}`, point: b.position, raw: b,
      fields: [["Source RAIL LINE", b.rail], ["Signed course tangent", b.direction],
        ["Light first hit", hit(b.lit_first_blocker)], ["Eye first hit", hit(b.view_first_blocker)],
        ["Native default", "ONE"], ["Footing", "YELLOW · no fitted Footing or LEAN law"]],
    })),
  ]
}

export function navAt(c, courseIndex, index, direction) {
  const course = c.NAV[courseIndex]
  const node = course.nodes[index], pose = course.regarding_poses[index]
  const progress = course.segments.slice(0, index).reduce((sum, segment) => sum + segment.length, 0)
  return {course: courseIndex, index, direction, progress, node, pose,
    camera: pose.first_opaque ? null : look(pose.eye, pose.target, 1.45)}
}

export function comparisonReadback(world, v) {
  const c = world.commissioning, fields = []
  const evidence = {frozen: {digest: c.frozen_pose.digest, native_state_transition: c.frozen_pose.native_state_transition}}
  if (v.section === "td") {
    const roof = c.roof[v.body === "lower" ? 1 : 0]
    fields.push(["TD · retained half", "X ≥ 4.50 · from −X"],
      ["Inherited opaque face sections", c.section.finite_sections.length],
      ["Section topology", "12 traversing sections. Two Table faces meet the plane along a retained edge."],
      ["Inherited section addresses", c.section.finite_sections.map(s => s.face).join(" · ")],
      ["Candidate sections", `${c.outer_stock_section.length} rear stock sections. Sweep cuts are marked separately in the Square.`],
      ["Source mask", "Inherited opaque shell, native stock and YT pipe. Glass is a separate pass. Candidate stock retains separate IDs."],
      ["Roof gauge", roof.panel_gauge], ["Cut / omission", "Cut edges are drawn. Open front, occluded stock and unfitted joins retain separate offices."])
    evidence.section = {...c.section, candidate_wall_sections: c.outer_stock_section, roof: roof.id}
  } else if (v.body && v.increment === "a" && !v.standing && !v.nav && !v.light && !v.gallery && !v.seam && !v.flat) {
    const roof = c.roof[v.body === "lower" ? 1 : 0]
    fields.push(["Body stock", c.outer_stock.map(part => part.id).join(" · ")],
      ["Candidate wall gauge", ".06 extent each"], ["Upper stock", `${roof.id} · .04 backing`],
      ["Open / unfurnished", "Front open. Backing retained. Wall and sweep joints unfitted."],
      ["Native omissions", c.section.omissions.join(" · ")])
  }
  if (v.flat) {
    fields.push(["Flat disclosure", v.flat === "volume" ? "CUBICAL through explicit cb:monitor cutaway" : "PRETEND Flat · monitor retained"],
      ["Actual monitor stock", "cb:monitor"], ["Inner aperture", [world.cab.aperture.x, world.cab.aperture.y, world.cab.aperture.z]],
      ["Cabinet-side stock", world.cab.panels.map(part => part.id).join(" · ")],
      ["Distinct Plane", "Flat is a receiving reference. Registered CAB cutaway has its own mask."],
      ["EIGHTH seam / prongs", "Native EIGHTH material, separate Flat office. Prong fit and through-optics YELLOW."])
    evidence.flat = {monitor: "cb:monitor", cab_panels: world.cab.panels.map(p => p.id),
      flat: c.gallery[2], bound: world.eight.bounds, omission: v.flat === "volume" ? world.cab.cutaway_mask : []}
  }
  if (v.partition) {
    const indexAxis = v.partition === "X" ? 0 : 2
    const indices = v.selected?.id.startsWith("EIGHT/") && v.selected.id.split("/").slice(1).map(Number)
    fields.push(["EIGHT partition candidate", v.partition === "X" ? "X = 4.50" : "Z = −2.50"],
      ["Admitted addresses", "256 + 256 · indexed comparison, no compartments"],
      ["Partition standing", indices ? (indices[indexAxis] < 4 ? "negative side" : "positive side") : "Pick an EIGHT address"],
      ["Constitutional assignment", "YELLOW"])
    evidence.partition = {...c.standing_partition, axis: v.partition}
  }
  if (v.rotation) {
    const pose = c.roundabout[(v.rotation.order === "THERE–HERE" ? 9 : 0) + v.rotation.index]
    fields.push(["Reciprocal Post order", v.rotation.order], ["Signed bearing about +Y", pose.angle_about_plus_Y],
      ["Fixed pivot", pose.anchor], ["Endpoint and basis", "Source-sampled rotation · fitted axis YELLOW"])
    evidence.rotation = pose
  }
  if (v.standing) {
    const pose = c.standings.find(s => s.id === v.standing)
    fields.push(["Registered EIGHTH bearing", v.standing], ["Eye", pose.eye], ["Target", pose.target],
      ["First opaque stock", hit(pose.first_opaque)], ["Ordered crossed cells", pose.cells.map(cell => cell[1])],
      ["Face normal / Regarding", "Pipe-local frame and signed eye bearing remain independent"],
      ["Shell outward / Inscriptioning", "Separate shell boundary and tangent reading axes · embodied correspondence YELLOW"])
    evidence.standing = {...pose, facet: facetId}
  }
  if (v.gallery) {
    fields.push(["Signed transverse chord", "45° about signed shared +X · finite LONGHOUSE and ROUNDABOUT intersections"],
      ["Chord first opaque stock", hit(c.transverse.first_opaque)],
      ["ROUNDABOUT inscription", "YELLOW · unset"], ["NEXT Square", "Detached HERE / THERE reference · prospective only"])
    evidence.gallery = {transverse: c.transverse, plane_intersections: c.plane_intersections, prospective_square: c.next_square}
  }
  if (v.seam) {
    const seam = c.seams.find(s => s.id === v.seam)
    fields.push(["Seam-relative Regarding", v.seamBearing === "aft" ? "Aft view THROUGH arriving material" : "Foreview ALONG THROUGH departing material"],
      ["Seam custody", `${c.seams.length} addressed finite source ribbon pairs · enclosing Caterpillar Tunnel registration YELLOW`])
    evidence.seam = seam
  }
  if (v.light) {
    const data = c.lighting
    const beam = data.beams.find(entry => entry.id === v.light)
    const ray = beam.rays[v.lightRay]
    const lit = data.facet_comparisons.filter(r => r.emitter === beam.id.slice(0, beam.id.lastIndexOf("/")) && !r.first_opaque)
    const readable = data.visibility.filter(r => r.pose === (v.standing ?? "EIGHTH/Groundward") &&
      r.view_cone_member && !r.view_blocker)
    const overlap = data.visibility.filter(r => r.same_flat_patch)
    fields.push(["TF · finite Flat receiver", `${beam.received}/${beam.rays.length} rays reach the receiver`],
      ["Named omission", beam.id.endsWith("/cutaway") ? "cb:monitor · explicit view mask" : "None · retained stock"],
      ["Ray", `${v.lightRay + 1}/${beam.rays.length} · ${ray.order.join(", ")}`],
      ["Ray first opaque stock", hit(ray.first_opaque)], ["Transparent Glass before stop", ray.Glass?.id ?? "No crossing"],
      ["Ordered crossed CUBICALS", ray.cells.map(cell => cell[1])],
      ["Lit EIGHTH facets · emitter control", lit.length],
      ["Regardable EIGHTH facets · registered eye", readable.length],
      ["No common receiving patch", `${overlap.length} sampled intersections`])
    evidence.lighting = {beam, selectedRay: ray, lit_facets: lit, regardable_facets: readable,
      same_flat_patch: overlap, receiver: data.emitter_and_receiver}
  }
  if (v.nav) {
    const nav = v.nav, course = c.NAV[nav.course]
    fields.push(["NAV-STEPPING COB · read-only", course.id], ["Source station", nav.node.source],
      ["Target and indexed CUBICAL", [nav.node.point, nav.node.address]], ["Signed progress", [nav.progress, nav.direction]],
      ["Five eye probes", `${course.regarding_poses.filter(p => p.first_opaque).length} blocked / 5 · declared native stock`],
      ["Probe first opaque stock", hit(nav.pose.first_opaque)],
      ["Regarding", nav.camera ? "Source-sampled eye · finite zero-gauge comparison" : "Retained exterior eye · attempted course probe stops on stock"],
      ["Frozen operationing pose", c.frozen_pose.digest],
      ["Retained material standing", digestScope],
      ["Prospective office", "STAGING FOR STANDING remains held in the source witness"],
      ["Consequential RE-STEP", "No transition or new receipt"])
    const chord = onward(course, nav.index, nav.direction)
    if (chord) fields.push(["ONWARD · signed course chord", [chord.target, chord.tangent]])
    evidence.nav = {...nav, onward: chord}
  }
  return {fields, evidence}
}
