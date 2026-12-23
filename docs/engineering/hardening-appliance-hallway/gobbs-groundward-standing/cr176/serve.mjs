import {createServer} from "node:http"
import {readFileSync} from "node:fs"
import {read, station} from "./model.mjs"

const root = "/machine/at-rest/pretend/cr176"
const assets = new Map([
  [root, ["index.html","text/html; charset=utf-8"]],
  [root + "/regarding.mjs", ["regarding.mjs","text/javascript; charset=utf-8"]],
  [root + "/regarding.css", ["regarding.css","text/css; charset=utf-8"]]
])
const fixtures = new Set(["quiet","relevant","stale","foreign","withdrawn"])
const own = new Set(["local","peer"])
const ends = new Set(["from","toward"])
const data = station()
const marks = new Set(data.marks)

function integer(raw, min, max) {
  if (raw===null || !/^-?\d+$/.test(raw)) return null
  const value = Number(raw)
  return Number.isInteger(value) && value>=min && value<=max ? value : null
}

function queryOf(input) {
  const slice = integer(input.get("slice"),0,3)
  const setting = integer(input.get("setting"),0,3)
  const pivot = integer(input.get("pivot"),0,90)
  const station = integer(input.get("station"),-5,5)
  const hailing = input.get("hailing"), owner = input.get("owner"), lock = input.get("lock")
  const target = input.get("target")
  const pair = [input.get("from"),input.get("toward")]
  if ([slice,setting,pivot,station].some(value=>value===null) ||
      !fixtures.has(hailing) || !own.has(owner) ||
      !ends.has(lock) || !pair.every(mark=>marks.has(mark))) return null
  return {slice,setting,pivot,station,hailing,owner,lock,target,pair,
    see:input.get("see")==="1", reverse:input.get("reverse")==="1"}
}

function reply(res,status,type,body) {
  res.writeHead(status,{"Content-Type":type,"Cache-Control":"no-store"})
  res.end(body)
}

const server = createServer((req,res)=>{
  if (req.method!=="GET") return reply(res,405,"text/plain","Read-only PRETEND fixture")
  const {pathname,searchParams} = new URL(req.url,"http://localhost")
  const asset = assets.get(pathname)
  if (asset) return reply(res,200,asset[1],readFileSync(new URL(asset[0],import.meta.url)))
  if (pathname===root+"/station") return reply(res,200,"application/json",JSON.stringify(data))
  if (pathname===root+"/read") {
    const query = queryOf(searchParams)
    if (!query) return reply(res,400,"application/json",JSON.stringify({error:"Unavailable comparison"}))
    return reply(res,200,"application/json",JSON.stringify(read(query)))
  }
  return reply(res,404,"text/plain","No PRETEND route at this address")
})

const port = Number(process.env.GOBBS_CR176_PORT ?? "45719")
server.listen(port,process.env.GOBBS_CR176_BIND ?? "127.0.0.1", ()=>{
  console.log("Gobbs CR-176 PRETEND · " + server.address().port + root)
})
