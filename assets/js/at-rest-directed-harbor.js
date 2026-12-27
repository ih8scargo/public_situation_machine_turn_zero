import {mountFiveComparison} from "./five-purchase-comparison.js"
import {renderZeroI} from "./zero-i.js"
import {marker} from "./at-rest-architecture.js"

// Keep the ordinary Harbor as the owner of all drawings, focus and Return.
// The only continuations are short-lived, server-bound preview references.
function drawFiveProfile(canvas, comparison) {
  const ink = canvas.getContext("2d")
  if (!ink) return
  const {width, height} = canvas
  const [face] = comparison.faces
  const [corner, right,, top] = face.corners
  const diff = (a, b) => a.map((value,i) => value-b[i])
  const unit = vector => vector.map(value => value / Math.hypot(...vector))
  const dot = (a,b) => a.reduce((sum,value,i) => sum+value*b[i],0)
  const u = unit(diff(right,corner)), v = unit(diff(top,corner))
  const positions = face.corners.map(point => [dot(diff(point,face.center),u),dot(diff(point,face.center),v)])
  const extent = Math.max(...positions.flat().map(Math.abs))
  if (!Number.isFinite(extent) || extent === 0) return

  ink.clearRect(0,0,width,height)
  ink.font = "13px system-ui"
  ink.fillStyle = "#e4edea"
  ink.fillText("Constructed face · Regard from NINTH", 18, 27)
  ink.fillText("Signed normal section · EX-TENT", width/2+18, 27)
  ink.beginPath()
  positions.forEach(([x,y],i) => ink[i ? "lineTo" : "moveTo"](width/4+x*78/extent,height*.55-y*78/extent))
  ink.closePath()
  ink.strokeStyle = "#88c4bd"
  ink.stroke()
  ink.beginPath()
  ink.arc(width/4,height*.55,3,0,2*Math.PI)
  ink.fill()
  const start = width/2 + 31, end = width - 31
  const middle = (start+end)/2
  const y = height*.55
  ink.beginPath()
  ink.moveTo(start,y)
  ink.lineTo(end,y)
  ink.strokeStyle = "#d8bb80"
  ink.stroke()
  comparison.faces.forEach(({normal_offset}) => {
    const x = middle + normal_offset * (end-start)/.03
    ink.beginPath()
    ink.moveTo(x,y-24)
    ink.lineTo(x,y+24)
    ink.stroke()
    ink.fillText(normal_offset.toFixed(2),x-16,y+44)
  })
}

export function describeOwn(h) {
  if (!h.selected) return "No particular for this source. Ordered passage is empty."
  if (!h.offices) return "Looking continues. No qualified acquired section for this source."
  const area = name => h.offices[name]?.area?.toPrecision(7) ?? "empty"
  return h.direction + " · Regarding Ray " + area("eye") + " · independent Light " + area("light") +
    " · native square units. Sail Cloth " + (h.support?.area?.toPrecision(5) ?? "unavailable") +
    ". Physical Cupping held."
}

export function describeInquiry(h) {
  const q = h.inquiry
  const where = "Holding " + q.holding + " · ROOMING " + q.rooming + " · TWO " + q.pocket +
    " · address " + JSON.stringify(q.address) + " · authored revision " + q.term
  const p = q.particular
  const choice = p.extent
    ? "Marks " + p.extent.join("–") + " · replace, withdraw or preview for one recipient. Hailing requires a separate election. " +
      "Recorded for this range and occasion · " + (Object.entries(p.recorded_outcomes).map(([state,n])=>state+" "+n).join(", ") || "no Hailing recorded") +
      ". Receipts of this Hailing · " + (p.hailing_receipts ?? 0) + ". Use the invitation to check current availability."
    : "You can review a range before confirming it for your private Looking."
  const draft = q.draft_only
    ? "A draft-only appointment is recorded in this ROOMING. Its author can propose a separate draft."
    : "Contributing another draft needs a separate appointment in this ROOMING."
  return [where, choice, "For this File, a draft grant gives no right to edit or forward these marks. " +
    "Receipt requires a separate Cartridge. Relinquishment is undetermined here.", draft, "Material receipts in this ROOMING · " + q.received_here + ". Inspect them separately in the Cartridge.",
    "You hold this File. Authorship and licensing are undetermined here. Neither custody nor Regard grants alteration, administration or onward distribution."].join(" ")
}

export function traceLabel(trace, bounds) {
  if (!trace.hit) return trace.position
  const {parameter:t,uv}=trace.hit
  const depth=bounds[0]+(bounds[1]-bounds[0])*t
  const location=t < -1e-9 ? "before" : t > 1+1e-9 ? "after" : trace.interval
  const finite=trace.near_edge ? "edge" : trace.hit.inside ? "inside" : "outside"
  return location+" · t "+t.toFixed(7)+" · UV "+uv.map(n=>n.toFixed(5)).join(", ")+
    " ("+finite+") · depth "+depth.toFixed(5)
}

export function pretendMissRows(read, chart, {point, extent, describe}) {
  if (!read) return []
  const signed = read.charts[chart]
  const ray = (office, course) => {
    const standing = course.received ? "finite comparison reaches the face" : "PRETEND MISS"
    const offset = course.offset ? describe(course.offset) : "No transverse plane intersection."
    const aimed = course.aimed_received ? "Elected aim reaches the finite face." : "Elected aim held."
    return [office, `${standing} · from ${point(course.origin)} along ${point(course.direction)} · ` +
      `parameter ${extent(course.parameter)} · receiver-local deviation ${point(course.deviation)} · ${offset} ${aimed}`]
  }
  return [
    [read.office, `${read.pocket} ${point(read.address)} · phase ${read.phase} · TURN ${read.turn} · ` +
      `finite local intervals ${read.interval.map(point).join(" / ")}. ` +
      `Preceding Road bend ${extent(read.preceding_bend)}°. Consequential passage held.`],
    ["Square Axle to elected reference", `${describe(signed.centerline)} · ${signed.axle_source}`],
    ray("Filed Eye · PRETEND Regarding", signed.rays.eye),
    ray("Independent Light · PRETEND Projectioning", signed.rays.light)
  ]
}

function incidence(label, cut) {
  if (!cut) return label + " · no transverse centered Screen / SEVENTH cut"
  const point = p => p.map(x => x.toFixed(6)).join(", ")
  const line = cut.purchase
  return label + " · Screen ∩ SEVENTH " + cut.length.toFixed(6) + " · " +
    cut.ends.map(point).join(" → ") + (line ?
      " · Purchase meets SEVENTH only at H (" + point(line.hit) + "). Line length " +
      line.length.toFixed(6) + " · zero area. Local ends " + line.local.map(point).join(" → ") :
      " · no unique central Purchase crossing established.")
}

function seamLines(side) {
  const s=side.seams
  if (!s) return []
  const parameter = hit => {
    if (!hit) return "parallel"
    const interval=hit.departure ? "departure" : hit.forward ? "forward" : hit.t<0 ? "behind" : "outside or edge"
    return hit.t.toFixed(9)+" ("+interval+")"
  }
  const local=name=>{
    const ray=s.readings[name]
    const near=s.near_aperture?.hits[name]
    const front=near && {t:near.parameter,forward:near.inside && near.parameter>0}
    return name+" · Monitor FOUR "+parameter(ray.four)+" · TWO Cross "+parameter(ray.two)+
      " · Table "+parameter(ray.table)+" · NEAR "+parameter(front)+" · NINTH front "+parameter(ray.front)+
      " / rear "+parameter(ray.rear)+
      (ray.interface ? " · segment distance "+ray.interface.distance.toFixed(9) : "")
  }
  const point=p=>p.map(x=>x.toFixed(6)).join(", ")
  return [(side.acquired_tail ? "Acquired Tail ["+point(side.acquired_tail)+"]" :
    "Own Groundward ["+point(s.groundward)+"]. No acquired Tail.")+
    " · Table Projectioning "+s.table_degrees+"°"+(s.door ? " · own "+s.door : "")+" · signed ray parameters",
    ...((side.chart==="A" ? ["eye","light"] : ["light","eye"]).map(local))]
}

export function receiptLines(r) {
  const incidenceRead = r.reference_incidence
  const reference = incidenceRead?.filed_reference
  const elevations = incidenceRead?.receiving_cloth?.trials?.[0]
  const eighth = incidenceRead?.eighth_turn
  const bar = r.reference_bar
  const wharf = r.wharf_receiving
  const point = p => p.map(x => x.toFixed(6)).join(", ")
  const rows=(name,side,gap)=>[name+" · TURN "+side.turn+" · "+side.phase.office,
    ...seamLines(side),
    ...side.traces.map((t,i)=>(i+1)+"   "+traceLabel(t,r.bounds)),
    ...(side.perpendicular != null ? ["Nearest perpendicular gap "+side.perpendicular.toFixed(9)+" extents."] : []),
    ...(gap ? ["Nearest of four hits at depth "+gap.depth.toFixed(7)+" · "+
      gap.distance.toFixed(7)+" depth units "+gap.side+" the selected span."] : [])]
  return ["Common purchase · "+r.purchase.kind+" · J06 ["+r.bounds.join(", ")+"]",
    ...(r.prepared_screen ? [
      "B · prepared Screen "+r.prepared_screen.reference+" · "+r.prepared_screen.pocket+
      " · address "+r.prepared_screen.address.join(", ")+" · offered marks "+r.prepared_screen.extent.join("–")+
      ". Available for comparison only. Visiting NINTH pivot unconfirmed."
    ] : []),
    ...(wharf ? [
      `${wharf.invitation} furnishes invitation · ${wharf.offered_return} furnishes offered Return · ` +
      `${wharf.office} is the common receiving office for the ${wharf.locality}. Signed material receiving held.`
    ] : []),
    ...(bar ? [
      "TWELVE Reference Bar · SIX HERE + SIX OVER ACROSS · junction and support held",
      `Local Screen centers · A [${point(bar.here.screen.center)}] · B [${point(bar.over_across.screen.center)}] · directed extent ${bar.center_relation.chord.toFixed(6)}`,
      ...(bar.here.near ? [`A’s literal NEAR · unit-corner trial ${bar.here.near.unit_corner_comparison.extent.toFixed(6)} extents · center aim ${bar.here.near.eye_to_other_center?.inside ? "within the face" : "finite passage held"}`] : [])
    ] : []),
    ...(reference?.literal_near && reference?.monitor_stock ? [
      "Filed J06 screen · literal NEAR "+(reference.literal_near.coincident ? "coincident" : "separate plane")+
        " · physical Monitor stock "+(reference.monitor_stock.coincident ? "coincident" : "separate plane")
    ] : []),
    ...(elevations ? [
      `B’s Cloth · ${elevations.prepared_elevation}° PRETEND · ${elevations.appointed_seventh_elevation}° SEVENTH rail comparisons · mounted receiving held`
    ] : []),
    ...(eighth?.split ? [
      `B’s ${eighth.appointed_turn_degrees}° sacral face comparison · nearest early gap ${eighth.split.trial.toFixed(9)} in source depth · signed Arc PINNINGs held`
    ] : []),
    ...(r.optical_course ? [r.optical_course.order.join(" → ")+
      (r.optical_course.same_forward_address ? " · common forward Light address." :
        " · no common forward Light address.")] : []),
    ...(r.pretending_departure ? [
      r.pretending_departure.office + " · finite passage refused."
    ] : []),
    ...(r.optical_approach ? [
      r.optical_approach.order.join(" → ") + " · " + r.optical_approach.required
    ] : []),
    ...(r.standing ? [
      r.standing.furnished.office + " · Hailing " + r.standing.furnished.hailing,
      r.standing.readiness.office + " · " + r.standing.readiness.receiver +
        " · RE-SEATING " + r.standing.readiness.reseating,
      "B material acquisition and Tail PINNING " + r.standing.acquisition.standing
    ] : []),
    ...(r.finite_receiving ? [
      (r.finite_receiving.through_selected_span ? "The comparison reaches the selected span." :
        "The comparison does not pass through the selected span.") +
        (r.finite_receiving.mounted_width == null ? " Mounted WIDTH held." : "")
    ] : []),
    ...rows("A · issued",r.issuing,r.issuing_gap),
    incidence("A · retained",r.issuing.incidence),
    incidence("Same A in chart B",r.issuing_in_b),
    ...(r.issuing_tail_in_b ? ["A’s Tail in B ["+r.issuing_tail_in_b.map(x=>x.toFixed(6)).join(", ")+"]"] : []),
    ...rows("B · receiving",r.receiving,r.receiving_gap),
    incidence("B · own preparation",r.receiving.incidence),
    ...(r.reseating ? ["A THREE → FOUR · B ONE → TWO · " + r.reseating.office +
      " · " + r.reseating.receiving.facing.disposition + "."] : []),
    ...(r.seam_accounts ? seamLinesForAccounts(r.seam_accounts) : []),
    ...(r.receiving.seams && !r.receiving.acquired_tail ?
      ["Visiting YT TOWARD YT · B’s own Groundward reference. Directed bearing unavailable. No inherited Tail."] : []),
    "This receipt grants no microphone, camera or live session. Return and withdrawal remain separate.",
    ...(r.frame_comparison ? ["Ordered SEVENTH frames about World A +Y at H · "+
      r.frame_comparison.degrees.toFixed(9)+"° · comparison only. Table LOCK angle unverified."] : []),
    "Inverse residual "+r.inverse.toExponential(3)+" · mounting unqualified"].join("\n")
}

function seamLinesForAccounts(ledger) {
  const [monitor, table] = ledger.seams
  const station = point => point.map(value => value.toFixed(6)).join(", ")
  const interval = points => points.map(station).join(" → ")
  const approved = ledger.accounting.selected_j06
  const authoredValues = [["OUT BY", "out"], ["UP BY", "up"]]
    .filter(([, axis]) => Number.isFinite(ledger.originating_appointments[axis]))
    .map(([label, axis]) => `${label} ${ledger.originating_appointments[axis]} u · authorized authored value`)
  if (ledger.authored_what_for) authoredValues.push(`WHAT-FOR · ${ledger.authored_what_for}`)
  return [ledger.disposition,
    `${monitor.office} · A TURN ${monitor.issuing.turn} · ${interval(monitor.issuing.interval)}`,
    `B TURN ${monitor.receiving.turn} · ${interval(monitor.receiving.interval)}`,
    `${table.office} · A ${table.issuing.degrees}° at ${station(table.issuing.pivot)} · B ${table.receiving.degrees}° at ${station(table.receiving.pivot)}`,
    `One offered J06 interval · ${approved.interval.join(" → ")} ${approved.unit}`,
    ...authoredValues,
    "WITHIN HERE · both authorized Table readings retained. Bilateral material reconciliation unavailable."]
}

export class DirectedHarbor {
  constructor(host,stroke,discard) {
    this.host = host
    this.stroke = stroke
    this.discard = discard
    this.panel = host.element("exchange")
    this.part = key => host.element("ex-"+key)
    this.control = key => this.panel.querySelector('[data-docent="furnishing-ex-'+key+'"]')
    const listen = (...args) => host.appliance.listen(...args)
    listen(this.panel,"toggle",() => { if (!this.panel.open) this.clear(true) })
    listen(this.part("issued"),"change",()=>this.clear())
    listen(this.part("center-regard"), "click", () => this.regardCenter("regard"))
    listen(this.part("center-return"), "click", () => this.regardCenter("return"))
    for (const action of ["elect", "read", "return"])
      listen(this.part("five-"+action), "click", () => this.incomingFive(action))
    for (const action of ["read", "hold", "try", "back", "save", "reopen", "fold"])
      listen(this.part("handle-"+action), "click", () => this.handleTrial(action))
    listen(this.part("wall-origin"), "change", () => this.drawHinge(this.handleTrialState?.hinge))
    listen(this.part("reference-read"), "click", () => this.referenceDatum("preview"))
    for (const phase of ["hold", "regard", "return"])
      listen(this.part("reference-"+phase), "click", () => this.referenceDatum(phase))
    listen(this.part("reference-target"), "change", () => this.clearReference())
    listen(this.part("reference-cancel"), "click", () => this.clearReference("Cancelled · signed FOUR retained."))
    listen(this.part("marble-chart"), "change", () => this.presentMarble())
    listen(this.part("recepting"), "toggle", () => this.presentRecepting())
    listen(this.part("recepting-chart"), "change", () => this.presentRecepting())
    listen(this.part("lesson-read"), "click", () => this.lessonAction())
    listen(this.part("lesson-actions"), "click", event => {
      const decision = event.target.closest("button[data-lesson-decision]")?.dataset.lessonDecision
      if (decision) this.lessonAction(decision)
    })
    listen(this.part("lesson-furnish"), "click", () => this.lessonAction("furnish"))
    listen(this.part("lesson-answer"), "change", () => this.lessonControls())
    listen(this.part("lesson-example"), "change", () => this.lessonExample())
    this.lessonExample()
    for (const key of ["kind","start","count","bearing","pupil","invitation","section","lesson-offer"]) {
      listen(this.part(key),"input",() => {
        this.clear(false,key==="kind")
        if (["start","count","bearing"].includes(key) && this.own?.selected) {
          this.part("address").hidden = true
          this.part("status").textContent = "Your previous particular stands until you confirm a replacement or withdraw it."
        }
      })
    }
  }

  withdrawIncoming() {
    if (!this.stagedCenter) return
    this.clear()
    this.part("status").textContent = "The incoming authority is no longer current. Your own Regard remains available."
  }

  clear(reset=false,forget=reset) {
    this.clearLesson()
    this.part("lesson-returned").textContent = ""
    if (this.ticket || this.request || this.stagedCenter) {
      this.host.appliance.sendPreference("at-rest-harbor-exchange",{action:"return"},()=>{})
    }
    this.request = this.ticket = null
    this.control("revoke").hidden = true
    this.checkedReference = null
    this.hideMarble()
    this.recepting = null
    this.part("recepting").hidden = true
    this.part("recepting").open = false
    this.part("recepting-chart").value = "B"
    this.presentRecepting()
    this.part("comparison").hidden = this.control("receive-hailing").hidden = true
    this.control("declined").hidden = false
    this.part("choice").textContent = this.part("comparison").textContent = ""
    this.control("fashion").hidden = this.control("hail").hidden = this.part("answer").hidden = true
    this.control("stage-center").hidden = true
    this.centerReceipt = this.stagedCenter = this.clipRequest = this.fiveRequest = this.referenceRequest = null
    this.clearReference()
    this.clearHandleTrial()
    this.referenceStations(null)
    this.part("reference-target").value = "four"
    this.part("incoming-five").hidden = true
    this.part("five-surface").hidden = true
    this.part("five-comparison").replaceChildren()
    this.part("five-return").hidden = true
    this.part("five-status").textContent = ""
    this.part("five-text").textContent = this.part("five-cob").textContent = this.part("five-section").textContent = ""
    this.host.appliance.conjointRegard?.showHarborOag(null)
    this.part("center-clip").hidden = this.part("center-return").hidden = true
    this.part("center-extent").value = "center"
    this.part("center-wrist").value = "straight"
    this.part("center-hip-pitch").value = "0"
    this.part("center-status").textContent = this.part("center-reading").textContent = ""
    this.part("groundward-face").hidden = true
    this.part("groundward-wedge").value = "0"
    this.part("groundward-controls").open = false
    for (const key of ["corner", "room", "target", "place", "e", "e-view"]) this.part("groundward-" + key).selectedIndex = 0
    this.clearCenterDrawing()
    this.part("status").textContent = this.part("result").textContent = ""
    if (forget) {
      this.part("section").checked = false
      this.part("lesson-offer").checked = false
      this.own = null
      this.part("outbox").hidden = true
      this.part("issued").replaceChildren()
      this.part("editor").hidden = true
      this.part("inquiry").textContent = this.part("source").textContent = ""
    }
    if (reset) {
      this.part("invitation").value = this.part("pupil").value = ""
      this.part("kind").value = "acquired"
      this.part("start").value = this.part("count").value = "1"
      this.part("bearing").value = "provision"
    }
    if (this.drawing) {
      this.drawing.removeFromParent()
      this.discard(this.drawing)
      this.drawing = null
      this.host.appliance.invalidate()
    }
  }

  clearCenterDrawing() {
    if (!this.centerDrawing) return
    this.centerDrawing.removeFromParent()
    this.discard(this.centerDrawing)
    this.centerDrawing = null
    this.host.appliance.invalidate()
  }

  clearReference(message = "") {
    this.referenceSelection = this.referenceRequest = null
    const output = this.part("reference-values")
    output.textContent = message
    delete output.dataset.phase
    this.referenceControls()
  }

  referenceControls() {
    const phase = this.referenceSelection?.phase
    this.part("reference-hold").disabled = phase !== "preview" || Boolean(this.referenceRequest)
    this.part("reference-regard").disabled = !["held", "regarded"].includes(phase) || Boolean(this.referenceRequest)
    this.part("reference-cancel").disabled = !phase && !this.referenceRequest
  }

  referenceDatum(phase) {
    const {host, part, stagedCenter} = this
    if (!stagedCenter) return
    if (phase === "return") {
      this.clearReference()
      part("reference-target").value = "four"
    }
    if (this.referenceRequest) return
    const target = part("reference-target").value
    const selection = this.referenceSelection
    if (["hold", "regard"].includes(phase) && selection?.target !== target) return
    const request = this.referenceRequest = Symbol()
    this.referenceControls()
    host.appliance.sendPreference("at-rest-center-clip", {
      action: "reference", phase, target, reference_stamp: selection?.stamp,
      source: host.source, reference: stagedCenter.reference, chart: stagedCenter.chart
    }, reply => {
      if (this.referenceRequest !== request || this.stagedCenter !== stagedCenter) return
      this.referenceRequest = null
      const row = reply.reference_read
      const output = part("reference-values")
      const next = reply.reference_phase
      this.referenceSelection = reply.reference_stamp ? {target, phase: next, stamp: reply.reference_stamp} : null
      this.referenceControls()
      const point = p => p.map(n => n.toFixed(6)).join(", ")
      output.dataset.phase = next ?? "refused"
      const status = {preview: "Preview", held: "Held signed datum", regarded: "Regarded held datum", returned: "Exact signed FOUR Return"}
      const scope = row?.out_reading.scope
      output.textContent = row ? [
        status[next],
        row.source + " · " + row.chart,
        point(row.from) + " → " + point(row.toward),
        "Signed offset " + point(row.vector) + " · " + row.units,
        "Native UP " + row.native_up.toFixed(6) + " · chord " + row.chord.toFixed(6),
        "Inverse residual " + row.inverse.toExponential(3) + " · physical feet uncalibrated",
        ...(scope.variation?.raised ? [
          "FORE EDGE FROM TURN ZERO · signed +90° PRETEND",
          "Before " + scope.variation.original.map(point).join(" → "),
          "Raised " + scope.variation.raised.map(point).join(" → "),
          "Exact Return " + scope.variation.return.map(point).join(" → ")
        ] : []),
        ...(scope.variation?.signed_screen_left ? [
          "Prepared Screen LEFT offset " + point(scope.variation.signed_offset),
          "Original authored point and datum held"
        ] : []),
        ...(scope.re_reference ? [
          "Source office " + scope.re_reference + (scope.passage ? " · finite Ribbon Passageway" : ""),
          "Same held FOUR · " + point(row.out_reading.return[0])
        ] : []),
        ...(scope.from_monitor_to_own_sacral ? [
          "Monitor face → own sacrum " + point(scope.from_monitor_to_own_sacral.vector) + " EX-TENT",
          "The matching original Monitor-to-COB horizontal run remains unbound."
        ] : []),
        ...(scope.related_w ? [
          "Card SEAM Perch → reliable W [" + point(scope.related_w.point) + "] · " + scope.relation.replaceAll("_", " ")
        ] : [])
      ].join("\n") : [
        reply.disposition?.reason ?? reply.refusal,
        ...(reply.out_reading ? ["Unchanged CENTER Return " + point(reply.out_reading.return[0])] : [])
      ].join("\n")
    })
  }

  drawHinge(hinge) {
    const canvas = this.part("hinge-view")
    const status = this.part("wall-reading")
    canvas.hidden = !hinge
    this.part("wall-numbering").hidden = !hinge
    if (!hinge) {
      status.textContent = ""
      return
    }
    const {numbered_wall: wall} = hinge
    const orientation = this.part("wall-origin").value
    const number = cell => wall.labels[cell][orientation]
    const location = coordinates => `(${coordinates.join(", ")})`
    const [five, six, two] = wall.course
    const distance = (a, b) => Math.hypot(...a.map((value, i) => value - b[i]))
    const [from, center, toward] = wall.signed_course
    const developed = distance(from, center) + distance(center, toward)
    const chord = distance(from, toward)
    const account =
      `Prepared ${wall.course.map(number).join(" → ")} · ${wall.course.join(" → ")}. ` +
      `Crease CENTER ${number(six)} at ${location(wall.crease_center.local)} · direct reflection of ${number(five)} to ` +
      `${number(two)} crosses ${wall.direct_crossing.vertex} at ${location(wall.direct_crossing.local)}. ` +
      `Through CENTER ${developed.toFixed(6)} EX-TENT · spatial chord ${chord.toFixed(6)} EX-TENT. ` +
      `Return ${wall.return.map(number).join(" → ")} recovers the same cells. ` +
      "The authored Wall numbering, same terminal, preceding Tail, signed receiving YT and installed support are still needed for passage."
    if (status.textContent !== account) status.textContent = account
    const ink = canvas.getContext("2d")
    if (!ink) return
    const project = ([u, v, w]) => [canvas.width / 2 + 32 * (u - v), 172 - 13 * (u + v) - 35 * w]
    const byId = new Map(hinge.vertices.map(vertex => [vertex.id, vertex.folded_local]))
    const faces = hinge.cells.flatMap(cell => cell.faces.map(face => ({
      side: face.side, points: face.ordered_vertices.map(id => byId.get(id))
    })))
    const depth = face => face.points.reduce((total, [u, v]) => total + u + v, 0) / face.points.length
    ink.clearRect(0, 0, canvas.width, canvas.height)
    ink.fillStyle = "#152930"
    ink.fillRect(0, 0, canvas.width, canvas.height)
    const path = points => {
      ink.beginPath()
      points.map(project).forEach(([x,y], i) => i ? ink.lineTo(x,y) : ink.moveTo(x,y))
    }
    for (const {side, points} of faces.sort((a, b) => depth(b) - depth(a))) {
      path(points)
      ink.closePath()
      ink.fillStyle = side === "moving" ? "#86b9b3" : "#426b7c"
      ink.strokeStyle = "#1b3440"
      ink.lineWidth = 1
      ink.fill()
      ink.stroke()
    }
    path(hinge.diagonals.b.vertices.map(id => byId.get(id)))
    ink.strokeStyle = "#f9bc79"
    ink.lineWidth = 3
    ink.stroke()
    const pathCenters = wall.course.map(id => hinge.cells.find(cell => cell.id === id).local_center)
    path(pathCenters)
    ink.strokeStyle = "#98e5d3"
    ink.lineWidth = 2
    ink.stroke()
    path([pathCenters[0], wall.direct_crossing.local, pathCenters[2]])
    ink.setLineDash([4, 4])
    ink.strokeStyle = "#ffd18e"
    ink.stroke()
    ink.setLineDash([])
    ink.textAlign = "center"
    ink.textBaseline = "middle"
    ink.fillStyle = "#f4f4ed"
    for (const cell of hinge.cells) {
      const [x, y] = project(cell.local_center)
      ink.fillText(number(cell.id), x, y)
    }
    const [x, y] = project(wall.direct_crossing.local)
    ink.fillStyle = "#ffd18e"
    ink.fillRect(x - 3, y - 3, 6, 6)
    const [cx, cy] = project(wall.crease_center.local)
    ink.strokeStyle = "#98e5d3"
    ink.lineWidth = 1
    ink.strokeRect(cx - 7, cy - 7, 14, 14)
  }

  clearHandleTrial() {
    this.handleTrialRequest = this.handleTrialState = null
    const {part} = this
    part("handle-mark").replaceChildren()
    for (const control of ["mark", "hold", "try", "back", "save", "reopen", "fold"]) part("handle-"+control).disabled = true
    part("handle-values").textContent = ""
    this.drawHinge(null)
  }

  handleTrial(action) {
    const {host, part, stagedCenter} = this
    if (!stagedCenter || this.handleTrialRequest) return
    const request = this.handleTrialRequest = Symbol()
    const mark = part("handle-mark")
    host.appliance.sendPreference("at-rest-center-clip", {
      action: "trial", trial_action: action, trial_stamp: this.handleTrialState?.stamp,
      reference: stagedCenter.reference, chart: stagedCenter.chart, source: host.source,
      mark: mark.value, follows: part("handle-follows").value,
      angle: Number(part("handle-angle").value)
    }, reply => {
      if (this.handleTrialRequest !== request || this.stagedCenter !== stagedCenter) return
      this.handleTrialRequest = null
      const output = part("handle-values")
      if (reply.refusal) {
        output.textContent = reply.refusal
        return
      }
      const trial = reply.current ?? reply.trial
      const point = p => "(" + p.map(n => n.toFixed(6)).join(", ") + ")"
      if (trial.phase === "ready") {
        mark.replaceChildren(...trial.marks.map(row => new Option(`Mark ${row.address} · ${row.mark}`, row.identity)))
        this.handleTrialState = trial
        mark.disabled = part("handle-hold").disabled = !trial.marks.length
        part("handle-reopen").disabled = !reply.saved_choice
        output.textContent = trial.marks.length ? "Choose your authored occurrence to hold HERE." :
          "No authored mark is available in your current source."
        return
      }
      if (trial.phase === "returned") {
        this.clearHandleTrial()
        output.textContent = `BACK HERE · mark ${trial.original.mark.address} · same Authoring Frame and ordered FOUR · TURN ${trial.turn}`
        return
      }
      this.handleTrialState = trial
      mark.disabled = part("handle-hold").disabled = true
      part("handle-try").disabled = part("handle-back").disabled = false
      part("handle-reopen").disabled = true
      part("handle-fold").disabled = false
      part("handle-save").disabled = !trial.preview
      this.drawHinge(trial.hinge)
      output.textContent = [
        `HOLD HERE · mark ${trial.mark.address} · ${trial.mark.mark} · same original source · TURN ${trial.turn}`,
        trial.original.actual_material_point && trial.original.actual_material_datum ?
          `Original signed point ${point(trial.original.actual_material_point)} · original datum ${trial.original.actual_material_datum.slice(0, 12)}` :
          "Original material point and datum held.",
        ...(trial.hinge ? [
          `Diagonal B · ${trial.hinge.angle}° ${trial.hinge.phase === "rigid_regard" ? "rigid Regard" : "PRETEND fold"}`,
          `${trial.hinge.cells.length} Squares · ${trial.hinge.vertices.length} vertices · ${trial.hinge.edges.length} unit edges · four split cells`,
          `Fixed H and moving R · R − H ${point(trial.relative.delta)} · roll held`,
          `Upper-right departure ${point(trial.hinge.upper_right.local_departure)} · inverse ${trial.hinge.inverse_residual.toExponential(3)}`,
          `One shared crease · original purchase held · Valve before Cloth ${trial.references.valve_order.disposition === "refused_valve_before_rigid_cloth" ? "refused" : "unbound"}`
        ] : []),
        ...(trial.preview ? [
          `TRY THERE · notice follows ${trial.follows.replaceAll("-", " ")} · ${trial.sweep.degrees}° PRETEND`,
          `Reference ${point(trial.preview.before)} → ${point(trial.preview.point)} · fixed Groundward origin ${point(trial.sweep.origin)}`,
          "Ordered face and inverse retained · physical support held.",
          "Separate PRETEND Needle: two finite hits at +.45 · first hit and second-face miss at +.48.",
          ...(reply.saved ? ["Saved this private PRETEND choice for this authorized source."] : [])
        ] : [])
      ].join("\n")
    })
  }

  referenceStations(registration) {
    const select = this.part("reference-target")
    select.querySelectorAll("[data-registered-ring]").forEach(group => group.remove())
    const ring = registration?.ring
    if (!ring) return
    for (const [label, rows] of [
      ["Outer ring Stationings", ring.stations.map(row => [row.id, "Ring " + row.address[1]])],
      ["Prepared outer faces", ring.faces.map(row => [row.address,
        row.stations.join("–") + " · sector " + row.sectors.join("→")])],
      ["Other emitted pipe faces", ring.additional_face_addresses.map(id => [id, id.split("/cell/")[1]])],
      ["Stanchion, Wall, helix and Card faces", registration.ancillary.map(row => [row.id, row.id])],
      ["Ribbon, floor, Crossing and Bunting", (registration.ribbon_registration?.datums ?? []).map(row => [row.id, row.label])],
      ["FOOT-RESTINGING THING and Screen", (registration.fore_edge?.datums ?? []).map(row => [row.id, row.label])]
    ]) {
      const group = document.createElement("optgroup")
      group.label = label
      group.dataset.registeredRing = ""
      group.append(...rows.map(([value, text]) => new Option(text, value)))
      select.append(group)
    }
  }

  lessonExample() {
    const example = this.part("lesson-example").value
    const paths = {
      direct:"A precedes B → C follows B.",
      help:"A precedes B → comparison → A precedes B → C follows B.",
      decline:"A precedes B → offered and declined → C follows B.",
      revisit:"A precedes B → declined → fresh help election → comparison → A precedes B → C follows B."
    }
    this.part("lesson-example-route").textContent = paths[example]
  }

  clearLesson() {
    this.lesson = this.lessonRequest = null
    if (!this.part("lesson-private")) return
    this.part("lesson-private").hidden = true
    this.part("lesson-status").textContent = ""
    this.part("lesson-source").textContent = ""
    this.part("lesson-routes").replaceChildren()
    this.part("lesson-answer").replaceChildren(new Option("Choose a result", ""))
    this.lessonControls()
  }

  lessonControls() {
    const available = this.lesson?.actions ?? []
    const waiting = Boolean(this.lessonRequest)
    for (const button of this.part("lesson-actions").querySelectorAll("[data-lesson-decision]"))
      button.disabled = waiting || !available.includes(button.dataset.lessonDecision)
    this.part("lesson-answer").disabled = waiting || !available.includes("furnish")
    this.part("lesson-furnish").disabled =
      waiting || !available.includes("furnish") || !this.part("lesson-answer").value
  }

  lessonAction(decision) {
    const staged = this.stagedCenter
    const {host, part} = this
    if (!staged?.selection || !this.panel.open || !host.element("harbor").open) {
      this.clearLesson()
      part("lesson-status").textContent = "Stage the current authorized offer from your own HERE before reading the lesson."
      return
    }
    if (this.lessonRequest || (decision && !this.lesson?.actions.includes(decision))) return
    const nextDecision = {help:"enter", cancel:"help"}[decision]
    const active = this.panel.ownerDocument.activeElement
    const returnFocus = nextDecision && active?.dataset.lessonDecision === decision &&
      part("lesson-actions").contains(active)
    const request = this.lessonRequest = Symbol()
    this.lessonControls()
    host.appliance.sendPreference("at-rest-incoming-five", {
      action:decision ? "lesson-act" : "lesson-read", reference:staged.reference,
      source:host.source, chart:staged.chart,
      lesson:decision ? {decision, revision:this.lesson.revision, condition:this.lesson.condition,
        result:decision === "furnish" ? part("lesson-answer").value : undefined} : undefined
    }, reply => {
      if (this.lessonRequest !== request || this.stagedCenter !== staged) return
      this.lessonRequest = null
      if (!reply.lesson) {
        this.clearLesson()
        part("lesson-status").textContent = reply.lesson_refusal ?? reply.refusal ??
          "Recover your current signed offer and receiving FIVE."
        return
      }
      this.renderLesson(reply.lesson, reply.lesson_refusal)
      if (returnFocus && this.panel.ownerDocument.activeElement === this.panel.ownerDocument.body) {
        const next = reply.lesson.actions.includes(decision) ? decision : nextDecision
        part("lesson-actions").querySelector(`[data-lesson-decision="${next}"]:enabled`)
          ?.focus({preventScroll:true})
      }
    })
  }

  renderLesson(lesson, refusal) {
    this.lesson = lesson
    const {part} = this
    const reference = lesson.reference
    const section = part("lesson-private")
    section.hidden = false
    const mark = read => `${read.words} · marks ${read.range.join("–")}`
    part("lesson-status").textContent = [
      lesson.location,
      refusal && "That act needs the current lesson decision. Read it again before trying another.",
      lesson.returned_result && `You elected to furnish “${lesson.returned_result.text}” to the Teacher.`
    ].filter(Boolean).join(" ")
    part("lesson-source").textContent =
      `Garden Notes · source TURN ${reference.turn} · file revision ${reference.file.revision} · receiving chart ${lesson.chart}.`
    part("lesson-reference").textContent = `${mark(reference.first)} → ${mark(reference.second)}.`
    const asked = lesson.courses.some(events => events.some(event => event.decision === "help"))
    part("lesson-offer-reading").textContent = asked ?
      `IF you ask at “${reference.first.words}”, THEN this comparison is available: ${reference.condition.then}` : ""
    const names = {start:reference.first.words, help:"Requested comparison", enter:"Entered comparison",
      decline:"Declined comparison", cancel:"Cancelled help", resume:`Returned to ${reference.first.words}`, continue:reference.second.words}
    part("lesson-routes").replaceChildren(...lesson.courses.map(events => {
      const li = document.createElement("li")
      li.textContent = events.map(event => names[event.decision]).join(" → ")
      return li
    }))
    const receiving = lesson.receiving
    const filed = receiving.prepared_seventh
    part("lesson-frame").textContent = [
      `Receiving FIVE ${receiving.five.slice(0,12)} · retained FOUR · TURN ${receiving.turn}.`,
      `Signed source bearing ${receiving.purchasing_angle.signed.toFixed(6)}°.`,
      receiving.authored_point ?
        `Original source mark at (${receiving.authored_point.map(n => n.toFixed(6)).join(", ")}) · Chart ${lesson.chart}.` :
        "The offered source has no authored point in this receiving read.",
      "The authored fifthPoint for the held Door ONE and this comparison encounter remains held.",
      filed && `Prepared SEVENTH · prior TURN ${filed.turn} · source fraction retained with this FIVE.`,
      receiving.prepared_u13 && "Prepared U13 retains sample 72 and its own TWO. The installed transfer remains held.",
      lesson.comparison
    ].filter(Boolean).join(" ")
    const answer = part("lesson-answer")
    const prior = answer.value
    answer.replaceChildren(new Option("Choose a result", ""), ...lesson.answers.map(text => new Option(text,text)))
    answer.value = lesson.returned_result?.text ?? prior
    this.lessonControls()
  }

  incomingFive(action) {
    const {host, part, stagedCenter} = this
    if (action === "return") this.clearLesson()
    if (!stagedCenter?.selection || !this.panel.open || !host.element("harbor").open || this.fiveRequest) return
    if (stagedCenter.recovery) {
      stagedCenter.recovery.then(current => {
        if (current && this.stagedCenter === stagedCenter) this.incomingFive(action)
      })
      return
    }
    const request = this.fiveRequest = Symbol()
    host.appliance.sendPreference("at-rest-incoming-five", {
      action: action+"-five", reference: stagedCenter.reference,
      source: host.source, chart: stagedCenter.chart
    }, reply => {
      if (this.fiveRequest !== request || this.stagedCenter !== stagedCenter) return
      this.fiveRequest = null
      const five = reply.ordinary_five
      const registeredFive = five?.purchase_section.observationing_five
      const sameStage = registeredFive?.registration === stagedCenter.registration &&
        registeredFive?.receiver === five?.screen && registeredFive?.receipt === five?.receipt
      part("five-surface").hidden = !five
      part("five-return").hidden = !five
      part("center-clip").hidden = Boolean(five) && !(sameStage && stagedCenter.selection.elected)
      part("five-text").textContent = five?.source.particular ?? ""
      if (five) {
        part("five-elect").hidden = true
        part("five-read").hidden = false
        const {comparison, structural, first_missing, independent, engaging_menting: engaging} = five.purchase_section
        const sourceSection = engaging?.section
        const bridge = engaging?.seventh_bridge
        const registration = five.purchase_section.station_registration
        const materialFaces = engaging?.source_material_faces
        const materialCourse = sourceSection ? [
          "THERE–HERE ENGAGING-MENTING · acquired source marks " + sourceSection.authored_extent.join("–"),
          "Prepared reciprocal frame inverse " + sourceSection.inverse_residual.toExponential(3),
          engaging.content_receipt ? "Exact content-only Cartridge retained" : "No matching content-only Cartridge retained",
          ...(engaging.gauge_stationing ? ["Same authorized Gauge Stationing read · " + engaging.gauge_stationing.slice(0, 12)] : []),
          ...(bridge ? [
            "Hip–Sacral THREE · XT → sacral → YT · signed chart " + bridge.chart,
            "Filed SEVENTH · TURN " + bridge.seventh.turn + " · developed remainder " +
              bridge.seventh.variance.remaining.toFixed(6) + " · inverse " +
              bridge.seventh.inverse_residual.toExponential(3),
            "Cushioning / Valve / Pan · comparative quanta " + bridge.cushioning.comparison_quanta.join(" : ") +
              " · Caging marks " + bridge.caging.selected_addresses.at(0) + "–" + bridge.caging.selected_addresses.at(-1) +
              " · prepared helix stations " + bridge.helix.stations.map(station => station.index).join(", "),
            ...(bridge.common_seam ? [
              `Native SIXTH and SEVENTH · ${bridge.common_seam.sixth.stations.at(0).azimuth}° → ${bridge.common_seam.common_point.azimuth}° → ${bridge.common_seam.seventh.stations.at(-1).azimuth}° · fixed ${bridge.common_seam.common_point.id}`
            ] : []),
            "Common W/M mount and SEVENTH S-E-A-M held"
          ] : []),
          ...(engaging.authored_placement ? [engaging.material_point && engaging.material_datum ?
            `Original authored mark ${engaging.authored_placement.authored_occurrence.address} · signed point (${engaging.material_point.join(", ")}) · datum ${engaging.material_datum.reference} · TERM ${engaging.source.term} · section ${engaging.reference} · prior ordered FOUR retained` :
            "Original authored material point AND signed placement datum held · prior ordered FOUR retained"
          ] : []),
          ...(engaging.bunting_reference ? [
            "U13 CENTER at .50 · dense sample 72 → prepared Helical TWO through FIVE · mount held"
          ] : []),
          ...(materialFaces ? [`Ordered J06 ${materialFaces.faces.map(face => face.address).join(" / ")} in the receiving frame · mounted face held`] : []),
          "First missing " + engaging.first_missing.replaceAll("_", " ") + " · acquisition and RE-STEP held"
        ] : []
        renderZeroI(part("five-zero-i-reading"), five.purchase_section.zero_i, five.chart,
          sameStage ? registeredFive : null)
        mountFiveComparison(part("five-comparison"), independent, async (chart, admit) => {
          if (!["A","B"].includes(chart)) return admit(false)
          const recovery = stagedCenter.recovery
          if ((recovery && !await recovery) || this.stagedCenter !== stagedCenter) return admit(false)
          host.appliance.sendPreference("at-rest-incoming-five", {
            action: "read-five", reference: stagedCenter.reference, source: host.source, chart: stagedCenter.chart
          }, readback => {
            const current = readback.ordinary_five
            const comparison = current?.purchase_section.independent
            const eligible = this.stagedCenter === stagedCenter && current?.receipt === five.receipt &&
              comparison?.face === independent.face && comparison.workshop?.revision === independent.workshop?.revision
            admit(eligible)
            if (!eligible && this.stagedCenter === stagedCenter) this.incomingFive("read")
          })
        })
        const contacts = comparison.finite_pair?.contacts ?? []
        const point = vector => vector.map(n => n.toFixed(6)).join(", ")
        const join = five.door_join
        const missingDoor = {
          held_door_cross: "Elect your current Door ONE Cross to compare this offering with it.",
          same_seat_occasion: "Recover the receiving FIVE and held Door ONE at the same authenticated Seat occasion.",
          authorized_material_point_and_datum: "Recover the authorized original material point and datum in this signed section.",
          signed_door_receiving_transform: "Your prepared Cross is held. Its signed receiving transform is still needed.",
          authorized_same_occurrence_door_receiving_mate: "Original authoring reads through your Door’s ordered frame. The same-occurrence finite mate is held."
        }
        drawFiveProfile(part("five-profile"), comparison)
        part("five-section").textContent = [
          comparison.source + " · chart " + comparison.chart + " · ordered native Card profile",
          ...comparison.faces.map(face => face.id + " · normal " + face.normal_offset.toFixed(6) +
            " · four points " + face.corners.map(point).join(" / ")),
          "Separation " + comparison.separation.toFixed(6) + " EX-TENT",
          ...contacts.map(contact => contact.face + " · " + point(contact.forward.point)),
          "Separate structural comparison · gap " + structural.magnitude.toFixed(12) + " EX-TENT",
          ...(join && missingDoor[join.first_missing] ? [missingDoor[join.first_missing]] : []),
          ...(join?.placement ? [
            `Original in ${join.placement.receiver.door} coordinates · signed gap ${join.placement.forward.signed_gap.toFixed(9)} · UV ${point(join.placement.forward.uv)} · ${join.placement.finite.replaceAll("_", " ")}`,
            `Back to original ${point(join.placement.inverse.returned)} · inverse residual ${join.placement.inverse.residual.toExponential(3)} · Door mounting held`
          ] : []),
          ...materialCourse,
          ...(registration ? [
            "Known registered CENTER and own Seat occasion " + registration.scope.seat_occasion +
              " · source of the actual authored point unknown · consequential RE-STEP held",
            "Registered ordered FOUR and separate CENTER · " +
              registration.out_readings.staged_advances.map(read =>
                read.scope.station.slice(1).join("→")).join(" / ") + " prepared",
            ...(registration.head_first?.comparison.status === "pretend" ? [
              "Receiving Head toward Hailing · 180° prepared · original Seat and FOUR Return retained · own actual Tail PINNING held"
            ] : []),
            "27→28 Landinging refused · " + registration.out_readings.landinging.reason
          ] : []),
          first_missing
        ].join("\n")
        part("five-cob").textContent = [five.cob.ft, five.cob.tf]
          .map(cob => cob.role + " · TURN " + cob.turn + " · " + cob.phase).join(" / ")
        part("five-status").textContent =
          "Elected marks " + five.source.extent.join("–") + " · signed chart " + five.chart +
          " · receiving TURN " + five.receiving_turn
        part("five-surface").dataset.receipt = five.receipt
        if (sameStage && !stagedCenter.selection.elected) {
          const recovery = this.recoverElectedCenter(stagedCenter, registeredFive)
          stagedCenter.recovery = recovery
          recovery.then(() => {
            if (stagedCenter.recovery === recovery) stagedCenter.recovery = null
          })
        }
      } else {
        part("five-cob").textContent = part("five-section").textContent = ""
        part("five-comparison").replaceChildren()
        part("five-zero-i-reading").replaceChildren()
        delete part("five-surface").dataset.receipt
        part("five-status").textContent = reply.refusal ?? "Returned to the exact signed FOUR."
        if (reply.returned) part("five-read").focus()
      }
    })
  }

  recoverElectedCenter(stagedCenter, five) {
    const {host, part} = this
    return new Promise(resolve => {
      host.appliance.sendPreference("at-rest-harbor-exchange", stagedCenter.packet, reply => {
        if (this.stagedCenter !== stagedCenter || part("five-surface").dataset.receipt !== five.receipt) {
          resolve(false)
          return
        }
        const stage = reply.stage
        if (!reply.center_clip || stage?.registration !== five.registration ||
            stage.center.screen !== five.receiver || stage.chart !== five.chart ||
            stage.interim_standing.selection?.elected !== true) {
          resolve(false)
          return
        }
        stagedCenter.reference = reply.center_clip
        stagedCenter.selection = stage.interim_standing.selection
        part("center-clip").hidden = false
        resolve(true)
      })
    })
  }

  regardCenter(action) {
    const {host, part, stagedCenter} = this
    if (!stagedCenter || !this.panel.open || !host.element("harbor").open || this.clipRequest) return
    const request = this.clipRequest = Symbol()
    const status = part("center-status")
    const reading = part("center-reading")
    status.textContent = "Checking the accepted CENTER and signed Surfacing."
    const rooming = part("groundward-room").value
    const eSource = part("groundward-e").value
    host.appliance.sendPreference("at-rest-center-clip", {
      action, source:host.source, reference:stagedCenter.reference, chart:stagedCenter.chart, track_regard:true,
      choice:part("center-extent").value, wrist_pose:part("center-wrist").value,
      hip_pitch:Number(part("center-hip-pitch").value),
      corner:Number(part("groundward-corner").value), center_target:part("groundward-target").value,
      place:part("groundward-place").value,
      e_view:part("groundward-e-view").value,
      wedge:Number(part("groundward-wedge").value),
      ...(rooming ? {rooming} : {}), ...(eSource ? {e_source:eSource} : {})
    }, reply => {
      if (this.clipRequest !== request || this.stagedCenter !== stagedCenter) return
      this.clipRequest = null
      this.clearCenterDrawing()
      host.appliance.conjointRegard?.showHarborOag(null)
      part("groundward-face").hidden = true
      reading.textContent = ""
      part("center-return").hidden = true
      if (reply.refusal) {
        status.textContent = reply.refusal
        return
      }
      if (reply.returned && reply.registration === stagedCenter.registration) {
        status.textContent = "Returned to the same accepted CENTER."
        part("center-wrist").value = "straight"
        part("center-hip-pitch").value = "0"
        part("groundward-wedge").value = "0"
        for (const key of ["corner", "room", "target", "place", "e", "e-view"]) part("groundward-" + key).selectedIndex = 0
        part("center-regard").focus()
        return
      }
      const {surface, clip, visual, grounded, oag, cob_pair:pair, wrist_trial:wrist, groundward_incidence:incidence, chart, registration, receiver, term, turn, pathway} = reply.clip
      const point = p => "[" + p.map(n => Number(n.toFixed(9))).join(", ") + "]"
      const finite = cut => cut ? `${cut.finite ? "finite encounter" : "finite MISS"} ${point(cut.point)} · t=${cut.parameter.toFixed(9)}` : "parallel or no finite cut"
      const leg = measure => `${point(measure.from)} → ${point(measure.toward)} · ${measure.developed.toFixed(9)} EX-TENTS · bearing ${point(measure.bearing)} · normal ${measure.signed_normal.toFixed(9)} · lateral ${measure.lateral.toFixed(9)}`
      const endpoint = ({role, opening, phase, turn, directioning, trial, provenance}) => [
        `${role} · ${directioning} · TURN ${turn} · ${phase}`,
        `Selected source ${provenance} · Opening ${opening.map(point).join(" → ")}`,
        `${trial.source} · ${trial.axis_source}`,
        `HALF HERE ${point(trial.incoming.from)} → ${point(trial.incoming.toward)} · 1.5 EX-TENTS`,
        `HALF reserved ${point(trial.reserved.from)} → ${point(trial.reserved.toward)} · 1.5 EX-TENTS`,
        `Developed ${trial.developed.toFixed(9)} · chord ${trial.chord.toFixed(9)} · bend ${trial.bend.toFixed(9)}° · inverse ${trial.inverse.toExponential(3)}`,
        `Water Table ${trial.cuts.map(cut => `${cut.face} ${cut.bore ? "bore" : cut.finite ? "stock" : "outside"}`).join(" · ")} · fitted clearance held`
      ]
      const groundwardRead = this.groundwardRead(incidence, point)
      const bobbining = oag?.center_through?.cob ?? oag?.bobbining_read
      const maximum = bobbining?.maximum_offset
      const square = incidence?.sq_binding
      const oagRead = host.appliance.conjointRegard?.showHarborOag(oag) ?? []
      const course = oag?.centered_course
      status.textContent = "Clipped signed FIVE through own visual COB."
      part("center-return").hidden = false
      reading.textContent = [
        `${surface.office} · chart ${chart} · TURN ${turn}`,
        surface.source, `Registration ${registration} · Receiver ${receiver}`, `TERM ${term} · Pathway ${pathway}`,
        `FOUR edges ${surface.edges.map(n => n.toFixed(6)).join(" / ")} · area ${surface.area.toFixed(6)} square EX-TENTS`,
        `Ordered corners ${surface.corners.map(point).join(" → ")}`,
        `Held CENTER ${point(surface.center)} · basis ${surface.basis.map(point).join(" · ")}`,
        `Signed extent ${clip.signed_extent.toFixed(9)} · tip ${point(clip.tip)} · toward-HERE axis ${point(clip.axis)}`,
        `Returned CENTER ${point(clip.returned)} · chart inverse ${surface.inverse.toExponential(3)}`,
        `Groundward HERE HERE · ${grounded.source} · center ${point(grounded.center)}`,
        `Groundward corners ${grounded.corners.map(point).join(" → ")}`,
        `OVER ACROSS ${point(grounded.delta)} · Return ${point(grounded.return_delta)} · ${grounded.span.toFixed(9)} EX-TENTS · inverse ${grounded.inverse.toExponential(3)}`,
        `Fixed Camera ${point(grounded.camera)}`,
        ...oagRead,
        ...this.centeredCourseRead(course, point),
        ...(oag?.bobbining_read?.comparison ? [
          `BOBBINING elevation · recorded ${oag.bobbining_read.comparison.actual_elevation?.toFixed(6) ?? "held"}° · PRETEND ${oag.bobbining_read.comparison.pretend_elevation?.toFixed(6) ?? "held"}° · interpolation held`
        ] : []),
        ...(maximum ? [
          `YT axle upon XT ZERO · maximum ONE · filed 45° UP ${maximum.comparison[2].up.toFixed(9)} / OUT ${maximum.comparison[2].out.toFixed(9)}`,
          `Fixed XT ZERO ${point(maximum.pivot.fixed_xt_zero.point)} · signed XT Return ${maximum.pivot.fixed_xt_zero.return.map(point).join(" → ")}`,
          `Projected UP remainder ${maximum.unit_remainder.toFixed(9)} at ONE · conditional ${maximum.conditional.extent.toFixed(12)} EX-TENT at the sacral-height comparison · installed run and axle held`,
          ...Object.entries(bobbining.elevation_offices).filter(([id]) => id.endsWith("_actual"))
            .map(([id, office]) => `${id.replaceAll("_", " ")} · reference ${office.reference.elevation?.toFixed(6) ?? "coincident"}° · ${office.reference.incidence?.forward.status ?? "finite face open"} · ${office.first_missing.replaceAll("_", " ")}`)
        ] : []),
        ...(square ? [
          `Registered common Square · CENTER ${point(square.center)} · diagonals ${square.diagonals.map(n => n.toFixed(9)).join(" / ")} EX-TENTS · native inverse ${square.inverse_residual.toExponential(3)}`
        ] : []),
        ...groundwardRead,
        ...(pair ? [
          ...endpoint(pair.ft),
          ...endpoint(pair.tf),
          `Retained reference ${pair.reference_course.source} · chord ${pair.reference_course.chord.toFixed(9)}`,
          `${pair.traversaling_course.source} · exact reference-to-traversaling arc joint held`,
          "Dollop, Table-edge Opening and fitted Seat-to-Wrist registrations held."
        ] : []),
        `Own COB ${point(visual.from)} → ${point(visual.via)} → Eye ${point(visual.toward)}`,
        `${visual.source} · ${finite(visual.finite)}`,
        `Held CENTER to Pointer · ${finite(visual.center_finite)}`,
        clip.folding,
        wrist.office,
        `${wrist.native_here.source} · ${leg(wrist.native_here)}`,
        `${wrist.optical_beyond_table.source} · ${leg(wrist.optical_beyond_table)}`,
        `Developed ${wrist.developed.toFixed(9)} · chord ${wrist.chord.toFixed(9)} · bend ${wrist.bend.toFixed(9)}° · inverse ${wrist.inverse.toExponential(3)}`,
        wrist.first_missing
      ].join("\n")
      if (host.appliance.aperture.dataset.renderer === "three") {
        const drawing = this.centerDrawing = this.stroke(surface.corners, 0x76d7cd, {closed:true})
        drawing.add(this.stroke(grounded.corners, 0xa5ba73, {closed:true}))
        drawing.add(this.stroke([grounded.center, surface.center], 0xa5ba73))
        if (incidence) {
          drawing.add(this.stroke(incidence.near.corners, 0x9eaedc, {closed:true}))
          drawing.add(this.stroke([grounded.center, incidence.selected.point], 0x9eaedc))
          drawing.add(this.stroke(incidence.gallery.table_path, 0xe0a56c))
          if (incidence.e.mode === "spatial") for (const path of incidence.e.paths) drawing.add(this.stroke(path, 0xfff1c9))
          const closure = incidence.closure
          if (closure?.cord) {
            drawing.add(this.stroke(closure.cord.path, 0xc393e7))
            if (closure.cord.straight) drawing.add(this.stroke(closure.cord.straight, 0xd8d47e))
          }
          if (closure?.angle) drawing.add(this.stroke([closure.angle.from, closure.angle.toward], 0x6ed1bd))
          if (closure) {
            drawing.add(this.stroke([closure.trial.post_center, closure.trial.e25], 0xe99090))
            for (const cage of closure.trial.cage_path) drawing.add(this.stroke(cage.points, 0x9cadca))
          }
        }
        if (pair) {
          const drawTrial = trial => [trial.incoming.from, trial.table, trial.reserved.toward]
          drawing.add(this.stroke(drawTrial(pair.ft.trial), 0xffdc82))
          drawing.add(this.stroke(drawTrial(pair.tf.trial), 0xcd92dc))
        }
        if (clip.signed_extent !== 0) drawing.add(this.stroke([surface.center, clip.tip], 0xffdc82))
        drawing.add(this.stroke([visual.from, visual.via, visual.toward], 0x90b7ff))
        if (oag?.center_through) {
          const {selected, bow} = oag.center_through
          drawing.add(this.stroke(selected.five.ray.endpoints, 0x65d3ad))
          drawing.add(this.stroke(selected.screen.ray.endpoints, 0xedbb7d))
          drawing.add(this.stroke(bow.full_screen.corners, 0xedbb7d, {closed:true}))
          drawing.add(this.stroke(bow.appointed_return.endpoints, 0xc2a4e5))
        }
        if (course) {
          for (const [index, side] of course.sides.sides.entries()) {
            const color = [0xf9c985, 0x78d9ce][index]
            drawing.add(this.stroke(side.face.corners, color, {closed:true}))
            const arm = side.arms.find(row => row.target === course.selected.id)
            if (["finite_prepared_cut", "at_origin", "at_target"].includes(arm.forward.status))
              drawing.add(this.stroke([side.from, arm.forward.point], color))
          }
          drawing.add(this.stroke(course.table.around_about, 0xb5a8de, {closed:true}))
          drawing.add(this.stroke(course.fold.path, 0xd8b3f8))
        }
        if (oag?.terminal?.from) {
          drawing.add(this.stroke(oag.terminal.from.endpoints, 0xe7b659))
          drawing.add(this.stroke(oag.terminal.turning.endpoints, 0x88d0ab))
        }
        host.appliance.scene.add(drawing)
        host.appliance.invalidate()
      }
    })
  }

  centeredCourseRead(course, point) {
    if (!course) return []
    const selected = course.selected
    const lift = office => course.elevation.offices[office]
    return [
      `Two UN-VANISHING side references · ${selected.id} · exact signed FOUR Return`,
      ...course.sides.sides.map(side => {
        const arm = side.arms.find(row => row.target === selected.id)
        return `${side.id.replaceAll("_", " ")} ${point(side.from)} · ${side.face.source} · ${arm.forward.status.replaceAll("_", " ")} / inverse ${arm.reciprocal.status.replaceAll("_", " ")}`
      }),
      `Re-Surfacing Table · CENTER ${point(course.table.center)} · four around-about points`,
      `Prepared fold · ${course.fold.developed.toFixed(2)} developed · ${course.fold.direct.toFixed(9)} direct EX-TENTS · structural .01 and paired Needle read held`,
      `Dimensionless signed fold ${course.fold.dimensionless_fold.value.toFixed(9)} · measured Handle held`,
      ...this.ribbonRegistrationRead(course.ribbon_registration, point),
      ...this.foreEdgeRead(course.fore_edge, point),
      `Historical quarters · sampled ${course.remainder.sampled_rounded.toFixed(2)} · analytic ${course.remainder.analytic_rounded.toFixed(2)} EX-TENTS · current common Table occurrence held`,
      `Elevation · Monitor Near PRETEND ${lift("near_prepared").elevation?.toFixed(6) ?? "held"}° · Monitor Near and two Groundward actual endpoints held`,
      ...(course.elevation.hip_trial ? [
        `Prepared hip pitch ${course.elevation.hip_trial.pitch}° · YT−XT signed UP ${course.elevation.hip_trial.relative_height.toFixed(9)} EX-TENT · held sacrum`
      ] : []),
      ...course.down_under.map(row => `DOWN UNDER toward ${row.office.replaceAll("_", " ")} · ${point(row.direction.from)} → ${point(row.direction.toward)} · prepared reference`),
      ...(course.regard_pivot ? [
        `Regard pivot · ${course.regard_pivot.prior.id} → ${course.regard_pivot.current.id} · retained FOUR · read only`
      ] : [])
    ]
  }

  ribbonRegistrationRead(read, point) {
    if (!read) return []
    const {floor, passage, crossing, diagonal, helix, joint, bunting} = read
    const n18Carriers = [joint.civic, joint.transported, joint.bunting_cage]
    const carrierRows = n18Carriers.map(carrier => {
      const [leading, trailing] = carrier.ordered_toes
      const resolution = carrier.subdivisions ? `${carrier.subdivisions} subdivisions` : "curved civic source"
      return `N18 carrier ${carrier.key.join(" / ")} · revision ${carrier.revision} · ${resolution} · ` +
        `leading Toe ${point(leading.point)} and normal ${point(leading.ribbon_normal)} · ` +
        `trailing face ${trailing.face}, Toe ${point(trailing.point)}.`
    })
    const [coil] = joint.transported.ordered_toes
    const [cage] = joint.bunting_cage.ordered_toes
    const delta = cage.point.map((coordinate,i) => coordinate - coil.point[i])
    const centerGap = Math.hypot(...cage.rim_center.map((coordinate,i) => coordinate - coil.rim_center[i]))
    const toeGap = Math.hypot(...delta)
    const line = points => points.map(point).join(" → ")
    return [
      "EIGHT × EIGHT × EIGHT · full EIGHT × EIGHT floor · two 8 × 4 halves · local FOUR retained",
      `Native Cage comparison · HALF HERE ${line(floor.half_here.toward_other)} · HALF OVER ACROSS ${line(floor.half_over_across.toward_other)} · mounted seam held`,
      "OVER ACROSS approach · 180° PRETEND · B chart and B58 Head turn retain their own frames",
      ...read.offices.map(row => `${row.glyph} ${row.codepoint} · ${row.office}`),
      "Optical I FOR Regarding and Doll head retain separate sources",
      `PLUS ${crossing.illumination} · ${crossing.first_missing}`,
      passage.forward
        ? `${passage.label} · ${passage.forward.length} ordered Road points · ${passage.scope.road}`
        : passage.first_missing,
      ...(passage.bend ? [
        `Road Tail bend ${passage.bend.degrees.toFixed(6)}° · ${line(passage.bend.ordered)} · actual free-foot receiver held`
      ] : []),
      `DIAGONAL A ${line(diagonal.a.forward)} · inverse A ${line(diagonal.a.reciprocal)}`,
      `Helix stations ${helix.ordinals[0]}–${helix.ordinals.at(-1)} · ${helix.step.degrees}° per station · signed UP ${point(helix.step.up)}`,
      `Civic ${joint.civic.face.id} · EIGHT ${joint.cage.selected.id} ⇄ ${joint.cage.reciprocal.id} · exterior Return held`,
      ...(bunting ? [
        `Bunting U13 CENTER · .50 · dense sample ${bunting.u13.prepared_next.dense_sample} → Helical TWO · ${point(bunting.u13.point)}`,
        `N18 .68 → .72 · M19 shares the prepared centerline seam · civic and transported Toes retain their own frames`
      ] : []),
      ...carrierRows,
      `N18 · View ${read.chart} · same placed CENTER difference ${centerGap.toFixed(9)} EX-TENT · ` +
        `leading Toe, eight minus four ${point(delta)} · separation ${toeGap.toFixed(9)} EX-TENT. ` +
        "The selected carriers retain their own faces and Return. Authorized attachment held.",
      joint.first_missing
    ]
  }

  foreEdgeRead(read, point) {
    if (!read) return []
    const {stock, historical_r58: route, projection, screen} = read
    const line = points => points.map(point).join(" → ")
    return [
      `FOOT-RESTINGING THING · FORE EDGE FROM TURN ZERO · ${line(stock.fore_edge.forward)}`,
      `Occupied axle ${stock.dimensions[1].toFixed(2)} UP · historical R58 transverse ${route.transverse_comparison.gap.toFixed(2)} EX-TENT · Pan refusal ${route.pan.nativeStation24.margin.toFixed(2)}`,
      `XT TO XT at t=${stock.xt_to_xt.finite_face.incidence.parameter.toFixed(2)} · boundary contact · strict interior refused`,
      `+90° PRETEND FOR Projectioning · ONE extent · return ${line(projection.return)}`,
      `Screen LEFT · prepared unit remainder ${screen.unit_remainder.toFixed(9)} EX-TENT · actual authored offset held`
    ]
  }

  groundwardRead(read, point) {
    if (!read) return []
    const {part} = this
    const {selected, near, far, gallery, e, resolution} = read
    const select = (key, rows, active) => {
      const input = part("groundward-" + key)
      if (input.options.length !== rows.length) {
        input.replaceChildren(...rows.map(([value,title]) => new Option(title,String(value))))
      }
      input.value = String(active)
    }
    select("corner", read.choices.map(row => [row.address, `${row.source} · corner ${row.corner}`]), selected.address)
    select("room", read.survey.map(row => [row.id,row.id]), gallery.id)
    select("e", e.choices.map(row => [row.id,`${row.word} · ${row.id}`]), e.id)

    const canvas = part("groundward-face")
    if (e.mode === "face-on") {
      canvas.hidden = false
      const ctx = canvas.getContext("2d")
      ctx.clearRect(0,0,canvas.width,canvas.height)
      ctx.strokeStyle = "#a54129"
      ctx.lineWidth = 3
      const extent = 48 / Math.max(...e.face_on.flat(2).map(Math.abs))
      for (const [from,toward] of e.face_on) {
        ctx.beginPath()
        ctx.moveTo(canvas.width / 2 + from[0]*extent, canvas.height / 2 - from[1]*extent)
        ctx.lineTo(canvas.width / 2 + toward[0]*extent, canvas.height / 2 - toward[1]*extent)
        ctx.stroke()
      }
    }
    const cut = value => value.point
      ? `${value.status} · ${point(value.point)} · UV (${value.uv.map(n=>n.toFixed(6)).join(", ")})`
      : value.status
    return [
      `Place preview · ${read.place} · measured device frame unavailable`,
      read.resource,
      `Near FOUR Crossing · ${near.source} · ${point(near.center)} · basis ${near.basis.map(point).join(" · ")}`,
      `Further accepted FIVE · ${far.source} · ${point(far.center)} · basis ${far.basis.map(point).join(" · ")}`,
      `Selected ${selected.source} corner ${selected.corner} · ${point(selected.point)} · inverse ${selected.inverse.toExponential(3)}`,
      `Near incidence · ${cut(selected.near)}`,
      `Further incidence · ${cut(selected.far)}`,
      `NINTH · ${read.ninth.id} · ${read.ninth.source} · CENTER ${point(read.ninth.center)}`,
      `NINTH approach · ${cut(selected.ninth.approach)}`,
      `NINTH reciprocal · ${cut(selected.ninth.reciprocal)}`,
      `SIX base ${point(read.six_base)} · unit diagonal ${read.unit_diagonal.toFixed(9)} · Groundward diagonal ${read.ground_diagonal.toFixed(9)}`,
      `SEVENTH comparison ${resolution.prepared}° → ${resolution.appointed_seventh.toFixed(9)}° · inverse ${resolution.reciprocal.toFixed(9)}°`,
      `Ideal Monitor · ${read.monitor.source} · ${point(read.monitor.center)}`,
      `Square Axle · ${read.axle.source} · ${read.axle.stock.map(point).join(" → ")}`,
      `Axle reference ray · ${read.axle.bore ? "through bore" : "bore MISS"} · reverse/exterior controls ${read.axle.reverse_bore}/${read.axle.exterior_bore} · mount held`,
      "Near/further incidence comparison · common Square binding held",
      `${gallery.id} · ${gallery.threshold_source} · bearing ${point(gallery.bearing)}`,
      `${gallery.floor_source} · PRETEND Table ${point(gallery.table)} · inverse ${gallery.inverse.toExponential(3)}`,
      `Prepared Pocketing · ${gallery.pocketing.map(row => row.address).join(" · ")}`,
      `E comparison · ${e.word} · ${e.id} · ${e.mode} · ${e.source} · frame ${point(e.frame_origin)}`,
      "Material E, SEAM and Head-of-String binding held.",
      ...this.letterClosure(read.closure, point)
    ]
  }

  letterClosure(closure, point) {
    if (!closure) return []
    const {lexical, trial, law, u13, cord, angle, cob_out:five} = closure
    const first = law.refusals[0]
    return [
      `Own Bar · TERM ${closure.term} · TURN ${closure.turn}`,
      `AT REST E14 Post ${point(trial.post_center)} → E25 native terminal ${point(trial.e25)} · separation ${trial.separation.toFixed(9)} · inverse ${trial.inverse.toExponential(3)}`,
      `E25 signed incoming ${point(trial.e25_incoming)}`,
      `Held MACHINE comparisons ${trial.seven.map(row => `${row.letter}${row.bar_address} ↔ ${row.cage} (${row.registered_bar.distance.toFixed(6)})`).join(" · ")}`,
      `Lexical complement ${lexical.ordered.length} + ONE FOR Projectioning · U17 candidate · ${lexical.exact_complement ? "exact FOR readback" : "refused"}`,
      `Native Law holds ${first}`,
      `U13 ${u13.identity} · signed Bearing ${point(u13.bearing)} · U17 spatial relation held`,
      ...(cord ? [
        `Own acquired Cord · ${cord.pocket} · TERM ${cord.term} · TURN ${cord.turn}`,
        `Developed ${cord.developed.toFixed(9)} · chord ${cord.chord.toFixed(9)} · retained prefix ${cord.retained_prefix.toFixed(9)}`,
        `Filed interval beyond prefix ${cord.filed_after_prefix?.toFixed(9) ?? "unbound"} · paid-out balance held`
      ] : ["Own acquired Cord unavailable for this Holding."]),
      ...(angle ? [
        `Purchasing wedge ${angle.fraction.toFixed(2)} · extent ${angle.extent.toFixed(9)} · bearing ${point(angle.direction)}`,
        `Azimuth ${angle.azimuth?.toFixed(6) ?? "undefined"}° · elevation ${angle.elevation.toFixed(6)}° · ${angle.incidence?.inside ? "interior cut" : "finite MISS or boundary"}`
      ] : ["Purchasing Bearing unavailable at coincident endpoints."]),
      `Structural FIVE .01 OUT ${point(five.from)} → ${point(five.toward)}`
    ]
  }

  operate(key) {
    const {host,part,control} = this
    if (!host.source || !host.element("harbor").open || !this.panel.open || this.request) return
    if (key === "marble-return") {
      if (!this.marble?.selected) return
      this.marble.selected = false
      this.presentMarble()
      this.control("marble").focus()
      return
    }
    const marbleSelection = key === "marble"
    if (marbleSelection && !this.marble) return
    const marbleChart = this.part("marble-chart").value
    const referenced = key === "recover" || key === "revoke"
    const action = referenced ? (key === "recover" ? "outcome" : "withdraw") :
      ["returned","declined","receive-hailing"].includes(key) ? "respond" : marbleSelection ? "metadata" : key
    const packet = {action,source:host.source,purpose:"harbor-regard"}
    const centerReceipt = this.centerReceipt
    if (referenced) {
      packet.outgoing = part("issued").value
      if (!packet.outgoing || (key==="revoke" && this.checkedReference!==packet.outgoing)) return
    } else if (["metadata","outcome","withdraw","respond","stage-center"].includes(action)) {
      packet.invitation = part("invitation").value.trim()
      if (action==="respond") packet.answer = key
      if (action==="stage-center") {
        packet.chart = host.element("harbor-chart").value
        const signed = centerReceipt?.projected_hailing.charts[packet.chart]
        if (!signed) return
        packet.registration = centerReceipt.registration
        packet.center = signed.own_two
      }
    } else {
      packet.kind = part("kind").value
      packet.chart = host.element("harbor-chart").value
      if (packet.kind==="filed") packet.reference = host.element("harbor-source").value
      if (this.own && action!=="own") {
        packet.binding = this.own.source
        packet.occasion = this.own.occasion
      }
      if (["inquire","fashion"].includes(action)) {
        packet.bearing = part("bearing").value
        packet.start = part("start").valueAsNumber
        packet.count = part("count").valueAsNumber
      }
      if (["prepare","hail"].includes(action)) {
        packet.pupil = part("pupil").value
        if (part("section").checked) packet.includeSection = true
        if (part("lesson-offer").checked) packet.lessonComparison = true
      }
    }
    if (["fashion","hail","respond"].includes(action)) {
      packet.ticket = this.ticket
      this.ticket = null
    }
    this.clear(false,action==="own")
    const request = this.request = {}
    const status = part("status")
    status.textContent = "Checking this signed Harbor."
    host.appliance.sendPreference("at-rest-harbor-exchange",packet,reply=>{
      if (this.request!==request || !this.panel.open || !host.element("harbor").open) return
      this.request = null
      if (reply.refusal) {
        this.clear(false,true)
        status.textContent = referenced ? "Current reference unavailable. Read your signed source again." : reply.refusal
        if (marbleSelection) control("metadata").focus()
        return
      }
      this.ticket = reply.ticket
      const opening = (reply.receipt || reply.review)?.recepting_square
      if (opening) {
        this.recepting = {opening, receipt: reply.receipt}
        part("recepting").hidden = false
      }
      const h = reply.harbor
      if (h) {
        this.own = h
        const offers=h.inquiry.particular.outgoing
        part("outbox").hidden = !offers.length
        part("issued").replaceChildren(...offers.map(o=>{
          const when=o.issued ? new Date(o.issued*1000).toISOString() : "time unavailable"
          return new Option(when+" · "+o.reference.slice(0,10)+" · "+o.response+
            (o.received ? " · receipt recorded" : " · no receipt recorded"),o.reference)
        }))
        part("editor").hidden = false
        part("section-option").hidden = h.kind!=="acquired" || !h.support?.selected_section
        if (part("section-option").hidden) part("section").checked=false
        control("end").hidden = part("address").hidden = !h.selected
        part("source").textContent = h.file.id + " · revision " + h.file.revision +
          " · TURN " + h.turn + " · " + h.extent + " marks · chart " + h.chart
        if (h.continuity?.previous) {
          const c=h.continuity
          part("source").textContent+=" · PINNING from TURN "+c.previous.turn+" Tail · "+
            c.previous.extent+" → "+c.current.extent+" CUBICAL · Road from reliable HERE"
        }
        const roundabout = h.continuity?.roundabout
        if (roundabout) {
          const coordinate = point => point.map(value => Number(value.toFixed(6))).join(", ")
          part("source").textContent += " · Filed Return ["+coordinate(roundabout.filed_return)+
            "] · computational PINNING ["+coordinate(roundabout.computational_pin)+"]"
        }
        const clock = h.continuity?.time?.operator_clock
        if (clock) part("source").textContent += " · Operator Clock · " + clock.pending + " " + clock.standing
        if (h.selected) {
          const [first,last]=h.selected.extent
          part("start").value=first
          part("count").value=last-first+1
          part("bearing").value=h.selected.bearing
        }
        part("inquiry").textContent = describeInquiry(h)
        status.textContent = (reply.withdrawn_selection ? "Particular withdrawn. " : "") + describeOwn(h)
        part("result").textContent = JSON.stringify(h,null,2)
        const polygon = h.offices?.eye?.polygon
        if (polygon && host.appliance.aperture.dataset.renderer==="three") {
          this.drawing = this.stroke(polygon,0x86d9b5,{closed:true})
          host.appliance.scene.add(this.drawing)
          host.appliance.invalidate()
        }
      } else if (reply.proposed) {
        const p = reply.proposed
        part("address").hidden = true
        control("fashion").hidden = false
        status.textContent = "Prepared on TWO · marks " + p.extent.join("–") + " · “" + p.particular +
          "”. Confirm to " + (this.own.selected ? "replace the previous particular" : "keep this particular") +
          " until withdrawn or replaced. No Hailing, receipt or TURN."
        part("result").textContent = JSON.stringify(p,null,2)
      } else if (reply.stage) {
        const stage = reply.stage
        status.textContent = stage.six.cut
          ? "Staged toward my TWO CENTER · SIX finite Regarding."
          : "Staged toward my TWO CENTER · " + stage.six.refusal
        part("result").textContent = JSON.stringify(stage, null, 2)
        if (stage.oag_station) {
          const station = stage.oag_station
          status.textContent += ` · ${station.appointment} · Gauge gap ${station.gauge.distance.toFixed(6)} EX-TENT · arrival held.`
          const filed = station.stationing?.stationings
          if (filed) {
            status.textContent += ` · Operating Ribbon /27 → /28 · chord ${filed.extent.toFixed(6)} EX-TENT · axial gap ${station.stationing.axial.wall.axial_gap.toFixed(2)} EX-TENT.`
          }
        }
        if (stage.incidence_plate) {
          status.textContent += " · Two Incidences · finite Monitor stock and reliable PRETEND Monitor."
        }
        if (stage.oag_station?.pretend_three) {
          status.textContent += " · PRETEND THREE · ONE TWO THREE RE-STEPPING."
        }
        const advances = stage.staged_advance
        const registration = stage.station_registration
        if (registration?.ring) {
          const {stations, faces} = registration.ring
          status.textContent += ` · Registered native ring ${stations[0].address[1]}–${stations.at(-1).address[1]} · ${faces.length} prepared faces · own Seat ${registration.scope.seat_occasion}.`
        }
        const fraction = registration?.out_readings.filed_seventh?.scope.filed_seventh.fraction_reference
        if (fraction) {
          const {available, particular, remaining} = fraction.arithmetic
          status.textContent += ` · Filed SEVENTH ${fraction.office.replaceAll("_", " ")} · ` +
            `${available.toFixed(6)} available · ${particular == null ? "unelected" : particular.toFixed(6) + " used"} · ` +
            `${remaining.toFixed(6)} EX-TENT remaining on the filed Road.`
        }
        if (advances) {
          const course = advances.stages.map(row => row.reference_height.toFixed(2)).join(" → ")
          status.textContent += ` · Three .13 PRETEND advances · ${course} · Tail held.`
          const frame = advances.current.scope
          if (frame && advances.regarding.furnishing && advances.regarding.approaching) {
            status.textContent += " W FROM HERE / M FROM approaching Standing · finite receiver held."
          }
        }
        const hairpin = stage.hairpin
        if (hairpin) {
          const course = hairpin.traversaling ? "Authored Traversaling Arc" : "Authored TWO held"
          status.textContent += ` · U13 Reference Arc / ${course} · Two Tail PINNINGS held.`
          if (hairpin.glass_sides) {
            const depths = hairpin.glass_sides.paired_depths
            const sameSide = depths.filter(sample => sample.relation === "same_side").length
            status.textContent += ` · THIS Glass · ${sameSide} of ${depths.length} filed sample pairs on the same side · actual Table/COB source join held.`
          }
        }
        const ninth = stage.ninth_resolution
        if (ninth && ninth.receiving.cut_count !== null) {
          status.textContent += ` · U13 cuts ${ninth.originating.prepared_cut_count} · NINTH screen cuts ${ninth.receiving.cut_count} · appointed 45° held.`
          if (ninth.receiving.terminal_arrival) {
            status.textContent += " · Prepared Road arrives at the elected Screen."
          }
        }
        if (stage.readiness) {
          const ready = stage.readiness
          const describe = row => row.map(turn => `${turn.index} ${turn.standing}`).join(" / ")
          status.textContent += ` · 24–28 reference · furnishing ${describe(ready.turns.furnishing)} · receiving ${describe(ready.turns.receiving)}.`
        }
        if (stage.interim_standing?.prospective) {
          status.textContent += " · Interim Head and prospective Interim Interim Tail on the current Road."
          if (stage.interim_standing.four) status.textContent += " · Signed local FOUR recovered · ordinary changed FIVE held."
        }
        const prepared = stage.prepared_purchasing
        if (prepared) {
          status.textContent += " · .01 alongside .01 · structural comparison · elected fold held."
          const angular = prepared.facing.angular_relation
          const relation = angular.prepared
          const center = relation.separation < 1e-9 ? "shared CENTER" : "separate CENTERs"
          status.textContent += ` · Prepared FT/TF ${center} · normals ${relation.unsigned_degrees.toFixed(6)}° apart · TF Electioning TOWARD · Door and ordered YT held.`
          const {gallery} = prepared
          if (host.appliance.aperture.dataset.renderer === "three") {
            const group = this.drawing = this.stroke(gallery.stanchion, 0xffdc82)
            for (const door of gallery.doors) {
              group.add(this.stroke([gallery.origin, door.plot], 0x76d7cd))
            }
            host.appliance.scene.add(group)
            host.appliance.invalidate()
          }
        }
        this.centerReceipt = centerReceipt
        const selection = stage.interim_standing.selection
        this.stagedCenter = {reference:reply.center_clip, chart:stage.chart, registration:stage.registration,
          selection, packet}
        part("incoming-five").hidden = !selection || !reply.center_clip
        part("five-elect").hidden = Boolean(selection?.elected)
        part("five-read").hidden = !selection?.elected
        this.clearReference()
        this.clearHandleTrial()
        this.referenceStations(registration)
        part("reference-target").value = "four"
        this.referenceRequest = null
        part("five-status").textContent = ""
        part("five-surface").hidden = part("five-return").hidden = true
        part("five-text").textContent = part("five-cob").textContent = part("five-section").textContent = ""
        part("five-comparison").replaceChildren()
        delete part("five-surface").dataset.receipt
        part("center-clip").hidden = !reply.center_clip
        control("stage-center").hidden = false
      } else if (reply.receipt) {
        const r = reply.receipt
        this.centerReceipt = r
        control("stage-center").hidden = false
        status.textContent = "Receipt of Hailing · this one Hailing received at my TWO. " +
          (reply.outcome ? "Private answer "+reply.outcome+"." : "No answer sent. Read again to return the Hailing separately.") +
          " No String received or TURN taken."
        part("comparison").hidden=false
        const read = r.cob_recognition?.charts[host.element("harbor-chart").value]
        const coordinates = point => "(" + point.map(value => Number(value.toFixed(6))).join(", ") + ")"
        part("comparison").textContent = receiptLines(r) + (read ?
          `\nCOB · own Screen CENTER ${coordinates(read.own)} TOWARD offered Head reference ` +
          `${coordinates(read.toward_offering)}. Own Head axis ${coordinates(read.own_head_reference)} · ` +
          `offering axis ${coordinates(read.offered_head_reference)}. ` +
          `Own Tail ${read.tail.own ? "retained" : "unbound"} · offered Tail ${read.tail.offering ? "authorized reference" : "unbound"}.` : "")
        part("result").textContent=JSON.stringify(r,null,2)
        part("answer").hidden = !reply.ticket
        control("declined").hidden = true
        if (host.appliance.aperture.dataset.renderer==="three") {
          const group=this.drawing=this.stroke(r.purchase.boundary,0xffdc82,{closed:r.purchase.kind==="coplanar"})
          if (r.issuing.incidence) group.add(this.stroke(r.issuing.incidence.ends,0xf8f5d3))
          group.add(this.stroke(r.issuing.section,0xeaaf75,{closed:true}))
          group.add(this.stroke(r.receiving_native,0x76d7cd,{closed:true}))
          const nativeHead = r.cob_recognition?.charts.A
          if (nativeHead?.direction) {
            const aimed = nativeHead.own.map((value, axis) => value + nativeHead.direction[axis] * .5)
            group.add(this.stroke([nativeHead.own, aimed], 0xf8b370))
          }
          for(const t of r.issuing.traces) group.add(this.stroke([t.from,t.toward],0x90b7ff))
          host.appliance.scene.add(group)
          host.appliance.invalidate()
        }
      } else if (reply.outgoing && reply.current) {
        const m=reply.metadata
        part("lesson-returned").textContent = reply.elected_lesson_result ?
          `The Student elected to furnish: “${reply.elected_lesson_result.text}”` : ""
        status.textContent="Current private Hailing · "+reply.outcome+". "+
          (reply.hailingReceived ? "Receipt of this Hailing recorded separately." : "No explicit receipt recorded.")+
          " Marks "+m.extent.join("–")+" · "+m.file.id+" · revision "+m.file.revision+
          " · "+m.purpose+". No material receipt or attendance follows."
        part("result").textContent=JSON.stringify(reply,null,2)
        if (reply.observation) status.textContent+=" A · NINTH Observationing Harbor · TURN "+
          reply.observation.turn+" · local Flat ["+reply.observation.flat.map(n=>n.toFixed(6)).join(", ")+"]."
        if (referenced && reply.outgoing.reference===packet.outgoing) {
          this.checkedReference=packet.outgoing
          control("revoke").hidden=false
        }
      } else if (reply.preview || reply.metadata) {
        const preview = !!reply.preview
        status.textContent = preview ? "Only these particulars for " + reply.audience + " if eligible. This preview does not confirm a profile exists. File ID, revision, Pocketing and the particular reference are included. Private Regard for up to " +
          reply.lifetime/60 + " minutes. You can withdraw access. No material receipt, onward authority or external send." :
          "Private Regard · independent Light then Ray FOR Regarding. Leave unanswered, decline or return privately. No material receipt, editing, licensing or onward rights."
        part("result").textContent = JSON.stringify(reply.preview || {
          metadata: reply.metadata, visitor: reply.visitor, order: reply.order,
          ...(reply.comparison ? {comparison: reply.comparison} : {})
        }, null, 2)
        if (preview && reply.includesSection) {
          status.textContent += " On acceptance the selected J06 geometry, Squares, section and Ray references will also be available."
        } else if (reply.review) {
          const b=reply.review
          part("choice").textContent="Receipt of Hailing · use my saved TWO at TURN "+b.turn+
            " · "+b.pocket+" · address "+b.address.join(", ")+" · prepared SEVENTH "+b.phase.prepared+
            " · revision "+b.term+". Record this one receipt and compare the finite sections. No return Hailing, material receipt or rights transfer."
          if (b.screen_reference) part("choice").textContent += " B · prepared Screen "+b.screen_reference+"."
          if (b.standing) part("choice").textContent += " " + b.standing.readiness.office +
            " · " + b.standing.readiness.receiver + " · Hailing " + b.standing.furnished.hailing +
            ". B material acquisition and Tail PINNING " + b.standing.acquisition.standing + "."
          if (b.wharf_receiving) {
            part("choice").textContent += ` ${b.wharf_receiving.office} · Common Wharf receiving after signed qualification.`
          }
          control("receive-hailing").hidden=false
        } else if (!preview && reply.includesSection) {
          part("choice").textContent="Receipt unavailable. Recover the current authored and saved TWO at TURN 0 on the same signed Pocketing and address."
        } else if (!preview) {
          part("choice").textContent = "Offered marks FOR Regarding. Use your own NINTH and saved TWO for local RE-SEATING. Traversaling consequence requires your voluntary full RE-STEP."
        }
        if (!preview && reply.comparison) {
          const {own, offered, same_text: same} = reply.comparison
          part("choice").textContent += ` Literal comparison · own marks ${own.extent.join("–")} ` +
            `and offered marks ${offered.extent.join("–")} · ${same ? "exact phrase match" : "different text"}. The directed offer remains yours to regard, decline or return.`
        }
        if (!preview && reply.marble) {
          this.marble = {
            reference: reply.marble,
            pocket: reply.metadata.pocket,
            receiving: reply.review?.pocket,
            selected: marbleSelection
          }
          part("marble-chart").value = marbleSelection ? marbleChart : reply.marble.receiving_chart
          this.presentMarble()
          if (marbleSelection) part("marble-approach").focus({preventScroll: true})
        }
        control("hail").hidden = !preview
        part("answer").hidden = preview
      } else if (reply.invitation) {
        part("invitation").value = reply.invitation
        status.textContent = "Private Hailing available. No outward transmission."
      } else {
        if (reply.withdrawn) {
          part("outbox").hidden=true
          part("issued").replaceChildren()
        }
        status.textContent = reply.withdrawn ? "Hailing withdrawn. Prior readings cannot be recalled." :
          "Private Hailing · " + (reply.outcome || reply.response) + "."
        if (reply.hailingReceived) status.textContent += " Receipt of this Hailing recorded separately."
        if (reply.withdrawn || reply.response) part("invitation").value = ""
      }
      if (reply.outgoing && reply.ordinary_five) {
        const five = reply.ordinary_five
        status.textContent += " · Receiving FIVE confirmed for these marks · " + five.office +
          " · furnishing TURN " + five.turn
      }

      if (reply.shared_study) {
        const study = reply.shared_study
        status.textContent += " Shared lesson · marks " + study.source.extent.join("–") +
          " · TURN " + study.source.turn + " · “" + study.source.particular + "”."
        const displayed = reply.stage ?? reply.receipt ?? reply
        part("result").textContent = JSON.stringify({...displayed, shared_study: study}, null, 2)
      }
    })
  }

  presentRecepting() {
    const panel = this.part("recepting")
    const reading = this.part("recepting-reading")
    const appliance = this.host.appliance
    if (this.receptingDrawing) {
      this.receptingDrawing.removeFromParent()
      this.discard(this.receptingDrawing)
      this.receptingDrawing = null
      appliance.invalidate()
    }
    reading.textContent = ""
    if (!this.recepting || !panel.open) return

    const {opening, receipt} = this.recepting
    const chart = this.part("recepting-chart").value
    const face = opening.charts[chart]
    if (!face) return
    const format = point => "[" + point.map(value => Number(value.toFixed(6))).join(", ") + "]"
    const medium = opening.medium.bearing
    const condition = opening.lanterning
    const offered = receipt?.reseating?.issuing?.condition
    const optics = receipt?.optical_approach?.finite_following
    const rainbow = receipt?.rainbow_comparison
    reading.textContent = [
      receipt ? "Explicit Hailing received at own TWO" : "Prepared aperture · awaiting your election",
      `${opening.source} · ${opening.reference}`,
      `File ${opening.file.id} · saved revision ${opening.saved_revision} · TERM ${opening.term} · TURN ${opening.turn}`,
      `${opening.route.join(" → ")} · ${chart} · ${opening.dimensions.map(n => n.toFixed(6)).join(" × ")} u`,
      `HERE ${format(face.here)} → TWO ${format(face.origin)}`,
      ...face.corners.map((point, index) => `Corner ${index + 1} ${format(point)}`),
      `Basis U ${format(face.basis[0])} · V ${format(face.basis[1])} · normal ${format(face.basis[2])}`,
      `Inverse residual ${opening.inverse_residual.toExponential(3)}`,
      `B · ${opening.fifth?.source ?? "Table boundary held"} · ${opening.glass.source}`,
      ...(opening.fifth ? [`Table depth ${opening.fifth.depth.toFixed(6)} u · entry and exit rim retained`] : []),
      ...opening.glass.samples.map(sample =>
        `Glass ${sample.address} · finite ${sample.finite_computation} · material passage ${sample.material_passage}`),
      `Own MEDIUM B · TWO ${format(medium.from)} → sacral ${format(medium.toward)} · ${medium.extent.toFixed(6)} u`,
      ...[opening.medium.wall, opening.medium.receiving_face].flatMap((faceRead, index) =>
        faceRead ? [`MEDIUM ${index === 0 ? "Wall" : "TWO"} · toward ${faceRead.xt_toward_yt.disposition} · return ${faceRead.reverse_regarding.disposition}`] : []),
      condition ? `Own Lanterning · ${condition.count} · ${condition.status} · antecedent ${condition.antecedent}`
        : "Own Lanterning · exact TERM condition held",
      offered && Object.keys(offered).length ? `Offered Lanterning · ${offered.count ?? "held"} · ${offered.status ?? "held"}`
        : "Offered Lanterning · condition held in its own source",
      ...Object.entries(optics?.cuts ?? {}).map(([name, cut]) =>
        `${name} · ${cut.standing}${cut.hit ? " · parameter " + cut.hit.parameter.toFixed(6) : ""}`),
      ...(optics ? [optics.common_forward_point
        ? `Common forward point ${format(optics.common_forward_point)}`
        : "Common forward point held"] : []),
      ...(receipt?.issuing_tail_in_b ? [`Offered Tail in B ${format(receipt.issuing_tail_in_b)} · Fin and sweep held`] : []),
      ...(rainbow ? [
        `B · accepted Hailing · issuing Screen center ${format(rainbow.issuing.center)} → receiving Screen center ${format(rainbow.receiving.center)} → own sacral ${format(rainbow.receiving.own_sacral)}`,
        `Independent issuing TURN ${rainbow.issuing.turn} and receiving TURN ${rainbow.receiving.turn} · center transport inverse ${rainbow.inverse.toExponential(3)}`,
        "Reciprocal Seat and hip source remains held."
      ] : []),
      "Peer MEDIUM bearing and C/U purchase await an authorized source. Mounted fit and Sounding held."
    ].join("\n")

    if (appliance.aperture.dataset.renderer === "three") {
      const group = this.receptingDrawing = this.stroke(face.corners, 0x76d7cd, {closed: true})
      group.add(this.stroke([face.here, face.origin], 0xffdc82))
      const normalTip = face.origin.map((n, i) => n + face.basis[2][i] * opening.dimensions[0] / 2)
      group.add(this.stroke([face.origin, normalTip], 0xf8f5d3))
      if (chart === "B") {
        group.add(this.stroke([medium.from, medium.toward], 0x90b7ff))
        group.add(this.stroke(opening.glass.front, 0xffdc82, {closed: true}))
        group.add(this.stroke(opening.glass.back, 0xeaaf75, {closed: true}))
        if (rainbow) {
          group.add(this.stroke(rainbow.issuing.square, 0xf3ca83, {closed: true}))
          group.add(this.stroke(rainbow.receiving.square, 0x8ed0c4, {closed: true}))
          group.add(this.stroke(rainbow.comparison, 0xffdc82))
        }
        for (const boundary of [opening.fifth?.entry, opening.fifth?.exit]) {
          if (!boundary) continue
          for (const cut of boundary.rim_cut) group.add(this.stroke(cut.ends, 0xeaaf75))
        }
      }
      appliance.scene.add(group)
      appliance.invalidate()
    }
  }

  hideMarble() {
    this.marble = null
    this.drawMarble(null)
    this.part("marble").hidden = this.part("marble-reading").hidden = true
    this.part("marble-status").textContent = this.part("marble-approach").textContent = ""
    this.control("marble").setAttribute("aria-expanded", "false")
  }

  presentMarble() {
    if (!this.marble) return
    const {reference, pocket, receiving, selected} = this.marble
    const chart = this.part("marble-chart").value
    const source = reference.charts[chart]
    this.drawMarble(selected ? reference.charts.A.fifth : null)
    const point = p => p?.map(n => Number(n.toFixed(9))).join(", ") ?? "NIL"
    this.part("marble").hidden = false
    this.control("marble").setAttribute("aria-expanded", String(selected))
    this.part("marble-reading").hidden = !selected
    this.part("marble-status").textContent = selected
      ? `Private Regarding rechecked · TOWARD offered Pocketing ${pocket ?? "unregistered"}.`
      : "Authorized private Hailing present at FIVE · voluntary Marble Regarding available."
    this.part("marble-approach").textContent = selected ? [
      `FIVE · signed chart ${chart} · Purchasing Surfacing ${point(source.fifth)} · ${source.fifth_source}.`,
      `THIS ENCOUNTERINGMENTING WHARF · Crystal Ball Elevator · ${reference.wharf.authority}.`,
      `Offered Pocketing ${pocket ?? "NIL"}. ${receiving ? `Saved TWO affords a separate receipt election at ${receiving}.` : "Receiving registration unavailable. Current saved TWO and elected Facing remain due."}`,
      `DOWN from NINTH ${point(source.down_from_ninth.from)} → ${point(source.down_from_ninth.toward)}. Finite FOUR forward ${source.through_four.finite_forward ? "HIT" : "REFUSED"} · signed t ${source.through_four.incidence?.parameter.toFixed(9) ?? "NIL"}.`,
      `Existing Elevator course · ${source.stations.length} prepared stations · first ${point(source.stations[0].point)} · last ${point(source.stations.at(-1).point)}. ${source.elevator_source}.`,
      "Mounted FIVE-to-Wharf and Pocketing-to-Elevator correspondence NIL. Selected Regarding adds zero receipt, debit or TURN."
    ].join("\n") : ""
  }

  drawMarble(point) {
    const {appliance} = this.host
    if (this.marbleDrawing) {
      this.marbleDrawing.removeFromParent()
      this.discard(this.marbleDrawing)
      this.marbleDrawing = null
      appliance.invalidate()
    }
    if (point && appliance.aperture.dataset.renderer === "three") {
      this.marbleDrawing = marker(point, 0xf4bd75, .07)
      appliance.scene.add(this.marbleDrawing)
      appliance.invalidate()
    }
  }
}
