const coordinate = values => values.map(n => Number(n.toFixed(6))).join(", ")
const point = values => `[${coordinate(values)}]`
const finite = datum => datum ? `${datum.inside ? "finite hit" : "outside"} at t=${datum.parameter.toFixed(6)}, UV ${point(datum.uv)}` : "parallel"
const signed = (pair, side) => pair[side.toLowerCase()]
const detailLabels = {noticing: "Noticing-Mentings", out: "OUT-Reading-Mentings", toy: "Toy Box"}

export class BoundedStageOneSign {
  constructor(root, action, commands, registration) {
    const item = id => root.querySelector(`#shell-stage-${id}`)
    this.panel = item("sign")
    this.begin = item("begin")
    this.title = item("title")
    this.voice = item("voice")
    this.address = item("address")
    this.detail = item("detail")
    this.geometry = item("geometry")
    this.phase = item("phase")
    this.course = item("course")
    this.travel = item("travel")
    this.index = item("index")
    this.shoe = item("shoe")
    this.disclosures = [item("buttoning"), item("traction")]
    this.registration = registration
    action(this.begin, commands.begin)
    this.cards = Object.keys(registration.cards).map(id => [id, item(id)])
    this.extras = Object.keys(detailLabels).map(id => [id, item(id)])
    for (const [id, button] of this.cards) action(button, () => commands.card(id))
    for (const [id, button] of this.extras) action(button, () => commands.detail(id))
    for (const id of ["needle", "release-needle", "wedge", "for", "upon", "around", "swirl"]) {
      action(item(id), () => commands.tool(id))
    }
    for (const id of ["pending", "opening", "horn"]) action(item(id), () => commands.phase(id))
    for (const entry of registration.affordmentings) {
      if (!["pending", "horn"].includes(entry.id)) action(item(entry.id), () => commands.affordment(entry.id))
    }
    action(this.shoe, commands.shoe)
    action(item("alongside"), commands.alongside)
    action(item("along-back"), () => commands.travel(-1))
    action(item("along-next"), () => commands.travel(1))
    action(item("return"), commands.return)
  }

  show(stage, side) {
    if (stage === this.stage && side === this.side) return
    this.stage = stage
    this.side = side
    this.panel.hidden = !stage
    this.begin.setAttribute("aria-expanded", String(Boolean(stage)))
    if (!stage) {
      for (const disclosure of this.disclosures) disclosure.open = false
      return
    }
    const {cards, seat, framing, wedging, phase, bar, alongside, traction} = this.registration
    const reading = cards[stage.card]
    this.title.textContent = reading.label
    this.voice.textContent = reading.short
    const face = stage.face
    this.address.textContent = face ?
      `${face.id} · ${side} ${point(side === "B" ? face.reciprocal : face.point)} · native UV ${point(face.uv)}` :
      `${side} · ${point(signed(reading.signed, side))} · ${reading.source}`
    for (const [id, node] of this.cards) node.setAttribute("aria-pressed", String(id === stage.card))
    for (const [id, node] of this.extras) node.setAttribute("aria-expanded", String(id === stage.detail))
    this.detail.hidden = !stage.detail
    this.detail.textContent = stage.detail === "noticing" ? reading.noticing :
      stage.detail === "out" ? `${reading.relief}. Native hit and illuminated String remain available.` :
      stage.detail === "toy" ?
        "room:zero-one · the registered Groundward and Seat comparison. The Airplane is read through Buttoning." : ""

    const eye = signed(phase.closed_eye, side)
    const light = signed(phase.closed_light, side)
    if (stage.tool === "wedge" || stage.tool === "around" || stage.tool === "swirl") {
      this.geometry.textContent = `ON-ON · Bar at ${point(bar.center)}. Shared S-E-A-M ${wedging.seam[side].map(point).join(" → ")}. ` +
        `180° FOR Regarding, signed 135° FOR Projectioning and 45° refused interchange. ` +
        `Historical Crossing, Civic X ${point(signed(wedging.civic.point, side))}, and prepared receiving X ${point(signed(wedging.prepared.point, side))} retain their native frames. ${wedging.hold}`
    } else if (["needle", "for", "upon"].includes(stage.tool)) {
      const needle = wedging.needle
      this.geometry.textContent = `Inscriptioning FOR Needle · root ${point(signed(needle.root, side))} · Seat ${point(signed(needle.seat, side))} · route ${signed(wedging.needle_route, side).map(point).join(" → ")}. ` +
        `Station 24 margin ${Number(phase.margin).toFixed(2)}. ${stage.tool === "upon" ? wedging.hold : "PRETEND route and exact Return are available."}`
    } else if (stage.card === "seat") {
      this.geometry.textContent = `Seat ONE ${point(signed(seat.point, side))} · seated Eye TWO ${point(signed(seat.eye, side))}. ` +
        `Traversaling Seat THREE has its own Selectioning. Table Camera SIX ${point(signed(seat.reference_camera, side))}.`
    } else if (stage.card === "table") {
      this.geometry.textContent = `Structural Table ${point(signed(seat.structural_table, side))} · finished surface ${point(signed(seat.finished_table, side))}.`
    } else if (stage.card === "ceiling") {
      const offices = side === "A" ? [framing[1], framing[2]] : [framing[2], framing[1]]
      this.geometry.textContent = offices.map(office => {
        const face = signed(office, side)
        return `${office.label} ${point(face.center)} · normal ${point(face.normal)}`
      }).join(" ↔ ")
    } else this.geometry.textContent = `World ZERO and axle-foot ${point(signed(seat.axle, side))}.`

    if (face) this.geometry.textContent += " Guided native face read. Correspondence for the appointed right-of-Seat crossing remains open."
    const office = this.registration.affordmentings.find(row => row.id === stage.affordment)
    const outcome = stage.phase?.phase ?? "closed"
    const phaseNamed = {
      closed: "Closed and refused",
      pending: "PENDING UN-BUTTONING · separate opening available for election",
      "opening-refused": "Optical opening held",
      "horn-refused": "RE-SOUNDING held"
    }
    this.phase.textContent = `${phaseNamed[outcome]} · ${phase.source}. Station 24 ${Number(phase.margin).toFixed(2)}. ` +
      `Independent Eye ${finite(eye.hit)}. Fixed Light ${finite(light.hit)}. ` +
      (stage.phase?.limit ? `${stage.phase.limit} Aimed receiver ${phase.receiver}. Eye aperture ${finite(phase.aimed_eye.aperture)}. Light aperture ${finite(phase.aimed_light.aperture)}. Draft retained. ` : "") +
      (office ? `${office.label} · ${office.source}. ${office.limit} SHAKING OFF restores the entering read.` : "")

    this.shoe.setAttribute("aria-pressed", String(stage.shoe))
    const sample = alongside.stations[stage.travel]
    this.travel.hidden = !sample
    const chosen = stage.shoe ? "MEDIUM PLUS MEDIUM elected" : "Native Navigationing response"
    const coefficients = Object.entries(traction.coefficients).map(([label, value]) => `${label} ${value}`).join(" · ")
    this.course.textContent = `${chosen} · ${traction.source}. ${coefficients}.` +
      (sample ? ` ${alongside.source}/${sample.index}, traveled extent ${(sample.address - alongside.interval[0]).toFixed(6)}. ` +
        `Source point ${point(signed(sample.signed, side))}. ` +
        `${alongside.letter_rail.map(row => `${row.letter}${row.id.split("-").at(-1)} ${row.interval.join("–")}`).join(" · ")}. ` +
        `Four local contacts ${sample.wheel_contacts.map(row => `${row.id} ${point(signed(row.point, side))}`).join(" · ")}. ` +
        `Local Camera ${point(signed(sample.local_camera.origin, side))}. ${alongside.remaining}` : "")
    this.index.textContent = stage.index ? `${stage.index.office} · ${stage.index.from} → ${stage.index.toward} · ` +
      `${point(stage.index.displacement)} · ${stage.index.extent.toFixed(6)} native units. ${stage.index.source}` : ""
  }
}

// Adjust the input magnitude only. Measured scheduling and the signed direction are independent.
export function tractionInput([dx, dy], previousMagnitude, c) {
  const magnitude = Math.hypot(dx, dy)
  const change = (magnitude - previousMagnitude) / Math.max(1, magnitude, previousMagnitude)
  const ramp = change * (change >= 0 ? c.acceleration : c.deceleration)
  const scale = Math.max(.25, (c.sensitivity + ramp) * (1 - c.damping) - c.resistance)
  return {motion: [dx * scale, dy * scale], magnitude}
}
