import {addressAt, choosePocket, comeAboard, levelName, regard} from "./model.mjs"

const scope = {actualAcquired: false, actualAcquisitionDelta: 0, receipt: null, payout: null}
export function inhabit(state) {
  return {...state, inhabitation: {fashionLevel: 0, rooms: {}, receivers: {}, departed: false, notice: null}}
}
function update(state, values, message) {
  return {...state, inhabitation: {...state.inhabitation, ...values, notice: message}}
}
export function enter(state) {
  if (!state.inhabitation?.departed) return comeAboard(state)
  return update({...state, aboard: true}, {departed: false}, "The same held and secured Standing remains available.")
}
export function depart(state) {
  if (!state.aboard) return state
  return update({...state, aboard: false}, {departed: true}, "The Human has left the Machine. Held and secured material retain their Standing.")
}

export function appointLevel(state, geometry, level) {
  if (!state.aboard || !geometry.levels.includes(level)) return state
  return update(state, {fashionLevel: level}, "Fashioning FROM " + levelName(level))
}

export function opportunity(state, geometry) {
  const {fashionLevel, rooms} = state.inhabitation
  if (fashionLevel !== 0 && !Object.values(rooms).some(room => room.level === 0)) {
    return {reason: "Furnish one particular ROOMING on LEVEL ZERO first.", address: null}
  }
  const count = Object.values(rooms).filter(room => room.level === fashionLevel).length
  const address = count < 8 ? addressAt(geometry, fashionLevel * 8 + count) : null
  return {address, reason: address ? null : "All eight slices at this level stand. Appoint another level to continue."}
}

export function furnishRoom(state, geometry) {
  if (!state.aboard) return state
  const {address, reason} = opportunity(state, geometry)
  if (!address) return update(state, {}, reason)
  const {rooms, receivers} = state.inhabitation
  const tube = geometry.motor.composition.tube
  const exchange = geometry.joints.exchange
  const room = {id: address.key, level: address.turn, ordinal: address.ordinal + 1,
    opening: {id: address.source.id, edge: address.edge, ray: address.source.u,
      sourceSample: address.sourceSample, phaseIndex: address.phaseIndex, status: address.support},
    grounding: {worldZero: geometry.operating.datum.worldZero,
      inaugural: address.turn === 0 && address.ordinal === 0 ? address.key : "rooming:pretend/01"},
    pittoning: {degrees: -90, axis: [0, 0, 1], from: exchange.rim, toward: tube.receiver.origin,
      margin: exchange.gauge.centered_margin, offsetControl: exchange.gauge.offset_plus_width_025_margin,
      scope: "inherited /63 Floor–lower-Door comparison; ROOMING entrance fit pending"},
    table: geometry.composition.things.find(thing => thing.id === "table").anchor,
    standing: "ROOMING standing PRETEND", ...scope}
  const next = update(state, {rooms: {...rooms, [room.id]: room}, receivers: {...receivers, [room.level]: room.id}},
    room.id + " stands on " + levelName(room.level))
  return regard(next, geometry, address.index)
}
