// Append to the approach helper from test/browser/cr094.mjs through line 75.
// Drive only visible controls. Do not call snapshot or send a hook event.
async function give(a, target) {
  await a.open(a.conditioning)
  await a.read("pupil").fill(target)
  await a.button(a.control("conditioning-preview"))
  await a.control("conditioning-offer").waitFor()
  await a.button(a.control("conditioning-offer"))
  await a.read("status").getByText(/Invitation ready/).waitFor()
  const key = await a.read("invitation").inputValue()
  assert.ok(key)
  await a.button(a.control("conditioning-return"))
  return key
}
async function use(b, token, revoke=false) {
  await b.pathway()
  await b.part("invitation").fill(token)
  await b.button(b.control(revoke ? "pathway-revoke" : "pathway-receive"))
  await b.part("status").getByText(revoke ? /offer is withdrawn/ : /signed Pathway is in/).waitFor()
  if (!revoke) return readBack(b)
}
async function readBack(b) {
  await b.pathway()
  await b.button(b.control("pathway-read"))
  await b.part("status").getByText(/Signed Pathways in/).waitFor()
  const value = await b.part("received").textContent()
  assert.ok(value.length)
  return value
}
try {
  const a = await approach(fixture.teacher,layouts[0])
  const b = await approach(fixture.pupil,layouts[1])
  console.log("pointer and touch authenticated")
  await use(a,await give(a,fixture.pupil),true)
  console.log("offer revoked")
  const ab = await use(b,await give(a,fixture.pupil))
  console.log("A to B received")
  const ba = await use(a,await give(b,fixture.teacher))
  assert.notEqual(ab,ba)
  console.log("B to A received")
  await b.context.close()
  const resumed = await approach(fixture.pupil,layouts[2])
  assert.equal(await readBack(resumed),ab)
  assert.deepEqual(errors,[])
  console.log("keyboard fresh session matched B receipt")
} finally {await browser.close()}
