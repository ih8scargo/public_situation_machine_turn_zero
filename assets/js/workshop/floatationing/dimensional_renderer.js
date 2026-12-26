import {add, dot, far, near, projection, scale, sectionDistance, subtract, unit} from "./renderer.js"

import {surfaceHits} from "./inspection.js"

const outline = points => [...points, points[0]]

function clip(points, plane, closed = true) {
  if (!plane || points.length < 2) return points
  const retained = []
  const count = closed ? points.length : points.length - 1
  for (let index = 0; index < count; index++) {
    const a = points[index], b = points[(index + 1) % points.length]
    const da = sectionDistance(a, plane), db = sectionDistance(b, plane)
    if (da <= 0) retained.push(a)
    if ((da > 0) !== (db > 0)) retained.push(add(a, scale(subtract(b, a), da / (da - db))))
  }
  if (!closed && sectionDistance(points.at(-1), plane) <= 0) retained.push(points.at(-1))
  return retained
}

function boxFaces([[x,y,z],[X,Y,Z]]) {
  const v = [[x,y,z],[X,y,z],[X,Y,z],[x,Y,z],[x,y,Z],[X,y,Z],[X,Y,Z],[x,Y,Z]]
  return [[0,1,2,3],[4,5,6,7],[0,1,5,4],[3,2,6,7],[0,3,7,4],[1,2,6,5]]
    .map(face => face.map(index => v[index]))
}

const stockFill = {
  "cb:table": "#9d6746",
  "cb:pivot-three": "#548e86",
  "cb:glass": "#558a9955"
}

export function dimensionalRenderer(canvas) {
  const ctx = canvas.getContext("2d")
  if (!ctx) throw new Error("Dimensional canvas unavailable")
  return {
    draw(world, state) {
      const width = canvas.clientWidth, height = canvas.clientHeight
      const camera = {...state.camera, aspect: width / height}
      const geometry = {surfaces: [], paths: []}
      if (!width || !height) return {camera, geometry, width, height}
      const density = window.devicePixelRatio || 1
      canvas.width = Math.round(width * density)
      canvas.height = Math.round(height * density)
      ctx.setTransform(density, 0, 0, density, 0, 0)
      const {layer, section, reference, marker, framing, eighth, eighthSection, zeroI, cage, survey, glass, gallery} = state.dimension
      const project = point => projection(point, camera, width, height)
      const trace = (points, color, fill = false) => {
        if (points.length < 2 || points.some(point => point.depth <= 0)) return
        ctx.beginPath()
        ctx.moveTo(points[0].x, points[0].y)
        for (const point of points.slice(1)) ctx.lineTo(point.x, point.y)
        if (fill) {
          ctx.closePath()
          ctx.fillStyle = color
          ctx.fill()
          ctx.strokeStyle = "#bdd8db34"
        } else ctx.strokeStyle = color
        ctx.stroke()
      }
      const line = (points, color) => trace(points.map(project), color)
      const stock = layer === "footings" ? [] : layer === "wall" ? [
        {id: world.wall.id, label: "FOUR Wall stock", faces: boxFaces(world.wall.bounds)}
      ] : world.stock
      for (const piece of stock) for (const [index, original] of piece.faces.entries()) {
        const face = clip(original, section)
        if (face.length >= 3) geometry.surfaces.push({
          id: piece.id + "/face/" + index, label: piece.label, face,
          fill: stockFill[piece.id] ?? "#4b6370", transparent: piece.transparent
        })
      }
      if (eighth) {
        for (const facet of world.eighth.facets) {
          const face = clip(facet.face,eighthSection)
          if (face.length >= 3) geometry.surfaces.push({
            id:facet.id, label:facet.material, face,
            fill:facet.id === eighth.id ? "#867259" : "#465a64", transparent:false
          })
        }
      }
      const drawn = geometry.surfaces.map(surface => {
        const points = surface.face.map(project)
        const depth = points.reduce((sum, point) => sum + point.depth, 0) / points.length
        return {points, depth, fill: surface.fill}
      })
      for (const face of drawn.sort((a, b) => b.depth - a.depth)) trace(face.points, face.fill, true)
      let cageVisibility, surveyOptical
      if (gallery) {
        line(outline(gallery.plan), "#8fcacf")
        if (gallery.depth && gallery.station) {
          line(gallery.room.floor, "#ffe0a0")
          line(outline(gallery.room.outline), "#f5b676")
        }
        const seat = project(gallery.seat)
        if (seat.depth > near) {
          ctx.fillStyle = "#fff0d1"
          ctx.fillRect(seat.x - 3, seat.y - 3, 6, 6)
        }
        if (gallery.station) {
          const station = project(gallery.station)
          if (station.depth > near) {
            ctx.strokeStyle = "#84dcdc"
            ctx.beginPath()
            ctx.arc(station.x, station.y, 5, 0, 2 * Math.PI)
            ctx.stroke()
          }
        }
      } else if (glass) {
        const {reading, trial, reverse, bendTrial, focused, arm} = glass
        const directed = points => reverse ? points.toReversed() : points
        line(outline(reading.outline), "#82b3bd")
        const amber = "#ffc781", cyan = "#72e5f2"
        const inscription = (from, toward, text, color, offset) => {
          const at = project(scale(add(from, toward), 0.5))
          if (at.depth <= near || at.x < 0 || at.x > width || at.y < 0 || at.y > height) return
          const fontSize = width < 500 ? 9 : 12
          ctx.font = "600 " + fontSize + "px system-ui"
          const span = Math.min(ctx.measureText(text).width, width - 16)
          const x = Math.max(8 + span / 2, Math.min(width - 8 - span / 2, at.x))
          const y = Math.max(fontSize + 5, Math.min(height - 5, at.y + offset))
          ctx.textAlign = "center"
          ctx.strokeStyle = "#071318"
          ctx.lineWidth = 3
          ctx.strokeText(text, x, y, width - 16)
          ctx.fillStyle = color
          ctx.fillText(text, x, y, width - 16)
          ctx.lineWidth = 1
          ctx.textAlign = "start"
        }
        const {origin, cut} = reading.projectioning
        const [barFrom, barToward] = reading.eye_bar.endpoints
        line(directed([origin, cut.point, reading.stop.point]), amber)
        line(directed([barFrom, barToward]), cyan)
        if (trial || arm === "aimed" || arm === "filed_eye") {
          ctx.setLineDash([4, 4])
          const course = reading.courses[arm === "filed_eye" ? "filed_eye" : "aimed"]
          if (course.length) {
            line(directed([course[0].from, ...course.map(cell => cell.toward)]),
              arm === "filed_eye" ? cyan : "#b5c9d2")
          }
          ctx.setLineDash([])
        }
        if (focused) {
          ctx.lineWidth = 4
          line(directed(focused), "#e8f2f4")
          ctx.lineWidth = 1
        }
        if (bendTrial.locked) {
          const {proposed, here, across} = bendTrial
          ctx.setLineDash([3, 3])
          line(directed([proposed.origin, proposed.pivot]), cyan)
          ctx.setLineDash([])
          ctx.lineWidth = 3
          line(directed([here.point, proposed.pivot]), here.inside ? "#f8f0a1" : "#f3958b")
          line(directed([proposed.pivot, across.point]), across.inside ? "#fff0b2" : "#f3958b")
          ctx.lineWidth = 1
        }
        inscription(origin, cut.point, reading.inscriptions.projectioning, amber, -12)
        inscription(barFrom, barToward, reading.inscriptions.eye_bar, cyan, 15)
        const p = project(reading.projectioning.cut.point)
        if (p.depth > near) {
          ctx.fillStyle = "#f9daa4"
          ctx.beginPath()
          ctx.arc(p.x, p.y, 4, 0, 2 * Math.PI)
          ctx.fill()
        }
      } else if (survey) {
        const {row, native, course, selected} = survey
        line(outline(row.outline), "#82b3bd")
        const optical = (from, toward) => {
          const ray = subtract(toward, from)
          const distance = Math.hypot(...ray)
          const hits = surfaceHits(geometry, from, unit(ray), section)
            .filter(hit => hit.distance < distance - 1e-7)
          const opaque = hits.find(hit => !hit.transparent)
          return opaque ? "Opaque stock · " + opaque.id
            : hits.length ? "Transparent rendered stock · " + hits[0].id
              : "No modeled stock hit on this segment"
        }
        surveyOptical = {}
        if (course) {
          for (const edge of world.caging.enclosure.edges) line(edge, "#6b9398")
          line(world.caging.post, "#a2c282")
          surveyOptical.segments = course.map((segment, index) => {
            const result = optical(segment.from, segment.toward)
            ctx.setLineDash(result.startsWith("Opaque") ? [4, 4] : [])
            ctx.lineWidth = index === selected ? 5 : 2
            line([segment.from, segment.toward], index === selected ? "#ffe5a0" : "#dba55b")
            ctx.setLineDash([])
            ctx.lineWidth = 1
            return result
          })
        } else {
          const endpoint = native.at(-1)
          const p = project(endpoint)
          const inView = p.depth > near && p.depth < far && p.x >= 0 && p.x <= width && p.y >= 0 && p.y <= height
          surveyOptical.door = inView ? optical(native[0], endpoint) + "." : "Target center clips outside the finite virtual view."
          line(native, "#ffd193")
        }
      } else if (layer === "cage") {
        for (const edge of world.caging.enclosure.edges) line(edge, "#6b9398")
        line(world.caging.post, "#a2c282")
        const seat = world.datums.find(datum => datum.id === "seat").point
        if (cage) line([seat, cage.face.origin], "#a8a99b")
        if (cage) {
          const {origin, basis, corners} = cage.face
          const projected = project(origin)
          const ray = subtract(origin, camera.eye)
          const occluder = surfaceHits(geometry, camera.eye, unit(ray), section).find(hit =>
            !hit.transparent && hit.distance < Math.hypot(...ray) - 1e-7)
          const facing = dot(unit(ray), basis[2])
          if (projected.depth <= near || projected.depth > far ||
              projected.x < 0 || projected.x > width || projected.y < 0 || projected.y > height) {
            cageVisibility = "Face center is outside the current finite view."
          } else if (occluder) {
            cageVisibility = "Opaque stock occludes the face center · " + occluder.id + "."
          } else {
            cageVisibility = Math.abs(facing) < 1e-7 ? "Face center is edge-on in this view."
              : facing > 0 ? "Face center is visible from the reverse side." : "Face center is visible on its directed side."
          }
          ctx.setLineDash([3, 4])
          for (const cellFace of cage.cell_faces) line(outline(cellFace), "#7ab5bb")
          ctx.setLineDash(occluder ? [5, 5] : [])
          line(outline(corners), "#ffce87")
          line([origin, add(origin, scale(basis[2], .4))], "#ffce87")
          ctx.setLineDash([])
        }
      } else if (layer === "wall") line(outline(world.wall.face), "#f2bf82")
      else if (layer === "footings") {
        for (const [index, footing] of world.footings.entries()) line(footing.points, index ? "#d1e68d" : "#8edace")
      } else if (eighth) {
        line(outline(eighth.face), "#ffca81")
        line([eighth.frame.origin, add(eighth.frame.origin, scale(eighth.frame.u, .38))], "#85d9c4")
      } else if (zeroI) {
        line(outline(zeroI.near), "#75c6be")
        line(outline(zeroI.far), "#d5b483")
        if (zeroI.crossing) {
          line(zeroI.crossing.working.endpoints, "#7cb3dc")
          line(zeroI.crossing.registered.endpoints, "#e5c79c")
        }
        for (const office of zeroI.offices) {
          const endpoint = office.endpoint !== undefined
            ? zeroI.endpoints?.[office.endpoint]
            : office.id === zeroI.registered_plus.id ? zeroI.registered_plus.point : null
          if (!endpoint) continue
          const p = project(endpoint)
          if (p.depth <= 0) continue
          ctx.fillStyle = office.id === zeroI.registered_plus.id
            ? (zeroI.registered_plus.illumination === "dark" ? "#aaa49a" : "#fbd778")
            : "#ff645c"
          ctx.font = "bold 17px system-ui"
          ctx.fillText(office.glyph, p.x, p.y)
        }
      } else if (framing) {
        if (framing.current) line(outline(framing.current.corners), "#648b96")
        line(outline(framing.selected.corners), "#85d9c4")
        for (const axis of framing.selected.basis) {
          line([framing.selected.origin, add(framing.selected.origin, scale(axis, .45))], "#85d9c4")
        }
        if (framing.departure) line(outline(framing.departure.corners), "#a18bbe")
        if (framing.road) line(framing.road, "#a2c282")
        for (const [index, half] of framing.halfReferences.entries()) {
          line([half.from, half.toward], ["#db98cb", "#9ba9e5"][index])
        }
        if (framing.successive) line([framing.successive.from, framing.successive.toward], "#ffca81")
        for (const datum of framing.fixed) {
          const p = project(datum)
          if (p.depth <= 0) continue
          ctx.fillStyle = "#f6e6d1"
          ctx.fillRect(p.x - 3,p.y - 3,6,6)
        }
      } else {
        if (!section) for (const edge of world.six) line(edge, "#47657070")
        for (const path of [world.rim, world.floor, world.aperture.seam, outline(world.aperture.monitor.corners)]) {
          for (let index = 1; index < path.length; index++) {
            line(clip(path.slice(index - 1, index + 1), section, false), "#82b3bd")
          }
        }
        if (layer === "route") line(world.coil.points, "#a2c282")
        if (reference) line(clip(reference, section, false), "#f4d294")
        if (marker) {
          const p = project(marker)
          ctx.beginPath()
          ctx.arc(p.x, p.y, 5, 0, Math.PI * 2)
          ctx.fillStyle = "#ffd193"
          ctx.fill()
        }
      }
      return {camera, geometry, width, height, cageVisibility, surveyOptical}
    },
    destroy() { ctx.clearRect(0, 0, canvas.width, canvas.height) }
  }
}
