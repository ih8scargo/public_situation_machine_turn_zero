export const near = 0.035
export const far = 80

export const add = (a, b) => a.map((n, i) => n + b[i])
export const subtract = (a, b) => a.map((n, i) => n - b[i])
export const scale = (a, f) => a.map(n => n * f)
export const dot = (a, b) => a.reduce((sum, n, i) => sum + n * b[i], 0)
export const cross = ([a, b, c], [x, y, z]) => [b * z - c * y, c * x - a * z, a * y - b * x]
export const unit = a => scale(a, 1 / (Math.hypot(...a) || 1))

export function onward(course, index, direction) {
  const at = course.nodes[index]
  const adjacent = course.nodes[index + (direction === "reciprocal" ? -1 : 1)]
  return adjacent ? {origin: at.point, target: adjacent.source, tangent: unit(subtract(adjacent.point, at.point))} : null
}

export function look(eye, target, lens = 2.05) {
  const forward = unit(subtract(target, eye))
  const right = unit(cross(forward, Math.abs(forward[1]) > .999 ? [0, 0, 1] : [0, 1, 0]))
  return {eye, forward, right, up: cross(right, forward), lens}
}

export function frame(world, state, aspect) {
  if (state.lock) {
    const {eye, forward, right, up, lens} = state.lock
    return {eye: add(eye, scale(forward, state.travel)), forward, right, up, lens, aspect}
  }
  if (state.camera) return {...state.camera, aspect}
  const orbit = add(world.inspection.axis.origin, [0, 3, 0])
  const target = [4.5, 3.4, -2.5]
  const close = ["cab", "approach"].includes(state.bearing)
  const eye = close
    ? world.cab[state.bearing === "cab" ? "eye" : "approach_eye"]
    : add(orbit, scale([
      Math.sin(state.yaw) * Math.cos(state.pitch),
      Math.sin(state.pitch),
      Math.cos(state.yaw) * Math.cos(state.pitch),
    ], 18))
  const forward = close
    ? unit(subtract(state.cabCase === "horizontal" ? world.cab.beam.horizontal.aim : world.cab.target, eye))
    : unit(subtract(target, eye))
  const right = unit(cross(forward, [0, 1, 0]))
  const up = cross(right, forward)
  const lens = close ? 1.28 : 2.05
  return {eye, forward, right, up, lens, aspect}
}

export function projection(point, camera, width, height) {
  const offset = subtract(point, camera.eye)
  const depth = dot(offset, camera.forward)
  const divisor = Math.max(near, Math.abs(depth))
  const x = dot(offset, camera.right) * camera.lens / (divisor * camera.aspect)
  const y = dot(offset, camera.up) * camera.lens / divisor
  return {x: (x + 1) * width / 2, y: (1 - y) * height / 2, depth}
}

export function project(point, camera, width, height) {
  const p = projection(point, camera, width, height)
  return p.depth > near && p.x >= 0 && p.x <= width && p.y >= 0 && p.y <= height ? [p.x, p.y] : null
}

export function sectionPlane(state) {
  if (state.dimension?.section) return state.dimension.section
  if (state.section === "td") return [-1, 0, 0, -4.50]
  if (state.section === "slice") return [0, 0, 1, -1.65]
  return [0, 0, 0, 1]
}

export const sectionDistance = (point, plane) => dot(point, plane) - plane[3]

const vertex = `
attribute vec3 aPoint;
attribute vec4 aColor;
attribute float aClip;
uniform vec3 uEye, uRight, uUp, uForward;
uniform vec2 uLens, uDepth;
varying vec4 color;
varying vec4 section;
void main() {
  vec3 offset = aPoint - uEye;
  float d = dot(offset, uForward);
  gl_Position = vec4(dot(offset, uRight) * uLens.x, dot(offset, uUp) * uLens.y,
                     uDepth.x * d - uDepth.y, d);
  color = aColor;
  section = vec4(aPoint, aClip);
}`

const fragment = `
precision highp float;
uniform vec4 uSection;
uniform sampler2D uFlat;
varying vec4 color;
varying vec4 section;
void main() {
  if (section.w > 0.5 && dot(section.xyz, uSection.xyz) > uSection.w + 0.0000001) discard;
  gl_FragColor = color.a < 0.0 ? texture2D(uFlat, color.xy) : color;
}`

function shader(gl, type, source) {
  const result = gl.createShader(type)
  gl.shaderSource(result, source)
  gl.compileShader(result)
  if (!gl.getShaderParameter(result, gl.COMPILE_STATUS)) throw new Error(gl.getShaderInfoLog(result))
  return result
}

const colors = {
  ground: [.085, .128, .149, 1],
  grid: [.16, .235, .253, 1],
  enclosure: [.116, .187, .224, 1],
  enclosureEdge: [.32, .48, .52, 1],
  room: [.47, .73, .74, 1],
  native: [.66, .43, .29, 1],
  coil: [.94, .72, .40, 1],
  post: [.89, .89, .76, 1],
  rail: [.97, .80, .53, 1],
  trial: [.42, .58, .69, 1],
  band: [.36, .49, .60, 1],
  glass: [.40, .81, .86, .22],
  wedge: [.82, .47, .29, 1],
  selected: [.99, .87, .63, 1],
  shell: [.45, .34, .27, 1],
  roof: [.63, .45, .31, 1],
  cut: [.93, .68, .38, 1],
  light: [.98, .82, .38, 1],
  comparison: [.27, .63, .64, .33],
  block: [1, .50, .38, 1],
}

const sun = unit([-.5, 1, .8])

function polyline(target, points, tint, clip = false) {
  for (let i = 1; i < points.length; i++) {
    target.push(...points[i - 1], ...tint, +clip, ...points[i], ...tint, +clip)
  }
}

function polygon(target, points, tint, clip = false, source = null) {
  if (points.length < 3) return
  if (source) target.surfaces.push({...source, face: points, clip})
  const normal = unit(cross(subtract(points[1], points[0]), subtract(points[2], points[0])))
  const light = .58 + .42 * Math.abs(dot(sun, normal))
  const color = tint.map((n, i) => i === 3 ? n : n * light)
  for (let i = 2; i < points.length; i++) {
    for (const point of [points[0], points[i - 1], points[i]]) target.push(...point, ...color, +clip)
  }
}

function edges(result, paths, color, clip = false) {
  paths.forEach(path => polyline(result, path, color, clip))
}

function outline(points) {
  return [...points, points[0]]
}

function rects([[x, y, z], [X, Y, Z]]) {
  return [
    [[x, y, z], [X, y, z], [X, y, Z], [x, y, Z]],
    [[x, y, z], [x, Y, z], [X, Y, z], [X, y, z]],
    [[x, y, z], [x, y, Z], [x, Y, Z], [x, Y, z]],
    [[X, y, z], [X, Y, z], [X, Y, Z], [X, y, Z]],
    [[x, Y, z], [x, Y, Z], [X, Y, Z], [X, Y, z]],
    [[x, y, Z], [X, y, Z], [X, Y, Z], [x, Y, Z]],
  ]
}

function marker(lines, center, radius, color, clip = false) {
  const [x, y, z] = center
  for (const axis of [[radius, 0, 0], [0, radius, 0], [0, 0, radius]]) {
    polyline(lines, [subtract([x, y, z], axis), add([x, y, z], axis)], color, clip)
  }
}

function addStock(target, part, color, clip = true) {
  part.faces.forEach((face, i) => polygon(target, face, color, clip, {
    id: `${part.id}/face/${i}`, label: part.label ?? part.id,
    revision: part.hash, transparent: part.transparent,
  }))
}

function planeEdge(face, plane) {
  const points = []
  const put = point => {
    if (points.every(p => Math.hypot(...subtract(p, point)) > 1e-7)) points.push(point)
  }
  face.forEach((point, index) => {
    const next = face[(index + 1) % face.length]
    const a = sectionDistance(point, plane), b = sectionDistance(next, plane)
    if (Math.abs(a) < 1e-7) put(point)
    if (a * b < -1e-14) put(add(point, scale(subtract(next, point), a / (a - b))))
  })
  return points
}

function body(world, state, parts) {
  const c = world.commissioning
  const {solid, lines, paths} = parts
  const roof = c.roof[state.body === "lower" ? 1 : 0]
  const section = state.section === "td"
  const plane = sectionPlane(state)
  const border = (id, points) => {
    if (points.length < 2) return
    polyline(lines, points, colors.cut, true)
    paths.push({id, path: points, clip: true})
  }

  for (const part of c.outer_stock) addStock(solid, part, colors.shell)
  for (const [i, panel] of roof.panels.entries()) {
    const id = `${roof.id}/panel/${i}`
    // The .04 backing and the four finite edge faces remain separate surfaces.
    const front = panel.corners, back = panel.back
    const faces = [front, [...back].reverse(), ...front.map((point, j) => {
      const k = (j + 1) % front.length
      return [point, front[k], back[k], back[j]]
    })]
    addStock(solid, {id, faces}, colors.roof)
    if (section) faces.forEach((face, j) => border(`${id}/face/${j}`, planeEdge(face, plane)))
  }
  if (section) {
    for (const cut of [...c.section.finite_sections, ...c.outer_stock_section]) border(cut.face, cut.ordered_section)
  }
}

function comparisonGeometry(world, state, parts, selection) {
  const c = world.commissioning
  const {solid, lines, glass, paths} = parts
  const line = (id, path, color = colors.trial) => {
    polyline(lines, path, color, true)
    paths.push({id, path, clip: true})
  }
  if (state.partition) {
    const [lo, hi] = world.eight.bounds
    const axis = state.partition === "X" ? 0 : 2
    const plane = rects([lo, hi])[axis === 0 ? 2 : 1]
      .map(p => p.map((value, i) => i === axis ? (i === 0 ? 4.50 : -2.50) : value))
    line(`partition:${state.partition}`, outline(plane), colors.band)
  }
  const postPaths = [["90544:Post/EIGHTH", c.post.through_EIGHTH_candidate],
    ["90544:EIGHTH/ZERO", c.post.EIGHTH_toward_ZERO_reference]]
  for (const [id, points] of postPaths) {
    if (selection.id === id || state.rotation) line(id, points, colors.post)
  }
  if (state.standing) {
    const pose = c.standings.find(entry => entry.id === state.standing)
    line(pose.id, [pose.eye, pose.first_opaque?.point ?? pose.target], pose.first_opaque ? colors.block : colors.rail)
  }
  if (state.gallery || state.flat) {
    for (const part of [...c.gallery, ...c.planes, c.next_square]) {
      if (state.chartPurchase && selection.id !== part.id) continue
      const tint = selection.id === part.id ? colors.selected : colors.trial
      polygon(glass, part.points, colors.comparison, true, {id: part.id, label: part.id, transparent: true})
      line(part.id, outline(part.points), tint)
    }
    if (!state.chartPurchase) line("90544:transverse-chord", [c.transverse.start, c.transverse.end], colors.rail)
  }
  if (state.light) {
    const beam = c.lighting.beams.find(entry => entry.id === state.light)
    const receiver = c.lighting.emitter_and_receiver
    line(receiver.id, outline(receiver.points), colors.trial)
    const emitter = beam.id.slice(0, beam.id.lastIndexOf("/"))
    const lit = new Set(c.lighting.facet_comparisons.filter(r => r.emitter === emitter && !r.first_opaque).map(r => r.id))
    for (const facet of world.facets) {
      if (lit.has(facet.id)) polyline(lines, outline(facet.face), colors.light, true)
    }
    for (const [index, ray] of beam.rays.entries()) {
      const color = ray.receives ? colors.light : colors.block
      const active = index === state.lightRay
      polyline(lines, [ray.origin, ray.stop], active ? color : [...color.slice(0, 3), .26], true)
      marker(lines, ray.stop, active ? .056 : .016, color, true)
      if (ray.Glass) marker(lines, ray.Glass.point, .022, colors.glass, true)
    }
  }
  if (state.nav) {
    const course = c.NAV[state.nav.course]
    const pose = course.regarding_poses[state.nav.index]
    line(course.id, course.nodes.map(n => n.point), colors.trial)
    // The blocked probe ends on stock. Its attempted target remains addressed.
    polyline(lines, [pose.eye, pose.first_opaque?.point ?? pose.target], pose.first_opaque ? colors.block : colors.rail, true)
    marker(lines, pose.first_opaque?.point ?? pose.target, .04, pose.first_opaque ? colors.block : colors.rail, true)
    const {index, direction} = state.nav
    const chord = onward(course, index, direction)
    if (chord) {
      const {origin, tangent} = chord
      const tip = add(origin, scale(tangent, .22))
      const lateral = unit(cross(tangent, [0, 1, 0]))
      polyline(lines, [origin, tip], colors.selected, true)
      for (const side of [-1, 1]) {
        polyline(lines, [tip, add(add(tip, scale(tangent, -.06)), scale(lateral, side * .035))], colors.selected, true)
      }
    }
  }
  if (state.seam) {
    const seam = c.seams.find(is => is.id === state.seam)
    const face = state.seamBearing === "aft" ? seam.departing : seam.arriving
    polygon(solid, face.face, colors.native, true, {id: face.id, label: "Native ribbon seam"})
    line(seam.id, outline(face.face), colors.cut)
  }
}

function base(world, state, parts, selection) {
  const {solid, lines, glass, paths} = parts
  const close = ["cab", "approach"].includes(state.bearing)
  const atlas = rects(world.eight.bounds)
  // From the CAB look toward the far enclosure wall. The exterior leaves
  // the near face open unless the Human chooses the closed-shell control.
  const section = state.section === "td"
  const shell = state.body && (state.section === "open" || section) && !close && !state.flat && !state.standing && !state.rotation &&
    !state.light && !state.gallery && !state.nav && !state.seam && (state.increment === "a" || section)
  const wallIndices = section ? [] : close ? [0, 3, 5] :
    state.section === "closed" ? [0, 1, 2, 3, 4, 5] : shell ? [0] : [0, 1, 2]
  for (const i of wallIndices) polygon(solid, atlas[i], i === 0 ? colors.ground : colors.enclosure, !close, {id: `atlas:EIGHT/face/${i}`, label: i === 0 ? "Ground · Y = 0" : "Trial enclosure"})
  edges(lines, world.eight.edges, colors.enclosureEdge, true)
  world.eight.edges.forEach((path, i) => paths.push({id: `atlas:EIGHT/edge/${i}`, path, clip: true}))
  for (let i = 0; i <= 8; i++) {
    polyline(lines, [[.5 + i, .003, -6.5], [.5 + i, .003, 1.5]], colors.grid, true)
    polyline(lines, [[.5, .003, -6.5 + i], [8.5, .003, -6.5 + i]], colors.grid, true)
  }

  if (state.increment === "a" || section || state.light || state.nav || state.standing) {
    for (const piece of world.shell.stock) {
      for (const [index, face] of piece.faces.entries()) {
        polygon(solid, face, colors.native, true, {id: `${piece.id}/face/${index}`, label: piece.label})
        polyline(lines, outline(face), colors.coil, true)
      }
    }
    edges(lines, world.shell.coil.paths, colors.coil, true)
    paths.push({id: world.shell.coil.id, path: world.shell.coil.paths[0], clip: true})
  }

  if (section || state.light || state.nav || state.standing) {
    addStock(solid, world.commissioning.pipe, colors.native)
  } else if (state.increment !== "c") {
    for (const facet of world.facets) {
      polygon(solid, facet.face, colors.native, true, {
        id: facet.id, label: "EIGHTH material facet", revision: facet.revision,
      })
    }
  }

  const [start, end] = world.rail.visible_interval
  const rail = world.rail.samples.slice(start, end + 1)
  polyline(lines, rail.map(sample => sample.point), colors.rail, true)
  for (let i = 1; i < rail.length; i++) {
    const a = rail[i - 1], b = rail[i]
    paths.push({id: a.id, samples: [a, b], path: [a.point, b.point], clip: true})
  }

  if (state.increment !== "a" || section) {
    edges(lines, world.six.edges, colors.room, true)
    world.six.edges.forEach((path, i) => paths.push({id: `room:SIX/edge/${i}`, path, clip: true}))
    if (state.increment === "b") {
      // The outline reserves the side and upper band between the trial EIGHT and fixed SIX.
      for (const z of [-5.5, .5]) {
        polyline(lines, [[.5, 0, z], [.5, 8, z], [8.5, 8, z], [8.5, 0, z]], colors.band, true)
        polyline(lines, [[.5, 6, z], [8.5, 6, z]], colors.band, true)
      }
      for (const record of world.seventh.regions) {
        polyline(lines, record.points, colors.rail)
        paths.push({id: record.id, path: record.points})
      }
      polyline(lines, world.seventh.trial.trial, colors.trial)
      paths.push({id: "seventh:trial-band", path: world.seventh.trial.trial})
      if (state.copy) {
        const {offset} = world.seventh.comparison
        const copy = world.six.edges.map(edge => edge.map(point => add(point, offset)))
        edges(lines, copy, colors.block)
        for (const path of copy) paths.push({id: world.seventh.comparison.id, path})
      }
    }
  }

  if (state.increment === "c") {
    const centre = world.sections.find(section => section.id === selection.id)
    if (centre) {
      polyline(lines, outline(centre.corners), colors.room)
      polyline(lines, centre.circle, colors.trial)
      for (const path of [outline(centre.corners), centre.circle]) paths.push({id: centre.id, path})
      centre.quadrants.forEach(q => marker(lines, q.center, .08, colors.trial))
    }

    for (const ref of [world.fixed.flat.endpoints, [world.fixed.longhouse.origin, world.fixed.longhouse.endpoint]]) {
      polyline(lines, ref, colors.trial)
    }

    if (close) {
      const z = world.eight.bounds[1][2] - .008
      for (let n = 0; n <= 8; n++) {
        polyline(lines, [[.5 + n, 0, z], [.5 + n, 8, z]], colors.grid)
        polyline(lines, [[.5, n, z], [8.5, n, z]], colors.grid)
      }
      for (const panel of world.cab.panels) {
        panel.faces.forEach((face, i) => polygon(solid, face, colors.enclosureEdge, false,
          {id: `${panel.id}/face/${i}`, label: "CAB trial opening edge"}))
      }
      if (state.cabCase === "closed") {
        world.cab.closure.faces.forEach((face, i) => polygon(solid, face, colors.wedge, false,
          {id: `${world.cab.closure.id}/face/${i}`, label: "CAB closed panel"}))
      }
      for (const ray of cabRays(world, state.cabCase)) {
        const hit = cabHit(ray, state.cabCase)
        const end = hit?.point ?? ray.target
        polyline(lines, [ray.origin, end], hit ? colors.block : colors.rail)
        marker(lines, end, .032, hit ? colors.block : colors.rail)
      }
    }
  }

  if (state.light || state.flat) {
    for (const part of world.cab.panels) addStock(solid, part, colors.enclosureEdge)
  }
  for (const piece of world.stock) {
    if (piece.id === "cb:monitor" && close && state.cabCase !== "native" && state.cabCase !== "bundle") continue
    if (piece.id === "cb:monitor" && (state.light?.endsWith("/cutaway") || state.flat === "volume")) continue
    if (piece.id !== "cb:zero" && !state.arriving && state.increment === "a" && !section && !state.light && !state.nav &&
        !state.gallery && !state.standing && !state.flat) continue
    const tint = piece.transparent ? colors.glass : piece.id.includes("wedge") ? colors.wedge : colors.native
    for (const [index, face] of piece.faces.entries()) {
      polygon(piece.transparent ? glass : solid, face, tint, section || !close, {
        id: `${piece.id}/face/${index}`, label: piece.label, revision: piece.hash, transparent: piece.transparent,
      })
    }
  }

  const {post, zero_one, wall} = world.fixed
  for (const [id, path, tint] of [
    ["cab-post/zero", zero_one, colors.post],
    ["fixed:post", post, colors.post],
    [world.inspection.up_over.id, world.inspection.up_over.points, colors.rail],
    [world.inspection.up_over.gallery.id, world.inspection.up_over.gallery.points, colors.trial],
    [world.inspection.up_over.flat_id, world.inspection.up_over.flat, colors.trial],
  ]) {
    polyline(lines, path, tint, true)
    paths.push({id, path, clip: true})
  }
  if (state.increment !== "a") polyline(lines, outline(wall.points), colors.rail, true)
  if (shell) body(world, state, parts)
  comparisonGeometry(world, state, parts, selection)
  marker(lines, zero_one[0], .23, colors.post, true)
  if (state.arriving) {
    const {point, arrival} = state.arriving.pose
    marker(lines, point, .075, colors.selected, true)
    polyline(lines, [point, add(point, scale(arrival.forward, .18))], colors.selected, true)
    marker(lines, world.fixed.zero_one.at(-1), .09, colors.post, true)
    polyline(lines, [point, add(point, [0, .14, 0])], colors.selected, true)
  }

  if (selection.id === world.sail.id) {
    for (const face of world.sail.mesh.faces) {
      polygon(glass, face, [.66, .68, .74, .38], true,
        {id: world.sail.id, label: "Sail Cloth · four purchases", transparent: true})
    }
    edges(lines, world.sail.mesh.paths, colors.trial, true)
  }

  // A selected source may be cut or occluded. Its marker uses the same depth
  // test as the rest of the World, and its Noticing-Menting handles hidden cases.
  if (selection.point) {
    marker(lines, selection.point, .11, colors.selected, true)
    if (selection.id.startsWith("EIGHT/")) {
      const bounds = [add(selection.point, [-.5, -.5, -.5]), add(selection.point, [.5, .5, .5])]
      edges(lines, rects(bounds).map(outline), colors.selected, true)
    }
  }
}

function dimensional(world, state, geometry) {
  const {solid, glass, lines, paths} = geometry
  const {layer, section, reference, comparison, station} = state.dimension
  const trace = (id, points, tint, clip = false) => {
    polyline(lines, points, tint, clip)
    paths.push({id, path: points, clip})
  }
  if (layer === "wall") {
    addStock(solid, {id: world.wall.id, faces: rects(world.wall.bounds), label: "FOUR Wall stock"}, colors.native, false)
    trace(world.wall.id, outline(world.wall.face), colors.cut)
    return
  }
  if (layer === "footings") {
    for (const [index, footing] of world.footings.entries()) {
      trace(footing.id, footing.points, index ? colors.selected : colors.trial)
    }
    return
  }
  if (!section) edges(lines, world.six, [.21, .32, .37, .7])
  for (const piece of world.stock) {
    const tint = piece.id === "cb:table" ? [.78, .50, .28, 1]
      : piece.id === "cb:pivot-three" ? [.53, .77, .70, 1]
      : piece.transparent ? colors.glass : [.38, .51, .55, 1]
    addStock(piece.transparent ? glass : solid, piece, tint, true)
    if (section) for (const [index, face] of piece.faces.entries()) {
      const boundary = planeEdge(face, section)
      if (boundary.length >= 2) trace(piece.id + "/cut/" + index, boundary, colors.cut)
    }
  }
  trace("roundabout-gallery", world.rim, colors.trial, true)
  trace("gallery-floor", world.floor, colors.trial, true)
  trace("seam", world.aperture.seam, colors.cut, true)
  trace("monitor-aperture", outline(world.aperture.monitor.corners), colors.trial, true)
  if (layer === "route") trace("helical-reference", world.coil.points, colors.coil)
  if (station && layer === "route") {
    trace("station-address", station, colors.selected)
    marker(lines, station[0], .10, colors.selected)
  }
  if (layer === "throughing") {
    if (comparison === "optical") {
      trace("finite-monitor-diagonal", world.throughing.optical.charts.A.forward, colors.selected)
    } else {
      trace("detached-requested-line", world.throughing.line, colors.trial)
      if (world.throughing.obstruction) marker(lines, world.throughing.obstruction.point, .10, colors.block)
    }
  }
  trace("elected-reference", reference, colors.selected, true)
  marker(lines, reference[1], .07, colors.selected, true)
}

export function scene(world, state, selection = {}) {
  const geometry = {solid: [], lines: [], glass: [], paths: []}
  geometry.solid.surfaces = []
  geometry.glass.surfaces = []
  if (state.dimension) dimensional(world, state, geometry)
  else base(world, state, geometry, selection)
  for (const path of state.overlayPaths ?? []) polyline(geometry.lines, path, colors.trial, true)
  return {...geometry, surfaces: [...geometry.solid.surfaces, ...geometry.glass.surfaces]}
}

export function cabRays(world, mode) {
  const beam = world.cab.beam
  if (mode === "bundle") return beam.bundle
  return [beam[["closed", "horizontal"].includes(mode) ? mode : "center"]]
}

export function cabHit(ray, mode) {
  return mode === "native" || mode === "bundle" ? ray.native_hit : ray.cutaway_hit
}

export function renderer(canvas) {
  const gl = canvas.getContext("webgl", {alpha: false, antialias: true})
  if (!gl) return null
  const program = gl.createProgram()
  gl.attachShader(program, shader(gl, gl.VERTEX_SHADER, vertex))
  gl.attachShader(program, shader(gl, gl.FRAGMENT_SHADER, fragment))
  gl.linkProgram(program)
  if (!gl.getProgramParameter(program, gl.LINK_STATUS)) throw new Error(gl.getProgramInfoLog(program))
  gl.useProgram(program)

  const uniforms = Object.fromEntries(
    ["Eye", "Right", "Up", "Forward", "Lens", "Depth", "Section"].map(key => [key, gl.getUniformLocation(program, "u" + key)])
  )
  const texture = gl.createTexture()
  gl.bindTexture(gl.TEXTURE_2D, texture)
  gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, 1, 1, 0, gl.RGBA, gl.UNSIGNED_BYTE, new Uint8Array(4))
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR)
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.LINEAR)
  for (const axis of [gl.TEXTURE_WRAP_S, gl.TEXTURE_WRAP_T]) gl.texParameteri(gl.TEXTURE_2D, axis, gl.CLAMP_TO_EDGE)
  gl.pixelStorei(gl.UNPACK_FLIP_Y_WEBGL, true)
  const buffer = gl.createBuffer()
  gl.bindBuffer(gl.ARRAY_BUFFER, buffer)
  for (const [name, count, offset] of [["aPoint", 3, 0], ["aColor", 4, 12], ["aClip", 1, 28]]) {
    const location = gl.getAttribLocation(program, name)
    gl.enableVertexAttribArray(location)
    gl.vertexAttribPointer(location, count, gl.FLOAT, false, 32, offset)
  }
  gl.enable(gl.DEPTH_TEST)
  gl.depthFunc(gl.LEQUAL)
  gl.enable(gl.BLEND)
  gl.blendFunc(gl.SRC_ALPHA, gl.ONE_MINUS_SRC_ALPHA)
  gl.uniform2f(uniforms.Depth, (far + near) / (far - near), (2 * far * near) / (far - near))

  function drawPass(vertices, mode) {
    gl.bufferData(gl.ARRAY_BUFFER, new Float32Array(vertices), gl.DYNAMIC_DRAW)
    gl.drawArrays(mode, 0, vertices.length / 8)
  }

  return {
    draw(world, state, selection, flat) {
      const ratio = Math.min(window.devicePixelRatio || 1, 2)
      const width = canvas.clientWidth
      const height = canvas.clientHeight
      if (!width || !height) return null
      const w = Math.round(width * ratio)
      const h = Math.round(height * ratio)
      if (canvas.width !== w || canvas.height !== h) {
        canvas.width = w
        canvas.height = h
      }

      const camera = frame(world, state, width / height)
      const geometry = scene(world, state, selection)
      gl.viewport(0, 0, w, h)
      gl.clearColor(.041, .071, .088, 1)
      gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT)
      gl.uniform3fv(uniforms.Eye, camera.eye)
      gl.uniform3fv(uniforms.Right, camera.right)
      gl.uniform3fv(uniforms.Up, camera.up)
      gl.uniform3fv(uniforms.Forward, camera.forward)
      gl.uniform2f(uniforms.Lens, camera.lens / camera.aspect, camera.lens)
      gl.uniform4fv(uniforms.Section, sectionPlane(state))
      drawPass(geometry.solid, gl.TRIANGLES)
      if (flat) {
        const uv = [[0, 0], [1, 0], [1, 1], [0, 1]]
        const patch = [0, 1, 2, 0, 2, 3].flatMap(i => [...flat.corners[i], ...uv[i], 0, -1, 0])
        gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, flat.image)
        // Keep the addressed stock face and depth-test the display against intervening stock.
        gl.enable(gl.POLYGON_OFFSET_FILL)
        gl.polygonOffset(-1, -1)
        drawPass(patch, gl.TRIANGLES)
        gl.disable(gl.POLYGON_OFFSET_FILL)
      }
      drawPass(geometry.lines, gl.LINES)
      gl.depthMask(false)
      drawPass(geometry.glass, gl.TRIANGLES)
      gl.depthMask(true)
      return {camera, geometry, width, height}
    },
    destroy() {
      gl.deleteTexture(texture)
      gl.deleteBuffer(buffer)
      gl.deleteProgram(program)
    },
  }
}
