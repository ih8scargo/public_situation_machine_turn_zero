const number = value => Number(value.toFixed(6))
const point = values => "(" + values.map(number).join(", ") + ")"
const points = list => list.map(point).join(" → ")

const stages = ["Whole Gallery", "ROOMING", "Pocketing", "Line"]
const statuses = {
  source_held: "Recover your own current Flooring ZERO ROOMING and authorized source.",
  line_held: "Own acquired Road held · recover the exact current acquired Line.",
  placement_held: "Placementing held · recover the current Line and revision or supply bounded text."
}

export function mountGalleryFlooring(data, get, on, request, camera) {
  const gallery = data.gallery_flooring
  const field = name => get("gallery-" + name)
  const level = field("level"), room = field("room"), chart = field("chart")
  const text = field("text")
  let depth = 0, sequence = 0, authorized = null, answer = ""
  let grocery = null, groceryRequest = 0
  const durableField = name => field("durable-" + name)
  const durableText = durableField("text")
  const durableRefusal = {
    line_source_held: "Recover your signed first ROOMING and the exact authorized Groundward File for this surveyed jamb.",
    line_placement_held: "Recover the current placement and supply a nonempty bounded Noticingmenting.",
    line_revision_held: "Read the current revision before electing again.",
    line_condition_held: "Elect Inquire on request for this exact placement."
  }
  let retained = null, durableRequest = 0, durableStatus = ""

  function clearDurable() {
    durableRequest++
    retained = null
    durableStatus = ""
    if (durableText) durableText.value = ""
  }


  function clear() {
    sequence++
    authorized = null
    answer = ""
    groceryRequest++
    grocery = null
    if (text) text.value = ""
    clearDurable()
  }

  function revise() {
    clear()
    camera.paint()
  }

  for (const control of [level, room, chart]) on(control, "change", revise)
  on(field("up"), "click", () => {
    level.selectedIndex += 1
    revise()
  })
  on(field("down"), "click", () => {
    level.selectedIndex -= 1
    revise()
  })
  on(field("inward"), "click", () => {
    depth++
    revise()
  })
  on(field("outward"), "click", () => {
    depth--
    revise()
  })
  on(field("leave"), "click", () => {
    clear()
    camera.leave()
  })

  function own(election) {
    const id = ++sequence
    answer = "Reading your current authorized source…"
    camera.paint()
    request({...data.access, action: "gallery-flooring", revision: data.digest,
      level: Number(level.value), room: gallery.rooms[Number(room.value)].id, chart: chart.value,
      kind: field("kind").value, visibility: "own", election, binding: authorized?.binding,
      placement_revision: authorized?.placement_revision, text: text.value},
    ({gallery: response} = {}) => {
      if (id !== sequence) return
      if (response?.status === "ok") {
        authorized = response
        const term = response.term ? "elected TERM" : "TERM held"
        answer = response.door + " · own " + response.pocket + " · TURN " + response.turn +
          " · " + term + " · " + response.line.office + " · " + response.line.source +
          " · revision " + response.line.revision + " · chart " + chart.value +
          " · " + points(response.line.signed) + " · " + response.conditioning
        if (election === "place") text.value = ""
      } else {
        authorized = null
        groceryRequest++
        grocery = null
        answer = statuses[response?.status] ?? statuses.source_held
      }
      camera.paint()
    })
  }


  function readDurable(election) {
    const ticket = ++durableRequest
    const placement = retained?.placement?.id ?? null

    request({
      ...data.access, action: "gallery-flooring", revision: data.digest,
      level: Number(level.value), room: gallery.rooms[Number(room.value)].id,
      chart: chart.value, kind: field("kind").value, visibility: "own",
      election: "durable-" + election, binding: retained?.binding, expected: retained?.revision,
      text: election === "place" ? durableText.value : undefined, antecedent: placement, placement,
      setting: election === "condition" ? durableField("setting").value : undefined,
      condition_revision: retained?.condition?.revision ?? 0
    }, ({durable_line: reading} = {}) => {
      if (ticket !== durableRequest) return
      if (reading?.status === "ok") {
        retained = reading
        durableStatus = reading.visibility + " · " + reading.line.address + " · signed Line " + points(reading.signed) +
          " · placement ledger revision " + reading.revision + " · " + reading.audience
        if (election === "place") durableText.value = ""
      } else {
        retained = null
        durableStatus = durableRefusal[reading?.status] ?? durableRefusal.line_source_held
      }
      camera.paint()
    })
  }

  function renderDurable(available) {
    if (!durableText) return
    durableField("read").disabled = !available
    durableField("status").textContent = durableStatus
    durableField("controls").hidden = !retained
    if (!retained) {
      durableField("placement").textContent = ""
      durableField("history").replaceChildren()
      durableField("question").textContent = ""
      durableField("state").textContent = ""
      return
    }

    const {placement, condition, history, own_lanterning, proposal, can_inquire, question} = retained
    durableField("placement").textContent = placement ?
      "Own placement revision " + placement.placement_revision + " · " + placement.text : "Ready for your Quilling."
    durableField("state").textContent =
      (condition ? "Own Conditioning revision " + condition.revision + " · " +
        (condition.setting === "quiet" ? "Quiet waiting" : "Inquire on request") +
        (condition.placement === placement?.id ? "" : " · elected on your earlier placement") :
        "Own Conditioning awaiting election") +
      (own_lanterning ? " · Own Lanterning retained" : "") +
      (proposal ? " · Common Revisioning proposal pending" : "")
    durableField("condition").disabled = !placement
    durableField("lantern").disabled = !placement || own_lanterning
    durableField("propose").disabled = !placement || Boolean(proposal)
    durableField("inquire").disabled = !can_inquire
    durableField("question").textContent = question ?? ""
    durableField("history").replaceChildren(...history.slice(0, -1).map(item => {
      const row = document.createElement("li")
      row.textContent = "Revision " + item.placement_revision + " · " + item.text
      return row
    }))
  }

  if (durableText) {
    for (const action of ["read", "place", "condition", "lantern", "propose", "inquire"]) {
      on(durableField(action), "click", () => readDurable(action))
    }
    on(durableField("decline"), "click", () => {
      durableText.value = ""
      durableText.focus()
    })
  }

  function renderGrocery() {
    const panel = field("grocery")
    if (!panel) return
    panel.hidden = !authorized
    const ready = grocery?.status === "ok"
    field("grocery-status").textContent = ready ?
      `Own HERE · prepared PRETEND · revision ${grocery.view_revision} · ${grocery.first_missing}` :
      grocery ? "Current prepared inputs held." : ""
    const trace = input => `${input.amount ?? "unknown"} ${input.unit ?? ""} · ${input.source.id}/${input.source.line} @ ${input.source.revision}${input.observed_as_of ? " · as of " + input.observed_as_of : ""}`
    field("grocery-rows").replaceChildren(...(ready ? grocery.rows : []).map(row => {
      const item = document.createElement("li")
      const amounts = row.status === "resolved" ?
        `need ${row.required / 1000} g · observed ${row.available / 1000} g · unmet ${row.unmet / 1000} g` :
        `unresolved · ${row.reason.replaceAll("_", " ")}`
      item.textContent = `${row.ingredient} · ${amounts} · Preparations: ${row.preparations.map(trace).join(" / ")} · Provisions: ${row.provisions.map(trace).join(" / ") || "held"}`
      return item
    }))
  }

  if (field("grocery")) {
    on(field("grocery-read"), "click", () => {
      if (!authorized) return
      const ticket = ++groceryRequest
      request({...data.access, action: "gallery-flooring", revision: data.digest,
        level: Number(level.value), room: gallery.rooms[Number(room.value)].id, chart: chart.value,
        kind: field("kind").value, visibility: "own", binding: authorized.binding,
        election: "grocery-regard", grocery_configuration: field("grocery-configuration").value},
      ({gallery: response} = {}) => {
        if (ticket !== groceryRequest) return
        grocery = response?.grocery ?? {status: "source_held"}
        camera.paint()
      })
    })
    on(field("grocery-configuration"), "change", () => {
      groceryRequest++
      grocery = null
      camera.paint()
    })
    on(field("grocery-return"), "click", () => {
      groceryRequest++
      grocery = null
      field("grocery").open = false
      field("grocery").querySelector("summary").focus()
      camera.paint()
    })
  }

  if (text) {
    on(field("kind"), "change", revise)
    on(field("authorize"), "click", () => own("read"))
    on(field("place"), "click", () => own("place"))
    on(field("inquire"), "click", () => own("inquire"))
    on(field("decline"), "click", () => { text.value = ""; text.focus() })
  }

  function selected() {
    const floor = gallery.levels[Number(level.value)]
    const ordinal = Number(room.value)
    return {floor, rooming: gallery.rooms[ordinal], address: floor.addresses[ordinal]}
  }

  return {
    enter() {
      level.value = "0"
      room.value = "0"
      chart.value = "A"
      depth = 0
      clear()
    },
    frame() {
      const current = selected()
      return {plan: gallery.floor, seat: gallery.seat, room: current.rooming,
        station: current.address.charts?.A, depth}
    },
    render(active) {
      field("panel").hidden = !active
      if (!active) return
      const {floor, rooming, address} = selected()
      const side = chart.value
      const frame = gallery.fixed[side]
      const station = address.charts?.[side]
      field("up").disabled = floor.level === gallery.levels.length - 1
      field("down").disabled = floor.level === 0
      field("inward").disabled = !station || depth === stages.length - 1
      field("outward").disabled = depth === 0
      field("reading").textContent = floor.id + " · " + floor.status + " · " + stages[depth] +
        " · " + rooming.id + " · chart " + side + (station ? " · helical station " + address.station
          : " · unopened · no filed station for this ordinal") +
        " · own HERE and TURN retained"
      field("source").textContent =
        gallery.flooring_source + " · world Flooring transform held · fixed Seat " + point(frame.seat) +
        " · survey origin " + point(frame.origin) + " · helical pitch " + point(gallery.pitch[side]) +
        (station ? " · separate helical point " + point(station) + " · inverse " + point(address.charts.A) : "") +
        (depth && station ? " · " + rooming.threshold_source + " · " + point(rooming.charts[side].threshold) +
          " · " + rooming.floor_source + " · " + points(rooming.charts[side].floor) : "") +
        (depth >= 2 ? " · Pocketing requires its own authorized occurrence." : "") +
        " · installed Framing→Flooring, Horse Stanchion correspondence and occupied passage held."
      if (text) {
        field("own").hidden = depth !== 3 || !station
        field("authorize").disabled = floor.level !== 0 || !station
        field("authority").textContent = answer || (floor.level === 0
          ? "Elect a current owner-local Line read." : "Own Line correspondence is held on this prepared Flooring.")
        field("quill").hidden = !authorized
        field("inquire").disabled = !authorized?.placement
        field("question").textContent = authorized?.question ?? ""
        renderDurable(floor.level === 0 && Boolean(station))
        renderGrocery()
        field("placement").textContent = authorized?.placement
          ? "Own HERE · PRETEND placement revision " + authorized.placement.revision + " · " + authorized.placement.text
          : ""
      }
    }
  }
}
