// Run with Node 22+ from repository root, with both named Git objects available.
import {execFileSync} from 'node:child_process'
import {writeFileSync} from 'node:fs'
import assert from 'node:assert/strict'
import {runInNewContext} from 'node:vm'
const native='161fc1ba5b164e5d2e5464a97fbd65eea2c830d5', inherited='dd101f589b49c590f41dc4294698721289bfe82f'
const read=(path,rev=native)=>execFileSync('git',['show',rev+':'+path],{encoding:'utf8',maxBuffer:32e6})
const json=(...args)=>JSON.parse(read(...args))
const atlas='docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/'
const prior=json(atlas+'seated-xxv.json',inherited), fold=json(atlas+'fold-xxv.json',inherited)
const base='priv/grounding/twentieth/'
const law=json(base+'lawful-relationings.json'), wedge=json(base+'continuing-relationings.json').wedging
const [G,H]=json('docs/architecture/inspectioning/machine-atlas/source-world.json').fixed.post
const Z=json('docs/architecture/constitutional-invariants/eighth-geometry-expectations.json').frameAuthority.HEREFloor
const closure=json('priv/grounding/twenty-fifth/closing-framing.json')
const add=(a,b)=>a.map((x,i)=>x+b[i]), mul=(a,k)=>a.map(x=>x*k), sub=(a,b)=>add(a,mul(b,-1))
const dot=(a,b)=>a.reduce((s,x,i)=>s+x*b[i],0), norm=a=>Math.hypot(...a)
const eq=(a,b)=>assert.ok(norm(sub(a,b))<1e-9,JSON.stringify({a,b}))
const cross=([a,b,c],[x,y,z])=>[b*z-c*y,c*x-a*z,a*y-b*x]
const columns=(basis,v)=>basis.reduce((p,b,i)=>add(p,mul(b,v[i])),[0,0,0])
const chart=p=>add(law.chart.table,columns(law.chart.basis,sub(p,law.chart.native)))
const P=law.pivot,F=[P[0],0,P[2]],O=law.seat,S=wedge.eye,W=wedge.center
const M=json(base+'twentieth-c-relationings.json').seam.halfSections[0].path[0]
eq(M,W)
const C=add(M,[0,-2,0]), tc=-C[1]/(P[1]-C[1]), Y=add(C,mul(sub(P,C),tc))
assert.ok(tc<0); eq([Y[1]],[0])
eq(G,law.groundward); eq(S,prior.SW.start); eq(W,prior.SW.end); eq(P,prior.body.Pitton.A)
const rise=sub(closure.closure.ceiling,closure.closure.floor), T=add(Z,rise)
eq(rise,sub(H,G)); assert.equal(closure.actualAcquired,false)
const D=sub(P,W), t=-W[1]/D[1], X=add(W,mul(D,t))
assert.ok(t>1); eq([X[1]],[0]); assert.ok(norm(sub(X,G))>1)
const corners=p=>[[-3,0,3],[3,0,3],[3,0,-3],[-3,0,-3]].map(v=>add(p,v))
const floor=corners(Z), ceiling=corners(T).reverse()
const js=read('assets/js/at-rest-recursive.js')
// Execute the pinned native corner-pairing loop with a stroke collector, no renderer.
const start=js.indexOf('for (const [index, point] of floor[chart].corners.entries())')
const stop=js.indexOf('this.group.add(marker(floor[chart].center',start)
assert.ok(start>0 && stop>start)
function pairs(f,c){
  const result=[]
  runInNewContext(js.slice(start,stop),{floor:{a:{corners:f}},closure:{a:{corners:c}},chart:'a',
    group:{add:p=>result.push(Array.from(p))},stroke:p=>p,color:{},comparison:{}},{timeout:500})
  assert.equal(result.length,4)
  return result
}
for(const map of [p=>p,chart]){
  const f=floor.map(map),c=ceiling.map(map),expected=sub(map(T),map(Z))
  pairs(f,c).forEach(([a,b])=>eq(sub(b,a),expected))
  assert.ok(pairs(f,[...c].reverse()).every(([a,b])=>norm(sub(sub(b,a),expected))>5))
}
function incidence(q,a,b){
  const u=sub(q[1],q[0]),v=sub(q[3],q[0]),n=cross(u,v),d=sub(b,a)
  assert.ok(Math.abs(dot(n,d))>1e-10 && Math.abs(dot(u,v))<1e-8)
  const k=dot(n,sub(q[0],a))/dot(n,d),hit=add(a,mul(d,k))
  const uv=[u,v].map(e=>dot(sub(hit,q[0]),e)/dot(e,e))
  return {k,hit,uv,inside:uv.every(x=>x>1e-9&&x<1-1e-9),forward:k>=-1e-9}
}
const field=law.squares.find(q=>q.id==='field-side'), Q=field.boundary[2]
eq(chart(fold.native.next[2]),Q); eq([norm(sub(Q,S))],[fold.straight.total])
const [[l,lo,n],[r,hi,f]]=json('docs/architecture/inspectioning/machine-atlas/source-world.json').stock['cb:monitor'].bounds
const monitor=[n,f].map(z=>[[l,lo,z],[r,lo,z],[r,hi,z],[l,hi,z]])
const points={Z,T,G,H,O,P,F,S,W,C,X,Y,Q}, owners={}
for(const id of ['alpha','beta']){
  const o=prior.owners[id], {basis,scale,seat}=o
  assert.equal(o.source.holding,id); assert.notEqual(o.receiver.holding,id)
  const room=p=>add(seat,mul(columns(basis,sub(p,S)),scale))
  const back=p=>add(S,basis.map(b=>dot(sub(p,seat),b)/scale))
  eq(room(W),o.W)
  const local=Object.fromEntries(Object.entries(points).map(([key,p])=>[key,room(p)]))
  for(const [key,p] of Object.entries(local))eq(back(p),points[key])
  const edges=pairs(floor.map(room),ceiling.map(room))
  edges.forEach(([a,b])=>eq(sub(b,a),sub(local.T,local.Z)))
  const squares={}
  for(const {id:name,boundary,sourceBoundary} of law.squares){
    const q=boundary.slice(0,4).map(room)
    const out=incidence(q,local.S,local.W), inverse=incidence(q,local.W,local.S)
    eq(out.hit,inverse.hit); eq([out.k+inverse.k],[1])
    squares[name]={out,inverse,source:sourceBoundary?incidence(sourceBoundary.map(room),local.S,local.W):undefined}
  }
  assert.ok(!squares['grounded-HERE'].out.forward && !squares['grounded-HERE'].out.inside)
  assert.ok(squares['monitor-FOUR-projected-HERE'].out.inside)
  const trials=[['W','P'],['C','P'],['P','C'],['P','F']].map(([a,b])=>incidence(floor.map(room),local[a],local[b]))
  assert.deepEqual(trials.map(q=>[q.forward,q.inside]),[[true,false],[false,true],[true,true],[true,true]])
  eq(trials[0].hit,local.X); eq(trials[2].hit,local.Y)
  const glass=monitor.map(face=>[local.C,local.W].map(p=>incidence(face.map(room),local.S,p)))
  for(const [center,rim] of glass) assert.ok(!center.inside && rim.inside)
  const side=squares['field-side']
  assert.ok(side.source.inside && side.source.k>1 && !side.out.inside && side.out.k<0)
  const returns=[['W','P','X'],['P','C','Y'],['P','F'],['S','O','G'],['T','Z'],['S','W','Q']].map(keys=>{
    const deltas=keys.slice(1).map((k,i)=>sub(local[k],local[keys[i]]))
    const reverse=[...deltas].reverse().map(d=>mul(d,-1))
    eq(reverse.reduce(add,local[keys.at(-1)]),local[keys[0]])
    return {keys,deltas,reverse}
  })
  owners[id]={receiver:o.receiver.holding,scale,basis,local,edges,squares,glass,trials,returns,
    postToTrial:sub(local.X,local.G),directExcess:norm(sub(local.Q,local.S))-6*scale}
}
const record={native,inherited,points,t,tc,offsets:{zeroToPost:sub(G,Z),postToFoot:sub(F,G),footToTrial:sub(X,F)},
  floor,ceiling,chartB:floor.map(chart),owners}
const save=(ext,data)=>writeFileSync(new URL('ground-xxvi.'+ext,import.meta.url),data+'\n')
save('json',JSON.stringify(record,null,2))
console.log(record.offsets,owners.alpha.postToTrial,owners.beta.postToTrial)

// Orthographic views of owner-local metre coordinates. One scale per owner.
let svg='<svg xmlns="http://www.w3.org/2000/svg" width="1480" height="900" viewBox="0 0 1480 900"><rect width="1480" height="900" fill="#101d2c"/><g font-family="system-ui,sans-serif" fill="#ecf5ff">'
const label=(x,y,s,size=16,color='#ecf5ff')=>{svg+='<text x="'+x+'" y="'+y+'" font-size="'+size+'" fill="'+color+'">'+s+'</text>'}
const ice='#8cdfea',amber='#ffb562',mint='#80dfb4',blue='#597995'
label(32,45,'XXVI    /    Groundward intersections',29)
label(32,78,'W → P → X    issued cross',17,amber)
label(347,78,'P → C → Y    reliable center',17,mint)
label(673,78,'G → H    fixed Post',17,ice)
label(939,78,'Z → T    room axis and SIX frame',17,'#adbed4')
const views=[['PLAN    +x →   +z ↑',([x,y,z])=>[x,z]],['ELEVATION    +x →   +y ↑',([x,y])=>[x,y]],
  ['TRANSVERSE    +z →   +y ↑',([x,y,z])=>[z,y]],['OBLIQUE    x − z  /  up',([x,y,z])=>[(x-z)/Math.sqrt(2),(2*y-x-z)/Math.sqrt(6)]]]
for(const [j,id] of ['alpha','beta'].entries()){
  const {local:v,edges,scale,receiver}=owners[id], y=113+370*j
  label(32,y+10,id+' → '+receiver+'    /    '+scale+' m per EX-TENT     •     G = ('+v.G.map(x=>x.toFixed(4)).join(', ')+') m',18)
  for(const [i,[title,project]] of views.entries()){
    const x=30+360*i
    svg+='<rect x="'+x+'" y="'+(y+26)+'" width="343" height="303" rx="8" fill="#16293d"/>'
    label(x+14,y+52,title,14)
    const xy=p=>project(sub(p,mul(add(v.Z,v.T),.5))).map((q,k)=>(k?y+190:x+171)+(k?-1:1)*q*24/scale)
    function path(ps,color,width=1,dash='none'){
      svg+='<polyline points="'+ps.map(p=>xy(p).map(q=>q.toFixed(2)).join(',')).join(' ')+'" stroke="'+color+'" stroke-width="'+width+'" fill="none" stroke-dasharray="'+dash+'"/>'
    }
    for(const k of [0,1])path([...edges,edges[0]].map(e=>e[k]),blue,1.5)
    edges.forEach(e=>path(e,blue,1,'3 5'))
    path([v.Z,v.T],'#adbed4',1.5,'4 4');path([v.G,v.H],ice,2)
    path([v.P,v.F],ice,1,'3 3');path([v.S,v.W],'#d9dfea',1,'2 3')
    path([v.W,v.X],amber,2.5);path([v.P,v.Y],mint,2.5)
    for(const [k,color] of [['G',ice],['H',ice],['W',amber],['P',amber],['X',amber],['C',mint],['Y',mint]]){
      const [u,w]=xy(v[k])
      svg+='<circle cx="'+u+'" cy="'+w+'" r="3.6" fill="'+color+'"/>'
      if(i===3 && ['X','Y','W','H'].includes(k))label(u+6,w-6,k,14,color)
    }
  }
}
label(32,868,'Synthetic rooms   /   Dashed edges show reference geometry. X exceeds the floor by 0.015385 EX-TENTS. No mounted passage inferred.',17)
save('svg',svg+'</g></svg>')
