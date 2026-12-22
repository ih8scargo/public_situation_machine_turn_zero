import assert from 'node:assert/strict';
import {readFile, mkdir, writeFile} from 'node:fs/promises';
import {join} from 'node:path';

const {chromium} = await import(process.env.ATLAS_PLAYWRIGHT || 'playwright');
const browser = await chromium.launch({
  executablePath: process.env.ATLAS_CHROMIUM || undefined,
  args: ['--no-sandbox', '--use-angle=swiftshader', '--enable-unsafe-swiftshader']
});
const viewports = [{width: 390, height: 844}, {width: 844, height: 390}];
const directory = process.env.ATLAS_CAPTURE_DIR;
const machine = process.env.ATLAS_ORDINARY_URL;

try {
  if (directory) await mkdir(directory, {recursive: true});
  if (machine) {
    const fixture = JSON.parse(await readFile(process.env.ATLAS_PROFILE_FILE, 'utf8'));
    const readings = [];
    for (const viewport of viewports) {
      const context = await browser.newContext({viewport, hasTouch: true, reducedMotion: 'reduce'});
      const page = await context.newPage();
      assert.equal((await page.goto(machine)).status(), 200);
      await page.locator('.phx-connected #steward-profile > summary').click();
      await page.locator('#profile_name').fill(fixture.name);
      await page.locator('#profile_password').fill(process.env.ATLAS_PROFILE_PASSWORD);
      await page.locator('[name="profile[action]"][value="return"]').click();
      await page.locator('.phx-connected #steward-authenticated').waitFor({state: 'attached'});
      await page.locator('#at-rest-things > summary').click();
      await page.locator('#at-rest-choice-ninth-perch').tap();
      await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor();
      await page.locator('#at-rest-things > summary').click();
      await page.evaluate(() => window.scrollTo(0, 0));
      await page.evaluate(() => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve))));
      const captured = await page.evaluate(() => {
        function measure(selector) {
          const el = document.querySelector(selector);
          if (!el) return null;
          const r = el.getBoundingClientRect();
          const visible = typeof el.checkVisibility === 'function' ? el.checkVisibility() :
            r.width > 0 && r.height > 0 && getComputedStyle(el).visibility !== 'hidden';
          return {box: [r.x, r.y, r.width, r.height].map(x => Math.round(x * 1000) / 1000),
            visible, inViewport: visible && r.right > 0 && r.bottom > 0 &&
              r.left < innerWidth && r.top < innerHeight};
        }
        const hook = document.querySelector('#at-rest-hook');
        const app = window.liveSocket.owner(hook).getHook(hook).appliance;
        return {
          build: document.querySelector('#at-rest').dataset.build,
          selected: app.aperture.dataset.selected,
          view: app.aperture.dataset.view, currentTurn: app.context.standing.turn,
          panes: {
            aperture: measure('#at-rest-aperture'),
            canvas: measure('#at-rest-aperture canvas'),
            comeAboard: measure('#at-rest-native-iii > summary'),
            things: measure('#at-rest-things > summary'),
            understage: measure('#at-rest-understage > summary'),
            crossLock: measure('[data-native-iii="material-lock"]'),
            sweep: measure('[data-native-iii="restep-accessible"]'),
            reclasp: measure('[data-native-iii="reclasp-unstaged"]'),
            gauge: measure('[data-docent="gauge"]')
          }
        };
      });
      assert.equal(captured.build, process.env.ATLAS_BUILD);
      assert.equal(captured.selected, 'ninth-perch');
      assert.equal(captured.currentTurn, 0);
      assert.ok(captured.panes.canvas.visible);
      const [,, width, height] = captured.panes.canvas.box;
      captured.canvasSquareResidual = Math.abs(width - height);
      const orientation = viewport.width < viewport.height ? 'portrait' : 'landscape';
      const disclosure = page.locator('#at-rest-native-iii > summary');
      await disclosure.tap();
      const disclosed = await page.locator('[data-native-iii="material-lock"]').evaluate(el => ({
        visible: el.checkVisibility(),
        box: ['x', 'y', 'width', 'height'].map(key => Math.round(el.getBoundingClientRect()[key] * 1000) / 1000)
      }));
      await disclosure.tap();
      readings.push({viewport, orientation, ...captured, nativeDisclosedLock: disclosed});
      if (directory) await page.screenshot({path: join(directory, orientation + '-ordinary.png')});
      await context.close();
    }
    if (directory) await writeFile(join(directory, 'ordinary.json'), JSON.stringify(readings, null, 2) + '\n');
    process.stdout.write(JSON.stringify(readings) + '\n');
  } else {
    const url = process.env.ATLAS_STATIC_URL;
    assert.ok(url, 'set ATLAS_STATIC_URL for the static plate entrance');
    const index = await readFile(new URL('./README.md', import.meta.url), 'utf8');
    const plates = [...new Set([...index.matchAll(/\]\(([A-I]\d\d-[\w-]+\.svg)\)/g)].map(m => m[1]))];
    assert.ok(plates.length >= 9);
    for (const viewport of viewports) {
      const p = await browser.newPage({viewport, hasTouch: true});
      for (const file of plates) {
        assert.equal((await p.goto(new URL(file, url).href)).status(), 200, file);
        await p.locator('svg').waitFor();
        assert.equal(await p.locator('parsererror').count(), 0, file);
        const svg = await p.locator('svg').evaluate(el => {
          const labels = [...el.querySelectorAll('text')];
          const overflow = labels.filter(t => {
            const r = t.getBBox();
            return r.x < -0.1 || r.x + r.width > el.viewBox.baseVal.width + 0.1 ||
              r.y < -0.1 || r.y + r.height > el.viewBox.baseVal.height + 0.1;
          }).map(t => t.textContent);
          return {box: el.getAttribute('viewBox'), titles: el.querySelectorAll('title').length,
            labels: labels.length, overflow};
        });
        assert.match(svg.box, /^0 0 /, file);
        assert.ok(svg.titles >= 1 && svg.labels >= 8, file);
        assert.deepEqual(svg.overflow, [], file);
        if (directory && viewport.width < viewport.height && /A01|C01|G01/.test(file))
          await p.locator('svg').screenshot({path: join(directory, file.replace('.svg', '.png'))});
      }
      await p.close();
    }
    process.stdout.write(plates.length + ' direct SVG plate links render in both orientations.\n');
  }
} finally {
  await browser.close();
}
