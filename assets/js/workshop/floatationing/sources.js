import {add, dot, scale, subtract} from "./renderer.js"

const mean = points => [0, 1, 2].map(axis => points.reduce((sum, p) => sum + p[axis], 0) / points.length)

export function coordinate(value) {
  return Array.isArray(value)
    ? value.map(n => coordinate(n)).join(", ")
    : Number.isFinite(value) ? String(Number(value.toFixed(4))) : String(value)
}

export function address(world, indices) {
  if (!indices.every(i => Number.isInteger(i) && i >= 0 && i <= 7)) return null
  return {
    id: "EIGHT/" + indices.join("/"),
    point: world.eight.bounds[0].map((low, i) => low + indices[i] + .5),
    fields: [["Scope", "Indexed reference CUBICAL"], ["Stock", "Address resolves independently of visible material"]],
  }
}

function signedSection(section) {
  const {id, center, u, v, normal, corners, quadrants} = section
  const inverse = points => points.map(point => {
    const offset = subtract(point, center)
    const coords = [dot(offset, u), dot(offset, v), dot(offset, normal)]
    const rebuilt = [u, v, normal].reduce((at, axis, i) => add(at, scale(axis, coords[i])), center)
    return {point, coords, residual: Math.hypot(...subtract(point, rebuilt))}
  })
  const cornerChecks = inverse(corners)
  const quadrantChecks = inverse(quadrants.map(q => q.center))
  return {id, label: id.replace("section:", "") + " · S1–S4", point: center,
    fields: [["Signed U / V", [u, v]], ["Signed normal", normal],
      ["Ordered addresses", quadrants.map(q => q.id).join(" → ")],
      ["Vertex order", "SW → SE → NE → NW"], ["Inverse residual", Math.max(...[...cornerChecks, ...quadrantChecks].map(p => p.residual))],
      ["Constitutional office", "Unappointed"]],
    raw: {...section, frame: {origin: center, u, v, normal}, cornerChecks, quadrantChecks}}
}

export function registry(world) {
  const rail = world.rail.samples
  const {comparison, regions, low_margin, high_margin} = world.seventh
  const {flat, longhouse, wall, post, zero_one} = world.fixed
  const group = (name, entries) => ({name, entries})
  return {
    a: [
      group("World source", [
        {id: "snail:coil", label: "Native coil & omissions", path: world.shell.coil.paths[0],
          fields: [["Omitted phase cells", "16–31 and 48–55 of 64"], ["Coil minimum Y", world.shell.ground_crossings.coil_min_y],
            ["Shell minimum Y", world.shell.ground_crossings.stock_min_y]], raw: world.shell.coil},
        {id: "cab-post/zero", label: "Ground / ZERO", point: zero_one[0], path: zero_one,
          fields: [["Source", "ZERO → axle foot → ONE"], ["Inscriptioning", "ZERO · source-addressed reference pointer"],
            ["Boundary", "Groundward datum retains its office in local and whole-body Regarding"]], raw: zero_one},
        {id: "rail/000-040", label: "RAIL LINE · 000–040", path: rail.slice(0, 41).map(s => s.point),
          fields: [["Developed prefix", rail[40].distance], ["Full course · 169 samples", rail.at(-1).distance]], raw: rail},
        {id: world.sail.id, label: "Sail Cloth · four purchases",
          fields: [["Registration", "Independent Sounding Cup Sail Cloth trial"], ["PITTONING", "Four cloth purchases retain separate offices"]],
          paths: world.sail.mesh.paths, faces: world.sail.mesh.faces, raw: world.sail},
      ]),
      group("EIGHTH facets", world.facets.map(f => ({
        id: f.id, label: `EIGHTH facet · ${f.stations.join("→")} / ${f.sectors.join("→")}`,
        point: mean(f.face), face: f.face,
        fields: [["Native material source", f.material],
          ["Active origin · face centroid", f.frame.origin], ["Active U", f.frame.u], ["Active V", f.frame.v],
          ["Active normal · pipe-local outward", f.frame.normal],
          ["Original origin · first corner", f.original.frame.origin], ["Original U", f.original.frame.u],
          ["Original V", f.original.frame.v], ["Original normal · pipe-local inward", f.original.frame.normal],
          ["Embodied correspondence THROUGH the poses", world.facet_registration.embodied_correspondence],
          ["Segmentationing appointment", world.segmentationing_material]], raw: f,
      }))),
      group("Bunting source chart", [
        {id: "bunting/ordered", label: "Bunting · all 25 letters", chart: true,
          fields: [["Groups", "THE / PUBLIC / SITUATION / MACHINE"], ["Source", world.bunting.curvature.version],
            ["Mounting", "World correspondence YELLOW"]], raw: world.bunting},
        {id: "bunting/return", label: "Bunting · N18→M19 RETURN", chart: true, letters: [18, 19],
          fields: [["Curve", "Directed RETURN / twist handedness YELLOW"]], raw: {
            stations: world.bunting.stations.slice(17, 19), curvature: world.bunting.curvature.letters.slice(17, 19),
          }},
        ...world.bunting.stations.map((s, i) => ({
          id: s.id, label: `${s.letter}${s.index}${s.index === 13 ? " · EIGHT UPWARD" : ""}`,
          chart: true, letters: [s.index], fields: [["Steeling source point", s.point], ["Group", s.group]],
          raw: {station: s, curvature: world.bunting.curvature.letters[i]},
        })),
      ]),
      group("RAIL LINE addresses", rail.map(r => ({
        id: r.id, label: r.id.split("/")[1], point: r.point,
        fields: [["Signed tangent", r.tangent], ["Course-local UP", r.up], ["Developed extent", r.distance]], raw: r,
      }))),
    ],
    b: [
      group("Rest and accommodation", [
        {id: "room:SIX", label: "Rigid SIX · six-extent edge", path: world.six.edges[0],
          fields: [["Minimum", world.six.bounds[0]], ["Maximum", world.six.bounds[1]], ["Edge length", 6],
            ["Volume", "216 cubic extents"]], raw: world.six},
        ...regions.map((r, i) => ({
          id: r.id, label: i ? "Native VIII · station 28→32" : "Native VII · station 24→28", path: r.points,
          fields: [["Common station 28", regions[1].points[0]], ["Within rigid SIX", r.within_six ? "Yes" : "No"]], raw: r,
        })),
        {id: "seventh:trial-band", label: "Reserved accommodation · trial",
          fields: [["Low X/Y/Z margins", low_margin], ["High X/Y/Z margins", high_margin],
            ["Groundward margin", "0 extent"], ["Earlier SIXTH target", world.seventh.historical_sixth_target]],
          raw: world.seventh},
        {id: comparison.id, label: "Detached SIX · signed translation",
          fields: [["ΔX / ΔY / ΔZ", comparison.offset], ["Inverse", comparison.inverse],
            ["−X / +X clearances", comparison.compared_clearances], ["First contact", comparison.first_contact]], raw: comparison},
      ]),
      group("Fixed source references", [
        {id: "fixed:post", label: "Fixed Post", path: post, fields: [["Foot", post[0]], ["Top", post[1]]], raw: post},
        ...world.stock.filter(p => ["cb:zero", "cb:pivot-one", "cb:square-axle"].includes(p.id)).map(p => ({
          id: p.id, label: p.label, point: mean(p.faces[0]), fields: [["Native revision", p.hash.slice(0, 12)]], raw: p,
        })),
        {id: wall.id, label: "Projectioning Wall · axle rear", face: wall.points,
          fields: [["Signed normal", wall.normal], ["Finite stock face", "0.12 × 0.94"]], raw: wall},
      ]),
    ],
    c: [
      group("Constitutional Square offices", world.squares.map(s => ({
        id: s.id, label: s.name, fields: [["Office", s.office], ["Section appointment", "YELLOW"],
          ...(s.stages.length ? [["Relation", s.stages.join(" · ")]] : [])], raw: s,
      }))),
      group("Geometric sections", world.sections.map(signedSection)),
      group("WEDGING · source faces", world.wedges.map(w => ({
        id: w.id, label: w.material.endsWith("A") ? "WEDGING · A" : "WEDGING · B", point: mean(w.face),
        path: w.edge, face: w.face,
        fields: [["Signed bearing", w.bearing], ["Receiving face", w.receiving], ["Receiving point", w.receiving_point],
          ["Signed height above Ground", w.signed_endpoint_offset], ["Square appointment", "YELLOW"]], raw: w,
      }))),
      group("Signed datums", [
        {id: "reference:flat", label: "Flat · signed ±3 extents", point: flat.wall, path: flat.endpoints,
          fields: [["Wall origin", flat.wall], ["Signed distances", flat.signed_distance], ["Receiving face", "YELLOW"]], raw: flat},
        {id: "reference:longhouse", label: "LONGHOUSE · 1.50 extents", point: longhouse.endpoint,
          path: [longhouse.origin, longhouse.endpoint], fields: [["Directed distance", "1.50"], ["Origin", longhouse.origin],
            ["Receiving face", "YELLOW"]], raw: longhouse},
      ]),
    ],
  }
}
