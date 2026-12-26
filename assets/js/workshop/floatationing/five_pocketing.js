const point = vector => '(' + vector.map(value => Number(value.toFixed(6))).join(', ') + ')'

export function mountFivePocketing(data, get, on, request, chart) {
  const field = name => get("five-pocketing-" + name)
  const squares = [...field("diagram").querySelectorAll("[data-five-square]")]
  const chartName = () => chart.value === "B" ? "B" : "A"
  const model = () => data.quadrangling[chartName()].conjoint.five_pocketing
  const arms = ["here", "across"].map(field)
  const candidate = field("point")
  const lengths = () => arms.map(input => Number(input.value))
  const owner = field("owner")
  const twist = field("twist")
  const twistReading = field("twist-reading")
  let lock = null
  let own = null
  let generation = 0

  for (const arm of arms) {
    for (const length of model().allowed_lengths) arm.add(new Option(String(length), length))
    arm.value = "0.375"
    on(arm, "change", updateComparison)
  }

  function renderGeometry() {
    const {panes, squares: records, region, source} = model()
    const selected = records.find(square => square.id === field("square").value) ?? records[0]
    const direction = selected.office === "INLET" ? [selected.id, selected.paired] : [selected.paired, selected.id]
    for (const button of squares) {
      button.setAttribute("aria-pressed", String(button.dataset.fiveSquare === selected.id))
    }
    field("diagram").dataset.view = field("view").value
    field("reading").textContent = selected.pane + " " + selected.office + " · " +
      direction.join(" → ") + " · " + selected.status + " · " + region.office
    const boundaries = panes.map(pane => pane.name + " " + pane.boundary.map(point).join(" → "))
    field("source").textContent = source + " · " + selected.source + " · " +
      selected.corners.map(point).join(" → ") + " · signed U/V/normal " +
      selected.basis.map(point).join(" / ") + " · " +
      (field("view").value === "section" ? boundaries.join(" | ") + " · " : "") +
      "CENTER " + point(region.center) + " · " + region.center_source +
      " · dimensionless PRETEND · physical spacing, incidence, elevation datum and output held." +
      " Prior FOUR offices, Screen vertices and in-Glass HALFs retain separate sources."
  }

  function updateComparison() {
    generation++
    candidate.disabled = Boolean(lock)
    field("lock").disabled = Boolean(lock)
    for (const arm of arms) arm.disabled = !lock
    field("comparison").textContent = lock ?
      "PRETEND lock " + point(model().points[lock]) + " · CENTER " + point(model().region.center) +
      " · HERE " + lengths()[0] + " / OVER ACROSS " + lengths()[1] +
      " · dimensionless · old in-Glass HALFs retain their separate source" :
      "Ready for an election. CENTER " + point(model().region.center)
    if (own) renderOwner(own, false)
    if (field("preview")) field("preview").disabled = !own || !lock
    if (twist) twist.disabled = !own || lock !== "center"
    if (twistReading) twistReading.textContent = ""
  }

  function renderOwner(read, preview) {
    if (!owner) return
    if (!read) {
      owner.textContent = ""
      return
    }
    if (!read.footprint) {
      owner.textContent = read.first_missing || "Current own source held."
      return
    }
    owner.textContent =
      (preview ? "PRETEND elected · " : "Ready · ") +
      "one COB reference " + point(read.cob.anchor) + " within the signed planar boundary of " +
      read.pocket.id + " · first locative receipt " + read.pocket.occasion +
      " · boundary " + read.footprint.signed_ordered_boundary.map(point).join(" → ") +
      " · margin " + point(read.footprint.margin) + " · inverse " + point(read.footprint.inverse) +
      " · Seat " + point(read.seat.point) + " · " + read.phase + " · TURN " + read.turn +
      (read.b58 ? " · B58 " + read.b58.receipt + " · Screen CENTER " + point(read.b58.center) : " · B58 held") +
      (read.b58?.material_point && read.b58?.material_datum ?
        " · original signed point " + point(read.b58.material_point) +
        " · datum " + read.b58.material_datum.reference.slice(0,12) +
        " · normal " + point(read.b58.material_datum.normal) : "") +
      (read.file?.revision ? " · File revision " + read.file.revision : " · File revision held") +
      (preview ? " · planar trial " + point(read.within.from) + " → " + point(read.within.toward) +
        " · signed return " + point(read.within.inverse) + " · margin " + point(read.within.margin) +
        " · FIVE endpoints " + point(read.comparison.here) + " / " + point(read.comparison.across) : "") +
      " · COB envelope, material contact and FIVE-to-Seat transform held. " + read.first_missing
  }

  function ask(election) {
    if (election !== "regard" && (!lock || !own)) return
    if (twistReading) twistReading.textContent = ""
    const current = ++generation
    const [here, across] = lengths()
    const binding = own?.binding
    request({
      ...data.access, action: "five-pocketing", election, chart: chartName(),
      revision: data.digest, visibility: "own", binding, point: lock, here, across
    }, ({five_pocketing: reply} = {}) => {
      if (current !== generation || !reply) return
      own = reply.status === "ready" || reply.status === "preview" ? reply : null
      field("preview").disabled = !own || !lock
      if (twist) twist.disabled = !own || lock !== "center"
      renderOwner(reply, reply.status === "preview")
      if (twistReading && reply.twist) {
        const read = reply.twist
        twistReading.textContent = read.status === "pretend" ?
          "PRETEND 180° · CENTER " + point(read.center) + " · axis " + point(read.axis) +
          " · ordered opposed FOUR " + read.opposed_four.map(point).join(" → ") +
          " · Seat → CENTER " + point(read.seat_to_center) + " modeled EX-TENTS" +
          " · inverse residual " + read.inverse_error.toExponential(3) +
          " · source " + read.source_revision + " · material attachment held." : read.reason
      }
    })
  }

  function reset() {
    generation++
    own = null
    lock = null
    candidate.value = "center"
    for (const arm of arms) arm.value = "0.375"
    renderOwner(null)
    updateComparison()
  }

  on(field("view"), "change", renderGeometry)
  on(field("square"), "change", renderGeometry)
  for (const button of squares) on(button, "click", () => {
    field("square").value = button.dataset.fiveSquare
    renderGeometry()
  })
  on(field("lock"), "click", () => {
    lock = candidate.value || "center"
    updateComparison()
  })
  on(field("decline"), "click", reset)
  if (data.access && owner) {
    on(field("regard"), "click", () => ask("regard"))
    on(field("preview"), "click", () => ask("preview"))
    if (twist) on(twist, "click", () => ask("twist"))
  }

  renderGeometry()
  updateComparison()
  return {
    reset,
    changeChart() {
      generation++
      own = null
      renderOwner(null)
      renderGeometry()
      updateComparison()
    }
  }
}
