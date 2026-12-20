// Run at 08ccc453 with the disposable saved pair from CR-127. Never generate a TURN.
import {readFileSync} from 'node:fs'
import {spawnSync} from 'node:child_process'
for(const owner of ['second','first']){
 const source=readFileSync('test/browser/gobbs_seated_wall_facing.mjs','utf8')
 const head=source.slice(0,source.indexOf('  await open(panel)')).replace('fixture.visitor','fixture.'+owner)
 const program=head+`
 const t=page.locator("#at-rest-tamping")
 assert.ok(await t.isHidden())
 const pre=await view()
 await open(panel)
 const file=(await local("A")).file
 assert.equal(file.id,"${owner}"==="first"?"garden-notes":"garden-log")
 await press(panel.locator(":scope > summary"))
 await open(page.locator("#at-rest-things"))
 await press(page.locator("#at-rest-choice-pointingable"))
 await page.locator('#at-rest-aperture[data-selected="pointingable"]').waitFor()
 const entering=await view()
 await open(t)
 const status=t.locator('output')
 const action=k=>press(t.locator('[data-tamping="'+k+'"]'))
 const read=async (p,c)=>{
   await t.and(page.locator('[data-position="'+p+'"][data-chart="'+c+'"]')).waitFor()
   const r=JSON.parse(await t.locator("pre").textContent())
   assert.equal(r.joint,null)
   near(r.inverse_residual,0)
   near(r.interval.extent,1)
   assert.equal(r.chart,c)
   const v=[0,.5130441023,.8583622482]
   const tx=c==="A"?x=>x:pointB
   pointNear(r.center,tx(r.native_center))
   pointNear(r.axis,c==="A"?v:[0,v[2],-v[1]])
   r.native_reference_boundary.forEach((a,i)=>{
     const b=a.map((x,j)=>x+(p==="tamp"?v[j]:0))
     pointNear(r.native_boundary[i],b)
     pointNear(r.boundary[i],tx(b))
   })
   assert.deepEqual(await view(),entering)
   return r
 }
 await page.evaluate(()=>{
   window.detents=0
   new MutationObserver(rows=>rows.forEach(r=>window.detents+=r.addedNodes.length))
    .observe(document.querySelector("#at-rest-detent"),{childList:true})
 })
 await action("elect")
 const a=await read("square","A")
 console.log(layout,"owner ${owner}","material",!!a.material_section,"authored",!!a.authored)
 const refuse=async(k,p,c,prior)=>{
   await action(k)
   await status.getByText(/refuses beyond/).waitFor()
   assert.deepEqual(await read(p,c),prior)
 }
 await refuse("toward","square","A",a)
 await action("away")
 const out=await read("tamp","A")
 assert.deepEqual(out.native_reference_boundary,a.native_boundary)
 assert.deepEqual(out.material_section,a.material_section)
 assert.deepEqual(out.held_here,a.held_here)
 assert.match(await status.textContent(),/dashed.*meeting remains held/)
 await refuse("away","tamp","A",out)
 await action("chart")
 const b=await read("tamp","B")
 assert.deepEqual(b.native_boundary,out.native_boundary)
 pointNear(b.held_here,pointB(a.held_here))
 await action("toward")
 const back=await read("square","B")
 assert.deepEqual(back.native_boundary,a.native_boundary)
 await action("chart")
 assert.deepEqual(await read("square","A"),a)
 await action("away")
 await read("tamp","A")
 await action("chart")
 await read("tamp","B")
 await action("return")
 await status.getByText(/entering reliable-center Regard/).waitFor()
 assert.deepEqual(await view(),entering)
 assert.equal(await t.locator("pre").textContent(),"")
 await action("elect")
 assert.deepEqual(await read("square","A"),a)
 await t.locator(":scope > summary").press("Escape")
 await status.getByText(/entering reliable-center Regard/).waitFor()
 assert.deepEqual(await view(),entering)
 assert.equal(await page.evaluate(()=>window.detents),0)
 await chooseNinth()
 assert.deepEqual(await view(),pre)
 assert.deepEqual(errors,[])
 console.log("bounded push, pull, reversal, Return and Escape passed")
 } finally {await browser.close()}`
 const result=spawnSync(process.execPath,['--input-type=module'],{input:program,stdio:['pipe','inherit','inherit']})
 if(result.status!==0)process.exit(result.status??1)
}
