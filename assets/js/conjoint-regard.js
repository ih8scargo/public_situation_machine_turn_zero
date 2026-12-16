// Coordinates are chart-local. The source basis keeps the displayed World
// plan stable when the Human requests the reciprocal expression.
const ink="#17384b", teal="#087366", rust="#ae431f", plum="#794789", grey="#677a80"
const dot=(a,b)=>a.reduce((s,x,i)=>s+x*b[i],0)
const sub=(a,b)=>a.map((x,i)=>x-b[i])
const fmt=n=>Number(n.toFixed(6))
const point=p=>"["+p.map(fmt).join(", ")+"]"
const label=(x,y,s,color=ink)=>`<text x="${x}" y="${y}" fill="${color}">${s}</text>`
const line=(points,color,w=2)=>`<polyline points="${points.map(p=>p.map(fmt).join(",")).join(" ")}" fill="none" stroke="${color}" stroke-width="${w}"/>`
const mark=([x,y],c)=>`<circle cx="${fmt(x)}" cy="${fmt(y)}" r="4" fill="${c}" stroke="white"/>`
const incidence=h=>!h?"parallel":(h.parameter<=0?"behind":h.inside?"forward interior":"forward outside")+
  " · t "+fmt(h.parameter)+" · UV "+point(h.uv)
const close=ps=>[...ps,ps[0]]

// Project into the actual ordered target. The independent axes may have
// different extents, including the narrow prepared Cloth.
export function coordinates([a,b,,d],p) {
  return [b,d].map(q=>{
    const e=sub(q,a)
    return dot(sub(p,a),e)/dot(e,e)
  })
}

export function drawing(d,screen) {
  const {camera:c,axes,cloth,current}=d
  if(!c) return ""
  const plan=p=>{
    const r=sub(p,c.from)
    return [147+23*dot(axes[0],r),164-23*dot(axes[2],r)]
  }
  const region=current?.clip.region
  const uv=([x,y])=>[324+210*x,272-210*y]
  const pieces=[label(16,26,"World plan · +Z up"),label(321,26,"Acquired Screen",plum)]
  for(const o of d.openings) {
    const [a,b]=o.face.map(plan)
    const color=o.id===c.id?teal:grey
    pieces.push(line([a,b],color,4),label(136+(a[0]+b[0]-294)*.59,169+(a[1]+b[1]-328)*.59,
      Number(o.id.split("/").pop()),color))
  }
  pieces.push(line([c.from,c.opening.point].map(plan),teal,2.5),
    ...[c.from,c.first,c.threshold].map(p=>mark(plan(p),teal)),
    line(cloth.map(plan),rust,3))
  if(current?.cloth) pieces.push(line(close(current.cloth.points).map(plan),plum,2))
  if(region) {
    const ps=region.polygon.map(p=>uv(coordinates(screen,p)))
    pieces.push(line(close(screen.map(p=>uv(coordinates(screen,p)))),plum),
      `<polygon points="${ps.map(p=>p.map(fmt).join(",")).join(" ")}" fill="${teal}" fill-opacity=".38" stroke="${teal}"/>`,
      mark(uv(region.endpoint.uv),teal))
  } else pieces.push(label(321,142,"Section unavailable",grey),label(321,170,"No selected ray",grey))
  pieces.push(label(16,323,"Eye → FIRST → threshold",teal),label(321,323,"Cloth · prepared",rust))
  if(current?.cloth) pieces.push(label(321,347,"Cloth · Collar",plum))
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 560 362" width="100%" role="img" aria-label="Door bearing, Sail Cloth plan and conditional NINTH Screen region" font-family="system-ui,sans-serif" font-size="16"><rect width="560" height="362" fill="#f8f6ef"/>${pieces.join("")}</svg>`
}

export function showStation(item,d) {
  const station=d.stations[Number(item("helical").value)]
  item("step").textContent=[
    "Station "+station.index,station.degrees+"°",point(station.point.regarded),
    "Tangent "+point(station.basis[1]),"Helix curvature "+fmt(d.coiling.curvature),
    station.gallery===null?"Beyond retained Gallery · FOR Projectioning by both Tuple Ships":"Gallery /"+station.gallery,
    station.step?"Eye and translated Light step "+station.step.ray_step.toFixed(9):"Departure",
    "No WEDGING or time assignment."
  ].join(" · ")
}

export function showConjoint(item,{conjoint:d,purchase,receiver}) {
  const {camera:c,current:r,chart,zero:z}=d
  const resolution=z.signed_resolution
  const clip=r?.clip
  const section=clip?.region
  const transport=r?.cloth
  item("comparison").hidden=false
  item("opening").textContent=c?
    c.id+" · "+chart+" · conditional yaw "+fmt(c.yaw)+"° · opening "+incidence(c.opening):
    "YELLOW · signed door frame unavailable."
  item("field").innerHTML=drawing(d,receiver?.corners)
  item("cloth").textContent=(c?"Prepared Cloth · "+incidence(c.prepared)+". ":"")+
    (transport?"Collar from TURN "+transport.opened+" · "+incidence(transport.conditional)+". ":"")+
    "YELLOW · no supporting or Fashioning role assigned by this comparison."
  item("region").textContent=section?
    "TURN "+r.turn+" · carried phase "+r.phase.carried+" · NINTH through VII · Screen area "+
      section.area.toFixed(9)+" · transit "+section.transit.parameter.toFixed(9)+
      " · Groundward rail "+incidence(clip.rail_hit)+". Conditional region only. Seated ray and Table support YELLOW.":
    r?"No qualified finite NINTH section.":"No current acquisition for this read. FOUR remains prospective."
  const rows=[
    d.source+" · "+d.tuple.join(" · ")+" Tuple positions, no assigned segment.",
    "Groundward "+point(d.ground)+" · Seat "+point(d.seat)+" · sacral "+point(z.lower.bodily.sacral)+
      " · Machine ZERO "+point(d.machine),
    "Upper Eye "+point(z.upper.native_eye)+" · Light offset "+point(d.offset)+" · lower Standing retained.",
    "Fixed Camera "+point(d.fixed)+" · available Bar "+d.visible_bar.join(", "),
    "Prepared Cloth "+d.cloth.map(point).join(" → ")+". SEVENTH "+resolution.prepared+"° → "+
      resolution.appointed_seventh+"° · signed change "+fmt(chart==="A"?resolution.difference:resolution.reciprocal)+"° once."
  ]
  if(c) rows.unshift("Eye "+point(c.from)+" → FIRST "+point(c.first)+" → threshold "+point(c.threshold),
    "U, V, N "+c.basis.map(point).join(" · ")+". Trial LOCK → arrival "+c.arrival.yaw+"° / "+
      c.arrival.distance+" → Return "+fmt(c.return.yaw)+"° / "+c.return.distance+".")
  const coil=d.coiling
  rows.push("Gallery to "+coil.station+" · gap "+coil.gap.toFixed(9)+" · filed tangent "+point(coil.tangent)+
    " · helix radius "+coil.radius+" · pitch "+coil.pitch+". No mounted continuation.")
  if(d.pending) rows.push("PENDING UN-BUTTONING · saved election at Cross LOCK. No release by Regarding.")
  if(!r) rows.push("No acquired Buttoning shown. Gallery disposition remains available.")
  for(const trial of d.corners) rows.push(
    trial.id+" · "+trial.source+" · boundary "+point(trial.corner)+" · aperture "+point(trial.size)+
    " · "+(chart==="A"?"registered A ray":"B corner toward center")+" · receiver "+incidence(trial.receiver)+
    (trial.margin===null?"":" · signed margin "+fmt(trial.margin)))
  if(r) {
    const {tunnel:t,buttoning:opening,paired}=r
    if(opening){
      rows.push("Buttoning · "+opening.pocket+" opened on TURN "+opening.opened+
        " · finite Wall "+point(opening.extent)+" · center "+point(opening.center),
        "SECOND XT locality "+opening.vertices.map(point).join(" → ")+
        ". B is the furnishing COB in this course. Chart B alone supplies no other owner.",
        "Leading Cage vertices · depth / lateral margin to the Wall "+
        opening.cap.map(p=>fmt(p.depth)+" / "+fmt(p.margin)).join(" · ")+
        ". Material fit and protected UN-BUTTONING held.")
    } else rows.push("No matching saved Buttoning at the opening. No release or material fit inferred.")
    if(paired){
      const {origin,receiving,rail,cage,twist}=paired
      rows.push("Originating Cup "+point(origin.cup)+" · "+rail+" · length "+paired.length+
        " · signed tangent "+point(origin.tangent),
        "Receiving Collar "+point(receiving.collar)+" · transported tangent "+point(receiving.tangent)+
        ". Independent receiving Cup and Cloth mounting YELLOW.",
        cage.id+" · interval "+point(cage.interval)+" · ordered cap "+cage.from.vertices.map(point).join(" → ")+
        " · normal "+point(cage.from.normal)+". Mounted triangle and letter phase YELLOW.",
        "RE-SOUNDING "+twist.degrees+"° · no applied roll or elected hand."+
        (twist.trials?" Midpoint alternatives "+point(twist.trials.positive_midpoint)+" and "+
          point(twist.trials.negative_midpoint)+".":""))
    }
    rows.push(t?t.office+" · Tunnel opened on TURN "+t.opened+" · "+t.source+" · invariant SIX "+
      t.invariant.map(row=>row.key+" "+point(row.face.center)).join(" · ")+
      " · prepared fraction "+(r.phase.prepared??"unelected")+" · carried "+r.phase.carried:
      "YELLOW · no matching furnished Tunnel source.")
    rows.push("Signed receiver "+receiver.corners.map(point).join(" → ")+
      " · SECOND XT edge "+receiver.second_xt.map(point).join(" → ")+
      ". Face comparison only. Independent B, ordered transfer and Standing ALONG THROUGH held.")
    const {accounts:a,tail}=r
    rows.push("TURN "+r.turn+" · TERM "+a.revision+" · "+a.pocket+" "+point(a.address)+" · "+a.letter,
      "Ordinary Table "+a.table_door+" · authenticated File and Pointer · "+a.pocket+" · independent of the Camera trial.",
      "Stringing "+a.stringing.extent+" reserved once · "+a.marks+" marks · developed Road "+
      a.developed.toFixed(9)+". Physical issue, gathering and securing held.",
      "Actual final Road segment "+point(tail.from)+" → "+point(tail.point)+" · direction "+point(tail.direction))
    const k=purchase.continuity
    if(k?.previous) rows.push("Prior Tail "+point(k.previous.tail)+" → PINNING and purchase FROM "+
      point(k.purchase_from)+" · reliable HERE "+point(k.current.here))
    if(transport) {
      rows.push(transport.source+" · ordered Collar purchases "+transport.points.map(point).join(" → ")+
        " · inverse error "+transport.inverse.toExponential(2))
      for(const [key,title] of [["xtToXt","XT to XT"],["xtTowardYt","XT toward YT from HERE"],
        ["ytTowardYt","YT toward YT from THERE"],["ytToXt","YT to XT · prepared reverse"]])
        rows.push(title+" · "+transport.references[key].map(point).join(" → "))
      rows.push("Collar direction residual "+transport.residual.toExponential(2)+". Groundward fitting YELLOW.")
    }
  }
  item("accounts").replaceChildren(...rows.map(text=>{
    const li=document.createElement("li")
    li.textContent=text
    return li
  }))
  item("helical").max=d.stations.length-1
  showStation(item,d)
  const gauge=r?.gauge
  item("wedging").hidden=!gauge
  if(gauge) {
    item("wedge-extent").value=gauge.entered??""
    item("variance").textContent=(gauge.refusal||"")+" Available "+gauge.available.toFixed(9)+
      " · chord "+gauge.particular.three.reliable.toFixed(9)+" · projected "+gauge.particular.three.projected.toFixed(9)+
      (gauge.entered===null?" · prospective":" · reversible trial")
  }
}
