// The prototype holds local contact intents only. It has no writer or motor.
const contacts = Object.freeze({
  "xt-in": ["xt", 1], "xt-out": ["xt", -1],
  "yt-in": ["yt", 1], "yt-out": ["yt", -1],
  "foot-1": ["foot-1", 1], "foot-2": ["foot-2", 1],
  "foot-3": ["foot-3", 1], "foot-4": ["foot-4", 1],
  "extend": ["pointer", 1], "retract": ["pointer", -1],
  "curve": ["curve", 1]
})

export const embodimentKeys = Object.freeze({
  KeyF: "xt-in", KeyV: "xt-out", KeyJ: "yt-in", KeyN: "yt-out",
  KeyR: "foot-1", KeyT: "foot-2", KeyU: "foot-3", KeyI: "foot-4",
  KeyG: "extend", KeyH: "retract", KeyB: "curve"
})

export class EmbodyingPreview {
  constructor() {
    this.active = new Map()
    this.scope = null
    this.tracking = new Map()
    this.plane = 1
    this.anchor = null
  }

  occupy(scope) {
    if (!scope || this.scope === scope) return false
    this.clear()
    this.scope = scope
    return true
  }

  begin(id, intent, scope) {
    if (this.scope === null || scope !== this.scope || this.active.has(id) ||
        !Object.hasOwn(contacts, intent)) return false
    const [channel] = contacts[intent]
    for (const active of this.active.values())
      if (contacts[active][0] === channel) return false
    this.active.set(id, intent)
    return true
  }

  track(id, displacement, scope) {
    if (this.scope === null || this.scope !== scope || !Number.isFinite(displacement)) return false
    const channel = contacts[this.active.get(id)]?.[0]
    if (channel !== "xt" && channel !== "yt") return false
    this.tracking.set(id,Math.max(-1,Math.min(1,displacement)))
    return true
  }

  release(id) {
    this.tracking.delete(id)
    return this.active.delete(id)
  }

  clear() {
    this.active.clear()
    this.tracking.clear()
    this.scope = null
  }

  point(u, v) {
    if (![u,v].every(n=>Number.isFinite(n) && n>=0 && n<=1)) return false
    this.anchor = [u,v]
    return true
  }

  select(index, count) {
    if (!Number.isInteger(index) || index < 0 || index >= count) return false
    this.active.clear()
    this.tracking.clear()
    this.plane = index
    this.anchor = null
    return true
  }

  read() {
    const motion = new Map([...this.active].map(([id,intent]) => {
      const [channel, initial] = contacts[intent]
      return [channel,this.tracking.get(id) ?? initial]
    }))
    const left = motion.get("xt") ?? 0
    const right = motion.get("yt") ?? 0
    const feet = [1, 2, 3, 4].filter(index => motion.has("foot-" + index))
    return {left, right, common:(left+right)/2, differential:(right-left)/2,
      feet, pointer:motion.get("pointer") ?? 0, curve:motion.has("curve"),
      active:[...this.active.values()], plane:this.plane, anchor:this.anchor}
  }
}

export function previewLine(plane, read) {
  if (!plane) return null
  const [a,b,,d] = plane.corners
  const end = .65 + .15 * read.pointer
  const center = .5 + .15 * read.common
  const rise = .15 * read.differential
  const control = center + (read.curve ? .18 : 0)
  const start = read.anchor ?? [.2,center-rise]
  const uv = [start,[(start[0]+end)/2,control],[end,center+rise]]
  const toPoint = ([u,v]) => a.map((value,i) => value+u*(b[i]-value)+v*(d[i]-value))
  const points = Array.from({length:9}, (_,i) => {
    const t = i/8
    const s = 1-t
    const local = read.curve ? uv[0].map((value,k) => s*s*value+2*s*t*uv[1][k]+t*t*uv[2][k]) :
      uv[0].map((value,k) => s*value+t*uv[2][k])
    return toPoint(local)
  })
  return {uv,points,return:[...points].reverse()}
}
