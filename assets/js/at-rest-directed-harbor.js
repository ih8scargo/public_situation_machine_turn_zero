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

export function describeInquiry(h) {
  const q = h.inquiry
  const where = "Holding " + q.holding + " · ROOMING " + q.rooming + " · TWO " + q.pocket +
    " · address " + JSON.stringify(q.address) + " · authored revision " + q.term
  const p = q.particular
  const choice = p.extent
    ? "Marks " + p.extent.join("–") + " · replace, withdraw or preview for one recipient. Hailing requires a separate election. " +
      "Recorded for this range and occasion · " + (Object.entries(p.recorded_outcomes).map(([state,n])=>state+" "+n).join(", ") || "no Hailing recorded") +
      ". Use the invitation to check current availability."
    : "You can review a range before confirming it for your private Looking."
  const draft = q.draft_only
    ? "A draft-only appointment is recorded in this ROOMING. Its author can propose a separate draft."
    : "Contributing another draft needs a separate appointment in this ROOMING."
  return [where, choice, "For this File, a draft grant gives no right to edit or forward these marks. " +
    "Receipt requires a separate Cartridge. Relinquishment is undetermined here.", draft, "Material receipts in this ROOMING · " + q.received_here + ". Inspect them separately in the Cartridge.",
    "You hold this File. Authorship and licensing are undetermined here. Neither custody nor Regard grants alteration, administration or onward distribution."].join(" ")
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
    this.control("fashion").hidden = this.control("hail").hidden = this.part("answer").hidden = true
    this.part("status").textContent = this.part("result").textContent = ""
    if (forget) {
      this.own = null
      this.part("editor").hidden = true
      this.part("inquiry").textContent = this.part("source").textContent = ""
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
      if (["inquire","fashion"].includes(action)) {
        packet.bearing = part("bearing").value
        packet.start = part("start").valueAsNumber
        packet.count = part("count").valueAsNumber
      }
      if (["prepare","hail"].includes(action)) packet.pupil = part("pupil").value
    }
    if (["fashion","hail","respond"].includes(action)) {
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
        part("inquiry").textContent = describeInquiry(h)
        status.textContent = (reply.withdrawn_selection ? "Particular withdrawn. " : "") + describeOwn(h)
        part("result").textContent = JSON.stringify(h,null,2)
        const polygon = h.offices?.eye?.polygon
        if (polygon && host.appliance.aperture.dataset.renderer==="three") {
          this.drawing = this.stroke(polygon,0x86d9b5,{closed:true})
          host.appliance.scene.add(this.drawing)
          host.appliance.invalidate()
        }
      } else if (reply.proposed) {
        const p = reply.proposed
        part("address").hidden = true
        control("fashion").hidden = false
        status.textContent = "Prepared on TWO · marks " + p.extent.join("–") + " · “" + p.particular +
          "”. Confirm to " + (this.own.selected ? "replace the previous particular" : "keep this particular") +
          " until withdrawn or replaced. No Hailing, receipt or TURN."
        part("result").textContent = JSON.stringify(p,null,2)
      } else if (reply.preview || reply.metadata) {
        const preview = !!reply.preview
        status.textContent = preview ? "Only these particulars for " + reply.audience + " if eligible. This preview does not confirm a profile exists. File ID, revision, Pocketing and the particular reference are included. Private Regard for up to " +
          reply.lifetime/60 + " minutes. You can withdraw access. No material receipt, onward authority or external send." :
          "Private Regard · independent Light then Ray FOR Regarding. Leave unanswered, decline or return privately. No material receipt, editing, licensing or onward rights."
        part("result").textContent = JSON.stringify(reply.preview || {metadata:reply.metadata,visitor:reply.visitor,order:reply.order},null,2)
        control("hail").hidden = !preview
        part("answer").hidden = preview
      } else if (reply.invitation) {
        part("invitation").value = reply.invitation
        status.textContent = "Private Hailing available. No outward transmission."
      } else {
        status.textContent = reply.withdrawn ? "Hailing withdrawn. Prior readings cannot be recalled." :
          "Private Hailing · " + (reply.outcome || reply.response) + "."
        if (reply.withdrawn || reply.response) part("invitation").value = ""
      }
    })
  }
}
