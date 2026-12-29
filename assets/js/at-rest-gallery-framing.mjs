import {ytPinning} from "./at-rest-yt-pinning.mjs"
import {galleryCameraCourse} from "./at-rest-gallery-camera-course.mjs"

const doors = Array.from({length:8}, (_, i) => `ROOMING/0${i + 1}`)
const number = value => value == null ? "NIL" : Number(value.toFixed(9))
const point = value => value ? "(" + value.map(number).join(", ") + ")" : "NIL"

function tag(name, text = "") {
  const node = document.createElement(name)
  node.textContent = text
  return node
}

function labeled(label, input) {
  const node = tag("label", label + " ")
  node.append(input)
  return node
}

function select(options) {
  const input = tag("select")
  for (const [value, label] of options) input.append(new Option(label, value))
  return input
}

function numeric(min, max, step) {
  const input = tag("input")
  Object.assign(input, {type:"number", min, max, step})
  return input
}

function button(label, action) {
  const control = tag("button", label)
  control.type = "button"
  control.onclick = action
  return control
}

function pocketEditor(ordinal, apply) {
  const name = ordinal === "first" ? "ONE" : "TWO"
  const host = tag("fieldset")
  const fields = {
    across:numeric(-1, 1, "any"), up:numeric(-1, 1, "any"), depth:numeric(-1, 1, "any"),
    foot:numeric(0, 3, "any")
  }
  const reading = tag("p")
  reading.dataset.framingPocket = ordinal
  const place = button(`Place Pocketing ${name}`, () =>
    apply(ordinal, Object.fromEntries(Object.entries(fields).map(([id, input]) => [id, input.valueAsNumber]))))
  host.append(tag("legend", `Pocketing ${name} · PRETEND framing`),
    labeled(`Across ${name}`, fields.across), labeled(`Up ${name}`, fields.up),
    labeled(`Depth ${name}`, fields.depth), labeled(`Footing ${name} elevation`, fields.foot), place, reading)
  return {host, sync(draft) { for (const [id, input] of Object.entries(fields)) input.value = draft[id] },
    show(p) {
      reading.textContent = `${p.id} · filed source ${p.source} · trial center ${point(p.center)}. Trial aperture ${p.outline.map(point).join(" → ")} · original ${p.original.map(point).join(" → ")}. Footing ${point(p.footprint.point)} · trial rounding radius ${p.footprint.radius} · actual support NIL.`
    }}
}

export function galleryFraming(regard) {
  const host = tag("details")
  host.dataset.galleryFraming = ""
  const summary = tag("summary", "All eight Doors · fashion TWO Pocketings")
  const door = select(doors.map(id => [id, id]))
  const arrangement = select([["within", "WITHIN"], ["alongside", "ALONGSIDE WITH"]])
  const rule = select([["first", "Either Footing reaches ceiling"], ["both", "Both Footings reach ceiling"]])
  const ceiling = numeric(0, 3, "any")
  const opening = numeric(0, 3, "any")
  const identity = tag("p")
  identity.dataset.framingIdentity = ""
  const status = tag("p")
  status.setAttribute("role", "status")
  const relation = tag("p")
  relation.dataset.framingRelation = ""
  const closure = tag("p")
  closure.dataset.framingClosure = ""
  const next = tag("p")
  next.dataset.framingOpening = ""
  const refusal = tag("p")
  refusal.dataset.framingRefusal = ""
  const diagonal = tag("p")
  diagonal.dataset.framingDiagonal = ""
  const midpoint = tag("p")
  midpoint.dataset.framingMidpoint = ""
  const first = pocketEditor("first", setPocket)
  const second = pocketEditor("second", setPocket)
  const exactFile = tag("p")
  exactFile.dataset.framingFile = ""
  const receiving = tag("p")
  receiving.dataset.framingReceiving = ""
  const acts = tag("p")
  const browseFile = button("Choose Groundward File for ONE", () => {
    if (!packet || pending) return
    if (pinning.wrist.pending) {
      status.textContent="File replacement withheld. Continue or withdraw the pending trial."
      return
    }
    latest.commands.openFramingFile(browseFile, done =>
      request(packet.draft, frameView, "", false, result => done(result.file), "bind"))
  })
  const clearFile = button("Clear retained File", () => {
    if (packet && !pending) request(packet.draft, frameView, "File binding cleared.", false, null, "clear")
  })
  const retainedOne = button("BACK to retained ONE", () => {
    if (!packet || pending) return
    request(packet.draft, "current", "Returned to retained ONE.", false, () => {
      if (savedView) latest.commands.restore(savedView)
      savedView = null
      first.host.querySelector("button").focus({preventScroll:true})
    })
  })
  const cameraCourse = galleryCameraCourse({tag, button, select, labeled, point, number})
  const pinning = ytPinning({tag, button, select, labeled, point})
  const nav = tag("details")
  nav.dataset.galleryNav = ""
  const navGeometry = tag("p")
  const navPurchase = tag("p")
  const navStatus = tag("p")
  navStatus.dataset.navStatus = ""
  const navLandings = tag("p")
  const order = tag("details")
  const visits = tag("p")
  const identities = tag("ol")
  identities.style.overflowWrap = "anywhere"
  order.append(tag("summary", "Authored marks on ONE and BACK"), visits, identities)
  const navOutline = tag("p")
  navOutline.dataset.navOutline = ""
  const before = button("BEFORE · retained ceiling", () => restoreNav("BEFORE · retained ceiling."))
  const withhold = button("Withhold NAV-STEP", () => restoreNav("NAV-STEP withheld. ONE and its Purchase retained."))
  const reclasp = button("Dry re-clasp NAV-STEP", () => restoreNav("NAV-STEP dry re-clasped at BEFORE."))
  nav.append(tag("summary", "Ceiling, Floor and NAV-STEPPING"), navOutline, order, navGeometry, navLandings, navPurchase,
    before,
    button("Try NAV-STEP · prepared TURN ONE", () => tryNav("within")),
    button("Try NAV-STEP · prepared TURN TWO", () => tryNav("along")),
    withhold, reclasp,
    button("Check qualified ONWARD", () => {
      if (!packet || pending) return
      request(packet.draft, frameView, "", false,
        result => status.textContent = "ONWARD held. " + result.nav.first_refusal)
    }),
    navStatus, cameraCourse.host, pinning.host)
  const work = tag("div")
  work.hidden = true
  const visit = button("Visit succeeding framing UP OVER", () => {
    if (!packet || pending || frameView === "succeeding") return
    savedView = latest.commands.capture()
    request(packet.draft, "succeeding", "Succeeding framing · PRETEND", false, result => latest.commands.lookFraming(result.render.next))
  })
  const back = button("BACK to current framing", () => {
    if (!packet || pending || frameView === "current") return
    request(packet.draft, "current", "Returned to the current framing.", false, () => {
      if (savedView) latest.commands.restore(savedView)
      savedView = null
      visit.focus({preventScroll:true})
    })
  })

  work.append(labeled("Pocketing arrangement", arrangement), browseFile, clearFile, exactFile,
    first.host, receiving, acts, retainedOne, second.host, relation,
    labeled("Closure ceiling", ceiling), labeled("Closure rule", rule),
    button("Set closure Conditioning", () => edit({ceiling:ceiling.valueAsNumber, rule:rule.value}, "Closure Conditioning compared.")),
    closure, labeled("Succeeding opening elevation", opening),
    button("Set succeeding opening Conditioning", () => edit({opening:opening.valueAsNumber}, "Opening Conditioning compared.")),
    next, visit, back, nav, diagonal, midpoint, refusal,
    ...[["zero", "Regard TURN ZERO"], ["within", "Regard TURN ONE · WITHIN"], ["along", "Regard TURN TWO · ALONG WITH"]].map(
      ([mode, label]) => button(label, () => regard(mode))),
    button("Withhold framing", () => {
      if (pending) return
      if (savedView) latest.commands.restore(savedView)
      savedView = null
      frameView = "current"
      if (packet) {
        navMode = "zero"
        packet = {...packet, view:"current", nav:{...packet.nav, mode:"zero"}}
        render(false)
      }
      latest.commands.paintFraming(null)
      status.textContent = "Withheld at the retained Door. Earlier draft retained."
    }),
    button("Re-clasp prepared framing", () => {
      if (pending) return
      if (savedView) latest.commands.restore(savedView)
      savedView = null
      request(null, "current", "Prepared framing re-clasped.", true)
    }),
    button("BACK to Gallery bearings", () => {
      close()
      summary.focus({preventScroll:true})
    }))
  let originalView
  const pivot = numeric(-180,180,1)
  pivot.value=0
  pivot.type="range"
  pivot.oninput=()=>{
    if (!latest?.commands.pivotWrist) return
    originalView ??= latest.commands.capture()
    latest.commands.pivotWrist(originalView,Number(pivot.value),pinning.axis())
    status.textContent=(pinning.axis()?"Square Axle":"View center · Axle unavailable")+" · free Regarding "+pivot.value+"°. Visual Detent and physical occlusion unverified."
  }
  const restoreView=()=>{
    if (originalView) latest.commands.restore(originalView)
    originalView=null
    pivot.value=0
  }
  host.append(summary, labeled("Approach surveyed Door", door), identity, status,
    labeled("Free Regarding in degrees",pivot),button("BACK to Wrist view",restoreView),work)

  let latest
  let packet
  let pending
  let savedView
  let frameView = "current"
  let navMode = "zero"
  const drafts = new Map()

  function setPocket(which, fields) {
    edit({[which]:fields}, `Pocketing ${which === "first" ? "ONE" : "TWO"} placed in PRETEND.`)
  }

  function edit(fields, feedback) {
    if (!packet) return
    request({...packet.draft, ...fields}, frameView, feedback)
  }

  function tryNav(mode) {
    if (!packet || pending) return
    if (!savedView) savedView = latest.commands.capture()
    request(packet.draft, "succeeding", "THEN · proposed Floor in PRETEND.", false,
      result => latest.commands.lookFraming(result.render.next), null, mode)
  }

  function restoreNav(feedback) {
    if (!packet || pending) return
    request(packet.draft, "current", feedback, false, () => {
      if (savedView) latest.commands.restore(savedView)
      savedView = null
    }, null, "zero")
  }

  function request(draft, view = "current", feedback = "", sync = false, apply, fileAction, mode, yt, reject) {
    if (fileAction && pinning.wrist.pending) {
      status.textContent="File change withheld. Continue staging or withdraw the pending trial first. Regarding remains free."
      return
    }
    if (!latest?.commands.touch || pending || latest.commands.pending() || !host.open) {
      reject?.("Gallery busy or unavailable")
      return
    }
    const active = pending = {}
    setTimeout(()=>{ if(pending===active) interrupt("Gallery reply missing") },10000)
    const {holding, occasion} = latest.commands.touch
    latest.commands.frame({draft, view, holding, occasion, chart:latest.chart, file_action:fileAction, yt, nav_mode:mode ?? (view === "current" ? "zero" : navMode)}, reply => {
      if (pending !== active) return
      pending = null
      if (reply.refusal) {
        pinning.wrist.interrupt(reply.refusal)
        status.textContent = reply.refusal
        reject?.(reply.refusal)
        return
      }
      pinning.wrist.verified()
      packet = reply.framing
      frameView = packet.view
      navMode = packet.nav.mode
      drafts.set(latest.door, packet.draft)
      if (sync) syncFields()
      render()
      status.textContent = feedback || packet.first_refusal
      apply?.(packet)
    })
  }

  function syncFields() {
    const d = packet.draft
    first.sync(d.first)
    second.sync(d.second)
    arrangement.value = d.arrangement
    rule.value = d.rule
    ceiling.value = d.ceiling
    opening.value = d.opening
  }

  function render(paint = true) {
    const r = packet
    work.hidden = !r
    if (!r) {
      identity.textContent = ""
      return
    }
    renderNav(r.nav, r.file)
    cameraCourse.update(latest, r)
    pinning.update(r, (requestYt, accept, reject) =>
      request(r.draft, frameView, "", false, accept, null, null, requestYt, reject))
    const c = r.closure
    const o = r.opening
    const q = r.relation
    const m = r.midpoint
    identity.textContent = `${r.door} · ${r.chart} · ${r.owner} · FIRST TOUCH ${r.occasion} · surveyed bearing ${number(r.bearing)}° · Eye ${point(r.eye)} toward ${point(r.camera_target)}. Receiving aperture ${r.native_receiver.map(point).join(" → ")}. ${r.view === "current" ? "Current" : "Succeeding"} framing.`
    first.show(r.first)
    second.show(r.second)
    renderFile(r.file)
    relation.textContent = `${q.arrangement} · enclosure margins ${point(q.margin)} · signed planar gap ${point(q.separation)} · depth ${number(q.depth)} · enclosed ${q.enclosed ? "yes" : "no"} · common edge ${q.common_edge ? "yes" : "no"} · projected overlap ${q.projected_overlap ? "yes" : "no"}. Loaded interference NIL.`
    closure.textContent = `Ceiling ${number(c.elevation)} · signed Footing distances ${point(c.distances)} · ${c.order} at equal further travel · ${c.rule === "both" ? "Both required" : "Either sufficient"} · trial condition ${c.ready ? "reached" : "held"}. Prospective mark ${point(c.prospective)} from ${c.mark_basis} · displayed trial mark ${point(c.displayed)}. Prepared COB ${point(r.mark.prepared)} · actual ${point(r.mark.actual)} · ${r.mark.source}.`
    next.textContent = `Succeeding opening ${number(o.elevation)} · signed gap or overlap ${number(o.gap)} · inverse ${number(o.inverse)} · trial positions ${o.next_centers.map(point).join(" / ")}. Parents ${o.parents.join(" + ")}. Actual preceding Purchase and succeeding Stitching NIL.`
    diagonal.textContent = `Fixed Seat ${point(r.local_seat)} · Stanchion ${r.fixed_stanchion.map(point).join(" → ")} · axis ${point(r.fixed_axis)}. Pocket frame axes ${r.axes.map(point).join(" / ")} · surveyed pivot ${number(r.pivot_degrees)}°, inverse ${number(r.inverse_degrees)}°, residual ${number(r.pivot_inverse)}. Native Pocket offset ${point(r.diagonal.measured)} · Square trial ${point(r.diagonal.proposal)} from two ${number(r.diagonal.leg)} legs. Residuals ${r.diagonal.controls.map(item => `${item.kind} ${point(item.residual)}`).join(" / ")}. Fitted transform and CUBICAL Caging retaining face NIL.`
    midpoint.textContent = `Two .005s THROUGH 1.275 · computed arrivals ${m.below.toFixed(12)} and ${m.above.toFixed(12)} · signed remainders ${m.remaining_here.toFixed(12)} and ${m.remaining_across.toFixed(12)} · combined ${m.remaining_total.toFixed(12)}. The .04 centers are 1.250 and 1.275. Arithmetic overlap ${m.seam_overlap}. Physical registration NIL.`
    refusal.textContent = r.first_refusal
    visit.disabled = r.view === "succeeding"
    back.disabled = r.view === "current"
    if (paint) latest.commands.paintFraming(r.render)
  }

  function renderNav(n, file) {
    const p = n.purchase
    const turn = {zero:"BEFORE", within:"THEN · prepared TURN ONE", along:"THEN · prepared TURN TWO"}[n.mode]
    navStatus.textContent = `${turn} · material TURN ${n.material_turn} · fitted support and carried Loop NIL. ${n.first_refusal}`
    navGeometry.textContent = `Preceding ceiling ${point(n.preceding.origin)} · normal ${point(n.preceding.normal)}. Proposed Floor ${point(n.floor.origin)} · normal ${point(n.floor.normal)}. Signed offset ${point(n.offset)} · height ${number(n.vertical_offset)} · inverse ${point(n.inverse)} · residual ${n.inverse_residual.toExponential(6)}. Finite trial bounds at preceding and succeeding faces · ${point(n.preceding.surface[0])} → ${point(n.floor.surface[0])}.`
    navLandings.textContent = n.landings.map(landing =>
      `${landing.name} · ${landing.outline.map(point).join(" → ")}`).join(" / ") + ". Filed comparison · fitted interlock NIL."
    navPurchase.textContent = p.halves.map(half => `${half.office} ${number(half.extent)} · ${half.endpoints?.map(point).join(" → ") ?? "NIL"}`).join(" / ") +
      `. Prepared ONE ${number(p.available)} · chord ${number(p.chord)} · bend ${number(p.bend)}° · reservation per new Pocketing ${number(p.reservation_per_new_pocketing)}. Pointing-able Thing · prepared ${point(n.pointing.prepared)} · actual ${point(n.pointing.actual)}. Actual payout, securing and debit NIL.`
    const marks = file?.marks
    identities.replaceChildren()
    visits.textContent = "Order withheld. " + (file?.order_refusal || file?.refusal || "Recover the original authored File, FIRST, TURN and signed ONE.")
    if (marks) {
      const path = rows => rows.map(row => row.address).join(" → ")
      const legs = points => points?.map(point).join(" → ") ?? "NIL"
      visits.textContent = `ONE ${path(marks.forward)} · BACK ${path(marks.back)}. Prepared COB then Human ${legs(p.inverse)} · BACK ${legs(p.forward)}. Mark positions NIL.`
      for (const row of marks.forward) {
        identities.append(tag("li", `${JSON.stringify(row.mark)} · cumulative ${row.cumulativeCount} · identity ${row.identity}`))
      }
    }
    const outline = file?.placement?.outline_incidence
    navOutline.textContent = outline
      ? `Surveyed ONE trial · finite segment ${outline.segment_receives ? "HIT" : "MISS"} · extended outline ${outline.extension_receives ? "HIT" : "MISS"} · first failed corner ${outline.first_miss == null ? "NIL" : outline.first_miss + 1}. Ordered extension parameters and signed margins ${outline.rays.map(ray => point([ray.parameter, ray.edge_margin])).join(" / ")}. Clipped receiver UV ${outline.clipped_uv?.map(point).join(" → ") || "NIL"}. Authored mark order ${file.marks ? file.marks.ordered_addresses.join(", ") : "NIL"}.`
      : ""
  }

  function renderFile(file) {
    const one = file?.placement
    clearFile.hidden = !file?.retained
    retainedOne.disabled = !one
    exactFile.textContent = one
      ? `Antecedent File · ${file.label} · revision ${one.source.revision} · authorized parent ${one.source.folder}.`
      : file?.refusal ?? ""
    receiving.textContent = one
      ? `PRETEND address ${point(one.address)} through ${one.original_chart} · directed tangent ${point(one.direction)} · incidence ${number(one.incidence.signed)} · ${one.incidence.result} · finite margin ${number(one.incidence.edge_margin)} · inverse residual ${one.residual.toExponential(6)} · depth ${number(one.address[2])} · veiling NIL. Ordered Square ${one.square.corners.map(point).join(" → ")} · axes ${one.square.axes.map(point).join(" / ")} · scale ${point(one.square.scale)} · hand ${number(one.square.handedness)} · ${one.square.receiving_side}. I ${point(one.square.normalized_flat.i)} · LEFT ${point(one.square.normalized_flat.left)} · XT ${point(one.square.normalized_flat.xt)}. ${one.ribbon}`
      : ""
    acts.textContent = one
      ? `Issuing / FIRST PINNING · ${file.issuing} Confirmationing · ${file.confirmation} Filing guard · ${file.filing} Fitted Footing NIL.`
      : ""
  }

  function close() {
    cameraCourse.close()
    pinning.close()
    if (savedView) latest?.commands.restore(savedView)
    pending = packet = savedView = null
    frameView = "current"
    navMode = "zero"
    latest?.commands.paintFraming(null)
    work.hidden = true
    host.open = false
  }

  arrangement.onchange = () => edit({arrangement:arrangement.value}, "Arrangement compared.")
  door.onchange = () => {
    if (latest.commands.pending()) return
    pending = null
    latest.commands.navigate(door.value, door)
  }
  host.ontoggle = () => {
    if (host.open) request(drafts.get(latest.door) ?? null, "current", "", true)
    else close()
  }

  function interrupt(reason) {
    pending=null
    pinning.wrist.interrupt(reason)
  }
  return {host, close, interrupt, wrist:pinning.wrist.read, update(current) {
    const changedDoor = !latest || current.door !== latest.door
    const changedChart = !latest || current.chart !== latest.chart
    if (latest && (changedDoor || changedChart)) {
      originalView=null
      pivot.value=0
      interrupt("Door or chart changed")
    }
    latest = current
    cameraCourse.update(current, changedDoor || changedChart ? null : packet)
    door.value = current.door
    host.hidden = !current.commands.touch
    if (host.open && (changedDoor || changedChart)) {
      pending = null
      if (changedDoor) {
        packet = savedView = null
        frameView = "current"
        navMode = "zero"
        work.hidden = true
      }
      request(drafts.get(current.door) ?? null, frameView, "", true)
    }
  }}
}
