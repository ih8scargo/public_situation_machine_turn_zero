import * as THREE from "three"

const xyz = point => new THREE.Vector3(...point)
const coordinates = values => values && values.map(value => Number(value.toFixed(6))).join(", ")
const point = values => `[${coordinates(values)}]`
const handedness = side => side === "A" ? "FROM HERE" : "FROM OVER ACROSS THERE"

function operandRows({reading, turn, inverse}, side) {
  const frame = reading.signed?.[side]
  switch (reading.office) {
    case "seat":
      return [
        ["Advance", reading.admission], ["Signed Seat", point(frame.point)],
        ["Seated level", frame.relative_level], ["Eye", point(frame.eye.origin)],
        ["Reference Camera", point(frame.reference_camera)], ["Light", point(frame.light.origin || frame.light.from)],
        ["Native target", point(frame.target)],
        ["Seat WEDGING reference", `${reading.seat_wedging.degrees}° · ${point(reading.seat_wedging[side.toLowerCase()])}`],
        ["RE-SOUNDING tangent", point(reading.re_sounding[side.toLowerCase()])]
      ]
    case "leg": {
      const path = inverse ? frame.reverse : frame.path
      const evidence = reading.evidence
      const rows = [
        ["Source", reading.source], ["Admitted extent", coordinates([reading.extent])],
        ["Direction", inverse ? "Inverse" : "Forward"], ["Signed leg", path.map(point).join(" → ")],
        ["Seated level", frame.relative_level], ["Signed UP", point(frame.basis[1])],
        ["Eye", point(frame.eye.origin)], ["Reference Camera", point(frame.reference_camera)],
        ["Independent Light", point(frame.light.origin || frame.light.from)],
        ["Optical point", point(inverse ? path[0] : frame.optical_point)], ["Native target", point(frame.target)]
      ]
      if (evidence.diagonal_a) rows.push(
        ["Diagonal A", evidence.diagonal_a.points.map(point).join(" → ") + " · orienting reference"],
        ["Diagonal B", evidence.diagonal_b.points.map(point).join(" → ") + " · current TURN measure"]
      )
      if (evidence.zeroeth) rows.push(["ZEROETH", point(evidence.zeroeth[side.toLowerCase()].axis)])
      if (evidence.crossing) rows.push(
        ["Finite Crossing", `t=${evidence.crossing.parameter.toFixed(6)}`],
        ["Cage mouth refused", `t=${evidence.cage.parameter.toFixed(6)}`]
      )
      if (evidence.chord) rows.push(
        ["Nozzle", point(evidence.nozzle)],
        ["√2 Handle", `${coordinates([evidence.chord])} chord · ${evidence.developed} developed`],
        ["Occupied branch controls", evidence.stock_refusal]
      )
      if (evidence.frame) rows.push(["Comparison frame", evidence.frame])
      if (evidence.wall) rows.push(
        ["Longhouse Wall", point(evidence.wall_signed[side.toLowerCase()].center)],
        ["Full ONE overrun", coordinates([evidence.one_overrun])]
      )
      return rows
    }
    case "glass":
      return [
        ["Constitutional bounds", reading.four],
        ["Glass stock", coordinates(reading.dimensions)],
        ["Author UV", point(reading.author_uv)], ["Signed source", point(frame.author_origin)],
        ["Presentation", `${turn * 90}° · ${handedness(side)}`],
        ...reading.relay.map(row => [row.label, row.computational ?
          (row.stock_hit ? "Computational relay through · physical stock intersects" : "Computational relay through") :
          "Finite relay refused"])
      ]
    case "framing":
      return [
        ["FROM", reading.source_from], ["Signed intervals", reading.interval.join(" → ")],
        ...reading.offices.map(office => [office.label, point(office[side.toLowerCase()].center)]),
        ["Shared boundary residual", reading.opposed_normal_residual], ["Acquired receipt", "None in this read"]
      ]
    case "lock":
      return [
        ["Stations", `Bar ${reading.station}`], ["OUT / UP / ACROSS",
          [reading.holdings.OUT, reading.holdings.UP, reading.holdings.ACROSS].join(" / ")],
        ["Curvature holds", frame.lock.toUpperCase()], ["Held datum", point(frame.held)],
        ["Bar fold", `${reading.bar.foldDegrees}°`], ["Issued / retained extent",
          coordinates([frame.road.unscrolled, frame.road.re_rolled])]
      ]
    default:
      return []
  }
}

export class TransverseSign {
  constructor(root, contract, action, commands) {
    this.root = root.querySelector("#shell-circuit-sign")
    this.seat = root.querySelector("#shell-traversaling-seat")
    this.title = this.root.querySelector("h2")
    this.locality = this.root.querySelector("#shell-circuit-locality")
    this.scope = this.root.querySelector("#shell-circuit-scope")
    this.operands = this.root.querySelector("#shell-circuit-operands")
    this.body = this.root.querySelector("#shell-circuit-reading")
    this.turning = this.root.querySelector("#shell-glass-turning")
    this.next = this.root.querySelector("#shell-circuit-next")
    this.inverse = this.root.querySelector("#shell-circuit-inverse")
    this.fold = this.root.querySelector("#shell-circuit-fold")
    this.contract = contract

    action(this.seat, commands.seat)
    action(this.next, commands.next)
    action(this.inverse, commands.inverse)
    action(this.fold, commands.fold)
    action(this.turning.querySelector("#shell-glass-turn"), () => commands.turn(1))
    action(this.turning.querySelector("#shell-glass-turn-back"), () => commands.turn(-1))
    for (const {id} of contract.glass) {
      action(this.root.querySelector(`#shell-glass-${id}`), () => commands.glass(id))
    }
    action(this.root.querySelector("#shell-circuit-framing"), commands.framing)
    this.endpoints = ["from", "toward"].map(id => [id, this.root.querySelector(`#shell-lock-${id}`)])
    this.stations = ["minus", "center", "plus"].map((id, i) =>
      [contract.lock_stations[i], this.root.querySelector(`#shell-bar-${id}`)])
    for (const [id, control] of this.endpoints) action(control, () => commands.lock(id))
    for (const [station, control] of this.stations) action(control, () => commands.lock(undefined, station))
  }

  show(circuit, side) {
    if (this.circuit === circuit && this.side === side) return
    this.circuit = circuit
    this.side = side
    this.root.hidden = !circuit
    this.seat.setAttribute("aria-expanded", String(Boolean(circuit)))
    if (!circuit) return

    const {reading, folded, leg, inverse, station, endpoint} = circuit
    this.title.textContent = reading.title
    this.locality.textContent = `${side} · ${handedness(side)}`
    this.scope.textContent = reading.limit
    this.body.hidden = folded
    this.turning.hidden = reading.office !== "glass"
    this.inverse.hidden = reading.office !== "leg" || folded
    this.inverse.textContent = inverse ? "Read forward" : "Read the inverse"
    this.fold.textContent = folded ? "Unfold" : "Fold"
    this.fold.setAttribute("aria-expanded", String(!folded))
    const next = this.contract.legs[leg + 1]
    this.next.hidden = !next
    if (next) this.next.textContent = next.name
    this.operands.replaceChildren(...operandRows(circuit, side).flatMap(([label, value]) => {
      const term = document.createElement("dt"), description = document.createElement("dd")
      term.textContent = label
      description.textContent = value
      return [term, description]
    }))
    for (const [id, control] of this.endpoints) control.setAttribute("aria-pressed", String(endpoint === id))
    for (const [id, control] of this.stations) control.setAttribute("aria-pressed", String(station === id))
  }
}

function linesFor({reading, turn, inverse}) {
  switch (reading.office) {
    case "leg":
      return reading.id === "road-return" ? [] : [inverse ? reading.signed.A.reverse : reading.signed.A.path]
    case "glass": {
      const {faces, author_basis} = reading.signed.A
      const mid = [...faces.outward, ...faces.reciprocal_stock]
        .reduce((sum, vertex) => sum.add(xyz(vertex)), new THREE.Vector3()).multiplyScalar(1 / 8)
      const axis = xyz(author_basis[1])
      const angle = turn * Math.PI / 2
      const transformed = points => points.map(vertex =>
        xyz(vertex).sub(mid).applyAxisAngle(axis, angle).add(mid).toArray())
      const outward = transformed(faces.outward)
      const inward = transformed(faces.reciprocal_stock)
      const author = transformed([reading.anchor, xyz(reading.anchor).addScaledVector(xyz(author_basis[0]), .25).toArray()])
      return [
        [...outward, outward[0]], [...inward, inward[0]], author,
        ...outward.map((vertex, i) => [vertex, inward[3 - i]])
      ]
    }
    case "framing":
      return reading.offices.map(({a}) => [...a.corners, a.corners[0]])
    case "lock":
      return [reading.signed.A.approaching, ...Object.values(reading.sections)
        .map(({a}) => [...a.corners, a.corners[0]])]
    default:
      return []
  }
}

export function transverseCircuitLines(scene) {
  const line = new THREE.LineSegments(new THREE.BufferGeometry(), new THREE.LineBasicMaterial({
    color: 0xf6d18d, opacity: .86, transparent: true, depthTest: false
  }))
  line.visible = false
  line.renderOrder = 5
  scene.add(line)
  let current
  return circuit => {
    if (current === circuit) return
    current = circuit
    const points = circuit ? linesFor(circuit).flatMap(vertices =>
      vertices.slice(1).flatMap((p, index) => [...vertices[index], ...p])) : []
    line.visible = points.length > 0
    if (line.visible) {
      line.geometry.dispose()
      line.geometry = new THREE.BufferGeometry()
        .setAttribute("position", new THREE.Float32BufferAttribute(points, 3))
      line.geometry.computeBoundingSphere()
    }
  }
}
