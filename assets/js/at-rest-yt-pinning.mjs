export function ytPinning({tag, button, select, labeled, point}) {
  const host = tag("details")
  host.dataset.ytPinning = ""
  const summary = tag("summary", "U13 · YT TOWARD YT and Netting")
  const address = tag("input")
  Object.assign(address, {type:"number", min:"1.170", max:"1.320", step:"0.001", value:"1.260"})
  const approach = select([["here", "TOWARD HERE"], ["across", "OVER ACROSS"]])
  const windowPick = select([["0","0° baseline"], ["12","12° tight upper edge"], ["24","24° high MISS"], ["36","36° high and left MISS"]])
  const trial = tag("input")
  trial.type = "checkbox"
  const measure = tag("input")
  Object.assign(measure, {type:"text", inputMode:"decimal", maxLength:24})
  const originPick = select([["seat", "seated HERE"], ["table", "structural TABLE"]])
  const unit = tag("input")
  Object.assign(unit, {type:"text", maxLength:24})
  windowPick.setAttribute("aria-label", "Bellows window for held point")
  approach.setAttribute("aria-label", "Netting approach")
  originPick.setAttribute("aria-label", "Measure origin")
  address.setAttribute("aria-label", "Groundward address")
  measure.setAttribute("aria-label", "Appointed measure")
  unit.setAttribute("aria-label", "Measure unit")
  const status = tag("p")
  status.setAttribute("role", "status")
  status.dataset.ytStatus = ""
  const ledger = tag("p")
  ledger.dataset.ytLedger = ""
  const direction = tag("p")
  direction.dataset.ytAddress = ""
  const geometry = tag("p")
  const mark = tag("p")
  const reading = tag("p")
  reading.dataset.ytWindow = ""
  const answer = tag("p")
  answer.dataset.ytMeasure = ""
  const frame = tag("div")
  Object.assign(frame.style, {position:"relative", width:"min(100%, 12rem)", border:"1px solid currentColor", marginBlock:"0.625rem"})
  frame.setAttribute("aria-hidden","true")
  const ring = marker("#e9b753", "50%")
  const displaced = marker("#79c9d9", "0")
  frame.append(ring, displaced)
  const preview = button("Preview Netting", () => previewAt())
  const hold = button("Withhold Netting", () => {
    address.value = "1.260"
    windowPick.value = "0"
    approach.value = "here"
    trial.checked = false
    previewAt("Netting withheld · original 0° point recovered.")
  })
  const back = button("BACK from U13 Netting", () => {
    host.open = false
    summary.focus({preventScroll:true})
  })
  const retain = button("Retain PRETEND measure", () => {
    const amount = measure.value.trim()
    const units = unit.value.trim()
    if (!current?.file?.placement || !/^\d+(?:\.\d+)?$/.test(amount) || !(Number(amount) > 0) ||
        !Number.isFinite(Number(amount)) || !units) {
      status.textContent = "Elect the exact File and enter a positive measure with its unit."
      return
    }
    const origin = result?.original[originPick.value]
    if (!origin) {
      status.textContent = "Recover the original signed origin before retaining the measure."
      return
    }
    measures.set(key, {amount, units, origin, originName: originPick.value, pointer:current.first.center, bearing:current.bearing, chart:current.chart})
    reference = "originating reference"
    renderMeasure()
  })
  const reReference = button("Try Square Axle reference", () => {
    if (!measures.has(key)) return
    reference = "Square Axle PRETEND · conversion NIL"
    renderMeasure()
  })
  const returnMeasure = button("BACK to appointed measure", () => {
    reference = "originating reference"
    renderMeasure()
  })
  host.append(summary,
    labeled("Groundward address", address), labeled("Netting approach", approach), preview, hold, back,
    status, ledger, direction, geometry, mark,
    labeled("Bellows window for held point", windowPick), labeled("Show .045 Monitor-plane trial", trial),
    frame, reading,
    tag("p", "How far away is this Line FROM HERE FOR you?"),
    labeled("Measure origin", originPick), labeled("Appointed measure", measure), labeled("Measure unit", unit), retain, reReference, returnMeasure, answer)

  let current
  let commands
  let key
  let result
  let reference = "originating reference"
  const measures = new Map()

  function marker(color, radius) {
    const element = tag("span")
    Object.assign(element.style, {
      display:"block", position:"absolute", transform:"translate(-50%, -50%)",
      width:"0.875rem", height:"0.875rem", border:`2px solid ${color}`, borderRadius:radius
    })
    return element
  }

  function setMarker(element, p) {
    element.hidden = p.margin < 0
    element.style.display = p.margin < 0 ? "none" : "block"
    element.style.left = `${p.uv[0] * 100}%`
    element.style.top = `${(1 - p.uv[1]) * 100}%`
  }

  const format = n => (n / 1000).toFixed(3)
  const span = limits => limits.map(format).join(" → ")
  const margin = n => n.toFixed(9)
  const describe = p => p.misses.length ? `MISS ${p.misses.join(" and ")}` :
    p.margin === 0 ? "edge contact" : "HIT"

  function previewAt(feedback = "") {
    if (!current || !commands) return
    const value = address.valueAsNumber
    if (!Number.isFinite(value) || !address.validity.valid) {
      status.textContent = "Elect an address from TRUE Line 1.170 through 1.320 at one-thousandth precision."
      return
    }
    commands({address: Math.round(value * 1000), direction:approach.value, angle:Number(windowPick.value)}, packet => {
      result = packet.yt
      status.textContent = feedback || result.first_missing
      render()
    }, refusal => { status.textContent = refusal })
  }

  function render() {
    if (!result) return
    const l = result.ledger
    const p = result.netting
    const w = result.window
    const u = result.u13
    const c = result.collar
    ledger.textContent = `Common .010 ${span(l.common)} · HERE and OVER ACROSS halves ${l.halves.map(span).join(" / ")} · TWO .015 flanks ${l.flanks.map(span).join(" / ")} · center steps ${l.steps.map(format).join(" → ")} · BACK ${l.reverse.map(format).join(" → ")}. YT₁ references XT₂ at 1.245. YT₂ references XT₃ at U13 1.260. Collar .010 ${span(l.collar_common)}. FOUR .020 source faces ${l.four_faces.join(" → ")} · same-occurrence transfer NIL.`
    direction.textContent = `PRETEND ${format(p.address)} · ${p.approach === "here" ? "TOWARD HERE" : "OVER ACROSS"} · from TRUE Line ${format(p.from_terminal)} · from 1.320 ${format(p.from_upper)} · signed from U13 ${format(p.signed_from_u13)}. World conversion and actual Netting NIL.`
    geometry.textContent = u
      ? `Filed ${u.id} · CENTER ${point(u.center)} · ZEROETH ${point(u.zeroeth.direction)} · tines ${u.tines.map(t => t.endpoints.map(point).join(" → ")).join(" / ")}. Valve ${point(c.from)} → Collar ${point(c.toward)} · signed offset ${point(c.vector)} · inverse ${point(c.inverse)} · Valve Y minus TRUE Line scalar ${margin(c.true_line_difference)} · Station 24 rise ${margin(c.station_rise)} · Valve–Collar elevation difference ${margin(c.elevation_change)}. HEAD/TAIL cylinder and Pan transform NIL.`
      : "Filed U13 geometry unavailable. HEAD/TAIL cylinder NIL."
    mark.textContent = `Original ONE ${point(result.original.point)} · prepared COB ${point(result.marks.prepared)} · actual ${point(result.marks.actual)} · authored TERM ${result.original.authored_term ?? "NIL"} · ordered marks ${result.original.authored_order?.length ?? "NIL"}.`
    frame.style.aspectRatio = String(w.width / w.height)
    setMarker(ring, w.held)
    setMarker(displaced, w.lowered)
    if (!trial.checked) displaced.style.display = "none"
    reading.textContent = `${w.angle}° · held point ${point(w.held.point)} · ${describe(w.held)} · margin ${margin(w.held.margin)} · left/right/lower/upper ${point(w.held.edges)}. ` +
      (trial.checked ? `.045 Monitor-plane trial ${describe(w.lowered)} · margin ${margin(w.lowered.margin)}. ` : "") +
      `Native Glass NEAR/REAR ${w.native_depths.map(d => `t ${margin(d.parameter)} ${d.finite ? "inside segment" : "beyond segment"}`).join(" / ")}. Current Regard disk, physical rim calibration, silhouette and fold passage NIL in this comparison.`
    renderMeasure()
  }

  function renderMeasure() {
    const saved = measures.get(key)
    answer.textContent = saved
      ? `${saved.amount} ${saved.units} · ${reference} · source ${saved.originName === "table" ? "TABLE" : "Seat"} ${saved.chart} ${point(saved.origin)} · bearing ${saved.bearing}° · retained ONE pointer ${point(saved.pointer)}.`
      : ""
  }

  windowPick.onchange = () => previewAt()
  trial.onchange = render
  host.ontoggle = () => { if (host.open && !result) previewAt() }

  return {
    host,
    close() { host.open = false },
    update(packet, request) {
      const identity = JSON.stringify([packet.occasion, packet.door, packet.draft.first, packet.file?.placement?.source ?? null])
      if (key !== identity || packet.chart !== current?.chart) {
        const reopen = host.open
        result = null
        status.textContent = ledger.textContent = direction.textContent = geometry.textContent = mark.textContent = reading.textContent = ""
        ring.style.display = displaced.style.display = "none"
        reference = "originating reference"
        key = identity
        measure.value = measures.get(key)?.amount ?? ""
        unit.value = measures.get(key)?.units ?? ""
        renderMeasure()
        if (reopen) queueMicrotask(() => { if (!result && host.open) previewAt() })
      }
      current = packet
      commands = request
    }
  }
}
