import { add, box, center, times } from "./model.mjs";
import { canvas } from "./scene.mjs";
import { makeMotor, motorEvent, motorInitial, motorStages, readMotor } from "./motor.mjs";
import { cameraControls, makeRoundabout } from "./roundabout.mjs";

const el=id=>document.getElementById("motor-"+id);
const str=v=>typeof v==="number" ? +v.toFixed(6) : v;
const point=v=>"("+v.map(str).join(", ")+")";
const option=(value,text)=>Object.assign(document.createElement("option"),{value,textContent:text});

export function motorView(data,register,inherited,readback,showToy) {
  const motor=makeMotor(data,register,inherited);
  const state={...motorInitial};
  let timer;
  cameraControls("motor");
  const scene=el("scene"), marks=el("marks");
  const camera=makeRoundabout(scene,center(data.world.eight),render,"motor");
  el("stage").append(...motorStages.map(([id,name])=>option(id,name)));
  for (const [id,p] of Object.entries({
    "ONE Machine":null, "Human PITTONING":motor.sacral, "Square FOR Regarding":motor.near.origin,
    "Closure":motor.closure.tail,"Sounding Cup":motor.voice.rear,
    "CUBICAL Letter Cage":motor.tube.receiver.origin, "Valve":inherited.route.valve,
    "Pocketing · Tube":inherited.route.floor,"Table":inherited.route.tableRim,"Framings":inherited.assembly.frames[0].origin
  })) el("focus").append(option(id,id));

  const locations={
    seat:motor.sacral,"reg-square":motor.near.origin, "closure":motor.closure.tail, cup:motor.voice.rear,
    sail:center(motor.voice.cloth), cage:motor.tube.receiver.origin, valve:inherited.route.valve,
    tube:inherited.route.floor, table:inherited.route.tableRim, contraption:inherited.assembly.frames[0].origin,
    ball:motor.near.origin, slate:motor.tube.departure, glass:center(data.world.stock["cb:glass"].bounds),
    monitor:motor.monitor.origin, footings:inherited.assembly.footings[0].contact, longhouse:inherited.route.longhouse,
    floor:inherited.route.floor, snail:inherited.assembly.frames[0].origin, cob:motor.tube.cob,
    voice:motor.voice.mouth, line:motor.closure.bend, hook:motor.voice.hook, peri:motor.eye
  };
  const focuses={"Human PITTONING":"seat","Square FOR Regarding":"reg-square","Closure":"closure","Sounding Cup":"cup",
    "CUBICAL Letter Cage":"cage","Valve":"valve","Pocketing · Tube":"tube","Table":"table","Framings":"contraption"};
  const course=motor.tube.course;
  const ids=Object.keys(locations);
  let toyID=null;

  function draw(r) {
    const show=id=>state.setting==="ONE Machine"||state.setting===id;
    const d=canvas(marks,camera.projection(35,state.regard==="reciprocal"),toyID);
    const outline=(bounds,id,style)=>box(bounds).forEach(path=>d.trace(path,style,id));
    if (state.setting==="ONE Machine") {
      outline(data.world.eight,"world","enclosure");
      outline(motor.six,"six","plane");
    }
    if (show("Human PITTONING")) {
      d.trace(r.direction,"body","seat");
      d.mark(motor.ground,"seat",4);
      d.mark(motor.contact,"seat",4,"secured");
      d.mark(motor.sacral,"seat",5,"witness");
      d.mark(motor.hip,"seat",3);
      d.trace([motor.sacral,motor.hip],"particular","seat");
      d.label(motor.ground,"Groundward ZERO");
      d.label(motor.eye,"Eye");
    }
    if (show("Human PITTONING")||show("Valve")) {
      const pans=state.stock==="native" ? [data.world.stock["cb:seat"].bounds] : inherited.route.panRelief;
      pans.forEach(b=>outline(b,"valve","stock"));
    }
    if(show("Square FOR Regarding")) {
      outline(data.world.stock["cb:monitor"].bounds,"monitor","plane");
      d.trace(r.regard.ray,"witness","reg-square");
      for (const face of r.regard.wedges) d.trace(face,"swept","reg-square",true);
      d.trace(r.regard.breadth[0],"plane","reg-square",true);
      d.trace(r.regard.corners,"lift","reg-square",true);
      d.mark(r.regard.c,"reg-square",5);
      d.label(r.regard.c,"HERE HERE");
      d.trace(motor.arc.points,"guide","glass");
      d.trace(motor.arc.trial,"particular","glass");
      if (state.setting==="Square FOR Regarding") {
        for (const p of r.regard.arc) if(p.inside) d.trace([p.reference,p.particular],"swept","glass");
      }
    }
    if(show("Closure") && r.closure) {
      const c=r.closure;
      d.trace([c.eye,c.bend,c.initialTail],"guide","line");
      d.trace([c.head,c.bend,c.tail],"witness","closure");
      d.trace(c.bow,"particular","line");
      d.mark(c.tail,"closure",5);
      d.label(c.tail,"Interim Tail");
    }
    if(show("Sounding Cup")) {
      const v=motor.voice;
      d.trace([v.rear,v.neck,v.mouth],"guide","voice");
      d.trace(v.cloth,"plane","sail",true);
      d.trace(v.cupTrial,"particular","cup",true);
      d.mark(v.hook,"hook",6);
      d.mark(v.rear,"cup",5);
    }
    if(show("Framings")) {
      for (const f of inherited.assembly.frames) d.trace(f.face,"plane","contraption",true);
      d.trace(inherited.assembly.ribbon.map(s=>s.point),"coil-material","snail");
      if (["seven","passage","alongside","secure","round"].includes(state.stage)) {
        d.trace(motor.landings.rest,"plane","contraption",true);
        d.trace(motor.landings.particular,"lift","contraption",true);
        for (const [a,b] of motor.landings.interpolation) d.trace([a,b],"particular","contraption");
      }
    }
    if(show("Pocketing · Tube")||show("CUBICAL Letter Cage")||show("Valve")||show("Table")) {
      d.trace([motor.tube.departure,motor.tube.receiver.origin],"guide","cage");
      for (const g of inherited.route.gates) d.trace(g.aperture,"lift",g.id.startsWith("Groundward")?"valve":"cage",true);
      d.trace(course.map(s=>s.point),"guide","tube");
      const drawn=course.slice(0,r.index+1);
      d.trace(drawn.map(s=>s.point),"witness","tube");
      if (r.section && r.eligible) {
        const carrier=motor.tube.carrier[r.index];
        for (const s of drawn) d.trace(s.vertices,"finite-section","tube",true);
        if (r.index<course.length-2 && carrier) {
          d.trace(carrier.vertices.slice(0,4),"particular","tube",true);
          d.trace(carrier.vertices.slice(4),"particular","tube",true);
        }
        d.mark(r.section.point,"tube",5);
      }
      outline(data.world.stock["cb:table"].bounds,"table","stock");
      d.trace(inherited.route.ribbon.slice(-2).map(s=>s.point),"body","table");
      d.mark(motor.tube.cob,"cob",5,"secured");
      if (r.solved && r.index===course.length-1) {
        d.mark(motor.tube.marking.atTable,"tube",5,"landmark");
        d.label(motor.tube.marking.atTable,"PRETEND interval · alongside");
      }
      if(r.eligible && r.refusal?.hit) d.mark(r.refusal.hit,"valve",7,"refusal");
      d.label(motor.tube.departure,"Monitor bottom");
      d.label(motor.tube.receiver.origin,"Cage");
    }
    d.show();
  }

  function render() {
    if (el("view").hidden) return;
    const current=readMotor(motor,state);
    for (const id of ["stage","yaw","pitch","regard","stock","phase","focus"]) {
      const key=id==="focus"?"setting":id;
      el(id).value=state[key];
    }
    scene.dataset.revision=current.revision;
    scene.dataset.pose=current.previewStage+"/"+current.index;
    scene.dataset.material=current.section?.id ?? "";
    scene.dataset.held=current.held?.id ?? "";
    scene.dataset.acquired=String(current.acquired);
    el("phase").max=course.length-1;
    el("phase").setAttribute("aria-valuetext",current.section?.id ?? "AT REST");
    el("close").disabled=!state.held;
    el("elect").disabled=!state.held || !state.closed;
    el("play").disabled=!current.eligible && !timer;
    el("play").textContent=timer?"Pause preview":"Play preview";
    el("standing").textContent=motorStages.find(([id])=>id===state.stage)[1]+" · "+current.status+" · "+(current.section?.id ?? "");
    el("focus-thing").disabled=!toyID;
    draw(current);
    const rows=[
      ["Common revision",current.revision],["Groundward ZERO → seated UP ONE",point(motor.ground)+" → "+point(motor.seat)],
      ["Quarter Seat reference / contact / hip proxy",[motor.sacral,motor.contact,motor.hip].map(point).join(" / ")],
      ["HERE HERE · carried Square",point(current.regard.c)+" · "+str(motor.side)+" extent square"],
      ["Face-on / edge-on / center line end-on",current.regard.projections.face.join(" × ")+" / "+current.regard.projections.edge.join(" × ")+" / point"],
      ["WEDGING swept panels",current.regard.wedges.length+" triangles · 5° maximum parameter interval"],
      ["Fixed aperture / interim Tail",point(motor.near.origin)+" / "+(current.closure?point(current.closure.tail):"Held closure unavailable")],
      ["Held / retained material", (current.held?.id ?? "None")+" / "+current.inherited.id],
      ["Selected occupied address",current.section?.id ?? "AT REST"],
      ["Receipt · payout · acquired Standing","None"]
    ];
    const arc = current.regard.arcMaximum;
    rows.push(["Reference arc correspondence", arc ?
      "Station "+arc.station+" · "+point(arc.delta)+" in Square basis · "+(arc.signedUp >= 0 ? "+" : "")+
        arc.signedUp.toFixed(3)+" EX-TENT along prepared UP" : current.regard.arcRefusal]);
    if (current.closure) rows.push(["Signed Bowstring / adopted bow roll",point(current.closure.varianceInHeldFrame)+" / curvature unappointed · prior −90° fitting choice"]);
    if (current.eligible) rows.push(["Finite route and stock",motor.tube.selected+" · "+state.stock],
      ["Outcome",current.solved?"Bounded representative envelope and supported Ribbon · handoff YELLOW":current.status]);
    readback("The conjoint Motor",current.status,rows);
  }

  function stop(){clearInterval(timer);timer=undefined;}
  function advance() {
    const r=readMotor(motor,state);
    if (!r.eligible||r.index>=course.length-1||r.index<state.phase) stop();
    else state.phase++;
    render();
  }

  for (const id of ["stage","yaw","pitch","regard","stock","phase"]) {
    el(id).addEventListener(["yaw","pitch","phase"].includes(id)?"input":"change",e=>{
      const value=e.target.value;
      state[id]=["yaw","pitch","phase"].includes(id)?Number(value):value;
      if (id==="stage"||id==="phase"||id==="stock") stop();
      if (id==="stage" && value==="withhold") Object.assign(state,motorEvent(state,"withhold"));
      render();
    });
  }
  el("focus").addEventListener("change",e=>{
    state.setting=e.target.value;
    toyID=focuses[state.setting]??null;
    camera.focus(locations[toyID]??null);
  });
  for (const id of ["appoint","close","withhold","elect"]) el(id).addEventListener("click",()=>{
    stop();
    Object.assign(state,motorEvent(state,id));
    render();
  });
  el("play").addEventListener("click",()=>{
    if(timer) stop();
    else {
      if(state.phase===course.length-1) state.phase=0;
      timer=setInterval(advance,el("speed").value==="slow"?730:120);
    }
    render();
  });
  el("speed").addEventListener("change",()=>{stop();render();});
  for (const [id,axis] of [["face","n"],["edge","u"]]) el(id).addEventListener("click",()=>{
    const {regard}=readMotor(motor,state);
    state.setting="Square FOR Regarding";
    toyID="reg-square";
    camera.align(regard.c,regard[axis],state.regard==="reciprocal");
  });
  el("focus-thing").addEventListener("click",()=>showToy(toyID));
  let pick;
  scene.addEventListener("pointerdown",e=>{pick={x:e.clientX,y:e.clientY,id:e.target.closest("[data-thing]")?.dataset.thing};});
  scene.addEventListener("pointerup",e=>{
    if (!pick || Math.hypot(e.clientX-pick.x,e.clientY-pick.y)>4 || !ids.includes(pick.id)) return;
    toyID=pick.id;
    camera.focus(locations[toyID]);
  });
  el("home").addEventListener("click",()=>{
    state.setting="ONE Machine";
    toyID=null;
    render();
  });
  return {render,stop,focus(id){
    state.setting="ONE Machine";toyID=locations[id]?id:null;camera.focus(locations[id]??null);
  },reset(){
    stop();
    Object.assign(state,motorEvent(state,"return"));
    toyID=null;
    el("speed").value="ordinary";
    camera.reset();
  }};
}
