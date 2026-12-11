import * as THREE from "three"
import {fromWithinGroups, withinStages} from "./appliance-from-within"

const v = point => new THREE.Vector3(...point)
const clamp = THREE.MathUtils.clamp
const bronze = 0xd79b58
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
  "6": "The two circles frame the reliable SIX. The HERE and THERE Squares meet THROUGH the SEAM. SIXTH and SEVENTH remain distinct."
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

function buildTheatre(packet, canvas) {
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
    if (["cob", "reciprocal-five", "rail"].includes(id)) continue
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
  const route = packet.line.rail.map(station => station.point)
  chain.add(stroke([...route, packet.line.original], 0xad986a, .76))

  const floorBounds = packet.theatre.bounds.map(p => [...p])
  floorBounds[0][1] = -.18
  floorBounds[1][1] = -.035
  const floor = stock(floorBounds, 0x263933)
  theatre.add(floor)
  const cutaway = thing("lid")
  cutaway.add(outline(packet.theatre.cutaway.corners, 0x87bdb2, .56))
  const tether = stroke([packet.perch.origin, packet.perch.origin, packet.perch.origin], 0xe9c795, .78)
  tether.material.depthTest = false
  tether.renderOrder = 4
  theatre.add(tether)
  const marker = new THREE.Mesh(new THREE.OctahedronGeometry(.09),
    new THREE.MeshBasicMaterial({color: 0xffd291, depthTest: false}))
  theatre.add(marker)
  const a = new THREE.Matrix4()
  const b = new THREE.Matrix4().makeBasis(...packet.chart.basis.map(v))
  b.setPosition(v(packet.chart.table).sub(v(packet.chart.native).applyMatrix4(b)))
  theatre.matrixAutoUpdate = false
  const shelf = new THREE.Color(), base = new THREE.Color()
  const ray = new THREE.Raycaster()
  let withinGroups = []

  function render(state, within) {
    const bounds = canvas.getBoundingClientRect()
    if (!bounds.width || !bounds.height) return
    const width = Math.round(bounds.width), height = Math.round(bounds.height)
    const aspect = width / height
    renderer.setSize(width, height, false)
    if (within && !withinGroups.length) {
      withinGroups = fromWithinGroups(stroke)
      theatre.add(...withinGroups)
    }
    withinGroups.forEach((group, index) => group.visible = within?.stage === index)
    const pose = within ? withinStages[within.stage] : views[state.card]
    let eye = v(pose.eye)
    let focus = v(pose.focus)
    const up = new THREE.Vector3(0, 1, 0)
    if (within && state.side === "B") {
      eye = signed(eye, packet.chart)
      focus = signed(focus, packet.chart)
      up.copy(v(packet.chart.basis[1]))
    } else if (state.side === "B") {
      // The B reading uses the proper, signed world transform and a view from NINTH.
      const from = v(packet.reciprocal.from)
      focus = v(packet.cards[state.card].origin).lerp(v(packet.theatre.bounds[1]).lerp(v(packet.theatre.bounds[0]), .5), .55)
      eye = from.clone().addScaledVector(direction, -7).add(v([1.9, 4.4, -7.3]))
      eye = signed(eye, packet.chart)
      focus = signed(focus, packet.chart)
      up.copy(v(packet.chart.basis[1]))
    }
    if (aspect < 1.05) eye.sub(focus).multiplyScalar(clamp(1.05 / aspect, 1, 2.1)).add(focus)
    camera.position.copy(eye)
    camera.up.copy(up)
    camera.aspect = aspect
    camera.lookAt(focus)
    if (within) camera.setViewOffset(width, height, aspect < 1.05 ? 0 : width * .12,
      aspect < 1.05 ? -height * .14 : 0, width, height)
    else camera.clearViewOffset()
    camera.updateProjectionMatrix()
    theatre.matrix.copy(state.side === "B" ? b : a)
    theatre.matrixWorldNeedsUpdate = true
    const card = packet.cards[state.card]
    const illuminate = id => card.primary.includes(id) ? 1 : card.secondary.includes(id) ? .68 : card.dim.includes(id) ? .32 : .48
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
    const local = state.hailed ? v(card.origin) : v(packet.line.original)
    if (state.hailed) local.z -= packet.line.extent / 2
    cob.position.copy(local)
    sign.visible = state.hailed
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

    const view = eye.clone().sub(focus).normalize()
    if (state.side === "B") {
      view.copy(new THREE.Vector3(...packet.chart.basis.map(axis => v(axis).dot(view))))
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
    renderer.render(scene, camera)
    return {local, offering, phase, cut: cage.datum, visibleFacets: cage.triangles.length, sectionFacets: cage.triangles.filter(facet => facet.section).length, eye: round(eye.toArray())}
  }

  function project(point, width, height) {
    const p = point.clone().applyMatrix4(theatre.matrix).project(camera)
    return [(p.x + 1) * width / 2, (1 - p.y) * height / 2]
  }

  function pick(event) {
    const rect = canvas.getBoundingClientRect()
    ray.setFromCamera(new THREE.Vector2(
      (event.clientX - rect.left) / rect.width * 2 - 1,
      1 - (event.clientY - rect.top) / rect.height * 2
    ), camera)
    const [hit] = ray.intersectObject(cage.mesh)
    return hit && cage.triangles[hit.faceIndex]
  }

  return {render, project, pick, dispose() {
    scene.traverse(object => {
      object.geometry?.dispose()
      for (const material of [object.material].flat()) material?.dispose()
    })
    lamp.shadow.dispose()
    renderer.dispose()
  }}
}

function initialState(key, authorized) {
  const initial = {card: "0", side: "A", hailed: false, note: false, cell: null, history: []}
  if (!authorized) return initial
  try {
    const held = JSON.parse(localStorage.getItem(key))
    if (held && Object.hasOwn(views, held.card) && ["A", "B"].includes(held.side) && Array.isArray(held.history)) return held
  } catch {
    return initial
  }
  return initial
}

export const ShellAperture = {
  mounted() {
    this.packet = JSON.parse(this.el.dataset.source)
    const main = this.el.closest("main")
    const {regardScope, custody} = main.dataset
    this.key = `psm:appliance-shell:${regardScope}`
    this.authorized = ["recognized", "session_holding"].includes(custody)
    this.state = initialState(this.key, this.authorized)
    this.abort = new AbortController()
    this.canvas = this.el.querySelector("canvas")
    this.cob = this.el.querySelector("#shell-cob")
    this.note = this.el.querySelector("#shell-ninth")
    this.readings = [...this.el.querySelectorAll("[data-regard]")]
    const listen = (element, event, action) => element.addEventListener(event, action, {signal: this.abort.signal})
    try {
      this.theatre = buildTheatre(this.packet, this.canvas)
    } catch (error) {
      this.el.querySelector(".shell-fallback").hidden = false
      console.warn("Bug-Eyed Aperture", error)
    }

    for (const button of this.readings) listen(button, "click", () => this.regard(button.dataset.regard))
    listen(this.cob, "click", () => {
      if (this.within) return this.returnWithin()
      this.state.hailed = true
      this.state.note = !this.state.note
      this.show()
    })
    listen(this.el.querySelector("[data-within]"), "click", event => {
      this.within = {stage: 0, side: this.state.side, focus: event.currentTarget}
      this.show()
      this.el.querySelector("[data-through]").focus({preventScroll: true})
    })
    listen(this.el.querySelector("[data-through]"), "click", () => {
      if (!this.within) return this.regard(next[this.state.card])
      if (withinStages[this.within.stage].next) this.within.stage++
      this.show()
      if (!withinStages[this.within.stage].next)
        this.el.querySelector("[data-return]").focus({preventScroll: true})
    })
    listen(this.el.querySelector("[data-sign]"), "click", () => {
      if (this.within) {
        this.within.side = this.within.side === "A" ? "B" : "A"
        return this.show()
      }
      this.remember()
      this.state.side = this.state.side === "A" ? "B" : "A"
      this.show()
    })
    listen(this.el.querySelector("[data-return]"), "click", () => this.return())
    listen(this.el.querySelector("[data-fold]"), "click", () => {
      if (this.within) return this.returnWithin()
      this.state.note = false
      this.show()
      this.cob.focus()
    })
    listen(this.el, "keydown", event => {
      if (event.key === "Escape") this.return()
    })
    listen(this.canvas, "click", event => {
      if (this.within) return
      const facet = this.theatre?.pick(event)
      if (facet) this.inspect(facet.cell, facet.face)
    })
    listen(this.el.querySelector("form"), "submit", event => {
      event.preventDefault()
      this.inspect(this.el.querySelector("#shell-cell").value)
    })
    this.observer = new ResizeObserver(() => this.show())
    this.observer.observe(this.el)
    this.show()
  },

  remember() {
    const {history, ...previous} = this.state
    this.state.history = [...history, previous].slice(-64)
  },

  regard(card) {
    if (this.within || !Object.hasOwn(views, card) || this.state.card === card) return
    this.remember()
    this.state.leg = {from: this.state.card, toward: card}
    this.state.card = card
    this.state.cell = null
    this.state.facet = null
    this.show()
  },

  returnWithin() {
    const focus = this.within.focus
    this.within = null
    this.show()
    focus.focus({preventScroll: true})
  },

  return() {
    if (this.within) return this.returnWithin()
    const previous = this.state.history.pop()
    if (previous) this.state = {...previous, history: this.state.history}
    else this.state = {...this.state, hailed: false, note: false, cell: null, facet: null}
    this.show()
  },

  inspect(id, facet = null) {
    if (!this.packet.cells.some(cell => cell.id === id)) return
    this.remember()
    Object.assign(this.state, {cell: id, facet, note: true, hailed: true})
    this.show()
  },

  show() {
    const within = this.within
    const stage = within && withinStages[within.stage]
    const state = within ? {...this.state, side: within.side} : this.state
    const card = this.packet.cards[state.card]
    const standing = JSON.parse(this.el.closest("main").dataset.standing)
    const authorized = ["recognized", "session_holding"].includes(standing.identity)
    if (authorized && !within) {
      try { localStorage.setItem(this.key, JSON.stringify(state)) } catch { /* Require only an available browser store. */ }
    }
    this.el.dataset.card = state.card
    this.el.dataset.side = state.side
    this.el.querySelector("[data-address]").textContent = `${card.number} · ${card.title}`
    this.el.querySelector("[data-signed]").textContent = state.side === "A" ? "A · Native World" :
      within ? "B · Signed comparison" : "B · FROM NINTH"
    this.el.querySelector("[data-note-title]").textContent = stage?.title ?? card.title
    this.el.querySelector("[data-note]").textContent = stage?.reading ?? readings[state.card]
    this.el.querySelector("[data-sign]").textContent = state.side === "A" ? "Regard B" : "Regard A"
    const through = this.el.querySelector("[data-through]")
    through.hidden = within ? !stage.next : !next[state.card]
    if (!through.hidden) through.textContent = stage?.next ?? `TOWARD ${this.packet.cards[next[state.card]].number}`
    this.el.querySelector("[data-within]").hidden = Boolean(within) || state.card !== "3" || Boolean(state.cell)
    this.el.querySelector("form").hidden = Boolean(within)
    this.el.querySelector("[data-fold]").hidden = Boolean(within)
    this.note.hidden = !state.note
    this.cob.setAttribute("aria-expanded", String(state.note))
    const cell = this.packet.cells.find(cell => cell.id === state.cell)
    const leg = state.leg
    const points = leg ? [this.packet.cards[leg.from].origin, this.packet.cards[leg.toward].origin] :
      this.packet.line.chain[0].A
    const report = state.side === "A" ? points : points.map(point => signed(v(point), this.packet.chart).toArray())
    const extent = v(points[0]).distanceTo(v(points[1]))
    this.el.querySelector("[data-census]").textContent = stage ? stage.measure : cell ?
      `${state.facet || cell.id} · ${state.side} [${round(state.side === "A" ? cell.center : cell.frameB).join(", ")}]` :
      `512 addresses · EQUALIZING ${state.side} · ${round(report[0])} → ${round(report[1])} · extent ${extent.toFixed(4)}`
    const custodyRead = this.el.querySelector("[data-custody-read]")
    custodyRead.hidden = Boolean(within)
    custodyRead.textContent = authorized ?
      `Groundward · TURN ${standing.turn} · Holding ${standing.holding ? "verified" : "available"}` :
      "Groundward · return through the ordinary entrance"
    for (const button of this.readings) {
      button.hidden = Boolean(within)
      button.setAttribute("aria-pressed", String(button.dataset.regard === state.card))
    }
    this.el.dataset.within = stage?.id ?? ""
    const witness = this.theatre?.render(state, within)
    if (!witness) return
    const {width, height} = this.el.getBoundingClientRect()
    const place = (element, point, offset, inset = 36) => {
      const [x, y] = this.theatre.project(point, width, height)
      element.style.left = `${clamp(x + offset[0], inset, width - inset)}px`
      element.style.top = `${clamp(y + offset[1], 100, height - 50)}px`
    }
    const offsets = {"0": [-110, 38], "1": [-76, -21], "3": [32, -18], "6": [71, 12]}
    for (const button of this.readings) place(button, v(this.packet.cards[button.dataset.regard].origin), offsets[button.dataset.regard], width < 520 ? 97 : 109)
    place(this.cob, witness.local, [20, -20], 51)
    const [noteX, noteY] = this.theatre.project(witness.offering, width, height)
    const halfWidth = Math.min(170, width / 2 - 16)
    const halfHeight = this.note.offsetHeight / 2
    this.note.style.left = `${clamp(noteX + (width < 660 ? 0 : 150), halfWidth + 10, width - halfWidth - 10)}px`
    const preferredY = within && width < 660 ? halfHeight + 108 : noteY - 50
    this.note.style.top = `${clamp(preferredY, halfHeight + 98, height - halfHeight - 85)}px`
    this.el.dataset.witness = JSON.stringify({
      revision: this.packet.revision, address: state.card, side: state.side, phase: witness.phase,
      projectionPitch: this.packet.theatre.cutaway.pitch, cut: witness.cut, eye: witness.eye,
      cells: this.packet.addresses, visibleFacets: witness.visibleFacets, sectionFacets: witness.sectionFacets, cob: round(witness.local.toArray()),
      leg: leg && {...leg, points: report.map(round), chord: extent},
      reciprocal: this.packet.reciprocal, selectedCell: state.cell, selectedFacet: state.facet
    })
  },

  destroyed() {
    this.observer.disconnect()
    this.abort.abort()
    this.theatre?.dispose()
  }
}
