// Inspectioning state belongs only to this document. There is no network or persistent write.
const recovery=d.reinspection;
const phaseText=[
  "THROUGHBY THESE SEMANTICAL MARKINGS STANDING FROM OUT OF THE MOUTHING STANDING FROM THIS ONE CONSTITUTIONING HUMAN FROM HERE,",
  "THESE IN-STRINGING-MENTINGS COME THROUGH FROM HERE TO STAND UP FOR STAGING OVER ACROSS FROM HERE FROM THERE,",
  "BY WAY OF STANDING UP FOR STAGING FROM DOWN UNDER FROM HERE,",
  "THROUGHBY STANDING FROM THIS ONE PASSAGINGWAY STANDING OPENING SITUATIONING STAGING FROM HERE,",
  "BY-WAY-OF EM-PLACE-MENTING UPON THE LONGHOUSE GALLERY WALL FROM HERE."
];
const parts=[
  ["Mouthing",0],["Passagingway / UP FOR Staging",3],["FROM DOWN UNDER",1],
  ["Situationing Staging / cage",4],["Longhouse wall",8]
];
let stageClause=-1;
const locProject=p=>[74+77*(p[0]-1)+44*(p[2]+3.5),239-54*p[1]-10*(p[2]+3.5)];
options("locality",recovery.localities.map(a=>[a.id,a.name]));
function locality(){
  const id="locality-view", object=recovery.localities.find(a=>a.id===get("locality").value);
  const turn=Number(get("locality-turn").value);
  get("door-note").hidden=object.id!=="door";
  const isolated=get("isolate").getAttribute("aria-pressed")==="true";
  const g=recovery.staging;
  clear(id);
  if(!isolated){
    plot(id,g.passage.map(locProject),"ref");
    for(const a of recovery.localities)mark(id,locProject(a.point),"","#718481");
    plot(id,[d.foot,d.seat,d.eye].map(locProject));
  }
  plot(id,object.course.map(locProject),"trial");
  mark(id,locProject(object.point),object.name.length>32?object.id:object.name,"#a05218");
  const shifting=object.id==="cage" || object.id==="needle" || object.id==="harbor" || object.id==="wheel";
  if(shifting){
    const index=Math.min(Math.max(0,turn+object.course.length-3),object.course.length-1);
    mark(id,locProject(object.course[index]),["Approach","Staging","Longhouse"][turn],"#174d97");
    if(object.id==="cage"&&turn===1)for(const p of g.cageToes)mark(id,locProject(p),"","#174d97");
  }
  if(object.id==="gimbal"){
    const gimbal=g.gimbal;
    plot(id,[locProject(gimbal.point),locProject(gimbal.orders[turn===2?1:0])],"held");
    mark(id,locProject(gimbal.orders[turn===2?1:0]),turn===2?"Y then X":"X then Y","#174d97");
  }
  if(object.id==="collar")mark(id,locProject(g.notTimeCollar.center),"Same address","#174d97");
  if(stageClause>=0){const [name,index]=parts[stageClause];mark(id,locProject(g.passage[index]),name,"#174d97");}
  tell("locality-result", "FROM HERE, THIS ONE CONSTITUTIONING HUMAN MAY STAND PRETENDINGING REGARDING "+object.name+
    " at "+xyz(object.point)+". Reference bearing "+xyz(object.normal)+". "+object.office);
}
change("locality",()=>{stageClause=-1;locality();});
change("locality-turn",locality);
on("isolate",()=>{flag("isolate",get("isolate").getAttribute("aria-pressed")!=="true");locality();});
on("restore-machine",()=>{flag("isolate",false);stageClause=-1;locality();});
for(const [i,text] of phaseText.entries()){
  const control=document.createElement("button");
  control.type="button";control.textContent=text;
  control.addEventListener("click",()=>{stageClause=i;flag("isolate",false);locality();});
  get("clause-list").append(control);
}
const stageData=recovery.staging;
tell("mouth-measures","Mouth → Cage direct "+fmt(stageData.directCage)+" · developed "+fmt(stageData.developedCage)+
  " · XY projected "+fmt(stageData.projectedCage)+". Mouth → Longhouse direct "+fmt(stageData.directGallery)+
  " · developed "+fmt(stageData.developedGallery)+" · XY projected "+fmt(stageData.projectedGallery)+" extents.");
locality();

let longitudinal=false;
const optics=recovery.aperture;
options("slice",optics.sections.map((s,i)=>[i,s.id+" · "+s.phase]));
function slice(){
  const id="slice-view", s=optics.sections[Number(get("slice").value)];
  clear(id);
  if(longitudinal){
    const p=v=>[75+220*(v[2]+3),240-72*v[1]];
    plot(id,optics.axle.map(p));plot(id,optics.string.map(p),"held");
    plot(id,[p([3,1,-1]),p([3,3,-1])],"ref");
    mark(id,p(optics.existingMonitorHit),"Retained intersection","#a05218");
    mark(id,p(optics.atMonitor),"","#174d97");
    mark(id,p(s.material),"Selected slice","#174d97");
    tell("slice-result","YT axle passes THROUGH the monitor. Same source String reads "+fmt(optics.nearLength)+
      " extent on THIS SIDE and "+fmt(optics.farLength)+" OVER ACROSS. Finite mounted interference remains a separate check.");
  }else{
    const p=uv=>[300+234*uv[0],140-234*uv[1]];
    plot(id,[[-.31,-.31],[.31,-.31],[.31,.31],[-.31,.31],[-.31,-.31]].map(p));
    mark(id,p([0,0]),"Axle correspondence");
    mark(id,p(optics.edge),"Edge");
    mark(id,p(optics.corner),"Corner","#a05218");
    mark(id,p(s.uv),"String sample","#174d97");
    const view_uv=s.view_uv.map(x=>Math.max(-.50,Math.min(.50,x)));
    mark(id,p(view_uv),"Regarding ray",s.regardInside?"#17666c":"#963c4d");
    tell("slice-result",s.id+" · U "+xyz(s.u)+" V "+xyz(s.v)+" N "+xyz(s.n)+". "+s.phase+
      " keeps the source chart. The fixed ray "+(s.regardInside?"meets the finite slice.":"misses this finite slice.")+
      " Select the conjoint chord to inspect THIS SIDE and OVER ACROSS of the same String.");
  }
}
change("slice",slice);
on("slice-chart",()=>{longitudinal=!longitudinal;flag("slice-chart",longitudinal);slice();});
slice();

const rooms=recovery.roomings;
const receipts=new Map(rooms.map(r=>[r.id,[]]));
let entered=false, activeRoom=0, selectedPocket=null, draft=null, standing="theatre", aligned=false;
let tailRead=0, serial=0;
const firstPath=1.5, apertureDirection=[0,0,1];
function steeredDirection(room){
  const theta=-room.angle*Math.PI/180;
  const c=Math.cos(theta),s=Math.sin(theta),[x,y,z]=room.u;
  return [c*x+s*z,y,-s*x+c*z];
}
const archPoint=(r,s)=>d.eye.map((v,i)=>v+r.u[i]*s);
const selectedRoom=()=>rooms[activeRoom];
const present=()=>receipts.get(selectedRoom().id);
const draftText=get("theatre-draft");
const segmenter=new Intl.Segmenter(undefined,{granularity:"grapheme"});
const marks=value=>[...segmenter.segment(value)].map(record=>record.segment);
const bandLength=value=>Math.hypot(.045*marks(value).length,.14);
const draftFits=()=>selectedPocket && draft && selectedPocket.distance+bandLength(draft)<=selectedRoom().limit-.10;
options("regarding-wheel",rooms.map((r,i)=>[i,r.id+" · "+fmt(r.angle,1)+"°"]));
function eligible(){
  const last=present().at(-1), room=selectedRoom();
  if(!last)return null;
  const proposed=last.tail+1.5;
  return proposed<=room.limit-.10?proposed:null;
}
function theatre(){
  const id="theatre-plan", p=v=>[148+43*(v[0]-.5),241-24*(v[2]+6.5)], room=selectedRoom();
  clear(id);
  plot(id,[...rooms.map(r=>p(r.edge)),p(rooms[0].edge)],"ref");
  for(const r of rooms){
    plot(id,[p(d.eye),p(r.edge)],r===room&&entered?"trial":"ref");
    mark(id,p(r.edge),r.id.split("/")[1]);
  }
  mark(id,p(d.eye),"FROM HERE");
  if(entered){
    plot(id,[p(d.eye),p(d.eye.map((v,i)=>v+1.17*apertureDirection[i]))],"source");
    mark(id,p(room.first),"First candidate");
    for(const rec of present()) mark(id,p(archPoint(room,rec.distance)),rec.id.split("/").at(-1),"#174d97");
    if(selectedPocket){
      const position=aligned?d.eye.map((v,i)=>v+selectedPocket.distance*steeredDirection(room)[i]):archPoint(room,selectedPocket.distance);
      plot(id,[p(d.eye),p(position)],"held");
      mark(id,p(position),aligned?"Aligned":"Selected","#a05218");
    }
  }
  if(entered && aligned && selectedPocket){
    const text=draft ?? selectedPocket.revisions?.at(-1) ?? "";
    const glyphs=marks(text).slice(0,12);
    if(glyphs.length){
      plot(id,[[494,203],[642,203]],"trial");
      draw(id,"text",{x:494,y:196,fill:"#163c3a"},"Retained Slate");
      glyphs.forEach((glyph,i)=>draw(id,"text",{x:494+12*i,y:222,fill:draft!==null?"#a05218":"#174d97"},glyph));
    }
  }
  const holding=draft!==null;
  get("regarding-wheel").disabled=!entered||holding;
  get("first-pocket").disabled=!entered||holding||present().length>0;
  get("next-pocket").disabled=!entered||holding||eligible()===null||selectedPocket?.fresh===true;
  get("steering-wheel").disabled=!entered||holding||!selectedPocket;
  get("step-out").disabled=!entered||holding||!selectedPocket;
  get("archive-pocket").disabled=holding||!present().length;
  options("archive-pocket",[["","Select retained File File"],...present().map(a=>[a.id,a.id])],
    selectedPocket?.id||"");
  draftText.disabled=!entered||!aligned||!selectedPocket;
  get("theatre-release").disabled=!holding||!draftFits();
  get("carry-tail").disabled=holding||!selectedPocket?.id||!aligned;
  get("enter-theatre").disabled=entered;
  const status = !entered ? "… COMING TO STAND WITHIN THE THEATRE." :
    holding ? "… HOLDING TIME and fashioning the selected Semantical IN-Stringing-Mentings." :
    aligned ? "… BEGINNING TO TYPE FROM THIS ONE TUPLE SHIP." :
    selectedPocket ? "… TAKING STEERING PURCHASE to align the selected Pocketing while remaining WITHIN this ROOMING." :
    "… TURNING THE REGARDING WHEEL TOWARD another ROOMING, or standing TOWARD a Pocketing at the current locality.";
  tell("theatre-result","FROM HERE, THIS ONE CONSTITUTIONING HUMAN MAY STAND PRETENDINGING "+status);
  get("theatre").dataset.files=String(serial);
  get("theatre").dataset.room=entered?room.id:"outside";
  get("theatre").dataset.standing=standing;
  get("theatre").dataset.selected=selectedPocket?.id||"";
  get("theatre").dataset.tailRead=String(tailRead);
}
on("enter-theatre",()=>{
  entered=true;
  standing="rooming";
  tell("theatre-record","Eight prepared WEDGINGs stand available. No new Pocketing or File File.");
  theatre();
});
change("regarding-wheel",()=>{
  activeRoom=Number(get("regarding-wheel").value);
  selectedPocket=null;
  standing="rooming";
  aligned=false;
  draftText.value="";
  get("tail-plan").hidden=true;
  tell("theatre-record",selectedRoom().id+" · same-level Regard "+fmt(selectedRoom().angle)+"°. "+
    present().length+" previously fashioned Pocketing(s) remain addressable here.");
  theatre();
});
on("step-out",()=>{
  selectedPocket=null;aligned=false;standing="rooming";
  draftText.value="";get("tail-plan").hidden=true;
  tell("theatre-record","The smaller temple motion leaves the particular Pocketing. This ROOMING and its retained File Files remain available.");
  theatre();
});
function prospect(distance){
  selectedPocket={distance,fresh:true};
  standing="toward-pocket";
  aligned=false;
  draftText.value="";
  tell("theatre-record","Candidate from retained Eye at "+xyz(archPoint(selectedRoom(),distance))+
    " · developed " +fmt(distance)+" extent. Existing CO-BUILDINGING and occupied guards remain. No File File yet.");
  theatre();
}
on("first-pocket",()=>prospect(firstPath));
on("next-pocket",()=>{if(eligible()!==null)prospect(eligible());});
change("archive-pocket",()=>{
  selectedPocket=present().find(a=>a.id===get("archive-pocket").value)||null;
  standing="toward-pocket";aligned=false;draftText.value="";
  if(selectedPocket)tell("theatre-record","RE-REGARD "+selectedPocket.id+" · retained “"+
    selectedPocket.revisions.at(-1)+"”. Align to begin typing. A new view leaves the File File unchanged.");
  theatre();
});
on("steering-wheel",()=>{
  if(!selectedPocket)return;
  aligned=true;
  standing="aligned";
  tell("theatre-record","Detached pocket frame rotates "+fmt(-selectedRoom().angle)+"° about +Y; "+
    "aligned bearing "+xyz(steeredDirection(selectedRoom()))+" meets +Z. The Regarding Wheel and surrounding WEDGING retain their state.");
  theatre();
  draftText.focus();
});
draftText.addEventListener("input",()=>{
  if(!aligned||!selectedPocket)return;
  const typed=draftText.value.trim();
  if(!typed&&!draft)return;
  draft=typed;
  if(!draft){draft=null;standing="aligned";tell("theatre-record","Empty preview. The antecedent remains readable.");theatre();return;}
  standing="held";
  const count=marks(draft).length;
  tell("theatre-record","Time held. "+count+" individual CUBICAL reservations at .25 trial side, "+
    fmt(count*.25**3,5)+" total volume in the reservation comparison. "+
    (draftFits()?"No securing receipt.":"The preview band exceeds this ROOMING’s selected bound; shorten the draft before relinquishment."));
  theatre();
});
on("theatre-release",()=>{
  if(!draftFits())return;
  const n=marks(draft).length;
  if(selectedPocket.fresh){
    serial++;
    selectedPocket={id:selectedRoom().id+"/FILE-"+String(serial).padStart(2,"0"),distance:selectedPocket.distance,
                    revisions:[],tail:selectedPocket.distance};
    present().push(selectedPocket);
  }
  selectedPocket.revisions.push(draft);
  // One measured band proxy over the preview. The next available locality uses its registered Tail.
  selectedPocket.tail=selectedPocket.distance+Math.hypot(.045*n,.14);
  selectedPocket.developed=Math.hypot(.045*n,.14);
  selectedPocket.projected=.045*n;
  draft=null;draftText.value="";standing="released";
  tell("theatre-record","Retained "+selectedPocket.id+" · revision "+selectedPocket.revisions.length+
    ". Preview developed "+fmt(selectedPocket.developed)+" · projected "+fmt(selectedPocket.projected)+
    " extent. Reservation, relinquishment and secured Resolutioning have separate witnesses. Actual transfer refused.");
  theatre();
});
on("carry-tail",()=>{
  if(get("carry-tail").disabled)return;
  tailRead++;
  get("tail-plan").hidden=false;
  const id="tail-plan", g=recovery.staging;
  clear(id);
  const p=v=>[90+208*(v[2]+3),240-65*v[1]];
  plot(id,g.tailRoute.map(p),"trial");
  const phase=(selectedPocket.tailAppointment?.phase??-1)+1;
  const sample=g.tailRoute[Math.min(phase,g.tailRoute.length-1)];
  selectedPocket.tailAppointment={phase, point:sample};
  mark(id,p(sample),"Carried end","#a05218");
  mark(id,p(g.tailRoute[0]),"YT TOWARD YT");
  mark(id,p(g.tailRoute.at(-1)),"New Tail · XT TOWARD YT","#174d97");
  tell("theatre-record","Tail appointment comparison "+tailRead+" on "+selectedPocket.id+
    " at "+xyz(sample)+" · material and FILE identity retained. COB RE-ZIPPERING may follow an established path under its own conditions. Occupied transfer remains refused.");
  theatre();
});
theatre();
