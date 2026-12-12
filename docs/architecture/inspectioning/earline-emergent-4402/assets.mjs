import {createHash} from "node:crypto"
import {readFile, writeFile} from "node:fs/promises"

const [before, after, external, output] = process.argv.slice(2)
const marker = '//# sourceMappingURL='
const read = async (role, path) => {
  const buffer = await readFile(path)
  const body = buffer.toString("latin1")
  const found = [...body.matchAll(/\/\/[#@] sourceMappingURL=[^\r\n]{0,100}/g)]
  const markers = found.map(match => ({byteOffset: match.index, excerpt: match[0].slice(0, 96)}))
  const terminal = body.match(/(?:^|\n)\/\/[#@] sourceMappingURL=(data:application\/json(?:;charset=[^;,]+)?;base64,([A-Za-z0-9+/]+={0,2})|[^\s'"`]+)\s*$/u)
  let terminalInlineBytes = 0
  if (terminal?.[2]) {
    const decoded = JSON.parse(Buffer.from(terminal[2], "base64"))
    if (decoded.version === 3 && Array.isArray(decoded.sources) && typeof decoded.mappings === "string")
      terminalInlineBytes = Buffer.byteLength(terminal[0], "latin1")
  }
  return {role, bytes: buffer.length, sha256: createHash("sha256").update(buffer).digest("hex"),
    markers, terminalSourceMapReference: terminal?.[1]?.slice(0, 96) ?? null, terminalInlineBytes,
    hasReportedMarker: body.includes(marker)}
}

const records = await Promise.all([read("4dde predecessor app.js", before), read("4d1c served app.js", after)])
const map = await readFile(external)
const separate = JSON.parse(map)
const assets = {records, externalMap: {bytes: map.length, sources: separate.sources.length, version: separate.version},
  servedReductionBytes: records[0].bytes - records[1].bytes,
  servedReductionPercent: 100 * (1 - records[1].bytes / records[0].bytes)}
await writeFile(output, JSON.stringify(assets, null, 2) + "\n")
