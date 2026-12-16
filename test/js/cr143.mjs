import test from "node:test"
import assert from "node:assert/strict"
import {showWinding,showLine} from "../../assets/js/continuity-production.js"

test("shared EIGHT boundary and upper Projectioning retain separate pitch and phase",()=>{
  const winding={value:0}, output={}
  const item=n=>n==="winding"?winding:output
  const eye={regarded:[3,2.4,-3]}
  const line={optics:{station_step:{up:[0,0,-.125]},fixed_eye:eye,independent_light:{regarded:[4,2,-3]}},
    stations:[0,8,16].map(index=>({index,degrees:index*45,ordinal:0,gallery:index===16?null:96-index*12,
      office:index===16?"projection-both":index===8?"boundary":"retained",
      point:{a:[4.5,index/8-1,-3],regarded:[4.5,-3,1-index/8]},ray:[0,1,0]}))}
  const before=structuredClone(line)
  for(const [i,pattern] of [/Gallery 96.*material reference/,/360°.*Gallery 0.*shared boundary/,/720°.*both Tuple Ships.*rise in A \+2/].entries()){
    winding.value=i
    showWinding(item,line)
    assert.match(output.textContent,pattern)
    assert.match(output.textContent,/Axial step \[0, 0, -0.125\]/)
  }
  assert.deepEqual(line,before)
})

test("Card navigation shows only existing signed links without requesting material",()=>{
  const elements={route:{},unfollow:{}}
  showLine(n=>elements[n],{from:{id:"A0"},toward:{id:"A8"},reciprocal:{id:"B8"},next:{id:"A9"}})
  assert.match(elements.route.textContent,/FROM A0.*TOWARD A8.*B8.*next A9.*Navigation only/)
})
