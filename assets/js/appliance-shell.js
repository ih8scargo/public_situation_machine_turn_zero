import * as THREE from "three"
import {Line2} from "three/addons/lines/Line2.js"
import {LineGeometry} from "three/addons/lines/LineGeometry.js"
import {LineMaterial} from "three/addons/lines/LineMaterial.js"
import {orbitPanScale, pivotOrbit, rangeOrbit, wheelOrbitFactor} from "./at-rest-orbit"
import {ShellNavigation, eyeFrom, focusFrom, initialView, railPoint} from "./appliance-shell-navigation"
import {reviewLocality, shellSourceReadings} from "./appliance-shell-sources"
import {PresentationPurchase, shiftPresentation} from "./appliance-presentation"
import fourSquares from "./appliance-four-squares.json"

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

const isFourReview = review => review?.office === "four-squares"
const fourSquare = review => isFourReview(review) ?
  fourSquares.find(square => square.id === review.locality) : null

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

  function tile(polygon, cell, interfaceName, face, section = false) {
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
        phase: packet.phases[interfaceName], middle, normal})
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
      tile(kept, cell, address, `${cell.id}/face/${axes[axis]}/${sign}`)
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
  const approachString = stroke([packet.perch.origin, packet.perch.origin], 0xf9d187)
  approachString.material.depthTest = false
  approachString.renderOrder = 9
  theatre.add(approachString)
  const a = new THREE.Matrix4()
  const b = new THREE.Matrix4().makeBasis(...packet.chart.basis.map(v))
  b.setPosition(v(packet.chart.table).sub(v(packet.chart.native).applyMatrix4(b)))
  theatre.matrixAutoUpdate = false
  const shelf = new THREE.Color(), base = new THREE.Color()
  const ray = new THREE.Raycaster()
  const sweepRay = new THREE.Raycaster()
  let currentPurchase

  const fourOutlines = new Map(fourSquares.map(square => {
    const points = square.corners
    const group = new THREE.Group()
    const face = outline(points, 0xf7ce83, 1)
    const crossed = [stroke([points[0], points[2]], 0xf7ce83, .82),
      stroke([points[3], points[1]], 0x92ded0, .9)]
    for (const object of [face, ...crossed]) {
      object.material.depthTest = false
      object.renderOrder = 9
      group.add(object)
    }
    theatre.add(group)
    return [square.id, group]
  }))
  const squareCorner = new THREE.Mesh(new THREE.OctahedronGeometry(.055),
    new THREE.MeshBasicMaterial({color: 0xffd37f, depthTest: false}))
  squareCorner.renderOrder = 10
  theatre.add(squareCorner)

  function render(state, presentation, approach) {
    const bounds = canvas.getBoundingClientRect()
    if (!bounds.width || !bounds.height) return
    const width = Math.round(bounds.width), height = Math.round(bounds.height)
    const aspect = width / height
    renderer.setSize(width, height, false)
    const comparison = fourSquare(state.sourceReview)
    const stage = state.sourceReview?.stage
    const from = comparison && comparison.pose[state.side === "A" ? "from" : "toward"]
    const target = comparison && comparison.pose[stage].focus
    for (const [id, group] of fourOutlines) group.visible = comparison?.id === id
    squareCorner.visible = Boolean(comparison)
    if (comparison) squareCorner.position.copy(v(comparison.readback.a))
    const nativeEye = v(from?.eye ?? eyeFrom(state.view))
    let eye = nativeEye
    const nativeFocus = v(target ?? focusFrom(state.view))
    let focus = nativeFocus
    const up = comparison ? v(comparison.basis[1]) : new THREE.Vector3(0, 1, 0)
    if (state.side === "B") {
      eye = signed(nativeEye, packet.chart)
      focus = signed(focus, packet.chart)
      up.copy(comparison ? signed(up, packet.chart).sub(signed(v([0, 0, 0]), packet.chart)) : v(packet.chart.basis[1]))
    }
    // Expand the viewing window about the principal square without moving the Eye or the scene.
    const principal = recess.getBoundingClientRect().width || Math.min(width, height)
    camera.fov = THREE.MathUtils.radToDeg(2 * Math.atan(height / principal * Math.tan(THREE.MathUtils.degToRad(43 / 2))))
    camera.zoom = comparison ? 1 : state.view.zoom
    camera.position.copy(eye)
    camera.up.copy(up)
    camera.aspect = aspect
    camera.lookAt(focus)
    camera.updateProjectionMatrix()
    shiftPresentation(camera, presentation, width, height)
    theatre.matrix.copy(state.side === "B" ? b : a)
    theatre.matrixWorldNeedsUpdate = true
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
    const local = v(state.purchase?.point || packet.line.original)
    cob.position.copy(local)
    globe.material.emissiveIntensity = state.purchase ? .88 : .48
    rail.material.linewidth = state.purchase ? 3.6 : 2.7
    rail.material.resolution.set(width, height)
    sign.visible = Boolean(state.purchase)
    marker.position.copy(v(card.origin))
    const offering = v(packet.perch.origin).addScaledVector(v(packet.perch.readable.normal), .5)
    tether.visible = state.note
    const tetherPoints = tether.geometry.attributes.position
    for (const [index, point] of [v(card.origin), v(packet.perch.origin), offering].entries()) {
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
    const sourcePhase = packet.seam_curve.map(v)
    const curvature = sourcePhase.slice(1).reduce((sum, point, i) => sum + point.distanceTo(sourcePhase[i]), 0)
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
    readSource(isFourReview(state.sourceReview) ? null : state.sourceReview, camera, width, height)
    approachString.visible = Boolean(approach)
    if (approach) {
      const line = approachString.geometry.attributes.position
      line.setXYZ(1, ...approach.target)
      line.needsUpdate = true
      approachString.geometry.computeBoundingSphere()
    }
    renderer.render(scene, camera)
    return {local, offering, phase, cut: cage.datum, visibleFacets: cage.triangles.length,
      camera: {aspect, zoom: camera.zoom, fov: camera.fov, eye: eye.toArray(),
        direction: camera.getWorldDirection(new THREE.Vector3()).toArray(), up: camera.up.toArray()},
      renderedCOB: project(local),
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
    for (let i = 0; i < positions.count; i++) {
      point.fromBufferAttribute(positions, i).applyMatrix4(theatre.matrix).applyMatrix4(camera.matrixWorldInverse)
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

  function project(point) {
    const p = v(point).applyMatrix4(theatre.matrix).project(camera)
    const aperture = canvas.parentElement.getBoundingClientRect()
    const rect = canvas.getBoundingClientRect()
    return [rect.left - aperture.left + (p.x + 1) * rect.width / 2,
      rect.top - aperture.top + (1 - p.y) * rect.height / 2, p.z]
  }

  function setRay(event) {
    const rect = canvas.getBoundingClientRect()
    ray.setFromCamera(new THREE.Vector2(
      (event.clientX - rect.left) / rect.width * 2 - 1,
      1 - (event.clientY - rect.top) / rect.height * 2
    ), camera)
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
    const aperture = canvas.parentElement.getBoundingClientRect()
    const pointer = new THREE.Vector2(event.clientX - aperture.left, event.clientY - aperture.top)
    let nearest
    for (let index = 0; index < route.length - 1; index++) {
      const [x1, y1, z1] = project(route[index])
      const [x2, y2, z2] = project(route[index + 1])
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
    return face && cage.triangles[face.faceIndex]
  }

  function pan(view, dx, dy) {
    const scale = orbitPanScale(view, camera.getEffectiveFOV(), canvas.clientHeight)
    // Evaluate the screen basis in native A before any chart mapping.
    const across = v([Math.cos(view.yaw), 0, -Math.sin(view.yaw)])
    const up = v(eyeFrom(view)).sub(v(focusFrom(view))).normalize().cross(across)
    view.transverse = v(view.transverse).addScaledVector(across, -dx * scale).addScaledVector(up, dy * scale).toArray()
  }

  return {render, project, pick, purchaseAt, railVisible, clearSweep, pan, dispose() {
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
    view: initialView(views["0"], "A")}
  if (!authorized) return initial
  try {
    const held = JSON.parse(localStorage.getItem(key))
    if (held && Object.hasOwn(views, held.card) && ["A", "B"].includes(held.side) && Array.isArray(held.history)) {
      const restore = state => ({...state, purchase: state.purchase || null,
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
    this.readings = [...this.el.querySelectorAll("[data-regard]")]
    const listen = (element, event, action) => element.addEventListener(event, action, {signal: this.abort.signal})
    try {
      this.theatre = buildTheatre(this.packet, this.canvas, this.recess)
    } catch (error) {
      this.el.querySelector(".shell-fallback").hidden = false
      console.warn("Bug-Eyed Aperture", error)
    }

    this.presentation = new PresentationPurchase(
      this.el.querySelector("#shell-presentation-grip"), this.el.querySelector("#shell-presentation-center"),
      this.recess, () => this.show(), () => !this.navigation?.gesture, this.abort.signal
    )
    listen(this.note.querySelector("#shell-four-approach"), "change", event => {
      const choice = event.currentTarget.value
      if (fourSquares.some(square => square.id === choice)) this.changeView(() => {
        this.state.sourceReview = {...this.state.sourceReview, locality: choice, stage: "from"}
      })
    })
    listen(this.note.querySelector("#shell-four-advance"), "click", () => this.advanceFour())
    listen(this.note.querySelector("#shell-approach-things"), "click", () => this.openApproaching())
    for (const sign of this.note.querySelectorAll("[data-elect-thing]")) {
      listen(sign, "click", () => this.electApproaching(sign.dataset.electThing))
    }
    listen(this.note.querySelector("#shell-approach-half"), "click", () => this.approachHalf())
    listen(this.note.querySelector("#shell-shake-off"), "click", () => this.shakeOff())
    for (const button of this.readings) listen(button, "click", () => this.regard(button.dataset.regard))
    const takeOrRelease = () => this.tapPurchase(this.state.purchase ||
      railPoint(this.packet.line, this.packet.line.rail.length - 1, 1))
    listen(this.cob, "click", takeOrRelease)
    listen(this.el.querySelector("[data-through]"), "click", () => this.regard(next[this.state.card]))
    listen(this.el.querySelector("[data-sign]"), "click", () => this.changeView(() => {
      if (fourSquare(this.state.sourceReview)) this.state.side = this.state.side === "A" ? "B" : "A"
      else this.reciprocate()
    }))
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
        snapshot: () => this.snapshot(),
        restore: previous => this.restore(previous),
        commit: previous => this.commit(previous),
        hover: value => { this.canvas.dataset.purchase = String(value) },
        hit: event => isFourReview(this.state.sourceReview) || this.presentation?.active ? null : this.theatre.purchaseAt(event),
        take: purchase => this.take(purchase),
        tap: (event, purchase) => this.tapGeometry(event, purchase),
        drag: (dx, dy, pan) => this.drag(dx, dy, pan),
        pinch: factor => {
          this.moveView(view => rangeOrbit(view, factor, this.span))
          this.show()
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
        this.changeView(() => this.electWedge(wedge.dataset.wedge))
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
    this.observer = new ResizeObserver(() => this.show())
    this.observer.observe(this.el)
    this.show()
  },

  openApproaching() {
    if (!this.theatre || this.state.sourceReview || this.navigation?.gesture || this.approach) return
    this.approach = {
      entry: this.snapshot(), history: [...this.state.history],
      offset: [...this.presentation.offset], election: null, legs: []
    }
    this.show()
    this.note.querySelector("#shell-elect-seat").focus()
  },

  electApproaching(id) {
    if (!this.approach) return
    const source = this.packet.things[id]
    if (!source || !this.note.querySelector(`[data-elect-thing="${id}"]`)) return
    this.approach.election = {id, source: source.source, target: source.origin}
    this.approach.refusal = null
    this.show()
  },

  approachHalf() {
    const election = this.approach?.election
    if (!election || this.navigation?.gesture || this.presentation.active) return
    const from = eyeFrom(this.state.view)
    const delta = v(election.target).sub(v(from))
    if (delta.length() <= .5) {
      this.approach.refusal = "The elected Thing is within HALF."
      this.show()
      return
    }
    // Re-aim about the entering Eye, then advance HALF along the elected signed ray.
    const aimed = initialView({eye: from, focus: election.target}, "A")
    aimed.zoom = this.state.view.zoom
    const proposed = {...aimed, range: aimed.range - .5}
    const {view, blocked} = this.theatre.clearSweep(aimed, proposed)
    if (blocked) {
      this.approach.refusal = "Approach stopped at " + blocked
    } else {
      this.state.view = view
      this.approach.legs.push({...election, side: this.state.side, from, here: eyeFrom(view)})
      this.approach.refusal = null
    }
    this.show()
  },

  shakeOff() {
    if (!this.approach || this.navigation?.gesture || this.presentation.active) return
    const {entry, history, offset} = this.approach
    this.approach = null
    this.state.history = history
    this.presentation.fit(offset)
    this.restore(entry)
  },

  openSource(office, focus) {
    if (!this.theatre || this.state.sourceReview || this.navigation?.gesture) return
    if (office === "needle" && this.state.card !== "1") return
    const entry = {...this.snapshot(), focus}
    this.state.sourceReview = office === "four-squares" ?
      {office, locality: null, stage: "elect", entry} : {office, locality: "center", entry}
    this.commit(entry)
    this.note.querySelector(office === "four-squares" ? "#shell-four-approach" : "[data-site=center]").focus({preventScroll: true})
  },

  advanceFour() {
    const review = this.state.sourceReview
    if (!fourSquare(review)) return
    if (review.stage === "toward") return this.closeSource()
    this.changeView(() => {
      const stage = review.stage === "from" ? "through" : "toward"
      this.state.sourceReview = {...review, stage}
      if (stage === "toward") this.state.side = this.state.side === "A" ? "B" : "A"
    })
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
    if (this.approach) return this.shakeOff()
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
    const comparison = fourSquare(review)
    const fourActive = isFourReview(review)
    this.note.querySelector("[data-site-localities]").hidden = fourActive
    const four = this.note.querySelector("#shell-four-reading")
    four.hidden = !fourActive
    if (fourActive) {
      four.querySelector("select").value = comparison?.id ?? ""
      four.querySelector("button").hidden = !comparison
      if (!comparison) {
        section.querySelector("[data-site-heading]").textContent = "FOUR Regarding Standings"
        for (const selector of ["[data-site-address]", "[data-site-read]", "[data-site-refusal]", "[data-site-optics]"]) {
          section.querySelector(selector).textContent = ""
        }
        return
      }
      four.querySelector("button").textContent = {
        from: "Approach upper-right", through: "Regard FROM the reciprocal side", toward: "Return exactly"
      }[review.stage]
      section.querySelector("[data-site-heading]").textContent = comparison.label
      section.querySelector("[data-site-address]").textContent =
        review.stage.toUpperCase() + " · " + this.state.side + " · " + round(comparison.readback[this.state.side.toLowerCase()]).join(", ")
      section.querySelector("[data-site-read]").textContent = this.state.side === "A" ?
        "FIVE–SIX–NINE UP THROUGH TENTH" : "SIX–FIVE–NINE OUT FROM TENTH"
      section.querySelector("[data-site-refusal]").textContent =
        `Upper-right ${comparison.angle.toFixed(4)}° · finite edge · TENTH mount unregistered`
      section.querySelector("[data-site-optics]").textContent = ""
      return
    }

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
    const focus = this.el.contains(document.activeElement) ? document.activeElement.id : null
    return {...current, focus, view: {...current.view, center: [...current.view.center],
      transverse: [...current.view.transverse]}}
  },

  restore(previous) {
    const {focus, ...state} = previous
    this.state = {...state, history: this.state.history}
    this.show()
    if (focus) this.el.querySelector(`#${CSS.escape(focus)}`)?.focus({preventScroll: true})
  },

  commit(previous) {
    this.state.history = [...this.state.history, previous].slice(-64)
    this.show()
  },

  changeView(change) {
    if (!this.theatre || this.navigation?.gesture || this.presentation?.active) return
    const previous = this.snapshot()
    change()
    this.commit(previous)
  },

  moveView(change) {
    if (isFourReview(this.state.sourceReview) || this.presentation?.active) return
    const previous = this.state.view
    const proposed = {...previous, center: [...previous.center], transverse: [...previous.transverse]}
    change(proposed)
    const {view, blocked} = this.theatre.clearSweep(previous, proposed)
    this.state.view = view
    this.state.blocked = blocked
    delete this.state.railRefusal
    const hemisphere = Math.cos(view.yaw)
    if (Math.abs(hemisphere) > 1e-7) this.state.side = hemisphere < 0 ? "A" : "B"
  },

  range(factor) {
    this.moveView(view => rangeOrbit(view, factor, this.span))
  },

  drag(dx, dy, pan) {
    this.moveView(view => {
      if (pan) this.theatre.pan(view, dx, dy)
      else pivotOrbit(view, dx, dy, this.canvas.clientWidth, this.canvas.clientHeight)
    })
    this.show()
  },

  reciprocate() {
    const offset = this.state.side === "A" ? Math.PI : -Math.PI
    this.moveView(view => { view.yaw += offset })
  },

  keyView(event, takeOrRelease) {
    const keys = {ArrowLeft: [-24, 0], ArrowRight: [24, 0], ArrowUp: [0, 24], ArrowDown: [0, -24]}
    const direction = keys[event.key]
    if (direction) this.changeView(() => this.drag(...direction, event.shiftKey || Boolean(event.target.dataset.wedge)))
    else if (event.key === "PageUp") this.changeView(() => this.range(0.84))
    else if (event.key === "PageDown") this.changeView(() => this.range(1 / 0.84))
    else if (event.key === "+" || event.key === "=") this.changeView(() => {
      this.state.view.zoom = Math.min(4, this.state.view.zoom * 1.2)
    })
    else if (event.key === "-") this.changeView(() => {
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
    if (isFourReview(this.state.sourceReview)) return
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

  connectWedge() {
    const tether = this.el.querySelector("#shell-wedge-line")
    const show = this.activeWedge && this.theatre
    tether.hidden = !show
    if (!show) return
    const origin = this.recess.getBoundingClientRect()
    const bounds = this.el.getBoundingClientRect()
    const facet = this.activeWedge.getBoundingClientRect()
    const startX = facet.left + facet.width / 2 - origin.left
    const startY = facet.top + facet.height / 2 - origin.top
    const [x, y, z] = this.theatre.project(this.state.purchase?.point || this.packet.line.original)
    if (!Number.isFinite(x) || !Number.isFinite(y) || Math.abs(z) >= 1) { tether.hidden = true; return }
    const dx = clamp(x, 0, bounds.width) + bounds.left - origin.left - startX
    const dy = clamp(y, 0, bounds.height) + bounds.top - origin.top - startY
    tether.style.width = `${Math.hypot(dx, dy)}px`
    tether.style.transform = `translate(${startX}px, ${startY}px) rotate(${Math.atan2(dy, dx)}rad)`
  },

  tapPurchase(purchase) {
    if (isFourReview(this.state.sourceReview)) return
    this.changeView(() => {
      const previous = this.state.purchase
      if (previous && v(previous.point).distanceTo(v(purchase.point)) < 1e-6) this.state.purchase = null
      else this.take(purchase)
    })
  },

  tapGeometry(event, purchase) {
    if (isFourReview(this.state.sourceReview) || this.presentation?.active) return
    if (purchase) {
      this.tapPurchase(purchase)
      return
    }
    const hit = this.theatre.pick(event)
    const cards = {"seat": "1", "table": "3", "six": "6"}
    if (hit?.thing === "ninth-perch") this.toggleNote()
    else if (cards[hit?.thing]) this.regard(cards[hit.thing])
    else if (hit?.cell) this.inspect(hit.cell, hit.face)
  },

  regard(card) {
    if (!Object.hasOwn(views, card) || this.navigation?.gesture || isFourReview(this.state.sourceReview)) return
    if (this.state.card === card) {
      this.toggleNote()
      return
    }
    const previous = this.snapshot()
    this.state.leg = {from: this.state.card, toward: card}
    this.state.card = card
    delete this.state.sourceReview
    this.state.cell = null
    this.state.facet = null
    if (!this.state.purchase) this.state.view = initialView(views[card], this.state.side)
    this.state.blocked = null
    this.commit(previous)
  },

  return() {
    if (this.approach) return this.shakeOff()
    const previous = this.state.history.pop()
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
    const state = this.state
    const card = this.packet.cards[state.card]
    const standing = JSON.parse(this.el.closest("main").dataset.standing)
    const authorized = ["recognized", "session_holding"].includes(standing.identity)
    if (authorized && !state.sourceReview && !this.approach && !this.navigation?.gesture && !this.presentation?.active) {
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
    const through = this.el.querySelector("[data-through]")
    through.hidden = !next[state.card]
    if (!through.hidden) through.textContent = `TOWARD ${this.packet.cards[next[state.card]].number}`
    this.note.hidden = !state.note
    this.cob.setAttribute("aria-pressed", String(Boolean(state.purchase)))
    this.updateSourceReading()
    const approach = this.approach
    const halfSection = this.note.querySelector("#shell-half-approach")
    halfSection.hidden = !approach
    this.note.querySelector("#shell-source-regarding").hidden = Boolean(approach || state.sourceReview)
    for (const sign of halfSection.querySelectorAll("[data-elect-thing]")) {
      sign.setAttribute("aria-pressed", String(sign.dataset.electThing === approach?.election?.id))
    }
    halfSection.querySelector("#shell-approach-half").hidden = !approach?.election
    halfSection.querySelector("#shell-shake-off").hidden = !approach
    halfSection.querySelector("#shell-half-read").textContent = approach?.refusal ??
      (approach?.legs.length ? "THERE becomes HERE · the elected Thing remains TOWARD" : "")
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
    const offset = this.presentation.fit()
    const witness = this.theatre?.render(state, offset, approach?.election)
    if (!witness) return
    const clippedEdges = Object.entries(witness.clipping.viewport).filter(([, count]) => count > 0).map(([edge]) => edge)
    const viewportRead = this.el.querySelector("[data-viewport-status]")
    viewportRead.textContent = clippedEdges.length ? `EIGHT · viewport edge: ${clippedEdges.join(", ")}` : ""
    const underReading = this.el.querySelector("[data-underside-read]")
    underReading.hidden = !witness.flooring.fromUnder
    underReading.textContent = witness.flooring.fromUnder ?
      "DOWN UNDER · two Squares, Seat back, WAISTBAND, Gallery and terrestrial Projectioning. Fitted joins remain open." : ""
    this.connectWedge()
    const {width, height} = this.el.getBoundingClientRect()
    const place = (element, point, offset, inset = 36) => {
      const [x, y] = this.theatre.project(point)
      element.style.left = `${clamp(x + offset[0], inset, width - inset)}px`
      element.style.top = `${clamp(y + offset[1], 100, height - 50)}px`
    }
    const offsets = {"0": [-110, 38], "1": [-76, -21], "3": [32, -18], "6": [71, 12]}
    for (const button of this.readings) place(button, v(this.packet.cards[button.dataset.regard].origin), offsets[button.dataset.regard], width < 520 ? 97 : 109)
    place(this.cob, witness.local, [44, -22], 71)
    const [noteX, noteY] = this.theatre.project(witness.offering)
    const halfWidth = Math.min(170, width / 2 - 16)
    const halfHeight = this.note.offsetHeight / 2
    const aside = state.sourceReview && width >= 1000
    const above = state.sourceReview && !aside
    const noteLeft = aside ? Math.max(noteX + 150, width - halfWidth - 22) : noteX + (width < 660 ? 0 : 150)
    const noteTop = above ? noteY - halfHeight - 22 : noteY - 50
    this.note.style.left = `${clamp(noteLeft, halfWidth + 10, width - halfWidth - 10)}px`
    this.note.style.top = `${clamp(noteTop, halfHeight + 98, height - halfHeight - 85)}px`
    this.el.dataset.witness = JSON.stringify({
      revision: this.packet.revision, address: state.card, side: state.side, phase: witness.phase,
      halfApproaching: approach ? {election: approach.election, legs: approach.legs,
        refusal: approach.refusal} : null,
      projectionPitch: this.packet.theatre.cutaway.pitch, cut: witness.cut, eye: witness.eye,
      cells: this.packet.addresses, visibleFacets: witness.visibleFacets, sectionFacets: witness.sectionFacets, cob: round(witness.local.toArray()),
      leg: leg && {...leg, points: report.map(round), chord: extent},
      presentation: {offset, camera: witness.camera, cobPixel: witness.renderedCOB},
      view: state.view, nativeEye: eyeFrom(state.view), purchase: state.purchase, blocked: state.blocked,
      aperture: [witness.principal, witness.principal], viewport: [this.canvas.clientWidth, this.canvas.clientHeight],
      flooring: witness.flooring, illumination: witness.illumination,
      clipping: {...witness.clipping, stockStop: state.blocked || null}, railRefusal: state.railRefusal,
      sourceReview: state.sourceReview ? {
        office: state.sourceReview.office, locality: state.sourceReview.locality,
        stage: state.sourceReview.stage,
        signedPoint: (isFourReview(state.sourceReview) ? fourSquare(state.sourceReview)?.readback :
          reviewLocality(this.packet.wedging_needle, state.sourceReview).point)?.[state.side.toLowerCase()]
      } : null,
      reciprocal: this.packet.reciprocal, selectedCell: state.cell, selectedFacet: state.facet
    })
  },

  destroyed() {
    this.observer.disconnect()
    this.abort.abort()
    this.theatre?.dispose()
  }
}
