import {writeFileSync} from "node:fs";
import composition from "./composition.json" with {type:"json"};
import registered from "../../../../priv/grounding/eighteenth/direct-arrival.json" with {type:"json"};
import filing from "../../../../priv/grounding/eighteenth/configurationings.json" with {type:"json"};
import {architecture} from "./seventeenth-d-turn.mjs";
import {createFifteenthToyBox} from "./fifteenth-toy-box.mjs";

const thing=id=>composition.things.find(item=>item.id===id);
export function civicRegistration(){
  const card=createFifteenthToyBox(composition.things).byId.get("tunnel");
  const floor=filing.theatre.floor;
  const center=[0,1,2].map(axis=>floor.slice(0,8).reduce((sum,p)=>sum+p[axis]/8,0));
  const first=filing.materials[0];
  return {
    registration:registered,filing:filing.revision,cup:architecture.support.things.traversalingCup,soundingCup:thing("cup"),
    cross:filing.things.cross,
    floor,wedgings:filing.theatre.rooms.map((room,index)=>({
      id:room.id,floor:[center,floor[index],floor[index+1],center],opening:room.path
    })),
    specimen:{id:first.id,title:first.title,term:first.term,turn:first.turn,
      source:first.filing,ancestry:first.bridge.ordered,plane:first.receiving,
      projection:first.projection.ringsOver,strokes:first.across},
    card:{...card,paths:thing("tube").paths,stationOffice:"Prepared PUFFING TOWARD Tunneling",
      reservedOffice:"Upper-left Reservationing · Regarding only"}
  };
}
if(process.argv.includes("--write")){
  writeFileSync("priv/grounding/eighteenth/civic-registration.json",JSON.stringify(civicRegistration())+"\n");
}
