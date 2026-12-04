import witness from "../../../docs/architecture/inspectioning/one-working-machine/seventeenth-d-browser.json"
import {composePerspective,views} from "../../../docs/architecture/inspectioning/one-working-machine/seventeenth-b-perspectives.mjs"

const subject = "material-throughing"
const scope = "17d-pose"
const choice = "17d-specimen"
const titles = {plan:"Plan",elevation:"Elevation",section:"Perpendicular Sectioning"}
const format = value => String(Number(value.toFixed(6))).replace("-","−")
const coordinate = point => point ? "(" + point.map(format).join(", ") + ")" : "awaiting qualification"
const {events,specimens,source:common} = witness
const frozenMoment = (id,specimen) => {
  const event=events.find(event=>event.id===id)
  const chosen=specimens[specimen].poses[id]
  return {...event,...chosen,layers:{...event.layers,...chosen.layers,fixed:common.fixed,
    body:event.body.paths,bodyParticular:event.body.changed}}
}
const selected = id => events.some(event=>event.id===id)
const available = id => Object.hasOwn(specimens,id)

export const frozenRegarding = {
  selectFrozenFromURL(registration) {
    const params = new URL(location.href).searchParams
    const id = params.get(scope)
    const specimen = params.get(choice)
    this.frozenTurn = registration.subject===subject && selected(id) && available(specimen)
      ? {id,specimen} : null
  },

  useFrozenTurn(action) {
    if (this.reciprocal?.registration.subject!==subject) return false
    switch (action.fourteenthAction) {
      case "seventeenth-b-frozen-open":
        this.frozenTurn={id:"rest",specimen:"six"}
        return true
      case "seventeenth-b-frozen-leave":
        this.frozenTurn=null
        {
          const url=new URL(location.href)
          url.searchParams.delete(scope)
          url.searchParams.delete(choice)
          history.replaceState(history.state,"",url)
        }
        return true
      case "seventeenth-b-frozen-pose":
        if (this.frozenTurn && selected(action.pose)) this.frozenTurn.id=action.pose
        return true
      case "seventeenth-b-frozen-specimen":
        if (this.frozenTurn && available(action.specimen)) this.frozenTurn.specimen=action.specimen
        return true
      default:
        return false
    }
  },

  frozenLink(url) {
    const parsed=new URL(url,location.href)
    parsed.searchParams.set(scope,this.frozenTurn.id)
    parsed.searchParams.set(choice,this.frozenTurn.specimen)
    return parsed.pathname+parsed.search
  },

  drawFrozenTurn(canvas,{graphic,line,ellipseProjection}) {
    const {id,specimen}=this.frozenTurn
    const pose=frozenMoment(id,specimen)
    const role=this.role
    const {registration,view}=this.reciprocal
    const {layers}=pose
    const displayed=(role==="ft" ? layers.specimen : layers.projected)[0]
    const origin=role==="ft" ? common.pittoning : common.tableOrigin
    const project=composePerspective({view,role,origin,registered:[displayed,...layers.seven]})
    const neutral=frozenMoment("rest",specimen).layers
    const terminal=frozenMoment("standing",specimen).layers
    const coordinates=ellipseProjection(project,[...layers.fixed,...neutral.specimen,...neutral.projected,
      ...terminal.specimen,...terminal.projected],false)
    const group=graphic("g",{id:"seventeenth-d-frozen-aperture","clip-path":"url(#fourteenth-circle)",
      "data-pose":id,"data-specimen":specimen,"data-scene":pose.scene,"data-regard":role,"data-view":view,
      "data-reference":registration.address,"data-term":common.material.term,"data-turn":common.material.turn,
      "data-b-qualified":String(pose.b.qualified),
      "data-b-placement":JSON.stringify(pose.b.placement?.[0] ?? null),
      "data-invariant-camera":JSON.stringify(common.invariantCamera)})
    group.append(graphic("circle",{cx:300,cy:300,r:219,class:"seventeenth-b-field"}))
    const trace=(name,paths)=>line(group,paths,coordinates,{class:"seventeenth-d-trace "+name,"data-layer":name})
    trace("fixed",layers.fixed)
    trace("body",layers.body)
    trace("body-particular",layers.bodyParticular)
    trace("seven",layers.seven)
    trace("lip",role==="ft" ? layers.folding : layers.tableCOB)
    trace("material",role==="ft" ? layers.specimen : layers.projected)
    trace("authored",layers.material)
    trace("consequent",layers.qualified)
    trace("section",project.section)
    group.append(graphic("text",{x:300,y:457,class:"seventeenth-b-caption"},titles[view]))
    canvas.append(group)
  },

  readFrozenTurn(children,{heading,notice,source,button,element},counterpart) {
    const {id,specimen}=this.frozenTurn
    const pose=frozenMoment(id,specimen)
    const {ribbon,seven,body}=pose
    const view=this.reciprocal.view
    const control=(verb,label,attrs)=>button("seventeenth-b-"+verb,label,attrs)
    heading(pose.name)
    notice(pose.status)
    notice(pose.event)
    notice("Controlled UP OVER · "+common.material.turn+" · "+body.name+".")
    notice(ribbon.name+" · developed "+format(ribbon.developed)+" extent · Head-to-Tail "+format(ribbon.headTail)+" extent.")
    notice("Retained "+ribbon.held+" "+coordinate(ribbon.fixed)+". "+ribbon.halfCount+" signed half-extent intervals.")
    if (pose.b.qualified)
      notice("View B qualified Placementing "+coordinate(pose.b.placement[0])+" · incoming Valve closed · physical receipt HELD.")
    else if (pose.emitted)
      notice("Prospective View B "+coordinate(pose.b.prospective)+".")
    else notice("View B is prepared for Regarding.")
    notice("SEVEN interpolation "+format(seven.fraction)+" · maximum side shortfall "+format(seven.chordShortfall)+" extent.")
    notice("HERE Square folding trial "+format(pose.lip.angle)+"° · retained COB discrepancy "+coordinate(pose.lip.relative)+".")
    for (const bend of ribbon.bending)
      notice("Bend "+format(bend.station)+" → "+format(bend.endStation)+" · about "+coordinate(bend.pivotAxis)+" · "+format(bend.signedDegrees)+"°.")
    const nav=element("nav",{class:"seventeenth-b-controls","aria-label":"Frozen TURN moments"})
    for (const event of events) nav.append(control("frozen-pose",event.name,{
      id:"seventeenth-d-"+event.id,"data-pose":event.id,"data-focus":"seventeenth-d-"+event.id,
      "aria-pressed":String(event.id===id),
    }))
    const comparisons=element("nav",{class:"seventeenth-b-controls","aria-label":"Developed specimen lengths"})
    for (const [key,sample] of Object.entries(specimens)) comparisons.append(control("frozen-specimen",sample.name,{
      id:"seventeenth-d-ribbon-"+key,"data-specimen":key,"data-focus":"seventeenth-d-ribbon-"+key,
      "aria-pressed":String(key===specimen),
    }))
    const perspectives=element("nav",{class:"seventeenth-b-controls","aria-label":"Independent perspectives"})
    for (const option of views) perspectives.append(control("view",titles[option],{
      id:"seventeenth-b-"+option,"data-view":option,"data-focus":"seventeenth-b-"+option,
      "aria-pressed":String(option===view),
    }))
    perspectives.append(element("a",{id:"seventeenth-b-match",href:this.frozenLink(counterpart),
      "data-fourteenth-action":"seventeenth-b-match"},"Regard this moment in View "+(this.role==="ft"?"B":"A")))
    children.push(nav,comparisons,perspectives)
    source("https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/"+witness.predecessor+
      "/docs/architecture/inspectioning/one-working-machine/seventeenth-c-quarter.md","Exact inherited geometry")
    children.push(control("frozen-leave","Return to the passage Regarding",{id:"seventeenth-d-return","data-focus":"seventeenth-d-open"}))
    children.push(control("return","Return to the retained Regard",{id:"seventeenth-b-return"}))
  },
}
