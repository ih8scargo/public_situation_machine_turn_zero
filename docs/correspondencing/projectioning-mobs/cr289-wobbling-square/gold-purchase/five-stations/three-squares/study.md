# What did I move? · Three Squares

Save the block as **Three-Squares.html** and open it in a browser. No camera, network or server needed. [Worked Return](return.md).

````html
<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Where is my point? · Three Squares</title>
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
</style>
<main>
<header><span>Projectioning &nbsp; / &nbsp; Door ONE &nbsp; / &nbsp; Pocketing ONE</span><span>PRETEND · TURN ZERO</span></header>
<h1 id="headline"></h1>
<p id="intro"></p><div class="row"><button onclick="document.getElementById('observe').scrollIntoView()">Go to the three Squares ↓</button><button onclick="document.getElementById('pixels').open=true;document.getElementById('pixels').scrollIntoView()">Compare the .010 tips ↓</button></div>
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
<div id="sense" role="status" aria-live="polite" aria-atomic="true"></div>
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
<footer>CR-290 · AT REST YELLOW · Documentary example · geometry from 80cd9c28 and the local grip of 49fa7bc5. No camera, stored personal data, live LOCK, mounted transfer or material TURN. Reload restarts the example.</footer>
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
let k=24,look=0,rev=false,bar='trial',held=true,prior='center',mode='pair',bad=false,checked=false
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
 readings(D.rows[k-24]);displayObs()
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
 k=24;look=0;rev=false;bar=prior='center';mode='pair';bad=checked=false
 $('pitch').value='0';initObs();$('find').textContent='Find Cross';$('refusal').textContent=''
 render('Flat, Bar at CENTER, zero slide. Both prepared HALFs remain.')
}
$('home').onclick=home
$('release').onclick=()=>{held=checked=false;mode='pair';$('find').textContent='Find Cross';render('Only Restart example makes a fresh example.');$('refusal').textContent='Cross released. BACK HERE does not restore it.'}
$('restart').onclick=()=>{held=true;home()}
$('land').onclick=()=>{$('refusal').textContent='Refused at 27 → 28. Missing mounted receiver, same-occurrence support and eligible LOCK. No step spent.';render($('refusal').textContent)}
tipMap()
addEventListener('resize',()=>{if($('view').firstChild){$('view').innerHTML=plate($('view').clientWidth<715);displayObs()}})
render()
</script>
</html>
````
