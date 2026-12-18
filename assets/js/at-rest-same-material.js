import {composeSeventeenthCQuarter} from "../../docs/architecture/inspectioning/one-working-machine/seventeenth-c-quarter.mjs"
import {finiteSection, recoverSection} from "../../docs/architecture/inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/projectioning.mjs"
import {cross, distance, dot, times} from "../../docs/architecture/inspectioning/one-working-machine/model.mjs"

let prepared
const miss = (a,b) => Math.max(...a.map(p => Math.min(...b.map(q => distance(p,q)))))
const offsets = [[-1,-1],[1,-1],[1,1],[-1,1]]

// The normalized occurrence boundaries address the prepared charts. No
// developed pitch, physical continuation or join follows from this comparison.
export function quarterReading({address, fraction}, count) {
  if (!Number.isSafeInteger(count) || !Number.isSafeInteger(address) || address < 1 || address > count ||
      fraction.length !== 2 || fraction[0] !== (address-1)/count || fraction[1] !== address/count) return null
  prepared ??= composeSeventeenthCQuarter().arcs
  const {towardHere, overAcross, groundwardOpening, sections} = prepared
  const {towardHere: medium, overAcross: little} = sections[0]
  const reverse = times(little.bearing,-1)
  const degrees = Math.atan2(cross(reverse,medium.bearing)[0],dot(reverse,medium.bearing))*180/Math.PI
  const cornerMiss = Math.max(miss(medium.vertices,little.vertices), miss(little.vertices,medium.vertices))
  let inverseError = 0
  function branch({chart,points}, first) {
    const half = first.profile.map(x => x/2)
    const faces = fraction.map(q => offsets.map(([x,y]) => {
      const u = x*half[0], v = y*half[1]
      const p = finiteSection(chart,half,q,u,v)
      const back = p && recoverSection(chart,half,p)
      if (!back) return null
      inverseError = Math.max(inverseError,Math.hypot(back.q-q,back.u-u,back.v-v))
      return p
    }))
    return {points,faces,contacts:first.stockContacts}
  }
  const here = branch(towardHere,medium)
  const across = branch(overAcross,little)
  if ([...here.faces,...across.faces].some(face => face.includes(null))) return null
  return {up:groundwardOpening.samples,here,across,degrees,cornerMiss,inverseError}
}

const order = ["seat","over","around","head"]
const label = ["RE-SEAT for Standing","UP OVER","UP AROUND ABOUT","Head–Tail"]
const decimal = n => n.toFixed(9)
export class SameMaterial {
  constructor(host,stroke,discard) {
    this.host = host
    this.stroke = stroke
    this.discard = discard
    this.part = key => host.element("helmet-" + key)
    this.button = key => host.panel.querySelector('[data-docent="furnishing-helmet-' + (key === 'around' ? 'around-about' : key) + '"]')
    host.appliance.listen(this.part("address"),"input",() => this.withdraw())
  }

  open({binding,mount}) {
    this.binding = binding
    this.mount = mount
    const {collar,trial} = mount
    this.part("support").textContent = "Seated Eye and independent Light · " +
      (collar ? "Collar opening " + collar.opening + " · line origins " + decimal(collar.separation) + " apart. " : "") +
      "Trial Cushion " + (trial.inside_cushion_face ? "inside" : "outside") + " · support margins " +
      trial.support_edge_margins.map(decimal).join(", ") + ". Both seated contacts remain unverified."
    this.part("course").hidden = !binding
    if (!binding) return
    this.part("address").max = binding.reservation.extent
    this.part("address").value = "1"
    this.part("file").textContent = binding.file.id + " · TURN " + binding.turn + " · " +
      binding.reservation.extent + " CUBICAL · Road " + binding.road.interval.join(" → ")
    this.controls()
  }

  controls() {
    const active = this.reading
    for (const [index,key] of order.entries()) {
      this.button(key).disabled = !active || index !== this.step ||
        (index === 0 && !active.staging) || (key === "head" && !active.presentation)
    }
    this.button("back").disabled = !active && !this.request
  }

  bind() {
    const host = this.host, entry = host.arcSource, binding = this.binding
    if (!entry || !binding || entry.occasion !== host.occasion) return
    host.withdrawArc()
    const input = this.part("address"), status = this.part("course-status")
    if (!input.reportValidity()) return
    const address = input.valueAsNumber, request = this.request = {}
    const face = entry.packet.chart
    this.controls()
    status.textContent = "Checking the retained File and receiving frame."
    host.appliance.sendPreference("at-rest-reciprocal-helmet",
      {action:"course",source:host.source,face,address,token:binding.token}, reply => {
        if (this.request !== request || entry !== host.arcSource || entry.occasion !== host.occasion) return
        this.request = null
        const p = reply.course
        if (!p || p.binding.token !== binding.token || p.occurrence.address !== address || p.chart !== face) {
          status.textContent = reply.refusal || "The signed occurrence has changed."
          return this.controls()
        }
        if (!p.directed || !Array.isArray(p.directed.fashioning) || !p.directed.center || !p.directed.road) {
          status.textContent = "SEVENTH phase unavailable. Recover the signed occurrence."
          return this.controls()
        }
        const q = quarterReading(p.occurrence,binding.reservation.extent)
        if (!q) {
          status.textContent = "The ordered finite section could not be recovered."
          return this.controls()
        }
        this.reading = p
        this.step = 0
        const w = this.mount.wedge
        this.draw([q.up,q.here.points,q.across.points,w.seam,w.waist_seam], [w.monitor,w.here,...q.here.faces,...q.across.faces])
        this.part("course-reading").textContent = JSON.stringify({course:p,quarter:q},null,2)
        this.part("course-evidence").hidden = false
        const counts = this.mount.counts
        const pin = p.pointer ? "Elected Pointer tip to acquired pin " + decimal(p.pointer.pin_distance) : "No elected Pointer tip"
        const near = p.crossing?.screen[0]
        const footprint = near ? "J06 signed depth " + decimal(near.depth[0]) +
          " · projected UV margin " + decimal(near.margin) +
          (near.on_screen ? " · on Screen. " : " · off Screen. ") : "J06 unavailable. "
        this.part("section").textContent = "Occurrence " + address + " · " + JSON.stringify(p.occurrence.mark) +
          " · " + counts[0][0] + " UPSTANDING / " + counts[1][0] + " TOWARD HERE / " +
          counts[2][0] + " OVER ACROSS · separate " + counts.map(row => row[2]).join(" / ") + ". " +
          "Common TWO " + decimal(q.degrees) + "° · corner miss " + decimal(q.cornerMiss) +
          " · stock " + q.here.contacts.join(", ") + " / " + q.across.contacts.join(", ") +
          ". Direct join refused. " + footprint + pin + ". Folded tip and sleeve held."
        if (p.held) this.part("section").textContent += " " + p.held
        if (p.comparison) {
          const c = p.comparison
          this.part("section").textContent += " PRETEND · Bar and sacral axes " +
            decimal(c.bar_distance) + " apart. UP OVER then UP AROUND ABOUT · inverse residual " +
            c.inverse.toExponential(3) + " · reversed order moves a corner by " +
            decimal(c.wrong_order) + ". The carried control is a comparison only."
        }
        status.textContent = p.staging ? "Ready to RE-SEAT. TURN retained." : "No current seated locality."
        {
          const d = p.directed
          status.textContent += " " + d.office + " · prepared fraction " + (d.prepared ?? "unelected") +
            " · carried SEVENTH " + d.phase + "."
          status.textContent += " NINTH toward SIXTH through SEVENTH first · " +
            d.fashioning.filter(cut => cut.seventh_first).length + " of " + d.fashioning.length +
            " center comparisons, " + d.fashioning.filter(cut => cut.finite).length +
            " finite faces. FIVE toward SEVENTH · " + d.center.position +
            ". Road .01 · " + d.road.position + ". Pointer .01 · " + (d.pointer?.position || "unelected") +
            ". Mounted sleeve held."
        }
        this.controls()
      })
  }

  draw(paths,faces) {
    this.erase()
    this.lines = [...paths.map(path => this.stroke(path,0x76c9c6)),
      ...faces.map(face => this.stroke(face,0xf3ca83,{closed:true}))]
    this.host.appliance.scene.add(...this.lines)
    this.host.appliance.invalidate()
  }

  advance(key) {
    const p = this.reading
    if (!p || order[this.step] !== key || this.button(key).disabled) return
    const {collar,faces,phases,bar,light,ray,central_needle,cushion_phases} = this.mount
    const status = this.part("course-status")
    const fixed = [ray.native,light.native,bar.seated]
    if (collar) fixed.push(collar.here.native,collar.there.native)
    let note
    if (key === "seat") {
      if (p.pointer) fixed.push(p.pointer.native)
      const ends = p.crossing?.faces.map(face => face.map(v => v.native)) ?? []
      this.draw(fixed,[...faces.map(f => f.native),...ends,p.seventh.carried,p.frame.native.corners])
      const through = collar ? [collar.here,collar.there].filter(line => line.prepared_stock.interval).length : null
      const stock = through === null ? "" : ` · Prepared Cushion–Pan span ${through}/2 Collar lines.`
      const halfSpans = central_needle.trial_spans.map(trial => trial.half.toFixed(10)).join(", ")
      const standing = [
        cushion_phases?.first_puffing && "FIRST PUFFING FROM WITHIN",
        cushion_phases?.second_xt && "SECOND XT TOWARD ROOMING FROM HERE"
      ].filter(Boolean).join(" → ")
      note = p.staging.locality + " · SEVENTH retained." + stock +
        " · Needle through the center · Comparative HALFs " + halfSpans + " u." +
        (standing ? ` · ${standing}. Fitted footprints due.` : "")
    } else if (key === "head") {
      const {presentation:r} = p
      this.draw([p.frame.native.body,...p.frame.native.paths],r.faces.map(face => face.map(v => v.native)))
      note = "FIVE centered UV " + r.center.uv.map(decimal).join(", ") +
        " · Cup UP OVER Horn 180° once. Signed comparison only. No RE-SOUNDING."
    } else {
      const phase = phases.phases[this.step-1]
      this.draw([...fixed,phase.shaft],[phase.native,p.seventh.carried])
      note = "Prepared support minimum " + decimal(Math.min(...phase.carried)) + ". " +
        (key === "around" && !p.presentation ? "No matching prior Eye and centered Gauge for presentation." : "Support held.")
    }
    status.textContent = label[this.step++] + " · " + note + " TURN " + p.binding.turn + "."
    this.controls()
    const next = order[this.step]
    this.button(next && !this.button(next).disabled ? next : "back").focus({preventScroll:true})
  }

  erase() {
    if (!this.lines) return
    for (const line of this.lines) {
      line.removeFromParent()
      this.discard(line)
    }
    this.lines = null
    this.host.appliance.invalidate()
  }

  withdraw(returning = false) {
    this.request = this.reading = null
    this.erase()
    for (const name of ["course-status","course-reading","section"]) this.part(name).textContent = ""
    this.part("course-evidence").hidden = true
    this.controls()
    if (returning) {
      this.part("course-status").textContent = "Returned to the paired arcs. File and TURN retained."
      this.button("bind").focus({preventScroll:true})
    }
  }

  close() {
    this.binding = this.mount = null
    this.part("course").hidden = true
    this.part("support").textContent = this.part("file").textContent = ""
  }
}
