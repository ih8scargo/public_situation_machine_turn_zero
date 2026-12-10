import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"
import {resolve} from "node:path"
import {pathToFileURL} from "node:url"

const source = resolve(process.argv[2], "docs/architecture/inspectioning/one-working-machine")
const load = file => import(pathToFileURL(resolve(source, file)).href)
const {createFifteenthToyBox} = await load("fifteenth-toy-box.mjs")
const {composeFifteenthContraption} = await load("fifteenth-contraption.mjs")
const composition = JSON.parse(await readFile(resolve(source, "composition.json"), "utf8"))
const box = createFifteenthToyBox(composition.things, composeFifteenthContraption())

const samples = ["gauge", "table", "glass", "crossing", "pedal"].map(id => {
  const station = box.byId.get(id)
  assert.ok(station)
  const elected = box.elect(id, station.address)
  const returned = box.returnFrom(elected)
  const other = box.byId.get(id === "table" ? "gauge" : "table")
  const wrongAddress = box.elect(id, other.address)
  const wrongThing = box.returnFrom({...elected, disc: {...elected.disc, thing: other.thing}})

  assert.ok(elected.ok)
  assert.ok(returned.ok)
  assert.equal(returned.station, elected.station)
  assert.equal(returned.authority, "regarding-only")
  assert.equal(wrongAddress.ok, false)
  assert.equal(wrongThing.ok, false)

  return {
    id, address: station.address, thing: station.thing, datum: station.datum,
    source: station.source, signedSource: station.signedSource, authority: returned.authority,
    returnToSameStation: true, wrongAddress: wrongAddress.reason, wrongThing: wrongThing.reason
  }
})

const missing = box.unfurnished.find(office => office.id === "rest")
assert.ok(missing)
assert.equal(box.byId.has("rest"), false)
console.log(JSON.stringify({
  scope: "Historical Toy Box source election and source Return",
  totalOffices: box.offices.length,
  historicalStations: box.stations.length,
  sourceOnlyOffices: box.unfurnished.length,
  samples,
  footRest: {id: missing.id, source: missing.source, station: null}
}, null, 2))
