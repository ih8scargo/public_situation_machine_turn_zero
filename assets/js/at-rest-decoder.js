// Local view memory only. A new signed occasion invalidates the parked bearing.
export function parkedBearing(context, arch) {
  if (!context?.scope || !context.standing?.holding || !context.receiver_revision ||
      context.standing.identity === "return_required" || arch.focus !== "gallery") return null
  return {context, source: arch.source, stage: arch.stage, receiverIndex: arch.receiverIndex, aspect: arch.aspect, side: arch.side}
}

export function recoverBearing(park, context, arch) {
  if (!park || park.context !== context || park.source !== arch.source || arch.focus !== "gallery") return false
  const {stage,aspect,side,receiverIndex} = park
  Object.assign(arch,{stage,aspect,side,receiverIndex})
  return true
}

// Only the reply to the elected sweep can emit a detent. Never replay on render.
export function claspReceipt(before, params, reply, accepted) {
  const next = reply?.context
  const offer = before?.restep?.prepared
  const receipt = next?.restep?.acquired
  if (!Array.isArray(before?.receiver_revision) || !Array.isArray(next?.receiver_revision) ||
      !next?.standing || !before.standing || !accepted?.standing ||
      !Number.isSafeInteger(before.standing.turn) || !Number.isSafeInteger(before.generation) ||
      before.restep?.isolated !== next.restep?.isolated ||
      reply?.refusal || !next || !offer || !receipt || !before.restep.token ||
      params.action !== "restep-sweep" || params.token !== before.restep.token || params.face !== "A" ||
      !before.scope || before.scope !== next.scope || next.geometry_revision !== before.geometry_revision ||
      next.generation !== before.generation + 1 || next.restep.token ||
      next.standing.identity === "return_required" || !next.standing.holding ||
      !before.standing.holding || next.receiver_revision[0] !== before.receiver_revision[0] ||
      next.standing.turn !== before.standing.turn + 1 || next.standing.turn !== receipt.turn ||
      !offer.draft_revision || receipt.draft_revision !== offer.draft_revision ||
      receipt.pocket !== offer.pocket || JSON.stringify(receipt.address) !== JSON.stringify(offer.address) ||
      JSON.stringify(receipt.plane) !== JSON.stringify(offer.plane) ||
      JSON.stringify(receipt.reservation) !== JSON.stringify(offer.reservation) ||
      accepted?.scope !== next.scope || accepted.generation !== next.generation ||
      JSON.stringify(accepted.receiver_revision) !== JSON.stringify(next.receiver_revision) ||
      accepted.restep?.isolated !== next.restep.isolated || accepted.restep?.token ||
      JSON.stringify(accepted.restep?.acquired) !== JSON.stringify(receipt) ||
      accepted.standing.turn !== receipt.turn) return null
  return {scope: next.scope, turn: receipt.turn,
    text: (next.restep.isolated ? "PRETEND · synthetic receipt" : "Recorded receipt") +
      " · CLICK · RE-STANDING COB · TURN " + before.standing.turn + " → " + receipt.turn + " · " + receipt.pocket}
}

export function showDetent(output, event) {
  if (!event || (output.dataset.scope === event.scope && Number(output.dataset.turn) >= event.turn)) return
  output.dataset.scope = event.scope
  output.dataset.turn = String(event.turn)
  output.textContent = event.text
}
