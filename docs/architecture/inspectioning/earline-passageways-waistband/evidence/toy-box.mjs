import {resolve} from "node:path"
import {pathToFileURL} from "node:url"
import {readFile} from "node:fs/promises"
import assert from "node:assert/strict"

const checkout = process.argv[2]
assert.ok(checkout, "Supply the exact conjoint checkout path.")
const base = resolve(checkout, "docs/architecture/inspectioning/one-working-machine")
const load = name => import(pathToFileURL(resolve(base, name)).href)
const {createFifteenthToyBox} = await load("fifteenth-toy-box.mjs")
const {composeFifteenthContraption} = await load("fifteenth-contraption.mjs")
const snapshot = JSON.parse(await readFile(resolve(base, "composition.json"), "utf8"))
const box = createFifteenthToyBox(snapshot.things, composeFifteenthContraption())

assert.equal(box.offices.length, 86)
assert.equal(box.stations.length, 45)
assert.equal(box.unfurnished.length, 48)

const rows = box.offices.flatMap(office => {
  const stations = box.stations.filter(station => station.inheritedOffice === office.id)
  if (!stations.length) {
    const {revision, file, fragment} = office.source
    return [[office.id, "source only", "", "", "", "", revision, file, fragment ?? "whole record", office.declaredAtlasAddress]]
  }

  return stations.map(station => {
    const elected = box.elect(station.id, station.address)
    assert.ok(elected.ok)
    assert.equal(box.returnFrom(elected).station.id, station.id)
    assert.equal(box.returnFrom(elected).authority, "regarding-only")
    const {revision, path, fragment} = station.source
    const signed = typeof station.signedSource === "string" ? station.signedSource : JSON.stringify(station.signedSource)
    return [office.id, "historical regarding carrier", station.id, station.address, station.thing,
      station.datum.join(","), revision, path, fragment ?? "whole record", signed ?? office.declaredAtlasAddress]
  })
})

assert.equal(rows.length, 93)
const header = ["office", "standing", "station", "station address", "thing", "datum", "source revision", "source path", "locator", "signed comparison or atlas address"]
const output = [header, ...rows].map(row => row.map(value =>
  String(value ?? "unregistered").replace(/[\t\r\n]/g, " ")
).join("\t")).join("\n")
process.stdout.write(output + "\n")
