// From the exact native root, replay the earlier rotation with additional viewport controls.
import {readFileSync} from "node:fs"
import {spawnSync} from "node:child_process"
const prior=readFileSync(new URL("./earline-snail-xxxvi.mjs",import.meta.url),"utf8")
const key="const box=await mirror.boundingBox()"
const end="const back=await read()"
const ready=prior.replace('.split("const area=")[0]',`.split("const area=")[0]
  .replace('await form.locator("#profile_name")','await page.waitForTimeout(750);await form.locator("#profile_name")')
`)
const src=ready.replace(key,key+`
      const initial=await page.evaluate(()=>scrollY)
      const inspectPixels=async()=>{
        const canvas=page.locator("#at-rest-canvas")
        const view=await read()
        assert.ok(view.camera.every(Number.isFinite))
        await canvas.evaluate(el=>el.scrollIntoView({block:"center",behavior:"instant"}))
        await settle()
        const clip=await canvas.boundingBox()
        assert.ok(clip.y>=0 && clip.y+clip.height<=height)
        let last=await page.screenshot({clip})
        for(let k=0;k<8;k++){
          const pixels=await page.screenshot({clip})
          if(pixels.equals(last)){
            await page.evaluate(y=>window.scrollTo(0,y),initial)
            await settle()
            return pixels
          }
          last=pixels
        }
        throw Error("unsettled pixels")
      }
      const original=await inspectPixels()
      const signed=await read()
      assert.equal(signed.scroll,initial)
    `).replace('const across=await read()',`const across=await read()
      const shown=await inspectPixels()
      console.log("BEARING",i,width,across.mid,across.size[1],!original.equals(shown))
      await page.evaluate(y=>window.scrollTo(0,y),across.scroll)
      await settle()`).replace(end,end+`
      const restored=await inspectPixels()
      console.log("PIXEL_RETURN",i,width,original.equals(restored))`)
const r=spawnSync(process.execPath,["--input-type=module"],{input:src,stdio:["pipe","inherit","inherit"]})
process.exitCode=r.status??1
