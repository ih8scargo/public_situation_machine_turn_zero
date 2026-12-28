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

  host.append(summary, station.label,
    node("p", "1.17 through 1.32 · SIXTH 1.23 · Collar midpoint 1.275 · SEVENTH 1.32."),
    row, table, position, direction.label, ...controls, status, marks,
    node("h4", "HALF and prepared ONE"), halves,
    node("h4", "Bellows Camera through finite Glass"), slice.label, filed, glass)

  let latest
  let savedView
  let packet
  let pending
  let available = false

  function request(operation, focus = false) {
    if (!available || pending || !host.open) return
    if (operation === "preview" && !Number.isFinite(elevation.valueAsNumber)) {
      status.textContent = "Choose a finite elevation before PRETEND."
      return
    }
    const signed = latest.commands.touch
    const active = pending = {}
    const choice = {station:Number(station.field.value), operation, chart:latest.chart,
      holding:signed?.holding, occasion:signed?.occasion,
      elevation:elevation.valueAsNumber || 0, direction:direction.field.value}
    latest.commands.drawbridge(choice, reply => {
      if (active !== pending) return
      pending = null
      if (reply.refusal) {
        status.textContent = reply.refusal
        if (focus) status.focus({preventScroll:true})
        return
      }
      packet = reply.drawbridge
      latest.commands.paintDrawbridge(packet.render)
      if (operation === "back") {
        if (savedView) latest.commands.restore(savedView)
        host.open = false
        summary.focus({preventScroll:true})
        return
      }
      render()
      const feedback = {
        preview: "PRETEND STEP · original COB mark retained.",
        withhold: "STEP withheld. Original comparison restored.",
        "re-clasp": "Re-clasped the original comparison."
      }
      status.textContent = feedback[operation] ?? "Current FIRST TOUCH · prepared Drawbridge."
      if (focus) status.focus({preventScroll:true})
    })
  }

  function render() {
    const {station: s, camera, halves: h, signed_delta: d} = packet
    row.textContent = `Station ${s.station} · FIRST TOUCH ${packet.occasion} · ${packet.session} · ${packet.chart} ${packet.door} Eye ${point(camera.eye)} → ${point(camera.toward)}. Seat ${point(packet.seat)} · Bar at I/TWO ${point(packet.bar)} · authored I ${packet.authored_i ?? "NIL"} · civic ${s.letter}, cage sample ${s.sample} · Detent NIL. Filed plan bearing ${s.plan_bearing}° · helical UP ${number(s.helical_up)} · PRETEND UP ${number(s.signed_up)}. Station ${point(s.reference)} → trial ${point(s.trial)}.`
    row.textContent += " Camera Glass comparison · " + camera.glass.map(cut => `${cut.face} ${point(cut.incidence?.point)} ${cut.incidence?.inside ? "inside" : "outside or no cut"}`).join(" · ") + "."
    table.textContent = `Filed Table diameter · ${packet.table.marks.map(mark => `${mark.label} ${point(mark.point)}`).join(" · ")}. Three extents ${packet.table.spans.map(number).join(" + ")}. Connection to the excursion remains open.`
    marks.dataset.elevation = packet.choice?.elevation ?? ""
    marks.textContent = `Original ${packet.actual ? "signed COB mark" : "prepared COB reference"} ${point(packet.reference)} · actual ${point(packet.actual)} · prospective ${point(packet.preview)}. ` +
      (d ? `Apparent miss comparison. Signed difference ${number(d.directed)} EX-TENT ${packet.choice.direction === "here" ? "TOWARD HERE" : "OVER ACROSS"} · UP displacement ${number(d.up)} · vector ${point(d.vector)}.` : "No prospective displacement.")
    halves.textContent = h.offices.map(half =>
      `${half.office} ${half.extent} · ${half.endpoints.map(point).join(" → ")} · actual ${point(half.actual)}`).join(". ") +
      `. Shared ${point(h.shared)} · prepared ONE ${number(h.prepared_one)} · chord ${number(h.chord)} · inverse ${h.inverse?.map(point).join(" → ") ?? "NIL"}. Separate curved comparison · developed ${number(h.curved_comparison.developed)} · chord ${number(h.curved_comparison.chord)}. Entering HALF and Road receipt NIL. ${h.first_missing}`
    renderSlice()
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
    pending = packet = savedView = null
    latest?.commands.paintDrawbridge(null)
    status.textContent = row.textContent = marks.textContent = ""
    table.textContent = halves.textContent = filed.textContent = glass.textContent = ""
    host.open = false
  }

  host.ontoggle = () => {
    if (host.open) {
      savedView = latest.commands.capture()
      request("read")
    } else reset()
  }

  return {host, reset, update(current, ready) {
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
