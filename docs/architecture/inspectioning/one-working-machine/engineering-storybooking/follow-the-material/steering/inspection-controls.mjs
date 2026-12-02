import {currentTerm} from "./model.mjs"
import {exchangeSide, exchangeWitness, footingTable, pocketingTube} from "./registration.mjs"

import {registeredOffset} from "./theatre.mjs"

const $ = id => document.getElementById(id)

export function connectRegistered({register, geometry, read, redraw, redrawGeometry, bodily, theatre}) {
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
  let focusKey = ""
  let approach = 1
  let transition = 0
  let held = []
  const addCompared = $("register-add")
  addCompared.hidden = !bodily
  addCompared.onclick = () => compare(selected)
  $("register-compared").onclick = event => {
    const button = event.target.closest("[data-remove-comparison]")
    if (button) compare(button.dataset.removeComparison)
  }
  function compare(key) {
    if (!key) return
    held = held.includes(key) ? held.filter(item => item !== key) : [...held, key]
    if (held.length && selected) detail.open = true
    redraw()
  }

  function current() {
    const state = read()
    return {record: rows.get(selected) ?? null, focused, approach, focusAnchor: rows.get(focusKey), held, label: $("label-mode").value,
      target: state.grounding[state.view.pocket] ?? null}
  }

  choice.replaceChildren(new Option("Choose a constituted Thing", ""),
    ...register.toSorted((a, b) => a.name.localeCompare(b.name)).map(record => new Option(record.name, record.key)))
  function choose(key, keep = false) {
    if (key && !rows.has(key)) return
    if (keep && selected && !held.includes(selected)) held = [...held, selected]
    selected = key
    if (keep && key && !held.includes(key)) held = [...held, key]
    if (keep) detail.open = true
    if (!bodily) focused = false
    choice.value = selected
    if (!selected) detail.open = false
    redraw()
  }
  choice.onchange = () => choose(choice.value)
  $("register-approach").onclick = () => {
    if (!selected) return
    focused = !(focused && focusKey === selected)
    focusKey = focused ? selected : ""
    const active = ++transition
    approach = !bodily || !focused || matchMedia("(prefers-reduced-motion: reduce)").matches ? 1 : 0
    redraw()
    if (approach === 1) return
    const begun = performance.now()
    function advance(now) {
      if (active !== transition) return
      approach = Math.min(1, (now - begun) / 380)
      redrawGeometry()
      if (approach < 1) requestAnimationFrame(advance)
    }
    requestAnimationFrame(advance)
  }
  home.onclick = () => { transition++; focused = false; focusKey = ""; held = []; choose("") }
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
    addCompared.disabled = !record
    addCompared.textContent = held.includes(selected) ? "Release this comparison" : "Hold this Thing for comparison"
    const compareKeys = [...new Set([...held, ...(selected ? [selected] : [])])]
    const compared = $("register-compared")
    const offset = $("register-offset")
    compared.hidden = offset.hidden = !bodily || compareKeys.length < 2
    if (!offset.hidden) {
      const signed = bodily()
      const [reference, ...others] = compareKeys
      offset.textContent = JSON.stringify({FROM: rows.get(reference).name, TOWARD: others.map(key =>
        ({name: rows.get(key).name, ...registeredOffset(rows.get(reference), rows.get(key), signed)})),
        ears: signed.ears, bearing: signed.bearing, monitorIntersection: signed.intersection}, null, 2)
    }
    if (compared.dataset.keys !== held.join("|")) {
      compared.dataset.keys = held.join("|")
      compared.replaceChildren(...held.map(key => {
        const release = document.createElement("button")
        release.type = "button"
        release.dataset.removeComparison = key
        release.textContent = rows.get(key).name + " ×"
        return release
      }))
    }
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
      "HERE and the returning Fold": theatre && ["here-square", "fold", "landinging", "here-approaching", "next-approaching",
        "bridge", "bridge-gap", "tube", "cob-table-through"].includes(record.key) ? theatre.fit : undefined,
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
