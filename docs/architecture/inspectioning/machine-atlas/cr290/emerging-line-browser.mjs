import assert from 'node:assert/strict'
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || 'playwright')
const pageURL = process.env.PSM_CR292_PLATE
assert.match(pageURL, /^http:\/\/127\.0\.0\.1:\d+\/.+emerging-line\.html$/)
const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM, args:['--no-sandbox']})
const errors = []

try {
  const page = await browser.newPage({viewport:{width:1280,height:960}})
  page.on('pageerror',(error)=>errors.push(error.message))
  assert.equal((await page.goto(pageURL)).status(),200)
  const signed = page.locator('#signed-ledger')
  const status = page.getByRole('status')
  const select = (name,value)=>page.locator('select[name="'+name+'"]').selectOption(value)
  await signed.getByText(/2\.51/).first().waitFor()
  for (const chart of ['A','B']) {
    await select('chart',chart)
    for (const direction of ['here','reverse']) {
      await select('direction',direction)
      const offset = chart==='A'
        ? direction==='here' ? '(0, 0, -2.51)' : '(0, 0, 2.51)'
        : direction==='here' ? '(0, -2.51, 0)' : '(0, 2.51, 0)'
      await signed.getByText('Offset '+offset,{exact:false}).waitFor()
      for (const rotation of ['0','1','2','3']) {
        await select('rotation',rotation)
        await signed.getByText('U13 stays at '+(chart==='A'?'(3, 2.4, -1)':'(6, 4.02, -2)'),{exact:false}).waitFor()
        assert((await status.innerText()).includes('bearing +'+Number(rotation)*90+'°'))
      }
    }
  }
  for (const [division,gap] of [['2','0.253790794'],['4','0.295837492'],['8','0.319059503']]) {
    await select('division',division)
    await signed.getByText('Toe gap '+gap,{exact:false}).waitFor()
  }
  await page.getByLabel('Precision sample a').fill('1.23456789012345678001')
  await page.getByLabel('Precision sample b').fill('1.23456789012345678002')
  await page.getByRole('button',{name:'Keep this comparison'}).click()
  assert.match(await page.locator('#precision-readout').innerText(), /Difference 0/)
  await select('rotation','1')
  await page.getByLabel('Precision sample b').fill('3.1')
  await page.getByLabel('Precision sample b').press('Tab')
  assert.match(await page.locator('#precision-readout').innerText(), /3\.1/)
  const restore = page.getByRole('button',{name:'Back to my entering view'})
  await restore.press('Enter')
  assert(await restore.evaluate((node)=>node===document.activeElement))
  assert.equal(await page.getByLabel('Precision sample b').inputValue(),'1.23456789012345678002')
  await page.reload()
  await signed.getByText(/U13 stays at/).waitFor()
  assert.equal(await page.getByLabel('Precision sample a').inputValue(),'1.23456789012345678001')
  assert.equal(await page.getByLabel('SITUATION bearing').inputValue(),'3')
  await page.setViewportSize({width:390,height:844})
  assert.equal(await page.evaluate(()=>document.documentElement.scrollWidth),390)
  await page.setViewportSize({width:1280,height:960})
  if (process.env.PSM_CR292_PDF) {
    await page.pdf({path:process.env.PSM_CR292_PDF,printBackground:true,preferCSSPageSize:true})
  }
  const touch = await browser.newPage({viewport:{width:390,height:844},hasTouch:true,isMobile:true})
  await touch.goto(pageURL)
  await touch.keyboard.press('Tab')
  assert.equal(await touch.evaluate(()=>document.activeElement.textContent),'Skip to the signed readings')
  await touch.getByRole('button',{name:'Back to my entering view'}).tap()
  await touch.getByText(/Returned to the entering view/).waitFor()
  assert.deepEqual(errors,[])
  console.log('Eye-level A/B and inverse, four common-U13 reads, three Toe trials, exact text, reload, focus, pointer, touch, resize and print passed.')
} finally {
  await browser.close()
}
