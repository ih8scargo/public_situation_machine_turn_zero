import assert from "node:assert/strict";
import {createHash, randomBytes} from "node:crypto";
import {mkdir, readFile, rename, writeFile} from "node:fs/promises";
import {join} from "node:path";
import {exerciseLanterning, exerciseSounding, quietSounding} from "/tmp/earline-git/test/browser/sounding_witness.mjs";

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const entrance = process.env.PSM_BROWSER_MACHINE_URL;
const build = process.env.EIGHTEENTH_EXPECT_BUILD;
const ribbonating = process.env.GOBS_RIBBON_WITNESS !== "false";
const round27 = process.env.PSM_ROUND27_WITNESS === "true";
const originating = process.env.PSM_TWENTY_EIGHTH_WITNESS === "true";
const fifth = round27 || process.env.PSM_FIFTH_WITNESS === "true";
const sixth = round27 || process.env.PSM_SIXTH_WITNESS === "true";
const seventh = round27 || process.env.PSM_SEVENTH_WITNESS === "true";
const sounding = round27 || process.env.PSM_SOUNDING_WITNESS === "true";
assert.ok(!sounding || seventh);
assert.ok(!seventh || sixth);
const head = sixth ? "G" : "Ω";
const visuals = process.env.PSM_INAUGURAL_VISUALS;
const restartFile = process.env.PSM_SIXTH_RESTART_FILE;
const recover = process.argv[2] === "recover-sixth";
assert.ok(!recover || (sixth && restartFile));
const recovery = recover ? JSON.parse(await readFile(restartFile, "utf8")) : {build, viewports:{}};
assert.equal(recovery.build,build);
assert.ok(entrance && build);
assert.ok(!sixth || (fifth && ribbonating));
const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,args:["--no-sandbox"]});
const witness = {build, viewports:[]};

try {
  if (visuals) await mkdir(visuals,{recursive:true});
  for (const [width,height] of [[1180,920],[390,844]]) {
    const touch = width < height;
    const context = await browser.newContext({viewport:{width,height},isMobile:touch,hasTouch:touch});

    try {
      const page = await context.newPage();
      const touchSession = touch ? await context.newCDPSession(page) : null;
      const errors = [];
      page.on("pageerror", error => {
        errors.push(error.message);
        if (sounding) console.error(error.stack);
      });
      const id = name => page.locator("#"+name);
      const phase = value => page.locator(`#civic-instrument[data-inaugural-phase="${value}"]`).waitFor();
      const ready = () => page.locator(`.phx-connected #civic-instrument[data-build="${build}"]`).waitFor();
      const shot = async name => {
        if (visuals) await id("civic-aperture").screenshot({path:join(visuals,`${width}x${height}-${name}.png`)});
      };
      const reference = async () => JSON.parse(await id("seventh-reference").getAttribute("data-reference"));
      const census = async () => JSON.parse(await id("seventh-reference").getAttribute("data-census"));
      const closure = async () => JSON.parse(await id("finite-ribbon-closure").getAttribute("data-closure"));
      const section = async () => JSON.parse(await id("ordinary-ribbon-section").getAttribute("data-section"));
      const address = async () => JSON.parse(await id("inaugural-standing").getAttribute("data-address"));
      const receiptOf = async () => JSON.parse(await id("civic-instrument").getAttribute("data-inaugural-receipt"));
      const ordinaryLayer = async office =>
        JSON.parse(await id("ordinary-layer-"+office).getAttribute("data-reading"));
      const chooseOrdinaryResource = async () => {
        const standing=id("ordinary-directed-standing");
        if (await standing.getAttribute("open")===null) await standing.locator(":scope > summary").click();
        await id("ordinary-resource-garden").click();
        await id("ordinary-resource-garden-notes").click();
        await id("ordinary-resource-reading").getByText(/sha256:/).waitFor();
        const data=(await ordinaryLayer("situation")).resource;
        assert.equal(data.id,"garden-notes");
        assert.equal(data.folder,"garden");
        assert.match(data.revision,/^sha256:[0-9a-f]{64}$/);
        await standing.locator(":scope > summary").click();
        return data;
      };
      const cabinetFile = async (material, turn = 1) => {
        await id("diorama-cabinet").click();
        const entry=page.locator(`#diorama-cabinet-register details[data-status="verified"][data-turn="${turn}"]`)
          .filter({hasText:material});
        await entry.waitFor();
        const result={reference:await entry.getAttribute("data-reference"),digest:await entry.getAttribute("data-digest")};
        assert.match(result.digest,/^[a-f0-9]{64}$/);
        await id("diorama-reading-close").click();
        return result;
      };
      const enter = async (button, account) => {
        await id("groundward-return").click();
        if (account) {
          await id("profile_name").fill(account.name);
          await id("profile_password").fill(account.passphrase);
        }
        await Promise.all([page.waitForNavigation(),page.getByRole("button",{name:button,exact:true}).click()]);
        await ready();
      };
      const touchOrClick = locator => touch ? locator.tap() : locator.click();
      const screen = async points => id("civic-glass").evaluate((svg,points) => {
        const transform = svg.getScreenCTM();
        return points.map(([x,y]) => {
          const p = new DOMPoint(x,y).matrixTransform(transform);
          return {x:p.x,y:p.y};
        });
      },points);
      const move = (kind,point) => touch
        ? touchSession.send("Input.dispatchTouchEvent",{type:kind,touchPoints:point ? [point] : []})
        : page.mouse.move(point.x,point.y);
      const down = async point => {
        if (touch) await move("touchStart",point);
        else { await move(null,point); await page.mouse.down(); }
      };
      const up = () => touch ? move("touchEnd") : page.mouse.up();
      const trace = async points => {
        await down(points[0]);
        for (const point of points.slice(1)) await move("touchMove",point);
        await up();
      };
      const readContemporary = async () => {
        await touchOrClick(id("steering-read-contemporary"));
        const files = {};
        for (const office of ["EN-Furnishingmentings","RE-Relationings","RE-Standings"]) {
          const link = id("steering-download-"+office);
          await link.waitFor({state:"attached"});
          const data = await link.getAttribute("href");
          files[office] = Buffer.from(data.split(",")[1],"base64").toString("utf8");
          assert.ok(files[office].includes('"groundward-steering/2"'));
        }
        return files;
      };
      const returnContemporary = async files => {
        const form = id("steering-contemporary-return");
        if (await form.getAttribute("open")===null) await form.locator(":scope > summary").click();
        for (const [office,bytes] of Object.entries(files)) await id("steering_"+office).fill(bytes);
        await id("steering_contemporary_location").selectOption("alternate");
        await touchOrClick(id("steering-submit-contemporary"));
        await page.waitForFunction(()=> {
          const reading = document.querySelector("#steering-return")?.dataset.standing;
          return reading && JSON.parse(reading).schema==="groundward-steering/2";
        });
        return JSON.parse(await id("steering-return").getAttribute("data-standing")).operation.originatingStanding;
      };
      const zero = async () => {
        assert.equal(await id("constitutional-middle").getAttribute("data-turn"),"0");
        const configuration = JSON.parse(await id("constitutional-middle").getAttribute("data-configuration"));
        assert.equal(configuration.acquired_road,null);
        assert.deepEqual(configuration.grounding,[3,0,-3]);
      };
      const globe = async bobbing => {
        assert.equal(await id("civic-rest-cob").getAttribute("data-morphology"),"globular");
        assert.equal(await id("civic-rest-cob").getAttribute("data-bobbing"),String(bobbing));
      };

      await page.goto(entrance);
      await ready();
      await phase("rest");
      if (recover) {
        const expected = recovery.viewports[width];
        await enter("Authenticate and Return",expected.account);
        await phase("confirmed");
        await page.locator(`#constitutional-middle[data-turn="${expected.section.turn}"]`).waitFor();
        assert.deepEqual(await receiptOf(),expected.inauguralReceipt);
        assert.deepEqual((await section()).identity,expected.section);
        assert.deepEqual((await closure()).identity,expected.section);
        assert.equal((await closure()).closed,false);
        assert.deepEqual(await cabinetFile(expected.section.material, expected.section.turn),expected.cabinet);
        if (sounding) {
          await quietSounding(page);
          const table=JSON.parse(await id("seventh-table-plane").getAttribute("data-reading"));
          const audio=JSON.parse(await id("seventh-sounding").getAttribute("data-reading"));
          assert.deepEqual(table.jacket.acquired,expected.sensory.jacket.acquired);
          assert.deepEqual(audio.profile,expected.sensory.profile);
          assert.deepEqual(audio.sounding.held,expected.sensory.sounding.held);
          assert.deepEqual(table.table,expected.sensory.table);
          assert.equal(table.shimmer.seed,expected.sensory.shimmer.seed);
          await id("sounding-lantern-target").getByText(/TURN 2/).waitFor({state:"attached"});
          await id("steering-groundward").locator(":scope > summary").click();
          await touchOrClick(id("steering-read"));
          await id("steering-account").waitFor();
          for (const office of ["furnishments","relationings","standing"]) {
            const data=await id("steering-download-"+office).getAttribute("href");
            const exact = round27 ? expected.ordinaryDocuments[office] : Buffer.from(data.split(",")[1],"base64").toString("utf8");
            await id("steering_"+office).fill(exact);
          }
          await id("steering_location").selectOption("alternate");
          await touchOrClick(id("steering-submit"));
          await id("steering-return").waitFor();
          const signed=JSON.parse(await id("steering-return").getAttribute("data-standing"));
          assert.equal(signed.identity.turn,3);
          if (round27) {
            assert.deepEqual(signed.operation.ordinaryContext,expected.ordinaryContext);
            assert.deepEqual(signed.operation.headTail,expected.headTail);
            assert.deepEqual(signed.operation.twoArrows,expected.twoArrows);
            assert.equal(signed.operation.ordinaryContext.find(row=>row.id==="tunnel").forward.resource.id,"garden-notes");
          }

          assert.deepEqual(signed.operation.sensory.jacket.acquired,expected.sensory.jacket.acquired);
          assert.deepEqual(signed.operation.sensory.profile,expected.sensory.profile);
          assert.deepEqual(signed.operation.sensory.table,expected.sensory.table);
          assert.equal(signed.operation.sensory.lanterning.attention.selected.target.turn,2);
          assert.equal(Object.keys(signed.operation.sensory.lanterning.attention.targets).length,2);
          if (originating)
            assert.deepEqual(JSON.parse(JSON.stringify(await returnContemporary(expected.contemporaryFiles))),expected.originatingStanding);
          await quietSounding(page);
        }
        if (seventh) {
          assert.equal((await census()).sourceDigest,expected.censusDigest);
          assert.deepEqual((await reference()).acquired,expected.acquired);
          assert.deepEqual((await reference()).preceding,expected.preceding);
          assert.deepEqual(await cabinetFile(expected.preceding.material,expected.preceding.turn),expected.priorCabinet);
        }
        assert.deepEqual(errors,[]);
        witness.viewports.push({width,height,exactSection:expected.section,exactCabinet:expected.cabinet,
          ...(seventh ? {preceding:expected.preceding,censusDigest:expected.censusDigest} : {})});
        continue;
      }
      if (fifth) {
        await id("ordinary-prepared-there").waitFor();
        const stage = JSON.parse(await id("ordinary-prepared-stage").getAttribute("data-reading"));
        assert.equal(stage.preparedThere.extent,4);
        assert.ok(stage.stageSignedDepths.every(depth=>depth>=1-1e-9));
      }
      await globe(true);
      await zero();
      await id("inaugural-door-01").waitFor();
      assert.equal(await id("ordinary-string").count(),0);
      const cob = await id("civic-rest-cob").getAttribute("data-cob");
      let inauguralHeldTail;
      if (round27) {
        assert.deepEqual(await id("ordinary-staging-layers").locator(":scope > li").evaluateAll(rows=>rows.map(row=>row.id)),
          ["ordinary-layer-approaching","ordinary-layer-situation","ordinary-layer-fresh"]);
        const approach=await ordinaryLayer("approaching");
        assert.equal(approach.door,"ROOMING/01");
        assert.ok(Number.isFinite(approach.angleDegrees));
        assert.equal((await ordinaryLayer("fresh")).activeTurn,null);
        const atRest=await ordinaryLayer("situation");
        assert.deepEqual([atRest.headOffice,atRest.tailOffice],["Head Regarding","Tail POINTING"]);
        inauguralHeldTail=atRest.heldTail;
        assert.equal(atRest.heldTail.direction,null);
        assert.equal(atRest.prospectivePinning,null);
        await id("ordinary-tail-purchase").waitFor({state:"attached"});
        for (const local of ["groundward","rr-computer","here-square","ring","consoling","gallery","ninth","paper","stage","understage","return"])
          await id("ordinary-surface-"+local).waitFor({state:"attached"});
        assert.equal(await id("ordinary-resource-folder").count(),0);
      }
      if (ribbonating) {
        const prepared = await section();
        assert.equal(prepared.standing,"prepared");
        assert.equal(prepared.sourceSpecimen.letter,"T");
        assert.equal(prepared.reservation.authored,null);
        assert.equal(prepared.identity.revision,null);
        assert.deepEqual(prepared.identity.sourcePurchase,[0,1]);
        assert.equal(prepared.section.carrierThickness,null);
        assert.ok(prepared.reservation.sourceInverseResidual < 1e-9);
      }
      let soundingReading = null;
      let seventhReading = null;
      if (sounding) await quietSounding(page);
      if (seventh) {
        const startReference=await reference();
        const grid=await census();
        assert.equal(startReference.acquired,null);
        assert.equal(startReference.cageOccupancy.acquiredMaterial,null);
        assert.equal(startReference.cageOccupancy.draftHead,null);
        assert.equal(startReference.three.carrier.width,0.12);
        assert.ok(Math.abs(startReference.four.carrier.width-0.36)<1e-9);
        assert.equal(startReference.four.plane.extent,4);
        assert.equal(startReference.seams.commonPoint,null);
        assert.deepEqual(startReference.inscriptions.map(item=>item.wordCounts),[[4,3,7,3,5,3],[4,3,7,4,5,3]]);
        assert.deepEqual([grid.addresses,grid.localFaces,grid.interiorInterfaces,grid.boundaryFaces,grid.curvedInscriptionPositions],
          [512,3072,1344,384,25]);
        await id("seventh-reference").locator(":scope > summary").click();
        const options=await id("cage_address").locator("option").evaluateAll(items=>items.map(item=>item.value).filter(Boolean));
        assert.equal(new Set(options).size,512);
        assert.deepEqual([options[0],options.at(-1)],["EIGHT/0/0/0","EIGHT/7/7/7"]);
        await id("cage_address").selectOption("EIGHT/7/7/7");
        await page.waitForFunction(()=>JSON.parse(document.querySelector("#seventh-cage-cell").dataset.cell).id==="EIGHT/7/7/7");
        const cell=JSON.parse(await id("seventh-cage-cell").getAttribute("data-cell"));
        assert.deepEqual(cell.center,[8,7.5,1]);
        assert.equal(cell.faces.length,6);
        assert.equal(cell.faces.filter(face=>face.opposite).length,3);
        assert.ok(cell.faces.every(face=>face.office===null && face.stitch===null));
        seventhReading={grid,prepared:startReference,boundaryCell:cell};
        if (visuals) await id("seventh-reference").screenshot({path:join(visuals,`${width}x${height}-cage-census.png`)});
        await zero();
        if (await id("seventh-reference").getAttribute("open")!==null)
          await id("seventh-reference").locator(":scope > summary").click();
      }
      let owner = await id("civic-aperture").elementHandle();
      await shot("rest");
      await id("anchored-circle").scrollIntoViewIfNeeded();
      const [start, finish] = await screen([[275,260],[275,330]]);
      if (!originating) {
        await trace([start,finish]);
        await phase("rest");
      }

      await id("anchored-circle").scrollIntoViewIfNeeded();
      if (originating && touch) {
        await id("anchored-circle").evaluate(node=>node.scrollIntoView({block:"center",inline:"center"}));
      }
      const [seatingPoint]=await screen([[275,originating && touch ? 285 : 260]]);
      if (originating) {
        assert.equal(await page.evaluate(({x,y})=>!!document.elementFromPoint(x,y)?.closest("#civic-aperture"),seatingPoint),true);
        if (touch) {
          await page.touchscreen.tap(seatingPoint.x,seatingPoint.y);
          await phase("seated");
          await touchOrClick(id("originating-regard"));
        } else {
          await down(seatingPoint);
          await phase("seated");
          await page.waitForTimeout(700);
          await up();
        }
        await id("originating-standing").waitFor();
        await id("originating-theatre-charts").locator("summary").click();
        await page.locator('#originating-paper-chart[data-chart="B"]').waitFor();
        await page.locator('#originating-three-chart[data-chart="A"]').waitFor();
        await id("originating-signed-frames").locator("summary").click();
        const frames = JSON.parse(await id("originating-signed-frames").locator("pre").textContent());
        assert.ok(Math.abs(frames.human.eyeHeightResidual)<1e-9);
        assert.ok(frames.charts.B.inverseResidual<1e-9);
        assert.equal(frames.p1.originatingToCage.inside,false);
        await id("ordinary-volumetric-standing").locator(":scope > summary").click();
        await id("volumetric-plan-title").waitFor({state:"attached"});
        await id("ordinary-volumetric-signed").locator(":scope > summary").click();
        const volumes = JSON.parse(await id("ordinary-volumetric-signed").locator("pre").textContent());
        assert.deepEqual(volumes.crossing.encompassingXZ,[4.5,-2.5]);
        assert.deepEqual(volumes.crossing.localA,[3,2.4,-1]);
        assert.equal(volumes.landinging.diameter,6);
        assert.equal(volumes.landinging.doors.length,8);
        assert.equal(volumes.landinging.mountedGroundwardBinding,null);
        assert.equal(volumes.crossing.localToEncompassing,null);
        assert.equal(volumes.axial.referenceRayThroughBore,true);
        assert.equal(volumes.axial.commonMount,null);
        assert.equal(volumes.seventh.nativeCylinder,null);
        assert.equal(volumes.reservationing.zero.id,"c-cage/0/0");
        assert.equal(volumes.netting.sections[0].windowControls.exterior.inside,false);
        assert.equal(volumes.outward.productionPhase,null);
        await id("ordinary-stringing-title").getByText(/NEVER-ENDING BOBBINING/).waitFor();
        assert.equal(volumes.stringing.thing.address,cob);
        assert.equal(volumes.stringing.unVanishing.regardableThrough,cob);
        assert.equal(volumes.stringing.unVanishing.originCoordinate,null);
        assert.deepEqual(volumes.stringing.unVanishing.chestLandmark.a,[3,1.43,-2.96]);
        assert.equal(volumes.stringing.axialPresentation.fittedAssembly,null);
        assert.equal(volumes.stringing.axialPresentation.supportedTransfer,volumes.axial.supportedTransfer);
        assert.equal(volumes.stringing.materialStanding,null);
        await zero();
        await id("originating-table-order").locator("summary").click();
        const table = JSON.parse(await id("originating-table-order").locator("pre").textContent());
        assert.equal(table.prospective.head.display,"0");
        assert.equal(table.prospective.tail.display,"0");
        await touchOrClick(id("originating-regard"));
        await id("originating-standing").waitFor({state:"detached"});
        await id("anchored-circle").scrollIntoViewIfNeeded();
      } else if (touch) await page.touchscreen.tap(seatingPoint.x,seatingPoint.y);
      else await page.mouse.click(seatingPoint.x,seatingPoint.y);
      await phase("seated");
      await globe(false);
      await zero();
      assert.equal(await id("civic-aperture").getAttribute("data-seat-taken"),"true");
      assert.equal(await id("ordinary-string").count(),0);
      await shot("seated");
      const folded = await id("inaugural-approaching-fold").getAttribute("points");
      const ring = await screen(Array.from({length:31},(_,i) => [
        275+65*Math.cos(i*Math.PI/15),272+65*Math.sin((originating && touch ? -1 : 1)*i*Math.PI/15),
      ]));
      await down(ring[0]);
      for (const point of ring.slice(1,16)) await move("touchMove",point);
      await page.waitForFunction(before =>
        document.querySelector("#inaugural-approaching-fold").getAttribute("points")!==before, folded);
      await phase("seated");
      for (const point of ring.slice(16)) await move("touchMove",point);
      await up();
      await phase("within");
      if (round27) assert.deepEqual((await ordinaryLayer("situation")).heldTail,inauguralHeldTail);
      await globe(false);
      await zero();
      assert.equal(await page.locator("[data-inaugural-target=door]").count(),8);
      if (originating) {
        const order=await page.locator("[data-inaugural-target=door]").evaluateAll(doors=>doors.map(door=>door.dataset.id));
        assert.deepEqual(order.slice(0,3),touch ? ["ROOMING/01","ROOMING/08","ROOMING/07"] : ["ROOMING/01","ROOMING/02","ROOMING/03"]);
      }
      const bearings = await page.locator("[data-inaugural-target=door]").evaluateAll(doors =>
        Object.fromEntries(doors.map(door => [door.dataset.id,JSON.parse(door.dataset.bearing)])));
      const before = await id("inaugural-door-01").locator("polygon").getAttribute("points");
      const bearing = await id("inaugural-door-01").getAttribute("data-bearing");
      const sweep = await screen([[254,430],[298,431],[328,435]]);
      await trace(sweep);
      await page.waitForFunction(points =>
        document.querySelector("#inaugural-door-01 polygon").getAttribute("points")!==points, before);
      assert.equal(await id("inaugural-door-01").getAttribute("data-bearing"),bearing);
      await zero();
      await shot("within");

      const roomings = [];
      if (ribbonating) {
        for (const ordinal of [2,3,4,5,6,7,8,1]) {
          const number=String(ordinal).padStart(2,"0");
          const door="ROOMING/"+number;
          const leaf = id("inaugural-door-"+number).locator("polygon");
          await leaf.scrollIntoViewIfNeeded();
          const point = await leaf.evaluate(node => {
            const {x,y,width,height}=node.getBoundingClientRect();
            const offsets=[0.5,0.35,0.65,0.2,0.8,0.1,0.9];
            return offsets.flatMap(u=>offsets.map(v=>({x:x+u*width,y:y+v*height})))
              .find(p=>document.elementFromPoint(p.x,p.y)===node);
          });
          assert.ok(point,`Visible surveyed Door ${door}`);
          if (touch) await page.touchscreen.tap(point.x,point.y);
          else await page.mouse.click(point.x,point.y);
          if (originating) {
            await page.locator(`#civic-aperture[data-elected-door="${door}"]`).waitFor();
            await zero();
            if (touch && ordinal===2) {
              const travelY=(await screen([[0,0],[0,54]])).reduce((delta,p,index)=>index ? p.y-delta : p.y,0);
              await trace([point,{x:point.x,y:point.y-travelY}]);
            } else await touchOrClick(id("inaugural-open-rooming"));
          }
          const elected=page.locator(`#inaugural-standing[data-rooming="${door}"]`);
          await elected.waitFor();
          const floor=JSON.parse(await elected.getAttribute("data-rooming-floor"));
          assert.equal(floor.length,6);
          assert.deepEqual(floor[0],floor.at(-1));
          roomings.push({door,floor});
          await zero();
          if (ordinal!==1) {
            await id("inaugural-refusal").getByText(/no inherited signed Pocketing/).waitFor();
            assert.equal(await id("inaugural-lock-cross").count(),0);
            assert.equal(await id("ordinary-string").count(),0);
          }
          if (ordinal===2) {
            assert.equal(await owner.evaluate(node=>node===document.querySelector("#civic-aperture")),true);
            await page.reload();
            await ready();
            await phase("rooming");
            await elected.waitFor();
            owner = await id("civic-aperture").elementHandle();
            if (originating) {
              await id("inaugural-upper-rooming").scrollIntoViewIfNeeded();
              const closing = await screen([[295,54],[296,109],[296,124]]);
              assert.equal(await page.evaluate(({x,y})=>!!document.elementFromPoint(x,y)?.closest("#civic-aperture"),closing[0]),true);
              await trace(closing);
              await phase("within");
              await zero();
            }
          }
        }
      } else if (touch) {
        await touchOrClick(id("inaugural-door-02").locator("polygon"));
        await id("inaugural-refusal").getByText(/no inherited signed Pocketing/).waitFor();
        await phase("within");
      }
      if (!originating) await touchOrClick(id("inaugural-door-01").locator("polygon"));
      await phase("rooming");
      assert.equal(await id("inaugural-there-plane").getAttribute("data-extent"),"4");
      assert.equal(await id("inaugural-footing").getAttribute("data-extent"),"2");
      assert.equal(await id("inaugural-lock-cross").getAttribute("data-extent"),"2");
      if (touch) {
        await touchOrClick(id("inaugural-pocket-2").locator("circle"));
        await page.locator('#inaugural-standing[data-pocket$="/02"]').waitFor();
        const there = id("inaugural-there-plane");
        const [a,b,,d] = JSON.parse(await there.getAttribute("data-native-chart"));
        const target = (u,v) => a.map((axis,i) => axis + u*(b[i]-a[i]) + v*(d[i]-a[i]));
        const candidates = await there.evaluate(plane => {
          const {x,y,width,height}=plane.getBoundingClientRect();
          return [0.25,0.5,0.75].flatMap(u => [0.25,0.5,0.75].map(v => ({x:x+u*width,y:y+v*height})))
            .filter(({x,y}) => document.elementFromPoint(x,y)===plane);
        });
        assert.ok(candidates.length);
        const [outside,inside] = await screen([target(1.8,0.5),target(0.72,0.68)]);
        const dragThere = async end => {
          const distance = ({x,y}) => Math.hypot(end.x-x,end.y-y);
          const start = candidates.reduce((far,p) => distance(p)>distance(far) ? p : far);
          assert.ok(distance(start)>16);
          const points = Array.from({length:7},(_,i) => ({
            x:start.x+(end.x-start.x)*i/6, y:start.y+(end.y-start.y)*i/6,
          }));
          await trace(points);
        };
        await dragThere(outside);
        await id("inaugural-refusal").getByText(/finite TWO footprint|inherited signed TWO footprint/).waitFor();
        assert.deepEqual(await address(),[0,0]);
        await dragThere(inside);
        await page.waitForFunction(() => {
          const address=JSON.parse(document.querySelector("#inaugural-standing").dataset.address);
          return Math.abs(address[0]-0.22)<0.15 && Math.abs(address[1]-0.18)<0.15;
        });
      }
      const selectedAddress = await address();
      await shot("rooming");
      await zero();
      assert.equal(await id("ordinary-string").count(),0);

      await touchOrClick(id("inaugural-lock-cross").locator("circle"));
      await phase("locked");
      const oldToken = await id("civic-aperture").getAttribute("data-inaugural-token");
      await touchOrClick(id("inaugural-lock-cross").locator("circle"));
      await phase("rooming");
      await touchOrClick(id("inaugural-lock-cross").locator("circle"));
      await phase("locked");
      const token = await id("civic-aperture").getAttribute("data-inaugural-token");
      assert.notEqual(token,oldToken);
      await page.evaluate(stale => {
        const root = document.querySelector("#civic-instrument");
        const button = document.createElement("button");
        button.setAttribute("phx-click","inaugural");
        button.setAttribute("phx-value-action","confirm-keyboard");
        button.setAttribute("phx-value-token",stale);
        root.append(button);
        button.click();
        button.remove();
      },oldToken);
      await phase("locked");
      await zero();
      await shot("locked");

      const cross = id("inaugural-lock-cross").locator("circle");
      await cross.scrollIntoViewIfNeeded();
      const origin = await cross.evaluate(node=>{
        const {x,y,width,height}=node.getBoundingClientRect();
        return {x:x+width/2,y:y+height/2};
      });
      const displacement = (await screen([[0,0],[0,57]]))
        .reduce((delta,p,index) => index ? p.y-delta : p.y,0);
      await trace([origin,{x:origin.x,y:origin.y+displacement}]);
      await phase("confirmed");
      if (round27) assert.deepEqual((await ordinaryLayer("situation")).heldTail,inauguralHeldTail);
      await globe(false);
      await zero();
      const receipt = await receiptOf();
      assert.deepEqual(receipt.address,selectedAddress);
      assert.ok(receipt.pocket.endsWith(touch ? "/02" : "/01"));
      assert.equal(receipt.door,"ROOMING/01");
      assert.equal(await owner.evaluate(node=>node===document.querySelector("#civic-aperture")),true);
      await id("ordinary-string").waitFor();
      await id("ordinary-string").focus();
      await globe(false);
      const holder = await id("civic-instrument").getAttribute("data-holding");
      await shot("confirmed");

      await page.reload();
      await ready();
      await phase("confirmed");
      assert.equal(await id("civic-instrument").getAttribute("data-holding"),holder);
      assert.deepEqual(await receiptOf(),receipt);
      await trace([origin,{x:origin.x,y:origin.y+displacement}]);
      await phase("confirmed");
      assert.deepEqual(await receiptOf(),receipt);
      const account = {name:"Synthetic-Inaugural-" + randomBytes(4).toString("hex"),
        passphrase:randomBytes(24).toString("hex")};
      await enter("Appoint profile for this Holding",account);
      await page.locator("#groundward-recovered").waitFor();
      await enter("Relinquish this session");
      await phase("rest");
      assert.equal(await id("civic-instrument").getAttribute("data-holding"),null);
      await enter("Authenticate and Return",account);
      await phase("confirmed");
      await page.locator("#groundward-recovered").waitFor();
      assert.equal(await id("civic-instrument").getAttribute("data-holding"),holder);
      assert.deepEqual(await receiptOf(),receipt);
      await zero();
      const preparedClosure = sixth ? await closure() : null;
      if (sixth) {
        assert.equal(preparedClosure.standing,"prepared");
        assert.equal(preparedClosure.section.authoredHead,null);
        assert.equal(preparedClosure.section.thickness,null);
        assert.equal(preparedClosure.firstUnclosed,seventh ? null : "P1");
      }
      if (seventh) {
        if (await id("ordinary-seat").isVisible()) await touchOrClick(id("ordinary-seat"));
        await page.locator('#civic-aperture[data-seat-taken="true"]').waitFor();
        const bar=id("seventh-bar-coordinate");
        const readings=[];
        for (const station of [-5,0,5,0]) {
          if (await id("seventh-reference").getAttribute("open")===null)
            await id("seventh-reference").locator(":scope > summary").click();
          await bar.fill(String(station));
          await page.waitForFunction(station=>
            JSON.parse(document.querySelector("#seventh-reference").dataset.reference).bar.coordinate===station,station);
          const read=await reference();
          assert.equal(read.bar.degrees,station*9);
          assert.equal(read.acquired,null);
          assert.equal(read.bar.valve.prospective.forwardInsideSection,false);
          assert.ok(read.table.panelComparison.maximumInverseResidual<1e-9);
          assert.ok(Object.values(read.bar.seatedToFold.constituents).every(entry=>entry.maximumInverseResidual<1e-9));
          readings.push(read.bar);
          await zero();
        }
        seventhReading.bar=readings;
      }
      if (sounding) soundingReading=await exerciseSounding(page,touch,visuals ? (name, element) =>
        element.screenshot({path:join(visuals,`${width}x${height}-${name}.png`)}) : null);
      await id("ordinary-string").fill(ribbonating ? `${head} Synthetic inaugural String` : "Synthetic inaugural String");

      const input = id("ordinary-string");
      const material = await input.inputValue();
      const revision = createHash("sha256").update(material).digest("hex");
      await page.locator(`#ordinary-waist-reading[data-draft-digest="${revision}"]`).waitFor();
      await id("ordinary-camera-controls").locator("summary").click();
      const imagePath = "/tmp/earline-return/05-door-regarding.png";
      await id("ordinary-book-camera").setInputFiles(imagePath);
      const localPreview = await id("ordinary-book-preview").getAttribute("src");
      assert.match(localPreview, /^blob:/);
      await id("ordinary-book-appoint").click();
      const attachment = id("ordinary-image-standing");
      await attachment.waitFor();
      const expected = JSON.parse(await attachment.getAttribute("data-image"));
      assert.equal(expected.digest, createHash("sha256").update(await readFile(imagePath)).digest("hex"));
      assert.equal(expected.revision, revision);
      await page.reload();
      await ready();
      await phase("confirmed");
      await attachment.waitFor();
      assert.deepEqual(JSON.parse(await attachment.getAttribute("data-image")), expected);
      assert.equal(await id("ordinary-book-preview").getAttribute("src"), null);
      assert.equal(await input.inputValue(), material);
      await zero();
      console.log(JSON.stringify({specimen:"EARLINE Door 03 browser image", profile:"disposable", preview:"browser blob", afterReload:"String and digest retained; image preview absent", expected}));
      break;
      await id("civic-rest-cob").waitFor({state:"detached"});
      await zero();
      let acquiredRibbon = null;
      if (ribbonating) {
        await page.locator(`#civic-square-cob[data-morphology="square"][data-cob="${cob}"]`).waitFor();
        const held = await section();
        assert.equal(held.reservation.authored.character,head);
        assert.equal(held.identity.authoredHead.character,head);
        const wedging = held.joints.find(joint=>joint.joint==="III");
        assert.equal(wedging.bearing,receipt.bearing);
        assert.equal(wedging.bearingSource,"signed inaugural Pocketing Confirmationing");
        assert.deepEqual(held.joints[3].station24.point,[3.18,1.04,-3.02]);
        assert.ok(Math.abs(held.joints[3].station24.margin+0.15)<1e-9);
        assert.equal(held.joints[4].road.continuity.sameFrame,true);
        for (const joint of held.joints) {
          assert.ok(joint.sectionReadings.every(r=>r.inverseResidual < 1e-9 && r.reciprocalInverseResidual < 1e-9));
        }
        const heldClosure = sixth ? await closure() : null;
        if (sixth) {
          assert.deepEqual(heldClosure.identity,held.identity);
          assert.equal(heldClosure.section.authoredHead.character,head);
          assert.equal(heldClosure.standing,"held for material Fashioning");
          assert.notEqual(heldClosure.token,preparedClosure.token);
        }
        if (await id("ordinary-seat").isVisible()) await touchOrClick(id("ordinary-seat"));
        await touchOrClick(id("ordinary-swipe-cross"));
        if (originating) {
          const cross = id("constitutional-cross").locator("circle");
          await cross.scrollIntoViewIfNeeded();
          await page.locator("#civic-aperture[data-originating-stage-token]").waitFor();
          const {x,y,width,height}=await cross.boundingBox();
          const from = {x:x+width/2,y:y+height/2};
          const step=(await screen([[0,0],[0,57]])).reduce((delta,p,index)=>index ? p.y-delta : p.y,0);
          await trace([from,{x:from.x,y:from.y+step}]);
        } else await touchOrClick(id("ordinary-re-step"));
        await page.locator('#constitutional-middle[data-turn="1"]').waitFor();
        const acquired = await section();
        const committed = JSON.parse(await id("ordinary-reciprocal").getAttribute("data-reading")).acquired.reciprocalSuccession;
        assert.equal(committed.bearing,receipt.bearing);
        assert.deepEqual(acquired.identity,committed.ribbonSection);
        assert.equal(acquired.identity.turn,1);
        assert.equal(acquired.identity.holding,holder);
        assert.equal(acquired.identity.authoredHead.character,head);
        assert.deepEqual(acquired.section.leadingToe,held.section.leadingToe);
        assert.deepEqual(acquired.section.trailingToe,held.section.trailingToe);
        let sixthReading = null;
        let fifthReading = null;
        if (fifth) {
          const readUpstanding = async () => JSON.parse(await id("ordinary-upstanding").getAttribute("data-reading"));
          const baseline = await readUpstanding();
          assert.equal(baseline.active,false);
          await touchOrClick(id("ordinary-over-across-pinning"));
          await id("upstanding-crossing").waitFor();
          const reciprocal = await readUpstanding();
          assert.equal(reciprocal.face,"B");
          assert.equal(reciprocal.bearing,-baseline.bearing);
          assert.deepEqual(reciprocal.table.path,baseline.table.path);
          assert.deepEqual(reciprocal.table.handlePath,baseline.table.handlePath);
          assert.deepEqual(reciprocal.identity,baseline.identity);
          assert.ok(reciprocal.inverseResidual<1e-9);
          assert.notDeepEqual(reciprocal.crossing.eye.origin,reciprocal.crossing.projection.origin);
          assert.ok(Number.isFinite(reciprocal.crossing.pinResidual));
          const grip = id("ordinary-over-across-pinning");
          const {x:px,y:py,width:pw,height:ph}=await grip.boundingBox();
          await trace([{x:px+pw/2,y:py+ph/2},{x:px+pw/2+26,y:py+ph/2}]);
          await page.waitForFunction(yaw=>JSON.parse(document.querySelector("#ordinary-upstanding").dataset.reading).viewerYaw!==yaw,
            reciprocal.viewerYaw);
          assert.deepEqual((await readUpstanding()).table,reciprocal.table);
          await shot("upstanding");
          if (sixth) {
            const report = await closure();
            assert.deepEqual(report.identity,acquired.identity);
            assert.equal(report.closed,false);
            assert.ok(Math.abs(report.section.width-0.36)<1e-9);
            assert.equal(report.section.thickness,null);
            assert.deepEqual(report.rows.map(row=>row.id),["P1","P2","P3","P4","P5","P6","P7","P8"]);
            assert.ok(report.rows.every(row=>row.required.length && (seventh ? row.qualification : row.disposition==="open")));
            if (seventh) {
              assert.equal(report.firstUnmet.field,"bodilyOrigin.exactOrigin");
              assert.equal(report.rows[2].qualification.consequential,"refused");
              assert.equal(report.rows[7].qualification.consequential,"blocked");
            }
            const [p1,p2,p3,p4,p5,p6,p7,p8]=report.rows.map(row=>row.measurements);
            assert.equal(p1.body.exactOrigin,null);
            assert.equal(p2.nativeContact.distinctContacts,1);
            assert.equal(p2.secondContact,null);
            assert.deepEqual(p3.approachingPinning.toward,[3,2.4,-1]);
            const incidence=p3.approachingPinning.incidence;
            assert.equal(incidence.inside,true);
            assert.ok(Math.abs(incidence.parameter-1)<1e-9);
            assert.ok(incidence.uv.every(value=>Math.abs(value-0.5)<1e-9));
            assert.equal(p3.approachingPinning.actualMount,null);
            assert.notDeepEqual(p3.acquiredTerminal.point,p3.approachingPinning.toward);
            if (sounding) {
              const delta=p3.acquiredTerminal.point.map((value,index)=>value-p3.center[index]);
              assert.ok(Math.abs(p3.acquiredTerminalDistance-Math.hypot(...delta))<1e-9);
              assert.ok(p3.acquiredTerminalDistance>0);
            } else {
              assert.ok(Math.abs(p3.acquiredTerminalDistance-(touch ? 2.565646444 : 1.744555318))<1e-8);
            }
            assert.equal(p3.eye.finite.inside,false);
            assert.equal(p3.projection.finite.inside,false);
            assert.ok(p3.inverseResidual<1e-9);
            assert.ok(![p3.traceIncidences.centerline,...p3.traceIncidences.ribbonEdges].flat()
              .some(segment=>segment.withinInterval));
            assert.equal(p4.tongue.halfExtentReference,0.5);
            assert.equal(p4.tongue.mountedHeight,null);
            assert.equal(p4.qualifiedSecondPurchase,null);
            assert.deepEqual(p5.historicalFiniteEntries,{valve:0,collar:0});
            assert.ok(Math.abs(p5.station24.margin+0.15)<1e-9);
            assert.deepEqual(p6.displacement,[0,-1.5,1.5]);
            assert.equal(p6.mount,null);
            assert.ok(p7.finiteFootingProbe.clearances.some(margin=>margin<0));
            assert.equal(p8.receipt.turn,1);
            assert.equal(p8.addedRotation,null);
            assert.equal(p8.mountedReceivingSection,null);
            await id("finite-ribbon-closure").locator(":scope > summary").click();
            const probes={};
            for (const station of ["P4","P8"]) {
              const check=id("finite-check-"+station);
              await check.scrollIntoViewIfNeeded();
              await check.press("Enter");
              const result=id("finite-probe-result");
              await result.getByText(new RegExp(station+" · ")).waitFor();
              probes[station]=JSON.parse(await result.getAttribute("data-probe"));
            }
            await id("finite-check-P4").evaluate((button,token)=>button.setAttribute("phx-value-token",token),heldClosure.token);
            await id("finite-check-P4").press("Enter");
            await id("finite-probe-refusal").getByText(/stale/).waitFor();
            assert.deepEqual((await section()).identity,acquired.identity);
            assert.deepEqual(await receiptOf(),receipt);
            if (visuals) await id("finite-handoff-P8").screenshot({path:join(visuals,`${width}x${height}-reclasp-refusal.png`)});
            await id("finite-ribbon-closure").locator(":scope > summary").click();
            sixthReading={prepared:{standing:preparedClosure.standing,identity:preparedClosure.identity,
              body:preparedClosure.rows[0].measurements.body},held:{standing:heldClosure.standing,identity:heldClosure.identity},
              report,probes,stalePurchaseRefused:true};
          }
          await id("upstanding-view-A").press("Enter");
          await page.locator('#ordinary-upstanding[data-face="A"]').waitFor({state:"attached"});
          const heldOrientation=await readUpstanding();
          await touchOrClick(id("upstanding-interpolate"));
          await page.locator('#upstanding-interpolate[aria-pressed="true"]').waitFor();
          const interpolation=await readUpstanding();
          assert.deepEqual(interpolation.material,heldOrientation.material);
          assert.notDeepEqual(interpolation.projectedMaterial,heldOrientation.projectedMaterial);
          assert.equal(interpolation.identity.turn,1);
          await touchOrClick(id("upstanding-interpolate"));
          await page.locator('#upstanding-interpolate[aria-pressed="false"]').waitFor();
          assert.deepEqual((await readUpstanding()).projectedMaterial,heldOrientation.projectedMaterial);
          await touchOrClick(id("upstanding-elect-wedging"));
          await id("ordinary-out-by").waitFor();
          assert.equal((await readUpstanding()).gauge.entered,null);
          const range=(await readUpstanding()).gauge.available;
          assert.ok(range>0);
          const input=id("gauge_extent");
          const furnish=async value => {
            await input.fill(String(value));
            await touchOrClick(id("ordinary-gauge-apply"));
          };
          await furnish(0);
          await id("ordinary-cob-traversaling").waitFor();
          const zeroGauge=(await readUpstanding()).gauge;
          assert.equal(zeroGauge.entered,0);
          const elected=range/2;
          await furnish(elected);
          await page.waitForFunction(value=>JSON.parse(document.querySelector("#ordinary-upstanding").dataset.reading).gauge.entered===value,elected);
          const gauged=await readUpstanding();
          assert.notDeepEqual(gauged.gauge.cobPath,zeroGauge.cobPath);
          assert.ok(Math.abs(gauged.gauge.particular.particular-elected)<1e-9);
          await page.locator(`#civic-square-cob[data-cob="${cob}"][data-regarding="En-Vizionizing"]`).waitFor();
          await shot("gauge");
          if (sounding) {
            const details=id("sounding-controls");
            if (await details.getAttribute("open")===null) await details.locator(":scope > summary").click();
            await id("sounding-elect-gauge").click();
            await page.locator('#seventh-sounding[data-nodes="2"]').waitFor({state:"attached"});
            const glyph=JSON.parse(await id("seventh-sounding").getAttribute("data-reading"));
            const gauge=glyph.sounding.mappings.gauge;
            assert.equal(gauge.road,committed.road.registration);
            assert.equal(gauge.entered,elected);
            const frequencies=JSON.parse(await id("seventh-sounding").getAttribute("data-frequencies"));
            assert.ok(Math.abs(frequencies[1]-220*gauge.ratio)<1e-3);
            soundingReading.acquiredGauge={gauge,frequencies};
          }
          await furnish(range+1);
          await id("ordinary-upstanding-refusal").getByText(/bounds/).waitFor();
          assert.equal((await readUpstanding()).gauge.entered,elected);
          await touchOrClick(id("upstanding-return"));
          await id("upstanding-crossing").waitFor({state:"detached"});
          const returned=await readUpstanding();
          if (sounding) await quietSounding(page);
          assert.deepEqual(returned.identity,baseline.identity);
          assert.deepEqual(returned.table,baseline.table);
          assert.equal(returned.gauge,null);
          const handle = id("responsive-handle");
          await handle.press("ArrowDown");
          await page.waitForFunction(degrees=>JSON.parse(document.querySelector("#ordinary-upstanding").dataset.reading).table.handleDegrees!==degrees,
            returned.table.handleDegrees);
          await handle.press("ArrowUp");
          await page.waitForFunction(degrees=>JSON.parse(document.querySelector("#ordinary-upstanding").dataset.reading).table.handleDegrees===degrees,
            returned.table.handleDegrees);
          assert.deepEqual((await readUpstanding()).table,returned.table);
          await id("steering-groundward").locator(":scope > summary").click();
          await touchOrClick(id("steering-read"));
          await id("steering-account").waitFor();
          const csv = {};
          for (const file of ["furnishments","relationings","standing"]) {
            const data = await id("steering-download-"+file).getAttribute("href");
            csv[file] = Buffer.from(data.split(",")[1],"base64").toString("utf8");
            assert.ok(csv[file].startsWith('"schema","bundle_id"'));
          }
          if (sixth) {
            assert.ok(csv.furnishments.includes('"closure/P1"') && csv.furnishments.includes('"closure/P8"'));
            assert.ok(csv.relationings.includes('"closure/P2/P3"') && csv.relationings.includes('"closure/P6/P8"'));
            assert.ok(csv.standing.includes('"mountedTongueHeightRegister"') || csv.standing.includes(" · mountedTongueHeightRegister · "));
            assert.ok(csv.standing.includes("measuredLoadedAxialTransport"));
            if (seventh) {
              assert.ok(csv.furnishments.includes('"seventh/EIGHT"'));
              assert.ok(csv.relationings.includes('"seventh/seated-fold/relation"'));
              assert.ok(csv.standing.includes('"seventh/reference"'));
            }
          }
          await id("steering_furnishments").fill(csv.furnishments);
          await id("steering_relationings").fill(csv.relationings);
          await id("steering_standing").fill(csv.standing);
          await id("steering_location").selectOption("alternate");
          if (process.env.PSM_STEERING_ALTERNATE_ROOT) {
            const resource=join(process.env.PSM_STEERING_ALTERNATE_ROOT,
              "docs/architecture/inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/registration.json");
            await rename(resource,resource+".temporarily-withheld");
            try {
              await touchOrClick(id("steering-submit"));
              await id("steering-refusal").getByText("steering/registration.json",{exact:false}).waitFor();
            } finally {
              await rename(resource+".temporarily-withheld",resource);
            }
            await id("steering_furnishments").fill(csv.furnishments);
            await id("steering_relationings").fill(csv.relationings);
            await id("steering_standing").fill(csv.standing);
            await id("steering_location").selectOption("alternate");
          }
          await touchOrClick(id("steering-submit"));
          await page.locator("#steering-return").waitFor();
          const groundward=JSON.parse(await id("steering-return").getAttribute("data-standing"));
          assert.equal(groundward.identity.turn,1);
          assert.equal(groundward.identity.material,baseline.identity.material);
          assert.ok(groundward.operation.events.some(event=>event.office==="exact Return"));
          assert.ok(groundward.operation.events.some(event=>event.result?.entered===elected));
          assert.deepEqual(await receiptOf(),receipt);
          if (sixth) {
            const restored = groundward.operation.closure;
            assert.equal(restored.closed,false);
            assert.deepEqual(restored.identity,sixthReading.report.identity);
            assert.equal(restored.rows.length,8);
            assert.ok(restored.rows.every(row=>/^[0-9a-f]{64}$/.test(row.measurementRef)));
            sixthReading.groundward=restored;
            if (seventh) {
              const exact=groundward.operation.seventh;
              assert.equal(exact.cages.sourceDigest,seventhReading.grid.sourceDigest);
              assert.equal(exact.reference.acquired.turn,1);
              seventhReading.groundward=exact;
            }
          }
          fifthReading={range,elected,crossing:reciprocal.crossing,table:returned.table,gauge:gauged.gauge,
            roundTrip:reciprocal.inverseResidual, groundwardReturned:true};
        }
        await shot("ribbon-acquired");
        const filed=await cabinetFile(acquired.identity.material);
        await enter("Relinquish this session");
        await enter("Authenticate and Return",account);
        await page.locator('#constitutional-middle[data-turn="1"]').waitFor();
        assert.deepEqual((await section()).identity,acquired.identity);
        assert.deepEqual(await receiptOf(),receipt);
        assert.deepEqual(await cabinetFile(acquired.identity.material),filed);
        if (sixth) {
          assert.deepEqual((await closure()).identity,sixthReading.report.identity);
          assert.equal((await closure()).closed,false);
          sixthReading.authenticatedReturnSameSection=true;
          if (seventh) {
            const first=(await reference()).acquired;
            const text="U · go DOWN 37 degrees, as text";
            const digest=createHash("sha256").update(text).digest("hex");
            await id("ordinary-string").fill(text);
            await page.waitForFunction(digest=>
              JSON.parse(document.querySelector("#seventh-reference").dataset.reference).prospect.draftDigest===digest,digest);
            const staged=await reference();
            assert.deepEqual(staged.acquired,first);
            assert.equal(staged.prospect.bearing,first.bearing);
            assert.equal(staged.cageOccupancy.draftHead,"U");
            assert.equal(staged.cageOccupancy.acquiredHead,"G");
            const firstSounding = sounding ? JSON.parse(await id("seventh-sounding").getAttribute("data-reading")) : null;
            if (await id("ordinary-seat").isVisible()) await touchOrClick(id("ordinary-seat"));
            await page.locator('#civic-aperture[data-seat-taken="true"]').waitFor();
            if (sounding) soundingReading.lantern=await exerciseLanterning(page);
            await touchOrClick(id("ordinary-swipe-cross"));
            await touchOrClick(id("ordinary-re-step"));
            await page.locator('#constitutional-middle[data-turn="2"]').waitFor();
            const standing=await reference();
            const second=await section();
            assert.equal(standing.acquired.turn,2);
            assert.deepEqual(standing.preceding,first);
            assert.equal(standing.bearingDelta,0);
            assert.equal(standing.acquired.bearingSource,"preceding material TURN");
            assert.equal(standing.cageOccupancy.acquiredHead,"U");
            assert.equal(standing.cageOccupancy.latticeAddress,null);
            assert.equal(standing.cageOccupancy.materialRevision,digest);
            assert.equal((await closure()).closed,false);
            assert.equal((await census()).sourceDigest,seventhReading.grid.sourceDigest);
            const secondCabinet=await cabinetFile(second.identity.material,2);
            const steering=id("steering-groundward");
            if (await steering.getAttribute("open")===null) await steering.locator(":scope > summary").click();
            await touchOrClick(id("steering-read"));
            await id("steering-account").waitFor();
            const documents={};
            for (const file of ["furnishments","relationings","standing"]) {
              const data=await id("steering-download-"+file).getAttribute("href");
              documents[file]=Buffer.from(data.split(",")[1],"base64").toString("utf8");
            }
            const restore=async ()=>{
              for (const [file,data] of Object.entries(documents)) await id("steering_"+file).fill(data);
              await id("steering_location").selectOption("alternate");
              await touchOrClick(id("steering-submit"));
              await id("steering-return").waitFor();
            };
            if (sounding && process.env.PSM_STEERING_ALTERNATE_ROOT) {
              const optional=join(process.env.PSM_STEERING_ALTERNATE_ROOT,"assets/js/workshop/table-plane-regarding.js");
              await rename(optional,optional+".withheld");
              try {
                await restore();
                await id("steering-optional-resources").getByText(/table-plane-regarding.js/).waitFor();
                soundingReading.optionalWithheldReturned=true;
                await writeFile(optional,"synthetic altered optional resource\n",{flag:"wx"});
                await restore();
                await id("steering-optional-resources").getByText(/table-plane-regarding.js/).waitFor();
                soundingReading.optionalAlteredReturned=true;
              } finally {
                await rename(optional+".withheld",optional);
              }
            }
            await restore();
            if (sounding) await id("steering-optional-resources").waitFor({state:"detached"});
            const successive=JSON.parse(await id("steering-return").getAttribute("data-standing")).operation.seventh;
            assert.deepEqual(successive.reference.preceding,first);
            assert.deepEqual(successive.reference.acquired,standing.acquired);
            seventhReading.successive={first,staged:staged.prospect,second:standing.acquired,secondCabinet,groundward:successive};
            await shot("seventh-second-turn");
            recovery.viewports[width]={account,inauguralReceipt:receipt,section:second.identity,cabinet:secondCabinet,
              preceding:first,acquired:standing.acquired,priorCabinet:filed,censusDigest:seventhReading.grid.sourceDigest};
            if (sounding) {
              await quietSounding(page);
              const read=JSON.parse(await id("steering-return").getAttribute("data-standing"));
              const sensory=read.operation.sensory;
              assert.deepEqual(sensory.sounding.held,firstSounding.sounding.held);
              assert.equal(sensory.jacket.acquired.length,2);
              assert.equal(sensory.jacket.acquired[1].predecessor,sensory.jacket.acquired[0].id);
              assert.equal(Object.keys(sensory.lanterning.attention.targets).length,2);
              assert.equal(sensory.profile.hz,220);
              soundingReading.returned=sensory;
              const selectedResource=round27 ? await chooseOrdinaryResource() : null;
              const heldTail=round27 ? (await ordinaryLayer("situation")).heldTail : null;
              const newString = originating ? "0 · synthetic new native reference" : "K · synthetic new native reference";
              await id("ordinary-string").fill(newString);
              const targetDigest=createHash("sha256").update(newString).digest("hex");
              await page.waitForFunction(digest=>
                JSON.parse(document.querySelector("#seventh-reference").dataset.reference).prospect.draftDigest===digest,targetDigest);
              if (round27) await id("ordinary-tail-pointing").waitFor({state:"attached"});
              if (originating) {
                const before=(await reference()).prospect.pocket;
                await id("prospective-cross-grip").press(before.endsWith("/01") ? "ArrowRight" : "ArrowLeft");
                await page.waitForFunction(before=>JSON.parse(document.querySelector("#seventh-reference").dataset.reference)
                  .prospect.pocket!==before,before);
              }
              await touchOrClick(id("ordinary-address-cross"));
              try {
                await id("ordinary-light-ray").or(id("ordinary-aligning-objection")).first().waitFor({state:"attached"});
                assert.equal(await id("ordinary-aligning-objection").count(),0,
                  await id("ordinary-aligning-objection").allTextContents());
                await id("ordinary-light-ray").waitFor({state:"attached"});
                if (round27) {
                  const situation=await ordinaryLayer("situation");
                  assert.deepEqual(situation.heldTail,heldTail);
                  assert.equal(situation.prospectivePinning.length,3);
                  assert.equal(situation.closureStanding,"held");
                }
              } catch (error) {
                const state=await reference();
                throw new Error(JSON.stringify({face:await id("constitutional-middle").getAttribute("data-face"),
                  turn:state.acquired?.turn,bearingSource:state.prospect.bearingSource,
                  refusal:await id("ordinary-aligning-objection").allTextContents()}),{cause:error});
              }
              await id("ordinary-inscription-resolution").locator("summary").click();
              if (originating) {
                await id("ordinary-region-prepared").waitFor();
                assert.equal(await id("ordinary-interpolate-2").isDisabled(),true);
                const prepared=(await reference()).regionalResolution;
                assert.equal(prepared.variance.coincident,true);
                assert.equal(prepared.differentiatedAxle,null);
                const incidence=(await reference()).prospectiveIncidence;
                assert.equal(incidence.planes.length,4);
                assert.ok(incidence.planes.every(plane=>Object.keys(plane.rays).length===2));
                assert.equal(incidence.netting.mountedReceiver,null);
                const seatSection=JSON.parse(await id("ordinary-seated-section").getAttribute("data-section"));
                assert.equal(seatSection.occupiedComputationally,true);
                assert.equal(seatSection.mountedSupport,null);
                assert.equal(seatSection.nativeStock.oneBearing.axleFaceArea,0);
                assert.deepEqual(seatSection.wedgings.map(side=>side.signedNormalChange),[0,0]);
                await touchOrClick(id("ordinary-swipe-cross"));
                assert.equal(await id("ordinary-re-step").count(),0);
                assert.equal((await reference()).acquired.turn,2);
              }
              if (!(await reference()).regionalResolution.authoringFrame) {
                const freshString=newString+" in the elected Pocketing";
                await id("ordinary-string").fill(freshString);
                const freshDigest=createHash("sha256").update(freshString).digest("hex");
                await page.waitForFunction(digest=>{
                  const read=JSON.parse(document.querySelector("#seventh-reference").dataset.reference);
                  return read.regionalResolution.authoringFrame?.revision===digest;
                },freshDigest);
              }
              await touchOrClick(id("ordinary-interpolate-2"));
              await page.locator('#ordinary-interpolate-2[aria-pressed="true"]').waitFor();
              assert.equal((await reference()).acquired.turn,2);
              if (originating) {
                const varied=await reference();
                assert.equal(varied.regionalResolution.variance.coincident,false);
                assert.equal(varied.regionalResolution.differentiatedAxle.standing,"prospective");
                const shifted=JSON.parse(await id("ordinary-seated-section").getAttribute("data-section"));
                assert.notEqual(shifted.wedgings[0].signedNormalChange,shifted.wedgings[1].signedNormalChange);
                await touchOrClick(id("ordinary-interpolate-4"));
                await page.locator('#ordinary-interpolate-4[aria-pressed="true"]').waitFor();
                const returned=await reference();
                assert.equal(returned.regionalResolution.variance.coincident,true);
                assert.equal(returned.regionalResolution.differentiatedAxle,null);
                assert.deepEqual(returned.acquired,varied.acquired);
                await touchOrClick(id("ordinary-interpolate-2"));
                await page.locator('#ordinary-interpolate-2[aria-pressed="true"]').waitFor();
              }
              await touchOrClick(id("ordinary-swipe-cross"));
              await touchOrClick(id("ordinary-re-step"));
              await page.locator('#constitutional-middle[data-turn="3"]').waitFor();
              const refreshed=await reference();
              const third=await section();
              assert.equal(refreshed.acquired.turn,3);
              if (originating) assert.equal(refreshed.cageOccupancy.acquiredHead,"0");
              assert.equal(refreshed.acquired.bearingSource,"directed optical election");
              assert.deepEqual(refreshed.preceding,standing.acquired);
              assert.notEqual(refreshed.acquired.road,standing.acquired.road);
              const audioread=JSON.parse(await id("seventh-sounding").getAttribute("data-reading"));
              const tableread=JSON.parse(await id("seventh-table-plane").getAttribute("data-reading"));
              assert.equal(tableread.token,audioread.token);
              assert.notEqual(sensory.sounding.held.signature,audioread.sounding.held.signature);
              assert.notEqual(sensory.shimmer.seed,tableread.shimmer.seed);
              assert.equal(tableread.jacket.acquired.length,3);
              assert.equal(tableread.jacket.acquired[2].predecessor,tableread.jacket.acquired[1].id);
              await quietSounding(page);
              const thirdCabinet=await cabinetFile(third.identity.material,3);
              let ordinaryDocuments, ordinaryContext, headTail, twoArrows, contemporaryFiles, originatingStanding;
              if (round27) {
                const resource=selectedResource;
                await touchOrClick(id("steering-read"));
                await id("steering-account").waitFor();
                ordinaryDocuments={};
                for (const office of ["furnishments","relationings","standing"]) {
                  const data=await id("steering-download-"+office).getAttribute("href");
                  ordinaryDocuments[office]=Buffer.from(data.split(",")[1],"base64").toString("utf8");
                  assert.ok(ordinaryDocuments[office].includes("ordinary/approaching"));
                  await id("steering_"+office).fill(ordinaryDocuments[office]);
                }
                assert.ok(ordinaryDocuments.furnishments.includes(resource.revision));
                await id("steering_location").selectOption("alternate");
                await touchOrClick(id("steering-submit"));
                await id("steering-return").waitFor();
                const account=JSON.parse(await id("steering-return").getAttribute("data-standing")).operation;
                ordinaryContext=account.ordinaryContext;
                headTail=account.headTail;
                twoArrows=account.twoArrows;
                assert.equal(twoArrows.prospective.head.precedingPinning.predecessor.turn,3);
                assert.equal(twoArrows.acquired.head.prospectivePinning.standing,"prospective PINNING");
                assert.equal(twoArrows.acquired.tail.consequence.office,"YT TOWARD YT FROM THERE");
                assert.equal(twoArrows.acquired.tail.reZippering.standing,"held");
                assert.deepEqual(twoArrows.acquired.tail.held,heldTail);
                for (const csv of Object.values(ordinaryDocuments)) assert.ok(csv.includes("ordinary/held-tail"));
                assert.equal(headTail.prospective.nextTurn,4);
                assert.equal(headTail.prospective.acquisition,"prospective");
                assert.equal(headTail.prospective.predecessor.turn,3);
                assert.equal(headTail.acquired.result.turn,3);
                assert.equal(headTail.acquired.predecessor.turn,2);
                assert.equal(headTail.acquired.acquisition,"qualified computational");
                assert.equal(headTail.acquired.seam.commonPoint,null);
                assert.equal(headTail.cell.latticeToCarrier,null);
                assert.deepEqual(ordinaryContext.slice(0,3).map(row=>row.id),["approaching","situation","fresh"]);
                assert.deepEqual(ordinaryContext.find(row=>row.id==="groundward").inverse.points[0],[3,0,-3]);
                assert.equal(ordinaryContext.find(row=>row.id==="ring").inverse,null);
                assert.deepEqual(ordinaryContext.find(row=>row.id==="tunnel").forward.filedResource,resource);
              }

              if (originating) {
                contemporaryFiles=await readContemporary();
                originatingStanding=await returnContemporary(contemporaryFiles);
                assert.deepEqual(originatingStanding.table.acquired.map(turn=>turn.turn),[1,2,3]);
                assert.equal(new Set(originatingStanding.table.acquired.map(turn=>turn.pocket)).size,2);
                assert.equal(originatingStanding.table.mount,null);
                assert.equal(originatingStanding.volumes.reservationing.preceding.turn,3);
                assert.equal(originatingStanding.volumes.reservationing.stock.newDebit,null);
                assert.equal(originatingStanding.volumes.seatedSection.turn,3);
                assert.equal(originatingStanding.volumes.seatedSection.mountedSupport,null);
                for (const bytes of Object.values(contemporaryFiles)) assert.ok(bytes.includes("ordinary/seated-section"));
                assert.equal(originatingStanding.volumes.outward.turn,3);
                for(const bytes of Object.values(contemporaryFiles)) assert.ok(bytes.includes("ordinary/volumetric-crossing"));
                assert.equal(originatingStanding.volumes.stringing.thing.address,cob);
                assert.equal(originatingStanding.volumes.stringing.materialStanding.turn,3);
                assert.deepEqual(originatingStanding.volumes.stringing.materialStanding.binding,third.identity);
                for(const bytes of Object.values(contemporaryFiles)) assert.ok(bytes.includes("ordinary/volumetric-stringing"));
                assert.ok(originatingStanding.frames.charts.B.inverseResidual<1e-9);
              }

              soundingReading.newReference={reference:refreshed.acquired,held:audioread.sounding.held,
                table:tableread.table,shimmer:tableread.shimmer,jacket:tableread.jacket,cabinet:thirdCabinet};
              recovery.viewports[width]={account,inauguralReceipt:receipt,section:third.identity,cabinet:thirdCabinet,
                preceding:standing.acquired,acquired:refreshed.acquired,priorCabinet:secondCabinet,
                censusDigest:seventhReading.grid.sourceDigest,
                ...(round27 ? {ordinaryDocuments,ordinaryContext,headTail,twoArrows} : {}),
                ...(originating ? {contemporaryFiles,originatingStanding} : {}),
                sensory:{jacket:tableread.jacket,profile:audioread.profile,sounding:audioread.sounding,
                  table:tableread.table,shimmer:tableread.shimmer}};
              if (originating) {
                const before = (await section()).identity;
                const upper = id("originating-upper-rooming");
                await upper.scrollIntoViewIfNeeded();
                await trace(await screen([[295,54],[296,109],[296,124]]));
                await upper.waitFor({state:"detached"});
                await page.reload();
                await ready();
                await upper.waitFor({state:"detached"});
                await page.locator('#civic-aperture [data-responsive-door="ROOMING/01"][data-operation="arrive"]').press("Enter");
                await page.locator('#constitutional-middle[data-turn="3"]').waitFor();
                assert.deepEqual((await section()).identity,before);
                assert.deepEqual(await receiptOf(),receipt);
              }
              if (visuals) await shot("sounding-jacket");
            }
          } else recovery.viewports[width]={account,inauguralReceipt:receipt,section:acquired.identity,cabinet:filed};
        }
        acquiredRibbon={cabinet:filed,holding:holder,roomings,source:acquired.sourceSpecimen,bearing:committed.bearing,
          binding:acquired.identity, leadingToe:acquired.section.leadingToe,
          trailingToe:acquired.section.trailingToe, joints:acquired.joints,
          preparation:held.reservation, extent:acquired.ribbonWidth, tail:acquired.tail, fifthReading,
          ...(sixth ? {sixthReading} : {}), ...(seventh ? {seventhReading} : {}),
          ...(sounding ? {soundingReading} : {})};
      }
      assert.deepEqual(errors,[]);
      const bounds = await id("civic-aperture").evaluate(node=>{
        const rect=node.getBoundingClientRect();
        return [rect.width,rect.height,node.closest(".toy-box-apparatus").getBoundingClientRect().width];
      });
      assert.deepEqual(bounds,[bounds[0],bounds[0],bounds[0]]);
      witness.viewports.push({width,height,bounds,door:receipt.door,pocket:receipt.pocket,
        address:receipt.address,bearing:receipt.bearing,turn:0,globularUntilAuthored:true,
        roundaboutBearings:bearings, reloadSameReceipt:true, authenticatedReturnSameReceipt:true,
        repeatSwipePreservedReceipt:true,staleTokenRejected:true,offFootprintRejected:touch, ...(ribbonating ? {acquiredRibbon} : {})});
    } finally {
      await context.close();
    }
  }
  if (sixth && restartFile && !recover) {
    await writeFile(restartFile,JSON.stringify(recovery)+"\n",{flag:"wx",mode:0o600});
  }
  if (visuals) await writeFile(join(visuals,recover ? "restart-verification.json" : "verification.json"),JSON.stringify(witness,null,2)+"\n");
  console.log(JSON.stringify(witness,null,2));
} finally {
  await browser.close();
}
