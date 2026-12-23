import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {writeFileSync} from "node:fs"

const original="d3b0aa1dc3fa2f39ea7565604975ea3d63fc1f93"
const file="docs/engineering/hardening-appliance-hallway/earline-head-cr158-every-plane.json"
const executable=process.argv[2]
const output=process.argv[3]
assert.match(executable,/^[0-9a-f]{40}$/)
assert.ok(output)
const git=(...args)=>execFileSync("git",args,{encoding:"utf8",stdio:["ignore","pipe","pipe"],maxBuffer:8e6}).trim()
const read=(rev,path)=>JSON.parse(git("show",`${rev}:${path}`))
const stock=read(executable,"priv/grounding/twentieth/lawful-relationings.json")
const inventory=read(original,file)
const files=git("ls-tree","-r","--name-only",executable).split("\n")
const byName=new Map()
for(const path of files) {
  const base=path.split("/").at(-1)
  byName.set(base,[...(byName.get(base)??[]),path])
}

function resolve(source) {
  const [raw, pointer]=source.split("#")
  const module=raw.match(/^([A-Z][A-Z0-9a-z]+)(?:\.|\b)/)?.[1]
  if(!raw.endsWith(".json")) {
    const file=module?.replace(/([a-z0-9])([A-Z])/g,"$1_$2").toLowerCase()+".ex"
    const candidates=(byName.get(file)??[]).filter(path=>path.startsWith("lib/"))
    if(candidates.length!==1) {
      return {state:"historical source needs exact current producer address"}
    }
    const [producer]=candidates
    return {state:"producer file located; runtime operand requires occurrence read",producer}
  }

  const candidates=files.filter(path=>path===raw || path.endsWith("/"+raw))
  if(candidates.length!==1) return {state:"JSON source path unresolved", candidates}
  const [path]=candidates
  const datum=read(executable,path)
  let resolvedPointer=pointer
  let value=pointer?.split("/").slice(1).reduce((node,key)=>node?.[key.replaceAll("~1","/").replaceAll("~0","~")],datum)??(pointer ? undefined : datum)
  if(value===undefined && pointer?.startsWith("/planes/") && Array.isArray(datum.planes)) {
    const id=pointer.split("/").at(-1)
    const index=datum.planes.findIndex(row=>row.id===id)
    if(index>=0) {
      value=datum.planes[index]
      resolvedPointer=`/planes/${index}`
    }
  }
  if(value===undefined) return {state:"current JSON pointer unresolved",path,pointer}
  return {state:"current JSON pointer resolved",path,pointer:resolvedPointer,value}
}

const dot=(a,b)=>a.reduce((sum,v,i)=>sum+v*b[i],0)
const sub=(a,b)=>a.map((v,i)=>v-b[i])
const norm=a=>Math.hypot(...a)
const cross=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]]
const chart=stock.chart
const vector=p=>chart.table.map((_,i)=>chart.basis.reduce((sum,axis,j)=>sum+axis[i]*p[j],0))
const point=p=>vector(sub(p,chart.native)).map((v,i)=>v+chart.table[i])
const inverse=p=>chart.basis.map((axis,i)=>chart.native[i]+dot(axis,sub(p,chart.table)))

function audit(record) {
  if(!record.A||!record.B) return null
  const {A,B}=record
  assert.equal((A.ordered_corners??[]).length,(B.ordered_corners??[]).length)
  const pointPairs=[[A.origin,B.origin],...(A.ordered_corners??[]).map((p,i)=>[p,B.ordered_corners[i]])]
  const directionPairs=A.axes.map((axis,i)=>[axis,B.axes[i]])
  const transport=Math.max(...pointPairs.map(([a,b])=>norm(sub(point(a),b))),
    ...directionPairs.map(([a,b])=>norm(sub(vector(a),b))))
  const inverseResidual=Math.max(...pointPairs.map(([a,b])=>norm(sub(inverse(b),a))))
  const handA=dot(cross(A.axes[0],A.axes[1]),A.axes[2])
  const handB=dot(cross(B.axes[0],B.axes[1]),B.axes[2])
  return {A,B,handA,handB,transport,inverse:inverseResidual,
    reciprocal_within_1e_8:transport<1e-8&&inverseResidual<1e-8}
}

const planes={}
for(const [name,record] of Object.entries(inventory.planes)) {
  const {value,...locator}=resolve(record.source)
  const signed=audit(record)
  let direct_frame_check
  const basis=value?.basis ?? (value?.u&&value?.v&&value?.normal ? [value.u,value.v,value.normal] : null)
  if(value?.center && basis && signed && basis.length===3) {
    direct_frame_check={
      origin_residual:norm(sub(signed.A.origin,value.center)),
      axis_residual:Math.max(...basis.map((axis,i)=>norm(sub(axis,signed.A.axes[i]))))
    }
  }

  planes[name]={
    source:record.source,
    inventory_revision:record.revision,
    units:record.units,
    inherited_status:record.status,
    current_locator:locator,
    signed,
    ...(direct_frame_check?{direct_frame_check}:{}),
    finite_limits:record.finite_limits??null,
    entering:record.entering??null,
    receiving:record.receiving??null,
    first_missing_fact:inventory.exceptions[name]?.field??null,
    next_required_furnishing:inventory.exceptions[name]?.smallest_measurement_or_election??null,
    office_disposition:signed ?
      "Signed inventory comparison. Use current owner and native consumer before assigning an operative office." :
      "Held entry. Recover its source geometry and same-occurrence binding before assigning an office.",
    registered_body_transform:record.body_transform??null
  }
}
const rows=Object.values(planes)
assert.equal(rows.length,103)
assert.equal(rows.filter(x=>x.signed).length,94)
assert.equal(Object.keys(inventory.exceptions).length,13)
writeFileSync(output,JSON.stringify({
  executable,inventory:{commit:original,path:file},units:"EX-TENTS",
  counts:{entries:rows.length,signed:94,held:9,exceptions:13,
    reciprocal:rows.filter(x=>x.signed?.reciprocal_within_1e_8).length,
    locators:Object.fromEntries([...new Set(rows.map(x=>x.current_locator.state))].map(state=>
      [state,rows.filter(x=>x.current_locator.state===state).length]))},
  planes,exceptions:inventory.exceptions
},null,2)+"\n")
