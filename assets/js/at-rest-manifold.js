import {BufferGeometry, DoubleSide, Float32BufferAttribute, Mesh, MeshBasicMaterial} from "three"
import {marker, stroke} from "./at-rest-architecture"

const palette = {issuing: [0x62ddc1, "#62ddc1"], returning: [0xf2b971, "#f2b971"]}
const labels = {issuing: "ISSUING FORTH", returning: "RETURNING"}
const coordinate = point => point.map(n => Number(n.toFixed(6))).join(", ")
const reverse = values => values.map(value => -value)
const places = {slit: "CENTER Slit", slate: "Keyboard Slate", cage: "CUBICAL Letter Cage", screen: "Screen",
  seat_back_front: "Seat-back front", seat_back_rear: "Seat-back rear"}

export class AtRestCurvedLeaves {
  constructor(tuple, panel) {
    this.tuple = tuple
    this.panel = panel
    this.scope = panel.querySelector("[data-leaves-scope]")
    this.section = panel.querySelector("[data-leaves-section]")
    this.hand = panel.querySelector("[data-leaves-hand]")
    this.station = panel.querySelector("[data-leaves-station]")
    this.reference = panel.querySelector("[data-leaves-reference]")
    this.drawing = panel.querySelector("[data-leaves-drawing]")
    this.reservation = panel.querySelector("[data-leaves-reservation]")
    this.reading = panel.querySelector("[data-leaves-reading]")
    tuple.appliance.listen(panel, "toggle", () => tuple.present())
    tuple.appliance.listen(panel, "input", () => tuple.present())
  }

  clear() {
    this.panel.open = false
    this.scope.value = "both"
    this.section.value = "plan"
    this.hand.value = "directed"
    this.station.value = 0
    this.reference.value = "slit"
    this.reservation.textContent = this.reading.textContent = ""
  }

  present(data, occurrence, mark) {
    if (!this.panel.open || !data) return
    const hand = this.hand.value
    const backwards = hand === "reverse"
    const model = data.hands[hand === "reflected" ? "reflected" : "directed"]
    const index = Number(this.station.value)
    const selected = this.reference.value
    const reference = data.references[selected]
    const leaves = Object.entries(model).filter(([key]) => this.scope.value === "both" || key === this.scope.value)
      .map(([key, leaf]) => ({key, leaf, station: leaf.stations[backwards ? leaf.stations.length - 1 - index : index]}))
    const native = point => this.tuple.native(point)
    const {layer} = this.tuple

    for (const {key, leaf, station} of leaves) {
      const [ink] = palette[key]
      const series = name => leaf.stations.map(point => native(point[name]))
      const left = series("left")
      const right = series("right")
      const vertices = []
      for (let i = 1; i < left.length; i++)
        vertices.push(...left[i - 1], ...right[i - 1], ...left[i], ...right[i - 1], ...right[i], ...left[i])
      const geometry = new BufferGeometry()
      geometry.setAttribute("position", new Float32BufferAttribute(vertices, 3))
      layer.add(new Mesh(geometry, new MeshBasicMaterial({color: ink, opacity: 0.24, transparent: true, side: DoubleSide, depthWrite: false})))
      layer.add(stroke(left, ink), stroke(right, ink), stroke(series("center"), ink, {dashed: true}))
      layer.add(stroke(station.section.map(native), ink, {closed: true}), marker(native(station.center), ink, 0.03))
    }
    layer.add(stroke(reference.corners.map(native), 0xe8e5dc, {closed: true}))
    if (selected !== "slit") layer.add(stroke(data.references.slit.corners.map(native), 0xc8adff, {closed: true, dashed: true}))
    layer.add(stroke(data.references.voicing.points.map(native), 0xc8adff))
    this.tuple.appliance.invalidate()
    this.draw(data, leaves, reference, backwards)

    const count = occurrence?.addresses.length ?? 0
    const placed = occurrence?.addresses.filter(row => row.position).length ?? 0
    this.reservation.textContent = mark
      ? `Selected ${mark.address} of ${count} · ${JSON.stringify(mark.glyph)} · ${mark.identity}. File ${occurrence.file?.id ?? "unregistered"}, TERM ${occurrence.term}. The other ${count - 1} addresses remain in the ordered reservation before, during and after this Regarding. ${placed} computational placement${placed === 1 ? "" : "s"} in this phase. Measured Stringing supply and gathering, CO-BOBBINING Chaining and tether, and BOBBINGING buoyancy remain unregistered throughout the passage. Reciprocal debit ${occurrence.reciprocal_debit ?? "NIL pending filed receipt"}. The ordered list accounts for all ${count} separately from what the opening shows.`
      : "No authored occurrence selected. The two leaves and finite references remain available for PRETEND inspection."

    const {seat, center, sacral, table, diameter_center, voicing, cage, slit, slate, screen, road} = data.references
    const {ribbon_thickness: thickness, open_axial: opening, full_edge_excess: shortage} = data.comparison.stock
    const {center_upright, departure_offset, mouth_to_slate, cap_fixture, voicing_seat_back} = data.comparison
    const legacy = center_upright.cage
    const detail = cut => cut
      ? `center ${cut.inside ? "inside" : "outside"} at UV ${coordinate(cut.uv)} · signed incidence ${cut.signed.toFixed(6)}`
      : "no finite-segment center incidence"
    this.reading.textContent = [
      `View ${data.chart} · ${places[selected]} · ${reference.source}. ${selected === "slit" ? "PRETEND opening" : "Registered finite reference"}. Ordered corners ${reference.corners.map(coordinate).join(" through ")}.`,
      `Fixed Seat ${coordinate(seat.point)} · ${seat.source}. Sacral ${coordinate(sacral.point)} · ${sacral.source}. CENTER ${coordinate(center.point)} · ${center.source}. Table ${coordinate(table.point)} · ${table.source}. Diameter datum ${coordinate(diameter_center.point)} · ${diameter_center.source}.`,
      `Mouth → Neck → rear Cup ${voicing.points.map(coordinate).join(" through ")} · ${voicing.source}. Chest ${coordinate(voicing.chest.point)} · ${voicing.chest.source}. The PRETEND issuing departure sits ${departure_offset.toFixed(6)} EX-TENT from Mouth. The curved departure and Slit mounts are unregistered. Slate IS the Keyboard. Its finite face is upright in A, in a separate plane from the PRETEND Slit.`,
      `Cage ${coordinate(cage.center)} · ${cage.source}. Screen ${coordinate(screen.center)} · ${screen.source}. Road ${road.phase}, TURN ${road.turn}. OAG arrival is ${road.oag_arrival ? "filed" : "unregistered"}.`,
      ...leaves.map(({key, leaf, station}) => {
        const {center, tangent, lateral, upright, width, section} = station
        const finite = (backwards ? leaf.reverse_finite : leaf.finite)[selected]
        const margin = finite.sampled_edge_clearance
        const inside = finite.four_corner_tracks.filter(track => track.some(cut => cut.inside)).length
        const marginLabel = margin == null ? "unregistered for all four sampled tracks" : margin.toFixed(6) + " EX-TENT"
        const fit = selected.startsWith("seat_back_")
          ? `${inside} of 4 corner tracks enter the stock face. The full swept section and mounting remain unqualified.`
          : `Sampled edge margin ${marginLabel}.`
        const outline = backwards ? [section[1], section[0], section[3], section[2]] : section
        return `${labels[key]} · station ${index} of ${data.parameters.sample_intervals} · width ${width.toFixed(4)} · center ${coordinate(center)} · direction ${coordinate(backwards ? reverse(tangent) : tangent)} · transverse ${coordinate(backwards ? reverse(lateral) : lateral)} · UP ${coordinate(upright)} · ordered section ${outline.map(coordinate).join(" through ")}. Sampled extent ${leaf.developed_sampled.toFixed(6)}, chord ${leaf.chord.toFixed(6)}. ${detail(finite.center[0])}. ${fit} ${selected === "slate" ? "Same-endpoint chord " + detail(leaf.slate_chord[0]) + "." : ""}`
      }),
      `Registered Mouth → Slate comparison ${detail(mouth_to_slate.incidence)} · ${mouth_to_slate.source}. Historical placed cap margin ${cap_fixture.projected_margin.toFixed(9)} EX-TENT · ${cap_fixture.source}. Those trials retain their own sources.`,
      `Voicing against registered Seat-back depth faces · front ${detail(voicing_seat_back.front[0])} · rear ${detail(voicing_seat_back.rear[0])}. These are finite stock face tests.`,
      `Historical CENTER/+UP Cage control ${detail(legacy)}. Ribbon ${thickness.toFixed(3)}, opening ${opening.toFixed(3)}, shortage ${shortage.toFixed(3)} in its own comparison. Occupied cap, Loading extent and support remain unregistered.`,
      hand === "reflected"
        ? "Reflection changes the lateral bow at the fixed Seat and reference faces. This alternative carries no physical twist."
        : backwards ? "Reverse travel reverses the station order and directed section edges on the same surface." :
          "Reciprocal charts sign the same surface. The two taper directions stand without powered rotation.",
      `The Hourglass supplies the narrowing comparison, the bow-tie its opposite widening, the transverse Bar its signed section, and the Spiraling Elevator and globular JANUSITE their curvature references. The Ribbonating passage supplies finite face comparisons. A common mount, stock passage or material operation requires its own evidence. Slit width ${slit.width.toFixed(2)} and height ${slit.height.toFixed(2)} are PRETEND parameters. Slate source ${slate.source}.`
    ].join("\n")
  }

  draw(data, leaves, reference, backwards) {
    const canvas = this.drawing
    const context = canvas.getContext("2d")
    const native = point => this.tuple.native(point)
    const transverse = this.section.value === "transverse"
    const axes = this.section.value === "plan" ? [0, 2] : transverse ? [0, 1] : [2, 1]
    const project = point => axes.map(axis => native(point)[axis])
    const lines = []
    const line = (points, color, label, closed = false) => lines.push({points: points.map(project), color, label, closed})
    for (const {key, leaf, station} of leaves) {
      const [, color] = palette[key]
      if (transverse) {
        line(station.section, color, labels[key], true)
      } else {
        line(leaf.stations.map(row => row.left), color)
        line(leaf.stations.map(row => row.right), color)
        const series = leaf.stations.map(row => row.center)
        line(backwards ? [...series].reverse() : series, color, labels[key])
      }
    }
    if (!transverse) {
      line(reference.corners, "#d8dee9", places[this.reference.value], true)
      line(data.references.voicing.points, "#c8adff", "Voicing")
      line([data.references.seat.point], "#fff", "Seat")
      if (this.section.value === "longitudinal") {
        line(data.references.seat_back_front.corners, "#8a99ad", "Seat-back", true)
        line(data.references.seat_back_rear.corners, "#8a99ad", null, true)
      }
    }

    const xy = lines.flatMap(row => row.points)
    const left = Math.min(...xy.map(([x]) => x))
    const right = Math.max(...xy.map(([x]) => x))
    const bottom = Math.min(...xy.map(([, y]) => y))
    const top = Math.max(...xy.map(([, y]) => y))
    const factor = Math.min(560 / Math.max(right - left, 0.25), 240 / Math.max(top - bottom, 0.25))
    const px = (x, y) => [canvas.width / 2 + (x - (left + right) / 2) * factor,
      canvas.height / 2 + 12 - (y - (top + bottom) / 2) * factor]
    context.fillStyle = "#16212b"
    context.fillRect(0, 0, canvas.width, canvas.height)
    context.font = "15px sans-serif"
    context.fillStyle = "#e2e8f0"
    context.fillText(`PRETEND · ${this.section.selectedOptions[0].textContent} · fixed A projection ${axes.map(i => "XYZ"[i]).join("/")}`, 18, 25)
    for (const {points, color, label, closed} of lines) {
      context.beginPath()
      points.forEach(([x, y], i) => context[i ? "lineTo" : "moveTo"](...px(x, y)))
      if (closed) context.closePath()
      context.strokeStyle = context.fillStyle = color
      context.lineWidth = 2
      context.stroke()
      if (label) {
        const [x, y] = px(...(closed ? points[0] : points.at(-1)))
        context.fillRect(x - 2, y - 2, 4, 4)
        context.fillText(label, Math.min(x + 7, canvas.width - 146), y - 6)
      }
      if (!closed && points.length > 3 && label) {
        const [x, y] = px(...points.at(-1))
        const [u, v] = px(...points.at(-2))
        const bearing = Math.atan2(y - v, x - u)
        context.beginPath()
        context.moveTo(x - 12 * Math.cos(bearing - 0.5), y - 12 * Math.sin(bearing - 0.5))
        context.lineTo(x, y)
        context.lineTo(x - 12 * Math.cos(bearing + 0.5), y - 12 * Math.sin(bearing + 0.5))
        context.stroke()
      }
    }
  }
}
