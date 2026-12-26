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
  let groceryDraft = null, groceryBusy = false, cartridges = []
  let geographical = null, geoRequest = 0, geoBusy = false, geoStatus = ""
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
    clearGrocery()
    clearGeography()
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
        clearGrocery()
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

  function clearGrocery() {
    groceryRequest++
    grocery = null
    groceryDraft = null
    groceryBusy = false
    cartridges = []
    if (field("grocery-cartridge")) field("grocery-cartridge").value = ""
    if (field("grocery-amount")) field("grocery-amount").value = ""
  }

  function groceryOptions(control, choices) {
    if (Array.from(control.options, option => option.value).join() === choices.join()) return
    const previous = control.value
    control.replaceChildren(...choices.map(choice => new Option(choice, choice)))
    if (choices.includes(previous)) control.value = previous
  }

  function renderGrocery() {
    const panel = field("grocery")
    if (!panel) return
    panel.hidden = !authorized
    const ready = grocery?.status === "ok"
    const authored = ready && grocery.scope === "own_authored"
    const controls = field("grocery-own-controls")
    controls.hidden = !authored
    const draft = field("grocery-draft")
    draft.hidden = !groceryDraft
    field("grocery-own-read").disabled = groceryBusy
    const choice = field("grocery-cartridge")
    if (choice) {
      const selected = choice.value
      field("grocery-cartridge-choice").hidden = cartridges.length === 0
      choice.disabled = groceryBusy
      const options = JSON.stringify(cartridges)
      if (choice.dataset.options !== options) {
        choice.dataset.options = options
        choice.replaceChildren(new Option("My authored Line", ""), ...cartridges.map(({id, recipes}) =>
          new Option(`Received Cartridge · ${recipes.join(", ")} · ${id.slice(0, 8)}`, id)))
        if (cartridges.some(({id}) => id === selected)) choice.value = selected
      }
    }

    if (authored) {
      groceryOptions(field("grocery-recipe"), grocery.recipes)
      groceryOptions(field("grocery-ingredient"), grocery.ingredients)
      for (const action of ["prepare", "preview", "elect", "decline"]) {
        field("grocery-" + action).disabled = groceryBusy
      }
    }

    if (groceryDraft) {
      const amount = item => item ? item.amount + " " + item.unit : "no prior observation"
      const row = groceryDraft.rows[0]
      const effect = row?.status === "resolved" ? " · proposed unmet " + row.unmet / 1000 + " g" : ""
      field("grocery-change").textContent =
        groceryDraft.proposed.ingredient + " · " + amount(groceryDraft.prior) + " → " +
        amount(groceryDraft.proposed) + effect
    }

    const dispositions = {
      authored_line_held: "Open an authorized authored recipe File with lines in the form: recipe-name ingredient 300 g.",
      grocery_preview_held: "Read the current Line and preview a changed amount in mg, g or kg.",
      grocery_preparation_held: "Recover the current authored recipe or the remaining preparation capacity.",
      line_revision_held: "Read the current revision before electing again.",
      line_source_held: "Recover your current authorized File and signed Gallery Line."
    }

    let status = ""
    if (authored) {
      const source = grocery.authored.mode === "received_cartridge" ?
        "received Cartridge · source revision " : "authored File revision "
      status = "Own HERE · " + source + grocery.authored.file_revision +
        " · source occurrence " + grocery.authored.selection_occurrence +
        " · local revision " + grocery.revision +
        (grocery.demand === "none" ? " · no appointed demand" : "") +
        (grocery.election_receipt ? " · own election retained" : "")
    } else if (ready) {
      status = `Own HERE · prepared PRETEND · revision ${grocery.view_revision} · ${grocery.first_missing}`
    } else if (grocery) {
      status = dispositions[grocery.status] ?? "Current grocery inputs held."
    }
    field("grocery-status").textContent = groceryBusy ? "Reading your current appointments…" : status

    const trace = input => {
      const extent = input.source.extent?.join("–")
      return `${input.amount ?? "unknown"} ${input.unit ?? ""} · ${input.source.id}/${input.source.line} @ ${input.source.revision}` +
        (extent ? " · text " + extent : "") +
        (input.intent ? " · preparation " + input.intent : "") +
        (input.observed_as_of ? " · as of " + input.observed_as_of : "") +
        (input.supersedes ? " · supersedes " + input.supersedes : "")
    }
    field("grocery-rows").replaceChildren(...(ready ? grocery.rows : []).map(row => {
      const item = document.createElement("li")
      const amounts = row.status === "resolved" ?
        `need ${row.required / 1000} g · observed ${row.available / 1000} g · unmet ${row.unmet / 1000} g` :
        `unresolved · ${row.reason.replaceAll("_", " ")}`
      item.textContent = `${row.ingredient} · ${amounts} · Preparations: ${row.preparations.map(trace).join(" / ")} · Provisions: ${row.provisions.map(trace).join(" / ") || "held"}`
      return item
    }))
  }

  function requestGrocery(election, fields = {}) {
    if (!authorized || groceryBusy) return
    const prepared = election === "grocery-regard"
    const ticket = ++groceryRequest
    groceryBusy = true
    camera.paint()
    request({...data.access, action: "gallery-flooring", revision: data.digest,
      level: Number(level.value), room: gallery.rooms[Number(room.value)].id, chart: chart.value,
      kind: field("kind").value, visibility: "own",
      binding: prepared ? authorized.binding : grocery?.binding, expected: grocery?.revision,
      cartridge: prepared ? undefined : field("grocery-cartridge")?.value || undefined,
      election, ...fields},
    response => {
      if (ticket !== groceryRequest) return
      groceryBusy = false
      grocery = (prepared ? response?.gallery?.grocery : response?.grocery_line) ?? {status: "source_held"}
      groceryDraft = grocery.preview ?? null
      if (Array.isArray(grocery.cartridges)) cartridges = grocery.cartridges
      camera.paint()
      if (groceryDraft) field("grocery-elect").focus()
    })
  }

  if (field("grocery")) {
    const draftInputs = () => ({
      ingredient: field("grocery-ingredient").value,
      amount: field("grocery-amount").valueAsNumber,
      unit: field("grocery-unit").value
    })
    const clearDraft = () => {
      groceryDraft = null
      camera.paint()
    }
    on(field("grocery-cartridge"), "change", () => {
      grocery = null
      clearDraft()
    })
    on(field("grocery-own-read"), "click", () => requestGrocery("grocery-own-read"))
    on(field("grocery-prepare"), "click", () =>
      requestGrocery("grocery-prepare", {recipe: field("grocery-recipe").value}))
    on(field("grocery-preview"), "click", () => requestGrocery("grocery-preview", draftInputs()))
    on(field("grocery-elect"), "click", () => {
      if (groceryDraft) requestGrocery("grocery-elect", {...groceryDraft.proposed, preview: groceryDraft.reference})
    })
    on(field("grocery-decline"), "click", () => {
      clearDraft()
      field("grocery-amount").focus()
    })
    for (const key of ["ingredient", "amount", "unit"]) {
      on(field("grocery-" + key), "input", clearDraft)
    }
    on(field("grocery-read"), "click", () =>
      requestGrocery("grocery-regard", {grocery_configuration: field("grocery-configuration").value}))
    on(field("grocery-configuration"), "change", () => {
      clearGrocery()
      camera.paint()
    })
    on(field("grocery-return"), "click", () => {
      clearGrocery()
      field("grocery").open = false
      field("grocery").querySelector("summary").focus()
      camera.paint()
    })
  }

  function clearGeography() {
    geoRequest++
    geographical = null
    geoBusy = false
    geoStatus = ""
    if (field("geo-region")) field("geo-region").value = ""
  }

  function renderGeography() {
    const panel = field("geo")
    if (!panel) return
    panel.hidden = !authorized
    field("geo-controls").hidden = !geographical
    field("geo-read").disabled = geoBusy
    field("geo-appoint-region").disabled = geoBusy || !field("geo-region").value
    field("geo-withdraw-region").disabled = geoBusy || !geographical?.permissions.own_material
    field("geo-regard").disabled = geoBusy || Boolean(geographical?.permissions.regard)
    field("geo-withdraw-regard").disabled = geoBusy || !geographical?.permissions.regard
    field("geo-status").textContent = geoBusy ? "Reading your current appointments…" : geoStatus
  }

  function requestGeography(action, fields = {}) {
    if (!authorized || geoBusy) return
    const ticket = ++geoRequest
    geoBusy = true
    camera.paint()
    request({...data.access, action: "gallery-flooring", revision: data.digest,
      level: Number(level.value), room: gallery.rooms[Number(room.value)].id,
      chart: chart.value, kind: field("kind").value, visibility: "own", election: "geo-" + action,
      ...(action === "read" ? {} : {binding: geographical?.binding, expected: geographical?.revision}),
      ...fields
    }, ({geographical_bearinging: reading} = {}) => {
      if (ticket !== geoRequest) return
      geoBusy = false
      if (reading?.status === "ok") {
        geographical = reading
        const {permissions, result} = reading
        field("geo-region").value = permissions.own_material ?? ""
        const relation = {same_region: "same demonstration region",
          different_region: "different demonstration region", unknown: "region relation unknown"}
        geoStatus = [
          "Own appointments · revision " + reading.revision,
          permissions.own_material ? "Own PRETEND region appointed" : "Own region unappointed",
          result ? result.destination.label + " · " + relation[result.relation] : "Garden Regard unelected",
          "Availability and recipient furnishing held"
        ].join(" · ")
      } else {
        geographical = null
        geoStatus = reading?.status === "geographical_revision_held" ?
          "Read your current revision before electing again." : "Geographical appointment held."
      }
      camera.paint()
    })
  }

  if (field("geo")) {
    on(field("geo-read"), "click", () => requestGeography("read"))
    on(field("geo-region"), "change", () => renderGeography())
    on(field("geo-appoint-region"), "click", () => requestGeography("region", {region: field("geo-region").value}))
    on(field("geo-withdraw-region"), "click", () => requestGeography("withdraw-region"))
    on(field("geo-regard"), "click", () => requestGeography("regard", {
      purpose: "visit-public-garden", destination: "synthetic-public-garden"
    }))
    on(field("geo-withdraw-regard"), "click", () => requestGeography("withdraw-regard"))
    on(field("geo-return"), "click", () => {
      clearGeography()
      field("geo").open = false
      field("geo").querySelector("summary").focus()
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
        renderGeography()
        field("placement").textContent = authorized?.placement
          ? "Own HERE · PRETEND placement revision " + authorized.placement.revision + " · " + authorized.placement.text
          : ""
      }
    }
  }
}
