# One square, five looks · local paper model

Copy the code below to a file called **Wobbling-Square.html** and open it in a browser. No network or camera is needed. The two pictures share one sticker. Choose its place and press **Next look**. Switch off **Show a bigger bend** for the small angle used in the prepared comparison.

[Back to the lesson](return.md)

````html
<!doctype html>
<html lang="en">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>One square, five looks</title>
<style>
*{box-sizing:border-box}body{background:#f8f5ed;color:#102d37;max-width:880px;margin:auto;padding:clamp(13px,3vw,30px);font:17px/1.46 system-ui}
header{letter-spacing:.12em;font:700 13px ui-monospace,monospace;color:#08655a;border-bottom:1px solid #b2c8be;padding-bottom:11px}h1{font:clamp(2rem,6vw,3rem)/1.1 Georgia,serif;margin:.45em 0 .2em}
p{margin:.55em 0}button{background:#fffdf8;color:#172f38;font:600 15px system-ui;border:1px solid #98ada4;border-radius:9px;min-height:44px;padding:.45em .78em;cursor:pointer}
button:focus-visible,input:focus-visible{outline:3px solid #c55c1a;outline-offset:3px}button:disabled{opacity:.5;cursor:default}
button[aria-pressed=true],#next{color:white;background:#076355;border-color:#076355}
nav,.row{display:flex;flex-wrap:wrap;gap:7px;align-items:center;margin:14px 0}
nav span{font-weight:650;margin-right:5px}svg{display:block;width:100%;height:auto}#picture{border-radius:14px;overflow:hidden;background:#112e38}
#steps{display:grid;grid-template-columns:repeat(5,1fr);gap:6px;margin-top:12px}
#steps button{min-width:0;padding:.3em .2em;font-size:14px}#steps button[aria-pressed=true]{background:#ffce71;color:#102d37;border-color:#a66a19}
#words{border-left:4px solid #0b7568;padding:.55em .85em;background:#e4ede6;margin:.7em 0}
label{display:flex;gap:6px;align-items:center;min-height:42px;cursor:pointer;font-size:15px}input{width:19px;height:19px;accent-color:#076355}
small{display:block;color:#36535a;font-size:14px}details{border-top:1px solid #bacbc3;margin-top:16px;padding:10px 0}summary{cursor:pointer;font-weight:660}
@media(max-width:540px){body{font-size:16px}nav span{flex-basis:100%}button{font-size:14px}#steps button{font-size:13px}}
</style>
<header>STATION 24 &nbsp; / &nbsp; A PAPER MODEL &nbsp; / &nbsp; TURN ZERO</header>
<h1>One square, five looks</h1>
<p>Imagine a square of paper, 4 steps wide. Draw a blue square 2 steps wide on it. Give it the same middle and turn it a little. Fold the paper along the green line. Can you move the gold sticker without peeling it off?</p>
<nav aria-label="Sticker position"><span>Put the sticker</span><button data-point="0">Near the tip</button><button data-point="1">On the fold</button><button data-point="2">On the still half</button></nav>
<div id="picture"></div>
<div id="steps" role="group" aria-label="Choose a picture"></div>
<div class="row"><button id="prev">← Back</button><button id="next">Next look →</button><button id="reset">Start over</button><label><input type="checkbox" checked id="big">Show a bigger bend</label></div>
<p id="words" aria-live="polite"></p>
<small id="scale"></small>
<details><summary>How does the picture get onto the screen?</summary>
<p>Pretend a tiny eye is looking through a window at the paper. Stretch a thread from the eye to the sticker. Put a dot where the thread crosses the window. That is the sticker’s place in the picture.</p>
<p>The computer keeps the four starting corners and remembers where you stuck your sticker. Each time you press Next, it bends the paper from that same flat start and works out a fresh picture. Only one triangle moves. Try all five looks with the sticker on the fold. Then try them with the sticker near the tip. Which one travels farther?</p>
<p>This page is a drawing lesson. The little eye is a place in the drawing. Both views show the same sticker at the same moment. It does not use a camera. The five pictures do not spend a Machine TURN.</p>
</details>
<script>
const by=id=>document.getElementById(id)
const names=["Flat","Up","Flat","Down","Flat"], signs=[0,1,0,-1,0]
const smallAngle=Math.asin(.01/(Math.SQRT2*Math.cos(Math.PI/8)))
let frame=0,locationIndex=0
const colors={gold:"#ffce71",mint:"#7de3cb",line:"#9bbabf",paper:"#fff6dc"}
const {gold,mint,line,paper}=colors
const path=(pts,col,width=2,dash="",fill="none")=>'<polyline points="'+pts.map(p=>p.join(",")).join(" ")+'" fill="'+fill+'" stroke="'+col+'" stroke-width="'+width+'" stroke-linejoin="round" stroke-linecap="round" stroke-dasharray="'+(dash||'none')+'"/>'
const txt=(x,y,s,color=paper,size=16,anchor="start")=>'<text x="'+x+'" y="'+y+'" fill="'+color+'" font-size="'+size+'" font-weight="600" font-family="system-ui,sans-serif" text-anchor="'+anchor+'">'+s+'</text>'
const dot=([x,y],r,fill,stroke=fill,w=1)=>'<circle cx="'+x+'" cy="'+y+'" r="'+r+'" fill="'+fill+'" stroke="'+stroke+'" stroke-width="'+w+'"/>'
const sticker=p=>dot(p,10,"#152e36",gold,4)+dot(p,3,gold)
function view(i,where,bigger,narrow){
 const angle=signs[i]*(bigger?Math.PI/6:smallAngle)
 // X along the crease. Y is the signed distance from it. Only the positive leaf rotates.
 function fold(x,y){return y>0?[x,y*Math.cos(angle),y*Math.sin(angle)]:[x,y,0]}
 const chosen=[[0,.72],[.30,0],[0,-.61]][where]
 const pos=fold(...chosen)
 // A fixed perspective eye sees a rigidly folded sheet. Focal length is in drawing units.
 function project([x,y,z]){
   const distance=6+.67*y-Math.sqrt(1-.67**2)*z
   return [200+918*x/distance,176-918*(Math.sqrt(1-.67**2)*y+.67*z)/distance]
 }
 const left=project(fold(-1,0)),right=project(fold(1,0)),top=project(fold(0,1)),base=project(fold(0,-1)),o=project(fold(0,0))
 const title=names[i]+" · "+["near the tip","on the fold","on the still half"][where]
 const W=narrow?400:800,H=narrow?594:348
 let g='<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 '+W+' '+H+'" role="img" aria-label="'+title+'"><title>'+title+'</title><rect width="100%" height="100%" fill="#112e38"/>'
 g+=txt(18,28,"1   What the eye sees",mint,17)
 g+=path([left,base,right,left],"#6a979d",1.7,"","#21424f")+path([left,top,right,left],"#86cabe",1.7,"","#245e60")
 // The 2-by-2 measuring square is turned 22.5 degrees on the 4-by-4 sheet.
 const c=Math.cos(Math.PI/8)/2,s=Math.sin(Math.PI/8)/2
 const two=[[-s,c],[c,s],[s,-c],[-c,-s],[-s,c]]
 const outline=[]
 for(let n=0;n<4;n++){
   const [x,y]=two[n],[u,v]=two[n+1]
   outline.push(project(fold(x,y)))
   if(y*v<0)outline.push(project(fold(x+(u-x)*y/(y-v),0)))
 }
 outline.push(project(fold(...two[0])))
 g+=path(outline,"#a2c4ef",2.1)+dot(outline[0],4.3,"#a2c4ef")
 g+=path([base,o,top],paper,1.8,"5 6")+path([left,right],mint,3.8)
 g+=dot(left,4,mint)+dot(right,4,mint)+dot(top,4,paper)+dot(base,4,paper)
 g+=txt(17,181,"B",mint,17)+txt(200,331,"A  ·  Way back",paper,15,"middle")
 g+=txt(19,143,"Fold",mint,15)+sticker(project(pos))
 g+='<g transform="translate('+(narrow?"0 348":"400 45")+')">'
 g+=txt(18,28,"2   Same paper from the side",mint,17)
 g+=path([[36,136],[363,136]],line,1.4,"5 6")
 const side=([x,y,z])=>[198+149*y,136-149*z]
 g+=path([side(fold(0,-1)),[198,136]],"#90adb7",5)+path([[198,136],side(fold(0,1))],mint,5)
 g+=dot(side(fold(...two[0])),4.3,"#a2c4ef")+dot([198,136],6,"#112e38",mint,3)+dot(side(fold(0,1)),4,paper)
 g+=txt(51,114,"Stays flat",line,15)+txt(198,172,"Hinge",mint,15,"middle")+sticker(side(pos))
 g+=txt(18,230,"Look "+(i+1)+" of 5   ·   "+names[i],gold,19)
 return g+'</g></svg>'
}
function render(){
 const bigger=by("big").checked
 by("picture").innerHTML=view(frame,locationIndex,bigger,by("picture").clientWidth<610)
 by("prev").disabled=frame===0
 by("next").textContent=frame===4?"Look again ↺":"Next look →"
 document.querySelectorAll("[data-point]").forEach(b=>b.setAttribute("aria-pressed",Number(b.dataset.point)===locationIndex))
 Array.from(by("steps").children).forEach((b,i)=>b.setAttribute("aria-pressed",i===frame))
 const reason=locationIndex===0?["Start flat. Watch the sticker near the top corner.","The corner lifts. The sticker goes up with it.","The corner comes home. The sticker is back where it began.","The corner dips. The sticker goes down with it.","Flat again. The sticker stayed on the same bit of paper the whole time."][frame]:
 locationIndex===1?"The sticker sits right on the hinge. The paper can bend either way around it, and it stays put.":"This part of the paper stays flat. The other half can wobble without moving your sticker."
 by("words").textContent="Look "+(frame+1)+" of 5. "+reason
 by("scale").textContent=(bigger?"The bend is made much bigger so you can see it.":"The Diorama’s small bend is about 0.44° each way. The blue dot rises or dips by one hundredth of a step.")+" The blue dot on the little square measures the bend. Green B is the hinge. Dotted A leads back through the middle."
}
names.forEach((name,i)=>{const b=document.createElement("button");b.textContent=(i+1)+" "+name;b.onclick=()=>{frame=i;render()};by("steps").append(b)})
document.querySelectorAll("[data-point]").forEach(b=>b.onclick=()=>{locationIndex=Number(b.dataset.point);render()})
by("prev").onclick=()=>{frame=Math.max(0,frame-1);render()}
by("next").onclick=()=>{frame=(frame+1)%5;render()}
by("reset").onclick=()=>{frame=locationIndex=0;by("big").checked=true;render()}
by("big").onchange=render
window.addEventListener("resize",render)
render()
</script>
</html>
````
