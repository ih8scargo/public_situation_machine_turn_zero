const mean = values => (values[0] + values[1]) / 2
const positive = value => Number.isFinite(value) && value > 0
const bounded = value => Number.isFinite(value) && value >= 0
const measurement = (values, uncertainty) =>
  bounded(uncertainty) && values.every(value => positive(value) && value > uncertainty)

export function sizeMonitorRing({worn, wornU, reference, referenceU, px, tolerance}, limits) {
  if (!measurement(worn, wornU) || !measurement(reference, referenceU) ||
      !px.every(positive) || !positive(tolerance) || !limits.every(positive)) {
    return {refusal:"Enter both worn diameters, both physical reference lengths, their uncertainties and the tolerance."}
  }
  const target = mean(worn)
  const sizes = px.map((width, axis) => width * target / reference[axis])
  if (!sizes.every((span, axis) => positive(span) && span <= limits[axis])) {
    return {refusal:"The target would clip the finite Monitor area at this display size."}
  }
  if (!sizes.every(span => span >= 8)) {
    return {refusal:"The target is too small for a readable open outline at this display size."}
  }
  return {
    target, sizes, tolerance,
    roundness: Math.abs(worn[0] - worn[1]),
    wornLimits:[Math.min(...worn) - wornU, Math.max(...worn) + wornU],
    scale:reference.map((value, axis) => ({
      mmPerPixel:value / px[axis],
      uncertainty:referenceU / px[axis]
    }))
  }
}

export function verifyMonitorRing(calibration, horizontal, vertical, observedU) {
  if (!measurement(horizontal, observedU) || !measurement(vertical, observedU)) {
    return {refusal:"Enter two independent physical spans in each axis and their measurement uncertainty."}
  }
  const [wornLow, wornHigh] = calibration.wornLimits
  const {tolerance, target} = calibration
  const axes = [horizontal, vertical].map(values => ({
    difference:mean(values) - target,
    repeatability:Math.max(...values) - Math.min(...values),
    limits:[Math.min(...values) - observedU - wornHigh, Math.max(...values) + observedU - wornLow]
  }))
  const match = axes.every(({limits:[lo, hi]}) => lo >= -tolerance && hi <= tolerance)
  const mismatch = axes.some(({limits:[lo, hi]}) => lo > tolerance || hi < -tolerance)
  return {axes, status:match ? "Match within the declared tolerance" : mismatch ? "Measured mismatch" : "Inconclusive"}
}

export function bindGoldRingCalibration(panel, signal) {
  if (!panel) return
  const find = name => panel.querySelector(`[data-ring-${name}]`)
  const read = name => panel.querySelector(`[name="${name}"]`).valueAsNumber
  const dimensions = () => [find("area").clientWidth, find("area").clientHeight]
  const span = (axis, dimension) => find(axis).getBoundingClientRect()[dimension]
  const signature = () => JSON.stringify([
    window.devicePixelRatio, window.visualViewport?.scale, window.innerWidth, window.innerHeight, screen.width, screen.height,
    screen.orientation?.type, window.screenX, window.screenY, ...dimensions(),
    span("horizontal-ref", "width"), span("vertical-ref", "height")
  ])
  const status = find("status")
  const target = find("target")
  const observe = find("observations")
  let calibration = null
  let setting = null

  const clear = message => {
    calibration = setting = null
    target.hidden = observe.hidden = true
    status.textContent = message
  }
  const recheck = () => {
    if (calibration && signature() !== setting) {
      clear("Display settings changed. Measure the two display references again.")
    }
  }
  const observeArea = new ResizeObserver(recheck)
  observeArea.observe(find("area"))
  window.addEventListener("resize", recheck, {signal})
  window.addEventListener("focus", recheck, {signal})
  window.visualViewport?.addEventListener("resize", recheck, {signal})
  screen.orientation?.addEventListener("change", recheck, {signal})
  signal.addEventListener("abort", () => observeArea.disconnect(), {once:true})

  panel.addEventListener("input", event => {
    if (!calibration) return
    if (!observe.contains(event.target)) clear("Reference inputs changed. Draw a fresh target.")
    else status.textContent = "Verification inputs changed. Check both physical spans."
  }, {signal})
  find("clear").addEventListener("click", () => clear("Target and verification cleared."), {signal})
  find("draw").addEventListener("click", () => {
    const method = panel.querySelector('[name="ring-method"]').value.trim()
    if (!method) return clear("Record the worn-ring measurement method.")
    const result = sizeMonitorRing({
      worn:[read("ring-worn-x"), read("ring-worn-y")],
      wornU:read("ring-worn-u"),
      reference:[read("ring-ref-x"), read("ring-ref-y")],
      referenceU:read("ring-ref-u"),
      px:[span("horizontal-ref", "width"), span("vertical-ref", "height")],
      tolerance:read("ring-tolerance")
    }, dimensions().map((value, axis) =>
      Math.min(value, axis === 0 ? window.innerWidth : window.innerHeight) - 4))
    if (result.refusal) return clear(result.refusal)
    calibration = {...result, method}
    setting = signature()
    target.style.width = `${result.sizes[0]}px`
    target.style.height = `${result.sizes[1]}px`
    target.hidden = observe.hidden = false
    const scale = result.scale.map(({mmPerPixel, uncertainty}, axis) =>
      `${axis === 0 ? "Horizontal" : "Vertical"} ${mmPerPixel.toFixed(5)} ± ${uncertainty.toFixed(5)} mm per CSS pixel.`
    )
    status.textContent = [
      `Target ${result.target.toFixed(3)} mm at the outer edge. Worn-axis difference ${result.roundness.toFixed(3)} mm.`,
      ...scale,
      "Measure the displayed horizontal and vertical spans independently."
    ].join(" ")
    target.scrollIntoView({block:"nearest"})
  }, {signal})
  find("verify").addEventListener("click", () => {
    recheck()
    if (!calibration) return
    const result = verifyMonitorRing(calibration,
      [read("ring-display-x1"), read("ring-display-x2")],
      [read("ring-display-y1"), read("ring-display-y2")], read("ring-display-u"))
    if (result.refusal) {
      status.textContent = result.refusal
      return
    }
    const parts = result.axes.map(({difference, limits, repeatability}, i) =>
      `${i === 0 ? "Horizontal" : "Vertical"} ${difference.toFixed(3)} mm. ` +
      `Bound [${limits.map(n => n.toFixed(3)).join(", ")}] mm. Repeat spread ${repeatability.toFixed(3)} mm.`
    )
    status.textContent = [result.status + ".", "Worn measurement method: " + calibration.method + ".", ...parts].join(" ")
  }, {signal})
}
