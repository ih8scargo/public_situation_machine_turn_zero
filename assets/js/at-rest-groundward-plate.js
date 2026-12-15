const svgNS = "http://www.w3.org/2000/svg"
const pointText = point => `[${point.map(value => value.toFixed(6)).join(", ")}]`
const span = (from, toward) => Math.hypot(...toward.map((value, axis) => value - from[axis]))
const relations = {
  "xt-to-xt": "XT TO XT",
  "xt-toward-yt": "XT TOWARD YT / YT TOWARD XT",
  "tail": "Tail INTERPOLATIONING"
}

const svg = (name, attributes, value) => {
  const element = document.createElementNS(svgNS, name)
  for (const [key, item] of Object.entries(attributes)) element.setAttribute(key, item)
  if (value) element.textContent = value
  return element
}

export function groundwardPlot(plate) {
  const plan = point => plate.chart === "A" ? [point[0], point[2]] : [point[0], point[1]]
  const mapped = plate.paths.flatMap(path => path.points.map(plan)).concat(plate.points.map(item => plan(item.point)))
  const loom = plate.weaving?.loom
  if (loom) mapped.push(...loom.receiver.corners.map(plan))
  if (loom?.road_tail) mapped.push(plan(loom.road_tail.from), plan(loom.road_tail.point))
  if (loom?.pointer.measuring) mapped.push(plan(loom.pointer.measuring.interim_tail))
  const [cx, cy] = plan(plate.circle.center)
  const radius = plate.circle.radius
  mapped.push(...plate.receiving.corners.map(plan), [cx - radius, cy - radius], [cx + radius, cy + radius])
  const [xs, ys] = [mapped.map(p => p[0]), mapped.map(p => p[1])]
  const x0 = Math.min(...xs), x1 = Math.max(...xs), y0 = Math.min(...ys), y1 = Math.max(...ys)
  const scale = Math.min(465 / (x1 - x0), 283 / (y1 - y0))
  const xy = point => {
    const [x, y] = plan(point)
    return [280 + (x - (x0 + x1) / 2) * scale, 200 + (y - (y0 + y1) / 2) * scale]
  }
  return {xy, scale}
}

export class GroundwardPlate {
  constructor(appliance, panel, select) {
    this.appliance = appliance
    this.panel = panel
    this.select = select
    this.chart = "A"
    this.field = name => panel.querySelector(`[data-ground-plate-${name}]`)
    appliance.listen(panel, "toggle", event => {
      if (event.target !== panel) return
      if (panel.open) this.sync()
      else {
        this.packet = null
        this.illuminated = null
        this.plate = null
      }
    })
    appliance.listen(panel, "click", event => {
      const chart = event.target.closest("[data-ground-plate-chart]")?.dataset.groundPlateChart
      if (chart) {
        this.chart = chart
        this.sync()
      }
      const point = event.target.closest("[data-ground-plate-target]")?.dataset.groundPlateTarget
      if (point) this.select(point)
      const relation = event.target.closest("[data-ground-plate-measure]")?.dataset.groundPlateMeasure
      if (relation && this.plate) {
        this.illuminated = this.illuminated === relation ? null : relation
        this.illuminate()
      }
      if (event.target.closest("[data-ground-plate-close]")) {
        panel.open = false
        panel.querySelector("summary").focus({preventScroll: true})
      }
    })
  }

  open() {
    this.panel.open = true
    this.panel.querySelector("summary").focus({preventScroll: true})
    this.sync()
  }

  sync() {
    const context = this.appliance.context
    if (!this.panel.open || !context?.selected) return
    if (this.packet?.context === context && this.packet.chart === this.chart) return
    const request = this.packet = {context, chart: this.chart}
    this.field("status").textContent = "Reading the current signed Groundward sources."
    this.appliance.sendPreference("at-rest-groundward-plate", {
      chart: this.chart, source: context.selected.source
    }, ({plate, refusal}) => {
      if (!this.panel.open || this.packet !== request) return
      if (refusal || !plate) this.field("status").textContent = refusal ?? "Recover the current plate."
      else this.render(plate)
    })
  }

  render(plate) {
    this.plate = plate
    const {xy, scale} = groundwardPlot(plate)
    const image = this.field("image")
    const [cx, cy] = xy(plate.circle.center)
    const defs = svg("defs", {})
    const marker = svg("marker", {id: "groundward-pointer", viewBox: "0 0 10 10", refX: 8, refY: 5,
      markerWidth: 6, markerHeight: 6, orient: "auto"})
    marker.append(svg("path", {d: "M 0 0 L 10 5 L 0 10 Z", fill: "#f0b97b"}))
    defs.append(marker)
    const circle = svg("circle", {cx, cy, r: plate.circle.radius * scale, fill: "none",
      stroke: "#77aba4", "stroke-dasharray": "5 5"})
    const wedges = Array.from({length: plate.circle.segments}, (_, i) => {
      const a = i * 2 * Math.PI / plate.circle.segments, r = plate.circle.radius * scale
      return svg("line", {x1: cx + Math.cos(a) * r * .93, y1: cy + Math.sin(a) * r * .93,
        x2: cx + Math.cos(a) * r * 1.07, y2: cy + Math.sin(a) * r * 1.07, stroke: "#77aba4"})
    })
    const paths = plate.paths.map(path => {
      const line = svg("polyline", {points: path.points.map(point => xy(point).join(",")).join(" "),
        fill: "none", stroke: "#f0b97b", "marker-end": "url(#groundward-pointer)",
        "data-ground-plate-relation": path.id === "yt-to-xt" ? "xt-toward-yt" : path.id})
      line.append(svg("title", {}, `${path.office} · ${path.source}`))
      return line
    })
    const points = plate.points.map(item => {
      const [x, y] = xy(item.point)
      const mark = svg("g", {})
      mark.append(svg("circle", {cx: x, cy: y, r: 4, fill: "#a8ded3"}))
      mark.append(svg("text", {x: x + 7, y: y - 5, fill: "#dee9e5", "font-size": 10}, item.id))
      mark.append(svg("title", {}, `${item.office} · ${item.source}`))
      return mark
    })
    const face = svg("polygon", {points: plate.receiving.corners.map(point => xy(point).join(",")).join(" "),
      fill: "#87aaed33", stroke: "#a9c6f3"})
    face.append(svg("title", {}, `Registered receiving face · ${plate.receiving.source}`))
    const loom = plate.weaving?.loom
    const material = []
    if (loom) {
      const receiver = svg("polygon", {
        points: loom.receiver.corners.map(point => xy(point).join(",")).join(" "),
        fill: "#a8ded322", stroke: "#a8ded3", "stroke-dasharray": "4 3",
        "data-ground-plate-loom-receiver": loom.pocket
      })
      receiver.append(svg("title", {}, `Prepared receiver · ${loom.pocket} · ${loom.receiver.source}`))
      material.push(receiver)
    }
    if (loom?.road_tail) {
      const tail = svg("polyline", {
        points: [loom.road_tail.from, loom.road_tail.point].map(point => xy(point).join(",")).join(" "),
        fill: "none", stroke: "#f0b97b", "marker-end": "url(#groundward-pointer)"
      })
      tail.append(svg("title", {}, "Signed prospective Road terminal segment"))
      material.push(tail)
    }
    if (loom?.pointer.measuring) {
      const tail = loom.pointer.measuring.interim_tail
      const [x, y] = xy(tail)
      const marker = svg("circle", {cx: x, cy: y, r: 5, fill: "#a8ded3", stroke: "#fff1b9",
        "data-ground-plate-relation": "tail"})
      marker.append(svg("title", {}, "Signed /01 Pointer interim Tail"))
      material.push(marker)
    }
    if (loom?.receiving_comparison?.within_segment) {
      const [x, y] = xy(loom.receiving_comparison.incidence.point)
      const hit = svg("circle", {cx: x, cy: y, r: 5, fill: "#a8ded3", "data-ground-plate-receiver-incidence": ""})
      hit.append(svg("title", {}, "Signed Road segment meets the finite prepared receiver"))
      material.push(hit)
    }
    image.replaceChildren(defs, svg("text", {x: 16, y: 23, fill: "#dee9e5", "font-size": 13},
      plate.chart === "A" ? "World A · X/Z plan" : "View B · X/Y plan"), circle, ...wedges, face, ...paths, ...material, ...points)
    const targets = new Map(plate.paths.filter(item => this.appliance.things.has(item.target))
      .map(item => [item.target, item]))
    const controls = [...targets].map(([id, item]) => {
      const button = document.createElement("button")
      button.type = "button"
      button.dataset.groundPlateTarget = item.target
      button.textContent = this.appliance.things.get(id).label
      button.title = item.office
      return button
    })
    this.field("localities").replaceChildren(...controls)
    const offices = ["real_real", "real_pretend", "pretend_pretend"].flatMap(key => {
      const current = plate.computers[key]
      if (!current) return []
      const entry = document.createElement("p")
      const address = current.point?.source ?? current.source
      entry.textContent = [current.office, current.standing, address].filter(Boolean).join(" · ")
      return [entry]
    })
    const plan = document.createElement("a")
    plan.href = plate.filed_plan
    plan.target = "_blank"
    plan.rel = "noopener"
    plan.textContent = "Bill’s filed RE-STEPPING plan and Camera"
    const weaving = document.createElement("a")
    weaving.href = plate.weaving_source
    weaving.target = "_blank"
    weaving.rel = "noopener"
    weaving.textContent = "Weaving and RE-SOUNDING source"
    const detail = document.createElement("p")
    const file = plate.weaving?.accepted
    const acquired = plate.weaving?.acquired
    detail.textContent = file
      ? `File File · ${file.file.label ?? file.file.id} · ${file.entries.length} accepted occurrence addresses`
      : "Elect a File File through the native writer to read its accepted occurrence addresses."
    const occurrences = document.createElement("details")
    if (file) {
      occurrences.dataset.groundPlateOccurrences = ""
      occurrences.open = this.field("occurrences")?.open ?? false
      const summary = document.createElement("summary")
      summary.textContent = "File File source and accepted addresses"
      const custody = document.createElement("p")
      custody.textContent = [file.file.source, file.file.revision, file.authoredRevision].filter(Boolean).join(" · ")
      const addresses = document.createElement("ol")
      addresses.append(...file.entries.map(entry => {
        const item = document.createElement("li")
        item.textContent = `${entry.address} · ${entry.identity}`
        return item
      }))
      occurrences.append(summary, custody, addresses)
    }
    const loomDetail = document.createElement("p")
    if (loom) {
      loomDetail.dataset.groundPlateLoom = loom.pocket
      loomDetail.textContent = [
        loom.pocket, `Predecessor TURN ${loom.predecessor}`,
        `View ${loom.receiver.chart} prepared receiver`,
        loom.road?.interval && `Signed Road interval ${loom.road.interval.join(" → ")}`,
        loom.receiving_comparison && (loom.receiving_comparison.within_segment
          ? "Signed Road segment meets the finite prepared receiver."
          : "Signed Road segment has no finite receiver hit within its bounds."),
        loom.pointer.status,
        "Fitted File wall crossing and Segment PINNING await qualification."
      ].filter(Boolean).join(" · ")
    }
    const cup = document.createElement("p")
    cup.textContent = plate.resounding.standing
    const step = document.createElement("p")
    const prepared = plate.prepared_step
    if (prepared) {
      step.dataset.groundPlatePreparedStep = ""
      const vectors = prepared.order.map((half, index) => {
        const from = prepared.points[index]
        const toward = prepared.points[index + 1]
        const vector = toward.map((value, axis) => value - from[axis])
        return `${half.office} ${pointText(vector)} · ${half.source}`
      })
      step.textContent = `Prepared Projectioning STEP · View ${prepared.chart} · ${prepared.points.map(pointText).join(" → ")} · ${vectors.join(" → ")} · Developed ${prepared.developed.toFixed(9)} · chord ${prepared.chord.toFixed(9)} source extents · Fitted receiver YELLOW.`
    }
    const receipt = document.createElement("p")
    if (acquired) receipt.textContent = `Acquired TURN ${acquired.turn} · ${acquired.material}`
    const measureControls = document.createElement("div")
    measureControls.className = "at-rest-theatre-controls"
    measureControls.setAttribute("role", "group")
    measureControls.setAttribute("aria-label", "Illuminate signed extent comparisons")
    for (const [key, name] of Object.entries(relations)) {
      const button = document.createElement("button")
      button.type = "button"
      button.dataset.groundPlateMeasure = key
      button.textContent = name
      measureControls.append(button)
    }
    const current = document.createElement("p")
    current.dataset.groundPlateCurrentMeasure = ""
    current.setAttribute("role", "status")
    const reservation = document.createElement("p")
    const road = loom?.road
    reservation.textContent = Number.isFinite(road?.developed)
      ? `Available Road reservation · ${road.developed.toFixed(9)} developed extents · ${road.interval.join(" → ")} · ${road.registration}.`
      : "Road reservation awaits an elected prepared File and Pocketing."
    const fashioned = document.createElement("p")
    fashioned.textContent = acquired ?
      `Fashioned extent is unmeasured for the acquired TURN ${acquired.turn} receipt.` :
      "Furnished draft and prepared Tail stand for Regarding. No fashioned extent is acquired."
    const finite = document.createElement("p")
    const incidence = plate.weaving?.optics?.finite_glass?.incidence
    if (incidence && !incidence.inside) finite.textContent = "The filed Ray lies outside finite Glass stock."
    this.field("offices").replaceChildren(measureControls, current, reservation, fashioned, ...offices, ...(prepared ? [step] : []), detail, ...(file ? [occurrences] : []),
      ...(loom ? [loomDetail] : []), ...(acquired ? [receipt] : []),
      ...(incidence && !incidence.inside ? [finite] : []), cup, plan, " · ", weaving)
    this.field("details").textContent = JSON.stringify(plate, null, 2)
    this.field("status").textContent = `View ${plate.chart} · ${plate.circle.title} · ${plate.calibration.stations.join(" → ")}`
    this.illuminate()
  }

  illuminate() {
    const {chart, paths, weaving, calibration} = this.plate
    const elected = this.illuminated
    for (const button of this.panel.querySelectorAll("[data-ground-plate-measure]"))
      button.setAttribute("aria-pressed", String(button.dataset.groundPlateMeasure === elected))
    for (const mark of this.panel.querySelectorAll("[data-ground-plate-relation]")) {
      const active = mark.dataset.groundPlateRelation === elected
      mark.setAttribute("stroke-width", active ? "4" : "1")
      if (active) mark.setAttribute("data-illuminated", "")
      else mark.removeAttribute("data-illuminated")
    }
    const output = this.field("current-measure")
    if (elected === "tail") {
      const loom = weaving?.loom
      const tail = loom?.pointer.measuring
      output.textContent = tail
        ? `View ${chart} · ${loom.pocket} · prepared Pointer from ${pointText(tail.head)} to interim Tail ${pointText(tail.interim_tail)}. Projected ${tail.projected.toFixed(9)} extents · reserved ${tail.reserved.toFixed(9)} developed extents · interval ${tail.interval.join(" → ")} · ${tail.source}. Separate Tail interpolation extent and fitted PINNING receiver remain open.`
        : `View ${chart} · Tail INTERPOLATIONING unavailable for ${loom?.pocket ?? "the current Standing"}. ${loom?.pointer.status ?? "Elect a prepared signed File and Pocketing."} ${calibration.source}.`
    } else if (elected) {
      const ids = elected === "xt-to-xt" ? [elected] : [elected, "yt-to-xt"]
      output.textContent = paths.filter(path => ids.includes(path.id)).map(path => {
        const [from, toward] = path.points
        return `${path.office} · View ${chart} · ${pointText(from)} → ${pointText(toward)} · ${span(from, toward).toFixed(9)} spatial extents · ${path.source}.`
      }).join(" ") + " These are registered comparisons. Their fitted extent partition remains open."
    } else {
      output.textContent = "Elect a signed comparison to illuminate its endpoints and read its extent."
    }
  }
}
