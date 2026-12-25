const format = value => Number(value.toFixed(6)).toString()
const point = vector => "(" + vector.map(format).join(", ") + ")"

export function mountFiveBend(glass, field, on, chart, paint) {
  const model = glass.bend
  const candidate = field("bend-candidate")
  const here = field("bend-here")
  const across = field("bend-across")
  const lock = field("bend-lock")
  const release = field("bend-release")
  const arm = field("course")
  const segment = field("course-segment")
  const glyph = field("glyph")
  const glyphCheck = field("glyph-check")
  let locked = null
  let ready = false
  let chosenCell = ""

  for (const source of model.candidates) candidate.add(new Option(source.label, source.id))
  for (const select of [here, across]) {
    for (const length of model.lengths) select.add(new Option(format(length) + " EX-TENT", length))
    select.value = String(model.allocation)
  }

  for (const control of [candidate, here, across, glyph, glyphCheck]) on(control, "change", paint)
  on(arm, "change", () => { chosenCell = ""; paint() })
  on(segment, "change", () => { chosenCell = segment.value; paint() })
  on(field("glyph-preview"), "click", () => { ready = true; paint() })
  on(field("glyph-return"), "click", () => { ready = false; paint(); field("glyph-preview").focus() })
  on(lock, "click", () => {
    const proposed = model.candidates.find(point => point.id === candidate.value)
    if (!proposed?.hit?.inside || !proposed.section_hit.inside || proposed.hit.parameter <= 0) return
    locked = proposed
    paint()
    here.focus()
  })
  on(release, "click", () => {
    locked = null
    here.value = across.value = String(model.allocation)
    paint()
    lock.focus()
  })

  function trial() {
    const proposed = locked ?? model.candidates.find(point => point.id === candidate.value)
    return {
      proposed,
      here: proposed.here.find(option => option.extent === Number(here.value)),
      across: proposed.across.find(option => option.extent === Number(across.value)),
      locked: Boolean(locked)
    }
  }

  const names = {
    light: "Filed Light · opaque Monitor stop",
    filed_eye: "Filed Eye · finite Glass miss",
    aimed: "Separately aimed PRETEND Ray · finite Glass comparison"
  }
  const glyphs = {
    O: "LETTER O · Head Registrationing at U13 height. Native same-occurrence O center and height relation held.",
    0: "NUMERAL 0 · interim Head standing UP · I11/I26. Its same-occurrence U13 height relation is held.",
    "+": "PLUS · interim interim Tail locality over the aperture. Actual ring, signed center and finite opening held.",
    I: "LETTER I · interim interim Tail · I16/I27 · DOWN, then lay. Same-occurrence aperture and support held."
  }

  return {
    reset() {
      locked = null
      ready = false
      glyphCheck.value = "nominal"
      field("bend-panel").open = false
      field("glyph-panel").open = false
      here.value = across.value = String(model.allocation)
      arm.value = "light"
      chosenCell = ""
    },
    geometry() {
      const rows = glass.courses[arm.value]
      const selected = rows.find((row, index) => String(index) === chosenCell)
      return {bendTrial: trial(), focused: selected && [selected.from, selected.toward], arm: arm.value}
    },
    render(reverse) {
      const side = chart.value
      const {proposed, here: fromHalf, across: towardHalf, locked: elected} = trial()
      candidate.disabled = lock.disabled = elected
      here.disabled = across.disabled = release.disabled = !elected
      field("bend-point").textContent =
        (elected ? "PRETEND FIVE locked " : "Ready · proposed FIVE ") + point(proposed.signed[side].pivot) +
        " · chart " + side + " · translated filed Eye origin " + point(proposed.signed[side].origin) +
        " · signed offset " + point(proposed.signed[side].offset) +
        " · finite Glass entrance " + point(proposed.signed[side].entrance) + " at t=" +
        format(proposed.hit.parameter) + " · model section depth " + format(model.section_depth) + " · " + model.angle + "° right in the local comparison · " + model.frame
      const half = (name, selected) => name + " " + format(selected.extent) + " EX-TENT " +
        point(selected.signed[side]) + (selected.inside ? " · inside finite face envelope" : " · refused outside finite Glass face")
      const turn = proposed.signed[side]
      field("bend-lengths").textContent =
        half("HERE", fromHalf) + " · " + half("OVER ACROSS", towardHalf) +
        " · developed " + format(fromHalf.extent + towardHalf.extent) + " EX-TENTS · nominal ONE (½ + ½)" +
        " · signed " + (reverse ? "reverse " : "forward ") +
        point(reverse ? turn.outgoing.map(n => -n) : turn.incoming) + " → " +
        point(reverse ? turn.incoming.map(n => -n) : turn.outgoing) +
        " · modeled interior-section comparison · physical Glass passage held. " + model.source_hold

      const rows = glass.courses[arm.value].map((row, index) => ({row, index}))
      if (reverse) rows.reverse()
      const ordered = [new Option("Whole course", ""), ...rows.map(({row, index}) =>
        new Option(row.address ?? "Outside EIGHT", index))]
      if (ordered.length !== segment.options.length ||
          ordered.some((option, i) => option.text !== segment.options[i]?.text || option.value !== segment.options[i]?.value)) {
        segment.replaceChildren(...ordered)
      }
      segment.value = chosenCell
      field("course-status").textContent = names[arm.value] + " · occupancy unassessed · support and passage held."
      field("cells").replaceChildren(...rows.map(({row, index}) => {
        const item = document.createElement("li")
        const points = reverse ? row.signed[side].toReversed() : row.signed[side]
        const exit = reverse ? row.entry : row.exit
        item.textContent = (row.address ?? "Outside EIGHT") + " · " + points.map(point).join(" → ") +
          " · " + format(row.extent) + " EX-TENTS · " +
          (exit ? exit.id + " · " + exit.interface : "endpoint or edge/corner; no selected directed face")
        if (String(index) === chosenCell) item.setAttribute("aria-current", "step")
        return item
      }))
      const marks = glass.glyphs
      const mark = marks.charts[side]
      const check = glyphCheck.value
      const markTrial = mark[check] ?? mark.nominal
      let geometry = ""
      if (ready) {
        geometry = ({
          O: () => " · O " + point(check === "raised" ? mark.raised_o : mark.letter_o) +
            " · 0 " + point(mark.numeral) + " · U13 " + point(mark.datum) + " · height residual " +
            format(check === "raised" ? mark.height_miss : mark.common_height) +
            (check === "raised" ? " · height refused" : " · bounded PRETEND height agrees"),
          0: () => " · Head 0 " + point(mark.numeral) + " · U13 " + point(mark.datum) +
            " · signed UP " + point(mark.up) + " · bounded PRETEND",
          "+": () => " · PRETEND opening " + point(mark.aperture) + " · radius " + format(marks.radius) +
            " · signed U13-derived basis " + mark.aperture_basis.map(point).join(" / "),
          I: () => " · " + markTrial.points.map(point).join(" → ") + " · cut t=" + format(markTrial.fraction) +
            (!markTrial.down ? " · refused · UP reverses the DOWN order"
              : !markTrial.inside ? " · refused · outside the finite PRETEND opening"
                : " · PRETEND opening hit and " + format(markTrial.lay) + " lay") +
            " · native Near/Far " + marks.native_openings.join(" / ")
        })[glyph.value]() + " · chart " + side + " · " + marks.source
      }
      field("glyph-reading").textContent =
        (ready ? "Deliberate PRETEND preview · " : "Ready for Human selection · ") + glyphs[glyph.value] + geometry +
        " · U / U13 retains its receiving office. TURN and material remain unchanged."
    }
  }
}
