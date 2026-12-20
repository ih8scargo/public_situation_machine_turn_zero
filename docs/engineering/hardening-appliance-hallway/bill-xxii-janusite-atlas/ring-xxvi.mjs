// Standalone CR-123 witness. No network, Motor connection, persistence or device output.
function decoder(D) {
  const keys=Object.keys(D.rooms)
  const initial=owner=>({owner,i:1,bearing:0,focus:false,probe:false,parked:true})
  let state=initial(keys[0]), held=null
  const same=(a,b)=>JSON.stringify(a)===JSON.stringify(b)
  function ticket(s) {
    const r=D.rooms[s.owner], row=D.rows[s.i]
    return {owner:s.owner,source:r.phase,receiver:r.receiver,TERM:null,pocket:null,
      id:row.id,point:s.probe?D.probe.point:row.center,view:s.bearing,focus:s.focus}
  }
  function move(action,arg) {
    switch(action){
      case 'owner': if(!keys.includes(arg))return false
        state=initial(arg); break
      case 'dial': if(state.parked||!Number.isInteger(arg)||arg<0||arg>7)return false
        state.i=arg;state.probe=false;break
      case 'probe': if(state.parked||state.i!==1)return false
        state.probe=!state.probe;break
      case 'bearing': if(!Number.isInteger(arg)||arg<0||arg>5)return false
        state.bearing=arg;break
      case 'focus': state.focus=!state.focus;break
      case 'park': state.parked=!state.parked;break
      case 'keep': held=structuredClone({state,ticket:ticket(state)});break
      case 'decline': held=null;state=initial(state.owner);break
      case 'return':
        if(!held||state.owner!==held.state.owner||!same(ticket(held.state),held.ticket))return false
        state={...held.state};break
      default:return false
    }
    return true
  }
  // Only a mock committed response can exercise the feedback path.
  // Expected occurrence comes from the fixture, never the response or current view.
  function observer(expected,announce){
    const issued=structuredClone(expected)
    let consumed=false
    return reply=>{
      if(consumed||!reply||reply.kind!=='mockCommit'||reply.pending!==false||
         reply.replayed!==false||reply.locked!==true||reply.elected!==true||
         reply.paired!==true||reply.authorized!==true||!reply.identity||
         reply.after!==issued.before+1||reply.cob!==D.cob.registeredAddress||
         !same(reply.occurrence,issued)||reply.identity!==issued.acquisition)return false
      consumed=true
      announce('PRETEND · Click once · COB RE-STANDING '+issued.before+' → '+reply.after+' · no acquisition')
      return true
    }
  }
  function fixture(owner){
    const r=D.rooms[owner]
    return {owner,holding:r.phase.holding,file:r.phase.file,revision:r.phase.authored_revision,
      road:r.phase.road_revision,receiver:r.receiver,scope:'fixture',sequence:17,standingRevision:23,
      before:r.phase.turn,term:'fixture only',acquisition:'trial-'+owner+'-17'}
  }
  const mock=e=>({kind:'mockCommit',occurrence:e,after:e.before+1,identity:e.acquisition,
    locked:true,elected:true,paired:true,authorized:true,replayed:false,pending:false,cob:D.cob.registeredAddress})
  const ink='#16394a',teal='#007565',red='#bd4026',gold='#965914',blue='#245caa',gray='#73848b'
  const add=(a,b)=>a.map((q,i)=>q+b[i]),sub=(a,b)=>a.map((q,i)=>q-b[i])
  const mul=(a,k)=>a.map(q=>q*k),dot=(a,b)=>a.reduce((s,q,i)=>s+q*b[i],0)
  const unit=a=>mul(a,1/Math.hypot(...a))
  const cross=([x,y,z],[a,b,c])=>[y*c-z*b,z*a-x*c,x*b-y*a]
  const fmt=q=>q.toFixed(4),vec=q=>q.map(fmt).join('  ')
  const views=['HERE','OVER ACROSS','UP FROM BELOW','NINTH','TOWARD','THROUGH']
  function plate(s=state) {
    const row=D.rows[s.i],room=D.rooms[s.owner],f=D.faces
    const target=s.probe?D.probe.point:row.center
    const cuts=s.probe?D.probe.tests:row.tests
    const glass=s.probe?room.probe:room.rows[s.i].glass
    const hit=cuts.FOUR
    let out='<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 380 2590" width="380" height="2590" role="img" aria-label="Gallery course and finite receivers"><rect width="380" height="2590" fill="#fffdf6"/>'
    function label(x,y,str,color=ink,size=15,bold=false){
      out+='<text x="'+x+'" y="'+y+'" fill="'+color+'" font-family="DejaVu Sans,sans-serif" font-weight="'+(bold?700:400)+'" font-size="'+size+'">'+str+'</text>'
    }
    function path(q,color,w=1.5,dash='',fill='none'){
      out+='<polyline points="'+q.map(a=>a.map(fmt).join(',')).join(' ')+'" fill="'+fill+'" stroke="'+color+'" stroke-width="'+w+'" stroke-linejoin="round" stroke-dasharray="'+(dash||'none')+'"/>'
    }
    function point([x,y],color,r=4){
      out+='<circle cx="'+x+'" cy="'+y+'" r="'+r+'" fill="'+color+'" stroke="white"/>'
    }
    const close=q=>[...q,q[0]]
    const rule=y=>path([[14,y],[366,y]],'#ccd5d4')
    label(14,26,'XXXVI    /    GALLERY     •     '+s.owner.toUpperCase(),teal,15,true)
    label(14,57,row.id+'   '+(s.probe?'upper probe':'center'),ink,23,true)
    label(14,81,views[s.bearing]+'   /   '+(s.focus?'joint':'whole')+'   •   '+(s.parked?'parked':'dial open'))
    const Y=[0,1,0],Z=[0,0,1],X=[1,0,0]
    const directions=[[.6,-.44,1],[-.6,-.44,-1],Y,sub(D.G,D.N),sub(target,D.S),sub(target,D.N)]
    const n=unit(directions[s.bearing]),u=s.bearing===2?X:unit(cross(Y,n)),v=cross(n,u)
    const lines=[]
    const wire=(q,c,w=1,d='')=>lines.push([q,c,w,d])
    if(!s.focus){
      for(const k of ['Ground','HERE','THERE','CrossUp'])wire(close(f[k]),gray,1.3,'4 3')
      wire(D.roof.trial,blue,2,'6 3');wire(D.tube,teal,2)
      wire([D.P,D.F],red,3);wire([D.G,D.S],ink,2)
      wire([D.table,D.up],gold,3);wire([D.N,D.G],blue,1,'3 3')
      for(const q of D.cells)wire(close(q),gold)
      for(const r of D.rows)wire(close(r.opening),gray)
      wire(close(f.flat),blue,2)
    }
    for(const k of ['FOUR','Near','Cross','glass','monitor'])wire(close(f[k]),k==='FOUR'?ink:gray)
    wire(close(row.opening),gold,2)
    wire([D.S,target],red,2.5)
    wire([D.S,D.foot],teal,2)
    wire(D.projection,gold,2)
    if(s.bearing===5)wire([D.N,target],blue,2,'4 3')
    const raw=q=>[dot(q,u),-dot(q,v)],pts=lines.flatMap(a=>a[0]).map(raw)
    const bounds=[0,1].map(i=>[Math.min(...pts.map(q=>q[i])),Math.max(...pts.map(q=>q[i]))])
    const scale=Math.min(...bounds.map(([a,b])=>290/(b-a)))
    const project=q=>raw(q).map((a,i)=>[190,249][i]+scale*(a-(bounds[i][0]+bounds[i][1])/2))
    for(const [q,c,w,d] of lines)path(q.map(project),c,w,d)
    for(const [q,c] of [[target,gold],[D.S,red],[D.foot,teal],...(s.focus?[]:[[D.N,blue],[D.J,gold],[D.P,red]])])point(project(q),c)
    label(14,422,'Red  Eye → target     Green  normal',ink)
    label(14,444,'Blue  NINTH / roof     Gold  Opening',ink)
    rule(460)
    label(14,488,'01    Floor dial    /    +X right, +Z up',ink,16,true)
    const plan=([x,,z])=>[190+28*(x-3),652-28*(z+3)]
    path(close(f.Ground).map(plan),gray,1,'4 4')
    D.rows.forEach((q,i)=>{
      const a=plan(q.center),k=add([190,652],mul(sub(a,[190,652]),1.17))
      const color=i===s.i?red:q.tests.FOUR.state==='hit'?teal:gray
      path([plan(D.S),a],color,i===s.i?2.5:1)
      path(q.opening.slice(0,2).map(plan),color,5)
      label(k[0]-9,k[1]+5,q.id.slice(-2),color,15,true)
    })
    path([plan(f.FOUR[0]),plan(f.FOUR[1])],ink,3)
    point(plan(D.S),red);point(plan(D.F),ink)
    label(14,824,'Green  other hits    Red  dialed course')
    label(14,848,'Center yaw '+fmt(row.yaw)+'°    pitch '+fmt(row.pitch)+'°')
    rule(864)
    label(14,892,'02    At FOUR   /   X, Y',ink,17,true)
    const front=([x,y])=>[173+54*(x-3),1090-54*(y-.4)]
    for(const [k,c] of [['FOUR',ink],['Cross',blue],['monitor',gray],['glass',gold]]){
      path(close(f[k]).map(front),c,2,k==='Cross'?'5 3':'')
    }
    for(const i of [0,1,2]){
      const h=D.rows[i].tests.FOUR,a=front(h.point)
      point(a,i===0?red:teal,5)
      label(a[0]-9,a[1]+22,'0'+(i+1))
    }
    point(front(D.foot),ink);point(front(D.W),blue)
    if(hit.state==='hit'||s.i===0)point(front(hit.point),red,5)
    label(14,1224,'Black  FOUR    Blue  TWO    Gold  glass')
    label(14,1249,'FOUR   '+hit.state+'    t '+fmt(hit.t)+'   1−t '+fmt(hit.back),red,15,true)
    label(14,1273,'XYZ   '+vec(hit.point))
    label(14,1297,'Square   '+cuts.Near.state+'     Cross   '+cuts.Cross.state)
    label(14,1321,'Stock   '+cuts.monitor.state+'     Near pane   '+cuts.glass.state)
    label(14,1345,'Room glass   '+glass.state+'   (m)')
    label(14,1369,'Margins    '+vec(glass.margins))
    rule(1387)
    label(14,1415,'03    Seated section   /   metres',ink,17,true)
    const side=q=>[46+250*dot(sub(q,room.eye),room.basis[2]),1524-250*(q[1]-room.eye[1])]
    out+='<clipPath id="side"><rect y="1420" width="380" height="198"/></clipPath><g clip-path="url(#side)">'
    path(room.glass.map(side),gold,4)
    path([side(room.eye),side(glass.point)],red,2,'4 3')
    path([side(room.eye),side(room.foot)],teal,2)
    path([side(add(room.phone,[0,-.07,0])),side(add(room.phone,[0,.07,0]))],blue,4)
    for(const [q,c] of [[room.eye,red],[room.chair,ink],[room.lens,blue]])point(side(q),c)
    out+='</g>'
    label(14,1634,'Eye  red    Chair datum  black    Lens  blue')
    label(14,1658,'Dashed   signed glass-plane comparison')
    label(14,1682,'Eye minus Chair   '+fmt(room.eye[1]-room.chair[1])+' m')
    label(14,1712,'FOUR → 8 × 4    •    upper mount open',teal,15,true)
    label(14,1743,'PRETEND     /     no TURN or acquisition',red,15,true)
    rule(1762)
    label(14,1790,'04    Clasp   /   X, Y comparison',ink,17,true)
    const bar=([x,y])=>[183+40*(x-3),2022-40*(y-1.1)]
    for(const k of [0,5,10]){
      const p=D.fold[k]
      path(close(p.upperComparison).map(bar),k===5?ink:blue,1.8,k===5?'':'5 4')
      point(bar(p.grip),red)
    }
    label(14,1830,'−45°       0°       +45°',blue)
    label(14,2052,'Grips at −2, 0, +2 from working seam')
    label(14,2076,'Upper FOUR trial only   •   no latch fit')
    rule(2095)
    label(14,2125,'05    Weddinging   /   plan spans',ink,17,true)
    path([[55,2160],[325,2160],[325,2295],[55,2295],[55,2160]],blue,2,'6 4')
    label(124,2228,'8 × 4   upper',blue,17,true)
    label(95,2254,'World frame open',blue)
    label(14,2327,'Groundward FOUR in panel 01.')
    label(14,2351,'At least one offset ≥ 2. No assumed')
    label(14,2375,'bar shape or historical Ring likeness.')
    rule(2396)
    label(14,2426,'06    Same COB   /   PRETEND',ink,17,true)
    label(14,2455,D.cob.registeredAddress,teal)
    label(14,2482,'Clasp ready   →   no acquisition')
    label(14,2508,'LOCK alone   →   no advancement')
    label(14,2534,'Mock commit   →   one visual click')
    label(14,2560,'Replay   →   silent',red)
    return out+'</svg>'
  }
  return {move,plate,fixture,mock,observer,current:()=>structuredClone(state),read:()=>structuredClone(ticket(state)),views}
}
export {decoder}

function mount(D){
  const model=decoder(D)
  const get=id=>document.getElementById(id)
  const expected=model.fixture('alpha')
  const receive=model.observer(expected,str=>get('click').textContent=str)
  get('bearing').replaceChildren(...model.views.map((s,i)=>new Option(s,i)))
  function draw(message){
    const s=model.current()
    get('sheet').innerHTML=model.plate()
    get('owner').value=s.owner
    get('park').textContent=s.parked?'Open dial':'Park'
    get('probe').disabled=s.parked||s.i!==1
    get('probe').textContent=s.probe?'Use center':'Upper probe'
    get('bearing').value=s.bearing
    for(const b of document.querySelectorAll('[data-dial]')){
      b.disabled=s.parked
      b.setAttribute('aria-pressed',Number(b.dataset.dial)===s.i)
    }
    get('focus').textContent=s.focus?'Whole house':'Joint'
    get('result').textContent=message+' · '+D.rows[s.i].id+' · '+(s.probe?'probe':'center')+' · TURN '+model.read().source.turn
    get('record').textContent=JSON.stringify(model.read(),null,2)
  }
  function act(k,v){
    const ok=model.move(k,v)
    draw(!ok?'Return refused':({keep:'View saved',decline:'Selection cleared',return:'Restored'})[k]||'Regarding')
  }
  for(const b of document.querySelectorAll('[data-action]'))b.onclick=()=>act(b.dataset.action)
  for(const b of document.querySelectorAll('[data-dial]'))b.onclick=()=>act('dial',Number(b.dataset.dial))
  get('owner').onchange=e=>act('owner',e.target.value)
  get('bearing').onchange=e=>act('bearing',Number(e.target.value))
  // A fixed script plays only once. It provides no control over the Motor.
  get('demo').onclick=()=>{
    get('demo').disabled=true
    const response=model.mock(expected)
    receive({...response,pending:true})
    receive(response)
    receive(structuredClone(response))
    receive({...response,replayed:true})
  }
  draw('Parked')
}
if(typeof process!=='undefined'&&process.argv[1]?.endsWith('ring-xxvi.mjs')){
  const fs=await import('node:fs')
  const base=process.argv[1].slice(0,-4)
  const D=JSON.parse(fs.readFileSync(base+'.json'))
  fs.writeFileSync(base+'.svg',decoder(D).plate()+'\n')
  const page='<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Gallery • Bill XXVI</title>'+
  '<style>*{box-sizing:border-box}body{background:#e4edea;color:#16394a;margin:auto;max-width:940px;font:16px/1.45 system-ui}main{display:grid;grid-template-columns:1fr 1fr;gap:20px}section{padding:14px}h1{font-size:25px;line-height:1.15}h2{font-size:19px}button,select{font:inherit;color:inherit;border:1px solid #a3b9ba;border-radius:6px;background:white;min-height:44px;padding:5px 9px;margin:2px}button:disabled{opacity:.58}button[aria-pressed=true],#park{color:white;background:#006659}svg{display:block;width:100%;height:auto}pre{overflow-wrap:anywhere;white-space:pre-wrap;font-size:14px}summary{cursor:pointer;padding:12px 0}#result,#click{color:#8b331f;font-weight:bold}#sheet{background:#fffdf6}#dial{display:grid;grid-template-columns:repeat(4,1fr)}@media(max-width:710px){main{display:flex;flex-direction:column;gap:0}h1{margin:4px 0 10px}section{padding:10px}}</style>'+
  '<main><section><h1>Gallery decoder ring</h1><label>Room <select id="owner"><option>alpha</option><option>beta</option></select></label> <button id="park" data-action="park"></button>'+
  '<div id="dial">'+D.rows.map((r,i)=>'<button data-dial="'+i+'">'+r.id.slice(-2)+'</button>').join('')+'</div>'+
  '<label>View <select id="bearing"></select></label><button data-action="focus" id="focus"></button><button data-action="probe" id="probe"></button><br>'+
  '<button data-action="keep">Keep view</button><button data-action="return">Return</button><button data-action="decline">Decline</button>'+
  '<div id="result" role="status"></div><details><summary>Holding, File and point</summary><pre id="record"></pre></details>'+
  '<details><summary>How to read the drawings</summary>Open the dial. Compare 02 and 01. Try the upper probe on 02. Park freezes the dial while bearings stay free. Keep view remembers a local comparison. Decline clears it. Return refuses a different Holding. Views are parallel drawings along the indicated directions. TOWARD follows the Eye and THROUGH follows the NINTH reference. Square is the composition square at Z −2.5. Near pane is c-pane-near at Z −1.034. Neither assigns a physical Door. NINTH is a view from the Flat toward G. No TURN or file change.</details>'+
  '<details><summary>PRETEND • readout test</summary>Separate alpha fixture. A prepared clasp stays silent. A mock success, duplicate and replay yield one visual detent for the same COB. No sound, hardware or real advancement.<br><button id="demo">Play mock comparison</button><div role="status" id="click"></div></details></section>'+
  '<div id="sheet"></div></main><script>'+decoder.toString()+';'+mount.toString()+';mount('+JSON.stringify(D).replaceAll('<','\\u003c')+')</script></html>'
  fs.writeFileSync(base+'.html',page)
}
