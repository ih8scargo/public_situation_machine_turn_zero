import world from "../machine-atlas/source-world.json" with {type:"json"};
import {composeSeventeenthBAtRest} from "./seventeenth-b-at-rest.mjs";
import {composeSeventeenthBSupport} from "./seventeenth-b-support.mjs";

export const SEVENTEENTH_C_PREDECESSOR = "5d34439084a15e2b5db13210a8967f3d01388377";
const atlas = "docs/architecture/inspectioning/one-working-machine/";
const source = (path, fragment) => ({revision:SEVENTEENTH_C_PREDECESSOR, path, fragment});
const station = (id,name,point,paths,measurements,standing,evidence) =>
  ({id,name,point,paths,measurements,standing,source:evidence});
const measure = (name,value,unit = "extent") => ({name,value,unit});
const close = points => [...points,points[0]];
const midpoint = (a,b) => a.map((value,index)=>(value+b[index])/2);
const difference = (a,b) => a.map((value,index)=>value-b[index]);

function ordinalBanner(stations) {
  const words = ["THE","PUBLIC","SITUATION","MACHINE"];
  const ordered = words.flatMap(group=>[...group].map(letter=>({letter,group})));
  if (stations.length !== ordered.length || stations.some(({id,letter,group,index},slot)=>
    index !== slot+1 || id !== `steeling-letter-${index}` ||
    letter !== ordered[slot].letter || group !== ordered[slot].group)) {
    throw new Error("Retain the original 25 ordered Banner letters and their exact source identities.");
  }
  const slots = stations.map(({id,index,letter,group,point,references})=>({
    id,index,letter,group,point,references,
    column:(index-1)%5,row:Math.floor((index-1)/5),
  }));
  return {words,counts:words.map(word=>word.length),dimensions:[5,5],slots,
    center:slots[12],returnInterval:[slots[17],slots[18]],worldMount:null,
    source:source("docs/architecture/inspectioning/machine-atlas/source-world.json","/bunting")};
}

export function composeSeventeenthCRegistration({frame=composeSeventeenthBAtRest(),support,letters=world.bunting.stations}={}) {
  support ??= composeSeventeenthBSupport(frame);
  const {reliable,volume,table,material}=frame;
  const {cloth,cushion,pan,mixing}=support.things;
  const banner = ordinalBanner(letters);
  const finiteCenters = reliable.points.map(({tableStock:{low,high}})=>midpoint(low,high));
  const ordered = [...finiteCenters,finiteCenters[0]];
  const reliableSpan = difference(finiteCenters[2],finiteCenters[0]);
  const seatOverlap = support.staging.comparison.unitSurveyPlanIntersectionArea;
  const stageOverlap = support.staging.comparison.footprintIntersectionArea;
  const reach = support.returnBearing;
  const stations = [
    station("c-intentional-registration","Intentional ONE displacement and two STAGING footprints",reliable.centroid,
      [ordered,[table.center,reliable.centroid],...volume.box.edges,...mixing.paths,[support.staging.stageFootprint[0],support.staging.stageFootprint[2]],close(support.staging.stageFootprint.slice(0,4)),[material.stage.from,material.stage.toward],table.rim],
      [measure("Retained translation",reliable.transfer),measure("Reliable centroid from Table axis",reliable.centroidOffset),
        measure("Seated ONE plan overlap",seatOverlap,"square extent"),measure("LONGHOUSE-side plan overlap",stageOverlap,"square extent"),
        measure("Native finite clamp stock meeting survey",reliable.points.filter(p=>p.tableStock.intersectsAnnulus).length,"of four")],
      "Constitutionally appointed and mathematically witnessed. The four finite attachments and Mixing Region seal remain YELLOW.",
      source(atlas+"seventeenth-b-at-rest.mjs",null)),
    station("c-banner-cage","Sailcloth Banner and FIVE-by-FIVE Letter Cage",cloth.rearLowerMidpoint,
      [...cloth.paths,...reach.layers.filter(layer=>["rail","rail-to-center","reciprocal-candidate"].includes(layer.id)).flatMap(layer=>layer.paths),ordered,table.rim],
      [measure("The four word counts",banner.counts,"letters"),measure("Assigned ordinal Cage dimensions",banner.dimensions,"slots"),
        measure("Finite native clamp center spans",[reliableSpan[0],reliableSpan[2]],"extent"),
        measure("Table diameter",2*table.radius),measure("Sailcloth rear depth",cloth.rearDepth),
        measure("Recovered reciprocal Needle direction",reach.axisOffers.centerAndLine.candidateNeedle,"World")],
      "The ordered five-by-five reading and the curved Banner retain the twenty-five letters. A metrical mount among the Cage, native clamps and Table remains YELLOW.",
      banner.source),
    station("c-down-under-seat","Cushioning and Groundward passage",cushion.point,
      [...cushion.paths,...volume.box.edges,...mixing.paths,...pan.paths,[frame.origin.sacral,frame.origin.ground]],
      [measure("Originating seated PITTONING",frame.origin.sacral),measure("Native Ribbon refusal at station 24",pan.nativeRefusal.margin),
        measure("Mixing Region surveyed gross and selected free volumes",[mixing.gross,mixing.selectedFree],"cubic extent")],
      "Regard the retained Cushioning and DOWN UNDER through this seated source. The native Seat Pan refuses the archived Ribbon at station 24. The Real Real Terrestrial Computer retains its source office.",
      source(atlas+"seventeenth-b-support.md","staging-and-the-surveyed-mixing-region")),
  ];
  return {stations,banner,seatOverlap,stageOverlap,finiteCenters,reliableSpan,
    offset:reliable.centroidOffset,frame,support,standing:{physicalReceipt:null}};
}
