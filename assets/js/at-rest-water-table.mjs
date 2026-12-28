const rehearsals = new WeakMap()
const idle = () => ({held: false, course: null, paused: false, pin: null, partial: false})
const names = {here: "TOWARD HERE", across: "TOWARD OVER ACROSS"}

export function rehearse(state, action, heading = 0) {
  if (["back", "withhold"].includes(action)) return idle()
  if (action === "hold") return {...state, held: true}
  if (action === "release") return {...state, held: false, course: null}
  if (Object.hasOwn(names, action) && state.held) return {...state, course: action}
  if (action === "pause") return {...state, paused: !state.paused}
  if (action === "begin" && !state.paused && !state.pin && Number.isFinite(heading)) {
    const normalized = ((heading % 360) + 360) % 360
    const radians = normalized * Math.PI / 180
    return {...state, pin: {heading, normalized, direction: [Math.sin(radians), 0, Math.cos(radians)]}}
  }
  if (action === "partial" && state.pin) return {...state, partial: true}
  return state
}

const number = n => Number(n.toFixed(9))
const point = p => p?.map(number).join(", ") ?? "NIL"
function element(tag, copy) {
  const node = document.createElement(tag)
  node.textContent = copy
  return node
}
function button(copy, action, listener) {
  const control = element("button", copy)
  control.type = "button"
  control.dataset.waterAction = action
  control.addEventListener("click", listener)
  return control
}

export function showMounting(host, data) {
  const {mounting: mount, landing, courses, chart} = data
  const prepared = courses.prepared
  const first = prepared.first_glass_or_monitor
  host.replaceChildren(
    element("h4", `Water Table section · chart ${chart} · EX-TENT`),
    element("p", mount.source + ". The COB never touches the Ground."),
    element("p", `Structural Table (${point(mount.structural_table)}). Finished Table (${point(mount.finished_table)}). ${mount.table_source}.`),
    element("p", `Filed Table stock upper origin (${point(mount.filed_table.upper.plane)}) · ordered rim ${mount.filed_table.upper.rim.map(p => `(${point(p)})`).join(" → ")}. Lower origin (${point(mount.filed_table.lower.plane)}) · normal (${point(mount.filed_table.normal)}).`),
    element("p", `Filed bore control (${point(mount.bore_control.from)}) → (${point(mount.bore_control.toward)}), developed ${number(mount.bore_control.developed)}. Mounting transform to the Wall floor NIL.`),
    element("p", `World Groundward datum ordered points ${mount.ground.map(p => `(${point(p)})`).join(" → ")}. ${mount.ground_source}.`),
    element("p", `Mounting Line, finite corners and normal NIL. Nozzling base, penetration, fitted tip and Hand receiver NIL. First limit · ${data.first_limit}`),
    element("p", `HERE (${point(landing.here)}) · modeled COB base (${point(landing.cob_base)}) · static filed-strand clearance ${number(landing.modeled_here_clearance)}. Whole finite COB sweep clearance NIL.`),
    element("p", `PRETEND 45° · origin (${point(prepared.origin)}) · azimuth ${number(prepared.azimuth)}° from +Z toward +X in A · vector (${point(prepared.direction)}). ${prepared.source}. FIVE midpoint miss ${number(prepared.five_forward_miss)}.`),
    element("p", `Glass plane reads ${prepared.glass.map(row => `${row.face} t=${row.parameter === null ? "NIL" : number(row.parameter)} (${row.forwardInsideSection ? "finite forward hit" : "finite miss"})`).join(" · ")}. First finite Glass/Monitor incidence ${first ? `${first.face} at ${number(first.depth)}` : "NIL"}.`),
    element("p", `${courses.proposed_common_point} · separation NIL. Physical gaze, differentiated Rod and issuing Wheel NIL. Filed scene Camera origin (${point(courses.scene_camera)}).`)
  )
}

export function showWaterAgar(host, data, trace = null) {
  if (!host || !data) return
  const {landing, original} = data
  const occurrence = JSON.stringify([landing.native_locality, landing.gallery_door, original.occasion,
    trace?.file.id, trace?.file.revision, trace?.holding_revision])
  let trial = rehearsals.get(host)
  if (trial?.occurrence !== occurrence) {
    trial = {occurrence, state: idle(), heading: "-5.710593137499642", message: "Idle HERE · no Issuing."}
    rehearsals.set(host, trial)
  }
  let state = trial.state
  const next = landing.next
  const nextLine = next
    ? `${next.id} surveyed threshold (${point(next.threshold)}) · translation (${point(landing.offset)}) · inverse (${point(landing.inverse)}) returns (${point(landing.inverse_origin)}).`
    : "Next Landinging NIL."
  const read = element("details", "")
  read.append(element("summary", "ROUNDABOUT · Water Table mounting section"))
  const section = element("div", "")
  showMounting(section, data)
  read.append(section)
  const status = element("p", "")
  status.setAttribute("role", "status")
  const head = element("output", "")
  head.dataset.waterHead = ""
  const heading = element("input", "")
  heading.type = "number"
  heading.step = "any"
  heading.value = trial.heading
  heading.addEventListener("input", () => { trial.heading = heading.value })
  const label = element("label", "Detached heading (degrees) ")
  label.append(heading)
  const controls = [
    ["Take hold", "hold"], ["Release", "release"],
    ["SQUEEZE TOWARD HERE", "here"], ["SQUEEZE TOWARD OVER ACROSS", "across"],
    ["Pause / resume", "pause"], ["Begin Issuing rehearsal", "begin"],
    ["Preview partial I", "partial"], ["Check complete I", "complete"],
    ["Withhold", "withhold"], ["BACK to idle HERE", "back"]
  ].map(([copy, action]) => button(copy, action, () => {
    const old = state
    state = rehearse(state, action, heading.valueAsNumber)
    trial.state = state
    renderHead()
    if (action === "here" || action === "across") {
      status.textContent = old.held
        ? `Selected ${names[action]}. ${action === "here" ? "Retained Knee–Hip Purchase" : "Upper EYE BAR sweep"} is a preview. Fitted receiver NIL. Release or BACK restores idle HERE.`
        : "SQUEEZE refused. Take hold before making a separate directed choice."
    } else if (action === "complete") {
      status.textContent = "Completion held. Authored Leading Toe, Trailing Toe and directed U13 transport are NIL."
    } else if (action === "begin") {
      status.textContent = state.pin ? "Detached onset only. Actual owner-local Wheel and File-to-angle registration NIL." :
        "Resume and supply a finite detached heading before rehearsing onset."
    } else if (action === "partial") {
      status.textContent = state.partial ? "Partial I preview. Detached HEAD retained. Supported stitch NIL." : "Begin the detached Issuing rehearsal first."
    } else if (action === "hold") {
      status.textContent = "Conjoint Handle held in preview. No operation issued."
    } else if (action === "pause") {
      status.textContent = state.paused ? "Detached Regarding paused." : "Detached Regarding resumed."
    } else {
      status.textContent = action === "withhold" ? "Withheld at the same HERE Landinging." : "Idle HERE · no Issuing."
      if (action === "back" || action === "withhold") {
        read.open = false
        read.querySelector("summary").focus({preventScroll: true})
      }
    }
    trial.message = status.textContent
  }))
  function renderHead() {
    head.textContent = state.pin
      ? `Detached I HEAD · raw ${state.pin.heading}° · wrapped ${number(state.pin.normalized)}° · +Z toward +X in A · direction (${point(state.pin.direction)}).`
      : "Detached I HEAD NIL."
  }
  status.textContent = trial.message
  renderHead()
  const retainedHead = original.head ? `${JSON.stringify(original.head.character)} · revision ${original.head.revision}` : "NIL"
  host.replaceChildren(
    element("p", `HERE Landinging ${landing.native_locality ?? "Gallery"} (${point(landing.here)}). ${nextLine}`),
    element("p", "Cartridge transport and mounted receiving address NIL. NEXT stops at HERE pending finite support and clearance."),
    element("p", `FIRST ${original.first?.join(", ") ?? "NIL in this locality"} · original HEAD ${retainedHead} · occasion ${original.occasion ?? "NIL"} · FIRST TOUCH offset ${point(original.touch_offset)} · signed screen presentation (${point(original.touch_presentation)}) · U13 ${original.u13.map(p => `(${point(p)})`).join(" → ")}.`),
    element("p", trace ? `Available FOR Regarding · File ${trace.file.id} · signed revision ${trace.file.revision} · Holding ${trace.holding_revision} · TURN ${trace.turn}.`
      : "Available FOR Regarding · elect the authorized Groundward File."),
    read, label, ...controls, head, status
  )
}

export function clearWaterAgar(host) {
  if (host) rehearsals.delete(host)
}
