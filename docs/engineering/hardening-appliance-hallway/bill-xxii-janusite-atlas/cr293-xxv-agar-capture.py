"""Disposable Phoenix only. Reuse the opening fixture without altering any sealed file."""
from pathlib import Path
import sys
source=Path(__file__).with_name('cr293-xxv-opening-capture.py').read_text()
if '--depth' not in sys.argv:sys.argv.append('--successor')
source=source.replace("a010b4bb70c6eff0a57090b5d9be7e40f13acf9a","81cf3271c66c95041a1684bcfe4227c0a6ceaaf2")
exec(source[:source.rindex("    subprocess.run(['node'")].replace('with tempfile.TemporaryDirectory() as tmp:', 'tmp_holder=tempfile.TemporaryDirectory()\ntmp=tmp_holder.name\nif True:'))
if '--successor' in sys.argv:
    script=script.replace('    assert.ok(before.native.successor',"""    page.setDefaultTimeout(25000)
    const first=before.native.receipt
    const door=page.locator('#at-rest-choice-ROOMING\\\\/01')
    await reveal(page.locator("#at-rest-things"),door)
    await press(door)
    await page.locator('#at-rest-aperture[data-selected="ROOMING/01"]').waitFor()
    const controls=page.locator("#at-rest-native-iii")
    const bar=k=>controls.locator('[data-native-iii="bar-'+k+'"]')
    console.log("pick available",(await snapshot()).native.bar_available)
    if ((await snapshot()).native.bar_available) {
      await reveal(controls,bar('preview'))
      await page.locator('#at-rest-bar-u').fill('0')
      await page.locator('#at-rest-bar-v').fill('0')
      await press(bar('preview'))
      await page.locator('#at-rest-bar-reading').getByText(/PRETEND/).waitFor()
      const picked=(await snapshot()).native.bar
      assert.equal(picked.mounted_bar,null)
      await page.locator("#at-rest-bar-u").fill("0.125")
      await page.locator("#at-rest-bar-v").fill("-0.1")
      await page.locator("#at-rest-bar-chart").selectOption("B")
      await press(bar('preview'))
      await page.locator("#at-rest-bar-reading").getByText(/Chart B/).waitFor()
      const reciprocal=(await snapshot()).native.bar
      console.log("B point",JSON.stringify([reciprocal.point,reciprocal.origin,reciprocal.datum.line,reciprocal.native_inverse]))
      assert.notDeepEqual(reciprocal.point,reciprocal.origin)
      assert.equal(reciprocal.mounted_bar,null)
      console.log('pick',Object.keys(picked),picked.phase,picked.point)
      await press(bar('return'))
      await page.locator('#at-rest-bar-reading').getByText(/BACK HERE/).waitFor()
      assert.deepEqual((await snapshot()).native.receipt,first)
      assert.deepEqual((await snapshot()).native.bar.exact_return,reciprocal.origin)
    }
    const ninth=page.locator('#at-rest-choice-ninth-perch')
    await reveal(page.locator("#at-rest-things"),ninth)
    await press(ninth)
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
    const card=k=>page.locator('#ninth-course-'+k)
    await press(card("open"))
    const read=async (i,c)=>{
      await page.waitForFunction(([i,c])=>{
        const r=JSON.parse(document.querySelector("[data-ninth-course]").dataset.reading||"null")
        return r?.ordinal===i && (!c||r.chart===c)
      },[i,c])
      return JSON.parse(await page.locator("[data-ninth-course]").getAttribute("data-reading"))
    }
    await card("card").selectOption("0")
    await read(0)
    await press(card("nav").locator(":scope > summary"))
    for(let chart of ["A","B"])for(const i of (chart==="A"?[0,1,2,3,4,5,6,7,8,9]:[9,8,7,6,5,4,3,2,1,0])){
       await card("card").selectOption(String(i))
       if((await read(i)).chart!==chart)await press(card("reciprocal"))
       const r=await read(i,chart)
       assert.equal(r.nav_regard.cob_course,null)
       assert.match(await card("nav-interval").innerText(),/ordered COB course/)
       assert.deepEqual((await snapshot()).native.receipt,first)
       console.log("NIL",chart,i)
    }
    await press(card("return"))
    await card("sign").waitFor({state:"hidden"})
    assert.ok(before.native.successor""")
    guard=original[original.index('    const hook = page.locator("#at-rest-hook")'):original.index('    await press(card("return"))')]
    script=script.replace('    await press(card("return"))',guard+'    assert.deepEqual((await snapshot()).native.receipt,first)\n    console.log("foreign and stale refused")\n    await press(card("return"))')
if '--depth' in sys.argv:
    script=script.replace('    const {ctx, page, press, reveal, read, send}', '    if(!["a","b"].includes(key)) continue\n    const {ctx, page, press, reveal, read, send}')
    script=script.replace('const order = first === "A" ? ids : ids.toReversed()', 'const order=first==="A"?ids:[4,0,1,2,3,5,6,7].map(i=>ids[i])')
    script=script.replace('      const before = await read()', '''      const matrix=async()=>page.locator("#at-rest-hook").evaluate(async node=>{
        await new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)))
        const app=window.liveSocket.owner(node).getHook(node).appliance
        return [app.camera.matrixWorld.toArray(),app.camera.projectionMatrix.toArray()]
      })
      const original=await matrix()
      const before = await read()''')
    script=script.replace('      await press(action("rooming-camera"))','''      const menu=page.locator("#at-rest-rooming-pocketing")
      for(const mode of ["eye","table"]){
        if(mode==="table")await press(action("rooming-camera"))
        const door=await matrix()
        for(const value of ["1","2","1","0"]){
          await menu.selectOption(value)
          const [world,projection]=await matrix()
          assert.equal(await menu.inputValue(),value)
          if(value==="0")assert.deepEqual([world,projection],door)
          const points=await page.locator("#at-rest-hook").evaluate(node=>{
            const app=window.liveSocket.owner(node).getHook(node).appliance
            return app.roomingRegard.reading.gallery.pockets.map(p=>app.camera.position.clone().fromArray(p.center).project(app.camera).toArray())
          })
          console.log("DEPTH",JSON.stringify({id,mode,value,points}))
        }
      }''')
    script=script.replace('      assert.deepEqual((await read()).view, before.view)','''      assert.deepEqual(await matrix(),original)
      console.log("RESTORED",id)
      assert.deepEqual((await read()).view, before.view)''')
    script=script.replace('      const survey = (await read()).survey','''      const route=n=>page.locator("#at-rest-rooming-route-"+n)
      const signed=()=>page.locator("#at-rest-hook").evaluate(node=>{
        const app=window.liveSocket.owner(node).getHook(node).appliance
        const {route,room,joins}=app.roomingRegard.reading
        return {next:route.next,id:room.id,rows:joins.rows.map(r=>[r.sheet,r.raw_value]),pending:!!app.roomingRequest}
      })
      const firstRead=await signed()
      assert.deepEqual(firstRead.rows,Array.from("BEFIN",s=>[s,null]))
      const jump=async(n,target)=>{
        await press(route(n))
        await page.waitForFunction(target=>{
          const node=document.querySelector("#at-rest-hook")
          const app=window.liveSocket.owner(node).getHook(node).appliance
          return !app.roomingRequest && app.roomingRegard?.reading?.room.id===target
        },target,{timeout:6000})
        assert.deepEqual((await read()).selected,before.selected)
        assert.deepEqual((await signed()).rows,firstRead.rows)
      }
      if(id===order[0]){
        for(const patch of [{rooming:"ROOMING/99"},{geometry_revision:"stale"},{source:"foreign"}]){
          const response=await send("regard-rooming",{rooming:firstRead.next,...patch})
          assert.ok(response.refusal,JSON.stringify(Object.keys(response)))
          assert.deepEqual(await signed(),firstRead)
        }
        console.log("REFUSED",key)
      }
      await jump("next",firstRead.next)
      await jump("previous",id)
      console.log("ROUTE",key,id,firstRead.next)
      const survey = (await read()).survey''')
    script=script.replace('      await press(action("back-gallery"))','''      await press(route("withhold"))
      await press(action("back-gallery"))''')
if '--successor' in sys.argv:
    script=script.replace('    const card=k=>', '''    const gw=k=>page.locator("#at-rest-groundward-"+k)
    await gw("open").press("Enter")
    for(const id of ["garden","garden-notes"]){
      await gw("entries").locator('[data-id="'+id+'"]').press("Enter",{timeout:6000})
    }
    await gw("title").waitFor()
    const fileLabel=await gw("source").textContent()
    assert.match(fileLabel,/garden-notes.*sha256:/)
    console.log("FILE",fileLabel.match(/sha256:[a-f0-9]+/)[0])
    const checks=await page.locator("#at-rest-hook").evaluate(async node=>{
       const app=window.liveSocket.owner(node).getHook(node).appliance
       const {step,file}=app.groundward
       const holding=app.context.selected.groundward.folder.id
       const results=[]
       for(const patch of [{id:"missing"},{revision:"stale"},{holding:"foreign"}]){
         const result=await new Promise(resolve=>app.sendPreference("at-rest-groundward",{action:"file",step,holding,id:"garden-notes",revision:file.revision,browse:app.groundwardBrowse,...patch},resolve))
         results.push(!!result.refusal)
       }
       return results
    })
    assert.deepEqual(checks,[true,true,true])
    await gw("return").press("Enter")
    await page.locator("#at-rest-groundward").waitFor({state:"hidden"})
    assert.deepEqual((await snapshot()).native.receipt,first)
    console.log("CLOSED",checks)
    const card=k=>''')
if '--race' in sys.argv:
    assert '--depth' in sys.argv
    env.update(PSM_293_PROFILES=tmp+'/profiles',PSM_293_REPLAY='b')
    script=Path("test/browser/cr293_roomings.mjs").read_text().replace('      await press(route("next"))','''      if(!i){
        const pending=await route("next").evaluate(el=>{
          el.click()
          const blocked=el.matches(":disabled")
          el.click()
          return blocked
        })
        assert.ok(pending)
      }else await press(route("next"))''')
if "--successor" in sys.argv:
    script=script.replace('    console.log("CLOSED",checks)','''    console.log("CLOSED",checks)
    await reveal(page.locator("#at-rest-things"),door)
    await press(door)
    const go=n=>controls.locator('[data-native-iii="'+n+'"]')
    await reveal(controls,go("regard-rooming"))
    await press(go("regard-rooming"))
    const rt=n=>page.locator("#at-rest-rooming-route-"+n)
    const arrive=async id=>page.waitForFunction(id=>{
      const node=document.querySelector("#at-rest-hook")
      const app=window.liveSocket.owner(node).getHook(node).appliance
      const r=app.roomingRegard?.reading
      return r?.room.id===id && !app.roomingRequest && r.joins.rows.length===5 && r.joins.rows.every(j=>j.raw_value===null)
    },id,{timeout:8000})
    await arrive("ROOMING/01")
    await press(rt("next"))
    await arrive("ROOMING/02")
    await press(rt("previous"))
    await arrive("ROOMING/01")
    for(const v of ["1","2","1","0"])await page.locator("#at-rest-rooming-pocketing").selectOption(v)
    await press(rt("withhold"))
    await press(go("back-gallery"))
    await reveal(page.locator("#at-rest-things"),ninth)
    await press(ninth)
    await gw("open").press("Enter")
    for(const id of ["garden","garden-notes"])await gw("entries").locator('[data-id="'+id+'"]').press("Enter")
    await gw("title").waitFor()
    assert.equal(await gw("source").textContent(),fileLabel)
    await gw("return").press("Enter")
    assert.deepEqual((await snapshot()).native.receipt,first)
    console.log("SAME FILE AFTER NEXT AND BACK")''')
subprocess.run(['node','--input-type=module'],input=script,text=True,env=env,check=True)
