// Qualification of the two historical PRETEND courses only. Leave the
// workshop, including its weaker entry test, at its registered bytes.
import * as m from "../../../architecture/inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/model.mjs"
import * as f from "../../../architecture/inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/restep.mjs"

export function fashionPair(g, mode, first, second) {
  const p = m.pocket(g, 0)
  const aboard = m.comeAboard(f.composedAtRest(m.start(), g))
  const start = m.appoint(m.choosePocket(aboard, p), p)
  const fashion = (state, target, text) => {
    const regarded = m.reregard(state, g, target.key)
    const authored = m.fashion(m.takeNeedle(regarded, target), text)
    return f.acquireFooting(f.stageFooting(authored, g))
  }
  const one = fashion(start, p, first)
  const x = f.createInnerPocket(one, g, mode)
  const two = fashion(x, x.grounding[x.view.pocket], second)
  const ready = f.qualifyEntry(f.witnessPassage(f.inspectCeiling(two)))
  return {one, two, ready}
}

// Replay from the actual ordered TERMs. Neither material equality nor an
// entry key proves parentage, Pointer extent, order or unchanged Tail.
export function qualifiedStep(state, g) {
  const feet = state.framework.footings
  if (feet.length !== 2 || !state.framework.entry || state.held) return state
  const terms = feet.map(foot => state.towardStanding[foot.pocket]?.terms.find(t => t.id === foot.term))
  if (!terms.every(term => typeof term?.text === "string" && term.text.length)) return state
  const mode = feet[1].parent ? "within" : "adjacent"
  const {ready} = fashionPair(g, mode, terms[0].text, terms[1].text)
  for (const key of ["cob", "grounding", "towardStanding", "framework"]) {
    if (JSON.stringify(ready[key]) !== JSON.stringify(state[key])) return state
  }
  return f.stepFrame(state, g)
}
