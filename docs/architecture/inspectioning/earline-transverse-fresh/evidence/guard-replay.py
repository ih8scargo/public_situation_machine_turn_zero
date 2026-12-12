from pathlib import Path
import sys
source,output=sys.argv[1:]
text=Path(source).read_text()
start='    page.setDefaultTimeout(12000)'
assert start in text
text=text.replace(start,start+'''
    const denied = []
    await page.context().route("**/*", route => {
      const request = route.request()
      const url = new URL(request.url())
      if (url.hostname === "127.0.0.1" && ["4397", "4398"].includes(url.port) &&
          ["GET", "HEAD", "OPTIONS"].includes(request.method())) return route.continue()
      denied.push(request.method())
      return route.abort()
    })
    await page.context().routeWebSocket("**/live/websocket*", ws => {
      const server = ws.connectToServer()
      ws.onMessage(message => {
        const frame = JSON.parse(String(message))
        if (frame[3] === "event" && !["at-rest-circuit-read", "at-rest-primitive-read"].includes(frame[4]?.event)) {
          denied.push(frame[4]?.event)
          return
        }
        server.send(message)
      })
      server.onMessage(message => ws.send(message))
    })
''').replace('    assert.deepEqual(writes, [])','    assert.deepEqual(writes, [])\n    assert.deepEqual(denied, [])')
text=text.replace('    await page.locator("#shell-aperture[data-witness]").waitFor()', '    await page.locator("#shell-aperture[data-witness]").waitFor()\n    await page.waitForFunction(() => window.liveSocket?.isConnected())')
# routeWebSocket interception does not reliably fire Playwright's page websocket observer,
# so record admitted channel events in the guard itself when the source harness tracks them.
if 'const writes = [], errors = [], operations = []' in text:
    text=text.replace('        server.send(message)','        if (frame[3] === "event") operations.push(frame[4].event)\n        server.send(message)')
    begin=text.index('    page.on("websocket"')
    end=text.index('    const by =',begin)
    text=text[:begin]+text[end:]
Path(output).write_text(text)
