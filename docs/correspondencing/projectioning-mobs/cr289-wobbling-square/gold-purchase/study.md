# Two rings · open the example locally

[Return](return.md) · [Find at CENTER](plates/02-back.svg) · [Two views through a miss](plates/05-miss.svg)

The single HTML listing below is a portable copy of the synthetic views with an example Bar and Cross. Save the contents of the code block as `Two-rings.html` and open it in a browser. All controls operate locally. The study cannot read a personal holding, request a camera, upload measurements or issue a Machine receipt. The connected owner controls and machine tests are described in the Return.

Use **BACK HERE → Try another in A → Miss → Cancel → Find Cross → Try held address → RE-CLASP**. Try the tilt and gap separately. Compare 16 mm at 88 mm gap against 20 mm at the face, starting with Eye X at zero. The diagram is magnified. The independent size worksheet below it starts blank. No physical size has been verified.

The code below uses the same local drawing functions as executable `e3c09f1a057e08292ac7512e90d80cb5c404fdcb`. The physical worksheet and the example control sequence belong to this offline document.

````html
<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Two rings · Station 24</title>
<style>
*{box-sizing:border-box}body{font:16px/1.46 system-ui;color:#112e39;background:#f7f3e9;margin:auto;padding:clamp(14px,3vw,32px);max-width:960px}h1{font:clamp(36px,6vw,58px)/1.04 Georgia,serif;margin:14px 0}header{font:bold 13px monospace;color:#076659;letter-spacing:1px;border-bottom:1px solid #9fb1a6;padding-bottom:13px}p{margin:.65em 0}summary{cursor:pointer;font-weight:680;font-size:1.17rem}details{margin-top:18px;padding:16px 0;border-top:1px solid #9fb1a6}button,input,select{font:inherit;cursor:pointer;accent-color:#066761}button,input[type=number],input[type=text],select{border-radius:7px;background:white;border:1px solid #a3b4ad;min-height:42px;padding:.3rem .6rem;color:#112e39}button{font-weight:620;font-size:14px}button:enabled:hover,button:focus-visible{outline:3px solid #45989c}button:disabled,fieldset:disabled{opacity:.52;cursor:default}button#find,button#clasp{background:#ffce68;border-color:#d2a04d}.pair,.ring-views,.ring-controls{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,300px),1fr));gap:12px}.pair{align-items:center}.actions{display:flex;gap:6px;flex-wrap:wrap}canvas{width:100%;border-radius:12px}#status,output{display:block;border-left:3px solid #0e6c61;background:#e0ece5;padding:10px;margin:.65rem 0}.ring-controls{margin:15px 0}label{font-size:14px;font-weight:600;display:flex;align-items:center;gap:6px;justify-content:space-between}input[type=range]{width:52%}fieldset{border:1px solid #9fb1a6;margin:10px 0;padding:12px;border-radius:10px;min-width:0}fieldset label{margin-bottom:5px}input[type=number]{width:105px}input[type=text]{max-width:54%}#cal{height:220px;position:relative;border-radius:12px;background:#102b35;overflow:visible}#cal i{position:absolute;background:#fff}#cal b{position:absolute;top:50%;left:50%;transform:translate(-50%,-50%);border:3px solid #ffcb63;border-radius:50%}.readings{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,185px),1fr));gap:8px}small{display:block;color:#415861}
</style>
<header>PROJECTIONING &nbsp; / &nbsp; STATION 24 &nbsp; / &nbsp; TURN ZERO</header>
<h1>Where is my ring?</h1>
<p>Door ONE, Pocketing ONE. This offline study starts with a held B example. The blue disk is your Bar. No camera, account or live election is connected.</p>
<div class="pair"><canvas id="bar-points" width="640" height="324" role="img" aria-label="Pocket close-up"></canvas><div>
<div class="actions"><button id="back">BACK HERE</button><button id="another">Try another in A</button><button id="miss">Miss</button><button id="cancel">Cancel</button><button id="find">Find Cross</button><button id="again">Try held address</button><button id="clasp">RE-CLASP</button><button id="release">Release Cross</button><button id="restart">Restart example</button></div><p id="status" role="status"></p></div></div>
<details id="at-rest-ring-study" class="ring-study" open>
              <summary>Two rings · compare the gap</summary>
              <p>Synthetic millimetres · magnified. No camera. Change the worn ring without moving your Cross.</p>
              <div class="ring-views">
                <canvas data-seat width="640" height="580" role="img" aria-label="Seated view of both rings"></canvas>
                <canvas data-side width="640" height="580" role="img" aria-label="Oblique view of the same pose"></canvas>
              </div>
              <div class="ring-controls">
                <label>Gap in mm <input type="range" min="0" max="130" value="84" data-gap /></label>
                <label>Slide in mm <input type="range" min="-95" max="95" value="0" data-slide /></label>
                <label>Tilt in degrees <input type="range" min="-90" max="180" value="0" data-tilt /></label>
                <label>Eye X in mm <input type="range" min="-120" max="120" value="0" data-eye /></label>
                <label>Worn Ø in mm <input type="range" min="12" max="28" value="20" data-diameter /></label>
                <label>Visibility
                  <select data-loss>
                    <option value="clear">Clear</option>
                    <option value="covered">Corner covered</option>
                    <option value="stale">Camera moved</option>
                  </select>
                </label>
              </div>
              <output data-pose aria-live="polite"></output>
              <p data-sight></p>
              <p data-cut></p>
              <p>Gold shows the fixed Monitor ring. Dashes show the worn ring. The blue disk is the Bar.
                Shading marks the lower camera limit at the ring’s centre depth. A red cross is a miss.</p>
              <p>Model only. Outer Ø on the Monitor is 20 mm. Neither physical size nor contact is verified.</p>
            </details>
<details id="measure"><summary>Check a real diameter on this display</summary>
<p>Optional and local. Use the <b>outer edge</b> throughout. Fix your screen settings. Measure two perpendicular worn diameters twice with a suitable instrument. Record the worst-case bounds of each instrument, including reading and edge uncertainty. Set your tolerance before drawing the target. Zero difference is the aim.</p>
<fieldset id="plan"><legend>1 · Worn ring and method</legend>
<label>Instrument / method <input type="text" id="method"></label>
<div class="readings" id="before"></div>
<p>Measure both white spans below, end to end, with a physical reference. Both lines are 160 CSS units long. Their physical lengths can differ.</p>
<div class="readings" id="scale"></div>
<button id="size">Set size and freeze plan</button></fieldset>
<div id="cal"><i style="width:160px;height:2px;top:16px;left:50%;transform:translateX(-50%)"></i><i style="height:160px;width:2px;left:12px;top:30px"></i><b hidden></b></div>
<fieldset id="measurements" disabled><legend>2 · Independently measure both displayed spans twice in mm</legend>
<div class="readings" id="after"></div><button id="compare">Compare</button></fieldset>
<output id="report" aria-live="polite">Unmeasured. Do not infer physical size from this drawing.</output>
<button id="reset">Clear calibration</button>
<p>One measurement pair per axis gives a repeatability range. The target uses the mean of all four worn readings. For each display axis the conservative comparison interval uses the extrema of its repeats and of all worn readings, widened by both declared bounds. Each axis must fit entirely inside ± tolerance. A disjoint interval is a mismatch. An overlap alone is inconclusive.</p>
<small>Keep the full target on a single flat display. Clear calibration if you change monitors or display settings, even when the browser does not detect a change. This checks spans only. No depth, contact, force or transfer is inferred.</small>
</details>
<script>
// A dimensioned example, independent of CSS length and the Machine's EX-TENT.
// Face XY at Z=0, +Z toward the Human. All model lengths below are millimetres.
const add = (a, b) => a.map((x,i) => x+b[i])
const sub = (a, b) => a.map((x,i) => x-b[i])
const scale = (a,k) => a.map(x => x*k)
const dot = (a,b) => a.reduce((s,x,i) => s+x*b[i],0)
const unit = a => scale(a,1/Math.hypot(...a))
const cross = ([a,b,c],[x,y,z]) => [b*z-c*y, c*x-a*z, a*y-b*x]
const X = [1,0,0], Y = [0,1,0]
const rad = degrees => degrees * Math.PI/180
const at = (center,u,v,x,y) => add(center,add(scale(u,x),scale(v,y)))
const corners = (center,u,v,r) => [[-r,-r],[r,-r],[r,r],[-r,r]].map(([x,y]) => at(center,u,v,x,y))
const face = corners([0,0,0],X,Y,60)
const onFace = ([u,v]) => [120*u,120*v,0]
const mm = a => a.map(v => Number(v.toFixed(2))).join(", ")
const fieldSlope = Math.tan(rad(52))

function pose(address, {gap=84,slide=0,tilt=0,eye=0,diameter=20,loss="clear"} = {}) {
  const target = onFace(address)
  const worn = add(target,[slide,0,gap])
  const c = Math.cos(rad(tilt)), s = Math.sin(rad(tilt))
  const u = [c,0,-s], normal = [s,0,c]
  // A 24 mm fingertip reference with a (2,-1) mm off-centre grip.
  const origin = at(worn,u,Y,-2,1)
  const four = corners(origin,u,Y,12)
  const minimum = Math.min(gap-Math.abs(s)*diameter/2, ...four.map(p=>p[2]))
  const near = minimum < -1e-9
  const t = Math.abs(c) < 1e-9 ? null : gap/c
  const hit = t === null ? null : sub(worn,scale(normal,t))
  const edge = hit && 60-Math.max(Math.abs(hit[0]),Math.abs(hit[1]))
  const status = near ? "solid plane crossed" : loss !== "clear" ? "unregistered" :
    t === null ? "parallel" : c < 0 ? "backward" : edge < 0 ? "outside" : "finite"
  const lower = 74-gap*fieldSlope
  // Synthetic pinhole at (0,74,0) looking toward +Z. Test the four actual depths.
  const visible = four.every(([x,y,z]) => z>0 && Math.abs(x)<=z*Math.sqrt(3) && Math.abs(y-74)<=z*fieldSlope)
  const seen = loss === "clear" && visible && !near
  const residual = status === "finite" ? Math.hypot(...sub(add(hit,scale(normal,t)),worn)) : null
  return {target,worn,origin,u,normal,four,minimum,t,hit,edge,status,lower,seen,residual,
    clipped:Math.max(...target.map(Math.abs))+10>60,eye,diameter,tilt,gap,slide,loss}
}

// Both panels consume one pose. A second Eye never edits its registered point.
function draw(canvas,p,current,side) {
  const ctx=canvas.getContext("2d")
  const bg="#0b2029", ink="#f6f4e9", mint="#79d8c8", gold="#ffcb63", coral="#ffa891"
  const eye=side ? [350,180,320] : [p.eye,0,440]
  const forward=unit(sub(side ? [0,0,46] : [0,0,0],eye))
  const right=unit(cross(forward,Y)), up=cross(right,forward)
  const project=q=>{
    const d=sub(q,eye), k=(side ? 525 : 570)/dot(d,forward)
    return [160+k*dot(d,right),142-k*dot(d,up)]
  }
  const text=(x,y,str,color=ink)=>{ctx.fillStyle=color;ctx.fillText(str,x,y)}
  function line(points,color,width=1.4,dash=[],closed=false,fill=null) {
    ctx.beginPath()
    points.forEach((q,i)=>i ? ctx.lineTo(...project(q)) : ctx.moveTo(...project(q)))
    if(closed)ctx.closePath()
    if(fill){ctx.fillStyle=fill;ctx.fill()}
    ctx.strokeStyle=color;ctx.lineWidth=width;ctx.setLineDash(dash);ctx.stroke();ctx.setLineDash([])
  }
  const ring=(q,u,r,dash=[])=>line(Array.from({length:96},(_,i)=>{
    const a=i*Math.PI/48
    return at(q,u,Y,r*Math.cos(a),r*Math.sin(a))
  }),gold,2.2,dash,true)
  function mark(point,color,r) {
    ctx.beginPath();ctx.arc(...project(point),r,0,2*Math.PI);ctx.fillStyle=color;ctx.fill()
  }
  function labels(poly,prefix,color) {
    poly.forEach((v,i)=>{
      const [x,y]=project(v)
      mark(v,color,2)
      text(x+(i===0||i===3?-18:4),y+(i<2?13:-5),prefix+(i+1),color)
    })
  }
  ctx.save();ctx.scale(2,2);ctx.fillStyle=bg;ctx.fillRect(0,0,320,290)
  ctx.font="600 12px system-ui"
  text(12,20,side?"OBLIQUE   /   SAME INSTANT":"SEATED   /   EYE X "+p.eye,mint)
  text(232,20,"SYNTHETIC")
  ctx.save();ctx.beginPath();ctx.rect(0,27,320,227);ctx.clip()
  line(face,mint,1.6,[],true,"#173b44")
  // Shade a slice of the blind region at the worn centre depth, projected on the face as a key.
  const v=Math.max(-60,Math.min(60,p.lower))
  if(v>-60)line([face[0],face[1],[60,v,0],[-60,v,0]],"#b47874",1,[],true,"#6e363c88")
  line([[-60,0,0],[60,0,0]],"#41616b",1)
  line([[0,-60,0],[0,60,0]],"#41616b",1)
  labels(face,"M",mint)
  if(!p.clipped)ring(p.target,X,10)
  else mark(p.target,coral,3)
  if(current)mark(onFace(current),"#85c6ff",4)
  if(p.loss==="clear" && p.minimum>=-1e-9) {
    line([p.worn,[p.worn[0],p.worn[1],0]],ink,1,[2,3])
    if(p.status==="finite"){
      line([p.worn,p.hit],mint,1.5)
      mark(p.hit,mint,2.3)
    }
    line(p.four,ink,1.1,[],true)
    ring(p.worn,p.u,p.diameter/2,[4,3])
    labels(p.four,"H",ink)
    if(!p.seen)text(11,247,"Outside model camera field",coral)
  }
  ctx.restore()
  if(p.status!=="finite")text(12,39,"×  "+p.status.toUpperCase(),coral)
  if(p.clipped)text(12,226,"Target clipped · no size comparison",coral)
  text(12,276,"M  Ø20     H  Ø"+p.diameter+"     gap "+p.gap+" mm     "+p.tilt+"°",gold)
  ctx.restore()
}

function showRingStudy(panel,address,current) {
  const el=key=>panel.querySelector("[data-"+key+"]")
  if(!address) {
    for(const id of ["seat","side"])el(id).getContext("2d").clearRect(0,0,640,580)
    for(const id of ["pose","sight","cut"])el(id).textContent=""
    panel.open=false
    return
  }
  const values=Object.fromEntries(["gap","slide","tilt","eye","diameter"].map(k=>[k,el(k).valueAsNumber]))
  const p=pose(address,{...values,loss:el("loss").value})
  draw(el("seat"),p,current,false)
  draw(el("side"),p,current,true)
  el("pose").textContent="M ("+mm(p.target)+") · H ("+mm(p.worn)+") mm. Slide "+p.slide+
    " mm. "+(p.clipped?"The target does not fit.":"Outer diameter difference "+(20-p.diameter)+" mm.")+
    " Minimum model clearance "+p.minimum.toFixed(2)+" mm."
  el("sight").textContent=p.seen?"Four corners in the model field. No physical observation.":
    "No camera fix. "+(p.loss==="stale"?"Pose stale. Register again.":p.loss==="covered"?"Corner covered.":
    p.minimum<0?"Solid crossing refused.":"The model camera loses a corner.")+" Your Cross still holds."
  el("cut").textContent=p.status==="finite"?
    "Synthetic inward normal meets M at ("+mm(p.hit)+") mm. Nearest edge "+p.edge.toFixed(2)+
    " mm. Inverse error "+p.residual.toExponential(1)+" mm. No contact or LOCK inferred.":
    "No usable reach · "+p.status+". Your elected address has not moved."
}
function drawBarPoints(bar, cross, found = false) {
    const canvas = this.element("bar-points")
    canvas.hidden = !bar && !cross
    const current = bar && (bar.phase === "returned" ? [0, 0] : bar.address)
    canvas.dataset.regardAddress = current?.join(",") ?? ""
    canvas.dataset.crossAddress = cross?.address.join(",") ?? ""
    canvas.dataset.crossChart = cross?.held.chart ?? ""
    const ink = canvas.getContext("2d")
    if (!ink) return
    ink.clearRect(0, 0, canvas.width, canvas.height)
    if (canvas.hidden) return

    // A full-pocket view keeps even the outermost legal marks in sight.
    const locate = ([u, v]) => [160 + u * 272, 70 - v * 104]
    const disk = "#84c7ff", gold = "#ffcb63"
    ink.save()
    ink.scale(2, 2)
    ink.fillStyle = "#102b35"
    ink.fillRect(0, 0, 320, 162)
    ink.strokeStyle = "#385761"
    for (const v of [-.25, 0, .25]) {
      ink.beginPath()
      ink.moveTo(...locate([v, -.5]))
      ink.lineTo(...locate([v, .5]))
      ink.moveTo(...locate([-.5, v]))
      ink.lineTo(...locate([.5, v]))
      ink.stroke()
    }
    ink.strokeStyle = "#80afa9"
    ink.strokeRect(24, 18, 272, 104)
    ink.strokeStyle = "#f4f1df"
    ink.beginPath()
    ink.moveTo(153, 70)
    ink.lineTo(167, 70)
    ink.moveTo(160, 63)
    ink.lineTo(160, 77)
    ink.stroke()

    function mark([x, y], ring) {
      ink.beginPath()
      ink.arc(x, y, ring ? 9 : 4.5, 0, Math.PI * 2)
      if (ring) {
        ink.strokeStyle = gold
        ink.lineWidth = 2.5
        ink.stroke()
      } else {
        ink.fillStyle = disk
        ink.fill()
      }
    }
    if (current) mark(locate(current), false)
    if (cross) {
      const [x, y] = locate(cross.address)
      mark([x, y], true)
      if (found) {
        ink.strokeStyle = gold
        ink.lineWidth = 1.5
        ink.setLineDash([4, 3])
        ink.beginPath()
        ink.arc(x, y, 15, 0, Math.PI * 2)
        ink.stroke()
      }
    }
    ink.font = "600 13px system-ui"
    ink.fillStyle = disk
    ink.fillText("●  Bar", 24, 146)
    ink.fillStyle = cross ? gold : "#c1d1d4"
    ink.fillText(cross ? "○  Cross held" : "Cross open", 99, 146)
    ink.fillStyle = "#f4f1df"
    ink.fillText("+  Center", 230, 146)
    ink.restore()
  }
const id=s=>document.getElementById(s)
const H=[.125,-.10],I=[.25,-.125],C=[0,0]
let live=true,bar=H,phase="locked",chart="B"
function update(action) {
 let note=""
 if(action==="restart"){live=true;bar=H;phase="locked";chart="B"}
 if(action==="back"||action==="cancel"){bar=C;phase="returned"}
 if(action==="another"){bar=I;phase="preview";chart="A"}
 if(action==="miss")note="Outside the face. Both valid marks stay. "
 if(action==="find")note="Ring right and below CENTER. Bar unchanged. "
 if(action==="again"){bar=H;phase="preview"}
 if(action==="clasp")phase="locked"
 if(action==="release")live=false
 id("clasp").disabled=!live||bar!==H||phase!=="preview"
 id("find").disabled=id("release").disabled=!live
 id("again").disabled=!live||phase==="locked"
 id("another").disabled=phase==="locked"
 id("cancel").disabled=phase!=="preview"
 id("miss").disabled=!live
 drawBarPoints.call({element:id},{phase,address:bar},live?{address:H,held:{chart:"B"}}:null,action==="find")
 id("status").textContent=note+"Bar "+phase+" in "+chart+" ["+bar.join(", ")+"]. "+(live?"Cross held in B [0.125, −0.10].":"Cross open.")
 const panel=id("at-rest-ring-study");panel.hidden=!live
 if(action==="restart")panel.open=true
 showRingStudy(panel,live?H:null,bar)
}
document.querySelectorAll(".actions button").forEach(b=>b.onclick=()=>update(b.id))
id("at-rest-ring-study").oninput=()=>update("pose")
update("restart")
function fields(group,prefix,names) {
 names.forEach((name,i)=>{let l=document.createElement("label"),e=document.createElement("input")
 e.type="number";e.step="any";e.min="0";e.id=prefix+i;l.textContent=name;l.append(e);id(group).append(l)})
}
const axes=["X₁ mm","X₂ mm","Y₁ mm","Y₂ mm"]
fields("before","w",[...axes,"Worn ± mm","Tolerance ± mm"])
fields("scale","s",["Width mm","Height mm","Display ± mm"])
fields("after","d",axes)
const values=(p,n)=>Array.from({length:n},(_,i)=>id(p+i).valueAsNumber)
const mean=a=>a.reduce((x,y)=>x+y)/a.length
const spread=a=>Math.max(...a)-Math.min(...a)
const report=t=>id("report").textContent=t
const target=id("cal").querySelector("b")
const stamp=()=>[innerWidth,innerHeight,devicePixelRatio,screen.width,screen.height,window.visualViewport?.scale,screen.orientation?.angle].join("/")
let saved=null
function reset(){saved=null;target.hidden=true;id("plan").disabled=false;id("measurements").disabled=true;document.querySelectorAll("#scale input,#after input").forEach(e=>e.value="");report("Recheck both white spans before sizing.")}
id("reset").onclick=reset
function changed(){if(saved&&saved!==stamp())reset()}
window.addEventListener("resize",changed)
window.visualViewport?.addEventListener("resize",changed)
window.addEventListener("focus",changed)
id("size").onclick=()=>{
 const w=values("w",6),s=values("s",3)
 if(!id("method").value.trim()||![...w,...s].every(v=>v>0&&isFinite(v)))return report("Enter the method and all positive measurements, bounds and tolerance.")
 const diameter=mean(w.slice(0,4)), width=diameter*160/s[0],height=diameter*160/s[1]
 if(Math.min(width,height)*devicePixelRatio<24||Math.min(width,height)<12)return report("Too few pixels to draw a clear open target.")
 if(width>id("cal").clientWidth-40||height>174)return report("Target would clip. No shrinking. Choose a larger display.")
 saved=stamp();target.style.width=width+"px";target.style.height=height+"px";target.hidden=false
 id("plan").disabled=true;id("measurements").disabled=false
 report("Target Ø "+diameter.toFixed(3)+" mm. Worn X − Y "+(mean(w.slice(0,2))-mean(w.slice(2,4))).toFixed(3)+" mm. Measure the displayed outer edge independently.")
}
id("compare").onclick=()=>{
 changed();if(!saved)return
 const d=values("d",4),w=values("w",4),b=id("w4").valueAsNumber+id("s2").valueAsNumber,tol=id("w5").valueAsNumber
 if(!d.every(x=>isFinite(x)&&x>0))return report("Take all four display readings.")
 let results=[0,2].map(i=>{
 const axis=d.slice(i,i+2),low=Math.min(...axis)-Math.max(...w)-b,high=Math.max(...axis)-Math.min(...w)+b
 return {text:(i?"Y":"X")+" Δ "+(mean(axis)-mean(w)).toFixed(3)+" mm ["+low.toFixed(3)+", "+high.toFixed(3)+"], repeat range "+spread(axis).toFixed(3),status:low>tol||high< -tol?2:low>= -tol&&high<=tol?0:1}
 })
 report(["Within declared tolerance","Inconclusive","Mismatch"][Math.max(...results.map(r=>r.status))]+". "+results.map(r=>r.text).join(" · ")+". Worn range "+spread(w).toFixed(3)+" mm.")
}
</script></html>
````
