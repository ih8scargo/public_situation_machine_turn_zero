// From 6ab8454d root with a disposable CR109 pair. Limit annex to NINTH and pairs.
import {readFileSync} from "node:fs"
import {spawnSync} from "node:child_process"
let code=readFileSync("test/browser/cr109.mjs","utf8")
const csv=readFileSync(new URL("./earline-seat-xxxvi.csv",import.meta.url),"utf8")
const rows=csv.trim().split("\n").slice(1).map(x=>x.split(","))
const key='      assert.equal(await picks.count(),49)'
if(code.split(key).length!==2||rows.length!==98)throw Error("fixture changed")
code=code.replace(key,key+`
      const cuts=${JSON.stringify(rows)}
      for(let i=0;i<49;i++){
        await button(picks.nth(i))
        const mark=await atlas()
        assert.equal(mark.index,i)
        assert.deepEqual(await camera(actor),held)
        for(let j=0;j<2;j++){
          const c=cuts[2*i+j]
          const part=mark.note.split(j?"Lower ":"Upper ")[1].split(j?". Prepared":". Lower")[0]
          assert.ok(part.startsWith(c[1]+" ["))
          if(c[7]==="MISS"){assert.ok(part.includes("MISS in both directions"));continue}
          const label=x=>x.split("&").map(q=>(q[1]==="-"?"−":"+")+q[0]).join("/")
          const values=[[10,8],[11,9],[14,12],[15,13]].map(([f,t])=>label(c[f])+" "+Number(c[t]).toFixed(9))
          assert.ok(part.includes("HIT · outward "+values[0]+" → "+values[1]+" · reverse "+values[2]+" → "+values[3]),"pair "+i+" winding "+j)
        }
      }
      console.log("49 choices and signed intervals verified")`)
const a=code.indexOf('      await press("atlas-focus","gallery")',code.indexOf(key))
const b=code.indexOf('      if (process.env.PSM_CAMERA_ONLY',a)
if(a<0||b<a)throw Error("course changed")
code=code.slice(0,a)+'      const frames=[{box:page.viewportSize()}]\n'+code.slice(b)
const r=spawnSync(process.execPath,["--input-type=module"],{input:code,stdio:["pipe","inherit","inherit"],env:{...process.env,PSM_CAMERA_ONLY:"1"}})
process.exitCode=r.status??1
