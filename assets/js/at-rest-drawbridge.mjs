const number = value => value == null ? "NIL" : Number(value.toFixed(9))
const point = values => values ? `(${values.map(number).join(", ")})` : "NIL"

function node(tag, text = "") {
  const element = document.createElement(tag)
  element.textContent = text
  return element
}

function select(name, options, change) {
  const label = node("label", name + " ")
  const field = node("select")
  for (const [value, text] of options) field.append(new Option(text, value))
  field.onchange = change
  label.append(field)
  return {label, field}
}

export function drawbridgeCourse() {
  const host = node("details")
  host.dataset.drawbridge = ""
  const summary = node("summary", "OAG · Drawbridge and prospective STEP")
  const station = select("Drawbridge Station", [24, 25, 26, 27, 28].map(n => [n, `Station ${n}`]), () => {
    request(packet?.preview ? "preview" : "read")
  })
  const slice = select("Bellows slice", [["0", "Bellows 0 · 0°"], ["1", "Bellows 1 · 12°"], ["2", "Bellows 2 · 24°"], ["3", "YT · 36°"]], renderSlice)
  const elevation = node("input")
  elevation.type = "number"
  elevation.step = "any"
  elevation.value = "1.275"
  const position = node("label", "Prospective STEP elevation ")
  position.append(elevation)
  const direction = select("Directed comparison", [["here", "TOWARD HERE"], ["across", "OVER ACROSS"]])
  const status = node("p")
  status.setAttribute("role", "status")
  status.tabIndex = -1
  const row = node("p")
  row.dataset.drawbridgeStation = ""
  const marks = node("p")
  marks.dataset.drawbridgeMarks = ""
  const table = node("p")
  const halves = node("p")
  const passage = node("div")
  passage.dataset.halfPassageway = ""
  const compareHalf = node("button", "Regard HALF from 27 → 28")
  const returnHalf = node("button", "Return 28 → 27")
  const changeOffice = node("button", "PRETEND the line FROM DOWN UNDER")
  const centered = node("div")
  centered.dataset.centeredPurchase = ""
  for (const button of [compareHalf, returnHalf, changeOffice]) button.type = "button"
  changeOffice.hidden = true
  changeOffice.onclick = () => {
    const office = packet.passage.centered.office === "under" ? "up" : "under"
    request(packet.choice ? "preview" : "read", false, true, office)
  }
  returnHalf.disabled = true
  compareHalf.onclick = () => request(packet?.choice ? "preview" : "read", false, true)
  returnHalf.onclick = () => request(packet?.choice ? "preview" : "read", false, false)
  const filed = node("p")
  const glass = node("div")

  function button(label, operation) {
    const control = node("button", label)
    control.type = "button"
    control.onclick = () => request(operation, true)
    return control
  }

  const controls = [
    button("PRETEND STEP", "preview"), button("Withhold STEP", "withhold"),
    button("Re-clasp original", "re-clasp"), button("BACK from Drawbridge", "back")
  ]

  const readiness = node("section")
  readiness.dataset.bodilyReadiness = ""
  const regardLabel = node("h4", "Ready ALONG THROUGH TURN TWO · PRETEND Regardings")
  const regardBody = node("div")
  const regardChoices = [
    ["zero", "Regard TURN ZERO · arrival"],
    ["within", "Regard TURN ONE · WITHIN"],
    ["along", "Regard TURN TWO · ALONG WITH"]
  ].map(([mode, label]) => {
    const control = node("button", label)
    control.type = "button"
    control.onclick = () => request(packet?.choice ? "preview" : "read", false, null, null, mode)
    return [mode, control]
  })
  const regardBack = node("button", "BACK to TURN ZERO Regarding")
  regardBack.type = "button"
  regardBack.onclick = () => request(packet?.choice ? "preview" : "read", false, null, null, "zero", true)
  readiness.append(regardLabel, ...regardChoices.map(([, control]) => control), regardBack, regardBody)

  host.append(summary, station.label,
    node("p", "1.17 through 1.32 · SIXTH 1.23 · Collar midpoint 1.275 · SEVENTH 1.32."),
    row, table, position, direction.label, ...controls, status, marks, readiness,
    node("h4", "HALF and prepared ONE"), halves, compareHalf, returnHalf, passage, changeOffice, centered,
    node("h4", "Bellows Camera through finite Glass"), slice.label, filed, glass)

  let latest
  let savedView
  let packet
  let pending
  let available = false
  let requestedRegard

  function request(operation, focus = false, passageChange = null, office = null, mode = null, returnRegard = false) {
    if (!available || pending || !host.open) return
    const priorChoice = passageChange == null && mode == null ? null : packet?.choice
    const height = priorChoice?.elevation ?? elevation.valueAsNumber
    if (operation === "preview" && !Number.isFinite(height)) {
      status.textContent = "Choose a finite elevation before PRETEND."
      return
    }
    const signed = latest.commands.touch
    const active = pending = {}
    const choice = {station:Number(station.field.value), operation, chart:latest.chart,
      holding:signed?.holding, occasion:signed?.occasion,
      elevation:height || 0, direction:priorChoice?.direction ?? direction.field.value,
      passage: passageChange ?? ((operation === "read" || operation === "preview") && Boolean(packet?.passage)),
      passage_side:direction.field.value, line_office:office ?? packet?.passage?.centered.office ?? "up",
      regarding:mode ?? (["read", "preview"].includes(operation) ? packet?.readiness?.mode : null) ?? "zero"}
    latest.commands.drawbridge(choice, reply => {
      if (active !== pending) return
      pending = null
      if (reply.refusal) {
        status.textContent = reply.refusal
        if (focus) status.focus({preventScroll:true})
        return
      }
      packet = reply.drawbridge
      latest.commands.paintDrawbridge(packet.render, packet.passage?.centered.render, packet.readiness?.render)
      if (operation === "back") {
        if (savedView) latest.commands.restore(savedView)
        host.open = false
        summary.focus({preventScroll:true})
        return
      }
      render()
      if (mode !== null) {
        status.textContent = "Prospective Regarding ready at material TURN ZERO."
        if (returnRegard) regardChoices[0][1].focus({preventScroll:true})
        return
      }
      if (passageChange !== null) {
        status.textContent = office
          ? "PRETEND office changed. The same line and Horse Stanchion stand."
          : passageChange
            ? "27 → 28 · detached HALF and ONE FROM THERE."
            : "28 → 27 · original locality retained."
        if (!passageChange) compareHalf.focus({preventScroll:true})
        return
      }
      const feedback = {
        preview: "PRETEND STEP · original COB mark retained.",
        withhold: "STEP withheld. Original comparison restored.",
        "re-clasp": "Re-clasped the original comparison."
      }
      status.textContent = feedback[operation] ?? "Current FIRST TOUCH · prepared Drawbridge."
      if (focus) status.focus({preventScroll:true})
      if (requestedRegard) {
        const next = requestedRegard
        requestedRegard = null
        request(packet.choice ? "preview" : "read", true, null, null, next)
      }
    })
  }

  function render() {
    const {station: s, camera, halves: h, signed_delta: d} = packet
    row.textContent = `Station ${s.station} · FIRST TOUCH ${packet.occasion} · ${packet.session} · ${packet.chart} ${packet.door} Eye ${point(camera.eye)} → ${point(camera.toward)}. Seat ${point(packet.seat)} · Bar at I/TWO ${point(packet.bar)} · authored I ${packet.authored_i ?? "NIL"} · civic ${s.letter}, cage sample ${s.sample} · Detent NIL. Filed plan bearing ${s.plan_bearing}° · helical UP ${number(s.helical_up)} · PRETEND UP ${number(s.signed_up)}. Station ${point(s.reference)} → trial ${point(s.trial)}.`
    row.textContent += " Camera Glass comparison · " + camera.glass.map(cut => `${cut.face} ${point(cut.incidence?.point)} ${cut.incidence?.inside ? "inside" : "outside or no cut"}`).join(" · ") + "."
    table.textContent = `Filed Table diameter · ${packet.table.marks.map(mark => `${mark.label} ${point(mark.point)}`).join(" · ")}. Three extents ${packet.table.spans.map(number).join(" + ")}. Connection to the excursion remains open.`
    marks.dataset.elevation = packet.choice?.elevation ?? ""
    marks.textContent = `Original ${packet.actual ? "signed COB mark" : "prepared COB reference"} ${point(packet.reference)} · actual ${point(packet.actual)} · prospective ${point(packet.preview)} · source ${packet.source}. ` +
      (d ? `Apparent miss comparison. Signed difference ${number(d.directed)} EX-TENT ${packet.choice.direction === "here" ? "TOWARD HERE" : "OVER ACROSS"} · UP displacement ${number(d.up)} · vector ${point(d.vector)}.` : "No prospective displacement.")
    halves.textContent = h.offices.map(half =>
      `${half.office} ${half.extent} · ${half.endpoints.map(point).join(" → ")} · actual ${point(half.actual)}`).join(". ") +
      `. Shared ${point(h.shared)} · prepared ONE ${number(h.prepared_one)} · chord ${number(h.chord)} · inverse ${h.inverse?.map(point).join(" → ") ?? "NIL"}. Separate curved comparison · developed ${number(h.curved_comparison.developed)} · chord ${number(h.curved_comparison.chord)}. Entering HALF and Road receipt NIL. ${h.first_missing}`
    renderReadiness(packet.readiness)
    renderPassage(packet.passage)
    renderSlice()
  }

  function renderReadiness(r) {
    for (const [mode, control] of regardChoices) {
      control.disabled = !r
      control.setAttribute("aria-pressed", String(r?.mode === mode))
    }
    regardBack.disabled = !r || r.mode === "zero"
    regardBody.replaceChildren()
    if (!r) return
    const m = r.measure
    const b = r.body
    const selected = {
      zero: `Original prepared Purchase · both HALVES at arrival. The .01 remains available with no expenditure.`,
      within: `.01 WITHIN the preceding .09 · .040 + .005 + .005 + .040 = .090. Count the included .010 once. The prepared .09 still measures ${m.within}.`,
      along: `.01 ALONG WITH the succeeding .09 · the succeeding .09 excludes this same prepared .01. ${m.companion} + .01 = ${m.along_sum}, or .050 + .050. No material expenditure.`
    }
    const readPin = p => p
      ? `Elevation ${number(p.elevation)} · vertical ${point(p.vertical)} · centered line ${point(p.line)} at signed address ${number(p.signed_address)} · ${p.inside ? "inside the finite ONE" : "outside the finite ONE"}.`
      : "Choose a prospective STEP elevation for its signed pin comparison."
    const hit = h => h ? `t ${number(h.parameter)}, incidence ${number(h.signed)}, UV ${point(h.uv)}, ${h.inside ? "interior" : "outside or boundary"}` : "parallel"
    const faces = node("ul")
    for (const face of r.thin.faces) {
      faces.append(node("li", `Normal ${number(face.offset)} · face ${face.boundary.map(point).join(" → ")} · hit ${point(face.incidence?.point)} · ${hit(face.incidence)}.`))
    }
    const bodily = node("ul")
    for (const trial of b.trials) {
      bodily.append(node("li", `Pitch ${trial.pitch}° · XT/YT ${trial.hips.map(point).join(" → ")} · plan ${point(trial.displacement)} at ${number(trial.plan_bearing)}° · span ${number(trial.span)} · −.010 ${number(trial.minus)} ${point(trial.minus_vector)} · +.010 ${number(trial.plus)} ${point(trial.plus_vector)} · residual ${number(trial.residual)} · rise ${number(trial.rise)} · excess over .040 ${number(trial.rise_excess)} · 1.230 cut ${point(trial.crossing?.point)} · inverse residual ${number(trial.inverse_residual)}.`))
    }
    regardBody.append(
      node("p", selected[r.mode]),
      node("p", `${r.identity} ${r.occasion} · current signed owner · P ${point(r.center)} · d ${point(r.direction)} · Square normal ${point(r.thin.normal)} · native inverse ${point(r.inverse)}. The signed .005 references are ${m.contributions.join(" and ")}. Road, File/TERM continuation and Caging receiver NIL.`),
      node("p", `Axial addresses ${r.axial.map(a => `${a.address.toFixed(3)} ${point(a.point)}`).join(" · ")}. Normal .010 gives along-Line ${number(r.thin.along)}. Normal .040 gives ${number(r.seam.along)}. THE LAWFUL QUADRANGLING MENTING. Mounted support NIL.`),
      faces,
      node("p", `Finite .01 controls · parallel ${hit(r.controls.parallel)} · grazing ${hit(r.controls.grazing)} · outside ${hit(r.controls.outside)} · reversed ${hit(r.controls.reversed)}.`),
      node("p", `Curved overlap ${number(r.intervals.curved_overlap)} · filed straight interval ${number(r.intervals.filed_straight)}. Against .045 their shortfall is ${number(r.intervals.shortfall)} and excess ${number(r.intervals.excess)}. Excess after .010 is ${number(r.intervals.excess_after_cent)}. Straight receiving binding NIL.`),
      node("p", `Seat ${point(b.seat)} · Sacral ${point(b.sacral)} · Eye ${point(b.eye)}. Seat quarter ${number(b.quarter_seat)} and Hip half ${number(b.hip_half_span)} · separate Sacral setback ${number(b.sacral_setback)}. Hip midpoint .085 bearing ${number(b.hip_bearing)}°. Neutral bodily δ ${number(b.neutral_delta)} · trial δ/2 ${number(b.trial_half_delta)}. Pitch excess difference ${number(b.pitch_difference)}.`),
      bodily,
      node("p", `Surveyed /01 and /05 ${point(r.rooms.azimuths)}° · after reversing /05 ${number(r.rooms.reversal_delta)}° · two .045 resultant ${number(r.rooms.magnitude)} with vector ${point(r.rooms.resultant)}. CUBICAL comparison 10 × (.090 + .010) = ONE. Installed scale, placement and retaining faces NIL.`),
      node("p", `Down from 1.750 trial ${r.ceiling_addresses.map(a => `${a.down.toFixed(3)} → ${a.elevation.toFixed(3)}`).join(" · ")}. Collar 1.275 stands ${number(r.collar_offset.above_trial_seam)} above the upper trial S-E-A-M and ${number(r.collar_offset.below_seventh)} below SEVENTH.`),
      node("p", readPin(r.pin) + " Lower control: " + readPin(r.lower_control))
    )
  }

  function renderPassage(reading) {
    returnHalf.disabled = !reading
    passage.replaceChildren()
    renderCentered(reading?.centered)
    if (!reading) return
    const r = reading
    const one = r.succeeding
    const finite = hit => hit
      ? `${hit.allowed ? "inside within ONE" : "refused"} · travel ${number(hit.parameter)} · signed incidence ${number(hit.signed)} · point ${point(hit.point)}`
      : "refused · parallel"
    passage.append(
      node("p", `27 → 28 · FIRST TOUCH ${r.parent_occurred_at}. Station addresses ${r.stations.map(s => `${s.station} (${s.id})`).join(" → ")}. Curved source ${r.source} at ${point(r.original)} starts ${r.first_stock.state === "start_inside" ? "inside Monitor stock" : r.first_stock.state}. First stock boundary ${point(r.first_stock.events[0]?.point)}.`),
      node("p", `Preceding filed SEAM HALF ${number(r.inherited.developed)} · chord ${number(r.inherited.chord)} · shared curved joint ${point(r.shared)}. Entering HALF ${number(r.entering.developed)} · chord ${number(r.entering.chord)} · terminal ${point(one.origin)} · signed terminal tangent ${point(r.terminal_tangent)}. Curved ONE chord ${number(r.chord)}. Seated joint ${point(r.seated_joint)} · separation ${number(r.joint_distance)}. Road receipt, operative Loop and supported side NIL. ${r.first_missing}`),
      node("p", `PRETEND ONE FROM THERE · new origin ${point(one.origin)} · ${one.side === "here" ? "HERE" : "OVER ACROSS"} · direction ${point(one.direction)}. Finite trial face ${one.boundary.map(point).join(" → ")}. Positive control ${finite(one.positive)}. Reversed face ${finite(one.wrong_side)}. Fixed original origin ${finite(one.fixed_origin)}. Actual Stitching Purchase NIL.`),
      node("p", `Archived Cloth ${r.cloth.archived} · gap ${number(r.cloth.separation)} · lateral ${number(r.cloth.lateral)} · vertical ${number(r.cloth.vertical)} · fixed-origin shortfall ${number(r.cloth.fixed_shortfall)}. Inverse 28 → 27 restores ${point(one.returned_start)} then ${point(one.inverse_parent)} from local parent ${point(one.parent_in_new_frame)}. The original FIRST TOUCH and COB mark are retained.`)
    )
  }

  function renderCentered(reading) {
    changeOffice.hidden = !reading
    centered.replaceChildren()
    if (!reading) return
    const r = reading
    const current = r.office === "under" ? r.after : r.before
    changeOffice.textContent = r.office === "under"
      ? "Restore UP FOR PRETENDING FROM THERE" : "PRETEND the line FROM DOWN UNDER"
    const line = ends => ends.map(point).join(" → ")
    const faces = node("ul")
    for (const face of r.seam.faces) {
      const hit = face.incidence
      faces.append(node("li", `Signed face ${number(face.offset)} · center ${point(face.center)} · normal ${point(face.normal)} · ${line(face.boundary)}. Along ONE: ${hit ? point(hit.point) + " · signed incidence " + number(hit.signed) : "parallel"}.`))
    }
    centered.append(
      node("h4", "Succeeding ONE THROUGH CENTER"),
      node("p", `HALF FOR HERE −.500 ${point(r.here)} · P ${point(r.center)} · HALF FOR OVER ACROSS +.500 ${point(r.across)}. ONE ${number(r.length)} · directed bearing ${point(r.direction)}. Former forward ONE at the same P ${line(r.comparable_forward)}. Separate seated candidate ${point(r.seated_candidate)}.`),
      node("p", `Entering HALF overlap with HERE ${number(r.entering_overlap.here)} and OVER ACROSS ${number(r.entering_overlap.across)}. Reversing the bearing keeps P and changes the direction dot product to ${r.reverse.bearing_dot.toFixed(0)}.`),
      node("h4", ".04 S-E-A-M · THE LAWFUL QUADRANGLING MENTING"),
      node("p", `Source Square ${line(r.seam.square)} · normal ${point(r.seam.square_normal)}. Parallel comparison faces preserve the source Square dimensions and orientation. ONE remains ${number(r.length)}.`),
      faces,
      node("p", `Prospective pin ${point(r.pin?.point)}. ${r.pin ? r.pin.source + " at elevation " + number(r.pin.elevation) : "Elect a bounded prospective STEP to read the full point."} Actual Road receiver and material pin NIL.`),
      node("p", `PRETEND office · ${current.office}. Same directed line ${line(current.line)}. BACK ${line(r.inverse)}.`),
      node("p", `Horse Stanchion fixed · before ${line(r.stanchion.before)} · after ${line(r.stanchion.after)} · orientation ${point(r.stanchion.before_axis)} → ${point(r.stanchion.after_axis)}. Live RE-STEP remains held.`)
    )
  }

  function renderSlice() {
    if (!packet) return
    const s = packet.bellows[Number(slice.field.value)]
    filed.textContent = `${packet.bellows.slice(0, 3).map(row => `${row.office} filed elevation ${row.filed_elevation}`).join(" · ")}. YT uses a separate PRETEND elevation trial. 24° and 36° retain their own slices.`
    const original = node("p", `${s.source} · ${s.office} ${s.degrees}° · Eye ${point(s.from)} · direction ${point(s.direction)}. Filed elevation ${s.filed_elevation} · section ${s.section.map(point).join(" → ")} · aperture ${s.opening.map(point).join(" → ")}.`)
    const line = (title, cuts) => node("p", title + " · " + cuts.map(cut =>
      `${cut.face} Glass ${point(cut.incidence?.point)} · ${cut.incidence?.inside ? "inside" : "outside or no cut"} · direction ${point(cut.direction)} · normal ${point(cut.normal)} · signed incidence ${number(cut.incidence?.signed)} · return ${point(cut.return)} · finite boundary ${cut.boundary.map(point).join(" → ")}`).join(" / "))
    glass.replaceChildren(original, line("Filed", s.original))
    if (s.preview) glass.append(line("PRETEND YT", s.preview))
    glass.append(line("Return", s.returned))
  }

  function reset() {
    pending = packet = savedView = requestedRegard = null
    latest?.commands.paintDrawbridge(null)
    status.textContent = row.textContent = marks.textContent = ""
    table.textContent = halves.textContent = filed.textContent = glass.textContent = ""
    renderPassage(null)
    renderReadiness(null)
    host.open = false
  }

  host.ontoggle = () => {
    if (host.open) {
      savedView = latest.commands.capture()
      const next = requestedRegard
      requestedRegard = null
      request("read", Boolean(next), null, null, next)
    } else reset()
  }

  return {host, reset, regard(mode) {
    if (!available) return
    if (host.open && !pending) request(packet?.choice ? "preview" : "read", true, null, null, mode)
    else {
      requestedRegard = mode
      host.open = true
    }
  }, update(current, ready) {
    const changed = latest && (current.door !== latest.door || current.commands.touch?.occasion !== latest.commands.touch?.occasion)
    if (changed) reset()
    const chartChanged = latest && current.chart !== latest.chart
    latest = current
    available = ready && Boolean(current.commands.touch)
    host.hidden = !available
    if (chartChanged && host.open) {
      pending = null
      request(packet?.preview ? "preview" : "read")
    }
  }}
}
