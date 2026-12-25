const number = value => Number(value.toFixed(9)).toString()
const point = vector => "(" + vector.map(number).join(", ") + ")"
const ordered = values => values.join(" → ")

function faceRead(frame) {
  return [
    "Origin " + point(frame.origin) + " · right / up / out " + frame.basis.map(point).join(" / "),
    "Ordered face " + ordered(frame.corners.map(point))
  ]
}

function renderCells(root, data, chart) {
  for (const cell of data.cells) {
    const node = root.querySelector('[data-framing-cell="' + cell.turn + '"]')
    node.dataset.phase = cell.phase
    node.dataset.chart = chart
    node.querySelector("summary").textContent = "TURN " + cell.turn + " · " + cell.phase
    const frame = cell.frame?.[chart]
    node.querySelector("[data-framing-regard]").disabled = !frame
    const course = cell.course?.[chart]
    const geometry = cell.geometry?.[chart]
    const successive = cell.successive_pin_tail?.charts[chart]
    const budget = cell.isolated_budget
    const continuity = cell.continuity
    const halves = continuity?.lines.map(line => {
      const signed = line.charts[chart]
      return line.office + " · " + line.source + " · " + point(signed.from) + " → " +
        point(signed.toward) + " · displacement " + point(signed.displacement) +
        " · inverse " + signed.inverse_residual.toExponential(2)
    })
    node.querySelector("pre").textContent = [
      typeof cell.source === "string" ? cell.source : "Matching owner-local authored File and prepared receiver",
      ...(frame ? faceRead(frame) : []),
      ...(cell.holding ? ["Holding " + cell.holding] : []),
      ...(cell.term ? ["TERM " + cell.term + " · File " + (cell.file?.id ?? "held") +
        " · File revision " + (cell.file?.revision ?? "held") + " · folder " + (cell.folder ?? "held")] : []),
      ...(cell.pocket && !cell.receipt ? ["Prepared receiver " + cell.pocket + " / " + cell.address] : []),
      ...(cell.receipt ? ["Receipt " + cell.receipt + " · " + cell.material + " · " + cell.pocket + " / " + cell.address,
        "Predecessor " + (cell.predecessor?.turn ?? 0) + " · " + (cell.predecessor?.revision ?? "originating") +
        " · " + (cell.predecessor_link ?? "originating"),
        "Ordinary occurrence " + (cell.event?.occasion ?? "unavailable") +
        " · election " + (cell.election?.election ?? "unavailable") +
        " · frame " + (cell.election?.frame ?? "unavailable")] : []),
      ...(course ? ["Retained Road FROM " + point(course.from) + " TOWARD " + point(course.toward),
        "Signed difference " + point(course.displacement) + " · chord " + number(course.chord),
        "Directed unit basis " + (course.direction ? point(course.direction) : "held at zero extent"),
        "Ordered Road " + ordered(course.ordered_road.map(point))] : []),
      ...(cell.road ? ["Road " + cell.road.registration + " · interval " + cell.road.interval +
        " · developed " + cell.road.developed] : []),
      ...(geometry ? [
        "Head " + (geometry.head ? point(geometry.head) : "unavailable") +
          " · Tail " + (geometry.tail ? point(geometry.tail) : "unavailable") +
          " · PIN " + (geometry.pin ? point(geometry.pin) : "unavailable"),
        "Inherited FROM · " + (geometry.inherited_from ? point(geometry.inherited_from) : "source held or originating"),
        "Filed Seat " + (geometry.seat ? point(geometry.seat) : "unavailable") +
          " · filed Return " + (geometry.return ? point(geometry.return) : "unavailable"),
        "Ordered section " + geometry.section.map(path => ordered(path.map(point))).join(" / "),
        "Ordered marks " + cell.marks.map(mark => mark.address + " · " + mark.identity).join(" / ")
      ] : []),
      ...(successive ? ["Successive PIN → TAIL · preceding TERM " + cell.successive_pin_tail.previous_term,
        "FROM " + point(successive.from) + " TOWARD " + point(successive.toward) +
          " · displacement " + point(successive.displacement) +
          " · direction " + (successive.direction ? point(successive.direction) : "unavailable at zero displacement")] :
        geometry ? ["Successive same-source PIN → TAIL join held for this frame."] : []),
      ...(cell.departure_frame ? ["Course departure plane · precedingPlane", ...faceRead(cell.departure_frame[chart])] : []),
      ...(continuity ? [continuity.phase, ...halves, continuity.first_missing] : []),
      ...(Number.isInteger(budget?.remaining) ? ["Isolated computational budget " +
        (budget.remaining + budget.issued) + " → " + budget.remaining] : []),
      ...(cell.budget ? ["Physical Stringing and Chaining · " + (cell.budget.holds?.stringing ?? "held")] : [])
    ].join("\n")
  }
}

function draw(canvas, from, toward) {
  const ink = canvas.getContext("2d")
  if (!ink) return
  const flat = ([x,y,z]) => [x + .44*z, -y - .22*z]
  const box = [from,toward].flatMap(frame => [frame.origin, ...frame.corners]).map(flat)
  const ranges = [0,1].map(axis => [Math.min(...box.map(p => p[axis])), Math.max(...box.map(p => p[axis]))])
  const zoom = Math.min((canvas.width-124)/Math.max(1,ranges[0][1]-ranges[0][0]),
    (canvas.height-113)/Math.max(1,ranges[1][1]-ranges[1][0]))
  const project = p => flat(p).map((n,i) => (i ? canvas.height : canvas.width)/2 + zoom*(n-(ranges[i][0]+ranges[i][1])/2))
  ink.fillStyle = "#101e2a"
  ink.fillRect(0,0,canvas.width,canvas.height)
  const colors = ["#85d9c4","#ffca81"]
  for (const [i,frame] of [from,toward].entries()) {
    const color = colors[i]
    ink.lineWidth = 2
    ink.strokeStyle = ink.fillStyle = color
    ink.beginPath()
    frame.corners.forEach((corner,j) => ink[j ? "lineTo" : "moveTo"](...project(corner)))
    ink.closePath()
    ink.stroke()
    const origin = project(frame.origin)
    for (const [j,axis] of frame.basis.entries()) {
      const label = ["right","up","out"][j]
      const end = project(frame.origin.map((v,k) => v + axis[k]*.65))
      ink.beginPath()
      ink.moveTo(...origin)
      ink.lineTo(...end)
      ink.stroke()
      ink.font = "13px system-ui"
      ink.fillText(label,end[0]+3,end[1]+4)
    }
    ink.font = "15px system-ui"
    ink.fillText(i ? "Approaching Framing 2" : "Here Framing 1", 18 + i*195, canvas.height-18)
  }
}

export function renderRestepFraming(root, data, chart) {
  const {current, approaching, fold, story} = data
  const reference = data.datums[chart]
  const now = root.querySelector("[data-framing-current]")
  now.dataset.chart = chart
  now.dataset.turn = String(data.turn)
  now.dataset.phase = current.phase
  now.textContent = [
    data.scope + " · chart " + chart + " · discrete TURN " + data.turn,
    "Current · " + current.phase + " · " + current.source,
    ...(current.frame ? faceRead(current.frame[chart]) : []),
    ...(current.receipt ? ["Filed TERM " + current.receipt.term + " · File " + current.receipt.file.id +
      " · Grounding Folder " + current.receipt.folder + " · material " + current.receipt.material +
      " · " + current.receipt.pocket + " / " + current.receipt.address,
    "Verified predecessor TURN " + current.succession.preceding + " · TERM " +
      (current.succession.predecessor?.revision ?? "originating") + " · receipt retained.",
    ...(current.succession.frame ? ["Retained predecessor frame", ...faceRead(current.succession.frame[chart])] : []),
    ...(current.succession.departure_frame ? ["Current course departure plane · precedingPlane", ...faceRead(current.succession.departure_frame[chart])] : [])] : ["No acquired material receipt in this read."]),
    ...(current.cob ? [current.cob.traversaling + " · " + current.cob.furnishing,
      ...(current.cob.course ? ["Retained COB FROM " + point(current.cob.course[chart].from) +
        " TOWARD " + point(current.cob.course[chart].toward)] : []),
      "Stringing · " + (current.cob.stringing.scope ?? "source held") + " · extent " + (current.cob.stringing.extent ?? "held"),
      "Chaining · " + (current.cob.chaining.source ?? "source held") + " · " +
        (current.cob.chaining.road?.registration ?? "ordered reservation held")
    ] : []),
    "Approaching after TURN " + approaching.after_turn + " · " + approaching.phase + " · " + approaching.source,
    ...(approaching.frame ? ["Proposed TERM " + approaching.term + " · " + approaching.pocket + " / " + approaching.address,
      ...faceRead(approaching.frame[chart])] : []),
    data.next_rule,
    "Fixed Seat " + point(reference.seat) + " · Groundward " + point(reference.groundward) +
      " · HERE " + point(reference.here) + " · Eye " + point(reference.eye),
    "Structural Table " + point(reference.structural) + " · finished Table " + point(reference.finished) +
      " · signed difference " + point(reference.finished_offset),
    "One B68 sample " + point(reference.sample) + " · structural offset " + point(reference.sample_offset) +
      " · chart inverse residual " + reference.inverse.toExponential(2)
  ].join("\n")
  renderCells(root, data, chart)
  root.querySelector("[data-framing-fold]").textContent = [
    fold.phase + " · " + fold.source,
    ...fold.legs.map(leg => leg.extent.toFixed(2) + " " + leg.office + " · signed endpoints and direction held"),
    "Appointed developed FOLD " + fold.developed.toFixed(2) + " · actual chord unbound.",
    "Conditional endpoint chord · perpendicular " + number(fold.comparison_chords.perpendicular) +
      " · same direction " + number(fold.comparison_chords.same_way) + " · opposed " + number(fold.comparison_chords.opposed),
    "Reciprocal order · UP then OUT in reverse. Actual joint settings and reverse FOLD require the same source.",
    fold.refusal, fold.pinching
  ].join("\n")
  draw(root.querySelector("[data-framing-story]"),story.from[chart],story.toward[chart])
  root.querySelector("[data-framing-archived]").textContent = [
    "Historical PRETEND source · " + story.source + " · revision " + story.revision,
    ...faceRead(story.from[chart]), ...faceRead(story.toward[chart]),
    "In source frame · signed rotation " + story.transition.angle + "° about " + point(story.transition.axis) +
      " · translation " + point(story.transition.displacement),
    "Chart " + chart + " vectors · axis " + point(story.charts[chart].axis) +
      " · translation " + point(story.charts[chart].displacement),
    "Independent archived Framing comparison. Current owner-local succession keeps its own qualification."
  ].join("\n")
}
