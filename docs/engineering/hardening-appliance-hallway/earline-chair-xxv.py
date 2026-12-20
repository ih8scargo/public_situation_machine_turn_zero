"""Run on 3ec878c9 with MIX_ENV=test and compiled dependencies. No source edits."""
import hashlib
from pathlib import Path
import subprocess
import tempfile

def run(*args):
    return subprocess.check_output(args)

def native(expr):
    return run("mix","run","--no-start","--no-compile","-e",
        "alias PublicSituationMachineTurnZero.Architecture.MorphologicalInspectioning, as: M; "+expr).decode().strip()

old="3927755744f9574b15c63ba0509185af26919314"
change="26f844d81b1b1920e1707c1a72a438ec1956bb11"
current="3ec878c980960026b01c45b19451530493448bb3"
assert run("git","rev-parse","HEAD").decode().strip()==current
paths=sorted(native('Enum.each(M.source_expectations(),fn {p,_}->IO.puts(p) end)').splitlines())
assert len(paths)==7
def read(ref,p):
    return run("git","show",ref+":"+p)
def digest(b):
    return hashlib.sha256(b).hexdigest()

with tempfile.TemporaryDirectory() as root:
    changed=[]
    for path in paths:
        prior=read(old,path)
        now=read(current,path)
        assert prior==read(change+"^",path)
        assert now==read(change,path)==Path(path).read_bytes()
        if prior!=now:
            changed.append(path)
        print(path,digest(prior),digest(now))
        dest=Path(root,path)
        dest.parent.mkdir(exist_ok=True,parents=True)
        dest.write_bytes(prior)
    assert len(changed)==2
    for mask in range(4):
        for i,p in enumerate(changed):
            Path(root,p).write_bytes(read(current if mask & (1<<i) else old,p))
        result=native(f'IO.puts(M.complete?(M.inspect_morphologies("{root}")))')
        print(mask,result)
        assert result==("true" if mask==0 else "false")

# Compare the separate Gobbs interim page functions without altering either checkout.
patch="bdb464b83545fe9e20c09d688ef99bc52a096df8"
with tempfile.TemporaryDirectory() as root:
    module=Path(root,"wall.mjs")
    module.write_bytes(read(patch,"assets/js/at-rest-wall.js"))
    script=Path(root,"compare.mjs")
    script.write_text("""
import assert from "node:assert/strict"
import {registerRoom,incidence} from "./wall.mjs"
for(const [unit,s,t,C,k] of [["ft",1,.37,[2,1,4],0],["m",.5,-.71,[-3,.5,2],.85]]){
  const X=[Math.cos(t),0,-Math.sin(t)], Z=[Math.sin(t),0,Math.cos(t)]
  const move=(u,v)=>C.map((c,i)=>c+s*(u*X[i]+v*Z[i]))
  const data={chair:String(C),normal:"0 1 0",offset:"0 0 0",x:String(X),y:"0 1 0",
    right:String(X),up:"0 1 0",glass:String(move(k,1.8)),six:String(s*6),unit,
    width:String(1.2*s),height:String(1.2*s)}
  const r=registerRoom(data,[3,1,-3])
  assert.equal(r.inside,k===0)
  assert.ok(Math.abs(r.distance+1.8*s)<1e-9)
  assert.ok(Math.hypot(...r.foot.map((p,i)=>p-move(0,1.8)[i]))<1e-9)
  assert.throws(()=>registerRoom({...data,right:"0 1 0"},[3,1,-3]))
  const eye=r.room([3,1.63,-3])
  let n=0
  for(let i=0;i<=16;i++) for(let j=0;j<=16;j++){
    const q=r.room([1+i/4,2.4-j/4,-1])
    const h=incidence(r.edges,eye,q.map((p,a)=>p-eye[a]))
    if(h.state==="interior" && h.t<1)n++
  }
  assert.equal(n,25)
  console.log(unit,r.distance,r.inside,n)
}
""")
    subprocess.run(["node",str(script)],check=True)
