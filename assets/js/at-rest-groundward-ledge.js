const x = [1, 0, 0]
const up = [0, 1, 0]
const out = [0, 0, -1]
const accepted = [0, 0, 100]
const fixedRing = [0, 0, 0]
const [halfWidth, halfHeight] = [120, 120]
const ledgeHeight = -30
const ledgeBounds = {across: [-60, 60], depth: [10, 140]}
const square = [[-10,-10,0], [10,-10,0], [10,10,0], [-10,10,0]]
const grip = [1, -0.5, 2]
const epsilon = 1e-8
const movementKeys = ["across", "up", "out"]
const initial = {across:0, up:0, out:0, tip:0, turn:0, aimUp:0, aimAcross:0, slide:0}

const add = (a, b) => a.map((value,i) => value + b[i])
const sub = (a, b) => a.map((value,i) => value - b[i])
const scale = (a, s) => a.map(value => value * s)
const dot = (a, b) => a.reduce((sum, value,i) => sum + value * b[i], 0)
const cross = ([a,b,c], [d,e,f]) => [b*f-c*e, c*d-a*f, a*e-b*d]
const radians = degrees => degrees * Math.PI / 180
const resolve = (origin, axes, local) => axes.reduce((point, axis, i) => add(point, scale(axis, local[i])), origin)
const local = (origin, axes, point) => axes.map(axis => dot(sub(point, origin), axis))

function rotate(vector, axis, angle) {
  const s = Math.sin(angle)
  const c = Math.cos(angle)
  return add(add(scale(vector,c), scale(cross(axis,vector),s)), scale(axis,dot(axis,vector)*(1-c)))
}

const within = (value, limits) => value >= limits[0] && value <= limits[1]
const inSheet = point => within(point[0], ledgeBounds.across) && within(point[2], ledgeBounds.depth)

function receiving(origin, direction) {
  if (Math.abs(direction[2]) < epsilon) return {status:"parallel"}
  const distance = -origin[2] / direction[2]
  if (Math.abs(distance) < epsilon) return {status:"at-face"}
  if (distance < 0) return {status:"backward"}
  const [a, b] = add(origin, scale(direction, distance))
  const crossing = [a, b, 0]
  const inverse = sub(crossing, scale(direction, distance))
  const inside = Math.abs(a) < halfWidth && Math.abs(b) < halfHeight
  return {status:inside ? "hit" : "outside", point:inside ? crossing : null,
    extension:inside ? null : crossing, inverse, distance,
    edgeClearance:Math.min(halfWidth-Math.abs(a), halfHeight-Math.abs(b))}
}

function fromMotion(motion) {
  const origin = resolve(accepted, [x, up, out], [motion.across, motion.up, motion.out])
  const around = vector => rotate(rotate(vector, x, radians(motion.tip)), up, -radians(motion.turn))
  const axes = [x, out, up].map(around)
  const corners = square.map(point => resolve(origin, axes, point))
  const pitch = radians(motion.aimUp)
  const yaw = radians(motion.aimAcross)
  const ray = resolve([0,0,0], axes, [Math.sin(yaw)*Math.cos(pitch), Math.cos(yaw)*Math.cos(pitch), Math.sin(pitch)])
  return {origin, axes, corners, ray,
    grip:resolve(origin, axes, grip), inverse:corners.map(point => local(origin,axes,point))}
}

const hinge = [Math.SQRT1_2, -Math.SQRT1_2, 0]

/** A bounded local comparison. The appointed point and native material never enter this mm calculation. */
export function groundwardTrial(motion, {lock = "", reference = initial, trialPoint = fixedRing, fold = 0} = {}) {
  if (!Object.keys(initial).every(key => Number.isFinite(motion[key]))) return null

  const approach = fromMotion(motion)
  const ground = point => [point[0], ledgeHeight, point[2]]
  const footprint = approach.corners.map(ground)
  const height = point => point[1] - ledgeHeight
  const heights = approach.corners.map(height)
  const footprintArea = Math.abs(footprint.reduce((area, [a,,b], i) => {
    const [nextA,,nextB] = footprint[(i+1)%4]
    return area + a*nextB-nextA*b
  }, 0))/2

  const aim = receiving(approach.origin, approach.ray)
  const aimedCorners = approach.corners.map(point => receiving(point, approach.ray))
  const responseMotion = lock ? {...motion, [lock]:reference[lock]} : motion
  const response = fromMotion(responseMotion)
  const responseAim = receiving(response.origin, response.ray)
  const slide = lock === "out" ? 0 : motion.slide
  const movingLeaf = trialPoint[0] + trialPoint[1] > epsilon
  const angle = movingLeaf ? radians(fold) : 0
  const folded = rotate(trialPoint, hinge, angle)
  const drawn = [0, 0, slide]
  const trial = add(folded, drawn)
  return {
    approach, aim, aimedCorners, responseAim, movingLeaf,
    ground:{origin:ground(approach.origin), corners:footprint, height:height(approach.origin),
      heights, area:footprintArea, extension:![ground(approach.origin), ...footprint].every(inSheet),
      inverse:footprint.map((point,i) => add(point, scale(up, heights[i])))},
    trial:{start:trialPoint, folded, point:trial, slide, inverse:rotate(sub(trial, drawn), hinge, -angle)},
    gaps:{monitor:approach.origin[2], ring:approach.origin[2]-trial[2],
      monitorLateral:aim.point ? aim.point.slice(0,2) : null,
      trialLateral:aim.point ? sub(aim.point, trial).slice(0,2) : null},
    responseDelta:movementKeys.map(key => motion[key]-responseMotion[key]),
    referenceDelta:movementKeys.map(key => motion[key]-reference[key])
  }
}

const label = point => point ? `(${point.map(value => Number(value.toFixed(4))).join(", ")})` : "unavailable"
const mm = value => Number(value.toFixed(4))
const signed = value => `${value > 0 ? "+" : ""}${mm(value)}`
const reading = {
  hit:"Forward finite hit", parallel:"Ray parallel to the Monitor", backward:"Intersection behind the pointing ray",
  "at-face":"Pointing starts at the face. A forward approach is needed", outside:"Ray misses the finite Monitor"
}

function drawViews(panel, data) {
  const {approach, ground, aim, trial} = data
  const views = [
    ["approach", (p) => [p[2], p[1]], [-5, 145], [-38, 33],
      [[approach.corners, "#8ad6cf"], [[approach.origin, add(approach.origin, scale(approach.ray, 28))], "#e9b367"]],
      [[approach.origin, "#8ad6cf", false], [approach.grip, "#e9b367", true]]],
    ["ground", (p) => [p[0], p[2]], [-80, 80], [-12, 150],
      [[[[-60, -30, 10], [60, -30, 10], [60, -30, 140], [-60, -30, 140]], "#597579"],
        [ground.corners, "#8ad6cf"]],
      [[ground.origin, "#8ad6cf", false], [trial.point, "#e9b367", true]]],
    ["receiving", (p) => [p[0], p[1]], [-140, 140], [-140, 140],
      [[[[-120, -120, 0], [120, -120, 0], [120, 120, 0], [-120, 120, 0]], "#597579"]],
      [[fixedRing, "#e9b367", true], [aim.point, "#8ad6cf", false], [trial.point, "#ffedb5", true]]]
  ]
  for (const [name, planar, horizontal, vertical, paths, dots] of views) {
    const canvas = panel.querySelector(`[data-ledge-view="${name}"]`)
    const ctx = canvas.getContext("2d")
    if (!ctx) continue
    const [xmin,xmax] = horizontal
    const [ymin,ymax] = vertical
    const map = point => {
      const [a,b] = planar(point)
      return [12 + (a-xmin)/(xmax-xmin)*(canvas.width-24), canvas.height-12-(b-ymin)/(ymax-ymin)*(canvas.height-24)]
    }
    ctx.fillStyle = "#142327"
    ctx.fillRect(0, 0, canvas.width, canvas.height)
    for (const [vertices, color] of paths) {
      ctx.beginPath()
      vertices.forEach((p,i) => i ? ctx.lineTo(...map(p)) : ctx.moveTo(...map(p)))
      if (vertices.length === 4) ctx.closePath()
      ctx.strokeStyle = color
      ctx.lineWidth = 1.5
      ctx.stroke()
    }
    for (const [point, color, open] of dots) {
      if (!point) continue
      ctx.beginPath()
      ctx.arc(...map(point), open ? 6 : 3.5, 0, 2*Math.PI)
      ctx.strokeStyle = ctx.fillStyle = color
      open ? ctx.stroke() : ctx.fill()
    }
  }
}

export function bindGroundwardLedge(panel, signal) {
  if (!panel) return null
  const element = name => panel.querySelector(`[data-ledge-${name}]`)
  const inputs = Object.fromEntries(Object.keys(initial).map(key => [key, panel.querySelector(`[name="ledge-${key}"]`)]))
  const buttons = [...panel.querySelectorAll("button[data-ledge-action]")]
  let current = {}
  let original = false
  let lost = null
  let locked = ""
  let trialPoint = fixedRing
  let reference = initial
  let last = null
  let history = []
  let recordCount = 0

  const read = () => Object.fromEntries(Object.entries(inputs).map(([key, input]) => [key,
    input.validity.valid ? input.valueAsNumber : NaN]))
  const set = values => {
    for (const [key,value] of Object.entries(values)) inputs[key].value = value
  }
  const reset = () => {
    set(initial)
    element("lock").value = locked = ""
    trialPoint = fixedRing
    reference = initial
    lost = last = null
  }

  const update = () => {
    const usable = original && current.token && !lost
    const motion = read()
    const data = usable ? groundwardTrial(motion, {lock:locked, reference, trialPoint, fold:current.fold}) : null
    if (data) last = {data, motion, station:current.station, fold:current.fold}
    const displayed = data || lost ? last : null
    element("controls").hidden = !original
    element("results").hidden = !displayed
    for (const input of Object.values(inputs)) input.disabled = !usable
    element("lock").disabled = !usable
    for (const button of buttons) {
      const action = button.dataset.ledgeAction
      button.disabled = !current.token || (
        action === "accept" ? original || current.station !== 24 :
        action === "resume" ? !lost :
        action === "return" ? !original :
        !usable || (action === "trial" && !data?.responseAim.point) || (action === "record" && !data)
      )
    }

    const status = element("status")
    const next = !original ? "Accept a level synthetic HERE at Station 24 to begin." :
      lost ? `${lost} Your chosen point is still held. I can’t establish how high your hand is. Last synthetic reading shown. Observe again for a fresh reading.` :
      !data ? "Enter a finite value within each control’s range." :
      `You reached ${signed(motion.out)} mm. You drew the copy ${signed(data.trial.slide)} mm. Your hand is ${mm(data.gaps.monitor)} mm from the fixed Monitor and ${mm(data.gaps.ring)} mm from the PRETEND ring along OUT.`
    if (status.textContent !== next) status.textContent = next
    if (!displayed) return
    const {data:sample, station, fold} = displayed
    const {approach, ground, aim, aimedCorners, trial, gaps, responseAim, responseDelta, referenceDelta} = sample
    const state = lost ? "Last established synthetic" : "Current synthetic"
    element("context").textContent =
      `${state} observation · Station ${station} · Fold ${signed(fold)}° · Chart ${current.chart} held Cross ${label(current.point)} EX-TENT.`
    element("approaching").textContent = [
      `Center ${label(approach.origin)} · grip offset ${label(grip)} in the fingertip frame · worn center ${label(approach.grip)}.`,
      `ACROSS, fingertip OUT and normal axes ${approach.axes.map(label).join(" · ")} · pointing direction ${label(approach.ray)}.`,
      `Ordered FOUR ${approach.corners.map(label).join(" → ")} · inverse local FOUR ${approach.inverse.map(label).join(" → ")}.`
    ].join("\n")
    element("groundward").textContent = [
      `Level ledge y = ${ledgeHeight} · perpendicular footprint center ${label(ground.origin)} · signed height ${signed(ground.height)} mm.`,
      `Ordered footprint ${ground.corners.map(label).join(" → ")} · area ${mm(ground.area)} mm².`,
      ground.area < epsilon ? "The footprint has collapsed to a line." : "Footprint height comes from the supplied pose.",
      ground.extension ? "Part of this footprint is a computational extension beyond the finite sheet." : "",
      `Adding retained heights ${ground.heights.map(signed).join(", ")} returns ${ground.inverse.map(label).join(" → ")}.`
    ].filter(Boolean).join("\n")
    element("receiving").textContent = [
      `${reading[aim.status]}. Current aim ${label(aim.point)} · appointed original ring ${label(fixedRing)}.`,
      `Monitor FOUR (-120,-120,0) → (120,-120,0) → (120,120,0) → (-120,120,0). Normal (0,0,1).`,
      aim.point ? `Nearest edge ${mm(aim.edgeClearance)} mm · ray inverse to ${label(aim.inverse)}.` :
        aim.extension ? `Supporting-plane extension ${label(aim.extension)} lies outside the face.` : "",
      `Ordered receiving readings ${aimedCorners.map(corner => corner.point ? label(corner.point) : reading[corner.status]).join(" → ")}.`,
      `Lateral aim offset (Across, UP) to original ${label(gaps.monitorLateral)} and copy ${label(gaps.trialLateral)} mm.`,
      `Comparison copy ${label(trial.start)} → Fold ${label(trial.folded)} → slide ${label(trial.point)} · inverse ${label(trial.inverse)}.`,
      `Hand movement from elected trial reference (Across, UP, OUT) ${label(referenceDelta)} mm. Movement held out of the PRETEND response ${label(responseDelta)} mm.`,
      `Constrained aim: ${reading[responseAim.status]}. ${label(responseAim.point)}.`
    ].filter(Boolean).join("\n")
    drawViews(panel, sample)
  }

  const presets = {
    level:{across:0, up:0, out:0, tip:0, turn:0, aimUp:0, aimAcross:0},
    advance:{out:10}, tip:{out:0, up:0, across:0, tip:5, turn:0, aimUp:0, aimAcross:0},
    "hidden-rise":{out:0, up:10, across:0, tip:-Math.atan(0.1)*180/Math.PI, turn:0, aimUp:0, aimAcross:0},
    parallel:{out:0, up:0, across:0, tip:0, turn:0, aimUp:0, aimAcross:90},
    backward:{out:0, up:0, across:0, tip:0, turn:0, aimUp:0, aimAcross:180},
    miss:{out:0, up:0, across:0, tip:0, turn:0, aimUp:0, aimAcross:65}
  }
  const stops = {occlude:"Simulated corner occlusion.", "permission-loss":"Simulated loss of camera permission.",
    end:"Observation ended."}
  const handlers = {
    accept:() => { original = true; reset() },
    return:reset,
    resume:() => { lost = null },
    trial:() => {
      const motion = read()
      const candidate = groundwardTrial(motion, {lock:locked, reference, trialPoint, fold:current.fold})
      if (!candidate?.responseAim.point) return
      trialPoint = candidate.responseAim.point
      reference = motion
    },
    record:() => {
      const {data, motion, station, fold} = last
      history = [...history.slice(-7), `Station ${station} · Fold ${signed(fold)}° · hand (Across, UP, OUT) ${label([motion.across,motion.up,motion.out])} mm · ${reading[data.aim.status]} · copy slide ${signed(data.trial.slide)} mm`]
      recordCount++
      element("observations").textContent = history.join("\n")
      element("record-status").textContent = `Recorded synthetic observation ${recordCount} at Station ${station}.`
    }
  }

  panel.addEventListener("input", update, {signal})
  element("lock").addEventListener("change", event => { locked = event.target.value; update() }, {signal})
  panel.addEventListener("click", event => {
    const button = event.target.closest("button[data-ledge-action]")
    if (!button || button.disabled) return
    const action = button.dataset.ledgeAction
    if (action in handlers) handlers[action]()
    else if (action in stops) lost = stops[action]
    else if (action in presets) set(presets[action])
    else if (button.dataset.slide !== undefined) set({slide:Number(button.dataset.slide)})
    update()
  }, {signal})

  return {
    sync(context) {
      panel.hidden = !context.token
      if (context.token !== current.token) {
        original = false
        reset()
        history = []
        recordCount = 0
        element("observations").textContent = ""
        element("record-status").textContent = ""
      }
      current = context
      if (current.token) update()
    },
    returnToHere() {
      if (original) { reset(); update() }
    }
  }
}
