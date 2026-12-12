import {EncompassingCards} from "./appliance-encompassing-cards"
import * as THREE from "three"
import {Line2} from "three/addons/lines/Line2.js"
import {LineGeometry} from "three/addons/lines/LineGeometry.js"
import {LineMaterial} from "three/addons/lines/LineMaterial.js"
import {orbitPanScale, pivotOrbit, rangeOrbit, wheelOrbitFactor} from "./at-rest-orbit"
import {ShellNavigation, eyeFrom, focusFrom, initialView, railPoint} from "./appliance-shell-navigation"
import {reviewLocality, shellSourceReadings} from "./appliance-shell-sources"
import {PresentationPurchase, shiftPresentation} from "./appliance-presentation"
import {TransverseSign, transverseCircuitLines} from "./appliance-transverse-circuit"
import {BoundedStageOneSign, tractionInput} from "./appliance-bounded-stage-one"

const v = point => new THREE.Vector3(...point)
const clamp = THREE.MathUtils.clamp
const bronze = 0xd79b58
const finiteIncidence = result => result ?
  `${result.inside ? "inside" : "outside"} (t=${result.parameter.toFixed(3)})` : "parallel"
const lineColors = {
  cob: bronze, rail: 0xb89c76, seat: 0xf2b471, "seated-human": 0xdab383,
  table: 0xf2ca8f, "working-seam": 0xffd497, "transverse-bar": 0xb29d79,
  "projectioning-cross": 0xcba071, "projectioning-crossing": 0x68988f,
  "ninth-perch": 0x6eb5ab, "reciprocal-five": 0x9497a1, six: 0xf9d491,
  here: 0x82cabc, there: 0xcb9974, apron: 0x437978, "seam-curve": 0x9fa9d6
}
const readings = {
  "0": "The fixed Groundward CENTER originates this Regard. Follow the support UP TOWARD the Traversaling Seat.",
  "1": "Seat, Pan, Cushion and seated Eye share the originating support. ONE and THREE stand illuminated. FOUR is dim.",
  "3": "Regard the Table edge, working SEAM and the receiving Purchasing Surface. Here the aperture outreads Fashioning THROUGH the SEAM.",
  "6": "The two circles frame the reliable SIX. The HERE and THERE Squares meet THROUGH the SEAM. SIXTH Standinging Landinging and prospective SEVENTH remain distinct."
}
const next = {"0": "1", "1": "3", "3": "6"}
const views = {
  "0": {eye: [14.5, 12.5, -19], focus: [4.25, 3.25, -2.5]},
  "1": {eye: [10, 6.2, -13.1], focus: [3.8, 2.65, -2.7]},
  "3": {eye: [13.5, 7.1, -12.3], focus: [5, 2.75, -1.9]},
  "6": {eye: [11.5, 10.6, -12.8], focus: [4.55, 3.2, -2.5]}
}

const round = values => values.map(value => +value.toFixed(7))
const same = (a, b) => a.distanceToSquared(b) < 1e-14

function signed(point, chart) {
  const delta = point.clone().sub(v(chart.native))
  return chart.basis.reduce((result, axis, i) =>
    result.addScaledVector(v(axis), delta.getComponent(i)), v(chart.table))
}

function stroke(points, color, opacity = 1) {
  const geometry = new THREE.BufferGeometry().setFromPoints(points.map(v))
  return new THREE.Line(geometry, new THREE.LineBasicMaterial({color, transparent: true, opacity}))
}

function surface(corners, color, opacity) {
  const vertices = [0, 1, 2, 0, 2, 3].flatMap(i => corners[i])
  const g = new THREE.BufferGeometry().setAttribute("position", new THREE.Float32BufferAttribute(vertices, 3))
  g.computeVertexNormals()
  return new THREE.Mesh(g, new THREE.MeshStandardMaterial({
    color, transparent: opacity < 1, opacity, side: THREE.DoubleSide,
    depthWrite: opacity === 1, roughness: 0.92
  }))
}

function stock(bounds, color) {
  const lo = v(bounds[0]), hi = v(bounds[1])
  const box = new THREE.BoxGeometry(...hi.clone().sub(lo))
  const mesh = new THREE.Mesh(box, new THREE.MeshStandardMaterial({color, roughness: 0.78}))
  mesh.add(new THREE.LineSegments(new THREE.EdgesGeometry(box),
    new THREE.LineBasicMaterial({color: 0xdcb890, transparent: true, opacity: 0.48})))
  mesh.position.copy(lo.clone().lerp(hi, 0.5))
  mesh.castShadow = true
  mesh.receiveShadow = true
  return mesh
}

function outline(corners, color, opacity) {
  return stroke([...corners, corners[0]], color, opacity)
}

function signedCage(packet) {
  const [low, high] = packet.theatre.bounds
  const extent = high[1] - low[1]
  const datum = low[1] - high[2] + 2 * extent - extent / Math.sqrt(2)
  const cut = point => point.y - point.z - datum
  const orders = [
    [0, 0, -1], [0, 1, 1], [1, 2, -1], [1, 3, 1], [2, 4, -1], [2, 5, 1]
  ]
  const offsets = [
    [[0, 0, 0], [0, 0, 1], [0, 1, 1], [0, 1, 0]],
    [[1, 0, 0], [1, 1, 0], [1, 1, 1], [1, 0, 1]],
    [[0, 0, 0], [1, 0, 0], [1, 0, 1], [0, 0, 1]],
    [[0, 1, 0], [0, 1, 1], [1, 1, 1], [1, 1, 0]],
    [[0, 0, 0], [0, 1, 0], [1, 1, 0], [1, 0, 0]],
    [[0, 0, 1], [1, 0, 1], [1, 1, 1], [0, 1, 1]]
  ]
  const solid = {positions: [], triangles: []}
  const open = {positions: [], triangles: []}
  const edges = []
  const axes = ["X", "Y", "Z"]

  function tile(polygon, cell, interfaceName, face, section = false, sourceCorners = null) {
    if (polygon.length < 3) return
    const middle = polygon.reduce((sum, point) => sum.add(point), new THREE.Vector3())
      .divideScalar(polygon.length)
    const normal = polygon[1].clone().sub(polygon[0]).cross(polygon[2].clone().sub(polygon[0])).normalize()
    // The per-cell carrier is a wedge within the signed face. Its shared boundary stays fixed.
    const recess = Math.min(...polygon.map(point => point.distanceTo(middle))) * Math.sin(Math.PI / 4) / 4
    const apex = middle.clone().addScaledVector(normal, -recess)
    const {positions, triangles} = section ? open : solid
    for (let i = 0; i < polygon.length; i++) {
      const a = polygon[i], b = polygon[(i + 1) % polygon.length]
      positions.push(...a, ...b, ...apex)
      edges.push(...a, ...b)
      triangles.push({cell: cell.id, interface: interfaceName, face, section, side: i,
        phase: packet.phases[interfaceName], middle, normal, sourceCorners})
    }
  }

  for (const cell of packet.cells) {
    const base = v(cell.center).addScalar(-0.5)
    const crossing = []
    for (const [axis, index, sign] of orders) {
      const corners = offsets[index].map(offset => base.clone().add(v(offset)))
      const kept = []
      for (let i = 0; i < corners.length; i++) {
        const a = corners[i], b = corners[(i + 1) % corners.length]
        const fa = cut(a), fb = cut(b)
        if (fa <= 0) kept.push(a)
        if ((fa < 0 && fb > 0) || (fa > 0 && fb < 0)) {
          const hit = a.clone().lerp(b, fa / (fa - fb))
          kept.push(hit)
          if (!crossing.some(point => same(point, hit))) crossing.push(hit)
        }
      }
      const plane = cell.indices[axis] + (sign === 1 ? 1 : 0)
      if (plane !== 0 && plane !== 8) continue
      const lateral = cell.indices.filter((_, i) => i !== axis)
      const address = `EIGHT/face/${axes[axis]}/${plane}/${lateral.join("/")}`
      tile(kept, cell, address, `${cell.id}/face/${axes[axis]}/${sign}`, false, corners)
    }
    if (crossing.length >= 3) {
      const center = crossing.reduce((sum, point) => sum.add(point), new THREE.Vector3()).divideScalar(crossing.length)
      const angle = p => Math.atan2((p.y - center.y) + (p.z - center.z), p.x - center.x)
      crossing.sort((a, b) => angle(a) - angle(b))
      const [x, y, z] = cell.indices
      // The section is derived. Use the originating Y interface for its undulation phase.
      tile(crossing, cell, `EIGHT/face/Y/${y}/${x}/${z}`, `${cell.id}/cutaway/45`, true)
    }
  }
  const positions = [...solid.positions, ...open.positions]
  const triangles = [...solid.triangles, ...open.triangles]
  const geometry = new THREE.BufferGeometry()
    .setAttribute("position", new THREE.Float32BufferAttribute(positions, 3))
    .setAttribute("color", new THREE.Float32BufferAttribute(new Float32Array(positions.length), 3))
  geometry.computeVertexNormals()
  geometry.addGroup(0, solid.positions.length / 3, 0)
  geometry.addGroup(solid.positions.length / 3, open.positions.length / 3, 1)
  const material = new THREE.MeshStandardMaterial({
    vertexColors: true, roughness: 0.87, side: THREE.DoubleSide, transparent: true,
    opacity: 0.76, depthWrite: false
  })
  const sectionMaterial = material.clone()
  const mesh = new THREE.Mesh(geometry, [material, sectionMaterial])
  mesh.receiveShadow = true
  const grid = new THREE.LineSegments(
    new THREE.BufferGeometry().setAttribute("position", new THREE.Float32BufferAttribute(edges, 3)),
    new THREE.LineBasicMaterial({color: 0x8dc8ba, transparent: true, opacity: 0.31})
  )
  return {mesh, grid, triangles, datum}
}

function buildTheatre(packet, canvas, recess) {
  const renderer = new THREE.WebGLRenderer({canvas, antialias: true, alpha: true, preserveDrawingBuffer: true})
  renderer.setPixelRatio(Math.min(devicePixelRatio, 1.75))
  renderer.shadowMap.enabled = true
  renderer.shadowMap.type = THREE.PCFShadowMap
  const scene = new THREE.Scene()
  const theatre = new THREE.Group()
  scene.add(theatre, new THREE.HemisphereLight(0xcadfd9, 0x3e2921, 1.7))
  const lamp = new THREE.DirectionalLight(0xffe4bd, 2.1)
  lamp.position.set(3, 12, -8)
  lamp.target.position.copy(v(packet.theatre.bounds[0]).lerp(v(packet.theatre.bounds[1]), .5))
  lamp.castShadow = true
  lamp.shadow.camera.left = lamp.shadow.camera.bottom = -10
  lamp.shadow.camera.right = lamp.shadow.camera.top = 10
  lamp.shadow.mapSize.set(1536, 1536)
  lamp.shadow.normalBias = 0.035
  scene.add(lamp, lamp.target)
  const camera = new THREE.PerspectiveCamera(43, 1, 0.05, 120)
  const [low, high] = packet.theatre.bounds
  const corners = [low[0], high[0]].flatMap(x => [low[1], high[1]]
    .flatMap(y => [low[2], high[2]].map(z => v([x, y, z]))))
  const sourcePhase = packet.seam_curve.map(v)
  const curvature = sourcePhase.slice(1).reduce((sum, point, i) => sum + point.distanceTo(sourcePhase[i]), 0)
  let viewport, principal, inset, opened, rootOffset

  function resize() {
    viewport = canvas.getBoundingClientRect()
    const root = canvas.closest("#shell-aperture").getBoundingClientRect()
    rootOffset = [viewport.left - root.left, viewport.top - root.top]
    principal = recess.getBoundingClientRect().width || Math.min(viewport.width, viewport.height)
    inset = recess.querySelector("[data-wedge]").getBoundingClientRect().height + 8
  }
  resize()

  const cage = signedCage(packet)
  theatre.add(cage.mesh, cage.grid)
  const things = new Map()
  function thing(id) {
    const node = new THREE.Group()
    node.name = id
    theatre.add(node)
    things.set(id, node)
    return node
  }
  for (const [id, source] of Object.entries(packet.things)) {
    const node = thing(id)
    const color = lineColors[id] || 0x719691
    if (["cob", "reciprocal-five", "rail", "seat-back", "waistband", "gallery-floor"].includes(id)) continue
    for (const shape of source.shapes) {
      if (shape.kind === "line") node.add(stroke(shape.points, color))
      if (shape.kind === "box") node.add(stock(shape.points, color))
      if (shape.kind === "face") node.add(surface(shape.points, color, 0.16), outline(shape.points, color, 0.8))
    }
  }

  const table = packet.things.table
  const circle = table.shapes.find(shape => shape.kind === "line" && shape.points.length > 24)
  if (circle) {
    const points = circle.points
    const radius = v(points[0]).distanceTo(v(table.origin))
    const disk = new THREE.Mesh(new THREE.CylinderGeometry(radius, radius, 0.055, 64),
      new THREE.MeshStandardMaterial({color: lineColors.table, roughness: 0.77}))
    disk.position.copy(v(table.origin)).setY(points[0][1] - 0.04)
    disk.castShadow = true
    disk.receiveShadow = true
    things.get("table").add(disk)
  }
  const seat = things.get("seat")
  seat.add(stock(packet.seat.seatPan, 0xc68a54), stock(packet.seat.cushionTrial, 0x748682))
  const apron = thing("apron")
  apron.add(surface(packet.apron.corners, lineColors.apron, .29), outline(packet.apron.corners, 0x75bcb3, .71))
  apron.add(stroke(packet.apron.passage, 0xf0c883, .96))
  const reliable = packet.crossing
  const there = thing("there")
  there.add(surface(reliable.staging.corners, lineColors.there, .22), outline(reliable.staging.corners, lineColors.there, .9))
  const monitor = thing("monitor")
  monitor.add(surface(reliable.monitor.corners, 0x43736c, .25), outline(reliable.monitor.corners, 0x76b4aa, .9))
  monitor.add(stroke(reliable.seam, bronze, .9))
  for (const square of [reliable.here, reliable.monitor]) {
    const [u, w] = square.basis
    for (const axis of [u, w]) {
      const half = v(axis).multiplyScalar(square.extent / 2)
      monitor.add(stroke([v(square.center).sub(half).toArray(), v(square.center).add(half).toArray()], 0x9bd2c1, .72))
    }
  }
  const curve = thing("seam-curve")
  curve.add(stroke(packet.seam_curve, lineColors["seam-curve"], .9))
  const five = packet.things["reciprocal-five"].registration.reciprocal_five
  things.get("reciprocal-five").add(stroke(five, lineColors["reciprocal-five"], .54))
  const direction = v(packet.reciprocal.direction)
  const reciprocal = thing("ninth-direction")
  reciprocal.add(new THREE.ArrowHelper(direction, v(packet.reciprocal.from), 1.15, 0x91cfc1, .2, .12))
  const cob = things.get("cob")
  const globe = new THREE.Mesh(new THREE.SphereGeometry(packet.line.radius, 32, 20),
    new THREE.MeshStandardMaterial({color: 0xe19d54, emissive: 0x8b3b12, emissiveIntensity: .42, roughness: .34}))
  globe.castShadow = true
  cob.add(globe)
  const sign = new THREE.Group()
  const prospect = packet.seam_curve.map(point => v(point).sub(v(packet.seam_curve[0])).multiplyScalar(.26).toArray())
  sign.add(stroke(prospect, 0xffd999, .92))
  cob.add(sign)
  const chain = thing("line")
  const route = [...packet.line.rail.map(station => station.point), packet.line.original]
  const rail = new Line2(new LineGeometry().setPositions(route.flat()),
    new LineMaterial({color: 0xe2b16c, linewidth: 2.7, transparent: true, opacity: 0.86}))
  chain.add(rail)

  const floorBounds = packet.theatre.bounds.map(p => [...p])
  floorBounds[0][1] = -.18
  floorBounds[1][1] = -.035
  const floor = stock(floorBounds, 0x263933)
  theatre.add(floor)
  const underside = new THREE.Group()
  underside.name = "native-underside-lines"
  const nativeLines = {
    ...Object.fromEntries(Object.entries(packet.underside).map(([id, source]) => [id, source.paths])),
    ...Object.fromEntries(["seat-back", "waistband", "gallery-floor"].map(id =>
      [id, packet.things[id].shapes.map(shape => shape.kind === "face" ? [...shape.points, shape.points[0]] : shape.points)])),
    ...Object.fromEntries(packet.theatre.doors.map(door => [door.id, [[...door.points, door.points[0]]]]))
  }
  const lineDegrees = {"pp-computer": 0xf2b67d, "rp-computer": 0xb3b1d0, "seat-back": 0xeac68e,
    "here-approaching": 0x9fcfc5, "next-approaching": 0x80b1ad, waistband: 0xe0b98c}
  for (const [id, paths] of Object.entries(nativeLines)) {
    const color = lineDegrees[id] || 0x91b9b2
    for (const path of paths) {
      if (path.length < 2) continue
      const line = stroke(path, color, .84)
      line.name = id
      underside.add(line)
    }
  }
  theatre.add(underside)
  const cutaway = thing("lid")
  cutaway.add(outline(packet.theatre.cutaway.corners, 0x87bdb2, .56))
  const tether = stroke([packet.perch.origin, packet.perch.origin, packet.perch.origin], 0xe9c795, .78)
  tether.material.depthTest = false
  tether.renderOrder = 4
  theatre.add(tether)
  const marker = new THREE.Mesh(new THREE.OctahedronGeometry(.09),
    new THREE.MeshBasicMaterial({color: 0xffd291, depthTest: false}))
  theatre.add(marker)
  const opaqueStock = []
  for (const object of things.values()) object.traverse(part => {
    if (part.isMesh && !part.material.transparent && part !== globe && !part.isLine2) opaqueStock.push(part)
  })
  const readSource = shellSourceReadings(theatre, packet.wedging_needle)
  const circuitLines = transverseCircuitLines(theatre)
  const a = new THREE.Matrix4()
  const b = new THREE.Matrix4().makeBasis(...packet.chart.basis.map(v))
  b.setPosition(v(packet.chart.table).sub(v(packet.chart.native).applyMatrix4(b)))
  theatre.matrixAutoUpdate = false
  const shelf = new THREE.Color(), base = new THREE.Color()
  const ray = new THREE.Raycaster()
  const sweepRay = new THREE.Raycaster()
  let currentPurchase

  function render(state, presentation, courseAnchor) {
    if (!viewport.width || !viewport.height) return
    const width = Math.round(viewport.width), height = Math.round(viewport.height)
    const aspect = width / height
    if (!opened || opened[0] !== width || opened[1] !== height) {
      renderer.setSize(width, height, false)
      opened = [width, height]
    }
    const nativeEye = v(eyeFrom(state.view))
    let eye = nativeEye
    const nativeFocus = v(focusFrom(state.view))
    let focus = nativeFocus
    const up = new THREE.Vector3(0, 1, 0)
    if (state.side === "B") {
      eye = signed(nativeEye, packet.chart)
      focus = signed(focus, packet.chart)
      up.copy(v(packet.chart.basis[1]))
    }
    // Expand the viewing window about the principal square without moving the Eye or the scene.
    camera.fov = THREE.MathUtils.radToDeg(2 * Math.atan(height / principal * Math.tan(THREE.MathUtils.degToRad(43 / 2))))
    camera.zoom = state.view.zoom
    camera.position.copy(eye)
    camera.up.copy(up)
    camera.aspect = aspect
    camera.lookAt(focus)
    camera.updateProjectionMatrix()
    camera.updateMatrixWorld()
    theatre.matrix.copy(state.side === "B" ? b : a)
    theatre.matrixWorldNeedsUpdate = true
    const local = v(state.purchase?.point || packet.line.original)
    const radius = packet.line.radius
    const sphere = [0, 1, 2].flatMap(axis => [-radius, radius].map(extent => {
      const point = local.clone()
      point.setComponent(axis, local.getComponent(axis) + extent)
      return point
    }))
    const points = [...corners, ...sphere]
    const zero = points.map(point => point.clone().applyMatrix4(theatre.matrix).project(camera))
    const fit = state.whole ? Math.min(1, ...zero.flatMap(point => [
      (principal - 2 * inset) / (width * Math.max(Math.abs(point.x), .00001)),
      (principal - 2 * inset) / (height * Math.max(Math.abs(point.y), .00001))
    ])) : 1
    camera.zoom *= Math.max(.01, fit)
    camera.updateProjectionMatrix()
    shiftPresentation(camera, presentation, width, height)
    const card = packet.cards[state.card]
    const illumination = {primary: 1, secondary: .68, dim: .32, surround: .48}
    const illuminate = id => state.sourceReview?.office === "wedging" && ["monitor", "here"].includes(id) ?
      illumination.primary : card.primary.includes(id) ? illumination.primary :
      card.secondary.includes(id) ? illumination.secondary : card.dim.includes(id) ? illumination.dim : illumination.surround
    for (const [id, object] of things) {
      if (["cob", "lid", "line", "ninth-direction"].includes(id)) continue
      object.traverse(child => {
        if (!child.material) return
        if (!child.userData.color) child.userData.color = child.material.color.clone()
        if (child.userData.opacity === undefined) child.userData.opacity = child.material.opacity
        child.material.color.copy(child.userData.color).multiplyScalar(illuminate(id))
        if (child.material.transparent) child.material.opacity = child.userData.opacity * (.34 + .66 * illuminate(id))
      })
    }
    reciprocal.visible = state.side === "B" || state.card === "6"
    currentPurchase = state.purchase
    cob.position.copy(local)
    globe.material.emissiveIntensity = state.purchase ? .88 : .48
    rail.material.linewidth = state.purchase ? 3.6 : 2.7
    rail.material.resolution.set(width, height)
    sign.visible = Boolean(state.purchase)
    const elected = courseAnchor || state.stage?.anchor || state.circuit?.reading.anchor || state.advance?.target || card.origin
    marker.position.copy(v(elected))
    const offering = v(packet.perch.origin).addScaledVector(v(packet.perch.readable.normal), .5)
    tether.visible = state.note || Boolean(courseAnchor || state.advance || state.circuit || state.stage)
    const tetherPoints = tether.geometry.attributes.position
    for (const [index, point] of [v(elected), v(packet.perch.origin), offering].entries()) {
      tetherPoints.setXYZ(index, point.x, point.y, point.z)
    }
    tetherPoints.needsUpdate = true
    tether.geometry.computeBoundingSphere()
    const cell = packet.cells.find(cell => cell.id === state.cell)
    if (cell) marker.position.copy(v(cell.center))

    const view = nativeEye.clone().sub(nativeFocus).normalize()
    const fromUnder = nativeEye.y < packet.theatre.bounds[0][1]
    floor.material.opacity = fromUnder ? .09 : 1
    if (floor.material.transparent !== fromUnder) {
      floor.material.transparent = fromUnder
      floor.material.depthWrite = !fromUnder
      floor.material.needsUpdate = true
    }
    // The same solid also remains in the admitted movement sweep.
    floor.castShadow = !fromUnder
    underside.visible = fromUnder
    if (fromUnder) for (const line of underside.children) {
      line.material.opacity = .48 + .36 * illuminate(line.name)
    }
    const phase = (Math.atan2(view.y, -view.z) / (2 * Math.PI)) + curvature / 8 + (state.side === "B" ? .5 : 0)
    const colors = cage.mesh.geometry.attributes.color
    for (const [i, triangle] of cage.triangles.entries()) {
      const wavelength = triangle.normal.dot(view) * .125 + (triangle.middle.y - triangle.middle.z) / 32
      const wave = .45 + .30 * Math.cos(2 * Math.PI * (phase + wavelength + triangle.phase))
      base.set(triangle.section ? 0x699e94 : 0x376963)
      shelf.set(triangle.side % 2 ? 0xa4c6a3 : 0xacb9a1)
      base.lerp(shelf, wave * .49).multiplyScalar((.57 + .43 * illuminate("eight")) * (triangle.side % 2 ? .8 : 1))
      for (let vertex = 0; vertex < 3; vertex++) colors.setXYZ(i * 3 + vertex, base.r, base.g, base.b)
    }
    colors.needsUpdate = true
    cage.mesh.material[0].opacity = state.card === "0" ? .75 : .48
    cage.mesh.material[1].opacity = state.card === "0" ? .35 : .24
    cage.grid.material.opacity = state.card === "0" ? .23 : .14
    readSource(state.sourceReview, camera, width, height)
    circuitLines(state.circuit)
    renderer.render(scene, camera)
    const projected = points.map(projectLocal)
    const protectedBounds = [0, 1].map(axis => [
      Math.min(...projected.map(point => point[axis])),
      Math.max(...projected.map(point => point[axis]))
    ])
    return {local, offering, phase, cut: cage.datum, visibleFacets: cage.triangles.length,
      protectedBounds, camera: {aspect, zoom: camera.zoom, fov: camera.fov,
        direction: camera.getWorldDirection(new THREE.Vector3()).toArray()},
      sectionFacets: cage.triangles.filter(facet => facet.section).length, eye: round(eye.toArray()),
      flooring: {bounds: floorBounds, fromUnder, opacity: floor.material.opacity, paths: fromUnder ? Object.keys(nativeLines) : []},
      illumination: {primary: card.primary, secondary: card.secondary, dim: card.dim, values: illumination},
      clipping: classifyClipping(principal / width, principal / height), principal: Math.round(principal)}
  }

  function classifyClipping(principalX, principalY) {
    const viewport = {left: 0, right: 0, top: 0, bottom: 0}
    let drawnBeyondSquare = 0
    const projection = {near: 0, far: 0}
    const point = new THREE.Vector3()
    const positions = cage.mesh.geometry.attributes.position
    const modelView = new THREE.Matrix4().multiplyMatrices(camera.matrixWorldInverse, theatre.matrix)
    for (let i = 0; i < positions.count; i++) {
      point.fromBufferAttribute(positions, i).applyMatrix4(modelView)
      const distance = -point.z
      if (distance < camera.near) { projection.near++; continue }
      if (distance > camera.far) { projection.far++; continue }
      point.applyMatrix4(camera.projectionMatrix)
      if (Math.abs(point.x) <= 1 && Math.abs(point.y) <= 1 &&
          (Math.abs(point.x) > principalX || Math.abs(point.y) > principalY)) drawnBeyondSquare++
      if (point.x < -1) viewport.left++
      if (point.x > 1) viewport.right++
      if (point.y > 1) viewport.top++
      if (point.y < -1) viewport.bottom++
    }
    return {viewport, projection, drawnBeyondSquare, samples: positions.count}
  }

  function projectLocal(point) {
    const p = v(point).applyMatrix4(theatre.matrix).project(camera)
    return [(p.x + 1) * viewport.width / 2, (1 - p.y) * viewport.height / 2, p.z]
  }

  function project(point) {
    const [x, y, z] = projectLocal(point)
    return [x + rootOffset[0], y + rootOffset[1], z]
  }

  function setRay(event) {
    ray.setFromCamera(new THREE.Vector2(
      (event.clientX - viewport.left) / viewport.width * 2 - 1,
      1 - (event.clientY - viewport.top) / viewport.height * 2
    ), camera)
  }

  function stockBetween(from, toward) {
    const start = v(from).applyMatrix4(theatre.matrix)
    const end = v(toward).applyMatrix4(theatre.matrix)
    const delta = end.sub(start)
    const length = delta.length()
    if (length < 1e-9) return null
    sweepRay.set(start, delta.normalize())
    sweepRay.far = length + camera.near
    const hits = sweepRay.intersectObjects([floor, ...opaqueStock], false)
    const hit = hits.find(hit => hit.distance > 1e-8)
    return hit ? hit.object.parent.name || "Groundward stock" : null
  }

  function clearSweep(previous, proposed) {
    const travel = 8 * Math.hypot(proposed.yaw - previous.yaw, proposed.elevation - previous.elevation)
    const samples = Math.max(1, Math.ceil(travel / .45))
    const admitted = [floor, ...opaqueStock]
    const point = view => v(eyeFrom(view)).applyMatrix4(theatre.matrix)
    let eye = point(previous)
    let view = previous
    for (let step = 1; step <= samples; step++) {
      const ratio = step / samples
      const next = {
        center: v(previous.center).lerp(v(proposed.center), ratio).toArray(),
        transverse: v(previous.transverse).lerp(v(proposed.transverse), ratio).toArray(),
        yaw: THREE.MathUtils.lerp(previous.yaw, proposed.yaw, ratio),
        elevation: THREE.MathUtils.lerp(previous.elevation, proposed.elevation, ratio),
        range: THREE.MathUtils.lerp(previous.range, proposed.range, ratio),
        zoom: proposed.zoom
      }
      const toward = point(next)
      const delta = toward.clone().sub(eye)
      const length = delta.length()
      if (length > 1e-9) {
        sweepRay.set(eye, delta.normalize())
        sweepRay.far = length + camera.near
        const [hit] = sweepRay.intersectObjects(admitted, false)
        if (hit) return {view, blocked: hit.object.parent.name || "Groundward stock"}
      }
      eye = toward
      view = next
    }
    return {view: proposed, blocked: null}
  }

  function purchaseAt(event) {
    setRay(event)
    const [obstruction] = ray.intersectObjects(opaqueStock, false)
    const [globeHit] = ray.intersectObject(globe, false)
    if (globeHit && (!obstruction || globeHit.distance < obstruction.distance)) {
      return currentPurchase || railPoint(packet.line, route.length - 2, 1)
    }
    const pointer = new THREE.Vector2(event.clientX - viewport.left, event.clientY - viewport.top)
    let nearest
    for (let index = 0; index < route.length - 1; index++) {
      const [x1, y1, z1] = projectLocal(route[index])
      const [x2, y2, z2] = projectLocal(route[index + 1])
      if (Math.abs(z1) >= 1 || Math.abs(z2) >= 1) continue
      const start = new THREE.Vector2(x1, y1)
      const chord = new THREE.Vector2(x2 - x1, y2 - y1)
      if (chord.lengthSq() < 1) continue
      const fraction = clamp(pointer.clone().sub(start).dot(chord) / chord.lengthSq(), 0, 1)
      const pixels = start.addScaledVector(chord, fraction).distanceTo(pointer)
      if (pixels > (event.pointerType === "touch" ? 13 : 8)) continue
      const a = v(route[index]).applyMatrix4(theatre.matrix)
      const b = v(route[index + 1]).applyMatrix4(theatre.matrix)
      const depthA = -a.clone().applyMatrix4(camera.matrixWorldInverse).z
      const depthB = -b.clone().applyMatrix4(camera.matrixWorldInverse).z
      const t = (fraction / depthB) / ((1 - fraction) / depthA + fraction / depthB)
      const distance = a.lerp(b, t).distanceTo(ray.ray.origin)
      if (obstruction && distance > obstruction.distance + 1e-7) continue
      if (!nearest || pixels < nearest.pixels || (pixels === nearest.pixels && distance < nearest.distance)) {
        nearest = {index, t, distance, pixels}
      }
    }
    return nearest && railPoint(packet.line, nearest.index, nearest.t)
  }

  function railVisible(point) {
    const world = v(point).applyMatrix4(theatre.matrix)
    const delta = world.sub(camera.position)
    const distance = delta.length()
    const {z} = v(point).applyMatrix4(theatre.matrix).project(camera)
    if (z <= -1 || z >= 1 || distance < 1e-7) return false
    sweepRay.set(camera.position, delta.normalize())
    sweepRay.far = distance - 1e-7
    return !sweepRay.intersectObjects([floor, ...opaqueStock], false).length
  }

  function pick(event) {
    setRay(event)
    const [stockHit] = ray.intersectObjects(opaqueStock, false)
    const [face] = ray.intersectObject(cage.mesh)
    if (stockHit) {
      return {thing: stockHit.object.parent.name}
    }
    if (!face) return
    const tile = cage.triangles[face.faceIndex]
    if (!tile.sourceCorners) return tile
    const [a, b, , d] = tile.sourceCorners
    const along = b.clone().sub(a), across = d.clone().sub(a)
    const nativeRay = ray.ray.clone().applyMatrix4(theatre.matrix.clone().invert())
    const plane = new THREE.Plane().setFromCoplanarPoints(a, b, d)
    const hit = nativeRay.intersectPlane(plane, new THREE.Vector3())
    if (!hit) return tile
    const delta = hit.clone().sub(a)
    const uv = [delta.dot(along) / along.lengthSq(), delta.dot(across) / across.lengthSq()]
    if (!uv.every(value => value >= 0 && value <= 1)) return tile
    return {...tile, finiteFace: {point: hit.toArray(), uv, origin: nativeRay.origin.toArray(),
      direction: nativeRay.direction.toArray(), extent: nativeRay.origin.distanceTo(hit)}}
  }

  function pan(view, dx, dy) {
    const scale = orbitPanScale(view, camera.getEffectiveFOV(), viewport.height)
    // Evaluate the screen basis in native A before any chart mapping.
    const across = v([Math.cos(view.yaw), 0, -Math.sin(view.yaw)])
    const up = v(eyeFrom(view)).sub(v(focusFrom(view))).normalize().cross(across)
    view.transverse = v(view.transverse).addScaledVector(across, -dx * scale).addScaledVector(up, dy * scale).toArray()
  }

  return {render, resize, project, projectLocal, pick, purchaseAt, railVisible, clearSweep, stockBetween, pan, dispose() {
    scene.traverse(object => {
      object.geometry?.dispose()
      for (const material of [object.material].flat()) material?.dispose()
    })
    lamp.shadow.dispose()
    renderer.dispose()
  }}
}

function initialState(key, authorized) {
  const initial = {card: "0", side: "A", purchase: null, note: false, cell: null, history: [],
    whole: true, advance: null, view: initialView(views["0"], "A")}
  if (!authorized) return initial
  try {
    const held = JSON.parse(localStorage.getItem(key))
    if (held && Object.hasOwn(views, held.card) && ["A", "B"].includes(held.side) && Array.isArray(held.history)) {
      const restore = state => ({...state, purchase: state.purchase || null, advance: null,
        view: {...(state.view || initialView(views[state.card], state.side)),
          transverse: state.view?.transverse || [0, 0, 0]}})
      return {...restore(held), history: held.history.map(restore)}
    }
  } catch {
    return initial
  }
  return initial
}

export const ShellAperture = {
  mounted() {
    this.packet = JSON.parse(this.el.dataset.source)
    this.optics = JSON.parse(this.el.dataset.opticalRegistration)
    this.circuit = JSON.parse(this.el.dataset.circuitRegistration)
    this.stage = JSON.parse(this.el.dataset.stageRegistration)
    this.steps = []
    const [low, high] = this.packet.theatre.bounds
    this.span = v(low).distanceTo(v(high))
    const main = this.el.closest("main")
    const {regardScope, custody} = main.dataset
    this.key = `psm:appliance-shell:${regardScope}`
    this.authorized = ["recognized", "session_holding"].includes(custody)
    this.state = initialState(this.key, this.authorized)
    this.abort = new AbortController()
    this.canvas = this.el.querySelector("canvas")
    this.recess = this.el.querySelector("#shell-recess")
    this.wedges = [...this.recess.querySelectorAll("[data-wedge]")]
    this.cob = this.el.querySelector("#shell-cob")
    this.note = this.el.querySelector("#shell-ninth")
    this.exterior = this.el.querySelector("#shell-exterior")
    this.corners = [...this.recess.querySelectorAll("[data-corner]")]
    this.readings = [...this.el.querySelectorAll("[data-regard]")]
    const course = this.el.querySelector("[data-ninth-course]")
    if (course) this.encompassing = new EncompassingCards(course,
      (payload, reply) => this.pushEvent("at-rest-encompassing-read", payload, reply),
      {chart: () => this.state.side, selected: () => this.state.card, changed: () => this.show(), scroll: this.exterior, signal: this.abort.signal})
    const listen = (element, event, action) => element.addEventListener(event, action, {signal: this.abort.signal})
    this.el.addEventListener("pointerdown", event => {
      if (event.isPrimary && event.pointerType === "touch") this.activatedTouch = null
      this.precedingFocus = {button: event.target.closest("button"), id: document.activeElement?.id}
    }, {capture: true, signal: this.abort.signal})
    this.el.addEventListener("touchend", event => {
      if (event.cancelable && event.target.closest("button") === this.activatedTouch?.button) {
        event.preventDefault()
      }
    }, {passive: false, signal: this.abort.signal})
    this.el.addEventListener("click", event => {
      // A restored scroll position can retarget the compatibility click.
      if (event.detail && event.pointerType === "touch" && event.pointerId === this.activatedTouch?.id) {
        event.preventDefault()
        event.stopImmediatePropagation()
        this.activatedTouch = null
      }
    }, {capture: true, signal: this.abort.signal})
    const action = (button, change) => {
      let start
      const run = fromPointer => {
        this.actionFocus = fromPointer && this.precedingFocus?.button === button ?
          this.precedingFocus.id : undefined
        change()
        this.actionFocus = undefined
      }
      listen(button, "pointerdown", event => {
        if (event.isPrimary && event.pointerType === "touch") {
          start = {id: event.pointerId, x: event.clientX, y: event.clientY}
        }
      })
      listen(button, "pointercancel", () => { start = null })
      listen(button, "pointerup", event => {
        const down = start
        start = null
        if (!down || down.id !== event.pointerId ||
            Math.hypot(event.clientX - down.x, event.clientY - down.y) > 6 ||
            document.elementFromPoint(event.clientX, event.clientY)?.closest("button") !== button) return
        this.activatedTouch = {id: event.pointerId, button}
        run(true)
      })
      listen(button, "click", event => run(Boolean(event.detail)))
    }
    try {
      this.theatre = buildTheatre(this.packet, this.canvas, this.recess)
    } catch (error) {
      this.el.querySelector(".shell-fallback").hidden = false
      console.warn("Bug-Eyed Aperture", error)
    }
    this.presentation = new PresentationPurchase(this.el.querySelector("#shell-presentation-grip"),
      this.el.querySelector("#shell-presentation-center"), this.recess,
      () => this.queueUpdate(), () => Boolean(this.theatre) && !this.navigation?.gesture,
      this.abort.signal, () => this.flushUpdate())
    const control = (id, change) => action(this.el.querySelector(`#shell-${id}`), change)
    this.transverseSign = new TransverseSign(this.el, this.circuit, action, {
      seat: () => this.selectSeat(),
      next: () => this.nextCircuitLeg(),
      inverse: () => this.changeCircuit(circuit => ({inverse: !circuit.inverse})),
      fold: () => this.changeCircuit(circuit => ({folded: !circuit.folded})),
      turn: direction => this.turnGlass(direction),
      glass: id => this.readCircuit("glass", id),
      framing: () => this.readCircuit("framing", "what-for"),
      lock: (id, station) => this.readCircuitLock(id, station)
    })
    this.stageSign = new BoundedStageOneSign(this.el, action, {
      begin: () => this.beginStage(),
      card: card => this.stageCard(card),
      detail: detail => this.updateStage(stage => ({detail: stage.detail === detail ? null : detail})),
      tool: tool => this.stageTool(tool),
      phase: phase => this.requestStagePhase(phase),
      affordment: affordment => this.updateStage(() => ({affordment})),
      shoe: () => this.updateStage(stage => ({shoe: !stage.shoe})),
      alongside: () => this.updateStage(() => ({travel: 0})),
      travel: delta => this.stageTravel(delta),
      return: () => this.returnStage()
    }, this.stage)
    control("around-eight", () => this.wholeDiorama())
    control("reciprocal", () => this.changeView(() => this.reciprocate()))
    control("approach", () => this.approach(false))
    control("source-approach", () => this.approach(true))
    control("withdraw", () => this.withdraw())
    control("shake-off", () => this.shakeOff())
    control("advance-thing", () => this.advanceThing(false))
    control("table-center", () => this.advanceThing(true))
    control("stickering", () => this.changeView(() => { this.state.stickering = !this.state.stickering }))
    for (const button of this.corners) {
      const course = this.optics.corners.find(item => item.label === button.dataset.corner)
      button.dataset.sourceFace = course.id
      action(button, () => this.advanceCorner(button.dataset.sourceFace, this.optics.revision))
    }

    for (const button of this.readings) action(button, () => this.regard(button.dataset.regard))
    const takeOrRelease = () => this.tapPurchase(this.state.purchase ||
      railPoint(this.packet.line, this.packet.line.rail.length - 1, 1))
    listen(this.cob, "click", takeOrRelease)
    listen(this.el.querySelector("[data-through]"), "click", () => this.regard(next[this.state.card]))
    listen(this.el.querySelector("[data-sign]"), "click", () => this.changeView(() => this.reciprocate()))
    listen(this.el.querySelector("[data-return]"), "click", () => this.return())
    listen(this.el.querySelector("[data-fold]"), "click", () => this.foldNote())
    for (const button of this.note.querySelectorAll("[data-site-open]")) {
      listen(button, "click", () => this.openSource(button.dataset.siteOpen, button.id))
    }
    for (const button of this.note.querySelectorAll("[data-site]")) {
      listen(button, "click", () => {
        const review = this.state.sourceReview
        if (review && review.locality !== button.dataset.site) {
          this.changeView(() => { this.state.sourceReview = {...review, locality: button.dataset.site} })
        }
      })
    }
    listen(this.note.querySelector("[data-site-return]"), "click", () => this.closeSource())
    if (this.theatre) {
      this.navigation = new ShellNavigation(this.canvas, this.wedges, {
        available: () => !this.presentation.active,
        snapshot: () => this.snapshot(),
        restore: previous => this.restore(previous),
        commit: previous => {
          this.state.history = [...this.state.history, previous].slice(-64)
          this.flushUpdate()
        },
        hover: value => { this.canvas.dataset.purchase = String(value) },
        hit: event => this.theatre.purchaseAt(event),
        take: purchase => this.take(purchase),
        tap: (event, purchase) => this.tapGeometry(event, purchase),
        drag: (dx, dy, pan) => this.drag(dx, dy, pan),
        pinch: factor => {
          this.range(factor)
          this.queueUpdate()
        },
        wheel: delta => this.changeView(() => this.range(wheelOrbitFactor(delta))),
        return: () => this.return()
      }, this.abort.signal)
    }
    for (const wedge of this.wedges) {
      const arm = () => { this.activeWedge = wedge; this.connectWedge() }
      const disarm = () => {
        if (this.activeWedge === wedge) this.activeWedge = null
        this.connectWedge()
      }
      for (const event of ["focus", "pointerenter", "pointerdown"]) listen(wedge, event, arm)
      for (const event of ["blur", "pointerleave"]) listen(wedge, event, disarm)
      listen(wedge, "click", event => {
        if (event.detail && this.navigation?.suppressWedge === wedge.dataset.wedge) return
        const id = wedge.dataset.wedge
        if (this.state.stage) {
          if (id === "left" || id === "right") this.stageWheel(id === "left" ? -1 : 1)
          else this.stageRail(id)
        } else this.changeView(() => this.electWedge(id))
      })
    }
    listen(this.el, "keydown", event => {
      if (event.key === "Escape") {
        event.preventDefault()
        if (!this.presentation.cancel() && !this.navigation?.cancel()) this.return()
      } else if ((event.target === this.canvas || event.target.dataset.wedge) && !event.ctrlKey && !event.metaKey && !event.altKey) {
        if (!(event.target.dataset.wedge && [" ", "Enter"].includes(event.key))) this.keyView(event, takeOrRelease)
      }
    })
    listen(this.el.querySelector("form"), "submit", event => {
      event.preventDefault()
      this.inspect(this.el.querySelector("#shell-cell").value)
    })
    const resize = () => {
      this.theatre?.resize()
      this.presentation.resize()
      this.measureWedges()
      this.show()
    }
    this.observer = new ResizeObserver(resize)
    this.observer.observe(this.canvas)
    this.observer.observe(this.recess)
    listen(window, "scroll", () => this.theatre?.resize())
    this.measureWedges()
    this.show()
  },

  frame() {
    if (this.state.sourceReview?.office === "wedging") return "FOUR"
    return {"0": "EIGHT", "1": "ONE", "3": "THREE", "6": "SIX"}[this.state.card]
  },

  beginRegard() {
    if (this.circuitEntry || this.stageEntry) return
    this.entry ||= {
      snapshot: this.snapshot(), history: this.state.history,
      standing: this.el.closest("main").dataset.standing
    }
  },

  mayChange() {
    return this.theatre && !this.navigation?.gesture && !this.presentation.active
  },

  refuse(message) {
    this.refusal = message
    this.show()
  },

  wholeDiorama() {
    if (!this.mayChange()) return
    this.beginRegard()
    this.changeView(() => {
      this.state.card = "0"
      this.state.note = false
      this.state.view = initialView(views["0"], this.state.side)
      this.state.whole = true
      this.state.advance = null
      this.state.leg = this.state.opticalLeg = null
      this.state.cell = this.state.facet = null
      delete this.state.sourceReview
    })
  },

  advanceCorner(id, revision) {
    if (!this.mayChange()) return
    if (revision !== this.optics.revision || this.optics.geometry_revision !== this.packet.revision) {
      return this.refuse("The EIGHT source revision changed. Recover the current election.")
    }
    if (this.frame() !== "EIGHT") return this.refuse("These entrances are available FROM EIGHT alone.")
    const row = this.optics.corners.find(item => item.id === id)
    if (!row || !row.lower.finite_incidence.every(hit => hit?.inside && hit.parameter > 0 && hit.parameter < 1)) {
      return this.refuse("The current EIGHT face has no admitted bounded optical course.")
    }
    this.beginRegard()
    this.changeView(() => {
      const reverse = this.state.side === "B"
      const [from, target] = [row.lower.origin.a, row.endpoint.a]
      this.state.advance = {kind: "corner", id, label: row.label, revision, frame: "EIGHT",
        source: row.source_face.source,
        side: this.state.side, entry: reverse ? target : from, target: reverse ? from : target,
        direction: reverse ? "DOWN TOWARD" : "UP FROM", joined: false}
    })
  },

  advanceThing(center) {
    if (!this.mayChange()) return
    const id = {"0": "rail", "1": "seat", "3": "table", "6": "six"}[this.state.card]
    if (center && id !== "table") return this.refuse("Table CENTER requires the current native THREE.")
    const thing = this.packet.things[id]
    if (!thing) return this.refuse("The elected Thing has no native source.")
    this.beginRegard()
    this.changeView(() => {
      const target = center ? this.optics.table_center : thing.origin
      const from = eyeFrom(this.state.view)
      this.state.advance = {kind: center ? "table-center" : "thing", id,
        label: center ? "Table CENTER" : this.packet.cards[this.state.card].title,
        source: thing.source, revision: this.optics.revision, frame: this.frame(),
        side: this.state.side, target, from, nativeDirection: v(target).sub(v(from)).normalize().toArray()}
    })
  },

  approach(directed) {
    if (!this.mayChange()) return
    const view = this.state.view
    const from = eyeFrom(view)
    const advance = this.state.advance
    let next, step, joined
    if (!directed) {
      next = {...view}
      rangeOrbit(next, .84, this.span)
      step = "whole"
    } else {
      if (!advance || advance.revision !== this.optics.revision || advance.side !== this.state.side ||
          advance.frame !== this.frame()) return this.refuse("APPROACH requires the current directed ADVANCE.")
      if (advance.kind === "corner" && !advance.joined) {
        next = initialView({eye: advance.entry, focus: advance.target}, "A")
        next.zoom = view.zoom
        step = "NINTH entry"
        joined = true
      } else {
        const direction = v(advance.target).sub(v(from))
        if (direction.length() < .5 - 1e-9) return this.refuse("There is no further clear HALF to this source.")
        const delta = direction.setLength(.5)
        next = {...view, center: v(view.center).add(delta).toArray()}
        step = "HALF"
        joined = advance.joined
      }
    }
    const toward = eyeFrom(next)
    if (v(from).distanceTo(v(toward)) < 1e-9) return this.refuse("The optical station is already at this bound.")
    const blocked = this.theatre.stockBetween(from, toward)
    if (blocked) return this.refuse(`APPROACH stopped at ${blocked}.`)
    this.beginRegard()
    const prior = this.snapshot()
    if (directed) {
      this.state.whole = false
      this.state.advance = {...advance, joined}
    } else this.state.advance = null
    this.state.view = next
    this.state.opticalLeg = {step, from, here: toward, distance: v(from).distanceTo(v(toward))}
    this.steps.push({prior, after: next, side: this.state.side})
    this.commit(prior)
  },

  withdraw() {
    if (!this.mayChange()) return
    const step = this.steps.at(-1)
    if (!step || step.after !== this.state.view || step.side !== this.state.side) {
      return this.refuse("There is no optical Approach to withdraw in the current Regard.")
    }
    this.steps.pop()
    if (this.state.history.at(-1) === step.prior) this.state.history.pop()
    this.restore(step.prior)
    if (this.steps.length) this.steps.at(-1).after = this.state.view
  },

  shakeOff() {
    if (!this.mayChange()) return
    if (this.stageEntry) return this.returnStage()
    if (this.circuitEntry) return this.returnCircuit()
    if (!this.entry) return
    const entry = this.entry
    if (entry.standing !== this.el.closest("main").dataset.standing) {
      return this.refuse("Recover the exact entering Groundward Standing before SHAKING OFF.")
    }
    this.entry = null
    this.steps = []
    this.state.history = entry.history
    this.restore(entry.snapshot)
  },

  beginStage() {
    if (!this.mayChange() || this.stageEntry) return
    const previous = this.snapshot()
    this.stageEntry = {
      snapshot: previous, history: this.state.history, steps: [...this.steps],
      standing: this.el.closest("main").dataset.standing,
      context: this.el.closest("main").dataset.stageContext,
      opticalEntry: this.entry, circuitEntry: this.circuitEntry,
      continuingStep: this.steps.at(-1)?.after === this.state.view
    }
    this.state.stage = {card: "ground", anchor: this.stage.cards.ground.anchor}
    this.commit(previous)
    this.stageSign.title.scrollIntoView({block: "nearest", inline: "nearest"})
    this.stageSign.title.focus({preventScroll: true})
  },

  updateStage(change) {
    if (!this.state.stage) return
    this.changeView(() => {
      this.state.stage = {...this.state.stage, ...change(this.state.stage)}
    })
  },

  stageCard(card) {
    const entry = this.stage.cards[card]
    if (!entry || !this.state.stage || !this.mayChange()) return
    this.changeView(() => {
      this.state.stage = {...this.state.stage, card, anchor: entry.anchor, tool: null, wheel: null, face: null}
      delete this.state.sourceReview
    })
  },

  stageTool(tool) {
    if (!this.state.stage || !this.mayChange()) return
    const stage = this.state.stage
    if (tool === "around" || tool === "swirl") {
      if (stage.tool !== "wedge" && stage.tool !== "around" && stage.tool !== "swirl") {
        return this.refuse("Elect the prepared WEDGE before AROUND ABOUT Regarding.")
      }
      return this.stageWheel(tool === "swirl" ? -1 : 1, tool)
    }
    const previous = this.snapshot()
    let anchor = stage.anchor
    if (tool === "release-needle") {
      if (this.state.sourceReview?.office !== "needle") return this.refuse("No local PRETEND Needle is held.")
      delete this.state.sourceReview
      anchor = this.stage.cards[stage.card].anchor
    } else {
      const office = tool === "wedge" ? "wedging" : "needle"
      this.state.sourceReview = {office, locality: "center", entry: previous}
      anchor = office === "wedging" ? this.stage.wedging.point.a : this.stage.wedging.needle.route.at(-1)
    }
    this.state.stage = {...stage, anchor, tool, wheel: null}
    this.commit(previous)
  },

  stageWheel(delta, tool = null) {
    if (!this.mayChange() || !this.state.stage) return
    const previous = this.snapshot()
    const stage = this.state.stage
    const {source, degrees, limit} = this.stage.wheel
    const current = stage.wheel ?? {index: 0, origin: previous.view}
    const index = current.index + delta
    if (Math.abs(index) > limit) return this.refuse("AROUND ABOUT stops at the registered Wheel index.")
    const pose = initialView({eye: eyeFrom(current.origin), focus: stage.anchor}, "A")
    pose.zoom = current.origin.zoom
    pose.yaw += index * degrees * Math.PI / 180
    const next = index === 0 ? current.origin : pose
    if (this.theatre.clearSweep(this.state.view, next).blocked) {
      return this.refuse("The AROUND ABOUT Wheel interval is blocked by native stock.")
    }
    const from = this.signedStagePoint(eyeFrom(this.state.view)), toward = this.signedStagePoint(eyeFrom(next))
    this.state.view = next
    this.state.stage = {...stage, tool: tool ?? stage.tool,
      wheel: {...current, index}, index: {office: "AROUND ABOUT Wheel", from: current.index,
        toward: index, degrees: delta * degrees, source,
        displacement: v(toward).sub(v(from)).toArray(), extent: v(from).distanceTo(v(toward))}}
    this.commit(previous)
  },

  stageRail(wedge) {
    if (!this.mayChange() || !this.state.stage) return
    const previous = this.snapshot()
    const side = this.state.side
    const start = this.state.purchase
    this.electWedge(wedge)
    if (this.state.railRefusal) {
      const failure = this.state.railRefusal
      this.restore(previous)
      return this.refuse(`Rail stopped at ${failure}.`)
    }
    const finish = this.state.purchase
    this.state.side = side
    const from = this.signedStagePoint(start?.point ?? this.packet.line.original)
    const toward = this.signedStagePoint(finish.point)
    this.state.stage = {...this.state.stage, index: {office: "Signed UP/DOWN Rail",
      from: start?.fraction === 1 ? start.toward : start?.from ?? "cob",
      toward: finish.fraction === 1 ? finish.toward : finish.from,
      extent: v(from).distanceTo(v(toward)), displacement: v(toward).sub(v(from)).toArray(), source: finish.source}}
    this.commit(previous)
  },

  signedStagePoint(point) {
    return this.state.side === "A" ? point : signed(v(point), this.packet.chart).toArray()
  },

  stageTravel(delta) {
    const station = this.state.stage?.travel
    const next = station + delta
    if (!Number.isInteger(station) || !this.stage.alongside.stations[next]) {
      return this.refuse("The finite local ALONGSIDE interval ends at this source station.")
    }
    this.updateStage(() => ({travel: next}))
  },

  requestStagePhase(action) {
    const stage = this.state.stage
    if (!stage || !this.mayChange()) return
    const main = this.el.closest("main")
    const custody = main.dataset.stageContext
    const context = JSON.parse(custody)
    if (context.revision !== this.stage.revision || context.geometry_revision !== this.packet.revision) {
      return this.refuse("Recover both current revisions before the phase election.")
    }
    const history = this.state.history
    const pending = stage.phase?.phase === "pending" || stage.phase?.phase?.endsWith("-refused")
    const request = this.stageRequest = Symbol()
    const chart = this.state.side
    this.pushEvent("at-rest-stage-one-read", {...context, chart, action,
      source: this.stage.phase.source, receiver: this.stage.phase.receiver,
      elected: action !== "pending", pending}, ({reading, refusal}) => {
      if (request !== this.stageRequest || this.state.stage !== stage || this.state.history !== history ||
          this.state.side !== chart || main.dataset.stageContext !== custody || !this.mayChange()) return
      this.stageRequest = null
      if (!reading || reading.revision !== context.revision ||
          reading.geometry_revision !== context.geometry_revision ||
          reading.turn !== context.turn || reading.draft_digest !== context.draft_digest) {
        return this.refuse(`Phase refused · ${refusal?.replaceAll("_", " ") || "source changed"}.`)
      }
      this.updateStage(() => ({phase: reading, affordment: action === "opening" ? null : action}))
    })
  },

  returnStage() {
    const entry = this.stageEntry
    if (!entry || !this.mayChange()) return
    const main = this.el.closest("main")
    if (entry.standing !== main.dataset.standing || entry.context !== main.dataset.stageContext) {
      return this.refuse("Recover the entering Holding, TURN and draft source before SHAKING OFF.")
    }
    this.stageRequest = null
    this.stageEntry = null
    this.entry = entry.opticalEntry
    this.circuitEntry = entry.circuitEntry
    this.steps = entry.steps
    this.state.history = entry.history
    this.restore(entry.snapshot)
    if (entry.continuingStep) this.steps[this.steps.length - 1] = {...this.steps.at(-1), after: this.state.view}
  },

  selectSeat() {
    const {id, source} = this.circuit.seat
    this.readCircuit("seat", id, {source})
  },

  nextCircuitLeg() {
    const next = this.circuit.legs[(this.state.circuit?.leg ?? -1) + 1]
    if (next) this.readCircuit("leg", next.id)
  },

  readCircuitLock(id, station) {
    const {endpoint, station: current} = this.state.circuit
    this.readCircuit("lock", id ?? endpoint ?? "from", {station: station ?? current ?? 0})
  },

  readCircuit(office, id, fields = {}) {
    if (!this.mayChange() || (office !== "seat" && !this.state.circuit)) return
    const chart = this.state.side
    const {revision, geometry_revision} = this.circuit
    if (this.el.closest("main").dataset.build !== revision || this.packet.revision !== geometry_revision) {
      return this.refuse("Recover the current build and geometry before Selectioning.")
    }
    const query = {...fields, office, id, chart, revision, geometry_revision}
    const key = JSON.stringify(query)
    if (this.circuitRequest?.key === key) return
    const previous = this.snapshot()
    const pending = {
      key, history: this.state.history, view: this.state.view, side: chart,
      standing: this.el.closest("main").dataset.standing
    }
    this.circuitRequest = pending
    this.pushEvent("at-rest-circuit-read", query, ({reading, refusal}) => {
      if (this.circuitRequest !== pending) return
      this.circuitRequest = null
      if (!this.mayChange() || this.state.history !== pending.history ||
          this.state.view !== pending.view || this.state.side !== pending.side ||
          this.el.closest("main").dataset.standing !== pending.standing ||
          previous.presentationOffset.some((value, index) => value !== this.presentation.offset[index])) return
      if (!reading || reading.id !== id || reading.office !== office || reading.chart !== chart ||
          reading.revision !== revision || reading.geometry_revision !== geometry_revision) {
        return this.refuse(`The transverse read refused · ${refusal?.replaceAll("_", " ") || "source changed"}.`)
      }
      if (office === "seat" && reading.source !== this.circuit.seat.source) {
        return this.refuse("The native Seat source has changed.")
      }
      this.openCircuitReading(reading, previous, pending.standing)
    })
  },

  openCircuitReading(reading, previous, standing) {
    const newCircuit = !this.circuitEntry
    this.circuitEntry ||= {
      snapshot: previous, history: this.state.history, steps: [...this.steps], standing,
      continuingStep: this.steps.at(-1)?.after === this.state.view
    }
    const prior = this.state.circuit || {leg: -1, endpoint: null, station: null}
    const circuit = {...prior, reading, turn: 0, inverse: false, folded: false}
    if (reading.office === "seat") {
      const from = eyeFrom(this.state.view)
      const target = reading.anchor
      Object.assign(circuit, {leg: -1, selection: reading.id})
      this.state.advance = {kind: "transverse-seat", id: reading.id, label: reading.title, source: reading.source,
        revision: reading.revision, frame: this.frame(), side: this.state.side, from, target,
        direction: "ADVANCING-MENTING", nativeDirection: v(target).sub(v(from)).normalize().toArray()}
      this.state.opticalLeg = null
    }
    if (reading.office === "leg") circuit.leg = reading.order - 1
    if (reading.office === "lock") Object.assign(circuit, {endpoint: reading.id, station: reading.station})
    this.state.circuit = circuit
    this.commit(previous)
    // Show the source Sign in the exterior flow without moving the Diorama.
    const heading = this.transverseSign.title
    heading.scrollIntoView({block: "nearest", inline: "nearest"})
    if (newCircuit) heading.focus({preventScroll: true})
  },

  changeCircuit(change) {
    if (!this.state.circuit) return
    this.changeView(() => {
      const circuit = this.state.circuit
      this.state.circuit = {...circuit, ...change(circuit)}
    })
  },

  turnGlass(direction) {
    if (this.state.circuit?.reading.office !== "glass") return
    this.changeCircuit(circuit => ({turn: (circuit.turn + direction + 4) % 4}))
  },

  returnCircuit() {
    const entry = this.circuitEntry
    if (entry.standing !== this.el.closest("main").dataset.standing) {
      return this.refuse("Recover the entering Groundward Standing before SHAKING OFF.")
    }
    this.circuitEntry = null
    this.steps = entry.steps
    this.state.history = entry.history
    this.restore(entry.snapshot)
    if (entry.continuingStep) {
      this.steps[this.steps.length - 1] = {...this.steps.at(-1), after: this.state.view}
    }
  },

  queueUpdate() {
    this.updateFrame ||= requestAnimationFrame(() => {
      this.updateFrame = null
      this.show()
    })
  },

  flushUpdate() {
    if (!this.updateFrame) return
    this.show()
  },

  openSource(office, focus) {
    if (!this.theatre || this.state.sourceReview || this.navigation?.gesture) return
    if (office === "needle" && this.state.card !== "1") return
    const entry = {...this.snapshot(), focus}
    this.state.sourceReview = {office, locality: "center", entry}
    this.commit(entry)
    this.note.querySelector("[data-site=center]").focus({preventScroll: true})
  },

  closeSource() {
    const review = this.state.sourceReview
    if (!review) return
    const start = this.state.history.findLastIndex(item => !item.sourceReview)
    if (start >= 0) this.state.history.splice(start)
    else this.state.history = []
    this.restore(review.entry)
  },

  foldNote() {
    if (this.state.sourceReview) this.closeSource()
    this.state.note = false
    this.show()
    this.cob.focus()
  },

  toggleNote() {
    if (this.state.sourceReview) this.foldNote()
    else this.changeView(() => { this.state.note = !this.state.note })
  },

  updateSourceReading() {
    const review = this.state.sourceReview
    const source = this.packet.wedging_needle
    const section = this.note.querySelector("#shell-site-reading")
    this.note.toggleAttribute("data-source-open", Boolean(review))
    section.hidden = !review
    this.note.querySelector("[data-site-return]").hidden = !review
    this.note.querySelector("[data-return]").textContent = review ? "Previous Regard" : "Return"
    const opener = this.note.querySelector("#shell-source-regarding")
    opener.hidden = Boolean(review)
    opener.querySelector("[data-site-open=needle]").hidden = this.state.card !== "1"
    if (!review) return

    const needle = review.office === "needle"
    const side = this.state.side.toLowerCase()
    const locality = reviewLocality(source, review)
    const [x, y, z] = round(locality.point[side])
    const station = source.needle.station
    const [forward, reverse] = source.needle.blocked
    const course = source.needle.addresses.map(address => address.slice(address.lastIndexOf("/"))).join(" → ")
    const axis = source.wedging.seam[0][1]
    const lower = source.wedging.waist_seam[0][1]
    const {a, b} = source.localities.center.point

    for (const control of section.querySelectorAll("[data-site]")) {
      control.setAttribute("aria-pressed", String(control.dataset.site === review.locality))
    }
    section.querySelector("[data-site-heading]").textContent = needle ?
      "PRETEND Needle · TOWARD Footholding-ing" : "Monitor FOUR and HERE Square WEDGE"
    section.querySelector("[data-site-address]").textContent =
      `${locality.label} · ${this.state.side} [${x}, ${y}, ${z}]` +
      (locality.address ? ` · [${locality.address.join(", ")}]` : "")
    section.querySelector("[data-site-read]").textContent = needle ?
      `Shaft and Groundward tie are separate. ONWARD → Valve → UPSTANDING at ${course}. Dashed continuation is prospective.` :
      `Held NINTH CENTER [${round(side === "a" ? a : b)}]. Reliable hinge Y=${axis}, +${source.wedging.degrees}° along XT. Seated WEDGE Y=${lower.toFixed(2)}, +${source.wedging.waist_degrees}°.`
    section.querySelector("[data-site-refusal]").textContent = needle ?
      `Station 24 · forward stop Y=${forward[1]} · reverse stop Y=${reverse[1].toFixed(2)} · intact Pan, margin ${station.margin.toFixed(2)}.` :
      `Lip discrepancy ${source.wedging.lip_discrepancy.toFixed(9)}. PINNING and mounted clearance remain open.`
    section.querySelector("[data-site-optics]").textContent =
      `Finite Monitor · Eye ${finiteIncidence(locality.eye.monitor)} · Light ${finiteIncidence(locality.light.monitor)}.`
  },

  snapshot() {
    const {history, ...current} = this.state
    const focus = this.actionFocus ?? (this.el.contains(document.activeElement) ? document.activeElement.id : null)
    return {...current, focus, exteriorScroll: this.exterior.scrollTop, presentationOffset: [...this.presentation.offset],
      view: {...current.view, center: [...current.view.center],
      transverse: [...current.view.transverse]}}
  },

  restore(previous) {
    this.stageRequest = null
    this.circuitRequest = null
    const {focus, exteriorScroll = 0, presentationOffset = [0, 0], ...state} = previous
    this.presentation.fit(presentationOffset)
    this.state = {...state, history: this.state.history}
    this.refusal = null
    this.show()
    this.exterior.scrollTop = exteriorScroll
    if (focus) this.el.querySelector(`#${CSS.escape(focus)}`)?.focus({preventScroll: true})
  },

  commit(previous) {
    this.state.history = [...this.state.history, previous].slice(-64)
    this.refusal = null
    this.show()
  },

  changeView(change) {
    if (!this.mayChange()) return
    const previous = this.snapshot()
    change()
    this.commit(previous)
  },

  moveView(change) {
    const previous = this.state.view
    const proposed = {...previous, center: [...previous.center], transverse: [...previous.transverse]}
    change(proposed)
    const {view, blocked} = this.theatre.clearSweep(previous, proposed)
    this.state.view = view
    this.state.blocked = blocked
    this.state.opticalLeg = null
    delete this.state.railRefusal
    const hemisphere = Math.cos(view.yaw)
    if (Math.abs(hemisphere) > 1e-7) this.state.side = hemisphere < 0 ? "A" : "B"
    this.state.advance = null
    if (this.state.stage?.wheel) this.state.stage = {...this.state.stage, wheel: null}
  },

  range(factor) {
    this.state.whole = false
    this.moveView(view => rangeOrbit(view, factor, this.span))
  },

  drag(dx, dy, pan) {
    const gesture = this.navigation?.gesture
    if (gesture && this.state.stage?.shoe) {
      if (this.tractionGesture !== gesture) this.tractionMagnitude = 0
      this.tractionGesture = gesture
      const {motion, magnitude} = tractionInput([dx, dy], this.tractionMagnitude, this.stage.traction.coefficients)
      dx = motion[0]
      dy = motion[1]
      this.tractionMagnitude = magnitude
    }
    if (pan) this.state.whole = false
    this.moveView(view => {
      if (pan) this.theatre.pan(view, dx, dy)
      else pivotOrbit(view, dx, dy, ...this.stageSize)
    })
    this.queueUpdate()
  },

  reciprocate() {
    const offset = this.state.side === "A" ? Math.PI : -Math.PI
    this.moveView(view => { view.yaw += offset })
    this.state.advance = null
  },

  keyView(event, takeOrRelease) {
    const keys = {ArrowLeft: [-24, 0], ArrowRight: [24, 0], ArrowUp: [0, 24], ArrowDown: [0, -24]}
    const direction = keys[event.key]
    if (direction && this.state.stage && !event.shiftKey) {
      if (direction[0]) this.stageWheel(Math.sign(direction[0]))
      else this.stageRail(event.key === "ArrowUp" ? "up" : "down")
    } else if (direction) this.changeView(() => this.drag(...direction, event.shiftKey || Boolean(event.target.dataset.wedge)))
    else if (event.key === "PageUp") this.changeView(() => this.range(0.84))
    else if (event.key === "PageDown") this.changeView(() => this.range(1 / 0.84))
    else if (event.key === "+" || event.key === "=") this.changeView(() => {
      this.state.whole = false
      this.state.view.zoom = Math.min(4, this.state.view.zoom * 1.2)
    })
    else if (event.key === "-") this.changeView(() => {
      this.state.whole = false
      this.state.view.zoom = Math.max(0.4, this.state.view.zoom / 1.2)
    })
    else if (event.key.toLowerCase() === "r") this.changeView(() => this.reciprocate())
    else if (event.key.toLowerCase() === "i") this.changeView(() => { this.state.note = !this.state.note })
    else if (event.key === " " || event.key === "Enter") takeOrRelease()
    else if (event.key === "Home") this.return()
    else return
    event.preventDefault()
  },

  take(purchase) {
    this.state.purchase = purchase
    this.state.advance = null
    this.state.opticalLeg = null
    const view = this.state.view
    const eye = v(eyeFrom(view))
    const relative = eye.sub(v(purchase.point).add(v(view.transverse)))
    if (relative.lengthSq() > 1e-12) {
      view.center = [...purchase.point]
      view.range = relative.length()
      const baseYaw = Math.atan2(relative.x, relative.z)
      view.yaw = baseYaw + Math.round((view.yaw - baseYaw) / (2 * Math.PI)) * 2 * Math.PI
      view.elevation = Math.asin(relative.y / view.range)
      this.state.side = Math.cos(view.yaw) <= 0 ? "A" : "B"
    }
  },

  electWedge(wedge) {
    if (wedge === "left" || wedge === "right") {
      this.drag(wedge === "left" ? -52 : 52, 0, true)
      return
    }
    const line = this.packet.line
    const held = this.state.purchase
    const delta = wedge === "up" ? 1 : -1
    let station = line.rail.length
    if (held) {
      const position = held.segment + held.fraction
      station = delta > 0 ? Math.floor(position + 1e-8) + 1 : Math.ceil(position - 1e-8) - 1
    }
    if (station < 0 || station > line.rail.length) {
      this.state.railRefusal = "the end of the Rail"
      return
    }
    const segment = Math.min(station, line.rail.length - 1)
    const purchase = railPoint(line, segment, station - segment)
    if (!this.theatre.railVisible(purchase.point)) {
      this.state.railRefusal = "the current Rail sightline"
      return
    }
    this.state.blocked = null
    delete this.state.railRefusal
    this.take(purchase)
  },

  measureWedges() {
    const origin = this.recess.getBoundingClientRect()
    const stage = this.canvas.getBoundingClientRect()
    this.stageSize = [stage.width, stage.height]
    this.recessOrigin = [origin.left - stage.left, origin.top - stage.top]
    this.wedgePoints = new Map(this.wedges.map(wedge => {
      const facet = wedge.getBoundingClientRect()
      return [wedge, [facet.left + facet.width / 2 - origin.left, facet.top + facet.height / 2 - origin.top]]
    }))
    this.signBelow = this.el.querySelector("#shell-exterior").getBoundingClientRect().top >= stage.bottom
  },

  connectWedge() {
    const tether = this.el.querySelector("#shell-wedge-line")
    const show = this.activeWedge && this.theatre
    tether.hidden = !show
    if (!show) return
    const [startX, startY] = this.wedgePoints.get(this.activeWedge)
    const [x, y, z] = this.theatre.projectLocal(this.state.purchase?.point || this.packet.line.original)
    if (!Number.isFinite(x) || !Number.isFinite(y) || Math.abs(z) >= 1) { tether.hidden = true; return }
    const dx = clamp(x, 0, this.stageSize[0]) - this.recessOrigin[0] - startX
    const dy = clamp(y, 0, this.stageSize[1]) - this.recessOrigin[1] - startY
    tether.style.width = `${Math.hypot(dx, dy)}px`
    tether.style.transform = `translate(${startX}px, ${startY}px) rotate(${Math.atan2(dy, dx)}rad)`
  },

  tapPurchase(purchase) {
    this.changeView(() => {
      const previous = this.state.purchase
      if (previous && v(previous.point).distanceTo(v(purchase.point)) < 1e-6) {
        this.state.purchase = null
        this.state.advance = null
      }
      else this.take(purchase)
    })
  },

  tapGeometry(event, purchase) {
    if (purchase) {
      this.tapPurchase(purchase)
      return
    }
    const hit = this.theatre.pick(event)
    const cards = {"seat": "1", "table": "3", "six": "6"}
    if (hit?.thing === "ninth-perch") this.toggleNote()
    else if (hit?.thing === this.circuit.seat.id) this.selectSeat()
    else if (cards[hit?.thing]) this.regard(cards[hit.thing])
    else if (hit?.cell) {
      if (this.state.stage && hit.finiteFace) {
        this.updateStage(() => ({anchor: hit.finiteFace.point, face: {...hit.finiteFace,
          id: hit.face, reciprocal: signed(v(hit.finiteFace.point), this.packet.chart).toArray()}}))
      } else this.inspect(hit.cell, hit.face)
    }
  },

  regard(card) {
    if (!Object.hasOwn(views, card) || !this.mayChange()) return
    if (this.state.card === card) {
      this.toggleNote()
      return
    }
    this.beginRegard()
    const previous = this.snapshot()
    this.state.leg = {from: this.state.card, toward: card}
    this.state.card = card
    this.state.whole = card === "0"
    this.state.advance = null
    this.state.opticalLeg = null
    delete this.state.sourceReview
    this.state.cell = null
    this.state.facet = null
    if (!this.state.purchase) this.state.view = initialView(views[card], this.state.side)
    this.state.blocked = null
    this.commit(previous)
  },

  return() {
    this.stageRequest = null
    if (this.stageEntry && this.state.history.at(-1) === this.stageEntry.snapshot) return this.returnStage()
    this.circuitRequest = null
    if (this.circuitEntry && this.state.history.at(-1) === this.circuitEntry.snapshot) {
      return this.returnCircuit()
    }
    const previous = this.state.history.pop()
    if (previous === this.steps.at(-1)?.prior) this.steps.pop()
    if (this.state.history.length <= this.entry?.history.length) this.entry = null
    if (previous) this.restore(previous)
    else this.show()
  },

  inspect(id, facet = null) {
    if (!this.packet.cells.some(cell => cell.id === id)) return
    const previous = this.snapshot()
    Object.assign(this.state, {cell: id, facet, note: true})
    this.commit(previous)
  },

  show() {
    if (this.updateFrame) cancelAnimationFrame(this.updateFrame)
    this.updateFrame = null
    const state = this.state
    const card = this.packet.cards[state.card]
    const standing = JSON.parse(this.el.closest("main").dataset.standing)
    const authorized = ["recognized", "session_holding"].includes(standing.identity)
    if (authorized && !this.navigation?.gesture && !this.presentation.active && !this.entry && !this.circuitEntry && !this.stageEntry) {
      try { localStorage.setItem(this.key, JSON.stringify(state)) } catch { /* Require only an available browser store. */ }
    }
    this.el.dataset.card = state.card
    this.el.dataset.side = state.side
    this.el.querySelector("[data-address]").textContent = `${card.number} · ${card.title}`
    this.el.querySelector("[data-signed]").textContent = state.side === "A" ? "A · FROM HERE" : "B · FROM OVER ACROSS THERE"
    this.el.dataset.held = String(Boolean(state.purchase))
    this.el.querySelector("[data-cob-action]").textContent = state.purchase ? "Release COB hold" : "Take up COB"
    const stopped = state.railRefusal || state.blocked
    this.el.querySelector("[data-purchase-status]").textContent = stopped ?
      `Regard stopped at ${stopped}` : state.purchase ?
        `Held at ${state.purchase.from} → ${state.purchase.toward}` : ""
    this.el.querySelector("[data-note-title]").textContent = card.title
    this.el.querySelector("[data-note]").textContent = readings[state.card]
    this.el.querySelector("[data-sign]").textContent = state.side === "A" ? "Regard B" : "Regard A"
    this.el.querySelector("#shell-reciprocal").textContent = state.side === "A" ? "Regard B" : "Regard A"
    this.el.querySelector("#shell-shake-off").hidden = !(this.entry || this.circuitEntry || this.stageEntry)
    this.el.querySelector("#shell-table-center").hidden = state.card !== "3"
    const frame = this.frame()
    const advance = state.advance
    for (const button of this.corners) {
      button.hidden = frame !== "EIGHT"
      button.setAttribute("aria-pressed", String(button.dataset.sourceFace === advance?.id))
    }
    this.el.querySelector("#shell-optical-status").textContent = this.refusal ||
      (state.opticalLeg ? `${state.opticalLeg.step} · HERE [${round(state.opticalLeg.here).join(", ")}]` :
        advance ? `ADVANCED · ${advance.label}${advance.direction ? " · " + advance.direction : ""}` : "")
    const sticker = this.el.querySelector("#shell-sticking-read")
    sticker.hidden = !state.stickering
    if (state.stickering) {
      sticker.textContent = advance ? `${advance.label} · ${advance.source || advance.id} · ${state.side}` :
        `${card.title} · FROM NINTH · ${this.packet.perch.source} · ${state.side}`
    }
    this.el.querySelector("#shell-stickering").setAttribute("aria-expanded", String(Boolean(state.stickering)))
    const through = this.el.querySelector("[data-through]")
    through.hidden = !next[state.card]
    if (!through.hidden) through.textContent = `TOWARD ${this.packet.cards[next[state.card]].number}`
    this.note.hidden = !state.note || Boolean(state.circuit || state.stage)
    this.transverseSign.show(state.stage ? null : state.circuit, state.side)
    this.stageSign.show(state.stage, state.side)
    this.cob.setAttribute("aria-pressed", String(Boolean(state.purchase)))
    this.updateSourceReading()
    const cell = this.packet.cells.find(cell => cell.id === state.cell)
    const leg = state.leg
    const points = leg ? [this.packet.cards[leg.from].origin, this.packet.cards[leg.toward].origin] :
      this.packet.line.chain[0].A
    const report = state.side === "A" ? points : points.map(point => signed(v(point), this.packet.chart).toArray())
    const extent = v(points[0]).distanceTo(v(points[1]))
    this.el.querySelector("[data-census]").textContent = cell ?
      `${state.facet || cell.id} · ${state.side} [${round(state.side === "A" ? cell.center : cell.frameB).join(", ")}]` :
      `512 addresses · EQUALIZING ${state.side} · ${round(report[0])} → ${round(report[1])} · extent ${extent.toFixed(4)}`
    this.el.querySelector("[data-custody-read]").textContent = authorized ?
      `Groundward · TURN ${standing.turn} · Holding ${standing.holding ? "verified" : "available"}` :
      "Groundward · return through the ordinary entrance"
    for (const button of this.readings) button.setAttribute("aria-pressed", String(button.dataset.regard === state.card))
    const offset = this.presentation.offset
    const courseAnchor = this.encompassing?.reading?.anchor
    const witness = this.theatre?.render(state, offset, courseAnchor)
    if (!witness) return
    const clippedEdges = Object.entries(witness.clipping.viewport).filter(([, count]) => count > 0).map(([edge]) => edge)
    const viewportRead = this.el.querySelector("[data-viewport-status]")
    viewportRead.textContent = clippedEdges.length ? `EIGHT · viewport edge: ${clippedEdges.join(", ")}` : ""
    const underReading = this.el.querySelector("[data-underside-read]")
    underReading.hidden = !witness.flooring.fromUnder
    underReading.textContent = witness.flooring.fromUnder ?
      "DOWN UNDER · two Squares, Seat back, WAISTBAND, Gallery and terrestrial Projectioning. Fitted joins remain open." : ""
    this.connectWedge()
    const signTie = this.el.querySelector("#shell-sign-tie")
    const [width, height] = this.stageSize
    const [sx, sy, sz] = this.theatre.projectLocal(courseAnchor || state.stage?.anchor || state.circuit?.reading.anchor || advance?.target || witness.offering)
    const x = clamp(sx, 0, width), y = clamp(sy, 0, height)
    const [dx, dy] = this.signBelow ? [0, height - y] : [width - x, 0]
    signTie.hidden = !(state.note || state.stickering || advance || state.circuit || state.stage || courseAnchor) || !Number.isFinite(sz) || Math.abs(sz) >= 1
    if (!signTie.hidden) {
      signTie.style.width = `${Math.hypot(dx, dy)}px`
      signTie.style.transform = `translate(${x}px, ${y}px) rotate(${Math.atan2(dy, dx)}rad)`
    }
    this.el.dataset.witness = JSON.stringify({
      revision: this.packet.revision, address: state.card, side: state.side, phase: witness.phase,
      projectionPitch: this.packet.theatre.cutaway.pitch, cut: witness.cut, eye: witness.eye,
      cells: this.packet.addresses, visibleFacets: witness.visibleFacets, sectionFacets: witness.sectionFacets, cob: round(witness.local.toArray()),
      leg: leg && {...leg, points: report.map(round), chord: extent},
      view: state.view, nativeEye: eyeFrom(state.view), purchase: state.purchase, blocked: state.blocked,
      aperture: [witness.principal, witness.principal], viewport: this.stageSize.map(Math.round),
      stageOne: {frame, whole: state.whole, advance, leg: state.opticalLeg || null,
        protectedBounds: witness.protectedBounds},
      presentation: {offset, camera: witness.camera, cobPixel: this.theatre.projectLocal(witness.local)},
      ...(state.stage && {enrichedStageOne: state.stage}),
      ...(state.circuit && {circuit: {
        office: state.circuit.reading.office, id: state.circuit.reading.id, leg: state.circuit.leg,
        revision: state.circuit.reading.revision, geometry_revision: state.circuit.reading.geometry_revision,
        side: state.side, turn: state.circuit.turn, inverse: state.circuit.inverse, folded: state.circuit.folded,
        selection: state.circuit.selection, signed: state.circuit.reading.signed?.[state.side] || null,
        anchor: state.circuit.reading.anchor
      }}),
      flooring: witness.flooring, illumination: witness.illumination,
      clipping: {...witness.clipping, stockStop: state.blocked || null}, railRefusal: state.railRefusal,
      sourceReview: state.sourceReview ? {
        office: state.sourceReview.office, locality: state.sourceReview.locality,
        signedPoint: reviewLocality(this.packet.wedging_needle, state.sourceReview).point[state.side.toLowerCase()]
      } : null,
      reciprocal: this.packet.reciprocal, selectedCell: state.cell, selectedFacet: state.facet
    })
  },

  disconnected() {
    this.encompassing?.disconnected()
    this.stageRequest = null
    this.circuitRequest = null
  },

  reconnected() {
    this.show()
  },

  destroyed() {
    this.circuitRequest = null
    if (this.updateFrame) cancelAnimationFrame(this.updateFrame)
    this.observer.disconnect()
    this.abort.abort()
    this.theatre?.dispose()
  }
}
