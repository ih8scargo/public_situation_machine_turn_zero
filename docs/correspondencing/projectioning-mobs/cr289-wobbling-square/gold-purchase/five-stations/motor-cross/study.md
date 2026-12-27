# Station 26 · Keep the gold Cross

Save this block as **Station-26-Card-2.html**. Open the file locally. Everything is included. The comparison uses invented courses, the filed geometry and no camera.

1. Open Motor Card 2. Try the other Bar. Turn the Card and return to your prior view.
2. Inspect a Cage face. Cross twice. Try the outside face and the Letter join.
3. Step through a winding. Choose Before wrap, Next, Previous. The Station stays put.
4. Compare two paths. Try declining, then asking again. Check the two final B marks and the decision before each endpoint.
5. Try Up and Down at 26. Reverse the Stations. BACK HERE, Find Cross, Return to prior Regard, Try the Cross point and RE-CLASP each have separate effects. Release ends this example’s purchase.

[Evidence and replay](evidence.md) · [Return](return.md)

````html
<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Station 26 · Card 2 and the gold Cross</title>
<style>
*{box-sizing:border-box}body{margin:0;background:#f5f3eb;color:#142f3a;font:16px/1.47 system-ui,sans-serif}
main{max-width:1080px;margin:auto;padding:clamp(13px,3vw,34px)}
header,.row{display:flex;flex-wrap:wrap;align-items:center;gap:7px}
header{border-bottom:1px solid #b6c7be;padding-bottom:13px;justify-content:space-between}
.kicker,header{font:700 12px/1.4 ui-monospace,monospace;letter-spacing:.1em;color:#215f59;text-transform:uppercase}
h1,h2,p{margin:0}h1{font:clamp(30px,4.25vw,47px)/1.1 Georgia,serif;letter-spacing:-.025em;margin:18px 0 8px}
h2{font-size:19px;line-height:1.3;margin-bottom:6px}p{margin-bottom:10px}strong{font-weight:670}
button,select{min-height:42px;font:650 14px/1.2 system-ui,sans-serif;background:#fffcf5;color:#143944;padding:8px 12px;border:1px solid #a0b5af;border-radius:8px;cursor:pointer}
button:hover{background:#dcebe5}button[aria-pressed=true],.primary{color:white;background:#09665d;border-color:#09665d}
button.primary:hover{background:#034940}button:disabled{opacity:.48;cursor:default}*:focus-visible{outline:3px solid #bd561c;outline-offset:3px}
#view,#rail{background:#102f3b;border-radius:14px;overflow:hidden;margin:14px 0}
svg{display:block;width:100%;height:auto}
.grid{display:grid;grid-template-columns:1fr 1fr;gap:20px}
.choices{display:grid;grid-template-columns:repeat(5,minmax(0,1fr));gap:5px;padding:4px 0 8px}
.choices button{padding:6px 1px;min-height:48px;font-size:15px}
small,.note{font-size:14px;color:#395761;display:block}
label{display:inline-flex;align-items:center;gap:6px;font-size:14px;font-weight:550;min-height:38px}
input{accent-color:#09665d}input[type=checkbox]{height:19px;width:19px}
#message{padding:9px 12px;background:#e0ece3;border-left:4px solid #177468;margin:13px 0;min-height:45px}
section,details{border-top:1px solid #b6c7be;margin-top:17px;padding-top:15px}
summary{cursor:pointer;font-weight:680;font-size:18px;margin-bottom:9px}#slide{width:100%;height:30px;cursor:ew-resize}
table{width:100%;border-collapse:collapse;font-size:14px;margin:7px 0 14px;font-variant-numeric:tabular-nums}
td,th{text-align:left;padding:6px 4px;border-bottom:1px solid #ccd7d2;overflow-wrap:anywhere}th{font-weight:650}
footer{margin:18px 0 8px;font-size:13px;color:#3b555e}
code{overflow-wrap:anywhere}#grip{margin:8px 0}.row+.row{margin-top:6px}
@media(max-width:730px){.grid{grid-template-columns:1fr;gap:14px}body{font-size:15px}.choices button{font-size:13px}header{font-size:11px}td,th{font-size:12px}button{padding:8px 9px}#view{margin:10px 0}h1{font-size:30px}}
#three,#tipplot{overflow:hidden;background:#102f3b;border-radius:12px;margin:12px 0}
#tipplot{max-width:690px}#sense{font-weight:620;background:#e3ece6;padding:10px 12px;border-left:4px solid #09665d}
#distance{font-size:14px;margin:8px 0 12px;color:#355761}#sliders>div,#railControl>div{display:grid;grid-template-columns:1fr minmax(100px,40%);gap:6px}
#sliders input,#railControl input{min-width:0;width:100%}#under,#frames{padding-top:9px}
#under p,#frames p,#tiptext{font-size:15px}.presets button{padding:7px 10px}output{font-weight:bold}
@media(max-width:430px){#sequence button{font-size:12px;padding:5px 2px}#origins table{table-layout:fixed}#origins th:first-child{width:18%}}
#motor{margin:14px 0}#shortRead{padding-top:8px}
#instrument{width:min(840px,95vw);max-width:95vw;max-height:91dvh;overflow:auto;overscroll-behavior:contain;padding:0 clamp(12px,3vw,24px);color:#153444;background:#fcfbf5;border:1px solid #a1bfb7;border-radius:16px;overflow-wrap:anywhere;font-size:15px}
#instrument::backdrop{background:#082732b5}
#instrument section{padding:0}
#instrument .rim{justify-content:space-between;padding:12px 0;background:#fcfbf5}
#instrument .rim:first-child{position:sticky;top:0;border-bottom:1px solid #9cbdb6;z-index:2}
#instrument button,#instrument select{padding:6px 10px;min-width:0;max-width:100%}
#instrument label{max-width:100%;flex-wrap:wrap}
#tabs{margin:12px 0}#note{padding:10px 13px;border-left:4px solid #137a6f;background:#e4f3ec}
#note[aria-invalid=true]{background:#fff0d9;border-color:#ad5512}
#instrument svg{background:#102f3b;border-radius:11px;margin:14px 0}
#instrument table{table-layout:fixed;width:100%;font-size:14px}#instrument code{font-size:13px}
#trail{border-left:3px solid #49857e;padding-left:16px;margin:16px 0}
#trail li{padding:2px 0}#trail ol{margin:0 0 0 12px;padding:0 0 0 12px}
#trail li:last-child{color:#006559;font-weight:bold}
#still{font-size:13px;color:#405d63}
@media(max-width:520px){#tabs{display:grid;grid-template-columns:1fr 1fr}#instrument button{font-size:13px}#instrument table{font-size:12px}}
</style>
<main>
<header><span>Projectioning &nbsp; / &nbsp; Door ONE &nbsp; / &nbsp; Pocketing ONE</span><span>PRETEND · TURN ZERO</span></header>
<h1 id="headline"></h1>
<p id="intro"></p><div class="row"><button onclick="document.getElementById('observe').scrollIntoView()">Go to the three Squares ↓</button><button onclick="document.getElementById('pixels').open=true;document.getElementById('pixels').scrollIntoView()">Compare the .010 tips ↓</button></div>
<section id="motor">
 <div class="row">
 <button class="primary" id="openMotor" aria-haspopup="dialog">Open Motor Card 2 · Cross</button>
 <button id="openCell">Inspect a Cage face</button><button id="openHelix">Step through a winding</button><button id="openRoute">Compare two paths</button>
 </div>
 <small id="shortRead"></small>
</section>
<dialog id="instrument" aria-labelledby="cardTitle">
 <div class="row rim"><b id="cardTitle">Card 2 · Cross</b><button id="leaveCard">Return to prior view</button></div>
 <div id="tabs" class="row"><button>Purchase</button><button>Cage</button><button>Winding</button><button>Paths</button></div>
 <p role="status" id="note"></p>
 <section id="tab0">
 <h2>Which point did I hold?</h2>
 <div class="row"><button id="counter">Read reciprocal facing</button><button id="wrong">Substitute the other Bar</button><button id="stale">Try expired occasion</button></div>
 <div id="cardPlate"></div><div id="cardRead"></div>
 <details><summary>Source and inverse of both Fold images</summary><div id="cardDetail"></div></details>
 </section>
 <section id="tab1">
 <h2>Can I cross this face?</h2>
 <div class="row"><label>Compare <select id="faceChoice"><option value="0">Interior Y+</option><option value="1">Containing cell Y+</option><option value="2">Outside X−</option></select></label>
 <button id="opposite">Other side</button><button id="linkLetter">Try Letter join</button></div>
 <div id="facePlate"></div><div id="faceRead"></div>
 <details><summary>Ordered FOUR and first missing inputs</summary><div id="faceDetail"></div></details>
 </section>
 <section id="tab2"><h2>What changes after one winding?</h2>
 <div class="row"><button id="cwBack">Previous</button><button id="cwWrap">Before wrap</button><button id="cwNext">Next</button><button id="cwReturn">Reverse to start</button><button id="transfer">Try transfer</button></div>
 <div id="coilPlate"></div><div id="coilRead"></div>
 <details><summary>Compare registered bearings</summary><div id="coilDetail"></div></details>
 </section>
 <section id="tab3"><h2>Same endpoint, different acts</h2>
 <p>Public fixture only. A real Teacher receives only a separately elected result.</p>
 <div class="row"><label>Student B <select id="route">
 <option value="direct">Direct</option><option value="enter">Enter help</option><option value="decline">Decline</option><option value="revisit">Decline, then revisit</option>
 </select></label><button id="less">Prior act</button><button id="more">Next act</button><button id="finish">Show end</button><button id="duplicate">Replay same input</button></div>
 <div id="trail"></div><div id="story"></div>
 <button id="archived">Try archived marks</button><button id="teacher">What reaches A?</button>
 </section>
 <div class="rim row"><span id="still"></span><button id="returnCard">Close Card</button></div>
</dialog>
<div id="view"></div>
<div class="grid">
<div><h2>1 &nbsp; Choose a Station</h2><div class="choices" id="stations" role="group" aria-label="Station"></div>
<div class="row"><button id="previous">← Previous</button><button id="next">Next →</button><button id="reverse">Reverse order</button></div>
<small id="direction"></small></div>
<div><h2>2 &nbsp; Choose a Fold</h2><div class="choices" id="looks" role="group" aria-label="Fold"></div>
<div class="row"><label><input type="checkbox" id="enlarge" checked>Enlarge depth ×100</label><label>Chart <select id="chart"><option>B</option><option>A</option></select></label></div>
<small id="foldread"></small></div></div>
<div role="status" aria-live="polite" aria-atomic="true" id="message"></div>
<div class="row"><button class="primary" id="home">BACK HERE</button><button id="tryOther">Try a different point</button><button id="miss">Try outside</button><button id="cancel">Cancel trial</button><button id="find">Find Cross</button><button id="tryHeld">Try the Cross point</button><button id="clasp">RE-CLASP in PRETEND</button></div>
<small id="grip"></small>
<section aria-labelledby="observe">
<h2 id="observe">3 &nbsp; What did I move?</h2>
<div class="row"><button onclick="document.querySelector('header').scrollIntoView()">↑ Station and Fold</button><button onclick="home()">BACK HERE</button></div><p>Keep the same Station and Fold. Reach toward the screen, point somewhere else, or draw a copy of the ring toward you. Each observation is a calculated example.</p>
<div id="sequence" class="choices" role="group" aria-label="Observation"></div>
<div id="three"></div>
<div class="row"><button id="recordOne">Record one local example</button><small role="status" id="recordResult">Optional · simulated only · clears on restart</small></div><div id="sense" role="status" aria-live="polite" aria-atomic="true"></div>
<div id="distance"></div>
<div class="row presets"><button id="handOnly">Hand +10</button><button id="ringOnly">Ring +10</button><button id="both">Both +10</button><button id="tilt">Tip up 5°</button><button id="rise">Hidden rise</button><button id="start">Restore accepted HERE</button></div>
<div class="grid" style="margin-top:12px">
<div><h2>Move the finger</h2><div id="sliders"></div></div>
<div><h2>Move the copy</h2>
<div id="railControl"></div>
<div class="row"><button id="away">Push away</button><button id="zero">Zero slide</button><button id="toward">Draw toward</button></div>
<label for="anchor">Look at the Fold by</label> <select id="anchor"><option value="center">CENTER</option><option value="cross">Original grip</option><option value="bar">Blue Bar</option></select>
<p class="note" id="components"></p>
<label for="fault">Visibility or ray</label> <select id="fault"><option value="ok">Reading available</option><option value="parallel">Parallel</option><option value="back">Backward</option><option value="outside">Outside face</option><option value="covered">Corner covered</option><option value="denied">Permission withdrawn</option></select></div></div>
<details id="under" open><summary>Understage Room · lock one axis</summary>
<p>Simulated movement stays visible. The lock constrains only your PRETEND response. The two other directions are free.</p>
<div class="row"><label>Lock <select id="lock"><option>None</option><option>UP</option><option>OUT</option><option>ACROSS</option></select></label>
<button id="ref">Set trial HERE</button><button id="unref">Use accepted HERE</button></div>
<div id="response"></div></details>
<details id="frames"><summary>See the four corners and the return</summary><div id="origins"></div>
<p>All coordinates in these trials are simulated millimetres. The sheet runs from −45 to +45 across and −15 to +100 in reach. Beyond those limits the drawing is extended by calculation. The footprint alone cannot tell you height. No camera is active.</p></details>
</section>
<details id="pixels"><summary>Do the two .010 tips land on different pixels?</summary>
<p>Both tips miss the actual Monitor. This separate diagram moves their own midpoint into a small picture. Try a different scale or look back the other way.</p>
<div class="row"><label><input id="zoom" type="checkbox" checked>Magnify ×200</label><label><input id="inverse" type="checkbox">Folded to straight</label></div>
<div id="tipplot"></div><div id="tiptext"></div></details>
<details id="body"><summary>See the same Station from each hip</summary>
<div class="row"><label>Pitch about S <select id="pitch"><option value="0">Neutral</option><option value="-45">−45°</option><option value="45">+45°</option></select></label></div>
<div id="readings"></div><p>Pitch moves the two hip references. The pipe stays put. The joint that would carry a real load from Seat and Stanchion is still missing.</p></details>
<details id="ledger"><summary>Check the Fold, the FOUR and the way back</summary><div id="facts"></div>
<p>Diagonal B stays fixed. At the crease both normals remain available. Follow A back through CENTER. A new trial starts on the original flat FOUR.</p>
<p>BACK HERE restores Station 24, a flat Fold, neutral hips, a centered Bar and zero slide. Find changes the view only. Try puts a trial on the gold point. RE-CLASP checks that point. Only Release lets go.</p>
<div class="row"><button id="release">Release Cross</button><button id="restart">Restart example</button><button id="land">Test 27 → 28 support</button></div><p id="refusal" role="status"></p></details>
<footer>CR-290 · AT REST YELLOW · Documentary example · Card and native comparisons from e24e9e4e · geometry from 80cd9c28 and the local grip of 49fa7bc5. No camera, stored personal data, live LOCK, mounted transfer or material TURN. Reload restarts the example.</footer>
</main>
<script>
'use strict'
const D={"build":"80cd9c287c930dc5bf266fc9fe39e5e02fce41a8","region":"cb:EIGHT-region-7","bounds":[24,28],"pipe":"812ccc21aaedc5135f6e907e0bf2aa8b220ad5745f1daae09d26db1e3f921af2","motorRevision":"d6a3246847829635923ca05b5c81b0a37fdab11a","observedLabels":[24,28,null,null,null],"rows":[{"k":24,"id":"cb:yt-pipe/station/24","ref":[1.7,3.6,-3.0000000000000004],"refB":[4.7,2.019999999999999,-3.2],"trial":[1.7,3.6,-3.0000000000000004],"trialB":[4.7,2.019999999999999,-3.2],"angle":0,"gauge":0,"pitches":[{"degree":-45,"hips":[[3.187101451878825,1.1942716372275552,-3.1938654477622923],[2.842418738324553,1.2372473686166954,-3.150889716373152]],"xt_s_yt":[[-1.4871014518788253,2.405728362772445,0.19386544776229186],[-1.3,2.5,0.17499999999999938],[-1.142418738324553,2.3627526313833043,0.15088971637315174]]},{"degree":0,"hips":[[3.187101451878825,1.18,-3.121679772085675],[2.842418738324553,1.18,-3.0609029099022496]],"xt_s_yt":[[-1.4871014518788253,2.42,0.12167977208567438],[-1.3,2.5,0.17499999999999938],[-1.142418738324553,2.42,0.060902909902249114]]},{"degree":45,"hips":[[3.187101451878825,1.1188654477622924,-3.0807283627724447],[2.842418738324553,1.075889716373152,-3.037752631383304]],"xt_s_yt":[[-1.4871014518788253,2.4811345522377075,0.08072836277244422],[-1.3,2.5,0.17499999999999938],[-1.142418738324553,2.5241102836268476,0.03775263138330365]]}],"up":0.0},{"k":25,"id":"cb:yt-pipe/station/25","ref":[1.7249791354758004,3.6,-2.746382581379033],"refB":[4.724979135475801,2.2736174186209666,-3.2],"trial":[1.7249791354758004,3.6375,-2.746382581379033],"trialB":[4.724979135475801,2.2736174186209666,-3.2375000000000003],"angle":11.249999999999993,"gauge":3,"pitches":[{"degree":-45,"hips":[[3.187101451878825,1.1942716372275552,-3.1938654477622923],[2.842418738324553,1.2372473686166954,-3.150889716373152]],"xt_s_yt":[[-1.4621223164030248,2.405728362772445,0.4474828663832593],[-1.2750208645241996,2.5,0.4286174186209668],[-1.1174396028487525,2.3627526313833043,0.40450713499411917]]},{"degree":0,"hips":[[3.187101451878825,1.18,-3.121679772085675],[2.842418738324553,1.18,-3.0609029099022496]],"xt_s_yt":[[-1.4621223164030248,2.42,0.3752971907066418],[-1.2750208645241996,2.5,0.4286174186209668],[-1.1174396028487525,2.42,0.31452032852321654]]},{"degree":45,"hips":[[3.187101451878825,1.1188654477622924,-3.0807283627724447],[2.842418738324553,1.075889716373152,-3.037752631383304]],"xt_s_yt":[[-1.4621223164030248,2.4811345522377075,0.33434578139341165],[-1.2750208645241996,2.5,0.4286174186209668],[-1.1174396028487525,2.5241102836268476,0.2913700500042711]]}],"up":0.03750000000000009},{"k":26,"id":"cb:yt-pipe/station/26","ref":[1.7989566077353274,3.6,-2.502511537925383],"refB":[4.798956607735327,2.5174884620746165,-3.2],"trial":[1.7989566077353274,3.65,-2.502511537925383],"trialB":[4.798956607735327,2.5174884620746165,-3.25],"angle":22.499999999999993,"gauge":6,"pitches":[{"degree":-45,"hips":[[3.187101451878825,1.1942716372275552,-3.1938654477622923],[2.842418738324553,1.2372473686166954,-3.150889716373152]],"xt_s_yt":[[-1.3881448441434978,2.405728362772445,0.6913539098369093],[-1.2010433922646726,2.5,0.6724884620746168],[-1.0434621305892255,2.3627526313833043,0.6483781784477691]]},{"degree":0,"hips":[[3.187101451878825,1.18,-3.121679772085675],[2.842418738324553,1.18,-3.0609029099022496]],"xt_s_yt":[[-1.3881448441434978,2.42,0.6191682341602918],[-1.2010433922646726,2.5,0.6724884620746168],[-1.0434621305892255,2.42,0.5583913719768665]]},{"degree":45,"hips":[[3.187101451878825,1.1188654477622924,-3.0807283627724447],[2.842418738324553,1.075889716373152,-3.037752631383304]],"xt_s_yt":[[-1.3881448441434978,2.4811345522377075,0.5782168248470616],[-1.2010433922646726,2.5,0.6724884620746168],[-1.0434621305892255,2.5241102836268476,0.535241093457921]]}],"up":0.04999999999999982},{"k":27,"id":"cb:yt-pipe/station/27","ref":[1.9190895040066909,3.6,-2.2777586970745176],"refB":[4.919089504006691,2.742241302925482,-3.2],"trial":[1.9190895040066909,3.6375,-2.2777586970745176],"trialB":[4.919089504006691,2.742241302925482,-3.2375000000000003],"angle":33.749999999999986,"gauge":9,"pitches":[{"degree":-45,"hips":[[3.187101451878825,1.1942716372275552,-3.1938654477622923],[2.842418738324553,1.2372473686166954,-3.150889716373152]],"xt_s_yt":[[-1.2680119478721343,2.405728362772445,0.9161067506877747],[-1.0809104959933091,2.5,0.8972413029254822],[-0.9233292343178621,2.3627526313833043,0.8731310192986346]]},{"degree":0,"hips":[[3.187101451878825,1.18,-3.121679772085675],[2.842418738324553,1.18,-3.0609029099022496]],"xt_s_yt":[[-1.2680119478721343,2.42,0.8439210750111572],[-1.0809104959933091,2.5,0.8972413029254822],[-0.9233292343178621,2.42,0.783144212827732]]},{"degree":45,"hips":[[3.187101451878825,1.1188654477622924,-3.0807283627724447],[2.842418738324553,1.075889716373152,-3.037752631383304]],"xt_s_yt":[[-1.2680119478721343,2.4811345522377075,0.802969665697927],[-1.0809104959933091,2.5,0.8972413029254822],[-0.9233292343178621,2.5241102836268476,0.7599939343087865]]}],"up":0.03750000000000009},{"k":28,"id":"cb:yt-pipe/station/28","ref":[2.0807611844574883,3.6,-2.0807611844574883],"refB":[5.080761184457488,2.9392388155425113,-3.2],"trial":[2.0807611844574883,3.6,-2.0807611844574883],"trialB":[5.080761184457488,2.9392388155425113,-3.2],"angle":45,"gauge":12,"pitches":[{"degree":-45,"hips":[[3.187101451878825,1.1942716372275552,-3.1938654477622923],[2.842418738324553,1.2372473686166954,-3.150889716373152]],"xt_s_yt":[[-1.106340267421337,2.405728362772445,1.113104263304804],[-0.9192388155425117,2.5,1.0942388155425116],[-0.7616575538670647,2.3627526313833043,1.070128531915664]]},{"degree":0,"hips":[[3.187101451878825,1.18,-3.121679772085675],[2.842418738324553,1.18,-3.0609029099022496]],"xt_s_yt":[[-1.106340267421337,2.42,1.0409185876281866],[-0.9192388155425117,2.5,1.0942388155425116],[-0.7616575538670647,2.42,0.9801417254447613]]},{"degree":45,"hips":[[3.187101451878825,1.1188654477622924,-3.0807283627724447],[2.842418738324553,1.075889716373152,-3.037752631383304]],"xt_s_yt":[[-1.106340267421337,2.4811345522377075,0.9999671783149564],[-0.9192388155425117,2.5,1.0942388155425116],[-0.7616575538670647,2.5241102836268476,0.9569914469258158]]}],"up":0.0}],"anchors":[[3,1,-3],[3.187101451878825,1.18,-3.121679772085675],[3,1.0999999999999999,-3.175],[2.842418738324553,1.18,-3.0609029099022496]],"seat":[3,1,-3],"origin":[4.1609359488049815,1.63,-2.0501433146141057],"four":[[4.255921617343571,1.5299999999999998,-2.1662369094946037],[4.065950280266392,1.5299999999999998,-1.9340497197336075],[4.065950280266392,1.73,-1.9340497197336075],[4.255921617343571,1.73,-2.1662369094946037]],"basis":[[-0.6332377902572627,0,0.773957299203321],[0,1,0],[-0.773957299203321,0,-0.6332377902572627]],"pocket":"rooming:pretend/01/pocketing/01","phase":96,"cross":{"address":[0.125,-0.1],"uv":[0.0375,-0.020000000000000004],"a":[4.137189531670334,1.6099999999999999,-2.021119915893981],"b":[7.137189531670334,2.9988800841060184,-1.21],"line":[[4.1609359488049815,1.63,-2.0501433146141057],[4.137189531670334,1.6099999999999999,-2.021119915893981]],"offset":0.0425},"trial":{"address":[0.25,-0.125],"uv":[0.075,-0.025],"a":[4.113443114535687,1.605,-1.9920965171738567],"b":[7.113443114535687,3.027903482826143,-1.205],"line":[[4.1609359488049815,1.63,-2.0501433146141057],[4.113443114535687,1.605,-1.9920965171738567]],"offset":0.07905694150420949},"foldFour":[[1,0.7239117953136975,-3.8042244963020826],[5,0.7239117953136975,-3.8042244963020826],[5,2.7760882046863022,-0.37077550369791723],[1,2.7760882046863022,-0.37077550369791723]],"foldAxes":[[1,0,0],[0,0.5130441023431512,0.8583622481510413],[0,-0.8583622481510413,0.5130441023431512]],"halves":[{"actualEndpoint":null,"extent":0.5,"id":"human-retained","materialTransferred":false,"preparedReference":{"A":[[3,1,-3],[3.0,1.0,-3.5]],"B":[[6.0,2.0199999999999996,-0.6000000000000001],[6.0,1.5199999999999996,-0.6000000000000001]],"return":[[3,1,-3],[3.0,1.0,-3.5]],"source":"ProjectioningManifold.reliable/0 \u00b7 HERE basis \u00b7 commissioned partition"}},{"actualEndpoint":null,"extent":0.5,"id":"cob-toward-finger","materialTransferred":false,"preparedReference":{"A":[[3.0,1.0,-3.5],[3.5,1.0,-3.5]],"B":[[6.0,1.5199999999999996,-0.6000000000000001],[6.5,1.5199999999999996,-0.6000000000000001]],"return":[[3.0,1.0,-3.5],[3.5,1.0,-3.5]],"source":"ProjectioningManifold.reliable/0 \u00b7 HERE basis \u00b7 commissioned partition"}}],"gauge":[{"i":0,"center":[6,3.02,-2],"axis":[1,0,0],"angle":0,"start":[7.5,3.02,-2],"end":[7.5,3.02,-2]},{"i":3,"center":[6,3.02,-2],"axis":[1,0,0],"angle":11.249999999999993,"start":[7.4711779206048465,3.02,-2.2926354830241924],"end":[7.4711779206048465,3.3126354830241924,-2]},{"i":6,"center":[6,3.02,-2],"axis":[1,0,0],"angle":22.499999999999993,"start":[7.38581929876693,3.02,-2.5740251485476344],"end":[7.38581929876693,3.5940251485476344,-2]},{"i":9,"center":[6,3.02,-2],"axis":[1,0,0],"angle":33.749999999999986,"start":[7.247204418453818,3.02,-2.8333553495294033],"end":[7.247204418453818,3.8533553495294033,-2]},{"i":12,"center":[6,3.02,-2],"axis":[1,0,0],"angle":45,"start":[7.060660171779821,3.02,-3.060660171779821],"end":[7.060660171779821,4.0806601717798205,-2]}],"u":{"human-entry":[[15,3,-3],[15,3,0],[15,3,2]],"u-aperture":[[13.8,1.8,0],[16.2,1.8,0],[16.2,4.2,0],[13.8,4.2,0]],"u-bearing":[[15,3,0],[15,3,2]]},"coil":[[1.61418070123307,-0.4375,-2.425974851452365],[2.9999999999999996,-0.75,-4.5]],"tips":{"unit":"EX-TENT","source":"FurnishingSurface.fifth_projection/0 \u00b7 structural rotated offset and ZERO\u2192Table OUT","from":[8.0,4.414213562373095,-0.5857864376269051],"extent":0.01,"delta":[0.0,-0.0020710678118653902,0.0050000000000000044],"reciprocal":[-0.0,0.0020710678118653902,-0.0050000000000000044],"magnitude":0.0054119610014619415,"rotated":[8.007071067811866,4.419213562373095,-0.5807864376269051],"unrotated":[8.007071067811866,4.42128463018496,-0.5857864376269051]},"steps":[[3.0,2.4,-1.01],[3.0,2.4,-0.99],[3.0,2.4,-0.97]],"monitor":{"center":[3.0,2.4,-1.0],"eye":[3.0,1.63,-3.0],"dimensions":[2.4000000000000004,1.7999999999999998]},"table":[[4.5,2.98,-3.5],[7.5,3.02,-0.5]],"angles":[28.072486935852965,18.434948822922014,7.594643368591442],"edges":[-0.08000000000000002,-0.05],"conditionalSix":[[4.137189531670334,7.609999999999999,-2.021119915893981],[7.137189531670334,2.9988800841060184,-7.209999999999999]],"roundtrip":1.3608726004012153e-15};
const offsets=[0,.0375,.05,.0375,0];
const $=id=>document.getElementById(id), n=(x,d=4)=>(Math.abs(x)<.5*10**(-d)?0:x).toFixed(d).replace('-','−'),sg=(x,d=4)=>(x>0?'+':'')+n(x,d)
const add=(a,b)=>a.map((x,i)=>x+b[i]), sub=(a,b)=>a.map((x,i)=>x-b[i]), mul=(s,a)=>a.map(x=>x*s), len=a=>Math.hypot(...a)
const signs=[0,1,0,-1,0],names=['Flat','Up','Flat','Down','Flat'],theta=Math.asin(.01/(Math.SQRT2*Math.cos(Math.PI/8)))
const V=p=>[p[0],p[2],-p[1]],B=p=>add(V(p),[3,5.02,.4]),point=p=>$('chart').value==='B'?B(p):p,vector=p=>$('chart').value==='B'?V(p):p
function verify(ref,tr,reverse,chart){
 const order=reverse?[28,27,26,25,24]:[24,25,26,27,28]
 if(D.region!=="cb:EIGHT-region-7"||D.bounds.join()!=="24,28"||!D.pipe||ref.length!==5||tr.length!==5)throw Error('Missing or extra Station')
 let peak=null
 for(let i=0;i<5;i++){
   const r=ref[i],t=tr[i],k=order[i],base=D.rows[k-24]
   if(!r||!t||r.k!==k||t.k!==k||r.id!=='cb:yt-pipe/station/'+k||r.id!==t.id||t.pipe!==D.pipe||r.pipe!==t.pipe||r.region!==D.region||t.region!==r.region)throw Error('Refused at Station '+k+' · check order, address and source')
   for(let [a,b] of [[r.p,base.ref],[t.p,base.trial]])if(a.length!==3||!a.every(Number.isFinite)||len(sub(a,b))>1e-10)throw Error('Wrong point at '+k)
   const phi=(k-24)*Math.PI/16
   if(len(sub(r.p,[3-1.3*Math.cos(phi),3.6,-3+1.3*Math.sin(phi)]))>1e-11||len(sub(sub(t.p,r.p),[0,offsets[k-24],0]))>1e-11)throw Error('Incorrect registered reference or departure at '+k)
   const delta=chart==='A'?sub(t.p,r.p):sub(B(t.p),B(r.p)),mag=len(delta)
   if(!peak||mag>peak.mag)peak={k,mag,up:chart==='A'?delta[1]:-delta[2]}
 }
 return peak
}
function pairs(rev){
 let a=D.rows.slice();if(rev)a.reverse()
 return ['ref','trial'].map(key=>a.map(r=>({id:r.id,k:r.k,p:r[key],pipe:D.pipe,region:D.region})))
}
function fold([x,y,z=0],angle){
 const d=(x+y)/Math.SQRT2
 if(d<=0)return [x,y,z]
 const q=(d*(Math.cos(angle)-1)-z*Math.sin(angle))/Math.SQRT2
 return [x+q,y+q,z*Math.cos(angle)+d*Math.sin(angle)]
}
const neutral=[0,0],barPoints={trial:D.trial.uv,cross:D.cross.uv,center:neutral}
let k=26,look=0,rev=false,bar='trial',held=true,prior='center',mode='pair',bad=false,checked=false
const col={bg:'#102f3b',g:'#ffcf73',b:'#72cbff',m:'#8ae2cd',p:'#f6f2de',l:'#aac4c9',line:'#4b6e77'}
const line=(points,c,w=2,dash='',fill='none')=>'<polyline points="'+points.map(p=>p.join(',')).join(' ')+'" fill="'+fill+'" stroke="'+c+'" stroke-width="'+w+'" stroke-dasharray="'+(dash||'none')+'" stroke-linecap="round" stroke-linejoin="round"/>'
const dot=(x,y,r,c,stroke=c,w=1)=>'<circle cx="'+x+'" cy="'+y+'" r="'+r+'" fill="'+c+'" stroke="'+stroke+'" stroke-width="'+w+'"/>'
const tx=(x,y,s,c=col.p,size=15,a='start')=>'<text x="'+x+'" y="'+y+'" font-family="system-ui,sans-serif" font-size="'+size+'" font-weight="600" text-anchor="'+a+'" fill="'+c+'">'+s+'</text>'
const svg=(title,w,h,s)=>'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 '+w+' '+h+'" role="img" aria-label="'+title+'"><title>'+title+'</title><rect width="100%" height="100%" fill="'+col.bg+'"/>'+s+'</svg>'
const group=(x,y,s)=>'<g transform="translate('+x+' '+y+')">'+s+'</g>'
const circle=(p,r,c)=>dot(...p,r,'none',c,3.3)
function plate(narrow){
 const {g,b,m,p,l,line:edge,bg}=col, angle=theta*signs[look],factor=$('enlarge').checked?100:1
 const arr=rev?D.rows.slice().reverse():D.rows,r=D.rows[k-24],i=arr.indexOf(r),xs=j=>42+88*j
 let left=tx(20,30,'01    PIPE   /   '+(rev?'28 → 24':'24 → 28'),m,16)+tx(418,30,'UP · enlarged',l,14,'end')
 const y0=166,yy=row=>y0-row.up*1820
 left+=line([[24,y0],[412,y0]],l,1.5,'4 5')+line(arr.map((r,i)=>[xs(i),yy(r)]),m,2.6)
 arr.forEach((a,j)=>{
   const x=xs(j),y=yy(a),sel=i===j
   left+=line([[x,y0],[x,y]],sel?m:edge,1.5,'3 3')+dot(x,y0,3,l)+dot(x,y,sel?7:5,m)
   if(sel)left+=circle([x,y],12,m)
   left+=tx(x,y-19,a.up===0?'0':sg(a.up,4),sel?p:l,14,'middle')+tx(x,195,a.k,sel?m:p,sel?21:16,'middle')
 })
 left+=tx(20,228,'Station '+k+'   ·   '+sg(r.up,4)+' EX-TENT UP',p,18)
 left+=tx(20,255,'Reference stays level. Four intervals.',l,15)
 left+=tx(20,281,'Peak  26     /     A +Y     /     B −Z',m,15)
 let right=tx(20,30,'02    FOLD   /   '+(look+1)+'  '+names[look],m,16)+tx(417,30,'CLOSE VIEW',l,13,'end')
 const a=fold(D.cross.uv,angle),z=fold(barPoints[bar],angle)
 const fr=mode==='find'?D.cross.uv:[.0375,-.01]
 const project=([x,y,d=0])=>[217+(x-fr[0])*2750,132-(y-fr[1])*1250-d*factor*1250]
 const o=project([0,0]),h=project(a),t=project(z)
 const hinge=[project([-.08,.08]),project([.12,-.12])]
 right+='<defs><clipPath id="limit"><rect x="18" y="45" width="402" height="163" rx="8"/></clipPath></defs><g clip-path="url(#limit)"><rect x="18" y="45" width="402" height="163" fill="#183d4c"/>'
 right+=line(hinge,m,1.7,'5 4')+line([o,t],b,1.6,'3 4')
 if(held)right+=line([o,h],g,1.6)
 right+=line([[o[0]-7,o[1]],[o[0]+7,o[1]]],p,2)+line([[o[0],o[1]-7],[o[0],o[1]+7]],p,2)
 if(held)right+=circle(h,13,g)
 right+=dot(...t,6,b,bg,1.7)+'</g>'
 right+=tx(28,66,'B  /  hinge',m,14)+tx(410,66,'Depth ×'+factor,l,14,'end')
 if(held)right+=circle([29,228],8,g)
 right+=tx(45,233,held?'Held  '+sg(a[2],7):'Released',g,15)+dot(240,228,5,b)+tx(253,233,'Bar  '+sg(z[2],7),b,15)
 right+=tx(20,258,'Signed depth in EX-TENTS · + marks CENTER',l,14)
 right+=tx(20,282,'Bar   '+(bar==='trial'?'other address':bar==='center'?'at CENTER':'at held address')+(bad?'   /   outside refused':''),p,15)
 return svg('Station '+k+' · '+(held?'held gold Cross':'Cross released')+', blue Bar. '+names[look]+' Fold. Station departure and Fold depth are separate.',narrow?438:876,narrow?605:303,left+(narrow?line([[17,301],[421,301]],edge,1):line([[438,18],[438,284]],edge,1))+group(narrow?0:438,narrow?302:0,right))
}
const guide={"guide":{"axis":[1,0,0],"degrees":0,"origin":[3,2.4,-1],"width":0},"here":{"basis":[[1,0,0],[0,0,-1],[0,1,0]],"center":[3.0,2.4,-3.0],"corners":[[1.0,2.4,-1.0],[5.0,2.4,-1.0],[5.0,2.4,-5.0],[1.0,2.4,-5.0]],"extent":4},"historical":{"here":{"basis":[[1,0,0],[0,0.5130441023431512,0.8583622481510413],[0,-0.8583622481510413,0.5130441023431512]],"center":[3,1.75,-2.0875],"fromGround":[0,1.75,0.9125000000000001],"ground":[3,0,-3],"sacral":[3,1.0999999999999999,-3.175],"seat":[3,1,-3],"wedging":[3,2.4,-1]},"inclinedDelta":[0.0,0.3760882046863025,0.6292244963020829],"inclinedExcess":0.7330523886126941},"monitor":{"basis":[[1,0,0],[0,-1,0],[0,0,-1]],"center":[3.0,0.3999999999999999,-1.0],"corners":[[1.0,2.4,-1.0],[5.0,2.4,-1.0],[5.0,-1.6,-1.0],[1.0,-1.6,-1.0]],"extent":4},"seam":[[1.0,2.4,-1.0],[5.0,2.4,-1.0]],"staging":{"basis":[[1,0,0],[0,0.7071067811865469,0.707106781186548],[0.0,-0.707106781186548,0.7071067811865469]],"center":[3.0,3.8142135623730935,0.41421356237309603],"corners":[[1.0,2.3999999999999995,-1.0],[5.0,2.3999999999999995,-1.0],[5.0,5.2284271247461875,1.828427124746192],[1.0,5.2284271247461875,1.828427124746192]],"extent":4}}
const units=['Across','Height change','Hand advance','Ring draw','Tip up']
const spec=[[-35,35,1],[-25,25,1],[-10,55,1],[-25,100,1],[-45,45,.01]]
const axes=['ACROSS','UP','OUT'], now=[0,0,0,0,0],accepted=Object.freeze([0,0,0,0,0])
let baseline=[0,0,0],obs=0,lockAt=0,reason='',lastGood=null
const lim=Math.PI/180, invTilt=-Math.atan(.1)/lim
const samples=[accepted,[0,0,10,0,0],[0,0,10,10,0],[0,0,10,10,5],[0,0,10,10,5]]

const mm=x=>n(x,3).replace(/\.?0+$/,'')||'0'
const trip=p=>p.map(mm).join(', ')
const lost=()=>['denied','covered'].includes($('fault').value)
const corners=[[-10,-10],[10,-10],[10,10],[-10,10]]
const sq=(c,u,v)=>corners.map(([a,b])=>add(add(c,mul(a,u)),mul(b,v)))
const U=[1,0,0],Y=[0,1,0],O=[0,40,100]
const scalar=(p,q)=>p.reduce((s,r,i)=>s+r*q[i],0)
function pose(sample,fault='ok'){
 const [x,h,r,s,degrees]=sample
 const f=[x,40+h,r],angle=({parallel:90,back:180,outside:70}[fault]??degrees)*lim
 const v=[0,Math.cos(angle),-Math.sin(angle)],d=[0,Math.sin(angle),Math.cos(angle)]
 const q=sq(f,U,v),drop=q.map(([x,y,z])=>[x,0,z])
 const grip=add(f,add(U,add(mul(-.5,v),mul(2,d))))
 function intersect(origin){
  if(Math.abs(d[2])<1e-10)return {state:'Parallel ray',where:null}
  const t=(origin[2]-r)/d[2]
  if(t<=0)return {state:'Backward intersection',where:null}
  const hit=add(f,mul(t,d)),delta=sub(hit,origin)
  if(Math.abs(delta[0])>45+1e-9||Math.abs(delta[1])>35+1e-9)return {state:'Outside face',where:null,miss:hit}
  return {state:'Hit',where:hit}
 }
 const hit=intersect(O),copy=[0,40,100-s],shift=[x,h,r],gap=100-r-s
 const diff=sub(shift,baseline),out=guide.staging.basis[1],side=[0,out[2],-out[1]]
 const directions=[U,Y,out],components=directions.map(n=>scalar(diff,n))
 const index=axes.indexOf($('lock').value)
 const response=index<0?diff:sub(diff,mul(components[index]-lockAt,directions[index]))
 const chosen=directions.map(n=>scalar(response,n))
 const inside=drop.every(([a,_,c])=>Math.abs(a)<=45&&c>=-15&&c<=100)
 return {f,d,v,q,grip,drop,r,s,gap,hit,copy,inside,aim:hit.where?sq(hit.where,U,Y):null,fixed:sq(O,U,Y),ring:sq(copy,U,Y),height:40+h,shift,diff,components,chosen,response,residual:sub(diff,response),side,out,angle}
}
function updateLock(){const a=pose(now),i=axes.indexOf($('lock').value);lockAt=i<0?0:a.components[i]}
function plates(a,narrow){
 const {g,b,p,l,m,bg,line:edge}=col
 const f=a.f,copy=a.copy,hit=a.hit.where
 const S=([x,y,z])=>[41+z*2.05,213-y*2.05],G=([x,y,z])=>[150+1.72*x,204-1.48*z],R=([x,y,z])=>[150+2.36*x,141-(y-40)*2.36]
 const closed=(q,view,color,width=2,dash='')=>line([...q,q[0]].map(view),color,width,dash)
 const marker=(q,view,color)=>dot(...view(q),4,color,bg,1)
 let side=tx(17,27,'1    Finger  /  side',m,16)
 side+=line([[12,213],[278,213]],l,2)+line([S([0,5,100]),S([0,75,100])],l,3,'4 5')
 side+=line([S(f),S([f[0],0,f[2]])],b,1.4,'3 4')
 side+=line([S(a.q[0]),S(a.q[2])],b,4)
 side+=line([S(a.ring[0]),S(a.ring[2])],g,3)
 const end=hit||add(f,mul(Math.min(22,(f[2]+13)/Math.max(.01,-a.d[2]),(76-f[1])/Math.max(.01,a.d[1])),a.d))
 side+=line([S(f),S(end)],b,1.8,'4 4')+marker(f,S,b)+circle(S(copy),5,g)+marker(a.grip,S,p)
 side+=tx(17,52,'Blue hand   ·   gold copy',l,13)+tx(17,240,'Height  '+mm(f[1])+' mm',b,15)
 let floor=tx(17,27,'2    Ledge  /  above',m,16)
 floor+=closed([[-45,0,-15],[45,0,-15],[45,0,100],[-45,0,100]],G,edge,1.8)
 floor+=line([G([0,0,-15]),G(O)],edge,1,'4 5')+line([G([-45,0,0]),G([45,0,0])],edge,1,'4 5')
 floor+=line([G([-10,0,copy[2]]),G([10,0,copy[2]])],g,3)+closed(a.drop,G,b,2.5)
 floor+=circle(G([0,0,0]),6,p)+marker(f,G,b)
 floor+=tx(150,47,'toward Monitor',l,13,'middle')+tx(150,248,'Reach  '+mm(a.r)+' mm',b,15,'middle')
 let face=tx(17,27,'3    Monitor  /  front',m,16)
 face+=closed([[-45,5,100],[45,5,100],[45,75,100],[-45,75,100]],R,edge,2)
 face+=closed(a.fixed,R,l,1.5,'4 4')+circle(R(O),23.6,g)
 if(hit)face+=line([R(O),R(hit)],b,1.5)+marker(hit,R,b)
 face+=tx(150,47,'Fixed target  ·  current aim',l,13,'middle')+tx(150,248,hit?'Aim UP  '+mm(hit[1]-40)+' mm':a.hit.state,b,15,'middle')
 const split=x=>line([[x,17],[x,243]],edge,1)
 return svg('Simulated fingertip, perpendicular footprint and finite Monitor. '+a.hit.state,narrow?300:900,narrow?780:260,side+(narrow?group(0,260,floor)+group(0,520,face):split(300)+group(300,0,floor)+split(600)+group(600,0,face)))
}
function displayObs(){
 const paused=lost(),a=paused?lastGood:pose(now,$('fault').value)
 if(!paused)lastGood=a
 const hit=a.hit.where
 const info=paused?'I can’t establish how high your hand is. '+($('fault').value==='covered'?'Corner covered.':'Permission withdrawn.')+' Last known example frozen.':('You reached '+mm(a.r)+' mm. You drew the ring '+mm(a.s)+' mm. Your hand is '+mm(100-a.r)+' mm from the Monitor and '+mm(a.gap)+' mm from the PRETEND ring.')
 $('three').innerHTML=plates(a,$('three').clientWidth<675)
 $('sense').textContent=(paused?'':(obs<0?'Free trial. ':'Observation '+(obs+1)+'. '))+info+' '+(held?'Original purchase retained.':'Cross released.')+' '+reason
 $('distance').textContent=(paused?'Last example only. ':'')+(hit?'Aim minus target · across '+mm(hit[0])+' mm, up '+mm(hit[1]-40)+' mm.':a.hit.state+'. No receiving point.')+' Hand offset from ring axis '+mm(Math.hypot(a.f[0],a.f[1]-40))+' mm.'+(a.gap===0?' Zero axial gap gives no proof of contact.':a.gap<0?' Past the hand in PRETEND.':'')+(a.s<0?' Copy behind face in PRETEND.':'')
 Array.from($('sequence').children).forEach((b,i)=>{b.setAttribute('aria-pressed',i===obs);b.disabled=paused})
 for(const id of ['away','toward','zero','handOnly','ringOnly','both','tilt','rise','start','ref','unref','lock'])$(id).disabled=paused
 now.forEach((v,i)=>{$('q'+i).value=v;$('q'+i).disabled=paused;$('v'+i).textContent=mm(v)+(i===4?'°':' mm')})
 const c=$('anchor').value,q=c==='center'?[0,0]:c==='cross'?D.cross.uv:barPoints[bar]
 const depth=fold(q,theta*signs[look])[2]
 $('components').textContent='Station '+k+' · Fold '+(look+1)+' · '+names[look]+' · depth '+sg(depth,7)+' EX-TENT · slide '+mm(a.s)+' mm. '+(depth===0?'No Fold depth change at this point.':'The slide and Fold can be undone separately.')+' Tipping changes aim. No automatic Fold coupling.'

 $('response').innerHTML='<p>Trial HERE relative to accepted HERE ('+trip(baseline)+') mm. The table uses the Machine axes. Its UP is the physical vertical. OUT slopes up and forward.</p>'+grid(['Axis','Observed*','PRETEND','Remaining'],axes.map((name,i)=>[name,mm(a.components[i]),mm(a.chosen[i]),mm(a.components[i]-a.chosen[i])]))+'<small>*Simulated displacement from trial HERE in mm. UP and OUT overlap. The lock removes only motion along the selected direction. Local ACROSS, UP, reach after constraint ('+trip(a.response)+'). Local remainder ('+trip(a.residual)+').</small>'
 $('origins').innerHTML='<p>'+(paused?'Frozen last example. ':'')+'Across, height, reach in mm. Finger center ('+trip(a.f)+'), pointing direction ('+trip(a.d)+'). Ivory grip ('+trip(a.grip)+') retains its local (+1, −0.5, +2) mm offset. The pointer starts at the center. The following tables show the last established model pose when the reading is frozen.</p>'+grid(['Corner','Finger','Footprint','Monitor target'],a.q.map((q,i)=>[i+1,trip(q),trip(a.drop[i]),trip(a.fixed[i])]))+grid(['Corner','Copy','Aim square*'],a.ring.map((q,i)=>[i+1,trip(q),a.aim?trip(a.aim[i]):'No hit']))+'<small>*Reference centered on the ray hit. '+(a.aim&&a.aim.some(q=>Math.abs(q[0])>45||Math.abs(q[1]-40)>35)?'Corners beyond the face, partial square. ':'')+(a.inside?'Footprint on sheet. ':'Footprint extends beyond sheet by calculation. ')+'Projected area '+mm(400*Math.abs(Math.sin(a.angle)))+' mm². At zero pitch it collapses to a line.</small>'
}
function setSample(q,step=-1,msg=''){
 if(lost())return
 now.splice(0,5,...q);obs=step;reason=msg;$('fault').value='ok';displayObs()
}
function initObs(){
 if(lost()){baseline=[0,0,0];$('lock').value='None';$('anchor').value='center';lockAt=0;obs=-1;reason='BACK HERE reset the view. The unavailable pose stays frozen.';return}
 $('fault').value='ok';baseline=[0,0,0];$('lock').value='None';$('anchor').value='center';lockAt=0
 setSample(accepted,0,'Original HERE accepted. The example remains at TURN ZERO.')
}
buttons('sequence',['1 Accept','2 Reach','3 Draw','4 Tip','5 Let go'],i=>{
 if(i===0){initObs();return}
 setSample(samples[i],i,i===4?'Gesture ended. The Cross has its own release.':i===3?'Check the separately elected Fold.':'')
})
units.forEach((name,i)=>{
 let [min,max,step]=spec[i]
 const h=document.createElement('div')
 h.innerHTML='<label for="q'+i+'">'+name+' <output id="v'+i+'"></output></label><input type="range" min="'+min+'" max="'+max+'" step="'+step+'" value="0" id="q'+i+'">'
 $(i===3?'railControl':'sliders').append(h)
 $('q'+i).oninput=()=>{if(!lost()){now[i]=+$('q'+i).value;obs=-1;reason='';displayObs()}}
})
for(const [key,q] of Object.entries({handOnly:samples[1],ringOnly:[0,0,0,10,0],both:samples[2],tilt:[0,0,0,0,5],rise:[0,10,0,0,invTilt]}))$(key).onclick=()=>setSample(q,-1,key==='rise'?'Height increased 10 mm. The two centers stayed put.':'')
for(const [key,t] of Object.entries({away:-10,zero:0,toward:10}))$(key).onclick=()=>{now[3]=t?Math.min(100,Math.max(-25,now[3]+t)):0;obs=-1;reason='';displayObs()}
$('fault').onchange=()=>{reason='';obs=-1;displayObs()}
$('anchor').onchange=displayObs
$('start').onclick=initObs
$('lock').onchange=()=>{updateLock();displayObs()}
$('ref').onclick=()=>{baseline=now.slice(0,3);updateLock();displayObs()}
$('unref').onclick=()=>{baseline=[0,0,0];$('lock').value='None';lockAt=0;displayObs()}
function tipMap(){
 const scale=$('zoom').checked?20000:100,flip=$('inverse').checked
 const {unrotated:u,rotated:v}=D.tips,mid=mul(.5,add(u,v))
 const onMonitor=p=>Math.abs(p[0]-D.monitor.center[0])<=D.monitor.dimensions[0]/2&&Math.abs(p[1]-D.monitor.center[1])<=D.monitor.dimensions[1]/2
 const actualHits=[u,v].map(onMonitor)
 const delta=flip?sub(u,v):sub(v,u),incl=Math.atan2(-D.tips.delta[1],D.tips.delta[2])/lim
 let s='',cells=[]
 for(const [i,j] of [2,1].entries()){
  const rect=p=>[125.5+(p[0]-mid[0])*scale,91.5-(p[j]-mid[j])*scale]
  const xy=[u,v].map(rect),ok=xy.every(([x,y])=>x>=0&&x<250&&y>=0&&y<184)
  const cell=xy.map(q=>q.map(Math.floor))
  cells.push(cell)
  const {g,b,p,l,m,line:edge}=col
  let z=tx(12,18,j===2?'XZ   /   reach':'XY   /   height',m,13)
  z+=line([[12,91.5],[238,91.5]],edge,1,'4 4')+line([[125.5,30],[125.5,156]],edge,1,'4 4')
  if(ok)z+=line(xy,l,2)+circle(xy[0],7,g)+dot(...xy[1],3,b)
  z+=tx(125,174,ok?cell[0].join(',')+'   /   '+cell[1].join(','):'Outside',p,13,'middle')
  s+=group(i*250,0,z)
 }
 $('tipplot').innerHTML=svg('Structural tips, straight gold and folded blue, in ideal XZ and XY picture cells',500,184,s)
 $('tiptext').textContent='Direct drops · '+actualHits.map(x=>x?'hit':'miss').join(' / ')+'. Straight (gold) and folded (blue) · '+scale+' diagram cells per EX-TENT. Across '+sg(delta[0],6)+', Z '+sg(delta[2],6)+', Y '+sg(delta[1],9)+'. Straight to folded is '+n(incl,1)+'° below +Z. Both x values are '+n(u[0],6)+', outside the real face at 1.8–4.2. The numbers under each view are synthetic cell addresses. No device calibration.'
 return cells
}
$('zoom').onchange=tipMap;$('inverse').onchange=tipMap

function grid(head,rows){
 return '<table><thead><tr>'+head.map(h=>'<th scope="col">'+h+'</th>').join('')+'</tr></thead><tbody>'+rows.map(a=>'<tr>'+a.map((v,i)=>i?'<td>'+v+'</td>':'<th scope="row">'+v+'</th>').join('')+'</tr>').join('')+'</tbody></table>'
}
const tup=(p,d=6)=>p.map(x=>n(x,d)).join(', ')
function readings(r){
 const a=theta*signs[look],c=$('chart').value, pitch=r.pitches.find(x=>x.degree===+$('pitch').value)
 const A=point(r.ref),f=[pitch.hips[0],D.anchors[2],pitch.hips[1]]
 $('readings').innerHTML='<code>'+r.id+' · chart '+c+'</code>'+grid(['Reference','Position','Station minus reference'],['Left XT','Sacral S','Right YT'].map((name,i)=>[name,tup(point(f[i])),tup(vector(pitch.xt_s_yt[i]))]))+'<p>Seat ('+tup(point(D.seat))+'). Station ('+tup(A)+'). Trial ('+tup(point(r.trial))+'). A04 comparison '+r.gauge+' at '+n(r.angle,2)+'°. Add each offset to its own anchor to come back.</p>'
 const marks=[['Cross source',D.cross.uv],['Bar',barPoints[bar]],['Near tip',[1.8,1.8]],['Hinge',[.5,-.5]],['Still half',[-1,-1]]]
 const uv=barPoints[bar], bp=add(D.origin,add(mul(uv[0],D.basis[0]),mul(uv[1],D.basis[1])))
 $('facts').innerHTML='<p>One example owner · FIRST TOUCH 1 · phase '+D.phase+' · '+D.pocket+'. The original Line runs from CENTER to the held address.</p>'+grid(['Address in '+c,'Position · EX-TENTS'],[['CENTER',tup(point(D.origin),9)],[held?'Held Cross':'Original example',tup(point(D.cross.a),9)],['Bar',tup(point(bp),9)],...D.four.map((p,i)=>['Corner '+(i+1),tup(point(p),9)]),['Normal',tup(vector(D.basis[2]),9)]])+grid(['Fold','Flat u, v from CENTER','Depth','Inverse error'],marks.map(([name,p])=>{const q=fold(p,a);return [name,tup(p,4),sg(q[2],8),n(len(sub(fold(q,-a),[...p,0])),10)]}))+
 '<p>Local crease normals ('+tup([0,0,1])+') and ('+tup([-Math.sin(a)/Math.SQRT2,-Math.sin(a)/Math.SQRT2,Math.cos(a)])+').</p>'+
 grid(['HALF · 0.50 each','Prepared endpoints in '+c],D.halves.map(h=>[h.id,h.preparedReference[c].map(p=>tup(p,3)).join(' → ')]))+
 '<small>The two HALFs meet in the prepared drawing. Physical endpoints and the original author’s material datum remain unregistered. The addresses and Line here are local to this example.</small>'
}
function buttons(box,labels,choose){
 labels.forEach((s,i)=>{const b=document.createElement('button');b.textContent=s;b.onclick=()=>choose(i);$(box).append(b)})
}
function render(note=''){
 const [a,t]=pairs(rev)
 let peak
 try{peak=verify(a,t,rev,$('chart').value)}catch(e){
   $('headline').textContent='Station reading refused.'
   $('view').replaceChildren()
   $('intro').textContent='No maximum reported.'
   $('message').textContent=e.message
   return
 }
 const ix=a.findIndex(r=>r.k===k)
 $('headline').textContent='Station '+k+'. '+(held?'Your point is still held.':'You released the Cross.')
 $('intro').textContent=(k===peak.k?'Greatest departure · '+sg(peak.up,3)+' EX-TENT UP. ':'Peak at Station '+peak.k+' · '+sg(peak.up,3)+' UP. ')+(held?'Gold keeps your purchase. ':'')+'Blue shows your Bar. Change either comparison on its own.'
 $('view').innerHTML=plate($('view').clientWidth<715)
 Array.from($('stations').children).forEach((b,i)=>{b.textContent=a[i].k;b.setAttribute('aria-pressed',ix===i)})
 Array.from($('looks').children).forEach((b,i)=>b.setAttribute('aria-pressed',look===i))
 $('previous').disabled=ix===0;$('next').disabled=ix===4
 $('direction').textContent=rev?'28 → 24 · returning HERE':'24 → 28 · looking OVER ACROSS'
 $('foldread').textContent='Fold '+sg(theta*signs[look]*180/Math.PI,4)+'°. Blue and gold start on the same flat FOUR.'
 $('grip').textContent=(held?'Cross [.125, −.10] · .0425 EX-TENT from CENTER. ':'No Cross held. ')+(checked?'Re-clasp confirmed in this example.':'Try another point, then cancel or find the original.')
 $('message').textContent='Station '+k+'. '+(held?'Your point is still held. ':'Cross released. ')+names[look]+' · look '+(look+1)+'. '+(note||'Change one comparison at a time. The other two stay put.')
 for(const id of ['find','tryHeld','clasp','release'])$(id).disabled=!held
 readings(D.rows[k-24]);displayObs();cardSummary()
}
function chooseStation(i){k=(rev?28-i:24+i);render(k===28?'27 → 28 is a reference only. Support, receiver and LOCK are missing.':'Only the Station changed.')}
buttons('stations',[24,25,26,27,28],chooseStation)
buttons('looks',names.map((s,i)=>i+1+' '+s),i=>{look=i;render('Both marks start from the same flat FOUR.')})
$('previous').onclick=()=>chooseStation((rev?28-k:k-24)-1)
$('next').onclick=()=>chooseStation((rev?28-k:k-24)+1)
$('reverse').onclick=()=>{rev=!rev;render('Direction reversed. The selected Station stayed put.')}
$('chart').onchange=()=>render('Same points in chart '+$('chart').value+'.')
$('pitch').onchange=()=>render('Hip offsets recomputed. Station fixed.')
$('enlarge').onchange=()=>render('Only the drawing scale changed.')
function attempt(which){
 const address=which==='miss'?[.51,0]:which==='center'?[0,0]:D[which].address
 checked=false
 if(address.some(x=>Math.abs(x)>.5)){bad=true;render('Refused. Outside the finite Pocketing. Last valid Bar retained.');return}
 if(bar!==which)prior=bar
 bar=which;bad=false;render('Bar preview changed. No new election.')
}
$('tryOther').onclick=()=>attempt('trial')
$('tryHeld').onclick=()=>attempt('cross')
$('miss').onclick=()=>attempt('miss')
$('cancel').onclick=()=>{if(!bad)bar=prior;bad=false;checked=false;render('Trial canceled. Last valid Bar restored.')}
$('find').onclick=()=>{mode=mode==='pair'?'find':'pair';$('find').textContent=mode==='pair'?'Find Cross':'Return to prior Regard';render('Only the view changed.')}
$('clasp').onclick=()=>{checked=held&&!bad&&bar==='cross';render(checked?'Same original purchase re-checked.':'Refused. Use Try the Cross point first.')}
function home(){
 resetComparisons()
 k=24;look=0;rev=false;bar=prior='center';mode='pair';bad=checked=false
 $('pitch').value='0';initObs();$('find').textContent='Find Cross';$('refusal').textContent=''
 render('Flat, Bar at CENTER, zero slide. Both prepared HALFs remain.')
}
$('home').onclick=home
$('release').onclick=()=>{held=checked=false;mode='pair';$('find').textContent='Find Cross';render('Only Restart example makes a fresh example.');$('refusal').textContent='Cross released. BACK HERE does not restore it.'}
$('restart').onclick=()=>{held=true;receipt=null;$('recordResult').textContent="Fresh example.";home()}
$('land').onclick=()=>{$('refusal').textContent='Refused at 27 → 28. Missing mounted receiver, same-occurrence support and eligible LOCK. No step spent.';render($('refusal').textContent)}
tipMap()
addEventListener('resize',()=>{if($('view').firstChild){$('view').innerHTML=plate($('view').clientWidth<715);displayObs()}})
const M={"blue":[4.113443114535687,1.605,-1.9920965171738567],"cards":[{"card":{"id":"eighteenth:configuration/here/2","object":"cross","ordinal":2,"returnTo":"eighteenth:configuration/across/2","source":{"entry":"rail-line/2","path":"docs/architecture/inspectioning/one-working-machine/seventeenth-c-quarter.mjs","revision":"2916b5d2aeb5fe956376867b9f5e847ea8648a12"},"title":"Opening to the Projectioning Cross"},"chart":"A","counterpart":"eighteenth:configuration/across/2","observations":[{"label":"Originating Eye","limit":null,"points":[[3.0,1.63,-3.0]],"source":"TraversalingPurchase.medium/0 · machinePiece/fittings/human-bearing"},{"label":"Civic X","limit":null,"points":[[3,2.4,-1]],"source":"priv/grounding/eighteenth/civic-registration.json#/cross"},{"label":"FOUR Projectioning Crossing","limit":null,"points":[[3,1.75,-2.0875]],"source":"CardThreshold.source/0 · historical HERE frame"}],"owner":"first","previous":"eighteenth:configuration/here/1","seat":{"approval":{"beholding":"COB stands FOR the Human’s BE-holding. The Human elects Regarding.","cob":"The existing COB stands AS the CH Machine Piece alongside the Human.","commit":"6ac218cfef41ada75d329c795e3e79c47adce151","locality":"each independently constituted owner locality","office":"Stewardly Co-Occupancyingship","perch":"The Human occupies the Perch in embodied PRETEND."},"from":[3.7607864446017443,1.788291723621255,-2.552538363507663],"hips":{"left":[3.187101451878825,1.18,-3.121679772085675],"right":[2.842418738324553,1.18,-3.0609029099022496]},"material_delta":0,"next":{"endpoint_gap":0.0,"id":"eighteenth:configuration/here/3","point":[4.141179666902617,2.132437585431883,-2.241307545261494],"title":"SEAM TOWARD Fashioning"},"perch":[1.97,3.91,-1.0],"previous":{"endpoint_gap":0.0,"id":"eighteenth:configuration/here/1","point":[3.7607864446017443,1.788291723621255,-2.552538363507663],"title":"Seated locality"},"sacral":[3,1.0999999999999999,-3.175],"seat":[3,1,-3],"signed_up":[0,1,0],"supported_join":null,"table":[6,3.02,-2],"toward":[4.141179666902617,2.132437585431883,-2.241307545261494],"turn":0}},{"card":{"id":"eighteenth:configuration/across/2","object":"cross","ordinal":2,"returnTo":"eighteenth:configuration/here/2","source":{"entry":"rail-line/2","path":"docs/architecture/inspectioning/one-working-machine/seventeenth-c-quarter.mjs","revision":"2916b5d2aeb5fe956376867b9f5e847ea8648a12"},"title":"Projectioning Cross"},"chart":"B","counterpart":"eighteenth:configuration/here/2","observations":[{"label":"Originating Eye","limit":null,"points":[[6.0,2.0199999999999996,-1.23]],"source":"TraversalingPurchase.medium/0 · machinePiece/fittings/human-bearing"},{"label":"Civic X","limit":null,"points":[[6.0,4.02,-2.0]],"source":"priv/grounding/eighteenth/civic-registration.json#/cross"},{"label":"FOUR Projectioning Crossing","limit":null,"points":[[6.0,2.9324999999999997,-1.35]],"source":"CardThreshold.source/0 · historical HERE frame"}],"owner":"first","previous":"eighteenth:configuration/across/1","seat":{"approval":{"beholding":"COB stands FOR the Human’s BE-holding. The Human elects Regarding.","cob":"The existing COB stands AS the CH Machine Piece alongside the Human.","commit":"6ac218cfef41ada75d329c795e3e79c47adce151","locality":"each independently constituted owner locality","office":"Stewardly Co-Occupancyingship","perch":"The Human occupies the Perch in embodied PRETEND."},"from":[6.760786444601744,2.4674616364923367,-1.388291723621255],"hips":{"left":[6.187101451878825,1.8983202279143248,-0.78],"right":[5.842418738324553,1.95909709009775,-0.78]},"material_delta":0,"next":{"endpoint_gap":0.0,"id":"eighteenth:configuration/across/3","point":[7.141179666902617,2.7786924547385055,-1.732437585431883],"title":"Particular Table readback"},"perch":[4.97,4.02,-3.5100000000000002],"previous":{"endpoint_gap":0.0,"id":"eighteenth:configuration/across/1","point":[6.760786444601744,2.4674616364923367,-1.388291723621255],"title":"Seated bearing"},"sacral":[6.0,1.8449999999999998,-0.7],"seat":[6.0,2.0199999999999996,-0.6000000000000001],"signed_up":[0.0,0.0,-1.0],"supported_join":null,"table":[9.0,3.0199999999999996,-2.62],"toward":[7.141179666902617,2.7786924547385055,-1.732437585431883],"turn":0}},{"card":{"id":"eighteenth:configuration/here/2","object":"cross","ordinal":2,"returnTo":"eighteenth:configuration/across/2","source":{"entry":"rail-line/2","path":"docs/architecture/inspectioning/one-working-machine/seventeenth-c-quarter.mjs","revision":"2916b5d2aeb5fe956376867b9f5e847ea8648a12"},"title":"Opening to the Projectioning Cross"},"chart":"A","counterpart":"eighteenth:configuration/across/2","observations":[{"label":"Originating Eye","limit":null,"points":[[3.0,1.63,-3.0]],"source":"TraversalingPurchase.medium/0 · machinePiece/fittings/human-bearing"},{"label":"Civic X","limit":null,"points":[[3,2.4,-1]],"source":"priv/grounding/eighteenth/civic-registration.json#/cross"},{"label":"FOUR Projectioning Crossing","limit":null,"points":[[3,1.75,-2.0875]],"source":"CardThreshold.source/0 · historical HERE frame"}],"owner":"second","previous":"eighteenth:configuration/here/1","seat":{"approval":{"beholding":"COB stands FOR the Human’s BE-holding. The Human elects Regarding.","cob":"The existing COB stands AS the CH Machine Piece alongside the Human.","commit":"6ac218cfef41ada75d329c795e3e79c47adce151","locality":"each independently constituted owner locality","office":"Stewardly Co-Occupancyingship","perch":"The Human occupies the Perch in embodied PRETEND."},"from":[3.7607864446017443,1.788291723621255,-2.552538363507663],"hips":{"left":[3.187101451878825,1.18,-3.121679772085675],"right":[2.842418738324553,1.18,-3.0609029099022496]},"material_delta":0,"next":{"endpoint_gap":0.0,"id":"eighteenth:configuration/here/3","point":[4.141179666902617,2.132437585431883,-2.241307545261494],"title":"SEAM TOWARD Fashioning"},"perch":[1.97,3.91,-1.0],"previous":{"endpoint_gap":0.0,"id":"eighteenth:configuration/here/1","point":[3.7607864446017443,1.788291723621255,-2.552538363507663],"title":"Seated locality"},"sacral":[3,1.0999999999999999,-3.175],"seat":[3,1,-3],"signed_up":[0,1,0],"supported_join":null,"table":[6,3.02,-2],"toward":[4.141179666902617,2.132437585431883,-2.241307545261494],"turn":0}},{"card":{"id":"eighteenth:configuration/across/2","object":"cross","ordinal":2,"returnTo":"eighteenth:configuration/here/2","source":{"entry":"rail-line/2","path":"docs/architecture/inspectioning/one-working-machine/seventeenth-c-quarter.mjs","revision":"2916b5d2aeb5fe956376867b9f5e847ea8648a12"},"title":"Projectioning Cross"},"chart":"B","counterpart":"eighteenth:configuration/here/2","observations":[{"label":"Originating Eye","limit":null,"points":[[6.0,2.0199999999999996,-1.23]],"source":"TraversalingPurchase.medium/0 · machinePiece/fittings/human-bearing"},{"label":"Civic X","limit":null,"points":[[6.0,4.02,-2.0]],"source":"priv/grounding/eighteenth/civic-registration.json#/cross"},{"label":"FOUR Projectioning Crossing","limit":null,"points":[[6.0,2.9324999999999997,-1.35]],"source":"CardThreshold.source/0 · historical HERE frame"}],"owner":"second","previous":"eighteenth:configuration/across/1","seat":{"approval":{"beholding":"COB stands FOR the Human’s BE-holding. The Human elects Regarding.","cob":"The existing COB stands AS the CH Machine Piece alongside the Human.","commit":"6ac218cfef41ada75d329c795e3e79c47adce151","locality":"each independently constituted owner locality","office":"Stewardly Co-Occupancyingship","perch":"The Human occupies the Perch in embodied PRETEND."},"from":[6.760786444601744,2.4674616364923367,-1.388291723621255],"hips":{"left":[6.187101451878825,1.8983202279143248,-0.78],"right":[5.842418738324553,1.95909709009775,-0.78]},"material_delta":0,"next":{"endpoint_gap":0.0,"id":"eighteenth:configuration/across/3","point":[7.141179666902617,2.7786924547385055,-1.732437585431883],"title":"Particular Table readback"},"perch":[4.97,4.02,-3.5100000000000002],"previous":{"endpoint_gap":0.0,"id":"eighteenth:configuration/across/1","point":[6.760786444601744,2.4674616364923367,-1.388291723621255],"title":"Seated bearing"},"sacral":[6.0,1.8449999999999998,-0.7],"seat":[6.0,2.0199999999999996,-0.6000000000000001],"signed_up":[0.0,0.0,-1.0],"supported_join":null,"table":[9.0,3.0199999999999996,-2.62],"toward":[7.141179666902617,2.7786924547385055,-1.732437585431883],"turn":0}}],"charts":{"A":{"pipe":[{"address":["cb:yt-pipe",20],"azimuth":225.0,"id":"cb:yt-pipe/station/20","point":[2.0807611844574883,3.6,-3.9192388155425117]},{"address":["cb:yt-pipe",21],"azimuth":236.25,"id":"cb:yt-pipe/station/21","point":[1.919089504006691,3.6,-3.722241302925483]},{"address":["cb:yt-pipe",22],"azimuth":247.5,"id":"cb:yt-pipe/station/22","point":[1.7989566077353274,3.6,-3.4974884620746174]},{"address":["cb:yt-pipe",23],"azimuth":258.75,"id":"cb:yt-pipe/station/23","point":[1.7249791354758006,3.6,-3.2536174186209674]},{"address":["cb:yt-pipe",24],"azimuth":270.0,"id":"cb:yt-pipe/station/24","point":[1.7,3.6,-3.0000000000000004]},{"address":["cb:yt-pipe",25],"azimuth":281.25,"id":"cb:yt-pipe/station/25","point":[1.7249791354758004,3.6,-2.746382581379033]},{"address":["cb:yt-pipe",26],"azimuth":292.5,"id":"cb:yt-pipe/station/26","point":[1.7989566077353274,3.6,-2.502511537925383]},{"address":["cb:yt-pipe",27],"azimuth":303.75,"id":"cb:yt-pipe/station/27","point":[1.9190895040066909,3.6,-2.2777586970745176]},{"address":["cb:yt-pipe",28],"azimuth":315.0,"id":"cb:yt-pipe/station/28","point":[2.0807611844574883,3.6,-2.0807611844574883]},{"address":["cb:yt-pipe",29],"azimuth":326.25,"id":"cb:yt-pipe/station/29","point":[2.277758697074517,3.6,-1.919089504006691]},{"address":["cb:yt-pipe",30],"azimuth":337.5,"id":"cb:yt-pipe/station/30","point":[2.5025115379253826,3.6,-1.7989566077353274]},{"address":["cb:yt-pipe",31],"azimuth":348.75,"id":"cb:yt-pipe/station/31","point":[2.7463825813790326,3.6,-1.7249791354758006]},{"address":["cb:yt-pipe",32],"azimuth":360.0,"id":"cb:yt-pipe/station/32","point":[2.9999999999999996,3.6,-1.7]}],"pitch":[0.0,1,4.440892098500626e-16],"stations":[{"degrees":0,"index":0,"ordinal":0,"point":{"a":[4.5,-1,-3.0000000000000004],"inverse":[4.5,-1,-3.0000000000000004],"regarded":[4.5,-1,-3.0000000000000004]},"sample":96},{"degrees":45,"index":1,"ordinal":1,"point":{"a":[4.060660171779821,-0.875,-4.060660171779822],"inverse":[4.060660171779821,-0.875,-4.060660171779822],"regarded":[4.060660171779821,-0.875,-4.060660171779822]},"sample":84},{"degrees":90,"index":2,"ordinal":2,"point":{"a":[2.9999999999999996,-0.75,-4.5],"inverse":[2.9999999999999996,-0.75,-4.5],"regarded":[2.9999999999999996,-0.75,-4.5]},"sample":72},{"degrees":135,"index":3,"ordinal":3,"point":{"a":[1.9393398282201784,-0.625,-4.060660171779821],"inverse":[1.9393398282201784,-0.625,-4.060660171779821],"regarded":[1.9393398282201784,-0.625,-4.060660171779821]},"sample":60},{"degrees":180,"index":4,"ordinal":4,"point":{"a":[1.5,-0.5,-3.0],"inverse":[1.5,-0.5,-3.0],"regarded":[1.5,-0.5,-3.0]},"sample":48},{"degrees":225,"index":5,"ordinal":5,"point":{"a":[1.9393398282201788,-0.375,-1.9393398282201786],"inverse":[1.9393398282201788,-0.375,-1.9393398282201786],"regarded":[1.9393398282201788,-0.375,-1.9393398282201786]},"sample":36},{"degrees":270,"index":6,"ordinal":6,"point":{"a":[3.0,-0.25,-1.5],"inverse":[3.0,-0.25,-1.5],"regarded":[3.0,-0.25,-1.5]},"sample":24},{"degrees":315,"index":7,"ordinal":7,"point":{"a":[4.060660171779821,-0.125,-1.9393398282201788],"inverse":[4.060660171779821,-0.125,-1.9393398282201788],"regarded":[4.060660171779821,-0.125,-1.9393398282201788]},"sample":12},{"degrees":360,"index":8,"ordinal":0,"point":{"a":[4.5,0,-3.0],"inverse":[4.5,0,-3.0],"regarded":[4.5,0,-3.0]},"sample":96},{"degrees":405,"index":9,"ordinal":1,"point":{"a":[4.060660171779821,0.125,-4.060660171779821],"inverse":[4.060660171779821,0.125,-4.060660171779821],"regarded":[4.060660171779821,0.125,-4.060660171779821]},"sample":84},{"degrees":450,"index":10,"ordinal":2,"point":{"a":[2.9999999999999996,0.25,-4.5],"inverse":[2.9999999999999996,0.25,-4.5],"regarded":[2.9999999999999996,0.25,-4.5]},"sample":72},{"degrees":495,"index":11,"ordinal":3,"point":{"a":[1.9393398282201784,0.375,-4.060660171779821],"inverse":[1.9393398282201784,0.375,-4.060660171779821],"regarded":[1.9393398282201784,0.375,-4.060660171779821]},"sample":60},{"degrees":540,"index":12,"ordinal":4,"point":{"a":[1.5,0.5,-2.9999999999999996],"inverse":[1.5,0.5,-2.9999999999999996],"regarded":[1.5,0.5,-2.9999999999999996]},"sample":48},{"degrees":585,"index":13,"ordinal":5,"point":{"a":[1.9393398282201788,0.625,-1.9393398282201781],"inverse":[1.9393398282201788,0.625,-1.9393398282201781],"regarded":[1.9393398282201788,0.625,-1.9393398282201781]},"sample":36},{"degrees":630,"index":14,"ordinal":6,"point":{"a":[3.0,0.75,-1.4999999999999996],"inverse":[3.0,0.75,-1.4999999999999996],"regarded":[3.0,0.75,-1.4999999999999996]},"sample":24},{"degrees":675,"index":15,"ordinal":7,"point":{"a":[4.060660171779821,0.875,-1.9393398282201784],"inverse":[4.060660171779821,0.875,-1.9393398282201784],"regarded":[4.060660171779821,0.875,-1.9393398282201784]},"sample":12},{"degrees":720,"index":16,"ordinal":0,"point":{"a":[4.5,1,-2.9999999999999996],"inverse":[4.5,1,-2.9999999999999996],"regarded":[4.5,1,-2.9999999999999996]},"sample":96}]},"B":{"pipe":[{"address":["cb:yt-pipe",20],"azimuth":225.0,"id":"cb:yt-pipe/station/20","point":[5.080761184457488,1.1007611844574878,-3.2]},{"address":["cb:yt-pipe",21],"azimuth":236.25,"id":"cb:yt-pipe/station/21","point":[4.919089504006691,1.2977586970745167,-3.2]},{"address":["cb:yt-pipe",22],"azimuth":247.5,"id":"cb:yt-pipe/station/22","point":[4.798956607735327,1.5225115379253822,-3.2]},{"address":["cb:yt-pipe",23],"azimuth":258.75,"id":"cb:yt-pipe/station/23","point":[4.724979135475801,1.7663825813790321,-3.2]},{"address":["cb:yt-pipe",24],"azimuth":270.0,"id":"cb:yt-pipe/station/24","point":[4.7,2.019999999999999,-3.2]},{"address":["cb:yt-pipe",25],"azimuth":281.25,"id":"cb:yt-pipe/station/25","point":[4.724979135475801,2.2736174186209666,-3.2]},{"address":["cb:yt-pipe",26],"azimuth":292.5,"id":"cb:yt-pipe/station/26","point":[4.798956607735327,2.5174884620746165,-3.2]},{"address":["cb:yt-pipe",27],"azimuth":303.75,"id":"cb:yt-pipe/station/27","point":[4.919089504006691,2.742241302925482,-3.2]},{"address":["cb:yt-pipe",28],"azimuth":315.0,"id":"cb:yt-pipe/station/28","point":[5.080761184457488,2.9392388155425113,-3.2]},{"address":["cb:yt-pipe",29],"azimuth":326.25,"id":"cb:yt-pipe/station/29","point":[5.277758697074518,3.1009104959933085,-3.2]},{"address":["cb:yt-pipe",30],"azimuth":337.5,"id":"cb:yt-pipe/station/30","point":[5.502511537925383,3.221043392264672,-3.2]},{"address":["cb:yt-pipe",31],"azimuth":348.75,"id":"cb:yt-pipe/station/31","point":[5.746382581379033,3.295020864524199,-3.2]},{"address":["cb:yt-pipe",32],"azimuth":360.0,"id":"cb:yt-pipe/station/32","point":[6.0,3.3199999999999994,-3.2]}],"pitch":[0.0,0.0,-1.0],"stations":[{"degrees":0,"index":0,"ordinal":0,"point":{"a":[4.5,-1,-3.0000000000000004],"inverse":[4.5,-1.0,-3.0000000000000004],"regarded":[7.5,2.019999999999999,1.4]},"sample":96},{"degrees":45,"index":1,"ordinal":1,"point":{"a":[4.060660171779821,-0.875,-4.060660171779822],"inverse":[4.060660171779821,-0.875,-4.060660171779822],"regarded":[7.060660171779821,0.9593398282201777,1.275]},"sample":84},{"degrees":90,"index":2,"ordinal":2,"point":{"a":[2.9999999999999996,-0.75,-4.5],"inverse":[3.0,-0.75,-4.5],"regarded":[6.0,0.5199999999999996,1.15]},"sample":72},{"degrees":135,"index":3,"ordinal":3,"point":{"a":[1.9393398282201784,-0.625,-4.060660171779821],"inverse":[1.9393398282201781,-0.625,-4.060660171779821],"regarded":[4.939339828220178,0.9593398282201786,1.025]},"sample":60},{"degrees":180,"index":4,"ordinal":4,"point":{"a":[1.5,-0.5,-3.0],"inverse":[1.5,-0.5,-3.0],"regarded":[4.5,2.0199999999999996,0.8999999999999999]},"sample":48},{"degrees":225,"index":5,"ordinal":5,"point":{"a":[1.9393398282201788,-0.375,-1.9393398282201786],"inverse":[1.939339828220179,-0.375,-1.9393398282201786],"regarded":[4.939339828220179,3.080660171779821,0.7749999999999999]},"sample":36},{"degrees":270,"index":6,"ordinal":6,"point":{"a":[3.0,-0.25,-1.5],"inverse":[3.0,-0.25,-1.5],"regarded":[6.0,3.5199999999999996,0.6499999999999999]},"sample":24},{"degrees":315,"index":7,"ordinal":7,"point":{"a":[4.060660171779821,-0.125,-1.9393398282201788],"inverse":[4.060660171779821,-0.125,-1.939339828220179],"regarded":[7.060660171779821,3.0806601717798205,0.5249999999999999]},"sample":12},{"degrees":360,"index":8,"ordinal":0,"point":{"a":[4.5,0,-3.0],"inverse":[4.5,0.0,-3.0],"regarded":[7.5,2.0199999999999996,0.3999999999999999]},"sample":96},{"degrees":405,"index":9,"ordinal":1,"point":{"a":[4.060660171779821,0.125,-4.060660171779821],"inverse":[4.060660171779821,0.125,-4.060660171779821],"regarded":[7.060660171779821,0.9593398282201786,0.2749999999999999]},"sample":84},{"degrees":450,"index":10,"ordinal":2,"point":{"a":[2.9999999999999996,0.25,-4.5],"inverse":[3.0,0.25,-4.5],"regarded":[6.0,0.5199999999999996,0.1499999999999999]},"sample":72},{"degrees":495,"index":11,"ordinal":3,"point":{"a":[1.9393398282201784,0.375,-4.060660171779821],"inverse":[1.9393398282201781,0.375,-4.060660171779821],"regarded":[4.939339828220178,0.9593398282201786,0.02499999999999991]},"sample":60},{"degrees":540,"index":12,"ordinal":4,"point":{"a":[1.5,0.5,-2.9999999999999996],"inverse":[1.5,0.5,-2.9999999999999996],"regarded":[4.5,2.02,-0.10000000000000009]},"sample":48},{"degrees":585,"index":13,"ordinal":5,"point":{"a":[1.9393398282201788,0.625,-1.9393398282201781],"inverse":[1.939339828220179,0.625,-1.9393398282201781],"regarded":[4.939339828220179,3.0806601717798214,-0.2250000000000001]},"sample":36},{"degrees":630,"index":14,"ordinal":6,"point":{"a":[3.0,0.75,-1.4999999999999996],"inverse":[3.0,0.75,-1.4999999999999996],"regarded":[6.0,3.52,-0.3500000000000001]},"sample":24},{"degrees":675,"index":15,"ordinal":7,"point":{"a":[4.060660171779821,0.875,-1.9393398282201784],"inverse":[4.060660171779821,0.875,-1.9393398282201781],"regarded":[7.060660171779821,3.0806601717798214,-0.4750000000000001]},"sample":12},{"degrees":720,"index":16,"ordinal":0,"point":{"a":[4.5,1,-2.9999999999999996],"inverse":[4.5,1.0,-2.9999999999999996],"regarded":[7.5,2.02,-0.6000000000000001]},"sample":96}]}},"civic":[[[2,1.4,-1],[4,1.4,-1],[4,3.4,-1],[2,3.4,-1],[2,1.4,-1]],[[1,2.4,-1],[5,2.4,-1]],[[3,0.4,-1],[3,4.4,-1]]],"counts":{"addresses":512,"boundaryFaces":384,"interiorInterfaces":1344,"localFaces":3072},"crossing":{"basis":[[1,0,0],[0,0.5130441023431512,0.8583622481510413],[0,-0.8583622481510413,0.5130441023431512]],"corners":[[1.0,0.7239117953136975,-3.8042244963020826],[5.0,0.7239117953136975,-3.8042244963020826],[5.0,2.7760882046863022,-0.37077550369791723],[1.0,2.7760882046863022,-0.37077550369791723]],"extent":4},"faces":{"EIGHT/0/0/0/face/X/-1":{"basis":[[0,1,0],[0,0,-1],[-1,0,0]],"basisB":[[0.0,0.0,-1.0],[0.0,-1.0,0.0],[-1.0,0.0,0.0]],"corners":[[0.5,0.0,-5.5],[0.5,1.0,-5.5],[0.5,1.0,-6.5],[0.5,0.0,-6.5]],"forward":null,"id":"EIGHT/0/0/0/face/X/-1","interface":"EIGHT/face/X/0/0/0","inverse":null,"neighbor":null,"office":null,"opposite":null,"origin":[0.5,0.5,-6.0],"originB":[3.5,-0.9800000000000004,-0.10000000000000009],"seam":null,"source":"source-world.json#/eight · Floatationing.Diorama.address/1","stitch":null},"EIGHT/3/1/4/face/Y/1":{"basis":[[0,0,1],[1,0,0],[0,1,0]],"basisB":[[0.0,1.0,0.0],[1.0,0.0,0.0],[0.0,0.0,-1.0]],"corners":[[3.5,2.0,-2.5],[3.5,2.0,-1.5],[4.5,2.0,-1.5],[4.5,2.0,-2.5]],"forward":[[1,0,0],[0,-1,0],[0,0,-1]],"id":"EIGHT/3/1/4/face/Y/1","interface":"EIGHT/face/Y/2/3/4","inverse":[[1,0,0],[0,-1,0],[0,0,-1]],"neighbor":"EIGHT/3/2/4","office":null,"opposite":"EIGHT/3/2/4/face/Y/-1","origin":[4.0,2.0,-2.0],"originB":[7.0,3.0199999999999996,-1.6],"seam":null,"source":"source-world.json#/eight · Floatationing.Diorama.address/1","stitch":null},"EIGHT/3/2/4/face/Y/-1":{"basis":[[0,0,1],[-1,0,0],[0,-1,0]],"basisB":[[0.0,1.0,0.0],[-1.0,0.0,0.0],[0.0,0.0,1.0]],"corners":[[4.5,2.0,-2.5],[4.5,2.0,-1.5],[3.5,2.0,-1.5],[3.5,2.0,-2.5]],"forward":[[1,0,0],[0,-1,0],[0,0,-1]],"id":"EIGHT/3/2/4/face/Y/-1","interface":"EIGHT/face/Y/2/3/4","inverse":[[1,0,0],[0,-1,0],[0,0,-1]],"neighbor":"EIGHT/3/1/4","office":null,"opposite":"EIGHT/3/1/4/face/Y/1","origin":[4.0,2.0,-2.0],"originB":[7.0,3.0199999999999996,-1.6],"seam":null,"source":"source-world.json#/eight · Floatationing.Diorama.address/1","stitch":null},"EIGHT/3/3/3/face/Y/1":{"basis":[[0,0,1],[1,0,0],[0,1,0]],"basisB":[[0.0,1.0,0.0],[1.0,0.0,0.0],[0.0,0.0,-0.9999999999999996]],"corners":[[3.5,4.0,-3.5],[3.5,4.0,-2.5],[4.5,4.0,-2.5],[4.5,4.0,-3.5]],"forward":[[1,0,0],[0,-1,0],[0,0,-1]],"id":"EIGHT/3/3/3/face/Y/1","interface":"EIGHT/face/Y/4/3/3","inverse":[[1,0,0],[0,-1,0],[0,0,-1]],"neighbor":"EIGHT/3/4/3","office":null,"opposite":"EIGHT/3/4/3/face/Y/-1","origin":[4.0,4.0,-3.0],"originB":[7.0,2.0199999999999996,-3.6],"seam":null,"source":"source-world.json#/eight · Floatationing.Diorama.address/1","stitch":null},"EIGHT/3/4/3/face/Y/-1":{"basis":[[0,0,1],[-1,0,0],[0,-1,0]],"basisB":[[0.0,1.0,0.0],[-1.0,0.0,0.0],[0.0,0.0,1.0]],"corners":[[4.5,4.0,-3.5],[4.5,4.0,-2.5],[3.5,4.0,-2.5],[3.5,4.0,-3.5]],"forward":[[1,0,0],[0,-1,0],[0,0,-1]],"id":"EIGHT/3/4/3/face/Y/-1","interface":"EIGHT/face/Y/4/3/3","inverse":[[1,0,0],[0,-1,0],[0,0,-1]],"neighbor":"EIGHT/3/3/3","office":null,"opposite":"EIGHT/3/3/3/face/Y/1","origin":[4.0,4.0,-3.0],"originB":[7.0,2.0199999999999996,-3.6],"seam":null,"source":"source-world.json#/eight · Floatationing.Diorama.address/1","stitch":null}},"five":{"maximum":26,"rows":[{"a04_address":0,"delta":[0.0,0.0,0.0],"from_left":{"inverse":[1.7,3.5999999999999996,-3.0000000000000004],"offset":[-1.4871014518788253,2.42,0.12167977208567438]},"from_right":{"inverse":[1.7,3.5999999999999996,-3.0000000000000004],"offset":[-1.142418738324553,2.42,0.060902909902249114]},"from_sacral":[-1.3,2.5,0.17499999999999938],"from_seat":[-1.3,2.6,-4.440892098500626e-16],"id":"cb:yt-pipe/station/24","magnitude":0.0,"native":[1.7,3.6,-3.0000000000000004],"native_inverse":[1.7,3.6,-3.0000000000000004],"reference":[1.7,3.6,-3.0000000000000004],"relative_degrees":0.0,"signed_up":0.0,"station":24,"trial":[1.7,3.6,-3.0000000000000004]},{"a04_address":3,"delta":[0.0,0.03750000000000009,0.0],"from_left":{"inverse":[1.7249791354758004,3.5999999999999996,-2.746382581379033],"offset":[-1.4621223164030248,2.42,0.3752971907066418]},"from_right":{"inverse":[1.7249791354758004,3.5999999999999996,-2.746382581379033],"offset":[-1.1174396028487525,2.42,0.31452032852321654]},"from_sacral":[-1.2750208645241996,2.5,0.4286174186209668],"from_seat":[-1.2750208645241996,2.6,0.253617418620967],"id":"cb:yt-pipe/station/25","magnitude":0.03750000000000009,"native":[1.7249791354758004,3.6,-2.746382581379033],"native_inverse":[1.7249791354758004,3.6,-2.746382581379033],"reference":[1.7249791354758004,3.6,-2.746382581379033],"relative_degrees":11.25,"signed_up":0.03750000000000009,"station":25,"trial":[1.7249791354758004,3.6375,-2.746382581379033]},{"a04_address":6,"delta":[0.0,0.04999999999999982,0.0],"from_left":{"inverse":[1.7989566077353274,3.5999999999999996,-2.502511537925383],"offset":[-1.3881448441434978,2.42,0.6191682341602918]},"from_right":{"inverse":[1.7989566077353274,3.5999999999999996,-2.502511537925383],"offset":[-1.0434621305892255,2.42,0.5583913719768665]},"from_sacral":[-1.2010433922646726,2.5,0.6724884620746168],"from_seat":[-1.2010433922646726,2.6,0.49748846207461694],"id":"cb:yt-pipe/station/26","magnitude":0.04999999999999982,"native":[1.7989566077353274,3.6,-2.502511537925383],"native_inverse":[1.7989566077353274,3.6,-2.502511537925383],"reference":[1.7989566077353274,3.6,-2.502511537925383],"relative_degrees":22.5,"signed_up":0.04999999999999982,"station":26,"trial":[1.7989566077353274,3.65,-2.502511537925383]},{"a04_address":9,"delta":[0.0,0.03750000000000009,0.0],"from_left":{"inverse":[1.9190895040066909,3.5999999999999996,-2.2777586970745176],"offset":[-1.2680119478721343,2.42,0.8439210750111572]},"from_right":{"inverse":[1.9190895040066909,3.5999999999999996,-2.2777586970745176],"offset":[-0.9233292343178621,2.42,0.783144212827732]},"from_sacral":[-1.0809104959933091,2.5,0.8972413029254822],"from_seat":[-1.0809104959933091,2.6,0.7222413029254824],"id":"cb:yt-pipe/station/27","magnitude":0.03750000000000009,"native":[1.9190895040066909,3.6,-2.2777586970745176],"native_inverse":[1.9190895040066909,3.6,-2.2777586970745176],"reference":[1.9190895040066909,3.6,-2.2777586970745176],"relative_degrees":33.75,"signed_up":0.03750000000000009,"station":27,"trial":[1.9190895040066909,3.6375,-2.2777586970745176]},{"a04_address":12,"delta":[0.0,0.0,0.0],"from_left":{"inverse":[2.0807611844574883,3.5999999999999996,-2.0807611844574883],"offset":[-1.106340267421337,2.42,1.0409185876281866]},"from_right":{"inverse":[2.0807611844574883,3.5999999999999996,-2.0807611844574883],"offset":[-0.7616575538670647,2.42,0.9801417254447613]},"from_sacral":[-0.9192388155425117,2.5,1.0942388155425116],"from_seat":[-0.9192388155425117,2.6,0.9192388155425117],"id":"cb:yt-pipe/station/28","magnitude":0.0,"native":[2.0807611844574883,3.6,-2.0807611844574883],"native_inverse":[2.0807611844574883,3.6,-2.0807611844574883],"reference":[2.0807611844574883,3.6,-2.0807611844574883],"relative_degrees":45.0,"signed_up":0.0,"station":28,"trial":[2.0807611844574883,3.6,-2.0807611844574883]}],"source_revision":"812ccc21aaedc5135f6e907e0bf2aa8b220ad5745f1daae09d26db1e3f921af2"},"fiveB":{"maximum":26,"rows":[{"a04_address":0,"delta":[0.0,0.0,0.0],"from_left":{"inverse":[4.7,2.019999999999999,-3.2],"offset":[-1.487101451878825,0.12167977208567438,-2.42]},"from_right":{"inverse":[4.7,2.019999999999999,-3.2],"offset":[-1.1424187383245528,0.060902909902249114,-2.42]},"from_sacral":[-1.2999999999999998,0.17499999999999938,-2.5],"from_seat":[-1.2999999999999998,-4.440892098500626e-16,-2.6],"id":"cb:yt-pipe/station/24","magnitude":0.0,"native":[1.7,3.6,-3.0000000000000004],"native_inverse":[1.7000000000000002,3.6,-3.0000000000000004],"reference":[4.7,2.019999999999999,-3.2],"relative_degrees":0.0,"signed_up":0.0,"station":24,"trial":[4.7,2.019999999999999,-3.2]},{"a04_address":3,"delta":[0.0,0.0,-0.03750000000000009],"from_left":{"inverse":[4.724979135475801,2.2736174186209666,-3.2],"offset":[-1.4621223164030246,0.3752971907066418,-2.42]},"from_right":{"inverse":[4.724979135475801,2.2736174186209666,-3.2],"offset":[-1.1174396028487523,0.31452032852321654,-2.42]},"from_sacral":[-1.2750208645241994,0.4286174186209668,-2.5],"from_seat":[-1.2750208645241994,0.253617418620967,-2.6],"id":"cb:yt-pipe/station/25","magnitude":0.03750000000000009,"native":[1.7249791354758004,3.6,-2.746382581379033],"native_inverse":[1.7249791354758006,3.6,-2.746382581379033],"reference":[4.724979135475801,2.2736174186209666,-3.2],"relative_degrees":11.25,"signed_up":0.03750000000000009,"station":25,"trial":[4.724979135475801,2.2736174186209666,-3.2375000000000003]},{"a04_address":6,"delta":[0.0,0.0,-0.04999999999999982],"from_left":{"inverse":[4.798956607735327,2.5174884620746165,-3.2],"offset":[-1.3881448441434978,0.6191682341602918,-2.42]},"from_right":{"inverse":[4.798956607735327,2.5174884620746165,-3.2],"offset":[-1.0434621305892255,0.5583913719768665,-2.42]},"from_sacral":[-1.2010433922646726,0.6724884620746168,-2.5],"from_seat":[-1.2010433922646726,0.49748846207461694,-2.6],"id":"cb:yt-pipe/station/26","magnitude":0.04999999999999982,"native":[1.7989566077353274,3.6,-2.502511537925383],"native_inverse":[1.7989566077353274,3.6,-2.502511537925383],"reference":[4.798956607735327,2.5174884620746165,-3.2],"relative_degrees":22.5,"signed_up":0.04999999999999982,"station":26,"trial":[4.798956607735327,2.5174884620746165,-3.25]},{"a04_address":9,"delta":[0.0,0.0,-0.03750000000000009],"from_left":{"inverse":[4.919089504006691,2.742241302925482,-3.2],"offset":[-1.2680119478721341,0.8439210750111572,-2.42]},"from_right":{"inverse":[4.919089504006691,2.742241302925482,-3.2],"offset":[-0.9233292343178618,0.783144212827732,-2.42]},"from_sacral":[-1.080910495993309,0.8972413029254822,-2.5],"from_seat":[-1.080910495993309,0.7222413029254824,-2.6],"id":"cb:yt-pipe/station/27","magnitude":0.03750000000000009,"native":[1.9190895040066909,3.6,-2.2777586970745176],"native_inverse":[1.919089504006691,3.6,-2.2777586970745176],"reference":[4.919089504006691,2.742241302925482,-3.2],"relative_degrees":33.75,"signed_up":0.03750000000000009,"station":27,"trial":[4.919089504006691,2.742241302925482,-3.2375000000000003]},{"a04_address":12,"delta":[0.0,0.0,0.0],"from_left":{"inverse":[5.080761184457488,2.9392388155425113,-3.2],"offset":[-1.106340267421337,1.0409185876281866,-2.42]},"from_right":{"inverse":[5.080761184457488,2.9392388155425113,-3.2],"offset":[-0.7616575538670647,0.9801417254447613,-2.42]},"from_sacral":[-0.9192388155425117,1.0942388155425116,-2.5],"from_seat":[-0.9192388155425117,0.9192388155425117,-2.6],"id":"cb:yt-pipe/station/28","magnitude":0.0,"native":[2.0807611844574883,3.6,-2.0807611844574883],"native_inverse":[2.0807611844574883,3.6,-2.0807611844574883],"reference":[5.080761184457488,2.9392388155425113,-3.2],"relative_degrees":45.0,"signed_up":0.0,"station":28,"trial":[5.080761184457488,2.9392388155425113,-3.2]}],"source_revision":"812ccc21aaedc5135f6e907e0bf2aa8b220ad5745f1daae09d26db1e3f921af2"},"four":[[4.255921617343571,1.5299999999999998,-2.1662369094946037],[4.065950280266392,1.5299999999999998,-1.9340497197336075],[4.065950280266392,1.73,-1.9340497197336075],[4.255921617343571,1.73,-2.1662369094946037]],"gauge":{"A":{"axis":[1,0,0],"comparisons":[{"address":3,"aligned_reference":[7.275020864524199,3.02,-2.253617418620967],"bearing_residual":3.2487068343022356e-16,"inverse":[7.275020864524199,3.02,-2.253617418620967],"radial_gap":0.20000000000000084,"raised_gauge":[7.4711779206048465,3.3126354830241924,-2.0],"raised_traversal":[7.275020864524199,3.273617418620967,-2.0],"station":25},{"address":6,"aligned_reference":[7.201043392264673,3.02,-2.497488462074617],"bearing_residual":4.041272810440265e-16,"inverse":[7.201043392264673,3.02,-2.497488462074617],"radial_gap":0.19999999999999996,"raised_gauge":[7.38581929876693,3.5940251485476344,-2.0],"raised_traversal":[7.201043392264673,3.517488462074617,-2.0],"station":26},{"address":9,"aligned_reference":[7.080910495993309,3.02,-2.7222413029254824],"bearing_residual":1.5700924586837752e-16,"inverse":[7.080910495993309,3.02,-2.7222413029254824],"radial_gap":0.2000000000000004,"raised_gauge":[7.247204418453818,3.8533553495294033,-2.0],"raised_traversal":[7.080910495993309,3.7422413029254824,-2.0],"station":27}],"first_missing":"Same-occurrence signed transfer through installed coil axis, pitch, phase and supported Gauge.","sample_42":{"bearing_residual":3.562163544666937e-16,"point":[1.61418070123307,-0.4375,-2.425974851452365]},"u13":{"degrees":90,"dense_sample":72,"index":2,"point":[2.9999999999999996,-0.75,-4.5]}},"B":{"axis":[1.0,0.0,0.0],"comparisons":[{"address":3,"aligned_reference":[10.2750208645242,2.7663825813790326,-2.62],"bearing_residual":3.2487068343022356e-16,"inverse":[10.2750208645242,2.7663825813790326,-2.62],"radial_gap":0.20000000000000084,"raised_gauge":[10.471177920604847,3.0199999999999996,-2.9126354830241925],"raised_traversal":[10.2750208645242,3.0199999999999996,-2.873617418620967],"station":25},{"address":6,"aligned_reference":[10.201043392264673,2.5225115379253826,-2.62],"bearing_residual":4.041272810440265e-16,"inverse":[10.201043392264673,2.5225115379253826,-2.62],"radial_gap":0.19999999999999996,"raised_gauge":[10.385819298766929,3.0199999999999996,-3.1940251485476345],"raised_traversal":[10.201043392264673,3.0199999999999996,-3.117488462074617],"station":26},{"address":9,"aligned_reference":[10.080910495993308,2.297758697074517,-2.62],"bearing_residual":1.5700924586837752e-16,"inverse":[10.080910495993308,2.297758697074517,-2.62],"radial_gap":0.2000000000000004,"raised_gauge":[10.24720441845382,3.0199999999999996,-3.4533553495294034],"raised_traversal":[10.080910495993308,3.0199999999999996,-3.3422413029254825],"station":27}],"first_missing":"Same-occurrence signed transfer through installed coil axis, pitch, phase and supported Gauge.","sample_42":{"bearing_residual":2.9893669801409083e-16,"point":[4.61418070123307,2.5940251485476344,0.8374999999999999]},"u13":{"degrees":90,"dense_sample":72,"index":2,"point":[6.0,0.5199999999999996,1.15]}}},"gold":[4.137189531670334,1.6099999999999999,-2.021119915893981],"helix":{"gauge_station_binding":null,"mounted_wheel":null,"next_pitch":[0.0,1,4.440892098500626e-16],"radius":1.5,"source":"docs/architecture/inspectioning/one-working-machine/operating-witness.json#/assembly/coil","station_step":{"degrees":45,"up":[0.0,0.125,5.551115123125783e-17]}},"law":["Exact ordered Bar section bounds and signed 26-to-25 extent correspondence.","Finite opened N18/M19 stock faces, directed line and clear forward sweep through both solids and supports.","Signed moving half-turn trajectory, receiving face and the same identified Letter with ASSENT.","Signed Cage-to-Gallery mount tied to the exact originating custody and same receiver.","Mounted U13 maximum UP height, two UPSTANDING tines, CENTER, ZEROETH Bearing and finite FROM CENTER Return TOWARD HERE."],"looks":[{"angle":0.0,"blue":[3.075,1.7371738974414213,-2.108959056203776],"blueInverse":[3.075,1.7371738974414213,-2.108959056203776],"blueLocal":[2.075,1.975,0.0],"gold":[3.0375,1.739739117953137,-2.1046672449630206],"goldInverse":[3.0375,1.739739117953137,-2.1046672449630206],"goldLocal":[2.0375,1.98,0.0],"sense":0},{"angle":0.4385271927410902,"blue":[3.0749992677562297,1.736941250617467,-2.1088208560004897],"blueInverse":[3.0750000000000006,1.737173897441421,-2.1089590562037763],"blueLocal":[2.0749992677562297,1.9749992677562291,0.0002705980500730996],"gold":[3.0374997437146805,1.7396576915647533,-2.1046188748918704],"goldInverse":[3.0375,1.739739117953137,-2.1046672449630206],"goldLocal":[2.0374997437146805,1.9799997437146803,9.47093175255853e-05],"sense":1},{"angle":0.0,"blue":[3.075,1.7371738974414213,-2.108959056203776],"blueInverse":[3.075,1.7371738974414213,-2.108959056203776],"blueLocal":[2.075,1.975,0.0],"gold":[3.0375,1.739739117953137,-2.1046672449630206],"goldInverse":[3.0375,1.739739117953137,-2.1046672449630206],"goldLocal":[2.0375,1.98,0.0],"sense":0},{"angle":-0.4385271927410902,"blue":[3.0749992677562297,1.737405792918679,-2.109098513467881],"blueInverse":[3.0750000000000006,1.737173897441421,-2.1089590562037763],"blueLocal":[2.0749992677562297,1.9749992677562291,-0.0002705980500730996],"gold":[3.0374997437146805,1.7398202813701773,-2.104716055005457],"goldInverse":[3.0375,1.739739117953137,-2.1046672449630206],"goldLocal":[2.0374997437146805,1.9799997437146803,-9.47093175255853e-05],"sense":-1},{"angle":0.0,"blue":[3.075,1.7371738974414213,-2.108959056203776],"blueInverse":[3.075,1.7371738974414213,-2.108959056203776],"blueLocal":[2.075,1.975,0.0],"gold":[3.0375,1.739739117953137,-2.1046672449630206],"goldInverse":[3.0375,1.739739117953137,-2.1046672449630206],"goldLocal":[2.0375,1.98,0.0],"sense":0}],"paths":{"decline":[{"course":1,"decision":"start","mark":"first","mark_identity":"fixture-mark-14","order":1,"predecessor":null,"resumed_at":null,"visit":true},{"course":1,"decision":"help","mark":"first","mark_identity":"fixture-mark-14","order":2,"predecessor":1,"resumed_at":null,"visit":false},{"course":1,"decision":"decline","mark":"first","mark_identity":"fixture-mark-14","order":3,"predecessor":2,"resumed_at":null,"visit":false},{"course":1,"decision":"continue","mark":"second","mark_identity":"fixture-mark-28","order":4,"predecessor":3,"resumed_at":null,"visit":true}],"direct":[{"course":1,"decision":"start","mark":"first","mark_identity":"fixture-mark-14","order":1,"predecessor":null,"resumed_at":null,"visit":true},{"course":1,"decision":"continue","mark":"second","mark_identity":"fixture-mark-28","order":2,"predecessor":1,"resumed_at":null,"visit":true}],"enter":[{"course":1,"decision":"start","mark":"first","mark_identity":"fixture-mark-14","order":1,"predecessor":null,"resumed_at":null,"visit":true},{"course":1,"decision":"help","mark":"first","mark_identity":"fixture-mark-14","order":2,"predecessor":1,"resumed_at":null,"visit":false},{"course":1,"decision":"enter","mark":"comparison","mark_identity":"fixture-mark-14","order":3,"predecessor":2,"resumed_at":null,"visit":true},{"course":1,"decision":"resume","mark":"first","mark_identity":"fixture-mark-14","order":4,"predecessor":3,"resumed_at":"fixture-mark-14","visit":true},{"course":1,"decision":"continue","mark":"second","mark_identity":"fixture-mark-28","order":5,"predecessor":4,"resumed_at":null,"visit":true}],"revisit":[{"course":1,"decision":"start","mark":"first","mark_identity":"fixture-mark-14","order":1,"predecessor":null,"resumed_at":null,"visit":true},{"course":1,"decision":"help","mark":"first","mark_identity":"fixture-mark-14","order":2,"predecessor":1,"resumed_at":null,"visit":false},{"course":1,"decision":"decline","mark":"first","mark_identity":"fixture-mark-14","order":3,"predecessor":2,"resumed_at":null,"visit":false},{"course":1,"decision":"help","mark":"first","mark_identity":"fixture-mark-14","order":4,"predecessor":3,"resumed_at":null,"visit":false},{"course":1,"decision":"enter","mark":"comparison","mark_identity":"fixture-mark-14","order":5,"predecessor":4,"resumed_at":null,"visit":true},{"course":1,"decision":"resume","mark":"first","mark_identity":"fixture-mark-14","order":6,"predecessor":5,"resumed_at":"fixture-mark-14","visit":true},{"course":1,"decision":"continue","mark":"second","mark_identity":"fixture-mark-28","order":7,"predecessor":6,"resumed_at":null,"visit":true}]},"pipe":{"added_ordinary_boundary_addresses":104,"carried_outer_addresses":96,"directed_occurrences":576,"emitted_boundary_occurrences":200,"native_cells":96,"native_internal_occurrences":376,"revision":"812ccc21aaedc5135f6e907e0bf2aa8b220ad5745f1daae09d26db1e3f921af2"},"revision":"812ccc21aaedc5135f6e907e0bf2aa8b220ad5745f1daae09d26db1e3f921af2"}
const faceKeys=['EIGHT/3/3/3/face/Y/1','EIGHT/3/1/4/face/Y/1','EIGHT/0/0/0/face/X/-1']
const panel=$('instrument'),tabs=[...document.querySelectorAll('#tabs button')]
let page=0,side='B',faceID=faceKeys[0],stepNo=0,actNo=1,entryFocus,entryY,receipt=null
const showPoint=p=>side==='B'?B(p):p
const showVector=p=>side==='B'?V(p):p
const cellAt=p=>'EIGHT/'+sub(p,[.5,0,-6.5]).map(Math.floor).join('/')
const residual=(p,q)=>len(sub(p,q))<1e-12?'below 10⁻¹²':n(len(sub(p,q)),9)
const fixedCard=()=>M.cards.find(x=>x.chart===side&&x.owner==='first')
const describe=(message,refused=false)=>{
 $('note').textContent=(refused?'Refused · ':'')+message
 $('note').setAttribute('aria-invalid',String(refused))
 panel.scrollTop=0
}
function cardSummary(){
 $('shortRead').textContent=(held?'Original B at [.125, −.10]. ':'Cross released. ')+
 'Bar at '+({trial:'A [.25, −.125]',center:'CENTER',cross:'the original address'})[bar]+'. Open a comparison. Close it to recover this view.'
}
function drawPurchase(){
 const {card,seat,previous,observations}=fixedCard(),{g,b,m,l}=col
 const r=(side==='B'?M.fiveB:M.five).rows[k-24],d=sub(r.trial,r.reference)
 const R=showPoint(M.gold),P=showPoint(M.blue),offset=sub(P,R),image=M.looks[look]
 const dotAt=([x,y])=>[128+760*x,84-760*y]
 let art=line([[14,84],[242,84]],l,1)+line([[128,8],[128,160]],l,1)
 art+=line([[14,8],[242,8],[242,160],[14,160],[14,8]],m,2)
 art+=line([dotAt([0,0]),dotAt(D.cross.uv),dotAt(D.trial.uv)],l,2,'3 4')
 art+=tx(26,33,'Pocketing ONE',m)+dot(128,84,3,l)
 if(held)art+=circle(dotAt(D.cross.uv),9,g)
 art+=dot(...dotAt(D.trial.uv),6,b)+tx(267,36,held?'B   Original':'B   Released',g,18)+tx(267,62,'[.125, −.10]',l)
 art+=tx(267,100,'A   Trial',b,18)+tx(267,126,'[.25, −.125]',l)
 $('cardPlate').innerHTML=svg('Two comparison addresses in one finite Pocketing. The main Bar is independent.',410,170,art)
 $('cardRead').innerHTML='<b>'+card.id+'</b> · '+card.title+'<p>Chart '+side+' · '+r.id+' · '+sg(r.signed_up)+' UP ('+(side==='A'?'+Y':'−Z')+'). The pipe trial can rise while the original stays put. The drawing compares the two filed addresses, whatever the current Bar.</p>'+
 grid(['EX-TENTS','Original B','Trial A'],[['Pocketing',tup(R),tup(P)],['Fold '+(look+1),tup(showPoint(image.gold)),tup(showPoint(image.blue))],['Depth',sg(image.goldLocal[2],9),sg(image.blueLocal[2],9)]])+
 '<p>Trial minus original = ('+tup(offset,9)+'). Distance '+n(len(offset),9)+' EX-TENT. Subtract the offset from the trial to recover the original. Residual '+residual(sub(P,offset),R)+' EX-TENT.</p><p><b>Where the reading stops</b> · The opening retains its FOUR and identifies the receiver. Its material fifthPoint is absent. The gold outline still identifies the held optical purchase while the Cross is held.</p>'
 $('cardDetail').innerHTML='<code>'+card.source.path+' · '+card.source.revision+' · '+card.source.entry+'</code><p>'+previous+' → '+card.id+' ⇄ '+card.returnTo+'</p>'+
 'Registered passage ('+tup(seat.from)+') → ('+tup(seat.toward)+'). The filed Cross, Pocketing and Fold each retain their own frame. Reading the Card spends '+seat.material_delta+' TURN.'+
 grid(['Registration','Point · '+side,'Source'],observations.map(o=>[o.label,tup(o.points[0],4),o.source]))+
 'Civic X strokes '+M.civic.slice(1).map(a=>a.map(p=>'('+tup(showPoint(p),2)+')').join(' → ')).join(' and ')+'.<p>Crossing basis '+M.crossing.basis.map(v=>'('+tup(showVector(v),4)+')').join(' · ')+'. Pocketing basis '+D.basis.map(v=>'('+tup(showVector(v),4)+')').join(' · ')+'. The Seat has no supported join.</p>'+
 '<p>Aligned A04 address '+r.a04_address+' · '+r.relative_degrees+'°. Station reference ('+tup(r.reference)+') → trial ('+tup(r.trial)+'). Subtract ('+tup(d)+'). Residual '+residual(sub(r.trial,d),r.reference)+' EX-TENT. Pipe revision <code>'+M.revision+'</code>.</p>'+
 grid(['Look','B depth','A depth','B / A inverse errors¹'],M.looks.map((f,i)=>[(i+1)+' '+names[i],sg(f.goldLocal[2],9),sg(f.blueLocal[2],9),['gold','blue'].map(s=>len(sub(showPoint(f[s+'Inverse']),showPoint(M.looks[0][s]))).toExponential(1)).join(' / ')]))+
 '¹ EX-TENTS to each point’s own flat Fold image. These inverse readings cannot supply a mounted FIVE.'
}
function drawCell(){
 const f=M.faces[faceID],origin=showPoint(f.origin),basis=side==='B'?f.basisB:f.basis
 const center=sub(origin,mul(.5,basis[2])),other=M.faces[f.opposite]
 const start=M.faces[faceKeys[+$('faceChoice').value]],flip=f.id!==start.id
 const {g,b,l,m}=col,c=[[26,142],[156,142],[156,12],[26,12]]
 const order=flip?[3,2,1,0]:[0,1,2,3]
 let art=line([...c,c[0]],m,2)+line([[91,77],[136,77]],b,2)+line([[91,77],[91,flip?121:33]],g,2)+dot(91,77,4,l)
 art+=tx(139,81,'U',b)+tx(96,flip?120:38,'V',g)
 order.forEach((j,i)=>{const [x,y]=c[j];art+=tx(x+(x<90?7:-18),y+(y<70?19:-7),i+1)})
 art+=tx(182,38,'Chart '+side+'  /  face',m)+tx(182,70,f.id.split('/face/')[1],g,21)+tx(182,101,'Normal',l)+tx(182,127,'('+tup(basis[2],0)+')')
 $('facePlate').innerHTML=svg('Ordered corners viewed from the first face. U stays fixed. V and the normal reverse on crossing.',383,156,art)
 $('faceRead').innerHTML='<b>'+f.id+'</b><p>Center ('+tup(center,2)+') · face ('+tup(origin,2)+'). '+(other?'Other side '+other.id+'. Same origin. Keep U, reverse V and the normal.':'Outer boundary. No neighbor exists here.')+'</p>'+
 'Both sample points lie inside <b>'+cellAt(M.gold)+'</b> in chart A. Neither point names a face. Choosing Y+ here is a test. The Card supplies no signed Letter assignment.'+
 ($('faceChoice').value==='1'?'<p>Signed normal distances to this plane · B '+sg(scalar(sub(showPoint(M.gold),origin),basis[2]),3)+' and A '+sg(scalar(sub(showPoint(M.blue),origin),basis[2]),3)+' EX-TENT. Turning the face reverses both signs. Neither distance is zero.</p>':'')
 $('faceDetail').innerHTML=grid(['Corner','Chart '+side+' · EX-TENTS'],f.corners.map((p,i)=>[i+1,tup(showPoint(p),3)]))+
 '<p>U, V, N = '+basis.map(p=>'('+tup(p,0)+')').join(' · ')+'. '+(other?'Cross twice. Origin residual '+residual(origin,showPoint(other.origin))+' EX-TENT.':'No crossing. Keep the boundary address.')+'</p>'+
 '<code>'+f.source+'</code><p>512 cells · 3,072 directed faces · 1,344 internal pairs and 384 exterior. The pipe separately reports '+M.pipe.emitted_boundary_occurrences+' boundary occurrences.</p>'+
 '<b>Further requirements of Projectioning Law</b><ul>'+M.law.map(q=>'<li>'+q+'</li>').join('')+'</ul>'
}
function drawCoil(){
 const rows=M.charts[side].stations,r=rows[stepNo],p=r.point,gauge=M.gauge[side],prev=rows[Math.max(0,stepNo-1)].point.regarded
 const {g,b,l,m}=col,at=i=>[24+i*23,134-i*5+19*Math.sin(i*Math.PI/4)]
 let art=line(rows.map((_,i)=>at(i)),b,2)
 for(let i=0;i<17;i++)art+=dot(...at(i),i===stepNo?7:3,i===stepNo?g:m)
 for(let i of [0,8,16])art+=tx(at(i)[0],at(i)[1]+26,i,l,14,'middle')
 art+=tx(18,25,'Step '+stepNo+'   /   sample '+r.sample,g,16)+tx(405,25,r.degrees+'°',l,16,'end')
 $('coilPlate').innerHTML=svg('Seventeen stops in order. Schematic with crossing at step eight.',420,170,art)
 $('cwBack').disabled=!stepNo;$('cwNext').disabled=stepNo===16
 $('coilRead').innerHTML='<b>'+Math.floor(stepNo/8)+' complete winding'+(stepNo>=8&&stepNo<16?'':'s')+' · sample '+r.sample+' · '+r.degrees+'°</b>'+
 '<p>Chart '+side+' ('+tup(p.regarded)+') · inverse in A ('+tup(p.inverse)+'). Residual '+residual(p.inverse,p.a)+' EX-TENT.</p>'+
 (stepNo?'Change from previous step ('+tup(sub(p.regarded,prev))+'). ':'At the original start. ')+
 'Advance 45° and ⅛ pitch per step. Twelve sample numbers back per step. Sample 96 repeats one pitch higher at every wrap. Station '+k+' stays fixed.'
 $('coilDetail').innerHTML='<code>'+M.helix.source+'</code><p>Start ('+tup(rows[0].point.regarded,2)+') about ('+tup(showPoint([3,-1,-3]),2)+'). Radius 1.5. One right-handed turn from +X toward '+(side==='A'?'−Z':'−Y')+' along pitch ('+tup(showVector(M.helix.next_pitch),2)+') EX-TENT.</p>'+
 grid(['Station','A04','Radial gap'],gauge.comparisons.map(q=>[q.station,q.address,n(q.radial_gap,2)]))+
 'Aligned sample 42 ('+tup(gauge.sample_42.point)+'). U13 at .50 uses sample '+gauge.u13.dense_sample+' ('+tup(gauge.u13.point)+'). The two .010 tips and Station 26 can agree at 22.5° without a common mounting.'
}
function drawPath(){
 const route=$('route').value,course=M.paths[route],acts=course.slice(0,actNo),step=acts.at(-1)
 const name=x=>({start:'Start',help:'Ask for help',enter:'Enter comparison',resume:'Resume',decline:'Decline',continue:'Continue'})[x.decision]
 $('more').disabled=actNo===course.length;$('less').disabled=actNo===1
 $('trail').innerHTML='<b>A · fixed Reference Arc</b><p>14–25 “A precedes B” → 28–38 “C follows B” · 39 marks in all. The two B endings are separate.</p><b>B · '+$('route').selectedOptions[0].text+' · '+actNo+' of '+course.length+' acts</b><ol>'+
 acts.map(x=>'<li>'+name(x)+' · '+x.mark+' · '+x.mark_identity+' · '+(x.visit?'visit':'decision only')+(x.resumed_at?' · resumed at '+x.resumed_at:'')+'</li>').join('')+'</ol>'
 $('story').innerHTML='<b>Predecessor '+(step.predecessor??'none')+' → act '+step.order+'</b> · '+acts.filter(x=>x.visit).length+(acts.filter(x=>x.visit).length===1?' visit.':' visits.')+
 '<p>'+(actNo===1?'The paths share this start.':route==='direct'?'Act 2 goes straight to 28. There is no record of a decline.':'First difference at act 2. Ask at 14 instead of continuing to 28.')+
 (route==='revisit'&&actNo>=4?' Act 4 asks again by a fresh election.':'')+'</p>Every complete example ends at 28. The separate 0.559016994 EX-TENT detour with zero endpoint separation measures no Student’s route.'
}
function refreshCard(message,refused=false){
 tabs.forEach((t,i)=>{t.setAttribute('aria-pressed',String(i===page));$('tab'+i).hidden=i!==page})
 $('still').textContent='Station '+k+' · '+names[look]+' '+(look+1)+' · '+(held?'original B held':'released')+' · Bar '+bar+' · no TURN'
 $('cardTitle').textContent='Card 2 · '+side+' · Cross'
 ;[drawPurchase,drawCell,drawCoil,drawPath][page]()
 describe(message||['Keep B. Compare A. Turn the Card without changing the view behind it.','Test a face. A geometric return is available wherever the opposite is filed.','Move one step. Watch the sample wrap and keep the winding count.','Start together. Follow the acts one at a time, then compare endings.'][page],refused)
}
tabs.forEach((t,i)=>t.onclick=()=>{page=i;refreshCard()})
;['openMotor','openCell','openHelix','openRoute'].forEach((id,i)=>$(id).onclick=()=>{
 entryFocus=$(id);entryY=scrollY;page=i;side=$('chart').value
 panel.showModal();refreshCard();$('leaveCard').focus({preventScroll:true})
})
panel.onclose=()=>{entryFocus.focus({preventScroll:true});window.scrollTo({top:entryY,behavior:'instant'})}
$('leaveCard').onclick=$('returnCard').onclick=()=>panel.close()
$('counter').onclick=()=>{const target=fixedCard().card.returnTo;side=side==='B'?'A':'B'
 if(fixedCard().card.id!==target)throw Error('Card source mismatch')
 refreshCard('Returned by '+target+'. The election is unchanged.')}
$('wrong').onclick=()=>describe(held?'Wrong Bar. '+n(len(sub(M.gold,M.blue)),9)+' EX-TENT from the original. Kept B.':'Cross released. No live mate.',true)
$('stale').onclick=()=>describe('Expired occasion. Even the same geometry needs fresh authority.',true)
$('faceChoice').onchange=()=>{faceID=faceKeys[+$('faceChoice').value];refreshCard()}
$('opposite').onclick=()=>{
 const other=M.faces[faceID].opposite
 if(!other)return describe('Outside boundary. No opposite filed. Kept '+faceID+'.',true)
 faceID=other;refreshCard('Crossed to '+faceID+'. Same origin, reversed V and normal. Other side reverses the passage.')
}
$('linkLetter').onclick=()=>describe('No mark-to-face appointment. Letter, office, seam, Stitch, Ribbon, Toe and receiver remain open.',true)
for(const [id,f] of Object.entries({cwBack:i=>i-1,cwNext:i=>i+1,cwWrap:()=>7,cwReturn:()=>0})){
 $(id).onclick=()=>{stepNo=f(stepNo);refreshCard(stepNo===8?'Sample 96. One winding complete. The new position is one pitch above the start.':'Step '+stepNo+' · prepared winding. No mounted transfer.')}
}
$('transfer').onclick=()=>describe('No common signed FIVE, installed axis, phase, pitch, Gauge and finite receiver. The two readings stay separate.',true)
$('route').onchange=()=>{actNo=1;refreshCard()}
$('less').onclick=()=>{actNo--;refreshCard('Prior act in this example. No new visit.')}
$('more').onclick=()=>{actNo++;refreshCard('One more act in this example.')}
$('finish').onclick=()=>{actNo=M.paths[$('route').value].length;refreshCard('Same second mark. Compare the preceding decisions.')}
$('duplicate').onclick=()=>describe('Already read. The same input cannot add a visit.',true)
$('archived').onclick=()=>describe('Garden Notes lacks the joined section and verified Hailing. No offer.',true)
$('teacher').onclick=()=>describe('No separately elected result. A receives no private path.',true)
function resetComparisons(){
 stepNo=0;actNo=1;faceID=faceKeys[0];$('faceChoice').value='0';$('route').value='direct'
}
$('recordOne').onclick=()=>{
 if(lost()||!held||$('fault').value!=='ok'){$('recordResult').textContent='Refused. A current observation and held Cross are required.';return}
 if(receipt){$('recordResult').textContent='Already recorded once. '+receipt;return}
 receipt='One local example · reach '+now[2]+' mm · Station '+k+' · look '+(look+1)+'. No lesson visit.'
 $('recordResult').textContent=receipt
}

render()
</script>
</html>
````
