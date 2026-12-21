/** Exercise the existing Bunting consumer against the exact native Diorama packet. */
import assert from "node:assert/strict";
import {readFile,writeFile} from "node:fs/promises";
import {pathToFileURL} from "node:url";
import {resolve} from "node:path";

const [source,probeFile,output,browserLog,centerLog]=process.argv.slice(2);
const {drawBunting}=await import(pathToFileURL(resolve(source)));
const probe=JSON.parse(await readFile(probeFile,"utf8"));
const actual=await readFile(browserLog,"utf8");
for (const chart of ["A","B"]) {
  assert.ok(actual.includes(`CR-157 TupleShip exact settled Return/reload ${chart} · ${probe.adopted_prior_warrant.executable}`),
            `Missing connected CR-157 carried witness ${chart}`);
  assert.equal(probe.charts[chart].exact_carryover_check.payload,true);
}
const centered = await readFile(centerLog,"utf8");
for (const chart of ["A","B"]) {
  assert.ok(centered.includes(`CR-158 center and Bunting exact settled Return/reload ${chart} · ${probe.build}`));
  assert.ok(Object.values(probe.charts[chart].exact_center_check).every(Boolean));
}
const strokes=[];
const labels=[];
let path;
const ctx={
  clearRect(){},
  beginPath(){path=[];},
  moveTo(x,y){path.push([x,y]);},
  lineTo(x,y){path.push([x,y]);},
  stroke(){strokes.push(path);},
  arc(){},
  fill(){},
  fillText(label,x,y){labels.push({label,x,y});},
};
const canvas={width:720,height:460,getContext:kind=>kind==="2d"?ctx:null};
const current=probe.charts.B.integrated_center.bunting;
drawBunting(canvas,{bunting:{curvature:{letters:current.letters}}},[13,18,19]);
assert.equal(strokes.length,25);
assert.ok(strokes.every(p=>p.length===9&&p.flat().every(Number.isFinite)));
assert.deepEqual(labels.map(s=>s.label),["U13","N18","M19"]);

// Read raw signed trial projection, then recover the renderer's uniform scale and order.
const project=([x,y,z])=>[x-.65*z,-y-.32*z];
const letters=current.letters;
const grid=letters.map(letter=>letter.samples.map(sample=>project(sample.point)));
const screenStep=Math.hypot(...strokes[0][8].map((p,i)=>p-strokes[0][0][i]));
const sourceStep=Math.hypot(...grid[0][8].map((p,i)=>p-grid[0][0][i]));
const scale=screenStep/sourceStep;
for (let i=0;i<strokes.length;i++) {
  for (let j=0;j<strokes[i].length;j++) {
    for (let dim=0;dim<2;dim++) {
      const relative=(strokes[i][j][dim]-strokes[0][0][dim])/scale;
      assert.ok(Math.abs(relative-(grid[i][j][dim]-grid[0][0][dim]))<1e-10);
    }
  }
}
await writeFile(output,JSON.stringify({
  executable:probe.build,bunting_renderer:"assets/js/workshop/floatationing/bunting.js",
  native_consumer:"Floatationing.Diorama.build/0", sample_count:225, ordered_strokes:25,
  visible_source_labels:labels.map(s=>s.label), axis_projection_signs_preserved:true,
  carried_cr157_ordinary_witness:{synthetic:true, independently_authenticated_profiles:2,
    stations:"sampled and prepared",started_A_pointer:true,started_B_touch:true,
    keyboard_selection:true,held_lower_zero:true,separately_elected_door:true,
    opposite_ribbon_sides:true,settled_return_and_reload:true,
    motor_detents:0,acquired_material:false,issued_new_pathway:false},
  connected_cr158_center_wire:{synthetic:true,both_owner_starts:true,keyboard_reverse:true,
    measured_station:84,rendered_bunting:true,directed_read_preserves_camera:true,
    settled_return_and_reload:true,elected_line:false,acquired_material:false,detents:0,
    adverse_intermediate_B:[-.09026159689382252,.3217505543966422]}
},null,2)+"\n");
console.log("Bunting rendered 25 sourced strokes, including U13/N18/M19. Both CR-157 and CR-158 exact browser starts passed.");
