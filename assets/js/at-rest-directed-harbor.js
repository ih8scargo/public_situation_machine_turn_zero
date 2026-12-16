// Keep the ordinary Harbor as the owner of all drawings, focus and Return.
// The only continuations are short-lived, server-bound preview references.
export function describeOwn(h) {
  if (!h.selected) return "No particular for this source. Ordered passage is empty."
  if (!h.offices) return "Looking continues. No qualified acquired section for this source."
  const area = name => h.offices[name]?.area?.toPrecision(7) ?? "empty"
  return h.direction + " · Regarding Ray " + area("eye") + " · independent Light " + area("light") +
    " · native square units. Sail Cloth " + (h.support?.area?.toPrecision(5) ?? "unavailable") +
    ". Physical Cupping held."
}

export class DirectedHarbor {
  constructor(host,stroke,discard) {
    this.host = host
    this.stroke = stroke
    this.discard = discard
    this.panel = host.element("exchange")
    this.part = key => host.element("ex-"+key)
    this.control = key => this.panel.querySelector('[data-docent="furnishing-ex-'+key+'"]')
    const listen = (...args) => host.appliance.listen(...args)
    listen(this.panel,"toggle",() => { if (!this.panel.open) this.clear(true) })
    for (const key of ["kind","start","count","bearing","pupil","invitation"]) {
      listen(this.part(key),"input",() => {
        this.clear(false,key==="kind")
        if (["start","count","bearing"].includes(key) && this.own?.selected) {
          this.part("address").hidden = true
          this.part("status").textContent = "Your previous particular stands until you confirm a replacement or withdraw it."
        }
      })
    }
  }

  clear(reset=false,forget=reset) {
    if (this.ticket || this.request) {
      this.host.appliance.sendPreference("at-rest-harbor-exchange",{action:"return"},()=>{})
    }
    this.request = this.ticket = null
    this.control("hail").hidden = this.part("answer").hidden = true
    this.part("status").textContent = this.part("result").textContent = ""
    if (forget) {
      this.own = null
      this.part("editor").hidden = true
      this.part("source").textContent = ""
    }
    if (reset) {
      this.part("invitation").value = this.part("pupil").value = ""
      this.part("kind").value = "acquired"
      this.part("start").value = this.part("count").value = "1"
      this.part("bearing").value = "provision"
    }
    if (this.drawing) {
      this.drawing.removeFromParent()
      this.discard(this.drawing)
      this.drawing = null
      this.host.appliance.invalidate()
    }
  }

  operate(key) {
    const {host,part,control} = this
    if (!host.source || !host.element("harbor").open || !this.panel.open || this.request) return
    const action = ["returned","declined"].includes(key) ? "respond" : key
    const packet = {action,source:host.source,purpose:"harbor-regard"}
    if (["metadata","outcome","withdraw","respond"].includes(action)) {
      packet.invitation = part("invitation").value.trim()
      if (action==="respond") packet.answer = key
    } else {
      packet.kind = part("kind").value
      packet.chart = host.element("harbor-chart").value
      if (packet.kind==="filed") packet.reference = host.element("harbor-source").value
      if (this.own && action!=="own") {
        packet.binding = this.own.source
        packet.occasion = this.own.occasion
      }
      if (action==="fashion") {
        packet.bearing = part("bearing").value
        packet.start = part("start").valueAsNumber
        packet.count = part("count").valueAsNumber
      }
      if (["prepare","hail"].includes(action)) packet.pupil = part("pupil").value
    }
    if (["hail","respond"].includes(action)) {
      packet.ticket = this.ticket
      this.ticket = null
    }
    this.clear(false,action==="own")
    const request = this.request = {}
    const status = part("status")
    status.textContent = "Checking this signed Harbor."
    host.appliance.sendPreference("at-rest-harbor-exchange",packet,reply=>{
      if (this.request!==request || !this.panel.open || !host.element("harbor").open) return
      this.request = null
      if (reply.refusal) {
        this.clear(false,true)
        status.textContent = reply.refusal
        return
      }
      this.ticket = reply.ticket
      const h = reply.harbor
      if (h) {
        this.own = h
        part("editor").hidden = false
        control("end").hidden = part("address").hidden = !h.selected
        part("source").textContent = h.file.id + " · revision " + h.file.revision +
          " · TURN " + h.turn + " · " + h.extent + " marks · chart " + h.chart
        if (h.selected) {
          const [first,last]=h.selected.extent
          part("start").value=first
          part("count").value=last-first+1
          part("bearing").value=h.selected.bearing
        }
        status.textContent = describeOwn(h)
        part("result").textContent = JSON.stringify(h,null,2)
        const polygon = h.offices?.eye?.polygon
        if (polygon && host.appliance.aperture.dataset.renderer==="three") {
          this.drawing = this.stroke(polygon,0x86d9b5,{closed:true})
          host.appliance.scene.add(this.drawing)
          host.appliance.invalidate()
        }
      } else if (reply.preview || reply.metadata) {
        const preview = !!reply.preview
        status.textContent = preview ? "Only these particulars for " + reply.audience + ". No material receipt." :
          "Private Regard · independent Light then Ray FOR Regarding. No answer or material receipt yet."
        part("result").textContent = JSON.stringify(reply.preview || {metadata:reply.metadata,visitor:reply.visitor,order:reply.order},null,2)
        control("hail").hidden = !preview
        part("answer").hidden = preview
      } else if (reply.invitation) {
        part("invitation").value = reply.invitation
        status.textContent = "Private Hailing available. No outward transmission."
      } else {
        status.textContent = reply.withdrawn ? "Hailing withdrawn." :
          "Private Hailing · " + (reply.outcome || reply.response) + "."
        if (reply.withdrawn || reply.response) part("invitation").value = ""
      }
    })
  }
}
