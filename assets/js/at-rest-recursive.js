import * as THREE from "three"
import {discard, marker, stroke} from "./at-rest-architecture"

const vector = xyz => new THREE.Vector3(...xyz)
const outlined = {closed: true}
const comparison = {dashed: true}
const color = {outer: 0x889eb4, six: 0x73b3aa, four: 0xf2cc85, active: 0xffe3a1, blocked: 0xf58f7d}

function envelope([[x0,y0,z0],[x1,y1,z1]], ink) {
  const volume = new THREE.Box3Helper(new THREE.Box3(vector([x0,y0,z0]), vector([x1,y1,z1])), ink)
  return volume
}

export class RecursiveRegarding {
  constructor(source) {
    this.source = source
    this.group = new THREE.Group()
    this.section = "diorama"
    this.corner = null
    this.seat = false
    this.side = "A"
    this.footing = 0
    this.hold = "from"
    this.stations = [0,12,24]
    this.counts = source.coiling.footings.map(foot => foot.lanterns)
    this.condition = "clasped"
    this.dimension = 6
    this.ray = new THREE.Raycaster()
    this.draw()
  }

  control(action, value) {
    if (action === "framing-panel") this.section = value
    if (action === "framing-corner") this.corner = Number(value)
    if (action === "framing-seat") this.seat = !this.seat
    if (action === "side") this.side = this.side === "A" ? "B" : "A"
    if (action === "coiling-footing") this.footing = Number(value)
    if (action === "coiling-unclasp") {
      if (this.source.coiling.native_clasped) this.refusal = "Native Traversaling holds this conditioning."
      else this.condition = "unclasped"
    }
    if (action === "coiling-cancel") {
      this.stations = [0,12,24]
      this.counts = this.source.coiling.footings.map(foot => foot.lanterns)
      this.hold = "from"
      this.condition = "clasped"
      this.dimension = 6
      this.refusal = null
    }
    if (this.condition === "unclasped") this.re_reference(action, value)
    this.draw()
  }

  re_reference(action, value) {
    if (action === "coiling-hold") this.hold = value
    if (action === "coiling-count") this.counts[this.footing] = Number(value)
    if (action === "coiling-extent") this.dimension = Number(value)
    if (action === "coiling-reclasp") this.condition = "prepared-reclasp"
    if (action === "coiling-shift") {
      const [relation, direction] = value.split(":")
      if (relation === this.hold) return
      const index = ["from","through","toward"].indexOf(relation)
      const next = this.stations[index] + Number(direction)
      const allowed = next >= 0 && next <= 144 && (index === 0 || next > this.stations[index - 1]) &&
        (index === 2 || next < this.stations[index + 1])
      this.refusal = allowed ? null : "The changed address leaves its ordered native interval."
      if (allowed) this.stations[index] = next
    }
  }

  pick(event, canvas, camera) {
    if (this.section !== "diorama") return false
    const bounds = canvas.getBoundingClientRect()
    const at = new THREE.Vector2(2*(event.clientX-bounds.left)/bounds.width-1,
      1-2*(event.clientY-bounds.top)/bounds.height)
    this.ray.setFromCamera(at, camera)
    const hit = this.ray.intersectObjects(this.cornerObjects, false)[0]
    if (!hit) return false
    this.control("framing-corner", hit.object.userData.corner)
    return true
  }

  view() {
    if (this.section === "coiling") return [[6.9,4.7,5.2], [3,2,0.45]]
    if (this.seat) return [[5.9, 3.1, -4.5], [3.6, 1.8, -2.6]]
    return this.side === "A" ? [[13, 11, 12], [4, 3.2, -2.5]] : [[-6, 9, -13], [4, 3.2, -2.5]]
  }

  draw() {
    discard(this.group)
    if (this.section === "coiling") return this.drawCoiling()
    const {volumes, four, divisions, body, voicing, transverse, ninth, five, seat_back: seat} = this.source
    this.group.add(envelope(volumes.eight, color.outer), envelope(volumes.six, color.six),
      stroke(four.corners, color.four, outlined), stroke(transverse, color.six),
      stroke(ninth, color.four), stroke(five, color.outer), stroke(voicing, color.six))
    for (const path of body) this.group.add(stroke(path, color.six))
    for (const {horizon} of divisions) this.group.add(stroke(horizon, color.outer, comparison))
    this.cornerObjects = this.source.corners.map((corner, index) => {
      const object = marker(corner.a, this.corner === index ? color.active : color.four, 0.13)
      object.userData.corner = index
      return object
    })
    this.group.add(...this.cornerObjects)
    if (this.corner !== null)
      for (const entry of this.source.chronology) this.group.add(marker(entry.point, color.active, .04))
    if (this.seat) {
      for (const wedge of seat.wedgings) this.group.add(stroke(wedge, color.active, outlined))
      for (const wedge of seat.toward_wedgings) this.group.add(stroke(wedge, color.six, outlined))
      this.group.add(marker(seat.here_here, color.six, .07))
    }
  }

  drawCoiling() {
    const {coiling} = this.source
    const selected = coiling.footings[this.footing]
    this.group.add(stroke([[3,0,0], selected.trial.entrance], color.outer, comparison))
    for (const footing of coiling.footings) {
      this.group.add(stroke(footing.trial.points, footing === selected ? color.active : color.six),
        stroke(footing.aperture, color.blocked, outlined))
    }
    this.group.add(marker(selected.trial.entrance, color.blocked, .06))
    for (let i = 1; i <= this.counts[this.footing]; i++)
      this.group.add(marker(selected.trial.points[i * 2], color.outer, .035))
  }

  read() {
    const {source, volumes, divisions, seat_back: seat, chronology, purchasing, table, gauge} = this.source
    if (this.section === "coiling") {
      const {coiling} = this.source
      const foot = coiling.footings[this.footing]
      const footings = coiling.footings.map((item, i) => ({id: item.id, extent: item.extent,
        inherited: item.lanterns, present: this.counts[i], awake: item.awake, acquired: item.acquired}))
      const appointment = coiling.appointments[this.counts[this.footing]]
      return {mode: "framing", section: this.section, source, reference: coiling.source,
        selected: foot.id, selectedIndex: this.footing, footings, hold: this.hold, condition: this.condition,
        nativeClasped: coiling.native_clasped, extent: coiling.extent, alternative: this.dimension,
        relations: this.stations.map(index => coiling.native[index]),
        objective: coiling.native[this.stations[2]], progress: foot.native,
        interference: coiling.interference, nativePresence: coiling.native_presence,
        status: this.refusal ?? `${foot.id} · ${appointment.label} present · sleeping · ${appointment.inscription} ` +
          `Holding ${this.hold.toUpperCase()}. Trial common aperture refused. This ${this.condition} reference is prepared.`}
    }
    const corner = this.source.corners[this.corner]
    return {mode: "framing", section: this.section, source, side: this.side, volumes, divisions,
      corner: corner && {location: corner.location, office: corner.office, point: corner[this.side.toLowerCase()]},
      chronology, seat: this.seat ? seat : null, purchasing, table, gauge,
      status: this.seat ? "Seat-back · two prepared WEDGINGS · Pocketing-local HERE-HERE. The physical Seat remains in its signed stock." :
        corner ? `${corner.location} · ${corner.office} · ${chronology.length ? "signed TURN stack" : "no acquired TURN in this Holding"}.` :
          "FOUR Resolutioning · SIX RE-STEPPING · EIGHT enclosure. Table quarter divisions and midplane retain their signed World coordinates."}
  }
}
