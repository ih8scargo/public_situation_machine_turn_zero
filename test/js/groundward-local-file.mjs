import assert from "node:assert/strict"
import {createHash, webcrypto} from "node:crypto"
import test from "node:test"
import {GroundwardLocalFile} from "../../assets/js/groundward-local-file.mjs"

const file = new File(["one registered File"], "notes.txt")
const revision = "sha256:" + createHash("sha256").update("one registered File").digest("hex")
const reading = {local_file:{id:"notes", folder:"garden", name:"notes.txt", revision}}

function fixture() {
  let member = ["notes.txt"]
  let permission = "granted"
  let opened = file
  let reads = 0
  let state
  const browser = {
    crypto:webcrypto,
    showDirectoryPicker:async () => ({
      resolve:async () => member,
      queryPermission:async () => permission
    }),
    showOpenFilePicker:async () => [{getFile:async () => {reads += 1; return await opened}}]
  }
  const local = new GroundwardLocalFile(browser, event => {state = event})
  local.show(reading)
  return {local, browser, changeMember: value => {member = value},
    changePermission: value => {permission = value}, changeFile: value => {opened = value},
    readback: () => state, reads: () => reads}
}

test("current registered member and digest independently qualify a local comparison", async () => {
  const f = fixture()
  await f.local.choose()
  assert.equal(f.readback().bound,true)
  await f.local.check()
  assert.match(f.readback().status,/matches the exact Groundward revision/)
  assert.equal(f.reads(),1)

  f.changeMember(["same text.txt"])
  await f.local.check()
  assert.match(f.readback().status,/not the registered member/)
  f.changeMember(["descendant","notes.txt"])
  await f.local.check()
  assert.match(f.readback().status,/not the registered member/)
  f.changeMember(null)
  await f.local.check()
  assert.equal(f.reads(),1)

  f.changeMember(["notes.txt"])
  f.changeFile(new File(["changed"],"notes.txt"))
  await f.local.check()
  assert.match(f.readback().status,/revision differs/)
  assert.equal(f.reads(),2)
})

test("permission, superseded File and Return discard local comparisons", async () => {
  const f = fixture()
  await f.local.choose()
  f.changePermission("denied")
  await f.local.check()
  assert.match(f.readback().status,/permission is unavailable/)
  assert.equal(f.readback().bound,false)
  assert.equal(f.reads(),0)

  f.changePermission("granted")
  await f.local.choose()
  let deliver
  f.browser.showOpenFilePicker = () => new Promise(resolve => {deliver = resolve})
  const pending = f.local.check()
  f.local.show({local_file:{...reading.local_file, folder:"plans"}})
  deliver([{getFile:() => assert.fail("Old File must not be read")}])
  await pending
  assert.equal(f.readback().bound,false)
  assert.equal(f.readback().status,"")

  await f.local.choose()
  f.local.clear()
  assert.equal(f.readback().bound,false)
  f.local.show(null)
  assert.equal(f.readback().available,false)
})
