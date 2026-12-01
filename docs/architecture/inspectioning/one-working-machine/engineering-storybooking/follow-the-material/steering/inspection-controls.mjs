import {currentTerm} from "./model.mjs"
import {exchangeSide, exchangeWitness, footingTable, pocketingTube} from "./registration.mjs"

const $ = id => document.getElementById(id)

export function connectRegistered({register, geometry, read, redraw}) {
  const choice = $("register-thing")
  const detail = $("register-details")
  const home = $("register-restore")
  const rows = new Map(register.map(record => [record.key, record]))
  const exchange = exchangeWitness(geometry)
  const supports = new Set([...exchange.support, "bridge", "ribbon", "seam", "pan-refusal"])
  const incoming = exchange.incoming.path.at(-1)
  const returning = exchange.returning.seamSample
  const optical = {
    incoming: {point: incoming, ...exchangeSide(incoming, geometry)},
    returning: {point: returning, ...exchangeSide(returning, geometry)},
    nativeDirectPortal: "refused at finite stock; monitor-mediated Regarding retained",
  }
  const table = footingTable(geometry)
  let selected = ""
  let focused = false

  function current() {
    const state = read()
    return {record: rows.get(selected) ?? null, focused, label: $("label-mode").value,
      target: state.grounding[state.view.pocket] ?? null}
  }

  choice.replaceChildren(new Option("Choose a constituted Thing", ""),
    ...register.toSorted((a, b) => a.name.localeCompare(b.name)).map(record => new Option(record.name, record.key)))
  function choose(key) {
    if (key && !rows.has(key)) return
    selected = key
    focused = false
    choice.value = selected
    if (!selected) detail.open = false
    redraw()
  }
  choice.onchange = () => choose(choice.value)
  $("register-approach").onclick = () => { if (selected) { focused = !focused; redraw() } }
  home.onclick = () => choose("")
  $("register-withdraw").onclick = () => {
    detail.open = false
    $("register-withdraw").hidden = true
    redraw()
  }
  detail.ontoggle = () => { $("register-withdraw").hidden = !detail.open }
  $("register-attachments").onclick = event => {
    const key = event.target.closest("button")?.dataset.related
    if (key) choose(key)
  }
  function paint() {
    const {record, target} = current()
    const state = read()
    $("register-approach").disabled = !record?.geometry.length
    $("register-approach").textContent = focused ? "Restore surrounding geometry" : "Approach this Thing"
    home.disabled = !record
    detail.hidden = !record
    $("register-identity").textContent = record?.name ?? "Registered Machine · choose a Thing or point through the Ball"
    $("register-disposition").textContent = record ? record.disposition + " · " + record.status.join(" · ") : ""
    $("register-origin").textContent = record?.origin?.join(", ") ?? "Signed coordinates await a source witness."
    $("register-chart").textContent = record?.chart ?? "Source chart · see provenance"
    const facts = record && {
      "THIS ONE THING": [record.id, record.form, record.dimensions],
      "FROM WHERE": [record.origin, record.chart, record.source],
      "TOWARD WHAT": record.toward,
      "THROUGHBY WHAT": record.through,
      "ACCORDING TO WHAT": record.according,
      "STANDING THROUGH WHAT": [record.inspection, record.office, record.predecessor, record.revision],
      "YELLOW": record.yellow,
      "registered paths": record.geometry,
      "recovered bodily form": record.recovery,
      "signed monitor-mediated regard": ["glass", "monitor", "cob", "seam", "bridge"].includes(record.key) ? {
        ...optical, current: state.appliance.exchange ? {
          office: state.appliance.exchange.office, locality: state.appliance.exchange.point,
          receiver: state.appliance.exchange.receiver, reference: state.appliance.exchange.side,
        } : null,
      } : undefined,
      "constituted exchange": supports.has(record.key) ? {
        station: exchange.refusal, attachment: exchange.attachment, sourceOrder: exchange.order,
        support: exchange.support, bridgeReceiverGap: exchange.returning.mountGap, scope: exchange.scope,
      } : undefined,
      "Table divisions": record.key === "table" ? {center: table.center, datum: table.datum, outerRadius: table.outerRadius,
        divisions: table.rings.map(({diameter, radius}) => ({diameter, radius})), authority: table.authority} : undefined,
      "particular Tube/Pocketing": record.key === "tube" ? pocketingTube(geometry, target, currentTerm(state)) : undefined,
    }
    $("register-readback").textContent = facts ? JSON.stringify(facts, null, 2) : ""
    const links = record ? [...new Set([...record.toward, ...record.through.flatMap(link =>
      [link.from, link.to])])].filter(key => key !== record.key && rows.has(key)) : []
    const attachments = $("register-attachments")
    if (attachments.dataset.key !== selected) {
      attachments.dataset.key = selected
      attachments.replaceChildren(...links.map(key => {
        const button = document.createElement("button")
        button.type = "button"
        button.dataset.related = key
        button.textContent = rows.get(key).name
        return button
      }))
    }
  }
  return {current, choose, paint}
}
