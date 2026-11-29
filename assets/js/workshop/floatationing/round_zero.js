import witness from "../../../../docs/architecture/inspectioning/machine-atlas/third/measurements.json" with { type: "json" }
import {add, dot, look, scale, subtract} from "./renderer.js"

const {body, aperture, rhythm, staging, localities} = witness.reinspection
const native = "Native source"
const candidate = "Reversible candidate · mounting YELLOW"
const tint = {
  source: [.4, .81, .83, 1], candidate: [1, .75, .42, 1],
  hold: [1, .48, .52, 1], active: [.68, .9, 1, 1],
}

const describe = source => source.map(n => n.toFixed(3)).join(", ")
const path = (points, color = "candidate") => ({points, tint: tint[color]})
const loop = points => [...points, points[0]]
const plane = (point, u, v) => loop([
  subtract(subtract(point, u), v), add(subtract(point, v), u),
  add(add(point, u), v), add(subtract(point, u), v),
])
const at = (a, b, t) => add(a, scale(subtract(b, a), t))

function stockBounds(part) {
  const points = part.faces.flat()
  return [Math.min, Math.max].map(fn => [0, 1, 2].map(i => fn(...points.map(p => p[i]))))
}

function firstContact(from, toward, [lo, hi], halfWidth = 0) {
  let enter = 0, exit = 1
  for (let axis = 0; axis < 3; axis++) {
    const start = from[axis], delta = toward[axis] - start
    const lower = lo[axis] - halfWidth, upper = hi[axis] + halfWidth
    if (Math.abs(delta) < 1e-12) {
      if (start < lower || start > upper) return null
      continue
    }
    const a = (lower - start) / delta, b = (upper - start) / delta
    enter = Math.max(enter, Math.min(a, b))
    exit = Math.min(exit, Math.max(a, b))
    if (enter > exit + 1e-12) return null
  }
  return at(from, toward, enter)
}

export function axleComparison(world) {
  const source = id => world.stock.find(part => part.id === id)
  const axle = source("cb:square-axle"), pan = source("cb:seat")
  const [lo, hi] = stockBounds(axle)
  const edge = [(lo[0] + hi[0]) / 2, hi[1], lo[2]]
  const incoming = add(edge, [.37, -.43, -.59])
  const room = staging.portal
  const after = add(room, [0, .21, 0])
  const span = staging.reservationPortalWidth
  const section = staging.cageSide
  const panContact = firstContact(edge, after, stockBounds(pan), section / 2)
  const contactedEdge = firstContact(incoming, edge, [lo, hi])
  const inherited = staging.sourceShared62
  const planeT = (lo[2] - inherited[0][2]) / (inherited[1][2] - inherited[0][2])
  const planeOnly = at(...inherited, planeT)
  return {edge, edgeEnds: [[lo[0], hi[1], lo[2]], [hi[0], hi[1], lo[2]]],
    incoming, room, after, span, section, margin: (span - section) / 2, contactedEdge,
    panContact, planeOnly, panRevision: pan.hash, axleRevision: axle.hash}
}

function channel(origin, destination, size) {
  const ring = point => plane(point, [size / 2, 0, 0], [0, 0, size / 2])
  const a = ring(origin), b = ring(destination)
  const sides = a.slice(0, 4).map((corner, i) => [corner, a[i + 1], b[i + 1], b[i]])
  return {outline: [a, b, ...a.slice(0, 4).map((corner, i) => [corner, b[i]])], sides}
}

export function framingSources(world) {
  const joint = axleComparison(world)
  const portalEnd = add(joint.room, [0, .16, 0])
  const portalStart = add(joint.room, [0, -.16, 0])
  const cushion = staging.cushion
  const portal = channel(portalStart, portalEnd, joint.span)
  const cushionOutline = channel([3, cushion[0][1], -3], [3, cushion[1][1], -3], .68).outline
  const gallery = world.commissioning?.gallery ?? []
  const floor = gallery.find(part => part.id === "Gallery Floor / inherited comparison")
  const door = gallery.find(part => part.id === "Gallery Door / native Slate opening")
  const outlines = parts => parts.filter(Boolean).map(part => path(loop(part.points), "source"))
  const records = [
    {id: "body", label: "Default Calibrationing", point: body.pivot,
      stock: ["cb:seat", "cb:seat-back", "cb:square-axle"], pose: body.samples,
      geometry: [path([witness.foot, witness.seat, body.pivot, witness.eye], "source"),
        path(plane(body.pivot, [.34, 0, 0], [0, .54, 0])),
        path(body.samples.map(s => s.eye)), path([body.mouth, witness.eye])],
      reading: "Ground, Seat ONE, Eye TWO and Mouth are distinct. The default pivot stands THROUGH the body about +X. The smaller temple movement stays inside the ROOMING.",
      qualification: "Body and ray registration are optional. A selected comparison is not device tracking or a measured bodily mount."},
    {id: "axle-edge", label: "Square axle · Seat Cushion", point: joint.edge,
      stock: ["cb:square-axle", "cb:seat", "cb:seat-back"], variant: true,
      geometry: [path(joint.edgeEnds, "source"), path([joint.incoming, joint.edge]),
        path([joint.edge, joint.room, joint.after], "hold"),
        ...portal.outline.map(shape => path(shape)), ...cushionOutline.map(shape => path(shape, "source"))],
      candidateFaces: portal.sides,
      reverse: [path([joint.after, joint.room, joint.edge, joint.incoming])],
      reading: `Proposed YT TOWARD YT meets the native upper rear edge at (${describe(joint.edge)}). Centred .25 CUBICAL in .30 portal gives +${joint.margin.toFixed(3)} per side.`,
      qualification: `Finite upward sweep refuses at the native pan (${describe(joint.panContact)}). Earlier R58 /62 at (${describe(joint.planeOnly)}) misses the finite axle. Preserve both witnesses and the same solid pan.`,
      paths: [`cb:square-axle · ${joint.axleRevision}`, `cb:seat · ${joint.panRevision}`]},
    {id: "yt-axle", label: "YT axle · monitor and aperture", point: aperture.axle[1],
      stock: ["cb:monitor", "cb:glass", "cb:slate"], slices: aperture.sections,
      geometry: [path(aperture.axle, "source"), path(aperture.string), path([aperture.regardOrigin, aperture.sections[0].center], "active"),
        ...aperture.sections.map(s => path(plane(s.center, scale(s.u, aperture.faceHalfSpan), scale(s.v, aperture.faceHalfSpan))))],
      reading: `YT axle passes THROUGH the monitor. Measured earlier intersection (${describe(aperture.existingMonitorHit)}). String THIS SIDE ${aperture.nearLength.toFixed(3)}, OVER ACROSS ${aperture.farLength.toFixed(3)} extents.`,
      qualification: "The axle and the Eye ray are distinct. Corner and edge are selected in the oblique aperture. Occupied mounting remains withheld."},
    {id: "extent-rhythm", label: "THREE · ONE-AND-A-HALF", point: rhythm.centerSeam,
      stock: ["cb:seat", "cb:table"], stages: rhythm.states,
      geometry: [path([rhythm.here, rhythm.centerSeam, rhythm.outer], "source"), path(rhythm.tableMarks, "source"),
        path(rhythm.secondPuffing), path(plane(rhythm.centerSeam, [.21, 0, 0], [0, .32, 0]))],
      reading: "Reciprocal Regarding stands THREE OVER ACROSS. Fashioning Regarding stands ONE-AND-A-HALF. SEAM, centre, corner and the finite Table remain addressed.",
      qualification: "Human advance and Table approach have separate signed references. No fitted drive or RE-STEP is issued."},
    {id: "staging-course", label: "Mouth THROUGH Staging", point: staging.passage[4],
      stock: ["cb:square-axle", "cb:seat", "cb:slate", "cb:glass", "cb:table"],
      geometry: [path(staging.passage), path(staging.sourceShared62, "source"),
        path([joint.incoming, joint.edge, joint.room], "hold"), path(staging.cageToes, "active"),
        ...outlines([floor, door])],
      reading: `Mouth to Cage ${staging.directCage.toFixed(3)} direct / ${staging.developedCage.toFixed(3)} developed / ${staging.projectedCage.toFixed(3)} projected. Mouth to Longhouse ${staging.directGallery.toFixed(3)} / ${staging.developedGallery.toFixed(3)} / ${staging.projectedGallery.toFixed(3)}.`,
      qualification: "Mixing Region, Correspondencing Exchange, Gallery Floor, Gallery Door, the axle edge and rising passage are conjoint inquiry addresses. Occupied transfer remains held.",
      paths: [floor?.id, door?.id].filter(Boolean)},
    {id: "exchange", label: "Correspondencing Exchange · open joint", point: staging.sourceShared62[1],
      stock: ["cb:seat-back", "cb:square-axle", "cb:slate"],
      geometry: [path(staging.sourceShared62, "source"), path([joint.incoming, joint.edge]),
        ...outlines([floor, door])],
      reading: "Compare the inherited R58 /62 departure, the Floor receiving chart, the native Slate Door and the separate square-axle edge trial.",
      qualification: "The interval from the /62 departure to the Floor and axle trials remains open. The inherited .60 Floor Gauge comparison has .240 centred margin. A .250 width offset refuses by .010.",
      paths: ["R58 /62 · ordered source retained", floor?.id, door?.id].filter(Boolean)},
    ...localities.filter(item => !["body", "cushion", "staging-course"].includes(item.id)).map(item => ({
      id: item.id, label: item.name, point: item.point,
      stock: item.id === "cloth" || item.id === "cup" ? ["cb:seat-back", "cb:square-axle"] :
        item.id === "needle" ? ["cb:slate", "cb:square-axle", "cb:table"] : ["cb:square-axle", "cb:seat", "cb:slate"],
      geometry: [path(item.course), path([item.point, add(item.point, scale(item.normal, .23))], "source"),
        ...outlines(item.id === "floor" ? [floor] : item.id === "door" ? [door] : [])],
      reading: item.office,
      qualification: item.id === "gimbal" ? "Orthogonal orders retain the pivot and give distinct endpoints. Needle axis stands .700 extent off the trial hub axis. Airplane, Macaroni Ball and Hamster Wheel relationships remain an un-sealed assembly." :
        item.id === "cup" ? "Hook and Telephone Box, over-across PITTONING and centre TOWARD HERE retain separate bearings. The Human Mouthpiece and RE-SOUNDING have separate offices. The inherited direct common bore refuses." :
          "Signed source and candidate remain separately addressed. Mounted reception or transfer remains held.",
      ...(item.id === "gimbal" ? {orders: staging.gimbal.orders, label: "Gimbalizingingingable Pittoninging Pivoting-ON-ON Thing"} : {}),
    })),
  ]
  return records
}

export function mountFraming(host, world, comparisons, schedule, on, stable) {
  const panel = host.querySelector("#round-zero")
  if (!panel) return null
  const field = id => panel.querySelector("#round-zero-" + id)
  if (world.digest !== witness.world || world.six.digest !== witness.six ||
      comparisons.frozen_pose.digest !== witness.pose) {
    field("open").disabled = true
    field("reading").textContent = "Framing source changed. Native Regarding remains available."
    return null
  }
  const records = framingSources(world)
  const select = field("locality")
  select.replaceChildren(...records.map(record => new Option(record.label, record.id)))
  let active = false, mode = "conjoint", phase = 0, bodyPlane = null, bodyRay = null, reverse = false
  const saved = new Map()
  let priorScroll = 0

  function update() {
    const record = records.find(item => item.id === select.value)
    const options = record.pose ? record.pose.map(sample => `${sample.angle}°`) :
      record.slices ? record.slices.map(s => s.id) :
      record.stages ? record.stages.map(s => `${s.number} · ${s.extent} extent`) :
      record.orders ? ["+X then +Y", "+Y then +X"] : []
    field("phase-label").hidden = !options.length
    const current = field("phase")
    if (current.dataset.locality !== record.id) {
      current.replaceChildren(...options.map((label, i) => new Option(label, i)))
      current.dataset.locality = record.id
    }
    current.value = String(phase)
    field("body").hidden = !record.pose
    field("reverse").hidden = !record.variant
    field("reverse").setAttribute("aria-pressed", String(reverse))
    field("body-plane").setAttribute("aria-pressed", String(Boolean(bodyPlane)))
    field("body-ray").setAttribute("aria-pressed", String(Boolean(bodyRay)))
    field("target").textContent = record.label
    field("qualification").textContent = `${candidate} · ${record.qualification}`
    field("reading").textContent = `${record.reading} Anchor (${describe(record.point)}).`
    field("provenance").textContent = [`${native} · World ${world.digest}`, ...(record.paths ?? [])].join(" · ")
    const sample = record.slices?.[phase], step = record.stages?.[phase], pose = record.pose?.[phase]
    field("comparison").textContent = sample ? `U (${describe(sample.u)}) · V (${describe(sample.v)}) · N (${describe(sample.n)})` :
      step ? `${step.office} · Human (${describe(step.human)}) · separate Table offset (${describe(step.tableOffset)})` :
      pose ? `${pose.angle}° · Eye (${describe(pose.eye)}) · body plane ${bodyPlane ? "retained at [" + describe(bodyPlane) + "]" : "default"} · Regarding ray ${bodyRay ? "retained at " + bodyRay.angle + "°" : "default"}` :
      reverse && record.variant ? "Reciprocal reading preserves the same edge, aperture candidate and native stock." : ""
    field("mode").value = mode
    host.dataset.framingLocality = active ? record.id : ""
    schedule()
  }

  function enter() {
    if (!stable()) {
      field("reading").textContent = "Let the current Regarding or Slate request finish before taking this inspection."
      return
    }
    for (const node of [...host.children, ...panel.parentElement.children]) {
      if (node === panel || node.contains(panel) || saved.has(node)) continue
      saved.set(node, node.inert)
      node.inert = true
    }
    priorScroll = window.scrollY
    active = true
    host.dataset.framingActive = "true"
    field("open").hidden = true
    field("controls").hidden = false
    update()
    select.focus({preventScroll: true})
    panel.parentElement.scrollIntoView({block: "start", behavior: "instant"})
  }

  function leave() {
    for (const [node, inert] of saved) node.inert = inert
    saved.clear()
    active = false
    delete host.dataset.framingActive
    delete host.dataset.framingLocality
    field("controls").hidden = true
    field("open").hidden = false
    field("reading").textContent = ""
    field("open").focus({preventScroll: true})
    window.scrollTo({top: priorScroll, behavior: "instant"})
    schedule()
  }

  on(field("open"), "click", enter)
  on(field("return"), "click", leave)
  on(panel, "keydown", event => {
    if (active && event.key === "Escape") {
      event.stopPropagation()
      leave()
    }
  })
  on(select, "change", () => { phase = select.value === "body" ? 9 : 0; reverse = false; update() })
  on(field("mode"), "change", event => { mode = event.target.value; update() })
  on(field("phase"), "change", event => { phase = Number(event.target.value); update() })
  on(field("body-plane"), "click", () => { bodyPlane = bodyPlane ? null : body.pivot; update() })
  on(field("body-ray"), "click", () => { bodyRay = bodyRay ? null : body.samples[phase]; update() })
  on(field("reverse"), "click", () => { reverse = !reverse; update() })
  phase = 9

  return {
    get active() { return active },
    view() {
      const record = records.find(item => item.id === select.value)
      const paths = [...record.geometry, ...(reverse ? record.reverse ?? [] : [])]
      const pose = record.pose?.[phase], slice = record.slices?.[phase], step = record.stages?.[phase]
      if (pose) {
        paths.push(path([pose.eye, add(pose.eye, scale(pose.ray, .72))], "active"))
        if (bodyPlane) paths.push(path(plane(bodyPlane, [.34, 0, 0], [0, .54, 0]), "active"))
        if (bodyRay) paths.push(path([bodyRay.eye, add(bodyRay.eye, scale(bodyRay.ray, .82))], "source"))
      }
      if (slice) paths.push(path(plane(slice.center, scale(slice.u, .31), scale(slice.v, .31)), "active"),
        path([slice.center, slice.material], "candidate"))
      if (step) paths.push(path([step.human, step.target], "active"),
        path(rhythm.tableMarks.map(point => add(point, step.tableOffset)), "candidate"))
      if (record.orders) {
        for (const axis of [staging.gimbal.axisA, staging.gimbal.axisB]) {
          const arm = scale(axis, staging.gimbal.trialRadius)
          paths.push(path([subtract(record.point, arm), add(record.point, arm)], "source"))
        }
        paths.push(path([record.point, record.orders[phase]], "active"), path(witness.assembly.needle, "source"))
      }
      if (record.id === "gimbal" || record.id === "cup") {
        paths.push(path(world.fixed.post, "source"),
          path([witness.assembly.wheel, staging.gimbal.point, witness.assembly.rearCup], "candidate"))
        if (record.id === "cup") paths.push(path([witness.assembly.hookProxy, body.mouth], "active"))
      }
      const center = slice?.center ?? record.point
      const section = mode === "section"
      const eye = add(center, section && slice ? scale(slice.n, 2.8) : section ? [3.8, .02, 0] :
        mode === "isolated" ? [2.6, 1.3, -3.1] : [4.3, 2.6, 4.2])
      const camera = section && slice ?
        {eye, forward: scale(slice.n, -1), right: slice.u, up: slice.v, lens: 4.5} :
        look(eye, center, 1.7)
      const sectionNormal = slice?.n ?? [1, 0, 0]
      return {camera, framingInspection: {mode, stock: record.stock, paths, center,
        candidateFaces: record.candidateFaces ?? [], sectionPlane: [...sectionNormal, -dot(sectionNormal, center)]}}
    },
  }
}
