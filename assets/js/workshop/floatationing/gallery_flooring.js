const number = value => Number(value.toFixed(6))
const point = values => "(" + values.map(number).join(", ") + ")"
const points = list => list.map(point).join(" → ")

const stages = ["Whole Gallery", "ROOMING", "Pocketing", "Line"]
const statuses = {
  source_held: "Recover your own current Flooring ZERO ROOMING and authorized source.",
  line_held: "Own acquired Road held · recover the exact current acquired Line.",
  placement_held: "Placementing held · recover the current Line and revision or supply bounded text."
}

export function mountGalleryFlooring(data, get, on, request, camera) {
  const gallery = data.gallery_flooring
  const field = name => get("gallery-" + name)
  const level = field("level"), room = field("room"), chart = field("chart")
  const text = field("text")
  let depth = 0, sequence = 0, authorized = null, answer = ""

  function clear() {
    sequence++
    authorized = null
    answer = ""
    if (text) text.value = ""
  }

  function revise() {
    clear()
    camera.paint()
  }

  for (const control of [level, room, chart]) on(control, "change", revise)
  on(field("up"), "click", () => {
    level.selectedIndex += 1
    revise()
  })
  on(field("down"), "click", () => {
    level.selectedIndex -= 1
    revise()
  })
  on(field("inward"), "click", () => {
    depth++
    revise()
  })
  on(field("outward"), "click", () => {
    depth--
    revise()
  })
  on(field("leave"), "click", () => {
    clear()
    camera.leave()
  })

  function own(election) {
    const id = ++sequence
    answer = "Reading your current authorized source…"
    camera.paint()
    request({...data.access, action: "gallery-flooring", revision: data.digest,
      level: Number(level.value), room: gallery.rooms[Number(room.value)].id, chart: chart.value,
      kind: field("kind").value, visibility: "own", election, binding: authorized?.binding,
      placement_revision: authorized?.placement_revision, text: text.value},
    ({gallery: response} = {}) => {
      if (id !== sequence) return
      if (response?.status === "ok") {
        authorized = response
        const term = response.term ? "elected TERM" : "TERM held"
        answer = response.door + " · own " + response.pocket + " · TURN " + response.turn +
          " · " + term + " · " + response.line.office + " · " + response.line.source +
          " · revision " + response.line.revision + " · chart " + chart.value +
          " · " + points(response.line.signed) + " · " + response.conditioning
        if (election === "place") text.value = ""
      } else {
        authorized = null
        answer = statuses[response?.status] ?? statuses.source_held
      }
      camera.paint()
    })
  }

  if (text) {
    on(field("kind"), "change", revise)
    on(field("authorize"), "click", () => own("read"))
    on(field("place"), "click", () => own("place"))
    on(field("inquire"), "click", () => own("inquire"))
    on(field("decline"), "click", () => { text.value = ""; text.focus() })
  }

  function selected() {
    const floor = gallery.levels[Number(level.value)]
    const ordinal = Number(room.value)
    return {floor, rooming: gallery.rooms[ordinal], address: floor.addresses[ordinal]}
  }

  return {
    enter() {
      level.value = "0"
      room.value = "0"
      chart.value = "A"
      depth = 0
      clear()
    },
    frame() {
      const current = selected()
      return {plan: gallery.floor, seat: gallery.seat, room: current.rooming,
        station: current.address.charts?.A, depth}
    },
    render(active) {
      field("panel").hidden = !active
      if (!active) return
      const {floor, rooming, address} = selected()
      const side = chart.value
      const frame = gallery.fixed[side]
      const station = address.charts?.[side]
      field("up").disabled = floor.level === gallery.levels.length - 1
      field("down").disabled = floor.level === 0
      field("inward").disabled = !station || depth === stages.length - 1
      field("outward").disabled = depth === 0
      field("reading").textContent = floor.id + " · " + floor.status + " · " + stages[depth] +
        " · " + rooming.id + " · chart " + side + (station ? " · helical station " + address.station
          : " · unopened · no filed station for this ordinal") +
        " · own HERE and TURN retained"
      field("source").textContent =
        gallery.flooring_source + " · world Flooring transform held · fixed Seat " + point(frame.seat) +
        " · survey origin " + point(frame.origin) + " · helical pitch " + point(gallery.pitch[side]) +
        (station ? " · separate helical point " + point(station) + " · inverse " + point(address.charts.A) : "") +
        (depth && station ? " · " + rooming.threshold_source + " · " + point(rooming.charts[side].threshold) +
          " · " + rooming.floor_source + " · " + points(rooming.charts[side].floor) : "") +
        (depth >= 2 ? " · Pocketing requires its own authorized occurrence." : "") +
        " · installed Framing→Flooring, Horse Stanchion correspondence and occupied passage held."
      if (text) {
        field("own").hidden = depth !== 3 || !station
        field("authorize").disabled = floor.level !== 0 || !station
        field("authority").textContent = answer || (floor.level === 0
          ? "Elect a current owner-local Line read." : "Own Line correspondence is held on this prepared Flooring.")
        field("quill").hidden = !authorized
        field("inquire").disabled = !authorized?.placement
        field("question").textContent = authorized?.question ?? ""
        field("placement").textContent = authorized?.placement
          ? "Own HERE · PRETEND placement revision " + authorized.placement.revision + " · " + authorized.placement.text
          : ""
      }
    }
  }
}
