{
  const joint = d.joints;
  const standing = d.standing;
  const surface = get("joint-geometry");
  const locality = get("joint-locality");
  const comparison = get("joint-comparison");
  const view = get("joint-view");
  const station = get("joint-station");
  const sectionX = get("joint-section-x");
  const {seam, mix, axle, exchange, needle, stock} = joint;
  const palette = {native:"#17666c", trial:"#975215", refusal:"#9a3049", context:"#789391"};
  const vector = (a,b) => a.map((value,i) => b[i]-value);
  const shift = (point,offset,factor=1) => point.map((value,i) => value+offset[i]*factor);
  const closePath = points => [...points,points[0]];
  const coords = point => "(" + point.map(value => value.toFixed(3)).join(", ") + ")";
  const fixed = value => value.toFixed(3);
  const labels = {
    seam:"SEAM", mix:"Mixing Chamber", axle:"Square axle and Seat pan",
    exchange:"Correspondencing Exchange", needle:"Needle and Inkwell",
    cloth:"Traversaling Seat and Sail Cloth", probe:"NINTH Regarding and Appointmenting",
    sound:"RE-SOUNDING and Exchange gate", four:"THE LAWFUL QUADRANGLING MENTING",
  };
  const alternatives = {
    seam:["Both planes", "Native monitor", "Shell · FOUR + FOUR"],
    mix:["Retained R58", "Mouthing and two bends"],
    axle:["Edge and solid-pan refusal", "R58 plane-only miss"],
    exchange:["Centred Floor Gauge", "+.250 width control"],
    needle:["Retained vertical Needle", "Same-length Inkwell aim"],
    cloth:standing.poses.map(pose=>pose.label),
    probe:["AROUND ABOUT", "Probe the Harbor", "Move on to the Slate Door", "Particularized Harbor trial", "Regard elsewhere · retain Harbor"],
    sound:["Hook and separate Cups", "Column cap and retained opening", "Both sides open · detached", "FROM closes · detached",
      "TOWARD closes · detached", "Both close · detached"],
    four:["Retained EIGHT and SIX", "Compare proposed FOUR placement"],
  };
  const centers = {seam:[4,2.7,-2], mix:[3.7,1.2,-2.5], axle:[3,.94,-3.06],
    exchange:[3.8,1.05,-2.4], needle:[3.15,1.8,-1.8], cloth:[3,1.16,-3.23],
    probe:[3,1.82,-2.3], sound:[3,1.58,-2.9], four:[4.5,3,-2.5]};
  const referenceScale = {seam:34,mix:96,axle:218,exchange:102,needle:132,cloth:141,probe:116,sound:173,four:38};
  let scene, choice, cut, yaw, elevation, zoom, drag, projection, selected;
  const purpose = {
    seam:"FOR passage and comparative Projectioning at the differentiated boundaries.",
    mix:"FOR reading the finite Mouth-to-Staging course and its receiving joints.",
    axle:"FOR testing YT TOWARD YT incidence and the rise into the Seat Cushion.",
    exchange:"FOR comparing a supported Floor-side receiver and an open joining interval.",
    needle:"FOR inspecting Inkwell material and the qualified axis TOWARD Stitching.",
    cloth:"FOR retained purchase, common Steering turn and independent PITTONING from the Traversaling Seat.",
    probe:"FOR free Regarding and the separately retained locality of a particularized purchase.",
    sound:"FOR distinguishing COB Sounding, Human RE-SOUNDING and independent availability and reception.",
    four:"FOR inspecting the Human-appointed FOUR × FOUR × FOUR CUBICAL ALONGSIDE WITH native EIGHT and SIX.",
  };
  const defaultYaw = -.63, defaultElevation = .35;

  function reset() {
    yaw = cut ? Math.PI/2 : defaultYaw;
    elevation = cut ? 0 : defaultElevation;
    zoom = 1;
    sectionX.value = centers[scene][0];
    draw();
  }

  function element(name, attributes) {
    const node = document.createElementNS(surface.namespaceURI,name);
    for (const [key,value] of Object.entries(attributes)) node.setAttribute(key,value);
    surface.append(node);
    return node;
  }

  function line(points, type="native", options={}) {
    const points2d = points.map(projection);
    element("path",{
      d: points2d.map(([x,y],i) => `${i ? "L" : "M"}${x.toFixed(1)} ${y.toFixed(1)}`).join(" "),
      stroke:palette[type], "stroke-width":options.width ?? (type==="context" ? 1 : 1.7),
      fill:options.fill ? palette[type]+"19" : "none", opacity:options.opacity ?? 1,
      "stroke-dasharray":options.dash ? "5 4" : "none",
    });
  }

  function face(points,type="native",options={}) {
    line(closePath(points),type,{fill:true,...options});
  }

  function box([lo,hi],type="context") {
    const [x,y,z] = lo, [X,Y,Z] = hi;
    const end = value => [[value,y,z],[value,Y,z],[value,Y,Z],[value,y,Z]];
    if (cut) {
      const at = sectionX.valueAsNumber;
      if (x<=at && at<=X) face(end(at),type);
      return;
    }
    const a = end(x), b = end(X);
    line(closePath(a),type);
    line(closePath(b),type);
    a.forEach((point,i) => line([point,b[i]],type));
  }

  function pin(name,point,type="native",detail="") {
    const [x,y] = projection(point);
    if (x<8 || x>664 || y<10 || y>370) return;
    const label = element("text", {x:x+(x>520?-9:8),y:y-8,"text-anchor":x>520?"end":"start",fill:palette[type],"font-size":16,"pointer-events":"none"});
    label.textContent = name;
    const hit = element("circle",{cx:x,cy:y,r:7,fill:palette[type],stroke:selected===name?"#193335":"#fff","stroke-width":2,
      tabindex:0,role:"button","aria-label":name,"data-joint-pin":name});
    const show = () => tell("joint-selection", name+" · "+coords(point)+". "+detail);
    const read = () => {
      selected=name;
      surface.querySelectorAll("[data-joint-pin]").forEach(node=>node.setAttribute("stroke",node===hit?"#193335":"#fff"));
      show();
    };
    if (selected===name) show();
    hit.addEventListener("click",read);
    hit.addEventListener("keydown",event => {
      if (event.key==="Enter" || event.key===" ") {event.preventDefault();read();}
    });
  }

  function ribbon() {
    const frames = mix.sectionFrames;
    for (let corner=0; corner<4; corner++) line(frames.map(frame=>frame.vertices[corner]),"native",{opacity:.6});
    const frame = frames.find(item=>item.station===Number(station.value));
    face(frame.vertices,"native",{width:2.6});
    pin("R58 /"+frame.station, frame.center,"native",
      "Ordered .12 × .02 section. Signed normal "+coords(frame.normal)+".");
    return frame;
  }

  function seed(point,radius) {
    const ring = (axis) => Array.from({length:33},(_,i) => {
      const angle = i*Math.PI/16, offset=[0,0,0];
      offset[(axis+1)%3]=radius*Math.cos(angle);
      offset[(axis+2)%3]=radius*Math.sin(angle);
      return shift(point,offset);
    });
    for (const axis of [0,1,2]) line(ring(axis),"trial");
  }

  function drawSeam() {
    if (!cut) {
      box(joint.eight);
      box(joint.sixBounds,"native");
      joint.seventh.forEach(part=>line(part.points,"native"));
      joint.eighthFaces.forEach(points=>line(closePath(points),"context",{opacity:.45}));
    }
    line(joint.post,"context");
    if (choice!==2) box(stock["cb:monitor"],"native");
    seam.references.forEach((reference,i) => {
      if (choice!==0 && choice!==2-i) return;
      const type = i ? "native" : "trial";
      face(reference.outline,type,{dash:!i});
      pin(i ? "Monitor hit" : "FOUR + FOUR",reference.axleHit,type,reference.label+" · World Z = "+fixed(reference.z));
    });
    if (choice===0) line(seam.references.map(reference=>[4,2.4,reference.z]),"refusal",{dash:true});
    line(seam.axle,"native",{width:2.4});
    line(seam.string,"trial",{dash:true});
    line(seam.ray,"context",{dash:true});
    pin("Seat ONE",joint.seat);
    pin("Eye TWO",joint.eye);
    return "Native monitor World Z −1.01…−.99. Shell division World Z −2.50. Midplanes are "+fixed(seam.gap)+
      " extents apart. The YT axle meets the native near face at "+coords(seam.references[1].axleHit)+
      ". The inherited centre-chord witness is "+coords(seam.monitorHit)+
      ". Eye ray and String keep distinct bearings. The String reads "+fixed(seam.nearLength)+
      " THIS SIDE and "+fixed(seam.farLength)+" OVER ACROSS at Z = −1. Registration remains YELLOW.";
  }

  function drawMix() {
    box(stock["cb:seat"],"native");
    box(stock["cb:square-axle"],"native");
    box(mix.basin,choice ? "trial" : "context");
    const frame = ribbon();
    if (choice) {
      line(mix.course,"trial",{dash:true,width:2.6});
      box(mix.bag.bounds,"trial");
      line(mix.bag.ports,"trial");
      pin("Wind Bag outlet",mix.bag.ports[1],"trial","Atlas II historical comparison. Inlet "+coords(mix.bag.ports[0])+". Joined Mouth and basin supports remain YELLOW.");
      ["Mouthing","ONWARD bend","Groundward turn","UPSTANDING at Floor","Receiving chart"].forEach((name,i)=>
        pin(name,mix.course[i],"trial","Third comparison course · supported material connection YELLOW."));
    }
    return "R58 develops "+fixed(mix.developed)+" extents. The retained finite ribbon reports zero contacts at the under-Seat basin envelope. "+
      "Selected /"+frame.station+" section normal "+coords(frame.normal)+". The separate Mouthing trial runs "+
      fixed(mix.trialLength)+" extents to Longhouse. First two centreline turns "+fixed(mix.bends[0])+
      "° and "+fixed(mix.bends[1])+"°. The outgoing leg at Floor turns "+fixed(mix.bends[2])+"° and rises UPSTANDING. Wind Bag and basin inlet supports remain YELLOW.";
  }

  function drawAxle() {
    box(stock["cb:square-axle"],"native");
    box(stock["cb:seat"],"native");
    box(stock["cb:seat-back"]);
    box(axle.cushion,"trial");
    line(axle.edge,"native",{width:3});
    if (choice===0) {
      box(axle.portal,"trial");
      box(axle.cubeAtRise,"trial");
      box(axle.panOverlap,"refusal");
      line(axle.route.slice(0,2),"trial",{width:2.8});
      line(axle.route.slice(1),"refusal",{dash:true});
      pin("Edge",axle.route[1],"trial","Incoming bearing "+coords(axle.bearing.direction)+
        " · developed "+fixed(axle.bearing.length)+" extent. Centred occupied comparison at onset of rise.");
      pin("Pan refusal",axle.panOverlap[0],"refusal","Occupied .25 CUBICAL overlaps the native pan bounds here.");
    } else {
      line(mix.shared,"native",{width:2.5});
      pin("R58 plane hit",axle.crossing,"refusal","This crossing is laterally outside the native axle.");
    }
    return "The trial hits the finite upper rear edge at "+coords(axle.route[1])+". Inherited R58 /62 reaches the same Z plane at "+
      coords(axle.crossing)+", beyond x = 3.06. The .25 CUBICAL gives +"+fixed(axle.clearance)+
      " per side in the centred .30 portal. At the edge, its rising occupied envelope already overlaps solid pan. The intended intersection is retained. Fitted aperture and passage remain YELLOW.";
  }

  function drawExchange() {
    box(stock["cb:square-axle"],"native");
    box(stock["cb:seat"],"native");
    box(axle.cushion,"trial");
    face(exchange.floor.points,"native");
    face(exchange.door.points,"native");
    face(exchange.longhouse.points,"trial");
    const gauge = exchange.gauge;
    const floor = gauge.floor_chart_corners.map(point=>shift(point,[1,0,0],choice ? .25 : 0));
    face(gauge.source_section.vertices,"native",{width:2.5});
    const gaugeCenter = exchange.rim;
    face([[-.30,0,-.30],[.30,0,-.30],[.30,0,.30],[-.30,0,.30]]
      .map(offset=>shift(gaugeCenter,offset)),"trial",{dash:true});
    face(floor,choice ? "refusal" : "trial",{width:2.5});
    if (!choice) face(gauge.door_chart_corners,"trial");
    line(mix.shared,"native");
    line([gauge.source_section.center,exchange.rim],"refusal",{dash:true});
    line([axle.crossing,axle.route[1]],"refusal",{dash:true});
    pin("R58 /63",gauge.source_section.center,"native","Departure from shared cell /62. No installed bridge.");
    pin("Floor",exchange.floor.origin,"native",exchange.floor.id+". Signed normal "+coords(exchange.floor.n)+".");
    pin("Floor Gauge",floor[0],choice ? "refusal" : "trial","Ordered corner · "+(choice?"−.010 offset witness.":"+.240 centred witness."));
    pin("Slate Door",exchange.door.origin,"native","Signed normal "+coords(exchange.door.n)+".");
    return "R58 /63, the selected axle edge, Floor Gauge, Slate Door and 45° Longhouse chart retain separate coordinates. "+
      (choice ? "+.250 in the Floor width direction refuses by .010." : "The .60 Gauge admits the centred ordered .12 × .02 section with .240 minimum margin.")+
      " Dashed spans mark un-sealed intervals. The native Door and the detached receiver chart have distinct addresses. No Exchange chamber or occupied receiver is appointed.";
  }

  function drawNeedle() {
    const points = choice ? needle.aimed : needle.retained;
    const angle = choice ? needle.aimedBearing : needle.retainedBearing;
    const type = choice ? "trial" : "native";
    box(stock["cb:table"]);
    line([shift(needle.wheel,needle.wheelAxis,-.45),shift(needle.wheel,needle.wheelAxis,.45)],"native");
    line(needle.retained,"native",{opacity:choice ? .45 : 1,width:2.8});
    if (choice) line(points,"trial",{width:3});
    line([needle.regarding.origin,needle.inkwell],"context",{dash:true});
    line([needle.retained[1],needle.tableContact],"trial",{dash:true});
    for (const axis of [needle.gimbal.axisA,needle.gimbal.axisB])
      line([shift(needle.gimbal.point,axis,-.135),shift(needle.gimbal.point,axis,.135)],"trial");
    seed(needle.inkwell,.075);
    for (const offset of [-.10,.10]) line([[-.14,offset,0],[.14,offset,0]].map(p=>shift(needle.inkwell,p)),"trial",{dash:true});
    pin("Needle",points[1],type,"Origin "+coords(points[0])+". Radius of the retained proxy "+fixed(needle.radius)+".");
    pin("Inkwell",needle.inkwell,"trial","Retained Pointing terminal. The globular witness and two side lines are scale trials.");
    pin("Wheel",needle.wheel);
    pin("Harbor",needle.harbor,"trial","Independent candidate inlet.");
    pin("Pointing origin",needle.regarding.origin,"native","Eye TWO. The Regarding ray and Needle axis retain separate offices.");
    pin("Table contact",needle.tableContact,"trial","Third-Inspectioning Table target. Fitted receiver remains YELLOW.");
    return "Needle starts at "+coords(points[0])+" · signed direction "+coords(angle.direction)+
      " · "+fixed(angle.length)+" extent · elevation "+fixed(angle.elevation)+"° "+
      (angle.elevation===90 ? "· azimuth undefined for the vertical axis." : "· azimuth "+fixed(angle.azimuth)+"° from +Z toward +X.")+
      " The retained Needle is "+fixed(needle.hubOffset)+" extent off the Wheel axis. Common bore refuses. "+
      "Inkwell and side-line geometry remain YELLOW. The globular material precedes the later Rail Line head registration.";
  }

  function drawCloth() {
    const pose = standing.poses[choice];
    box(stock["cb:seat"],"native");
    box(stock["cb:seat-back"]);
    if (pose.steering || pose.translate) pose.seatEdges.forEach(edge=>line(edge,"trial"));
    face(exchange.floor.points,"native");
    face(exchange.door.points,"native");
    if (choice) face(standing.poses[0].cloth,"context",{dash:true});
    face(pose.cloth,choice>1 ? "trial" : "native");
    line(pose.connector,"trial",{width:3});
    line(pose.hinge,"trial",{width:3});
    if (pose.purchase.length) {
      line(pose.purchase,"trial",{dash:true});
      pin("ONE bend",pose.purchase[1],"trial","Retained purchase reference in this frozen trial.");
    }
    pin("Seat ONE",pose.seat,pose.translate?"trial":"native","Moved Seat datum in the locality trial. Native Seat stock remains visible.");
    pin("Sail Cloth",pose.cloth[3],choice>1?"trial":"native","Four-corner stock witness with conserved diagonals in the trials.");
    pin("Floor-side opening trial",pose.floorOpening,"trial","At the Floor comparison level. Folder File binding and receiver remain YELLOW.");
    return pose.label+". Common turn "+fixed(pose.steering)+"° about +Y. Independent pitch "+fixed(pose.pitch)+
      "° about trial +X. Seat trial offset "+fixed(pose.translate)+" X. Connector spans "+
      fixed(standing.connector)+" extent from native Seat-back edge to lower Cloth line. "+
      "The same ONE bend is retained after the hypothetical later RE-STEPs. No mounted joint or consequential change has been verified.";
  }

  function drawProbe() {
    line(standing.post,"native",{width:2.4});
    joint.seventh.forEach(part=>line(part.points,"context"));
    const origin=standing.probeOrigin;
    const targets=[standing.door,standing.harbor,standing.door,standing.harbor,standing.door];
    line([origin,targets[choice]],"trial",{width:3});
    if (choice>=3) line([origin,standing.harbor],"refusal",{dash:true});
    pin("Eye TWO",origin,"native","Regarding origin for this trial.");
    pin("Harbor",standing.harbor,"trial","Candidate inlet.");
    pin("Slate Door",standing.door,"native","Existing source address.");
    pin("Central post",standing.post[0],"native","Common reference only.");
    return (choice>=3 ?
      "Detached Harbor purchase is retained independently of the Regarding ray. The dashed bearing is a placeholder for the still-YELLOW Appointmenting origin and terminus." :
      "Regarding only. Sweep and move on without retaining a purchase.")+
      " Central-post/NINTH mapping, actual Pocketing and continuing Tunneling stay YELLOW. This comparison issues no resource operation.";
  }

  function drawSound() {
    const {wheel, horn, hook, cup, mouth}=standing;
    line([shift(wheel,[0,0,-.42]),shift(wheel,[0,0,.44])],"native");
    line([hook,cup],"context",{dash:true});
    pin("Telephone Hook",hook,"native","Independent hook proxy. Historic line comparison "+fixed(standing.hookBudget)+" extent.");
    pin("COB Sounding Cup",cup,"native","Separate rear PITTONING.");
    pin("Human Mouthing",mouth,"native","Distinct Human Mouth Cup inquiry.");
    if (choice) {
      line(standing.outer,"trial",{width:2.4});
      line(standing.ring,"trial",{width:2.6});
      line([mouth,horn],"trial",{dash:true});
      line(needle.retained,"native",{width:2.4});
      pin("Retained aperture",horn,"trial","Trial +Z axis. Radius "+fixed(standing.bore)+" extent.");
      pin("Quilling Needle",needle.retained[0],"native","Native proxy remains off the column axis.");
    }
    if (choice>=2) {
      const fromClosed = choice===3 || choice===5, towardClosed = choice>=4;
      line([horn,standing.door],fromClosed || towardClosed ? "refusal" : "trial",{dash:true});
      pin(fromClosed ? "FROM closed" : "FROM availability",shift(horn,[.12,.15,0]),fromClosed?"refusal":"trial",
        "Detached availability. The workshop has no recovered resource gate at this address.");
      pin(towardClosed ? "TOWARD closed" : "TOWARD receiver",standing.door,towardClosed?"refusal":"trial",
        "Independently appointed reception is YELLOW.");
    }
    return "Hook budget "+fixed(standing.hookBudget)+" extent. Cap on the Wheel column leaves a .040-radius candidate opening. "+
      "Needle is "+fixed(standing.needleOffset)+" extent off that axis. Common bore refuses. "+
      (choice>=2?"FROM availability and TOWARD acceptance are separate. A closed side interrupts continuing exchange. An independently furnished artifact retains its own standing. No server resource gate is exercised.":"COB Sounding and Human RE-SOUNDING retain separate offices. Aperture mounting and any acoustic or exchange coupling remain YELLOW.");
  }

  function drawFour() {
    box(joint.eight,"context");
    box(joint.sixBounds,"native");
    if (choice) box(standing.fourTrial,"trial");
    line([standing.framedZero,standing.ground],"context",{dash:true});
    pin("Framed ZERO",standing.framedZero,"native","Retained ZERO pointer. Actual Human Groundward registration stays YELLOW.");
    pin("Groundward datum",standing.ground,"native","A separate native reference.");
    if (choice) pin("FOUR placement trial",standing.fourTrial[1],"trial","Ground-aligned display candidate with a 4-extent side.");
    return "Native EIGHT: "+coords(joint.eight[0])+" to "+coords(joint.eight[1])+
      ". Rigid SIX: "+coords(joint.sixBounds[0])+" to "+coords(joint.sixBounds[1])+
      ". THE LAWFUL QUADRANGLING MENTING is the Human-appointed FOUR × FOUR × FOUR CUBICAL. "+
      (choice?"Its trial bounds are "+coords(standing.fourTrial[0])+" to "+coords(standing.fourTrial[1])+". ":"")+
      "World placement and bodily registration remain YELLOW.";
  }

  const renderers = {seam:drawSeam,mix:drawMix,axle:drawAxle,exchange:drawExchange,needle:drawNeedle,
    cloth:drawCloth,probe:drawProbe,sound:drawSound,four:drawFour};
  function draw() {
    surface.replaceChildren();
    const ox = Math.cos(yaw), oz = Math.sin(yaw), ey = Math.cos(elevation), ep = Math.sin(elevation);
    const scale = referenceScale[scene]*zoom;
    projection = point => {
      const [x,y,z] = vector(centers[scene],point);
      return [336+scale*(ox*x-oz*z),190-scale*(ey*y-ep*(oz*x+ox*z))];
    };
    tell("joint-purpose",purpose[scene]);
    tell("joint-reading",renderers[scene]());
    tell("joint-bearing",(cut ? "Section X = "+fixed(sectionX.valueAsNumber)+" · Profiles retain their World coordinates · " : "")+
      "AROUND ABOUT "+fixed(yaw*180/Math.PI)+"° · elevation "+fixed(elevation*180/Math.PI)+"° · "+zoom.toFixed(2)+"×");
  }
  function choose() {
    scene=locality.value;
    options("joint-comparison",alternatives[scene].map((label,i)=>[i,label]));
    get("joint-station-control").hidden=scene!=="mix";
    choice=0;
    selected=null;
    tell("joint-selection","");
    reset();
  }
  function magnify(factor) {
    zoom=Math.min(4,Math.max(.35,zoom*factor));
    draw();
  }
  function turn(yawDelta,elevationDelta) {
    yaw=(yaw+yawDelta+3*Math.PI)%(2*Math.PI)-Math.PI;
    elevation=Math.min(1.48,Math.max(-1.48,elevation+elevationDelta));
    draw();
  }

  options("joint-locality",Object.entries(labels));
  change("joint-locality",choose);
  change("joint-comparison",()=>{choice=Number(comparison.value);draw();});
  change("joint-view",()=>{
    cut=view.value==="section";
    get("joint-section-control").hidden=!cut;
    reset();
  });
  change("joint-section-x",()=>{
    if (sectionX.value === "" || !sectionX.validity.valid) sectionX.value=centers[scene][0];
    draw();
  });
  station.addEventListener("input",draw);
  on("joint-return",reset);
  on("joint-nearer",()=>magnify(1.22));
  on("joint-farther",()=>magnify(1/1.22));
  surface.addEventListener("wheel",event=>{event.preventDefault();magnify(event.deltaY<0?1.12:1/1.12);},{passive:false});
  surface.addEventListener("pointerdown",event=>{
    if (event.button!==0 || event.target.matches("[data-joint-pin]")) return;
    surface.setPointerCapture(event.pointerId);
    drag=[event.clientX,event.clientY];
  });
  surface.addEventListener("pointermove",event=>{
    if (!drag) return;
    const [x,y]=drag;
    drag=[event.clientX,event.clientY];
    turn((event.clientX-x)*.008,(event.clientY-y)*.008);
  });
  surface.addEventListener("lostpointercapture",()=>{drag=null;});
  surface.addEventListener("keydown",event=>{
    const action={ArrowLeft:()=>turn(-.13,0),ArrowRight:()=>turn(.13,0),
      ArrowUp:()=>turn(0,.13),ArrowDown:()=>turn(0,-.13),Home:reset,
      "+":()=>magnify(1.22),"=":()=>magnify(1.22),"-":()=>magnify(1/1.22)}[event.key];
    if (action) {event.preventDefault();action();}
  });
  cut=false;
  choose();
}
