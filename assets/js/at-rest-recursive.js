import * as THREE from "three"
import {EmbodyingPreview, previewLine} from "./at-rest-embodying.mjs"
import {discard, marker, stroke} from "./at-rest-architecture"

const vector = xyz => new THREE.Vector3(...xyz)
const outlined = {closed: true}
const comparison = {dashed: true}
const color = {outer: 0x889eb4, six: 0x73b3aa, four: 0xf2cc85, active: 0xffe3a1, blocked: 0xf58f7d}
const coilingRelations = ["from", "through", "toward"]

const edgeModes = ["wall", "ground", "inclined"]

function outreadingReading(model, plane, chart, stage) {
  const signed = model.charts[chart]
  const {lettering, boundaries, termini} = model
  const fmt = point => "[" + point.map(value => value.toFixed(6)).join(", ") + "]"
  const references = [{id:"Table center · OAG",source:model.appointment,point:signed.table_center},
    {id:"Fixed Seat",source:signed.coil_source,point:signed.fixed_seat}]
  const body = ".75 bodily Relationing remains at the fixed Seat."
  const boundary = boundaries[stage - 1]
  const coil = signed.coil[stage - 8]
  let title, note, bindings = references
  if (stage === 0) {
    title = ".72 OAG Regarding · fixed .75 bodily datum"
    note = lettering.refusal ?? ("N18/M19 boundary 18/25 = .72 FOR Regarding. " + body +
      " Difference .03. On a hypothetical common FOUR only, 2.88 and 3.00 differ by .12 EX-TENT." +
      " Signed OAG axes: ACROSS " + fmt(signed.oag.across) + " · UP BY " + fmt(signed.oag.up) +
      " · OUT BY " + fmt(signed.oag.out) + ". The drawn Table and Seat are the registered references.")
  } else if (boundary) {
    const {intervals,zero} = boundary[0]
    title = "ZERO THROUGH center · " + intervals + " intervals"
    note = (intervals + 1) + " boundary positions. Inherited center index " + zero +
      " reads as ZERO. r = i − " + zero + " and Return i = r + " + zero +
      ". Signed domain −" + zero + " through +" + zero +
      ". Positions 0, " + zero + ", " + intervals +
      " retain their original addresses. This chart gives ordinal offsets."
  } else if (stage === 5) {
    title = "THIRTEEN · reciprocal termini"
    note = "Two 12-interval courses keep " + termini.separate_positions +
      " distinct positions. " + termini.conditional_shared_positions +
      " positions across " + termini.combined_intervals +
      " intervals require a proven common endpoint. Three THIRTEENs give " + termini.three_counts +
      ". The shared terminal is unelected."
  } else if (stage === 6) {
    title = "PRETEND Return Line · N–M"
    note = "Regarding TOWARD appointed U13. Return FROM the appointed N18/M19 boundary .72 in the ordered Letter register." +
      " Prepared Cage comparisons " + signed.pretend_returns.map(candidate =>
        candidate.id + " · from " + fmt(candidate.from) + " · toward " + fmt(candidate.toward) +
        " · signed reverse " + fmt(candidate.reverse)).join(" · ") + ". COB makes no mark."
  } else if (stage === 7) {
    title = "Actual Return Line · appointed U13 TOWARD HERE"
    const actual = lettering.actual
    const appointed = actual?.appointed
    const candidate = appointed && (appointed.id + " U13 · center " + appointed.center.toFixed(2) +
      " · prepared Cage " + fmt(appointed.cage_point) + ". Contrary " + actual.contrary.id + " U5")
    const cuts = Object.entries(plane.rays).map(([name, ray]) =>
      name + " " + fmt(ray.origin) + (ray.hit ? " · near-face t " + ray.hit.parameter.toFixed(6) : " · parallel"))
    note = (candidate ?? lettering.refusal) +
      ". The mounted Return is held for a signed same-occurrence transfer and finite cut toward seated HERE." +
      " Light stands independently OVER ACROSS. Existing " + cuts.join(" · ") + "."
  } else if (!coil) {
    const gallery = signed.gallery
    title = "ROUNDABOUT Gallery · prospective LANDINGING"
    note = "Placed terminal " + fmt(gallery.placed_terminal) + " and Rail destination " +
      fmt(gallery.rail_destination.point) + " retain separate FROMs and signed directions." +
      " The intervening support and appointed finite receiver remain unregistered."
    bindings = [{id:gallery.rail_destination.id,source:"RoundaboutRegarding.rail_destination/1",
      point:gallery.rail_destination.point}]
  } else {
    title = "Helical Coiling · index " + coil.address + " of 16"
    note = "Native neighbors " + coil.neighbors.join(" → ") + " · center ZERO offset " + coil.signed_address + " · chord weight " + coil.weight.toFixed(2) +
      " · signed point " + fmt(coil.point) + " · reverse direction " + fmt(coil.reverse) +
      " · inverse index " + coil.return_address.toFixed(6) + ". " +
      coil.degrees.toFixed(1) + "° outgoing / " + (-coil.degrees).toFixed(1) +
      "° reciprocal from the same origin. Filed sample " + coil.filed.sample +
      " at winding " + coil.filed.winding + " reads " + fmt(coil.filed.point) +
      " · distance from the chord " + coil.filed.chord_gap.toFixed(6) + "." +
      " A 180° duty spans four inherited station steps." +
      " Finite chord Regarding retains both termini. A receiving LANDINGING is held."
    bindings = [{id:"Helical Coiling · " + coil.neighbors.join(" → "),source:signed.coil_source,point:coil.point}]
  }
  return {title,note,bindings,count:9+signed.coil.length,boundary,coil}
}

function macaroniReading(model, chart, station) {
  const signed = model.charts[chart]
  const frame = signed.frames[station]
  const number = value => Number.isFinite(value) ? value.toFixed(6) : "held"
  const point = values => values ? "["+values.map(number).join(", ")+"]" : "unelected"
  const cut = result => result.state+" · n·d "+number(result.signed)+
    " · t "+number(result.parameter)+(result.uv ? " · UV "+point(result.uv)+" · edge margins "+point(result.margins) : "")
  const distinct = (label, ray) => label+" "+point(ray.origin)+" · direction "+point(ray.direction)+" · "+cut(ray.hit)
  const aim = signed.target ? "Elected "+model.election.pocket+" at "+point(signed.target)+". "+
    distinct("Aimed Eye",signed.aimed_eye)+" · "+distinct("Aimed Light",signed.aimed_light)+
    " · aimed Eye at rear stock "+cut(signed.monitor_stock_incidence.aimed_eye[1])+
    " · aimed Light at rear stock "+cut(signed.monitor_stock_incidence.aimed_light[1])+". " :
    "No elected common point. The fixed Monitor reference supplies the reciprocal comparison. "
  return "Filed transport · center "+point(frame.center)+" · T "+point(frame.basis[0])+
    " · U "+point(frame.basis[1])+" · V "+point(frame.basis[2])+" · determinant "+number(frame.determinant)+
    " · roll "+number(frame.roll)+"° · inverse "+frame.inverse_residual.toExponential(2)+
    " · station "+number(frame.sweep_station)+". Bellows .62 section · developed "+number(model.bend.analytic_developed)+
    " · sampled "+number(model.bend.polyline_developed)+" · chord "+number(model.bend.chord)+
    " · radius "+number(model.bend.measured_radius)+". Civic tube developed "+number(model.civic.developed)+
    " has its own endpoints. FOUR OVER ACROSS → W → FOUR HERE gives eight straight reference extents · "+
    signed.four_endpoints.map(point).join(" → ")+". "+
    distinct("Traveling Eye",signed.eye)+". "+distinct("Projectioning Light",signed.light)+
    ". Reciprocal Eye "+cut(signed.reciprocal_monitor)+" · plane separation "+number(signed.eye_to_reciprocal)+
    " · Eye to Light "+number(signed.eye_to_light)+". "+aim+
    "W "+point(signed.w)+" · FOUR C "+point(signed.four_c)+". Seat → rear Monitor stock trial "+
    point(signed.candidate[0])+" → "+point(signed.candidate[1])+
    " · former post-axis miss "+number(model.axle_post_miss)+
    " · "+signed.sampled_glass_cuts.length+" sampled Glass cuts · "+signed.sampled_monitor_cuts.length+
    " sampled Monitor stock cuts. "+model.mounting_why
}

function tampReading(tamp, plane, side, i, wall) {
  const chart=plane.charts[side]
  const xyz=p=>"["+p.map(n=>n.toFixed(6)).join(", ")+"]"
  const pair=p=>p.map(x=>x.toFixed(4)).join(" / ")
  const wedge=tamp.wedging
  const reads=cuts=>cuts.map(h=>h ? (h.inside?"inside":"outside")+" V "+h.uv[1].toFixed(6)+" t "+h.parameter.toFixed(6) : "parallel").join(" → ")
  return plane.source+" · "+side+" · Square "+xyz(chart.from)+" → TAMP OUT "+xyz(chart.to)+
    ". V "+xyz(chart.delta)+" · inverse error "+plane.inverse_error.toExponential(1)+
    ". Along XT "+plane.along.toFixed(3)+" · L/R slide "+pair(wall.registration.slide)+
    " · V minus slide lengths "+pair(plane.residuals[i])+" EX-TENTS · fold "+wall.degrees.join("° / ")+"°. "+
    "Eye "+reads(plane.eye)+". Light "+reads(plane.light)+". Plane cuts only. "+
    "Dashed square → aqua face. Gold Wall, fixed Slate and Letter Cage. Bow UP "+tamp.bow.rise.toFixed(3)+
    ". Monitor hinge "+wedge.degrees+"°, waist "+wedge.waist_degrees+"°, lip Δ "+wedge.lip_discrepancy.toFixed(9)+
    ". XT stock · gold A, aqua B, coral B at 90° trial. Wedge A → B endpoint binding open. Need a shared support and signed transform. WIDTH unelected · no Window or A04 arrival."
}

function wallReading(reg, chart) {
  const fixed = x => Math.abs(x)<1e-9 ? "0.000" : x.toFixed(3)
  const pair = values => values.map(fixed).join(" / ")
  const grips = reg.grips[chart].map(p=>"["+p.map(fixed).join(", ")+"]").join(" → ")
  const state = reg.margins.some(x=>x < -1e-9) ? "MISS beyond Bar" :
    reg.margins.some(x=>Math.abs(x)<1e-9) ? "Bar end" : "inside Bar"
  const ray = hit => {
    if(!hit) return "parallel"
    const finite=hit.inside && hit.parameter>=0 && hit.parameter<=1
    return (finite?"inside":"MISS")+" t "+hit.parameter.toFixed(9)+" UV "+hit.uv.map(x=>x.toFixed(6)).join(", ")
  }
  const cuts=reg.cuts ? "Fixed H (native) ["+reg.fixed[1].map(x=>x.toFixed(6)).join(", ")+"], center shift "+reg.center_shift.toFixed(6)+". S → H "+ray(reg.cuts.forward)+" · H → S reversed face "+ray(reg.cuts.reverse) :
    "Separate edges only · rectangular test withheld"
  return "Flaps · common "+reg.common+" · differential "+reg.differential+" stations. "+
    "Grip L/R "+chart.toUpperCase()+" "+grips+". Slide "+pair(reg.slide)+
    " · Bar margin "+pair(reg.margins)+" ("+state+"). Projected span "+fixed(reg.original)+" → "+
    fixed(reg.projected)+" · edge length changes "+pair(reg.span_change)+" EX-TENTS. "+
    "Fourth-corner error "+reg.corner_error.toFixed(6)+". "+cuts+". Inverse error "+reg.residual.toExponential(1)+". WIDTH unelected · no Window or mounted lock."
}

// discard() disposes the whole local scene, so own both shared geometries.
function localArrow(...args) {
  const arrow = new THREE.ArrowHelper(...args)
  arrow.line.geometry = arrow.line.geometry.clone()
  arrow.cone.geometry = arrow.cone.geometry.clone()
  return arrow
}

function envelope([[x0,y0,z0],[x1,y1,z1]], ink) {
  const volume = new THREE.Box3Helper(new THREE.Box3(vector([x0,y0,z0]), vector([x1,y1,z1])), ink)
  return volume
}

export class RecursiveRegarding {
  constructor(source) {
    this.source = source
    this.group = new THREE.Group()
    this.section = "diorama"
    this.stage = 0
    this.focus = null
    this.aspect = "oblique"
    this.door = 0
    this.card = 9
    this.corner = null
    this.seat = false
    this.seatReading = null
    this.seatRefusal = null
    this.side = "A"
    this.reverseCourse = false
    this.footing = 0
    this.hold = "from"
    this.stations = [0,12,24]
    this.counts = source.coiling.footings.map(foot => foot.lanterns)
    this.condition = "clasped"
    this.dimension = 6
    this.nativeCoil = false
    this.electedPockets = new Set()
    this.ceiling = false
    this.flooring = false
    this.framingOffice = null
    this.ceilingProspect = null
    this.ceilingRefusal = null
    this.segment = "contact"
    this.snapshot = null
    this.onOn = null
    this.onOnRefusal = null
    this.onOnPreview = null
    this.barPair = null
    this.closure = null
    this.embodying = new EmbodyingPreview()
    this.ray = new THREE.Raycaster()
    this.draw()
  }

  control(action, value) {
    if (["atlas-focus","atlas-return","framing-panel","side"].includes(action)) {
      this.embodying.clear()
      if (action !== "side") this.embodying.select(1,3)
    }
    if (action === "atlas-embodying-plane" && this.focus === "embodying")
      this.embodying.select(Number(value),this.source.atlas.embodying.charts.A.planes.length)
    if (action === "atlas-focus") {
      this.motion="reach"
      this.zoomTarget=false
      if (this.aspect==="eye" && value!=="gallery") this.aspect="oblique"
      this.centerTrial=false
      this.receiverIndex=0
      this.focus=value
      this.stage=0
    }
    if (action==="atlas-motion" && this.focus==="fold") {
      if (!edgeModes.includes(value) || !edgeModes.includes(this.motion)) this.stage=0
      this.motion=value
      this.zoomTarget=false
    }
    if (action==="atlas-target" && this.focus==="fold") this.zoomTarget=!this.zoomTarget
    if (action==="atlas-pair" && this.focus==="pairs") {
      const i=Number(value)
      if (Number.isInteger(i) && this.source.atlas.pairs.rows[i]?.upper.index===i) this.stage=i
    }
    if (action==="atlas-center" && this.focus==="circle") this.centerTrial=!this.centerTrial
    if (action==="atlas-receiver" && this.focus==="gallery") {
      const count=this.source.atlas.sweep.wedges[this.stage].courses.a.layers.length
      this.receiverIndex=(this.receiverIndex+Number(value)+count)%count
    }
    if (action === "atlas-view") this.aspect = value
    if (action === "atlas-step") {
      const count=this.atlasRead().count
      if (this.focus==="outreading") {
        const next = this.stage+Number(value)
        if (["1","-1"].includes(value) && next>=0 && next<count) this.stage=next
      } else if (count) this.stage=(this.stage+Number(value)+count)%count
      if (this.focus==="doors") this.door=(this.door+Number(value)+8)%8
      if (this.focus==="cards") this.card=Math.min(9,Math.max(0,this.card+Number(value)))
    }
    if (["atlas-return","framing-panel","framing-seat","framing-corner"].includes(action)) {
      this.focus=null
      this.aspect="oblique"
      this.door=0
      this.card=9
    }
    if (action === "framing-panel") this.section = value
    if (action === "framing-corner") this.corner = Number(value)
    if (action === "framing-seat") {
      this.seat = !this.seat
      this.seatReading = this.seatRefusal = this.seatPrior = null
    }
    if (action === "side") this.side = this.side === "A" ? "B" : "A"
    if (action === "framing-course-order") this.reverseCourse = !this.reverseCourse
    if (action === "coiling-footing") this.footing = Number(value)
    if (action === "coiling-source") this.nativeCoil = !this.nativeCoil
    if (action === "successor-pocket") {
      const pocket = this.source.successor.pockets[Number(value)]
      if (this.electedPockets.has(pocket.key)) this.electedPockets.delete(pocket.key)
      else this.electedPockets.add(pocket.key)
      this.flooring = false
    }
    if (action === "successor-ceiling") this.ceiling = true
    if (action === "successor-floor" && this.ceiling && this.electedPockets.size) this.flooring = true
    if (action === "successor-office") this.framingOffice = value
    if (action === "successor-cancel") {
      this.electedPockets.clear()
      this.ceiling = false
      this.flooring = false
    }
    if (action === "stringing-stop") this.segment = value
    if (action === "stringing-snapshot") {
      const material = this.source.material
      const seam = this.seamReading()
      this.snapshot = {source: seam.address, point: seam.point,
        nativeTurn: material.acquired?.turn ?? null, revision: material.acquired?.revision ?? material.draft_revision,
        state: "prepared reading", acquired: false}
    }
    if (action === "coiling-unclasp") {
      if (this.source.coiling.native_clasped) this.refusal = "Native Traversaling holds this conditioning."
      else this.condition = "unclasped"
    }
    if (action === "coiling-cancel") {
      this.stations = [0,12,24]
      this.counts = this.source.coiling.footings.map(foot => foot.lanterns)
      this.hold = "from"
      this.condition = "clasped"
      this.dimension = 6
      this.refusal = null
    }
    if (this.condition === "unclasped") this.re_reference(action, value)
    this.draw()
  }

  re_reference(action, value) {
    if (action === "coiling-hold") this.hold = value
    if (action === "coiling-count") this.counts[this.footing] = Number(value)
    if (action === "coiling-extent") this.dimension = Number(value)
    if (action === "coiling-reclasp") this.condition = "prepared-reclasp"
    if (action === "coiling-shift") {
      const [relation, direction] = value.split(":")
      if (relation === this.hold) return
      const index = coilingRelations.indexOf(relation)
      const next = this.stations[index] + Number(direction)
      const allowed = next >= 0 && next <= 144 && (index === 0 || next > this.stations[index - 1]) &&
        (index === 2 || next < this.stations[index + 1])
      this.refusal = allowed ? null : "The changed address leaves its ordered native interval."
      if (allowed) this.stations[index] = next
    }
  }

  pick(event, canvas, camera) {
    if (this.section !== "diorama") return false
    const bounds = canvas.getBoundingClientRect()
    const at = new THREE.Vector2(2*(event.clientX-bounds.left)/bounds.width-1,
      1-2*(event.clientY-bounds.top)/bounds.height)
    this.ray.setFromCamera(at, camera)
    if (this.focus === "embodying") {
      const hit = this.embodyingFace && this.ray.intersectObject(this.embodyingFace,false)[0]
      if (!hit?.uv || !this.embodying.point(hit.uv.x,hit.uv.y)) return false
      this.draw()
      return true
    }
    const hit = this.ray.intersectObjects(this.cornerObjects, false)[0]
    if (!hit) return false
    this.control("framing-corner", hit.object.userData.corner)
    return true
  }

  // Draw into the existing Three scene. Native A is the common render space.
  // The opposite chart only changes the signed readback and Card traversal.
  foldRead() {
    const {seating:{excursion:e},sweep} = this.source.atlas
    const i=this.stage, chart=this.side.toLowerCase()
    const format=p=>"["+p.map(n=>n.toFixed(4)).join(", ")+"]"
    const legs=[e.direct,...e.legs], motion=this.motion
    const tamp=this.source.atlas.tamping
    const plane=tamp.planes[motion]
    const wall=e.wall[edgeModes.includes(motion)?i:0], table=sweep.poses[motion==="table"?i:0]
    const leg=motion==="half"?e.halves[i]:motion==="reach"?legs[i]:null
    const count=plane ? e.wall.length : {reach:legs.length,wall:e.wall.length,half:e.halves.length,table:sweep.poses.length}[motion]
    const title=plane ? "TAMPING · "+plane.source : {reach:"Purchasing Surfacing · reach",wall:"Flapping Wall · Bar stations",
      half:"Return through the Fold",table:"Table sweep · "+table.tilt+"°"}[motion]
    const gauge=this.source.atlas.gauge_return
    const cut=hits=>hits ? hits.map(h=>h.faces.join("/ ")+ " "+h.t.toFixed(9)).join(" → ") : "MISS"
    const detail=leg ? leg.name+" · Δ "+format(leg[chart])+" · "+leg.length.toFixed(9)+
      (motion==="half"?" · Computatorium HALF · separate from the far corner.":i===0?
        " · address "+(leg.length/6).toFixed(9)+" · refused by "+(leg.length-6).toFixed(9)+".":" · separately appointed SIX.") :
      plane?tampReading(tamp,plane,this.side,i,wall):
      motion==="wall"?"L/R "+wall.stations.join(" / ")+" · "+wall.degrees.join("° / ")+"° · TransverseRegarding · working seam Y 1.10. Edge preview only. "+
        wallReading(wall.registration,chart)+" OAG · "+gauge.office+" · "+gauge.stock+
        " THERE → TWO t "+cut(gauge.forward)+" · reverse "+cut(gauge.reverse)+". Road arrival unbound.":
      "Table Δ "+format(table[chart])+" · below y=0 at Seat ONE when raised. Independent pivot."
    return {title:title+" · "+(i+1)+"/"+count,detail,count,wall,table,leg,
      target:plane?plane.out.where:leg?.to??(motion==="wall"?wall.corners[2]:table.sample)}
  }

  pairedRead(pairs, side) {
    const {upper,lower}=pairs.rows[this.stage]
    const pos=p=>"["+p.map(n=>n.toFixed(6)).join(", ")+"]"
    const interval=cuts=>cuts.map(c=>c.faces.join("/")+" "+c.t.toFixed(9)).join(" → ")
    const describe=(label,q)=>label+" "+q.index+" "+pos(q[side])+" · "+
      (q.hit?"HIT · outward "+interval(q.forward)+" · reverse "+interval(q.reverse):"MISS in both directions")
    return ["Paired Seat courses · "+upper.index+" / "+lower.index,["seat","regarding-eye","groundward-cylinder"],
      "S "+pos(pairs.eye[side])+" · Seat bounds only. Faces named in A. "+
      describe("Upper",upper)+". "+describe("Lower",lower)+
      ". Prepared station 0 uses placed "+pairs.prepared_zero+". No passage or acquisition."]
  }

  atlasRead() {
    if (!this.focus || this.section!=="diorama") return null
    const {atlas:a,chronology,seat_back:seat,infrastructure:rig} = this.source
    if (this.focus==="embodying-lily") {
      const lily=a.embodying.lily
      const endpoints=a.embodying.charts[this.side].lily_endpoints
      const reverse=this.stage===1
      const order=lily.intervals.map(row=>(reverse?row.reverse_addresses:row.addresses).join(" → "))
      const note=(reverse?lily.returning:lily.outgoing)+
        ". Workshop source comparisons "+order.join(" and ")+
        ". "+(reverse?"Returning FIVE → THREE, with FOUR intervening WEDGING.":"Outgoing TWO → THREE.")+
        " Opposite readings reverse each Workshop segment. The named Motor Card offices have separate source addresses. "+
        "The installed directional assignment and Snail-to-Harbor receiver remain open."
      return {title:"Lily Pad LANDINGINGS · Workshop source", note, count:2,index:this.stage,
        focus:this.focus,aspect:this.aspect,chart:this.side,
        bindings:endpoints.map((row,i)=>({id:order[i],source:lily.source,point:row[reverse?1:0]}))}
    }
    if (this.focus==="embodying") {
      const model=a.embodying, body=model.charts[this.side], input=this.embodying.read()
      const plane=body.planes[input.plane]
      const line=previewLine(plane,input)
      const fmt=p=>"["+p.map(n=>n.toFixed(6)).join(", ")+"]"
      const note=plane ?
        model.scope+" "+model.pocket+" · section "+plane.index+" at signed depth "+plane.depth.toFixed(4)+
        " · widths "+fmt(plane.widths)+" · ordered axes "+plane.basis.map(fmt).join(" / ")+
        ". XT L "+input.left.toFixed(2)+" · YT R "+input.right.toFixed(2)+" · Common "+input.common.toFixed(2)+" · Differential "+input.differential.toFixed(2)+
        ". "+(input.curve?"Curvature":"Line")+" on finite UV [0,1] × [0,1]. "+
        (input.anchor?"Pointed "+fmt(input.anchor)+". ":"Point on the section to place the start. ")+"Roller Feet "+
        (input.feet.join(", ")||"released")+". Registered .01 OUT BY "+fmt(body.oag.delta)+
        " · signed Return "+fmt(body.oag.return)+". PRETEND only." :
        "Recover the exact registered Pocketing to regard a finite section."
      return {title:"Embodying · two hands and digits",note,bindings:[
        {id:"Seat",source:model.body_source,point:body.seat},
        {id:"Sacral PITTONING",source:model.body_source,point:body.sacral},
        {id:"Monitor",source:"TraversalingPurchase.medium/0 · wedging",point:body.monitor}
      ],focus:this.focus,aspect:this.aspect,chart:this.side,index:null,
        embodying:{input,plane,line,diagonal:body.unit_diagonal,placement:body.sacral_to_monitor}}
    }
    if (this.focus==="braining-stemming") {
      const {charts, inscriptions}=a.outreading.braining_stemming
      const squares=charts[this.side]
      const square=squares[this.stage]
      const count=squares.length+inscriptions.length
      const options={count,index:this.stage,focus:this.focus,aspect:this.aspect,chart:this.side}
      if (square) {
        const fmt=point=>"["+point.map(value=>value.toFixed(6)).join(", ")+"]"
        const ordered=square.candidates.map(row=>row.boundary_index+" "+fmt(row.local)).join(" · ")
        const residual=Math.max(...square.candidates.map(row=>row.residual))
        const center=square.historical_center
        const comparison=square.center_comparison
        const signed=({face_forward,face_reverse})=>fmt(face_forward)+" / "+fmt(face_reverse)
        const centerNote=comparison ?
          ". Historical U13 CENTER "+fmt(center.point)+" · fixed Bearing "+fmt(center.bearing)+
          ". CENTER to face origin / reverse in U,V,N "+signed(comparison)+
          ". CENTER to corners / reverse "+square.candidates.map(row=>
            "C"+row.boundary_index+" "+signed(row.center_comparison)).join(" · ") : ""
        const note="Filed "+square.office+" · local origin "+fmt(square.origin)+
          ". Ordered boundary vertices "+ordered+". Maximum chart inverse residual "+
          residual.toExponential(2)+centerNote+
          ". Four Resolutionings and their mounted receiver remain YELLOW. "+square.mounting_refusal
        return {...options,title:square.id,note,bindings:square.candidates.map(row=>({
          id:square.id+" / "+row.boundary_index,source:square.source,point:row.point
        })),face_reference:square}
      }
      const inscription=inscriptions[this.stage-squares.length]
      const [left,middle,right]=inscription.centering
      const centering=middle ? [left,middle,right].join(" │ ") : [left,right].join(" │ ")
      const words=inscription.wordAddresses.map(row=>row.ordinal+" "+row.word+" "+
        row.letters.join("–")).join(" · ")
      return {...options,title:inscription.text,note:centering+" · "+inscription.letters+
        " letters · "+inscription.spaces+" spaces. Letter positions "+words+
        ". Signed geometry remains YELLOW.",bindings:[],inscription}
    }
    if (this.focus==="u13-mount") {
      const model=a.outreading.u13
      const mount=model.charts?.[this.side]?.mounting
      if (!mount) return {title:"U13 source held",note:model.refusal,bindings:[],
        focus:this.focus,aspect:this.aspect,chart:this.side,index:null}
      const {receiver,placement,history,locking}=mount
      const fmt=p=>"["+p.map(n=>n.toFixed(6)).join(", ")+"]"
      const stage=this.stage
      const title=["U13 · both ordered tines","Finite native HERE · signed Return","135° LOCKING · independent hold"][stage]
      const note=[
        "Signed RoomToyBox trial CENTER "+fmt(placement.origin)+" · determinant "+placement.determinant.toFixed(6)+
        ". "+placement.tines.map(t=>t.office+" "+t.endpoints.map(fmt).join(" → ")+
          " · inverse residual "+t.inverse_residual.toExponential(2)).join(". ")+
        ". The trial Bearing stays "+mount.placement_bearing.separation_from_here.toFixed(6)+
        " EX-TENTS from HERE. The supported same-occurrence mount remains open.",
        "Native HERE "+fmt(receiver.center)+" · UV "+fmt(receiver.center_uv)+
        " · local "+fmt(receiver.signed_local)+" · reciprocal "+fmt(receiver.inverse_local)+
        ". The A04 Bearing misses its landing by "+history.fixed_bearing.separation.toFixed(6)+
        ". The actual U13-to-HERE Line remains held for signed placement and direction.",
        "Ordered N18 → U13 "+fmt(locking.direction)+" · "+locking.angle.toFixed(6)+"°. Reverse "+
        fmt(locking.return_direction)+" · "+locking.return_angle.toFixed(6)+"°. "+locking.missing
      ][stage]
      return {title,note,bindings:[{id:model.id,source:stage===0?placement.source:stage===1?receiver.source:locking.source,
        point:stage===0?placement.origin:stage===1?receiver.center:locking.line[1]}],count:3,index:stage,
        focus:this.focus,aspect:this.aspect,chart:this.side,mount}
    }
    if (this.focus==="u13-law") {
      const model=a.outreading.u13
      if (model.refusal) return {title:"U13 source held",note:model.refusal,bindings:[],
        focus:this.focus,aspect:this.aspect,chart:this.side,index:null}
      const signed=model.charts[this.side], stage=this.stage
      const slice=signed.slices[stage-4]
      const fmt=p=>"["+p.map(value=>value.toFixed(6)).join(", ")+"]"
      const title = slice ? "Transverse slice · "+slice.glyph+slice.index :
        ["U13 · fixed ZEROETH Bearing","U WITHIN U · native Toy Box","Ordered Workshop curvature","COB course and Doll Toe offices"][stage]
      const note = slice ?
        "Source "+slice.id+" · point "+fmt(slice.point)+" · ordered basis "+slice.basis.map(fmt).join(" / ")+
        ". The neighboring source points retain their order. U13 keeps the fixed governing reference." :
        [
          "Appointed U13 · 12 + 1 + 12 · center .50 · fixed Calibrationing axis "+fmt(signed.zeroeth.direction)+
            ". The two UPSTANDING tines and reversed historical line from CENTER retain the Workshop frame. "+
            "The actual finite Return and maximum mounted height remain held.",
          "Three native stocks retain their separate identities. 180° toward 135° leaves 45°. N18→U13 signed "+
            fmt(signed.locking)+". The historical arrival is coplanar. The mounting and operative LOCKING remain held.",
          "THE / PUBLIC cubic proceeds through the inherited SITUATION and MACHINE courses. Five FROMs: "+
            model.historical_froms.join(" · ")+". The historical height comparison and appointed U13 physical office have separate scope.",
          "The historical ROOM specimen retains the COB pointing course and each distinct Leading and Trailing Toe. "+
            "The Doll’s stitch and the Airplane’s same-source receiver remain held."
        ][stage]
      return {title,note,bindings:[{id:slice?.id ?? model.id,source:model.authority,point:slice?.point ?? signed.center}],
        count:4+signed.slices.length,index:stage,focus:this.focus,aspect:this.aspect,chart:this.side,
        u13:{id:model.id,center:signed.center,normalized:model.normalized_center,zeroeth:signed.zeroeth,
          historical_return:signed.historical_return,actual_return:model.actual_return,inverse_residual:signed.inverse_residual,slice}}
    }
    if (this.focus==="outreading") {
      const read = outreadingReading(a.outreading,a.planes.charts[this.side][0],this.side,this.stage)
      return {...read,index:this.stage,focus:this.focus,aspect:this.aspect,chart:this.side}
    }
    if (this.focus==="planes") {
      const rows = a.planes.charts[this.side]
      const plane = rows[this.stage]
      const fmt = p => "["+p.map(n=>n.toFixed(6)).join(", ")+"]"
      const cut = ({hit}) => !hit ? "no rectangular cut" :
        `n·d ${hit.signed.toFixed(6)} · t ${hit.parameter.toFixed(6)} · UV ${fmt(hit.uv)} · ${hit.inside && hit.parameter >= 0 ? "forward finite face" : "MISS"}`
      const frame = plane.frame
      const note = frame ?
        `n = ${fmt(frame.equation.normal)} · n·x = ${frame.equation.constant.toFixed(6)} · finite bounds ${fmt(frame.widths)}. Eye ${cut(plane.rays.eye)}. Light ${cut(plane.rays.light)}. Mounted coupling held.` :
        "The source has no elected finite face in this occurrence. The mounted receiver and its same-source transform remain held."
      return {title:plane.label,note,bindings:[{id:plane.label,source:plane.source,point:frame?.origin ?? a.center}],
        count:rows.length,index:this.stage,focus:this.focus,aspect:this.aspect,chart:this.side,plane}
    }
    const d = a.bearings[this.door], face = a.cards[this.card][this.side]
    const interval=face.interval
    const through=interval?.spans.length && interval.spans.every(s=>s.stock)
      ? " · cb:table stock "+interval.spans[0].bounds[0].toFixed(6)+" → "+interval.spans.at(-1).bounds[1].toFixed(6)+
        " · minimum bore margin ≈ "+Math.min(...interval.spans.map(s=>s.bore_margin)).toFixed(5)+". Passage held."
      : ""
    const r=a.seating, idx=this.stage
    const ground=r.ground_course[this.side]
    const square=r.binding.squares[idx%4], step=a.scissors[idx%a.scissors.length], node=r.point_course[idx%r.point_course.length]
    const ray=idx===0?r.outward:r.returning
    const fmt=p=>"["+p.map(v=>v.toFixed(3)).join(", ")+"]"
    const signed=this.side==="A"?[ray.from,ray.toward]:ray.signed_b
    const finite=h=>!h?"parallel":(Math.abs(h.parameter)<1e-9?"at origin":h.parameter<0?"behind":
      h.parameter>1+1e-9?"beyond":h.inside?"inside":"rim or outside")+" · t "+h.parameter.toFixed(4)
    const sw=a.sweep, side=this.side.toLowerCase()
    const pose=sw.poses[idx%sw.poses.length], wedge=sw.wedges[idx%sw.wedges.length]
    const section=sw.sections[idx%sw.sections.length], end=idx<sw.sections.length?0:sw.poses.length-1
    const receiver=seat.receivers[idx%seat.receivers.length]
    const standing=end===0?"finished Table":"Seat ONE"
    const fold=this.focus==="fold"?this.foldRead():null
    const seal=a.seal, trial=seal.trials[idx%seal.trials.length]
    const bearing=section.reciprocal_trials[this.side]
    const corner=seal.purchases[side][idx%4]
    const special={pairs:a.pairs.rows.length,circle:a.circles.length,ground:4,seam:seal.trials.length,fold:fold?.count,sweep:sw.poses.length,gallery:sw.wedges.length,macaroni:2*sw.sections.length,
      rodding:seat.receivers.length,seated:2,squares:4,scissors:a.scissors.length,pointer:r.point_course.length}
    const net=this.seatReading?.wall?.cob?.net
    const course=wedge.courses[side]
    const layer=course.layers[this.receiverIndex??0]
    const label={square:"Square FOR Regarding",slate:"Slate",pane_near:"Glass entry",pane_far:"Glass exit",
      stock_near:"Monitor stock entry",stock_far:"Monitor stock exit",four:"Reliable FOUR"}[layer.name]
    const receiverRead=label+" · A z="+wedge.courses.a.layers[this.receiverIndex??0].corners[0][2]+
      " · "+layer.state+" · t "+layer.forward.parameter.toFixed(6)+" · inverse "+layer.reverse.parameter.toFixed(6)+
      " · margins "+layer.margins.map(n=>n.toFixed(6)).join(" / ")+" · plane "+fmt(layer.forward.point)

    const trialPair=a.circles[idx%a.circles.length]
    const pair=trialPair[side]
    const shown=this.centerTrial?pair.comparison:pair.before
    const margin=n=>Math.abs(n)<1e-9?"0":n.toFixed(6)
    const joints = {
      circle:[trialPair.label+" · "+(this.centerTrial?"Centered comparison":"Original"),
        ["here","seat","regarding-eye","projectioning-cross","groundward-cylinder"],
        "PRETEND · "+trialPair.source+" · radius "+trialPair.radius+" at "+fmt(pair.fixed)+
        " · Square center "+fmt(pair.center)+" · Δ "+fmt(pair.delta)+" · inverse "+fmt(pair.inverse)+
        " · normal "+fmt(pair.normal)+". Rim margin "+margin(pair.before.rim_margin)+" → "+margin(pair.comparison.rim_margin)+
        ". "+(idx<3?"W → P":"S → W")+" · "+shown.state+" · t "+margin(shown.forward.parameter)+
        " · reverse "+margin(shown.reverse.parameter)+" · plane edge margin "+margin(Math.min(...shown.margins))+
        ". Gold Square, aqua Circle. Dashed extension is outside the segment. No fitted slide."],
      ground:["grounded-HERE · purchase "+(idx+1)+" of 4",["here","seat","groundward-cylinder"],
        "Ordered corner "+fmt(corner)+" · G "+fmt(ground.center)+" · F "+fmt(ground.foot)+
        ". Upper EIGHT-by-FOUR appointed. Pairing, rise, stock and attachments open. "+
        "Coral Table supports · edge "+seal.supports.edge.toFixed(6)+" · diagonal "+seal.supports.diagonal.toFixed(3)+". Rigid placement cannot span EIGHT."],
      seam:["Gallery SEAM · "+trial.name,["seat","groundward-cylinder","projectioning-cross","seat-axle"],
        trial[side].map(fmt).join(" → ")+" · Ground t "+trial.parameter.toFixed(6)+
        (trial.parameter<0?" · behind origin. No forward hit.":" · margins HERE / Closure / World "+
        [trial.margins.here,trial.margins.closure,trial.margins.world].map(v=>v.toFixed(9)).join(" / ")+
        " · disk "+trial.disk.toFixed(6)+". "+
        (trial.encounters.length?trial.encounters.map(e=>"Rear piece "+e.index+" · "+e[side].map(fmt).join(" → ")).join(" "):"No floor stock hit."))+
        " F to bore lip / axle rear along native +Z "+seal.foot_offsets.bore.toFixed(3)+" / "+seal.foot_offsets.axle.toFixed(3)+
        ". Axle clearance per side "+seal.clearance.toFixed(3)+". No cut or passage."],
      fold:[fold?.title,["seat","regarding-eye","projectioning-cross","working-seam","seat-axle","table","tunneling-reference"],
        fold && a.tamping.planes[this.motion] ? fold.detail : fold?.detail+" Coral gap from S stays open. Aqua field-side[2] and dashed sourceBoundary · cb:wedge-A/B are historical XT polygons. View A Wall and View B Purchase remain distinct. No fitted FIVE receiver or clear sight inferred."],
      piece:["Constitutioning Human Machine Piece",["seat","seat-axle","seated-human","regarding-eye","ninth-perch"],
        sw.piece.id+" · lawful-relationings.json#/piece · lower and upper paths at Seat ONE. Regard from NINTH. Seated TWO is a reference. Human, ordinary chair and Camera remain independent."],
      sweep:["ONE Table · "+(idx<sw.poses.length/2?"original":"at Seat ONE")+" · "+pose.tilt+"°",["table","seat","working-seam","groundward-cylinder"],
        "responsive-registration.json#/table · Δ from finished "+fmt(pose[side])+" · rim[24] "+fmt(side==="a"?pose.sample:pose.sample_b)+
        ". Gold is the selected pose. Dashes trace the sampled rim. Tip about the local axis, translate raised, then lower. Previous reverses. Cylinder coupling open."],
      gallery:[wedge.id+" · Gallery Wedging",["regarding-eye","gallery-floor","seat-axle","six","projectioning-cross"],
        receiverRead+". Common patch on Opening "+wedge.patch.area.toFixed(9)+" square EX-TENTS. Optical clearance held. "+
        "S "+fmt(course.eye)+" → "+fmt(course.center)+" · Monitor FOUR "+course.state+
        " · t "+course.forward.parameter.toFixed(6)+" · inverse "+course.reverse.parameter.toFixed(6)+
        " · plane "+fmt(course.forward.point)+" · margins "+fmt(course.margins)+
        " · perpendicular foot "+fmt(course.foot)+" · TWO EX-TENTS. Opening t=1, reverse t=0. TOWARD and THROUGH remain unassigned. "+
        "civic-registration.json#/wedgings/"+idx+" · W → opening Δ "+fmt(wedge[side])+" · A azimuth from −Z "+wedge.azimuth.toFixed(3)+"°. Filed order. Landinging cylinder and Square Axle stay at source. No fitted radial stock."],
      macaroni:["Macaroni Tunnel · "+section.angle+"° · "+standing,["tunneling-reference","projectioning-cross","regarding-eye","projectioning-light","seat-axle"],
        "Observationary Netting · twentieth-c-relationings.json#/bellows/"+section.index+" · center "+fmt(section[side])+
        " · Δ from "+standing+" "+fmt(section.offsets[end][side])+" · TWO → W section "+finite(section.section_hit)+" · aperture "+finite(section.opening_hit)+
        " · S → W Δ "+fmt(bearing.delta)+" · length "+bearing.extent.toFixed(6)+
        " · signed plane "+bearing.angle.toFixed(3)+"° · W → S "+finite(bearing.reverse)+
        ". Window margins "+bearing.margins.map(m=>m.toFixed(6)).join(" / ")+". Bump identity open. "+
        macaroniReading(a.macaroni,this.side,section.index)],
      rodding:["RODDING · "+receiver.key,["table","seat-back","prepared-pinning","groundward-cylinder"],
        "Table → Pocketing target "+fmt(side==="a"?receiver.target:receiver.target_b)+" · Seat face "+finite(receiver.seat_forward)+
        " · TOWARD File File → Groundward Folder File remains provisional. Dashed comparison only. Grounding FROM DOWN UNDER stays separate. No PINNING or transfer."],
      seated:[idx===0?"Seated TWO → Screen W":"Screen W → seated TWO",["seat","regarding-eye","projectioning-cross","seated-human","rail","projectioning-light"],
        signed.map(fmt).join(" → ")+" · extent "+ray.extent.toFixed(6)+" · signed plane "+ray.signed_angle.toFixed(3)+"° · normal "+ray.normal_angle.toFixed(3)+"° · Δ normal "+ray.normal.toFixed(3)+". Sacral triangle to candidate upper corners · limbs "+fmt(r.limbs)+". Dashed XT through sacral is a reference. No measured cylinder or body mount."],
      squares:[square.id,["here","table","projectioning-crossing","working-seam"],
        r.binding.source+" · placed center "+fmt(square.center)+" · S → W against placement "+finite(square.from_two)+" · W → S "+finite(square.toward_two)+". "+(square.id==="field-side"?"Field placement is B(source). Dashed source · S → W "+finite(square.source_from_two)+". ":"")+r.binding.legs.join(" → ")+". Common coordinates verified for Regarding only."],
      scissors:["Table "+step.tilt+"° · lower Wall "+step.degrees+"°",["table","working-seam","prepared-pinning","reciprocal-five","groundward-cylinder"],
        "Structural Table "+fmt(r.binding.table)+" · pivot "+fmt(step.pivot)+" · seam "+fmt(step.seam[0])+" (A). One change from neutral. The dashed comparison to Groundward supplies no mechanical coupling."],
      pointer:["W → "+node.name,["pointingable","projectioning-cross","regarding-eye"],
        "Target "+fmt(node[this.side.toLowerCase()])+" · distance "+node.extent.toFixed(4)+" · "+(node.extent<=6?"within SIX":"beyond SIX")+" · gold tip at SIX. Return along the same line. "+
        a.macaroni.charts[this.side].digiting.hands.map(hand=>hand.office+" · "+hand.candidate_digits+" candidate Digits at "+
          fmt(hand.landmarks.at(-1))+" · Slate reach shortfall "+hand.pointer_shortfall.toFixed(3)+" against the independent .50 span").join(". ")+
        ". Individual joints, collision volumes and shared contact authority remain open."],

      house:["Whole assembly",["here","table","seat","ninth-perch","bodily-cob","tunneling-reference"],
        "Aqua marks registered geometry. Gold marks the selected course. Coral marks a miss or unresolved connection."],
      body:["Groundward → Seat → Table",["groundward-cylinder","seat-axle","seat","seated-human","seat-back","table"],
        ground.receiver+" · Z "+fmt(ground.zero)+" → G "+fmt(ground.center)+" · "+ground.nominal.toFixed(3)+" EX-TENT. "+
        "P "+fmt(ground.sacral)+" → F "+fmt(ground.foot)+" · "+finite(ground.hit)+". G to F "+ground.offset.toFixed(3)+
        " EX-TENT. Coral shows the offset. THERE placement and mounted PITTONING remain open. Axle "+rig.axle.width.toFixed(3)+" · bore "+rig.axle.bore.toFixed(3)+". Clearance leaves the keyed coupling and load unproved."],
      optics:["Eye → Crossing → FOUR",["regarding-eye","projectioning-light","projectioning-crossing","working-seam","transverse-bar"],
        "Reliable center ["+a.center.join(", ")+"] · guide / working seam ΔY "+(a.screen[0][1]-a.hinge[1]).toFixed(3)+". Independent Light "+(rig.fixed_optics.light.hit?.inside?"inside":"misses")+". Use Seat-back for a new ray."],
      cloth:["Table → Cloth → receiver",["table","pointingable","waistband","prepared-pinning","left-xt-hip","right-yt-hip"],
        "Four prepared purchases · provisional Cups. The Seat–Cup line meets the Wall behind departure. Actual Cup, loaded XT and peer acceptance remain open."],
      course:["Gallery → Tunnel → Gauge",["gallery-floor","tunneling-reference","letter-cage","rail","doll-source","gauge"],
        "Local history "+(chronology.length?"· TURN "+chronology.at(-1).turn:"· no filed TURN")+". Gauge has no same-occurrence A04 contact. Coiling retains the separate body-study frame."],
      doors:[d.id+" · "+d.yaw.toFixed(3)+"°",[d.id,"regarding-eye","ninth-perch"],
        "Opening "+(d.opening.inside?"inside":"miss")+" · Cloth "+(d.prepared.inside?"inside":d.prepared.parameter<0?"behind":"outside")+" · t "+d.prepared.parameter.toFixed(4)+". Bearing changes only the comparison."],
      cards:["Card "+this.card+" · "+face.title,["ninth-perch","table","seat"],
        face.id+" · "+this.side+" "+fmt(face.path[0])+(interval ?
          " → "+fmt(face.path.at(-1))+" · "+interval.thing+" · "+interval.bounds.join(" → ")+
          " · offset "+fmt(interval.offset)+" · "+interval.office+
          interval.cuts.map(c=>" · "+c.label+" "+c.at.toFixed(6)+" "+fmt(c.point)).join("")+through+
          interval.contacts.map(c=>" · "+c.stock+" full profile "+c.bounds.map(v=>v.toFixed(9)).join(" → ")+
            (c.begins_inside?" · starts in stock":"")+" · "+c.limits.map(fmt).join(" → ")+". Bearing held.").join("")+
          " · inverse "+interval.inverse.toExponential(2)+" · STAGING only. Bearing "+d.id+" is separate. No TURN." : "")+
          " Next follows Card order. NINE needs the signed SEAM assignment."]
    }
    const [title,ids,note] = this.focus==="pairs"?this.pairedRead(a.pairs,side):joints[this.focus]
    const bindings = ids.map(id=>{
      const ref = a.public_sources[id]
      return {id,source:ref.source,point:ref[this.side.toLowerCase()]}
    })
    const index = this.focus==="doors"?this.door:this.focus==="cards"?this.card:special[this.focus]?this.stage:null
    return {motion:fold?this.motion:null,zoomTarget:!!fold && this.zoomTarget,title,bindings,note,count:special[this.focus],index,focus:this.focus,aspect:this.aspect,chart:this.side,
      face:this.focus==="cards"?face.id:null,door:this.focus==="doors"?d.id:null,
      receiver:seat.pocket,turn:chronology.at(-1)?.turn??null,
      macaroni:this.focus==="macaroni"?a.macaroni.charts[this.side]:null}
  }

  drawAtlas() {
    const {atlas:a,on_on:on,seat_back:seat,gauge,chronology,coiling} = this.source
    const all = this.focus==="house"
    const group = new THREE.Group()
    group.name = "registered-atlas"
    this.group.add(group)
    const line = (path,ink=color.active,options={})=>group.add(stroke(path,ink,options))
    const mark = (p,ink=color.active)=>group.add(marker(p,ink,.066))
    const panel = (points,ink=color.six)=>{
      line(points,ink,outlined)
      const geo = new THREE.BufferGeometry().setFromPoints(points.map(vector))
      geo.setIndex([0,1,2,0,2,3])
      geo.setAttribute("uv",new THREE.Float32BufferAttribute([0,0,1,0,1,1,0,1],2))
      const face=new THREE.Mesh(geo,new THREE.MeshBasicMaterial({color:ink,side:THREE.DoubleSide,
        transparent:true,opacity:.15,depthWrite:false}))
      group.add(face)
      return face
    }
    const r=a.seating
    const sw=a.sweep
    const seal=a.seal
    if (this.focus==="embodying-lily") {
      for (const row of a.embodying.lily.intervals) {
        line([row.from,row.toward],color.outer,comparison)
        mark(this.stage===1?row.toward:row.from,color.active)
        mark(this.stage===1?row.from:row.toward,color.six)
      }
    }
    if (this.focus==="embodying") {
      const body=a.embodying.charts.A, input=this.embodying.read(), plane=body.planes[input.plane]
      mark(body.seat,color.outer)
      mark(body.sacral,color.active)
      line(body.sacral_to_monitor.endpoints,color.outer,comparison)
      line(body.unit_diagonal.endpoints,color.six,comparison)
      for (const hand of body.hands) {
        line(hand.joints,color.outer)
        mark(hand.ear,color.six)
        mark(hand.index,input.active.some(intent=>intent.startsWith(hand.office.toLowerCase()+"-"))?color.active:color.outer)
        mark(hand.thumb,color.blocked)
      }
      line(body.eye_light,color.outer,comparison)
      if (plane) {
        for (const section of body.planes) line(section.corners,color.six,outlined)
        const first=body.planes[0].corners, last=body.planes.at(-1).corners
        for (let i=0;i<4;i++) line([first[i],last[i]],color.outer)
        this.embodyingFace = panel(plane.corners)
        for (const foot of input.feet) mark(plane.corners[foot-1],color.blocked)
        line(previewLine(plane,input).points,color.active)
      }
    }
    if (this.focus==="braining-stemming") {
      const square=a.outreading.braining_stemming.charts.A[this.stage]
      if (square) {
        panel(square.boundary.slice(0,4))
        for (const row of square.candidates) mark(row.point,color.four)
        mark(square.origin,color.outer)
        const center=square.historical_center
        if (center) mark(center.point,color.active)
      }
    }
    if (this.focus==="u13-mount") {
      const mount=a.outreading.u13.charts?.A?.mounting
      if (!mount) mark(a.center)
      else if (this.stage===0) {
        for (const tine of mount.placement.tines) {
          line(tine.endpoints,color.four)
          mark(tine.endpoints[0],color.six)
          mark(tine.endpoints[1])
        }
        mark(mount.placement.origin,color.outer)
      } else if (this.stage===1) {
        panel(mount.receiver.corners)
        line([mount.guide_ray.origin,mount.guide_ray.toward],color.outer,comparison)
        line(mount.receiver.forward.endpoints,color.active)
        mark(mount.receiver.center)
      } else {
        line(mount.locking.line,color.four)
        mark(mount.locking.line[0],color.six)
        mark(mount.locking.line[1])
      }
    }
    if (this.focus==="u13-law") {
      const data=a.outreading.u13.charts?.A
      if (data && this.stage===0) {
        line(data.enclosure,color.six,outlined)
        for (const tine of data.tines) line(tine.endpoints,color.four)
        line(data.zeroeth.line)
        line(data.historical_return,color.outer,comparison)
        mark(data.center)
      } else if (data && this.stage===1) {
        for (const item of data.native_stock)
          for (const path of item.lines) line(path,item.id==="room:inner-u"?color.six:color.four)
      } else if (data && this.stage===3) {
        line(data.stitching.cob,color.outer)
        for (const item of data.stitching.letters) {
          const toes=item.toes.map(toe=>toe.point)
          line(toes,color.four)
          mark(toes[0],color.six)
          mark(toes[1],color.active)
        }
      } else if (data) {
        line(data.opening,color.six)
        line(data.situation,color.four)
        line(data.machine,color.outer)
        const spot=data.slices[this.stage-4]
        if (spot) {
          line(spot.bracket,color.outer,comparison)
          for (const axis of spot.basis)
            line([spot.point,vector(spot.point).addScaledVector(vector(axis),.65).toArray()],color.active)
          mark(spot.point)
        } else {
          for (const index of a.outreading.u13.historical_froms) mark(data.slices[index-1].point)
        }
      } else mark(a.center)
    }
    if (this.focus==="outreading") {
      const native = a.outreading.charts.A
      const sample = native.coil[this.stage-8]
      if (sample) {
        line(native.stations,color.outer)
        line(sample.neighbors.map(index=>native.stations[index]),color.six)
        mark(sample.point,color.six)
        mark(sample.filed.point)
      } else if (this.stage>=8) {
        const gallery = native.gallery
        line(native.stations,color.outer)
        mark(gallery.placed_terminal,color.six)
        mark(gallery.rail_destination.point)
      } else {
        line([native.table_from,native.table_toward],color.four)
        mark(native.table_center)
        mark(native.fixed_seat,color.six)
        if (this.stage===7) {
          const plane = a.planes.charts.A[0]
          panel(plane.frame.corners)
          for (const [name,ray] of Object.entries(plane.rays)) {
            const end = vector(ray.origin).add(vector(ray.direction)).toArray()
            line([ray.origin,end],name==="eye"?color.active:color.blocked,comparison)
          }
        }
      }
    }
    if (this.focus==="planes") {
      const rows = a.planes.charts.A
      const current = rows[this.stage]
      const next = rows[this.stage+1]
      if (current.frame) panel(current.frame.corners)
      if (next?.frame) line(next.frame.corners,color.outer,{closed:true,dashed:true})
      line(a.planes.bar,color.four)
      line(a.planes.seam,color.six,comparison)
      mark(a.planes.eighth_reference,color.six)
      for (const [name,ray] of Object.entries(current.rays)) {
        const ink = name==="eye"?color.active:color.blocked
        const end = ray.hit?.parameter>0 ? ray.hit.point : vector(ray.origin).add(vector(ray.direction)).toArray()
        line([ray.origin,end],ink,comparison)
        if (ray.hit?.inside && ray.hit.parameter>=0) mark(end,ink)
      }
    }
    if (this.focus==="pairs") {
      const {eye,bounds,rows}=a.pairs
      const selected=rows[this.stage]
      group.add(envelope(bounds,color.four))
      mark(eye.a,color.active)
      for (const level of ["upper","lower"]) {
        const points=rows.map(row=>row[level])
        line(points.map(p=>p.a),color.outer)
        const geometry=new THREE.BufferGeometry().setFromPoints(points.map(p=>vector(p.a)))
        const inks=points.flatMap(p=>new THREE.Color(p.hit?color.blocked:color.six).toArray())
        geometry.setAttribute("color",new THREE.Float32BufferAttribute(inks,3))
        group.add(new THREE.Points(geometry,new THREE.PointsMaterial({
          size:5,sizeAttenuation:false,vertexColors:true
        })))
        const q=selected[level]
        line([eye.a,q.a],level==="upper"?color.active:color.six,level==="upper"?{}:comparison)
        mark(q.a,q.hit?color.blocked:color.six)
        if (q.hit) {
          line(q.forward.map(c=>c.a),color.blocked)
          for (const cut of q.forward) group.add(marker(cut.a,color.blocked,.018))
        }
      }
      line([selected.upper.a,selected.lower.a],color.outer,comparison)
    }
    if (this.focus==="circle") {
      const pair=a.circles[this.stage]
      const q=pair.a
      line(pair.rim,color.six)
      mark(q.fixed,color.six)
      if (this.centerTrial) {
        line(q.before.corners,color.outer,{closed:true,dashed:true})
        if (q.delta.some(x=>Math.abs(x)>1e-9)) line([q.center,q.fixed],color.active)
      }
      panel((this.centerTrial?q.comparison:q.before).corners,color.four)
      line(q.ray,color.outer)
      const hit=q.before.forward
      if (hit.parameter>1) line([q.ray[1],hit.point],color.blocked,comparison)
      mark(hit.point,hit.parameter>1?color.blocked:color.active)
    }
    if (all || this.focus==="ground") {
      for (const point of seal.supports.a) mark(point,color.blocked)
      line(seal.purchases.a,color.six,outlined)
      seal.purchases.a.forEach((point,i)=>mark(point,i===this.stage && !all?color.active:color.six))
      line(this.source.infrastructure.groundward_to_ceiling,color.outer)
      line(r.sacral_axis,color.active,comparison)
      if (!all) {
        line([r.binding.ground,seat.groundward,a.seat],color.six)
        line([seat.groundward,r.sacral_axis[0]],color.blocked)
      }
    }
    if (all || this.focus==="seam") {
      const trial=seal.trials[this.stage%seal.trials.length]
      for (const [i,box] of seal.stock.floor.entries())
        group.add(envelope(box,trial.encounters.some(e=>e.index===i)?color.blocked:color.outer))
      group.add(envelope(seal.stock.axle,color.six))
      for (const encounter of trial.encounters) line(encounter.a,color.blocked)
      if (!all && this.stage!==3) {
        line(seal.purchases.a,color.six,outlined)
        line(seal.closure,color.four,outlined)
        line(seal.world,color.outer,outlined)
      }
      const [start,through,foot]=trial.a
      line([start,through])
      if (trial.parameter>1) line([through,foot],color.blocked,comparison)
      if (trial.parameter<0) line([start,foot],color.blocked,comparison)
      mark(foot,trial.parameter<0 || trial.margins.here<0?color.blocked:color.six)
    }
    if(this.focus==="fold") {
      const e=r.excursion, {leg,wall,table,target}=this.foldRead()
      const tamp=a.tamping, plane=tamp.planes[this.motion]
      if (plane) {
        line(plane.square.boundary,color.outer,{closed:true,dashed:true})
        panel(plane.out.boundary.slice(0,4),color.six)
        line([plane.square.where,plane.out.where],color.six)
        mark(plane.square.where,color.outer)
        line(tamp.slate,color.active,outlined)
        line(tamp.cage,color.active,outlined)
        line(tamp.bow.sample,color.outer)
        line([tamp.bow.center,tamp.bow.up],color.active)
        line(tamp.wedging.seam,color.six)
        line(tamp.wedging.waist_lower,color.outer,{closed:true,dashed:true})
      } else {
        panel(e.placed,color.six)
        line(e.original,color.outer,{closed:true,dashed:true})
        line([r.eye,e.direct.tip],color.four)
        line([e.direct.tip,e.direct.to],color.blocked,comparison)
        mark(e.direct.tip,color.blocked)
        mark(e.direct.to)
        line([r.eye,r.issuing,e.direct.to],color.six,comparison)
        for(const p of [r.eye,r.issuing,r.binding.ground]) mark(p,color.six)
        line(e.upper,color.outer,outlined)
        line(e.wall[0].corners,color.outer,{closed:true,dashed:true})
      }
      line(wall.corners,color.four,outlined)
      line(e.seam,color.blocked)
      line(e.bar)
      if (edgeModes.includes(this.motion)) {
        const reg=wall.registration
        reg.grips.a.forEach((p,i)=>{
          const ink=reg.margins[i]<-1e-9 ? color.blocked : i ? color.six : color.four
          mark(p,ink)
          line(i ? wall.corners.slice(1,3) : [wall.corners[0],wall.corners[3]],ink)
        })
        line(reg.fixed,color.outer,comparison)
        mark(reg.fixed[1])
        line(gauge.section,color.outer,comparison)
        const hits=a.gauge_return.forward
        if(hits) line(hits.map(h=>h.a),color.active)
      }
      for(const part of e.xt) {
        line(part.points,color.six,outlined)
        if (!plane) continue
        const mesh=part.source_mesh
        for (const indices of mesh.faces) {
          line(indices.map(i=>mesh.vertices[i]),part.trial?color.six:color.four,outlined)
          if (part.trial) line(indices.map(i=>part.trial[i]),color.blocked,outlined)
        }
        line([part.points[0],part.pivot.origin],color.blocked,comparison)
      }
      if (!plane) {
        line(e.post,color.outer)
        line(e.halves.slice(0,2).flatMap(h=>[h.from,h.to]),color.active)
        line(table.rims[0],color.six)
        line([table.center,r.binding.ground,a.seat],color.outer,comparison)
        if(leg) {
          if(this.motion==="reach" && leg!==e.direct) line([leg.from,leg.tip],color.outer,comparison)
          const path=leg===e.direct?[leg.from,leg.tip]:[leg.from,leg.to]
          const dir=vector(path[1]).sub(vector(path[0]))
          group.add(localArrow(dir.clone().normalize(),vector(path[0]),dir.length(),color.active,.16,.09))
        }
      }
      mark(target)
    }
    if(all || this.focus==="fold" || this.focus==="piece" || this.focus==="seated" || this.focus==="sweep") {
      for(const path of [...sw.stock.seat,...sw.stock.axle]) line(path,color.six)
      for(const path of [...sw.piece.lower,...sw.piece.upper]) line(path)
      line([r.eye,r.issuing],color.four,comparison)
    }
    if(this.focus==="sweep") {
      const pose=sw.poses[this.stage]
      for(const rim of pose.rims) line(rim)
      const axis=vector(pose.axis), p=vector(pose.center)
      line([p.clone().sub(axis).toArray(),p.add(axis).toArray()],color.blocked)
      for(let i=0;i<pose.rims[0].length-1;i+=4)
        line(sw.poses.map(step=>step.rims[0][i]),color.outer,comparison)
      line([r.binding.ground,r.binding.table,sw.poses[0].center,a.seat],color.six,comparison)
      line(sw.cylinder,color.six,outlined)
      mark(pose.center)
      mark(pose.sample,color.blocked)
    }
    if(all || this.focus==="gallery") {
      for(const q of sw.wedges) line(q.floor,color.outer)
      if(!all) {
        const q=sw.wedges[this.stage]
        const c=q.courses.a
        const layer=c.layers[this.receiverIndex??0]
        panel(layer.corners)
        if (layer.state==="inside") mark(layer.forward.point)
        if (q.patch.area>0) line(q.patch.vertices,color.active,outlined)
        line([c.eye,c.foot],color.six,comparison)
        line([c.eye,c.center],c.state==="inside"?color.active:color.blocked)

        line(q.floor)
        panel(q.opening)
        line([r.issuing,q.center],color.active,comparison)
        mark(q.center)
        for(const path of [...sw.stock.axle,...sw.stock.landinging]) line(path,color.six)
      }
    }
    if(all || this.focus==="fold" || this.focus==="macaroni" || this.focus==="sweep") {
      line(sw.tube,color.six)
      for(const frame of sw.sections) line(frame.section,color.outer)
      for(let i=0;i<4;i++) line(sw.sections.map(frame=>frame.section[i]),color.outer,comparison)
      if(this.focus==="macaroni") {
        const frame=sw.sections[this.stage%sw.sections.length]
        const pose=this.stage<sw.sections.length?sw.poses[0]:sw.poses.at(-1)
        line(pose.rims[0],color.six)
        line([pose.center,frame.a],color.outer,comparison)
        panel(frame.section,color.active)
        line(frame.opening,color.active)
        line([r.eye,r.issuing])
        for(const hit of [frame.section_hit,frame.opening_hit])
          if(hit) mark(hit.point,hit.inside && hit.parameter>=0 && hit.parameter<=1?color.active:color.blocked)
        const m=a.macaroni.charts.A
        line(m.axle,color.four)
        line(m.candidate,color.blocked,comparison)
        line(m.bellows,color.active)
        panel(m.monitor,color.six)
        panel(m.four_here,color.six)
        line(m.four_endpoints,color.six,comparison)
        for(const face of [...m.glass,...m.monitor_stock]) line(face,color.blocked,outlined)
        panel(m.crossing,color.outer)
        for(const outline of m.outlines) line(outline.corners,color.outer,outlined)
        line(m.door,color.outer,outlined)
        line(m.floor,color.outer)
        line(m.six_return.points,color.outer,comparison)
        for(const ray of [m.eye,m.light]) {
          const end=ray.hit.parameter>0 ? ray.hit.point : vector(ray.origin).add(vector(ray.direction)).toArray()
          line([ray.origin,end],ray.hit.state==="finite face"?color.active:color.blocked,comparison)
          if(ray.hit.point) mark(ray.hit.point,ray.hit.state==="finite face"?color.active:color.blocked)
        }
        mark(m.seat)
        mark(m.sacral,color.six)
        mark(m.w,color.six)
        mark(m.four_c,color.six)
        if(m.target) mark(m.target,color.active)
        for(const cut of [...m.sampled_glass_cuts,...m.sampled_monitor_cuts]) mark(cut.point,color.blocked)
      }
    }
    if(this.focus==="rodding") {
      const pocket=seat.receivers[this.stage]
      panel(pocket.corners)
      line(sw.cylinder,color.outer,outlined)
      line([seat.table,pocket.target,seat.groundward],color.blocked,comparison)
      line([seat.from_here,pocket.target])
      mark(pocket.target)
      mark(seat.groundward,color.six)
    }
    if (all || this.focus==="seated") {
      const ray=this.stage===0?r.outward:r.returning
      const screen=r.binding.squares.find(q=>q.id==="monitor-FOUR-projected-HERE")
      line(screen.placed,color.six,outlined)
      line(r.triangle,color.four,outlined)
      line(r.sacral_axis,color.blocked,comparison)
      line([r.sacral_axis[1],r.eye],color.outer,comparison)
      mark(a.center,color.six)
      if(!all) line(a.screen,color.outer,outlined)
      line([r.post,a.seat,r.eye],color.six)
      line([ray.from,ray.toward])
      mark(ray.from,color.six)
      mark(ray.toward)
      group.add(localArrow(vector(ray.unit),vector(ray.from),ray.extent,color.active,.22,.14))
      mark(r.light,color.blocked)
      line([r.light,vector(r.light).add(vector(on.light.direction)).toArray()],color.blocked,comparison)
    }
    if (this.focus==="squares") {
      for(const q of r.binding.squares) line(q.placed,color.outer,outlined)
      const q=r.binding.squares[this.stage]
      panel(q.placed,color.four)
      if(q.id==="field-side") line(q.original,color.blocked,{closed:true,dashed:true})
      line([r.binding.ground,q.center,r.binding.table],color.six,comparison)
      line([r.eye,r.issuing])
      line(r.binding.circuit,color.six)
      mark(q.center)
      for(const half of Object.values(r.binding.halves))
        for(const h of half.halves) line([h.from,h.toward],color.outer,comparison)
    }
    if (this.focus==="scissors") {
      const step=a.scissors[this.stage]
      line(step.table,color.active)
      panel(step.lower,color.four)
      panel(step.upper)
      line(step.seam)
      mark(step.pivot)
      line([r.binding.ground,r.binding.table,step.pivot],color.six,comparison)
      line([step.pivot,vector(step.pivot).add(vector(step.axis)).toArray()],color.blocked)
    }
    if (this.focus==="pointer") {
      const node=r.point_course[this.stage]
      line([r.issuing,node.tip])
      if(node.extent>6) line([node.tip,node.a],color.blocked,comparison)
      mark(node.a,color.six)
      mark(node.tip)
      mark(r.issuing,color.outer)
      for(const hand of a.macaroni.charts.A.digiting.hands) {
        line(hand.landmarks,color.outer,comparison)
        mark(hand.landmarks.at(-1),color.blocked)
      }
    }
    if (all || this.focus==="body") {
      const g=r.ground_course.A
      const here=r.binding.squares.find(square=>square.id===g.receiver)
      line(here.placed,color.six,outlined)
      line([g.zero,g.center,g.seat],color.six)
      line([g.sacral,g.foot],color.active,comparison)
      line([g.foot,g.center],color.blocked)
      line([g.seat,g.sacral,seat.table],color.outer,comparison)
      for (const point of [g.zero,g.center,g.seat]) mark(point,color.six)
      mark(g.foot,color.blocked)
      mark(g.sacral)
      mark(seat.table)
      mark(this.source.infrastructure.axle.origin,color.blocked)
      for(const r of seat.receivers) line(r.corners,color.six,outlined)
    }
    if (all || this.focus==="optics") {
      panel(a.screen)
      panel(on.crossing.corners,color.four)
      line(a.pivot,color.outer,outlined)
      line([r.issuing,r.civic],color.blocked,comparison)
      const net=this.seatReading?.wall?.cob?.net
      if(net) panel(net.corners,color.four)
      line([a.hinge,a.screen[0]],color.blocked,comparison)
      line(on.bar.endpoints)
      mark(a.center)
      for(const ray of [on.eye,on.light]) {
        const end=ray.hit?.point ?? vector(ray.origin).add(vector(ray.direction)).toArray()
        const ink=ray.hit?.inside && ray.hit.parameter>0 ? color.active : color.blocked
        line([ray.origin,end],ink,comparison)
        mark(end,ink)
      }
    }
    if (all || this.focus==="cloth") {
      panel(a.cloth,color.four)
      a.cloth.forEach(p=>mark(p))
      line([a.seat,a.cup],color.blocked,comparison)
      mark(a.cup,color.blocked)
      mark(a.sacral,color.six)
      for (const r of seat.receivers) line(r.corners,color.six,outlined)
      if(this.seatReading?.wall.cob) {
        const c=this.seatReading.wall.cob
        line(c.reference,color.active,outlined)
        line(c.yt_toward_yt)
        mark(c.pin)
      }
    }
    if (all || this.focus==="course") {
      for(const f of coiling.footings) line(f.aperture,color.six,outlined)
      line(gauge.section,color.active)
      for(const row of chronology) mark(row.point)
      if(chronology.length>1) line(chronology.map(row=>row.point),color.active,comparison)
    }
    if (all || this.focus==="doors") {
      for(const d of a.bearings) line(d.face,color.outer,outlined)
      if (!all) {
        const d=a.bearings[this.door]
        panel(d.face)
        line([d.from,d.first,d.threshold,d.opening.point])
        mark(d.opening.point)
        panel(a.cloth,color.outer)
        mark(d.prepared.point,color.blocked)
        line([d.from,d.prepared.point],color.blocked,comparison)
      }
    }
    if (this.focus==="cards") {
      const path=a.cards[this.card][this.side].world
      line(path)
      mark(path[0],color.six)
      mark(path.at(-1))
    }
    this.atlasBounds = new THREE.Box3().setFromObject(group)
    if (all) for (const p of this.source.volumes.eight) this.atlasBounds.expandByPoint(vector(p))
  }

  view() {
    if (this.section==="diorama" && this.focus) {
      if (this.focus==="gallery" && this.aspect==="eye") {
        const c=this.source.atlas.sweep.wedges[this.stage].courses.a
        return [c.eye,c.center]
      }
      const sphere = this.atlasBounds.getBoundingSphere(new THREE.Sphere())
      const zoom=this.focus==="fold" && this.zoomTarget
      const pivot = zoom?vector(this.foldRead().target):sphere.center
      const sign = this.side==="A"?1:-1
      const axis = {oblique:[.82*sign,.65,sign],front:[0,0,sign],transverse:[sign,0,0],plan:[0,1,.001*sign]}[this.aspect]
      const eye = pivot.clone().addScaledVector(vector(axis).normalize(),zoom?3:Math.max(3,sphere.radius*2.92))
      return [eye.toArray(),pivot.toArray()]
    }
    if (this.section === "on-on") return this.side === "A" ? [[7,4.8,4], [3,2,-1.05]] : [[-1,4.8,4],[3,2,-1.05]]
    if (this.section === "coiling") return this.nativeCoil ? [[3,1.4,3.8], [0,-1.3,0]] : [[6.9,4.7,5.2], [3,2,0.45]]
    if (this.section === "successor") return this.side === "A" ? [[10,8,9], [3.5,4.2,-2]] : [[3.7,0,3],[3,6,-2]]
    if (this.section === "stringing") return this.side === "A" ? [[7.2,4.4,3.5], [3.8,1.65,-1.75]] : [[-1,3.2,-6],[3.8,1.65,-1.75]]
    if (this.seat) return [[5.9, 3.1, -4.5], [3.6, 1.8, -2.6]]
    return this.side === "A" ? [[13, 11, 12], [4, 3.2, -2.5]] : [[-6, 9, -13], [4, 3.2, -2.5]]
  }

  draw() {
    discard(this.group)
    if (this.section === "on-on") return this.drawOnOn()
    if (this.section === "coiling") return this.drawCoiling()
    if (this.section === "successor") return this.drawSuccessor()
    if (this.section === "stringing") return this.drawStringing()
    const {volumes, four, divisions, body, voicing, transverse, ninth, five} = this.source
    this.group.add(envelope(volumes.eight, color.outer), envelope(volumes.six, color.six),
      stroke(four.corners, color.four, outlined), stroke(transverse, color.six),
      stroke(ninth, color.four), stroke(five, color.outer), stroke(voicing, color.six))
    for (const path of body) this.group.add(stroke(path, color.six))
    for (const {horizon} of divisions) this.group.add(stroke(horizon, color.outer, comparison))
    this.cornerObjects = this.source.corners.map((corner, index) => {
      const object = marker(corner.a, this.corner === index ? color.active : color.four, 0.13)
      object.userData.corner = index
      return object
    })
    this.group.add(...this.cornerObjects)
    if (this.corner !== null)
      for (const entry of this.source.chronology) this.group.add(marker(entry.point, color.active, .04))
    if (this.focus) this.drawAtlas()
    if (this.seat) {
      const seat = this.seatReading ?? this.source.seat_back
      const trial = this.wallTrial
      if (trial) {
        const [a,b,c,d] = trial.face
        this.group.add(stroke(trial.table.path,color.four),marker(trial.table.point,color.four,.06),
          stroke(trial.face,color.active,outlined),
          stroke([a,c],color.six,comparison),stroke([b,d],color.six,comparison),
          stroke([trial.from,trial.target],color.active),marker(trial.target,color.active,.075),
          stroke(seat.wall.seam,color.outer),stroke(seat.wall.faces.monitor_near,color.outer,outlined))
        if (trial.ray?.tunnel) {
          const {point,foot,gap} = trial.ray.tunnel
          this.group.add(stroke(seat.wall.tunnel,color.six),stroke(seat.wall.cage,color.four,outlined),
            marker(point,color.blocked,.04))
          if (gap>1e-9) this.group.add(stroke([point,foot],color.blocked,comparison))
        }
        if (trial.ray) {
          const {center,target} = trial.ray
          this.group.add(stroke([center,target],color.six),marker(center,color.outer,.045),marker(target,color.six,.05))
          if (trial.mobile) {
            const {screen,net,camera,eye} = trial.mobile
            this.group.add(stroke(screen,color.active,outlined),stroke(net,color.outer,outlined),
              stroke([camera,target],color.active,comparison),stroke([eye,target],color.outer,comparison))
          }
        }
        if (trial.upper) this.group.add(stroke(trial.upper,color.four,outlined))
        if (trial.room) this.group.add(stroke(trial.room.edges,color.six,outlined))
      }
      for (const wedge of seat.wedgings) this.group.add(stroke(wedge, color.active, outlined))
      for (const wedge of seat.toward_wedgings) this.group.add(stroke(wedge, color.six, outlined))
      this.group.add(marker(seat.here_here, color.six, .05), marker(seat.from_here, color.four, .05),
        marker(seat.over_across, color.active, .03), marker(seat.table, color.outer, .04))
    }
  }

  drawOnOn() {
    if (this.closure) return this.drawClosure()
    const instrument = this.source.on_on
    const reading = this.onOn
    this.group.add(envelope(instrument.six, color.six),
      stroke(instrument.bar.endpoints, color.active),
      stroke(instrument.crossing.corners, color.six, outlined),
      stroke(instrument.half.a, color.four), marker(instrument.from_here, color.four, .065))
    const {eye, light} = instrument
    if (eye.hit?.parameter > 0) this.group.add(stroke([eye.origin, eye.hit.point], color.six),
      marker(eye.hit.point, color.six, .05))
    this.group.add(stroke([light.origin, vector(light.origin).addScaledVector(vector(light.direction), .6).toArray()],
      color.four, comparison))
    for (const footing of this.source.coiling.footings)
      this.group.add(stroke(footing.aperture, color.blocked, outlined))
    this.group.add(marker(this.source.coiling.footings[0].trial.entrance, color.blocked, .06))
    if (reading) {
      this.group.add(stroke(reading.original, color.outer, outlined),
        stroke(reading.section, color.active, outlined), stroke(reading.draw, color.six, comparison),
        stroke(reading.receivers[1].corners, color.six, outlined),
        marker(reading.tail.point, color.six, .06), marker(reading.grip, color.active, .06))
    }
    if (this.barPair) {
      const {prior, corners, contacts, registration, line, directed} = this.barPair
      this.group.add(stroke(registration.fixed,color.outer,comparison),marker(registration.fixed[1],color.active,.045))
      this.group.add(stroke(prior, color.outer, comparison), stroke(corners, color.active, outlined))
      if (line?.ordinary && !line.comparison.ordered_equal)
        this.group.add(stroke([...line.ordinary, line.ordinary[0]], color.six, comparison))
      if (directed) {
        const {from_field, groundward, field_side} = directed.charts.A
        this.group.add(stroke(field_side,color.outer,outlined),stroke(groundward,color.six,outlined),
          stroke([from_field.from,from_field.toward],color.six,comparison))
        if (from_field.point) this.group.add(marker(from_field.point,from_field.finite?color.six:color.blocked,.065))
      }
      for (const [i, contact] of contacts.entries()) {
        const ink = i ? color.six : color.four
        this.group.add(marker(contact.point, ink, .065),
          stroke(i ? [corners[1], corners[2]] : [corners[0], corners[3]], ink))
      }
    }
    if (this.tableReference) {
      const {marks, from, toward} = this.tableReference.charts.A
      this.group.add(stroke([from,toward],color.six))
      for (const mark of marks)
        this.group.add(marker(mark.point,mark.id === this.tableReference.from?color.active:color.six,.052))
    }
    if (this.onOnPreview) this.group.add(marker(this.onOnPreview, color.active, .055))
  }

  drawClosure() {
    const {fit, selected, light, encompassing, letter: address, facets, facet_direction, body_regard, head_turn} = this.closure
    if (body_regard) {
      const body = encompassing.body
      const pose = body.regards[head_turn]
      this.group.add(envelope(body.air_course.cushionTrial, color.four), marker(body.sacral, color.active, .045),
        marker(body.head.projected.point, color.four, .045), stroke(encompassing.road.path, color.six),
        stroke([pose.hips.left, pose.sacral, pose.hips.right], color.active),
        stroke([pose.sacral, pose.eye.origin], color.active), marker(pose.eye.origin, color.four, .04),
        stroke([body.retained_tail.from, body.retained_tail.point], color.six, comparison))
      for (const path of body.windbag.paths) this.group.add(stroke(path, color.outer))
      for (const port of body.air_course.windbagPorts) this.group.add(marker(port, color.four, .025))
      return
    }
    if (facet_direction) {
      const {from, toward, origin, hit} = facets[facet_direction]
      this.group.add(stroke(from.corners, color.six, outlined), stroke(toward.corners, color.active, outlined),
        stroke(facets.line, color.four), stroke([origin, hit.point], color.six, comparison),
        marker(hit.point, color.active, .035))
      return
    }
    for (const {opening, outside} of fit.interfaces)
      this.group.add(stroke(opening, color.four, outlined), stroke(outside, color.outer, outlined))
    const sequence = this.closure.sequence
    const fitted = sequence ? [
      [sequence.trial_neighbour.poses.standing.a, color.outer],
      [sequence.trial_neighbour.poses.incoming.a, color.active]
    ] : Object.entries(fit.carriers).map(([key, carrier]) =>
      [carrier.section, key === selected ? color.active : color.blocked])
    for (const [[near, far], ink] of fitted) {
      this.group.add(stroke(near, ink, outlined), stroke(far, ink, outlined))
      for (let i = 0; i < near.length; i++) this.group.add(stroke([near[i], far[i]], ink))
    }
    if (sequence) {
      const {line} = sequence.framing.cob
      this.group.add(stroke(line.a, color.six, comparison))
    }
    this.group.add(stroke([light.light_origin, light.a], color.six, comparison),
      marker(light.a, color.six, .02), marker(fit.a, color.four, .015))
    const letter = encompassing.letters.find(item => item.index === address)
    this.group.add(stroke(encompassing.road.path, color.six, comparison),
      stroke(letter.authored_path, color.active), marker(letter.glyph.a, color.four, .04))
  }

  drawCoiling() {
    const {coiling} = this.source
    const selected = coiling.footings[this.footing]
    if (this.nativeCoil) {
      this.group.add(stroke(coiling.native.map(station => station.point), color.six))
      for (const frame of coiling.reverse) this.group.add(stroke(frame.xt_to_xt, color.outer))
      for (const address of this.stations)
        this.group.add(marker(coiling.native[address].point, color.active, .045))
      this.group.add(marker(selected.native.point, color.four, .055))
      return
    }
    this.group.add(stroke([[3,0,0], selected.trial.entrance], color.outer, comparison))
    for (const footing of coiling.footings) {
      this.group.add(stroke(footing.trial.points, footing === selected ? color.active : color.six),
        stroke(footing.aperture, color.blocked, outlined))
    }
    this.group.add(marker(selected.trial.entrance, color.blocked, .06))
    for (let i = 1; i <= this.counts[this.footing]; i++)
      this.group.add(marker(selected.trial.points[i * 2], color.outer, .035))
  }

  drawSuccessor() {
    const {successor} = this.source
    const [floor, closure, opening, nextCeiling] = successor.offices
    const chart = this.side.toLowerCase()
    const office = successor.offices.find(item => item.key === this.framingOffice)
    this.group.add(stroke(floor[chart].corners, color.six, outlined),
      stroke(closure[chart].corners, this.ceiling ? color.active : color.outer, outlined))
    if (successor.recorded_landing) {
      for (const [index, point] of floor[chart].corners.entries()) {
        const ceiling = closure[chart].corners.at(-1 - index)
        this.group.add(stroke([point, ceiling], color.six, comparison))
      }
      this.group.add(marker(floor[chart].center, color.active, .06))
      for (const footing of successor.next_footings) {
        for (const face of footing[chart]) this.group.add(stroke(face, color.four, outlined))
      }
    }
    if (this.flooring)
      this.group.add(stroke(opening[chart].corners, color.six, {closed: true, dashed: true}),
        stroke(nextCeiling[chart].corners, color.six, outlined))
    if (office) this.group.add(stroke(office[chart].corners, color.active, outlined))
    if (this.ceilingProspect) {
      const section = this.ceilingProspect.section
      this.group.add(stroke(this.side === "A" ? section.path : section.path_b, color.four, comparison))
    }
    for (const pocket of successor.pockets)
      this.group.add(marker(pocket.center, this.electedPockets.has(pocket.key) ? color.active : color.outer, .075))
  }

  seamReading() {
    const seams = this.source.material.seams
    return this.segment === "contact" ? seams.contacts[0] : seams.closestSubsequentQuarterSegment
  }

  drawStringing() {
    const {material} = this.source
    this.group.add(stroke(material.seams.bar, color.four), stroke(material.table.tablePath, color.six))
    for (const path of material.body) this.group.add(stroke(path, color.outer))
    for (const shape of [...material.floor, ...material.mixing]) this.group.add(stroke(shape.points, color.outer))
    if (material.section) {
      this.group.add(stroke(material.section.path, color.six), stroke(material.section.toes, color.active, comparison))
      for (const path of material.section.ribbon) this.group.add(stroke(path, color.four))
    }
    if (material.acquired?.path) this.group.add(stroke(material.acquired.path, color.active))
    const seam = this.seamReading()
    this.group.add(marker(seam.point, this.segment === "contact" ? color.active : color.blocked, .058))
  }

  read() {
    const {source, volumes, divisions, chronology, purchasing, table, gauge} = this.source
    const seat = this.seatReading ?? this.source.seat_back
    if (this.section === "on-on") {
      const reading = this.onOn
      const pair = this.barPair
      const signed = n => n > 0 ? "+" + n : String(n)
      const line = pair?.line
      const comparison = line?.comparison
      const directed = pair?.directed?.charts[pair.side]
      const xyz = p => "["+p.map(n=>n.toFixed(6)).join(", ")+"]"
      const seam = pair?.seam_preview
      const wobble = seam ? ` · Local SEAM preview axis ${xyz(seam.axis)} · ` +
        seam.edges.map(edge => `${edge.office} edge · station ${edge.station} · displacement ${edge.displacement.map(xyz).join(" / ")}`).join(" · ") +
        ` · inverse residual ${seam.inverse_residual.toExponential(2)} · loaded response held.` : ""
      const field = directed?.from_field
      const direction = field && ` · Field Side ${xyz(field.from)} → Groundward ${xyz(field.toward)}`+
        ` · n·d ${field.incidence.toFixed(6)}`+
        (field.point ? ` · t ${field.parameter.toFixed(9)} · UV ${xyz(field.uv)} · ${field.finite?"finite cut":"finite MISS"}` : " · parallel")+
        ` · ${pair.directed.why}`
      const election = line && (comparison ?
        ` · Separately prepared ${line.source.pocket} [${line.source.address}] after TURN ${line.source.preceding} · ` +
          (comparison.ordered_equal ? "exact ordered corners" :
            `maximum ordered corner gap ${comparison.maximum.toFixed(9)} EX-TENTS`) :
        " · No ordinary Cross is currently prepared.")
      const paired = pair && `PRETEND · ${pair.side} · ${pair.subject.pocket} [${pair.subject.address}] · TURN ${pair.subject.turn} · ` +
        `L ${signed(pair.contacts[0].delta)} · R ${signed(pair.contacts[1].delta)} · common ${signed(pair.common)} · differential ${signed(pair.differential)} stations · IDs ${pair.contacts.map(c=>c.id).join("/")} · receiver ${pair.receiver_revision} · Release either to return. ` + wallReading(pair.registration,pair.side.toLowerCase()) +
        (pair.wedging ? " · WEDGING IS RE-STEPPING · seated occasion "+pair.wedging.binding.seated+
          " · "+pair.wedging.binding.pocket+" · FOUR separation "+pair.wedging.separation.toFixed(6)+" · two contacts for Regarding only. XT stock coupling held." : "") +
        " · Same grip references on "+(pair.side==="A"?"B":"A")+" "+
        pair.registration.grips[pair.side==="A"?"b":"a"].map(p=>"["+p.map(n=>n.toFixed(3)).join(", ")+"]").join(" / ") +
        wobble + (direction ?? "") +
        (line ? election + ` · Signed stations ${line.ordered_stations.join(" / ")}. ${line.refusal}` : "")
      return {mode: "framing", section: this.section, source, side: this.side, pair,
        instrument: this.source.on_on, readback: reading, refused: this.onOnRefusal, closure: this.closure,
        table_reference: this.tableReference ?? null,
        scan: this.scan ?? null,
        occupied: this.source.coiling.interference,
        status: paired ?? this.onOnRefusal ?? (this.closure ? "Shared Ceiling and approaching Flooring · trial fit at the signed boundary." : reading ?
          `ON-ON station ${reading.station} · ${reading.fold}° · ${reading.reading}` :
          "FROM HERE · Draw along the gold Bar or use the station controls. For PRETEND, hold opposite halves with two fingers and slide either or both. Release to return.")}
    }
    if (this.section === "coiling") {
      const {coiling} = this.source
      const foot = coiling.footings[this.footing]
      const footings = coiling.footings.map((item, i) => ({id: item.id, extent: item.extent,
        inherited: item.lanterns, present: this.counts[i], awake: item.awake, acquired: item.acquired}))
      const appointment = coiling.appointments[this.counts[this.footing]]
      return {mode: "framing", section: this.section, source, reference: coiling.source,
        selected: foot.id, selectedIndex: this.footing, footings, hold: this.hold, condition: this.condition,
        fashionable: this.condition === "unclasped" ? coilingRelations.filter(relation => relation !== this.hold) : [],
        nativeClasped: coiling.native_clasped, extent: coiling.extent, alternative: this.dimension,
        relations: this.stations.map(index => coiling.native[index]),
        objective: coiling.native[this.stations[2]], progress: foot.native,
        interference: coiling.interference, nativePresence: coiling.native_presence, nativeCoil: this.nativeCoil,
        appointments: {footings, contraption: "YELLOW · signed whole-Contraption Lanterning configuration required"},
        filed_trial: coiling.filed_trials[this.footing],
        signed_intervals: coiling.signed_intervals,
        chart: this.side,
        status: this.refusal ?? `${foot.id} · ${appointment.label} present · sleeping · ${appointment.inscription} ` +
          `Prepared sample ${foot.station} toward source station ${this.stations[2]}. Holding ${this.hold.toUpperCase()}. ` +
          `Framing extent ${this.dimension} comparison. Trial common aperture refused. Little ROUNDING Footing counts are voluntary. Whole-Contraption Lanterning · YELLOW.`}
    }
    if (this.section === "successor") {
      const successor = this.source.successor
      return {mode: "framing", section: this.section, source, side: this.side,
        inherited: successor.inherited_room, priorTurn: successor.prior_turn,
        offices: successor.offices, electedOffice: this.framingOffice, prospect: this.ceilingProspect,
        ceiling: {...successor.ceiling, prepared: this.ceiling},
        opening: {...successor.opening, prepared: this.flooring}, acquired: successor.acquired,
        landinging: successor.recorded_landing, nextFootings: successor.next_footings,
        localOut: successor.local_out, localUp: successor.local_up,
        preparedCount: this.electedPockets.size,
        pockets: successor.pockets.map(pocket => ({...pocket, elected: this.electedPockets.has(pocket.key)})),
        status: (successor.computational_framing?.standing === "acquired" &&
          successor.computational_framing.actualAcquired === false ?
          "Computational framing recorded. Actual material acquisition HELD · Flooring receipt absent. " : "") +
          `Ceiling ${this.ceiling ? "prepared" : "available"} · succeeding Flooring ${this.flooring ? "prepared" : "available"}. ` +
          `${this.electedPockets.size} elected Pocketings. Local OUT reference ${successor.local_out.id}. ` +
          "UP ONE receiving fit remains open."}
    }
    if (this.section === "stringing") {
      const material = this.source.material
      const returned = material.returned_section
      const signed = returned?.charts[this.side]
      const point = p => p.map(x => x.toFixed(6)).join(", ")
      const reference = signed ?
        ` Filed ${this.side} · ${returned.pocket} · opening ${returned.opening} · ${returned.phase} · ` +
        `File ${returned.file.id} @ ${returned.file.revision} · occurrence ${returned.occurrence}. ` +
        `Source ${returned.section.sourceInterval.join(" → ")} · developed ${returned.section.developedInterval.join(" → ")}. ` +
        `Leading Toe [${point(signed.leading)}] TOWARD trailing Toe [${point(signed.trailing)}]. ` +
        `Section end [${point(signed.section_end)}]. Tail direction [${point(signed.direction)}]. ` +
        `Filed return [${point(signed.filed_return)}]. Next purchase reference at Tail [${point(signed.terminal)}]. ` +
        "Landinging and next physical Toe held. No material taken." :
        " No qualified returned section. Next purchase held."
      const calibration = returned?.wall_calibration
      const face = calibration?.charts[this.side]
      const wall = face ?
        ` Wall · Card SIX · ${face.card} · first leg ${calibration.wall.legs[0].knownExtent.toFixed(6)}. ` +
        `Anchor TURN ${calibration.index[0]} · opened ${calibration.opened_at} · ` +
        `chord ${calibration.chord.toFixed(6)} · developed ${calibration.developed.toFixed(6)} · ` +
        `SEVEN remaining ${calibration.seven.remaining.toFixed(6)} · fraction ${calibration.seven.humanFraction ?? "unelected"}. ` +
        `Projected Toes [${point(face.projected_leading)}] → [${point(face.projected_trailing)}]. ` +
        `Inherited point [${point(face.inherited)}]. Wall alignment held.` :
        " No verified Wall calibration for this occurrence."
      const opening = calibration?.receiver
      const frame = opening?.charts[this.side]
      const receiver = frame ?
        ` Door ${opening.door} · confirmation ${opening.confirmation} · pivot ${opening.pivot}°. ` +
        `Groundward ZERO depth to aperture ${opening.zero_plane_depth.toFixed(6)}. ` +
        `Cup reference [${point(frame.registration.cup)}] · Collar [${point(frame.registration.collar)}]. ` +
        `Ordered Cloth ${frame.registration.transported.map(p => "[" + point(p) + "]").join(" → ")}. ` +
        "Cup placement unverified. Receiver election and rear frame held." :
        " No verified opening receiver."
      const election = material.wall_election
      const prospective = election ?
        ` Prospective Wall from TURN ${election.from} · ${election.pocket} [${election.address}] · ` +
        `fraction ${election.fraction} · origin [${point(election.origin[this.side])}]. No acquisition.` :
        " No qualified prospective Wall election."
      const transfer = material.terminal_transport
      const native = material.acquired ? `TURN ${material.acquired.turn}` : "Prepared material account"
      return {mode: "framing", section: this.section, source, side: this.side,
        material, seam: this.seamReading(), snapshot: this.snapshot, occasion: this.source.draft_occasion,
        status: `${native} · ${material.pocket ?? "available before confirmed Pocketing"} · ` +
          (this.segment === "contact" ? "Working S-E-A-M contact." : "Subsequent finite working-line miss.") +
          (this.snapshot ? ` Snapshot ${this.snapshot.source} elected.` : "") +
          (transfer ? ` Terminal Bearinging · TURN ${transfer.terminal.turn} → ${transfer.head.turn} · ` +
            `${transfer.charts[this.side].signed_degrees.toFixed(6)}° · computational receipt.` : "") +
          " Installed Valve and receiving fit remain open." + reference + wall + receiver + prospective}
    }
    const corner = this.source.corners[this.corner]
    const receiver = seat.receivers.find(item => item.key === seat.pocket)
    const ref = seat.reference
    const signedRef = ref?.charts[this.side]
    const xyz = p => p.map(x => x.toFixed(6)).join(", ")
    const measure = seat.measurement
    const pose = measure?.charts[this.side]
    const cup = signedRef?.cup_reference
    const measured = pose ?
      `SIX ${measure.six} ${measure.unit} · THREE ${measure.half} · EIGHT ${measure.eight}. ` +
      `Eye range ${measure.range.toFixed(6)} ${measure.unit} · ${measure.plane ? "Pocketing plane" : "chosen range"}. ` +
      `Room [${xyz(pose.room)}] ${measure.unit} · native [${xyz(pose.native)}] · inverse A [${xyz(pose.inverse)}]. ` : ""
    const annex = signedRef ?
      measured +
      `NINTH Observationing Annex · whole Computatorium · ${this.side} · ${ref.source} [${ref.address}]. ` +
      `Origin [${xyz(signedRef.origin)}] · inverse [${xyz(signedRef.inverse)}]. ` +
      `FROM HERE · UP BY ${ref.up_by.toFixed(6)} · OUT BY ${ref.out_by.toFixed(6)}. ` +
      `Eye range ${signedRef.eye_range.toFixed(6)} · bearing ${signedRef.bearing.toFixed(6)}°. ` +
      `Seat to Cup · UP BY ${cup.up_by.toFixed(6)} · OUT BY ${cup.out_by.toFixed(6)}. ` +
      "Monitor alone gives no depth. PRETEND only. No Cup placement. " : ""
    const ordered = this.reverseCourse ? chronology.slice().reverse() : chronology
    const pointKey = this.side === "A" ? "point" : "reciprocal_point"
    return {mode: "framing", section: this.section, source, side: this.side, volumes, divisions,
      corner: corner && {location: corner.location, office: corner.office, point: corner[this.side.toLowerCase()]},
      chronology: ordered.map(entry => ({...entry, regard_point: entry[pointKey]})),
      chronologyOrder: this.reverseCourse ? "reverse" : "forward",
      atlas: this.atlasRead(),
      infrastructure: this.source.infrastructure,
      seat: this.seat ? seat : null, purchasing, table, gauge,
      seventh: this.source.seventh[this.side],
      status: this.seat ? this.seatRefusal ?? (this.seatReading
        ? `HERE-HERE · Pocketing ${receiver.ordinal} · signed Seat depth ${receiver.signed_seat_depth.toFixed(3)}. ` +
          annex + `Flat diagonal √2 · finite Seat chord ${seat.seat_chord.toFixed(6)}. ` +
          "The direct Seat-back rays and opaque Monitor refuse mounted transfer."
        : "Seat-back · two WEDGINGS · Regard an elected Pocketing from the held FROM HERE.") :
        corner ? `${corner.location} · ${corner.office} · ${chronology.length ? "signed TURN history" : "no signed TURN in this Holding"}.` :
          "FOUR Resolutioning · SIX RE-STEPPING · EIGHT enclosure. Table quarter divisions and midplane retain their signed World coordinates."}
  }
}
