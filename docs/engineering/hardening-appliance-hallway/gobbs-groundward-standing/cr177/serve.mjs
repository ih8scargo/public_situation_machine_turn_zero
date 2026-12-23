import {createServer} from "node:http"
import {readFileSync} from "node:fs"
import {cardLookup,disclosure,marks,measure,restore,station} from "./model.mjs"

const root="/machine/at-rest/pretend/cr177"
const assets=new Map([
  [root,["index.html","text/html; charset=utf-8"]],
  [root+"/regarding.mjs",["regarding.mjs","text/javascript; charset=utf-8"]],
  [root+"/regarding.css",["regarding.css","text/css; charset=utf-8"]]
])
function answer(res,status,type,body){
  res.writeHead(status,{"Content-Type":type,"Cache-Control":"no-store"})
  res.end(body)
}
const json=(res,status,value)=>answer(res,status,"application/json",JSON.stringify(value))
const toNumber=value=>value!==null && value!=="" ? Number(value) : NaN

const server=createServer((req,res)=>{
  if(req.method!=="GET") return answer(res,405,"text/plain","Read-only PRETEND encounter")
  const {pathname,searchParams:p}=new URL(req.url,"http://localhost")
  if(assets.has(pathname)){
    const [file,type]=assets.get(pathname)
    return answer(res,200,type,readFileSync(new URL(file,import.meta.url)))
  }
  if(pathname===root+"/station") return json(res,200,station)
  if(pathname===root+"/cups"){
    const value=disclosure(p.get("direction"),toNumber(p.get("grant")),toNumber(p.get("request")),p.get("withdrawn")==="1")
    return json(res,value?200:400,value??{refused:"Unknown synthetic aperture setting."})
  }
  if(pathname===root+"/mark"){
    const depth=toNumber(p.get("depth"))
    if(!Number.isFinite(depth)||depth<0||depth>1) return json(res,400,{refused:"Shallow measure must be from 0 to 1 EX-TENT."})
    const all=marks(depth),selected=all.find(mark=>mark.id===p.get("mark"))
    if(!selected) return json(res,404,{refused:"No source Mark for that selection."})
    const same=all.filter(mark=>mark.uv.every((v,i)=>Math.abs(v-selected.uv[i])<1e-8))
      .sort((a,b)=>a.signedDepth-b.signedDepth)
    return json(res,200,{
      selected,all,restored:restore(selected),screenOnly:restore({uv:selected.uv}),
      ambiguity:same,first:same[0].id,area:24,volume:24*depth,diagonal:Math.hypot(6,4),
      measure:measure(depth,p.get("from"),p.get("toward"))
    })
  }
  if(pathname===root+"/card"){
    const card=cardLookup({id:p.get("id"),chart:p.get("chart"),ordinal:toNumber(p.get("ordinal")),locality:p.get("locality")})
    return json(res,card?200:404,card??{refused:"The requested face, Card, chart and locality do not share that source."})
  }
  return answer(res,404,"text/plain","No CR-177 route at this address.")
})
server.listen(Number(process.env.GOBBS_CR177_PORT??"45722"),process.env.GOBBS_CR177_BIND??"127.0.0.1",
  ()=>console.log("Gobbs CR-177 PRETEND · "+server.address().port+root))
