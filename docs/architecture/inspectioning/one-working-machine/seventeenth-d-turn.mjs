import authority from "./seventeenth-d-authority.json" with {type:"json"};
import {registeredArchitecture,registeredTable} from "./seventeenth-d-architecture.mjs";
import {composeRibbon,dist,loop,predecessor,sevenAt,specimens,sub} from "./seventeenth-d-material.mjs";
import {foldedHere} from "./seventeenth-d-lip.mjs";

export const architecture = registeredArchitecture(authority);
export {authority, specimens, predecessor};

export const events = Object.freeze([
  {id:"rest",name:"Antecedent AT REST",status:"Recorded authoritative state and prepared specimen",stage:"atRest",bend:[0,0],seven:0,body:"steady",
    change:"Seated PITTONING and both perpendicular references already stand. There is no qualified View B for this interval yet."},
  {id:"fashion",name:"Fashioning TOWARD Standing",status:"Recorded authoritative draft and bounded PRETEND sample",stage:"fashioning",bend:[.5,0],seven:0,body:"medium-up",
    change:"A authors UP OVER with a finite CI-139 path. B can preview the same address. An eighth-TURN bend is a separate prepared specimen query."},
  {id:"before",name:"Immediately before RE-STEP",status:"Recorded authoritative pending readback",stage:"beforeStep",bend:[.5,0],seven:0,body:"scissor-xt",
    change:"The held TERM, incoming Valve, and independent outgoing Locking stand in their recorded state. A repeat read establishes the exact antecedent."},
  {id:"at-step",name:"At RE-STEP · before subsequent Resolutioning",status:"Recorded commit with bounded PRETEND geometry",stage:"afterStep",bend:[.5,0],seven:0,body:"scissor-xt",
    change:"One FT command furnishes qualified B and closes the incoming Valve. The displayed bend and SEVEN retain the prior comparison geometry to isolate that change."},
  {id:"pair",name:"First paired half interval and quarter comparison",status:"Bounded PRETEND investigative state",stage:"afterStep",bend:[1,0],seven:.5,body:"scissor-yt",
    change:"The first bend reaches its registered comparison angle. The midpoint SEVEN corner correspondence makes chord shortening measurable. This is an elected event, not an elapsed time."},
  {id:"scan",name:"Succession of the second scan",status:"Source-derived and bounded PRETEND comparison",stage:"afterStep",bend:[1,1],seven:1,body:"medium-down",
    change:"The ROOMING comparator has a second opposing bend. The smaller specimens retain their own bounds. SEVEN reaches the inherited successor chart."},
  {id:"standing",name:"Consequent Standing FOR Regarding",status:"Recorded authoritative state and comparative geometry",stage:"afterStep",bend:[1,1],seven:1,body:"steady",
    change:"Return reads the already qualified B and its ancestry. No additional revision, receipt or loaded transfer is implied by the comparison."},
]);

const tableChart=registeredTable;
const options={head:authority.placement.head,tail:authority.placement.tail,
  footing:architecture.anatomy[3].lean.selected.contact,table:tableChart};
const epsilon=1e-9;
const maxResidual=(a,b)=>Math.max(0,...a.map((point,index)=>dist(point,b[index])));

function predecessorCoordinates(ribbon,previous){
  if (!previous) return ribbon.stations.map(({s,point,tangent})=>({s,point,tangent,delta:[0,0,0],bearingDelta:[0,0,0]}));
  return ribbon.stations.map(({s,point,tangent},index)=>({s,point,tangent,
    delta:sub(point,previous.stations[index].point),bearingDelta:sub(tangent,previous.stations[index].tangent)}));
}

export function frozenMoment(id="rest",specimen="six") {
  const index=events.findIndex(row=>row.id===id);
  if (index<0 || !Object.hasOwn(specimens,specimen)) throw new RangeError("Choose a registered pose and specimen.");
  const event=events[index];
  const previous=events[index-1];
  const readback=authority[event.stage];
  const ribbon=composeRibbon(specimen,{...options,phase:event.bend});
  const retained=previous && composeRibbon(specimen,{...options,phase:previous.bend});
  const seven=sevenAt(event.seven);
  const lip=foldedHere(architecture,tableChart,event.seven);
  const body=architecture.anatomy.find(row=>row.id===event.body);
  const qualified=readback.hasQualifiedB;
  const authored=event.stage!=="atRest";
  const revision=authority.material.revision;
  const scene=[predecessor,authority.material.turn,authority.material.term,revision,id,specimen].join("/");
  const projection=ribbon.paths.projection;
  const staged=qualified ? [authority.afterStep.placement] : null;
  const formative=authored?authority.placement.path:null;
  const action=index===3;
  const holds=event.stage==="beforeStep";
  const pairedOffice=qualified?"Qualified B · exact retained prospective Placementing" :
    authored?"Prospective readback · held authoring source":"Prepared readback";
  return {id,name:event.name,previous:previous?.id ?? null,sourceCheckpoint:predecessor,scene,
    status:event.status,event:event.change,authority:{
      capture:readback,authoritativeWrite:action?"one existing atomic FT RE-STEP and COB RE-ZIPPERING":null,
      doesAdvance:false,receipt:qualified?authority.afterStep.receipt:null,
      actualAcquisitionDelta:qualified?authority.afterStep.actualAcquisitionDelta:0,
      priorHolding:authored?authority.beforeStep.hold:null,
      holdingOperative:!qualified&&authored,
      lockings:holds?authority.beforeStep.lockings:qualified?authority.afterStep.lockings:null,
    },
    material:authority.material,emitted:authored,foregoing:architecture.ante,origin:authority.origin,
    specimen,ribbon,seven,lip,body,changed:predecessorCoordinates(ribbon,retained),
    readbacks:{
      a:{source:scene,office:"FT source office",locality:architecture.ante.pittoning,
        stock:ribbon.paths.deformed,authored:formative,prospective:authored?authority.beforeStep.prospective:null},
      b:{source:scene,office:pairedOffice,locality:tableChart.table,
        stock:projection,qualified,placement:staged,prospective:authored?authority.beforeStep.prospective:null},
    },
    return:{
      regarding:{origin:architecture.ante.pittoning,roleLocal:true},
      projection:{basis:tableChart.basis,inverseResidual:ribbon.projectionResidual},
      deformation:{inverseResidual:ribbon.deformationResidual,
        initialAddress:"same stations in the retained undeformed specimen chart",
        cornerComparisons:seven.source},
      ancestry:{priorRevision:authority.beforeStep.revision,consequentRevision:authority.afterStep.revision,
        atomic:qualified,undo:false},
    },
    obstructions:{nativePan:authority.afterStep.physicalPassage,
      witnessPan:ribbon.pan,forwardCenter:null,physicalTransfer:null},
    layers:{
      fixed:architecture.fixedPaths,
      initial:[ribbon.paths.atRest],
      body:body.paths,
      changedBody:body.kneePaths,
      seven:[loop(seven.corners),seven.excursion],
      folding:[lip.paths.lip,lip.paths.seam,lip.paths.bar,lip.arc.presentedArc],
      tableCOB:[lip.paths.table,lip.arc.projectedSample],
      specimen:[ribbon.paths.deformed,...ribbon.paths.sections],
      projected:[projection,...ribbon.stations.map(s=>loop(s.projectedVertices))],
      material:formative?[formative]:[],
      qualified:staged?[staged]:[],
      prospective:authored?[[authority.beforeStep.prospective]]:[],
      feet:architecture.support.things.cushion.paths,
    }};
}

export function frozenLedger() {
  const poses=events.map(event=>{
    const moments=Object.keys(specimens).map(id=>frozenMoment(event.id,id));
    const primary=moments[0];
    const {ribbon,body,readbacks,foregoing,return:reversible,obstructions,material,authority}=primary;
    return {id:event.id,previous:primary.previous,name:event.name,status:event.status,
      event:event.change,material,origin:primary.origin,authority,foregoing,
      halfExtents:ribbon.half,changed:primary.changed,seven:primary.seven,
      lip:{folding:primary.lip.folding,arc:{presented:primary.lip.arc.presentedArc,
        projected:primary.lip.arc.projectedSample,source:primary.lip.arc.source},
        cob:primary.lip.cob,here:primary.lip.reliable.id},
      body:{id:body.id,settings:body.settings,sacral:body.sacral,hips:body.hips,
        source:body.source,knees:body.scissoredKnees,eye:body.eye,lean:body.lean.apparentValue,
        freeFoot:body.footRoles.restingFoot,operative:body.footRoles.operativeFoot},
      viewA:readbacks.a,viewB:readbacks.b,return:reversible,obstructions,
      specimens:moments.map(moment=>({id:moment.specimen,relatedScene:moment.scene,
        developed:moment.ribbon.developed,head:moment.ribbon.head,tail:moment.ribbon.tail,
        headTail:moment.ribbon.headTail,datum:moment.ribbon.fixed,
        widths:moment.ribbon.profile,halves:moment.ribbon.half,bends:moment.ribbon.bending,
        signedChanges:moment.changed,projectedLandmarks:moment.ribbon.stations.map(s=>s.reciprocal),
        scannedChordSum:moment.ribbon.sampledChordSum,return:moment.return,pan:moment.ribbon.pan}))};
  });
  const earlier=poses.find(p=>p.id==="before"), step=poses.find(p=>p.id==="at-step");
  return {schema:"psm-seventeenth-d-frozen-turn/1",predecessor,registeredTable:tableChart,
    source:authority.material,poses,temporalSections:architecture.slices.frames,
    hereSquare:foldedHere(architecture,tableChart,1),
    immediate:{predecessor:earlier.id,consequence:step.id,
      specimenResidual:maxResidual(earlier.viewA.stock,step.viewA.stock),
      sevenResidual:maxResidual(earlier.seven.corners,step.seven.corners),
      viewBChanged:earlier.viewB.qualified!==step.viewB.qualified,
      retainedPlacementResidual:dist(earlier.viewB.prospective,step.viewB.placement[0])},
    nativeRefusal:authority.afterStep.physicalPassage,
    physicalReceipt:null};
}
