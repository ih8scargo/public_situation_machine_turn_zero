import test from "node:test"
import assert from "node:assert/strict"
import {readFileSync} from "node:fs"
import {coordinates,drawing} from "../../assets/js/conjoint-regard.js"

const source=path=>JSON.parse(readFileSync(new URL("../../priv/grounding/"+path,import.meta.url)))
const {doors}=source("eighteenth/responsive-registration.json")
const cloth=source("twentieth/lawful-relationings.json").piece.fittings.sail[0].slice(0,4)
const openings=doors.map(({id,points})=>({id,face:points}))
const axes=[[1,0,0],[0,1,0],[0,0,1]]

test("ordered finite targets use independent width and height",()=>{
  for(const target of [cloth,...doors.map(d=>d.points)]){
    const expected=[[0,0],[1,0],[1,1],[0,1]]
    target.slice(0,4).forEach((p,i)=>coordinates(target,p).forEach((v,j)=>
      assert.ok(Math.abs(v-expected[i][j])<1e-9)))
  }
})
test("door plan cannot disclose a section by incidence alone",()=>{
  for(const {id,first,threshold,points} of doors){
    const camera={id,first,threshold,from:[3,1.63,-3],opening:{point:points[0]}}
    const d={camera,axes,cloth,openings}
    const entered=JSON.stringify(d)
    const plan=drawing(d)
    assert.doesNotMatch(plan,/NaN|Infinity|<polygon/)
    assert.match(plan,/Section unavailable/)
    const region={polygon:cloth,endpoint:{uv:[.5,.5]}}
    const full=drawing({...d,current:{clip:{region}}},cloth)
    assert.match(full,/<polygon points="324,272 534,272 534,62 324,62"/)
    assert.equal(JSON.stringify(d),entered)
  }
})
