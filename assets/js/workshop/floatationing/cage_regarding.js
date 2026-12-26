import {subtract} from "./renderer.js"

const point = values => "(" + values.join(", ") + ")"
const points = values => values.map(point).join(" → ")
const matrix = values => values ? values.map(point).join(" ") : "boundary"

const statuses = {
  ok: "Native face read.",
  boundary: "Boundary · this face has no neighboring cage. The selected face is retained.",
  stale: "Stale census revision. Reopen the Diorama to recover the current source.",
  invalid: "Invalid cage, directed face, or signed chart.",
  unavailable: "This Regard is unavailable. Recover the current authorized Diorama."
}

export function mountCageRegarding(data, get, on, request, camera) {
  const {summary, addresses, post} = data.caging
  const seat = data.datums.find(datum => datum.id === "seat").point
  const address = get("cage-address"), face = get("cage-face"), chart = get("cage-chart")
  const detail = get("cage-detail"), status = get("cage-status")
  const groundward = get("cage-groundward"), reciprocal = get("cage-reciprocal")
  for (const id of addresses) address.add(new Option(id, id))
  address.value = "EIGHT/3/3/3"
  get("cage-census").textContent =
    `${summary.addresses} cages · ${summary.localFaces} directed faces · ${summary.interiorInterfaces} paired interfaces · ${summary.boundaryFaces} boundaries`
  get("cage-post").textContent = "Fixed offset Post · " + points(post) + " · source-world.json#/fixed/post"
  get("cage-held").textContent =
    "Held · signed face-to-office assignment, seam and Stitching, physical support and cage-to-Folder File registration. Native geometry carries zero acquired TURN."

  let reading = null
  let ground = null
  let pending = false
  let sequence = 0
  let outcome = ""
  const selectable = result => result?.status === "ok" || result?.status === "boundary"

  function select(direction) {
    const id = ++sequence
    pending = true
    outcome = "Reading native cage…"
    camera.paint()
    request({...data.access, action: "cage-regard", census: summary.sourceDigest, revision: data.digest,
      address: address.value, face: address.value + "/face/" + face.value, chart: chart.value, direction},
    ({cage: result} = {}) => {
      if (id !== sequence) return
      pending = false
      outcome = statuses[result?.status] ?? statuses.unavailable
      reading = selectable(result) ? result : null
      if (reading) {
        address.value = reading.address
        face.value = reading.face.id.slice(reading.address.length + "/face/".length)
        chart.value = reading.chart
      }
      camera.paint()
    })
  }

  const appointment = get("cage-appointment")
  let appointmentSequence = 0
  function closeAppointment() {
    appointmentSequence++
    if (!appointment) return
    get("cage-appointment-panel").hidden = true
    get("cage-appointment-file").hidden = true
    get("cage-appointment-file-read").textContent = ""
  }

  function readAppointment(election) {
    if (ground === null || !reading) return
    const id = ++appointmentSequence
    const panel = get("cage-appointment-panel")
    const file = get("cage-appointment-file")
    const fileRead = get("cage-appointment-file-read")
    const open = get("cage-appointment-open")
    const result = get("cage-appointment-status")
    panel.hidden = false
    file.hidden = true
    fileRead.textContent = ""
    open.disabled = true
    result.textContent = "Reading current signed appointment…"
    request({...data.access, action: "cage-appointment", election, revision: data.digest,
      census: summary.sourceDigest, address: reading.address, face: reading.face.id, chart: reading.chart,
      direction: "selected"}, ({cage: reply} = {}) => {
      if (id !== appointmentSequence || ground === null) return
      const current = reply?.status
      result.dataset.result = current ?? "unavailable"
      result.textContent = {
        available: "Explicit isolated appointment available. Your election opens the issued File read.",
        open: "Appointed issued File · read-only · TURN ZERO.",
        different_face: "This directed face is outside the particular Stitching candidate.",
        unappointed: "Held · exact authorized office, seam or Stitching, and owner-local issued File appointment required.",
        source_refused: "Held · current File, frame, locative ancestry or issued receipt no longer matches.",
        unavailable: "The current authorized NINTH has changed."
      }[current] ?? "The current authorized NINTH has changed."
      get("cage-appointment-source").textContent = reply?.face
        ? reply.face + " · " + reply.interface + " · chart " + reply.chart +
          " · origin " + point(reply.origin) + " · ordered corners " + points(reply.corners) +
          " · " + (reply.office ? reply.office.office + " · " + reply.office.source + " · " +
            reply.stitch + " · " + reply.extent + " EX-TENT · " + reply.relation : reply.purpose)
        : ""
      open.disabled = current !== "available"
      if (current === "open") {
        fileRead.textContent = reply.rooming + " · issued lineage depth " + reply.issued_depth +
          " · File " + reply.file.reference + " · revision " + reply.file.revision +
          " · receipt " + reply.file.receipt + " · TURN " + reply.turn + " · acquired TERM held"
        file.hidden = false
        get("cage-appointment-return").focus()
      } else if (election === "return") {
        get("cage-appointment-decline").focus()
      }
    })
  }

  if (appointment) {
    on(get("cage-appointment-preview"), "click", () => readAppointment("preview"))
    on(get("cage-appointment-open"), "click", () => readAppointment("open"))
    on(get("cage-appointment-return"), "click", () => readAppointment("return"))
    on(get("cage-appointment-decline"), "click", () => {
      closeAppointment()
      get("cage-appointment-preview").focus()
    })
  }

  for (const control of [address, face, chart]) on(control, "change", () => select("selected"))
  on(reciprocal, "click", () => select("reciprocal"))
  on(groundward, "click", () => {
    ground = camera.view()
    detail.open = true
    camera.change("under")
    detail.querySelector("summary").focus()
  })
  on(get("cage-return"), "click", () => {
    const priorView = ground
    closeAppointment()
    ground = null
    camera.change(priorView)
    groundward.focus()
  })
  on(get("cage-leave"), "click", camera.leave)

  return {
    get reading() { return pending ? null : reading },
    get ground() { return ground !== null },
    enter() {
      if (!reading && !pending) select("selected")
    },
    render(active, visibility) {
      get("cage-panel").hidden = !active
      if (!active) {
        if (ground !== null) closeAppointment()
        ground = null
        return
      }
      detail.hidden = ground === null
      for (const control of [address, face, chart]) control.disabled = pending || ground !== null
      groundward.disabled = reciprocal.disabled = pending || !reading || ground !== null
      status.textContent = outcome + (visibility ? " " + visibility : "")
      status.dataset.result = pending ? "pending" : reading?.status ?? (outcome && "refused")
      get("cage-seat").textContent = reading
        ? reading.face.id + " · chart " + reading.chart + " · " + reading.face.interface +
          " · signed normal " + point(reading.signed.basis[2]) +
          " · from fixed Seat in native axes " + point(subtract(reading.face.origin, seat)) +
          (reading.face.opposite ? " · reciprocal " + reading.face.opposite : " · boundary")
        : ""
      if (!reading || ground === null) return
      const {face: directed, signed} = reading
      const out = reading.out_reading
      get("cage-source").textContent =
        directed.source + " · census " + summary.sourceDigest + " · " + directed.id +
        " · interface " + directed.interface + " · source indices " + point(reading.indices)
      get("cage-signed").textContent =
        "Chart " + reading.chart + " · center " + point(signed.center) + " · face origin " + point(signed.origin) +
        " · basis " + points(signed.basis) + " · ordered corners " + points(signed.corners) +
        " · inverse native origin " + point(signed.inverse_origin) +
        " · inverse native corners " + points(signed.inverse_corners) +
        " · interface forward " + matrix(directed.forward) + " · inverse " + matrix(directed.inverse)
      if (out) get("cage-signed").textContent += out.status === "refused"
        ? " · Known exterior face · " + out.reason + " · exact Return " + points(out.return)
        : " · Registered signed offset " + point(out.offsets[0].vector) +
          " EX-TENT · exact Return " + points(out.return)
    }
  }
}
