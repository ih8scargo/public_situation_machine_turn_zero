import {acquireFooting, createInnerPocket, stageFooting} from "./restep.mjs"
import {currentTerm} from "./model.mjs"
import {advanceEncounter, appointAbout, appointBell, appointOutward, appointReference, beginEncounter,
  castCondition, executiveStep, harborReadback, qualifyHarborCeiling, qualifyHarborEntry} from "./harbor.mjs"

const $ = id => document.getElementById(id)
const value = id => $(id).value
const write = (id, content) => { $(id).textContent = content }

export function connectHarbor({geometry, read, apply, inspect}) {
  let timer = null
  let historyKey = ""
  let referenceKey = ""
  let conditionKey = ""
  let selectedTerm = null
  let selectedReference = null
  let selectedCondition = null
  let view = "A"
  let purpose = "harbor"
  const run = (fn, ...args) => apply(fn(read(), ...args))
  const show = () => inspect(purpose)
  const showMain = name => { purpose = name; show() }

  $("harbor-open").onclick = () => {
    $("harbor-controls").open = true
    $("harbor-controls").scrollIntoView({block: "nearest"})
    showMain("harbor")
  }
  $("harbor-view-a").onclick = () => { view = "A"; showMain("harbor") }
  $("harbor-view-b").onclick = () => { view = "B"; showMain("harbor") }
  $("harbor-purchase").onclick = () => showMain("purchase")
  $("harbor-reference-history").onchange = event => { selectedReference = event.target.value || null; showMain("harbor") }
  $("harbor-history").onchange = event => {
    selectedTerm = event.target.value || null
    selectedCondition = null
    showMain("harbor")
  }
  $("harbor-condition-history").onchange = event => {
    selectedCondition = event.target.value || null
    selectedTerm = null
    showMain("harbor")
  }
  $("harbor-reference").onclick = () => {
    selectedReference = null
    run(appointReference, geometry, value("harbor-plane"), Number(value("harbor-corner")))
    showMain("harbor")
  }
  $("harbor-about").onclick = () => { run(appointAbout, geometry, Number(value("harbor-bearing"))); showMain("harbor") }
  $("harbor-bug-count").onchange = () => {
    for (const index of [2, 3]) $("harbor-bug-" + index + "-label").hidden = index > Number(value("harbor-bug-count"))
  }
  $("harbor-cast").onclick = () => {
    selectedTerm = selectedCondition = null
    const count = Number(value("harbor-bug-count"))
    const bugs = [1, 2, 3].slice(0, count).map(i => value("harbor-bug-" + i))
    run(castCondition, geometry, {orientation: value("harbor-bow"), branch: value("harbor-branch"), purpose: value("harbor-purpose"), bugs})
    showMain("harbor")
  }
  $("harbor-run").onclick = () => {
    selectedTerm = selectedCondition = null
    run(beginEncounter, geometry, value("harbor-route"), value("harbor-revision"))
    showMain("harbor")
  }
  $("harbor-bell").onclick = () => run(appointBell, geometry)
  $("harbor-outward").onclick = () => run(appointOutward, geometry, Number(value("harbor-outward-bearing")))

  $("harbor-stage-foot").onclick = () => run(stageFooting, geometry)
  $("harbor-confirm-foot").onclick = () => run(acquireFooting)
  $("harbor-adjacent").onclick = () => {
    selectedTerm = selectedReference = selectedCondition = null
    run(createInnerPocket, geometry, "adjacent")
    inspect("regard")
  }
  $("harbor-ceiling").onclick = () => run(qualifyHarborCeiling)
  $("harbor-entry").onclick = () => run(qualifyHarborEntry)
  $("harbor-step").onclick = () => {
    const from = read().framework.frameIndex
    run(executiveStep, geometry)
    if (read().framework.frameIndex !== from) inspect("frames")
  }

  function presentation(state) {
    const data = harborReadback(state, geometry)
    const condition = data.conditions.find(item => item.id === selectedCondition) ?? data.condition
    return {data, view, condition, record: data.terms.find(item => item.id === selectedTerm) ??
      data.terms.findLast(item => item.condition.id === condition?.id) ?? null,
    reference: data.references.find(item => item.id === selectedReference) ?? data.reference}
  }

  function paint(state) {
    const {data, record, reference, condition} = presentation(state)
    const {readiness} = data
    const operation = state.computing.operation
    const frame = state.framework
    const {cob, standingGround, frame: framingZero} = data.architecture.zero
    $("harbor-view-a").setAttribute("aria-pressed", String(view === "A"))
    $("harbor-view-b").setAttribute("aria-pressed", String(view === "B"))
    write("harbor-office", view === "A" ? "FURNISHING TRAVERSALING · offer" : "TRAVERSALING FURNISHING · return")
    write("harbor-zero", "Frame ZERO " + framingZero.join(", ") + " · Groundward " + standingGround.join(", ") + " · COB FROM ZERO " + cob.join(", "))
    write("harbor-ref-status", reference ? reference.planeName + " · corner " + (reference.corner + 1) +
      " · " + reference.point.map(x => x.toFixed(3)).join(", ") : "Appoint the selected Pocketing’s corner.")
    write("harbor-about-status", data.about ? data.about.degrees + "° · signed ABOUT" : "ABOUT awaiting appointment.")
    write("harbor-status", state.harbor.notice || "Appoint a condition through an existing particular Pocketing.")
    write("harbor-terms-status", record ? record.measure.status + " · " + record.consequence +
      (record.result?.subsequent ? " · " + record.result.subsequent : "") +
      (record.ground ? " · Groundward revision " + record.ground.evaluated + " / " + record.ground.baseline : "") :
      condition ? "Prospective · unevaluated" : "")
    write("harbor-bugs-status", record ? record.bugs.map((item, i) => (i + 1) + " " + item.rule + " " +
      (item.awake ? "awake" : "at rest")).join(" · ") : condition ? condition.bugs.length + " Bugs · prospective" : "")
    write("harbor-section-status", record ? "Comparative monitor / Table section · " +
      record.sectional.table.comparisonExtent.toFixed(4) + " chart units each · fitted depths YELLOW" : "")
    write("harbor-bell-status", record?.bell?.sounded ? "Sounding qualified" : data.bell ? "In Sessioning · waiting" : "")
    write("harbor-frame-status", frame.footings.length + " local Footings · " + frame.registers.current.id +
      (frame.result?.message ? " · " + frame.result.message : ""))
    $("harbor-green").dataset.ready = String(readiness.ready)
    write("harbor-green", readiness.ready ? "Green · executive RE-STEP available" : readiness.blocker)
    $("harbor-confirm-foot").disabled = !state.aboard || !currentTerm(state) || !frame.trial || Boolean(operation)
    $("harbor-stage-foot").disabled = !state.aboard || !currentTerm(state) || Boolean(operation)
    $("harbor-adjacent").disabled = !state.aboard || Boolean(currentTerm(state) || operation)

    const refs = JSON.stringify(data.references.map(item => item.id))
    if (refs !== referenceKey) {
      referenceKey = refs
      $("harbor-reference-history").replaceChildren(new Option("Current reference", ""),
        ...data.references.map((item, i) => new Option((i + 1) + " · " + item.planeName + " corner " + (item.corner + 1), item.id)))
    }
    $("harbor-reference-history").value = reference?.id === selectedReference ? selectedReference : ""
    const conditions = JSON.stringify(data.conditions.map(item => item.id))
    if (conditionKey !== conditions) {
      conditionKey = conditions
      $("harbor-condition-history").replaceChildren(new Option("Current Conditioning", ""),
        ...data.conditions.map((item, i) => new Option((i + 1) + " · " + item.branch + " · " + item.bugs.length + " Bugs", item.id)))
    }
    $("harbor-condition-history").value = condition?.id === selectedCondition ? selectedCondition : ""
    $("harbor-run").disabled = Boolean(operation) || condition !== data.condition
    const terms = JSON.stringify(data.terms.map(item => item.id))
    if (historyKey !== terms) {
      historyKey = terms
      $("harbor-history").replaceChildren(new Option("Current occasion", ""),
        ...data.terms.map((item, i) => new Option("TERM " + (i + 1) + " · " + item.measure.status, item.id)))
    }
    $("harbor-history").value = record?.id === selectedTerm ? selectedTerm : ""
    write("harbor-readback", JSON.stringify({...data, showing: {view, reference, condition: condition?.id ?? null, record: record?.id ?? null}}, null, 2))
    if (operation?.kind === "harbor" && timer === null) timer = setTimeout(() => {
      timer = null
      run(advanceEncounter, geometry)
    }, 105)
  }
  return {paint, presentation}
}
