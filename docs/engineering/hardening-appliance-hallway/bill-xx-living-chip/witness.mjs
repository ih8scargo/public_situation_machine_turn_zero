// Detached replay. Pass the exact held application's checkout as the first argument.
import assert from "node:assert/strict"
import { createHash } from "node:crypto"
import { readFileSync } from "node:fs"
import { resolve } from "node:path"

const root = resolve(process.argv[2] ?? ".")
const read = path => readFileSync(resolve(root, path), "utf8")
const sha = text => createHash("sha256").update(text).digest("hex")
const dot = (a, b) => a.reduce((sum, x, i) => sum + x * b[i], 0)
const subtract = (a, b) => a.map((x, i) => x - b[i])
const length = a => Math.hypot(...a)
const reducerSource = read("assets/js/elementary_opening.js")
const native = await import("data:text/javascript;base64," + Buffer.from(reducerSource).toString("base64"))
const fixture = read("docs/visual-witnesses/cob-alongside/course-contract.json")
const { course, stick } = JSON.parse(fixture)
const dt = 1 / 120

function stationTrial() {
  // The BANK address is exact in the retained course. Plane authority and any
  // OAG correspondence here are synthetic even though the travel step is native.
  const s = course.signs[1].distance
  const { center, direction, right, up } = native.companionPose(course, s, stick)
  const gaugeOrder = [8, 6, 4, 5, 7]
  const source = { holding: "synthetic-Holding", geometry: "g1", receiver: "r1", course: course.id, phase: "regarding" }
  const held = { index: 0, sequence: 0, address: s - .003, velocity: .9, view: "entering-view" }
  const sectionDistance = pose => dot(subtract(pose.center, center), direction)
  const halfWidth = .05
  const halfHeight = .05
  const boundaries = [
    { station: 6, address: s },
    { station: 4, address: s + .4 }
  ]
  const poseAt = address => native.companionPose(course, address, stick)
  const tick = (address, velocity, reverse, command) =>
    native.treadmillStep({ distance: address, velocity, reverse, attached: false }, course, command, dt)
  const forward = tick(held.address, held.velocity, false, "working")
  const backward = tick(s + .003, -.9, true, "working")
  const released = tick(held.address, held.velocity, false, "rest")
  const stopped = tick(held.address, 0, false, "rest")
  function transition(state, attempt) {
    if (!attempt.binding) return "unregistered station correspondence"
    if (Object.keys(source).some(key => attempt.source[key] !== source[key])) return "stale or foreign context"
    if (attempt.provenance !== "treadmill-fixed-step") return "unqualified displacement producer"
    if (attempt.sequence !== state.sequence + 1 || state.address !== attempt.from) return "out-of-order tick"
    const sign = Math.sign(attempt.toward - attempt.from)
    const crossed = boundaries.filter(({ address }) =>
      sign > 0 ? attempt.from < address && address <= attempt.toward :
        attempt.toward <= address && address < attempt.from)
    if (!sign || crossed.length !== 1) return "no unique ordered crossing"
    const expected = gaugeOrder[state.index + (sign > 0 ? 1 : 0)]
    if (expected !== crossed[0].station || expected !== attempt.station) return "out-of-order station"
    const first = sectionDistance(poseAt(attempt.from))
    const last = sectionDistance(poseAt(attempt.toward))
    if (crossed[0].address !== s || first * sign >= 0 || last * sign < 0)
      return "signed finite plane not met"
    const start = poseAt(attempt.from).center
    const end = poseAt(attempt.toward).center
    const fraction = -first / (last - first)
    const relativeHit = start.map((p, i) => p + fraction * (end[i] - p) - center[i])
    const u = dot(relativeHit, right) + (attempt.detachedLateralControl ?? 0)
    const v = dot(relativeHit, up)
    if (Math.abs(u) >= halfWidth || Math.abs(v) >= halfHeight) return "finite section miss"
    return {
      index: state.index + sign, address: attempt.toward, sequence: attempt.sequence,
      velocity: attempt.velocity, view: "comparison-view", incidence: { fraction, u, v }
    }
  }
  const packet = {
    binding: "detached bank section", provenance: "treadmill-fixed-step", source, sequence: 1, station: 6,
    from: held.address, toward: forward.distance, velocity: forward.velocity
  }
  const arrived = transition(held, packet)
  assert.equal(arrived.index, 1)
  const reverseHeld = { ...arrived, address: s + .003 }
  const returnedByCrossing = transition(reverseHeld, {
    ...packet, sequence: 2, from: reverseHeld.address, toward: backward.distance, velocity: backward.velocity
  })
  assert.equal(returnedByCrossing.index, 0)
  const restore = (snapshot, currentSource) =>
    Object.keys(source).every(key => currentSource[key] === source[key])
      ? structuredClone(snapshot) : "stale or foreign context"
  assert.deepEqual(restore(held, source), held)
  const refusals = {
    native_missing_binding: transition(held, { ...packet, binding: null }),
    stale_revision: transition(held, { ...packet, source: { ...source, receiver: "r0" } }),
    wrong_holding: transition(held, { ...packet, source: { ...source, holding: "other" } }),
    same_address_scrub: transition(held, { ...packet, provenance: "explicit-scrub" }),
    early_seven: transition(held, { ...packet, station: 7 }),
    repeated_tick: transition(arrived, packet),
    zero_motion: transition(held, { ...packet, toward: stopped.distance }),
    skipped_multiple: transition(held, { ...packet, toward: s + .5 }),
    beside_section: transition(held, { ...packet, detachedLateralControl: .06 }),
    stale_return: restore(held, { ...source, geometry: "g0" })
  }
  assert.deepEqual(Object.values(refusals), [
    "unregistered station correspondence", "stale or foreign context", "stale or foreign context",
    "unqualified displacement producer",
    "out-of-order station", "out-of-order tick", "no unique ordered crossing", "no unique ordered crossing",
    "finite section miss", "stale or foreign context"
  ])
  assert.ok(released.distance > held.address && released.velocity > 0)
  return {
    scope: "BANK course address and native tick replay; Gauge identity and section assignment are synthetic",
    course: course.id, s, center, normal: direction, gaugeOrder, held, forward, backward, arrived,
    reverse_crossing: returnedByCrossing, released, stopped, exact_return: restore(held, source),
    synthetic_section: { halfWidth, halfHeight, right, up },
    forward_signed_offsets: [held.address, forward.distance].map(address => sectionDistance(poseAt(address))),
    reverse_signed_offsets: [reverseHeld.address, backward.distance].map(address => sectionDistance(poseAt(address))),
    refusals
  }
}

function signalTrial() {
  const fs = 120
  const stride = 4
  const radius = .4
  const pitchPerRadian = .12
  const frequency = 3
  const angularRate = 2 * Math.PI * frequency
  const trials = Array.from({ length: 480 }, (_, i) => {
    const t = i / fs
    const phase = angularRate * t
    return { t, phase, transverse: [radius * Math.cos(phase), radius * Math.sin(phase)], axial: pitchPerRadian * phase }
  })
  const residual = Math.max(...trials.map(sample => Math.abs(length(sample.transverse) - radius)))
  const low = trials.map(row => row.transverse[0])
  const high = trials.map(row => radius * Math.cos(2 * Math.PI * 27 * row.t))
  const cutoff = 10
  const half = 40
  const taps = Array.from({ length: 2 * half + 1 }, (_, i) => {
    const k = i - half
    const ideal = k === 0 ? 2 * cutoff / fs : Math.sin(2 * Math.PI * cutoff * k / fs) / (Math.PI * k)
    return ideal * (.5 + .5 * Math.cos(Math.PI * k / half))
  })
  const normalized = taps.map(tap => tap / taps.reduce((a, b) => a + b, 0))
  const downsample = (samples, filter) => {
    const result = []
    for (let i = half; i < samples.length - half; i += stride) {
      const window = filter ? samples.slice(i - half, i + half + 1) : [samples[i]]
      const invalid = window.find(sample => sample.status !== "valid")
      result.push({
        t: i / fs, available_t: (i + (filter ? half : 0)) / fs,
        ...(invalid ? { status: invalid.status } : {
          value: filter ? dot(window.map(x => x.value), normalized) : window[0].value, status: "valid"
        })
      })
    }
    return result
  }
  const quantize = values => values.map(value => ({ value: Math.round(value * 2048) / 2048, status: "valid" }))
  function amplitude(samples, hz) {
    const w = 2 * Math.PI * hz
    const real = samples.reduce((s, row) => s + row.value * Math.cos(w * row.t), 0)
    const imag = samples.reduce((s, row) => s + row.value * Math.sin(w * row.t), 0)
    return 2 * Math.hypot(real, imag) / samples.length
  }
  const rawAlias = amplitude(downsample(quantize(high), false), frequency)
  const filteredAlias = amplitude(downsample(quantize(high), true), frequency)
  const filteredGood = amplitude(downsample(quantize(low), true), frequency)
  const damaged = quantize(low)
  damaged[120] = { status: "missing" }
  damaged[260] = { status: "clipped" }
  const refused = downsample(damaged, true).reduce((counts, row) => {
    counts[row.status] = (counts[row.status] ?? 0) + 1
    return counts
  }, {})
  assert.ok(rawAlias > .39 && filteredAlias < .003 && Math.abs(filteredGood - radius) < .003)
  assert.ok(refused.missing > 0 && refused.clipped > 0)
  return {
    units: "synthetic position in model units, time in seconds, frequency in Hz",
    fs, output_hz: fs / stride, phase_hz: frequency, radius, pitch_per_radian: pitchPerRadian,
    speed: angularRate * Math.hypot(radius, pitchPerRadian),
    curvature: radius / (radius ** 2 + pitchPerRadian ** 2),
    torsion: pitchPerRadian / (radius ** 2 + pitchPerRadian ** 2),
    samples: trials.length, radial_projection_residual: residual,
    quantization_step: 1 / 2048, fir_taps: taps.length, cutoff, delay_s: half / fs,
    raw_27hz_alias_at_3hz: rawAlias, filtered_27hz_alias_at_3hz: filteredAlias,
    filtered_3hz_amplitude: filteredGood, refused, quarter_phase: trials[10], seed: null
  }
}

function lexicalTrial() {
  const context = { scope: "local", phase: "held", bearing: "A" }
  const rows = [
    { id: "reed", revision: "1", ...context, text: "Cafe\u0301 lantern lantern arch lantern" },
    { id: "ash", revision: "1", ...context, text: "Café lantern arch", hailing: "discovered opportunity" },
    { id: "branch", revision: "1", ...context, text: "lantern arch" },
    { id: "closed", revision: "1", ...context, scope: "other", text: "lantern lantern" },
    { id: "prior", revision: "1", ...context, phase: "prepared", text: "Café lantern arch" },
    { id: "turn", revision: "1", ...context, bearing: "B", text: "Café lantern arch" }
  ]
  const segmentation = new Intl.Segmenter("und", { granularity: "grapheme" })
  const normalize = text => text.normalize("NFC").toLowerCase().normalize("NFC")
  const cached = new Map()
  let recalculated = 0
  function compile(row) {
    const key = JSON.stringify([row.scope, row.id, row.revision, sha(row.text), "NFC-lower-grapheme-v1"])
    if (!cached.has(key)) {
      recalculated += 1
      const spans = [...segmentation.segment(row.text)].map(({ segment, index }, ordinal) => ({
        index, end: index + segment.length, ordinal, text: normalize(segment)
      }))
      let offset = 0
      const boundaries = new Map([[0, 0]])
      for (const span of spans) {
        offset += span.text.length
        boundaries.set(offset, span.ordinal + 1)
      }
      cached.set(key, { spans, boundaries, normalized: spans.map(s => s.text).join("") })
    }
    return cached.get(key)
  }
  const permitted = (row, current) =>
    row.scope === "local" && Object.keys(context).every(key => row[key] === current[key])
  function seek(records, query, current, order = []) {
    const needle = normalize(query)
    assert.ok(needle.length && needle.length < 64)
    const prepared = records.filter(row => permitted(row, current))
    const matches = []
    for (const row of prepared) {
      const { spans, boundaries, normalized } = compile(row)
      for (let at = normalized.indexOf(needle); at >= 0; at = normalized.indexOf(needle, at + 1)) {
        const start = boundaries.get(at)
        const end = boundaries.get(at + needle.length)
        if (start === undefined || end === undefined) continue
        const raw = [spans[start].index, spans[end - 1].end]
        matches.push({
          id: row.id, revision: row.revision, digest: sha(row.text), scope: row.scope, phase: row.phase,
          bearing: row.bearing, grapheme: [start, end], utf16: raw, exact: row.text.slice(...raw),
          hailing: row.hailing ?? null, addressed: false
        })
      }
    }
    const rank = id => order.includes(id) ? order.indexOf(id) : order.length
    return matches.sort((a, b) => rank(a.id) - rank(b.id) ||
      (a.id < b.id ? -1 : a.id > b.id ? 1 : 0) || a.grapheme[0] - b.grapheme[0])
  }
  const cold = seek(rows, "CAFÉ lantern", context)
  const coldWork = recalculated
  const letter = seek(rows, "é", context)
  const overlap = seek(rows, "ana", context, [])
  const repeated = seek(rows, "lantern", context)
  const reverseElection = seek(rows, "CAFÉ lantern", context, ["reed", "ash"])
  const warmWork = recalculated - coldWork
  const edited = rows.map(row => row.id === "reed" ? { ...row, revision: "2", text: "bananana Café lantern" } : row)
  const afterEdit = seek(edited, "ana", context)
  const editWork = recalculated - coldWork - warmWork
  const preparedPhase = seek(rows, "CAFÉ lantern", { ...context, phase: "prepared" })
  const reciprocalBearing = seek(rows, "CAFÉ lantern", { ...context, bearing: "B" })
  const staleSelection = cold.find(row => row.id === "reed")
  const retainedSelection = (records, selection) =>
    records.some(row => permitted(row, context) && row.id === selection.id &&
      row.revision === selection.revision && sha(row.text) === selection.digest &&
      row.text.slice(...selection.utf16) === selection.exact)
  assert.deepEqual(cold.map(row => row.id), ["ash", "reed"])
  assert.deepEqual(reverseElection.map(row => row.id), ["reed", "ash"])
  assert.equal(letter.find(row => row.id === "reed").exact, "e\u0301")
  assert.equal(cold[0].addressed, false)
  assert.equal(seek(rows, "lantern", { ...context, scope: "unentitled" }).length, 0)
  assert.deepEqual([coldWork, warmWork, editWork], [3, 0, 1])
  assert.equal(overlap.length, 0)
  assert.deepEqual(afterEdit.map(row => row.grapheme), [[1, 4], [3, 6], [5, 8]])
  assert.deepEqual(preparedPhase.map(row => row.id), ["prior"])
  assert.deepEqual(reciprocalBearing.map(row => row.id), ["turn"])
  assert.ok(retainedSelection(rows, staleSelection) && !retainedSelection(edited, staleSelection))
  return {
    normalization: "NFC then per-grapheme lowercase and NFC for this bounded fixture; exact original intervals retained",
    unicode: process.versions.unicode, icu: process.versions.icu, consulted: rows.length,
    segmentation_work: { cold: coldWork, warm: warmWork, changed_revision: editWork },
    phrase: cold, letter, repeated, elected_priority: reverseElection.map(row => row.id),
    overlap_after_edit: afterEdit, prepared_phase: preparedPhase, reciprocal_bearing: reciprocalBearing,
    stale_selection: "refused", unauthorized_visible_count: 0, invited_recipients_added: 0
  }
}

function pathwayTrial() {
  const route = [{ from: "HERE", toward: "MIDDLE" }, { from: "MIDDLE", toward: "LANDING" }]
  const base = { revision: "1", address: "HERE", index: 0 }
  const follow = (state, { revision, toward, elected, connection, obstructed }) => {
    const edge = route[state.index]
    if (revision !== state.revision) return { outcome: "source changed", state }
    if (!elected) return { outcome: "no response elected", state }
    if (!connection) return { outcome: "connection lost", state }
    if (obstructed || edge?.from !== state.address || edge?.toward !== toward)
      return { outcome: "obstructed or out of order", state }
    return { outcome: "arrived", state: { ...state, address: toward, index: state.index + 1 } }
  }
  const step = { revision: "1", toward: "MIDDLE", elected: true, connection: true, obstructed: false }
  const middle = follow(base, step)
  const onward = { ...step, toward: "LANDING" }
  const lost = follow(middle.state, { ...onward, connection: false })
  const blocked = follow(middle.state, { ...onward, obstructed: true })
  const companion = follow(middle.state, { ...onward, elected: false })
  const landing = follow(middle.state, onward)
  assert.equal(middle.state.address, "MIDDLE")
  assert.equal(landing.state.address, "LANDING")
  for (const control of [lost, blocked, companion]) assert.deepEqual(control.state, middle.state)
  return { scope: "detached Human-ordered links, no invitation or native write", route, middle, lost, blocked, companion, landing }
}

console.log(JSON.stringify({
  source_sha256: { reducer: sha(reducerSource), course: sha(fixture) },
  station: stationTrial(), signal: signalTrial(), lexical: lexicalTrial(), pathway: pathwayTrial()
}, null, 2))
