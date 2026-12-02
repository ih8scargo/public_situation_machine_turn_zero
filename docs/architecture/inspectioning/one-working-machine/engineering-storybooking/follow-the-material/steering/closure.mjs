import {subtract, dot} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"

export const TABLE_DIVISION_DIAMETERS = Object.freeze([1, 2, 3])

export function revisionOf(state) {
  const {footings, registers} = state.framework
  return JSON.stringify([registers.current.id, footings.map(({id, term, material, revision}) => [id, term, material, revision]),
    state.deformation?.steps.map(({revision}) => revision) ?? [],
    Object.entries(state.towardStanding).map(([key, file]) =>
      [key, file.terms.map(term => [term.id, term.material, term.revision, term.impressions?.length ?? 0, term.status])])])
}

const allowed = slot => slot === "ceiling" || slot === "entry"
const requiredOffice = {
  ceiling: "PRETEND · arrive at the current ceiling reference after TWO local Footings",
  entry: "PRETEND · arrive at the signed prospective entry after the current ceiling occasion",
}

function change(state, slot, value, message) {
  return {...state, framework: {...state.framework, lanterns: {...state.framework.lanterns, [slot]: value}},
    lanternNotice: message}
}

export function appointLantern(state, slot) {
  if (!state.aboard || !allowed(slot)) return state
  const {registers, lanterns, material} = state.framework
  const endpoint = slot === "ceiling" ? registers.ceiling : registers.entry
  if (!endpoint) return {...state, lanternNotice: "This condition requires a furnished reference."}
  const revision = revisionOf(state)
  const previous = lanterns?.[slot] ?? []
  const record = {
    id: registers.current.id + "/lantern/" + slot + "/" + (previous.length + 1),
    appointment: {office: requiredOffice[slot], reference: endpoint.id, revision},
    table: {origin: material.tableCenter ?? [6, 3.02, -2], diameters: TABLE_DIVISION_DIAMETERS,
      scope: "concentric Table ancestry · NO operative threshold inferred"},
    traversal: null, awake: null, consequence: null,
  }
  return change(state, slot, [...previous, record], "Appointed " + slot + " Lanterning Bug. Awaiting COB Traversaling.")
}

export function awakeFor(state, slot) {
  const {registers,lanterns}=state.framework
  const latest=lanterns?.[slot]?.at(-1)
  const endpoint=registers[slot]?.id
  const revision=revisionOf(state)
  return Boolean(endpoint && latest?.awake?.through===endpoint && latest.appointment.reference===endpoint &&
    latest.traversal?.terminal===endpoint && latest.awake.revision===revision &&
    latest.appointment.revision===revision && latest.traversal.revision===revision)
}

export function traverseLantern(state, slot) {
  if (!state.aboard || !allowed(slot)) return state
  const {registers, footings, lanterns, ceiling} = state.framework
  const records = lanterns?.[slot] ?? []
  const record = records.at(-1)
  const revision = revisionOf(state)
  if (state.held || !record || record.appointment.revision !== revision || footings.length < registers.capacity ||
      (slot === "entry" && (!ceiling || !awakeFor(state, "ceiling")))) {
    return {...state, lanternNotice: "COB traversal withheld. Qualify the current material revision, minimum Footings and prior occasion."}
  }
  const target = slot === "ceiling" ? registers.ceiling.corners[0] : registers.entry.point
  const stations = [registers.current.frame.origin, ...registers.sourceSlots.map(slot => slot.contact), target]
  const traversal = {stations, terminal: record.appointment.reference, revision,
    scope: "executed ordered PRETEND reference traversal · occupied fit pending"}
  const latest = {...record, traversal,
    awake: {through: traversal.terminal, revision}, consequence: {available: true, office: slot}}
  return change(state, slot, [...records.slice(0, -1), latest], "COB has traversed the " + slot + " references. Its Lanterning Bug stands awake.")
}

export function closureWitness(registers) {
  const {vertices, closureRise} = registers.whole
  const from = vertices[0]
  const toward = vertices.find(point => point[0] === from[0] && point[2] === from[2] && point[1] > from[1])
  const measured = dot(subtract(toward, from), [0, 1, 0])
  return {
    office: "whole SIX computational closure", source: registers.whole.model, from, toward, measured,
    qualified: Math.abs(measured - closureRise) < 1e-9,
    localTransition: {offset: registers.next?.signedOffset, turn: registers.next?.signedTurn},
    scope: "canonical SIX source chart and separate native framed transition · physical closure datum pending",
  }
}
