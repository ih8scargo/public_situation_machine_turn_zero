"""Use only with disposable Phoenix and opening fixtures. No identity or File contents exported."""
from pathlib import Path
import sys
source=Path(__file__).with_name('cr293-xxv-agar-capture.py').read_text().replace('81cf3271c66c95041a1684bcfe4227c0a6ceaaf2','6bfeb02a634d11b0359e7766bf880ada8ff31512')
if '--file' in sys.argv:
    sys.argv.append('--depth')
    source=source[:source.rindex("subprocess.run(['node'")]
if "--square" in sys.argv:
    source=source.replace('!["a","b"].includes(key)','key!=="c"').replace("if '--depth' in sys.argv:","if '--depth' in sys.argv:\n    script=script.replace('[\"c\", \"pointer\"','[\"c\", \"keyboard\"')")
exec(source)
if '--file' in sys.argv:
    env['PSM_AGAR_PROFILES']=tmp+'/profiles'
    script=Path("test/browser/cr293_agar_file.mjs").read_text().replace('      await press(file)', '''      assert.ok((await request("file",{id:fileId,revision,step:"expired"})).refusal)
      await press(file)''').replace('      originalFile ??= sourceTrace','''      console.log("SOURCE",key,step,fileId,revision)
      originalFile ??= sourceTrace''')
    if '--settled' in sys.argv:
        env['PSM_AGAR_REPLAY']='c'
        script=script.replace('    await press(action("back-gallery"))','''    await page.waitForFunction(start=>{
      const node=document.querySelector("#at-rest-hook")
      const app=window.liveSocket.owner(node).getHook(node).appliance
      return !app.roomingRequest && app.roomingRegard?.reading.route.toward===start
    },start)
    await press(action("back-gallery"))''')
    subprocess.run(['node','--input-type=module'],input=script,text=True,env=env,check=True)
