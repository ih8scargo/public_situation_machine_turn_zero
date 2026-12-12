import assert from "node:assert/strict";
import {spawnSync} from "node:child_process";
import {mkdtempSync,readFileSync,rmSync} from "node:fs";
import {tmpdir} from "node:os";
import {join} from "node:path";
import {fileURLToPath} from "node:url";
import {protections} from "./eighteenth-registration.mjs";

const root=fileURLToPath(new URL("../../../",import.meta.url));
const invariants="docs/architecture/constitutional-invariants";
const atlas="docs/architecture/inspectioning/one-working-machine";
const predecessor="eff574df390b8af1c31dbe432a3658f17ce2b8aa";
const governance="885e34efa6288e259414961ed10263298ea3e01a";
const inheritedInventoryHead="d6e37b6b165f369da9bcdaa40cbe79e14483495f";
const engineeringHead="0966b960c82356ee2d23e1241589a9c1a5eb2d62";
const mode=process.argv[2]??"preflight";
assert.ok(["preflight","local","postflight","phoenix"].includes(mode));
assert.equal(process.argv[3]??governance,governance);
const read=path=>JSON.parse(readFileSync(join(root,path),"utf8"));

function run(program,args,{cwd=root,capture=false}={}) {
  const result=spawnSync(program,args,{cwd,stdio:capture?"pipe":"inherit",encoding:"utf8"});
  if(result.error) throw result.error;
  assert.equal(result.status,0,result.stderr||[program,...args].join(" "));
  return result.stdout;
}

run("git",["merge-base","--is-ancestor",predecessor,"HEAD"]);
run("git",["merge-base","--is-ancestor",governance,"HEAD"]);
protections(read(invariants+"/eighteenth-protection-register.json"));
const inventory=read(invariants+"/eighteenth-changed-sources.json");
assert.equal(inventory.comparison,predecessor);
const preserve=read(atlas+"/eighteenth-sources.json");
const nineteenth=read(invariants+"/nineteenth-changed-sources.json");
const historical=preserve.filter(record=>record.path!=="AGENTS.md");
const supersededMorphology=new Set([
  "giraffe/PSM-MORPHOLOGY-AND-AGENT-RULES.md",
  "giraffe/REGISTER-OF-RECOGNIZABLE-DEFORMATIONINGS.md"
]);
// Each unqualified comparison below belongs to the closed Gobbs Seat witness.
run("git",["merge-base","--is-ancestor",inheritedInventoryHead,"HEAD"]);
const changed=(from,to=inheritedInventoryHead)=>run("git",["diff","--name-status","--no-renames",from,to,"--"],{capture:true})
  .trim().split("\n").sort();
assert.equal(nineteenth.comparison,"d722abf78618bef60daf5954392a64299ee9b414");
run("git",["merge-base","--is-ancestor",nineteenth.comparison,"HEAD"]);
assert.deepEqual(changed(predecessor,nineteenth.comparison),inventory.sources,
  "The exact Eighteenth comparison stays in custody.");
const twentieth=read(invariants+"/twentieth-changed-sources.json");
assert.equal(twentieth.comparison,"f3df7897a526339fccbb3492983ded620df7125c");
run("git",["merge-base","--is-ancestor",twentieth.comparison,"HEAD"]);
assert.deepEqual(changed(nineteenth.comparison,twentieth.comparison),nineteenth.sources,
  "The exact Nineteenth comparison stays in custody.");
const b=read(invariants+"/twentieth-b-changed-sources.json");
assert.equal(b.comparison,"a8ac84ab68c5f98b5ee759ddd54e801e74b58f91");
run("git",["merge-base","--is-ancestor",b.comparison,"HEAD"]);
assert.deepEqual(changed(twentieth.comparison,b.comparison),twentieth.sources,
  "The exact Twentieth comparison stays in custody.");
const continuing=read(invariants+"/twentieth-b-continuing-changed-sources.json");
assert.equal(continuing.comparison,"ed6c050047802724769c963ee4d6b7b94095fac5");
run("git",["merge-base","--is-ancestor",continuing.comparison,"HEAD"]);
assert.deepEqual(changed(b.comparison,continuing.comparison),b.sources,
  "The exact Twentieth B comparison stays in custody.");
const twentiethC=read(invariants+"/twentieth-c-changed-sources.json");
assert.equal(twentiethC.comparison,"d9e483157e0600b0c3f9a4cce482adc8049966e9");
run("git",["merge-base","--is-ancestor",twentiethC.comparison,"HEAD"]);
assert.deepEqual(changed(continuing.comparison,twentiethC.comparison),continuing.sources,
  "The exact continuing Twentieth B comparison stays in custody.");
const twentyFirstPath=invariants+"/twenty-first-changed-sources.json";
const twentyFirstParent="579fe908f99a1ed99085c3e96a5e3f653e43d466";
if(changed(twentyFirstParent).includes("A\t"+twentyFirstPath)){
  const twentyFirst=read(twentyFirstPath);
  assert.equal(twentyFirst.comparison,twentyFirstParent);
  run("git",["merge-base","--is-ancestor",twentyFirstParent,"HEAD"]);
  assert.deepEqual(changed(twentiethC.comparison,twentyFirstParent),twentiethC.sources,
    "The Twentieth C manifest remains pinned to the operative predecessor.");
  const continuingPath=invariants+"/continuing-twenty-first-changed-sources.json";
  const opening="7c47d7fd220c70b8cf719f6f73df53a7ae67416f";
  if(changed(twentyFirstParent).includes("A\t"+continuingPath)){
    const continuingFirst=read(continuingPath);
    assert.equal(continuingFirst.comparison,opening);
    run("git",["merge-base","--is-ancestor",opening,"HEAD"]);
    assert.deepEqual(changed(twentyFirstParent,opening),twentyFirst.sources,
      "The opening Twenty-First manifest stays pinned.");
    const manifoldPath=invariants+"/twenty-first-manifold-changed-sources.json";
    if(changed(opening).includes("A\t"+manifoldPath)){
      const manifold=read(manifoldPath);
      assert.equal(manifold.comparison,"9004965a38256989fd43fe004f97ba5542e96166");
      run("git",["merge-base","--is-ancestor",manifold.comparison,"HEAD"]);
      assert.deepEqual(changed(opening,manifold.comparison),continuingFirst.sources,
        "The exact installed Continuing Twenty-First retains its own manifest.");
      const twentySecondPath=invariants+"/twenty-second-changed-sources.json";
      if(changed(manifold.comparison).includes("A\t"+twentySecondPath)){
        const twentySecond=read(twentySecondPath);
        assert.equal(twentySecond.comparison,"c12d5b3574b597d9a8cc7ca3ccd0f2c1658c141f");
        run("git",["merge-base","--is-ancestor",twentySecond.comparison,"HEAD"]);
        assert.deepEqual(changed(manifold.comparison,twentySecond.comparison),manifold.sources,
          "The exact completed Twenty-First keeps its manifold source manifest.");
        const twentyThirdPath=invariants+"/twenty-third-changed-sources.json";
        if(changed(twentySecond.comparison).includes("A\t"+twentyThirdPath)){
          const twentyThird=read(twentyThirdPath);
          assert.equal(twentyThird.comparison,"b559d6b634e8ce4e8f7a629627a9aaa386ce8c3d");
          run("git",["merge-base","--is-ancestor",twentyThird.comparison,"HEAD"]);
          assert.deepEqual(changed(twentySecond.comparison,twentyThird.comparison),twentySecond.sources,
            "The exact completed Twenty-Second keeps its source manifest.");
          const claspedPath=invariants+"/twenty-third-clasped-changed-sources.json";
          if(changed(twentyThird.comparison).includes("A\t"+claspedPath)){
            const clasped=read(claspedPath);
            assert.equal(clasped.comparison,"61c4a9db811f64c39d3261eb55a35ede94cae6e1");
            run("git",["merge-base","--is-ancestor",clasped.comparison,"HEAD"]);
            assert.deepEqual(changed(twentyThird.comparison,clasped.comparison),twentyThird.sources,
              "The original Twenty-Third candidate keeps its own manifest.");
            const theatrePath=invariants+"/twenty-fourth-changed-sources.json";
            if(changed(clasped.comparison).includes("A\t"+theatrePath)){
              const theatre=read(theatrePath);
              assert.equal(theatre.comparison,"230349afeb5e81efec587df06f311aca1bfff50e");
              run("git",["merge-base","--is-ancestor",theatre.comparison,"HEAD"]);
              assert.deepEqual(changed(clasped.comparison,theatre.comparison),clasped.sources,
                "The completed Twenty-Third supplement keeps its source manifest.");
              const groundwardPath=invariants+"/twenty-fifth-groundward-return-changed-sources.json";
              const groundward=changed(theatre.comparison).includes("A\t"+groundwardPath)?read(groundwardPath):null;
              if(groundward){
                assert.equal(groundward.comparison,"9914ca01bba8cb88befb4fda3c0f2eb3198c7060");
                run("git",["merge-base","--is-ancestor",groundward.comparison,"HEAD"]);
                const correctivePath=invariants+"/twenty-fifth-shellhouse-correction-changed-sources.json";
                const corrective=changed(groundward.comparison).includes("A\t"+correctivePath)?read(correctivePath):null;
                if(corrective){
                  assert.equal(corrective.comparison,"471fdb31fc2e451c436d29f2acaebbf37cba9e51");
                  run("git",["merge-base","--is-ancestor",corrective.comparison,"HEAD"]);
                  const coursePath=invariants+"/twenty-fifth-ordinary-operationing-changed-sources.json";
                  const course=changed(corrective.comparison).includes("A\t"+coursePath)?read(coursePath):null;
                  if(course){
                    assert.equal(course.comparison,"5794cfbf6ecd9ba49c82dbdbf49ebe42cbc3fe65");
                    run("git",["merge-base","--is-ancestor",course.comparison,"HEAD"]);
                    const restPath=invariants+"/twenty-fifth-at-rest-changed-sources.json";
                    const rest=changed(course.comparison).includes("A\t"+restPath)?read(restPath):null;
                    if(rest){
                      assert.equal(rest.comparison,"dbd115caa55e79dda019b604e2850923f3475666");
                      run("git",["merge-base","--is-ancestor",rest.comparison,"HEAD"]);
                      const alignmentPath=invariants+"/twenty-fifth-alignment-changed-sources.json";
                      const alignment=changed(rest.comparison).includes("A\t"+alignmentPath)?read(alignmentPath):null;
                      if(alignment){
                        assert.equal(alignment.comparison,"ca2a4206822bf51a0c72dfc3dbf5e303155ab3df");
                        run("git",["merge-base","--is-ancestor",alignment.comparison,"HEAD"]);
                        const illustriousPath=invariants+"/twenty-fifth-illustrious-changed-sources.json";
                        const illustrious=changed(alignment.comparison).includes("A\t"+illustriousPath)?read(illustriousPath):null;
                        if(illustrious){
                          assert.equal(illustrious.comparison,"522502a00588f59563d309b5babcad48f09ed4c5");
                          run("git",["merge-base","--is-ancestor",illustrious.comparison,"HEAD"]);
                          const collarPath=invariants+"/twenty-fifth-collar-changed-sources.json";
                          const collar=changed(illustrious.comparison).includes("A\t"+collarPath)?read(collarPath):null;
                          if(collar){
                            if(mode!=="preflight")
                              run(process.execPath,[atlas+"/engineering-storybooking/follow-the-material/steering/verify-next.mjs"]);
                            assert.equal(collar.comparison,"dbd09e8318b15bbd81f9c02b47007dc1fa90a9fa");
                            run("git",["merge-base","--is-ancestor",collar.comparison,"HEAD"]);
                            const closingPath=invariants+"/twenty-fifth-closing-changed-sources.json";
                            const closing=changed(collar.comparison).includes("A\t"+closingPath)?read(closingPath):null;
                            if(closing){
                              assert.equal(closing.comparison,"1e5259ecb560e34f855d3ec681cb9cdde383d1f8");
                              run("git",["merge-base","--is-ancestor",closing.comparison,"HEAD"]);
                              const surfacesPath=invariants+"/twenty-fifth-instrumented-surfacings-changed-sources.json";
                              const surfaces=changed(closing.comparison).includes("A\t"+surfacesPath)?read(surfacesPath):null;
                              if(surfaces){
                                assert.equal(surfaces.comparison,"adc35a77e6263dfbfbbf17a951c48d54bb5218df");
                                run("git",["merge-base","--is-ancestor",surfaces.comparison,"HEAD"]);
                                const jointsPath=invariants+"/twenty-fifth-three-joints-changed-sources.json";
                                const joints=changed(surfaces.comparison).includes("A\t"+jointsPath)?read(jointsPath):null;
                                if(joints){
                                  assert.equal(joints.comparison,"73f7747a4427c58a756621a2211dbeda61961ccb");
                                  run("git",["merge-base","--is-ancestor",joints.comparison,"HEAD"]);
                                  const harborPath=invariants+"/twenty-fifth-harbor-mouthing-changed-sources.json";
                                  const harbor=changed(joints.comparison).includes("A\t"+harborPath)?read(harborPath):null;
                                  if(harbor){
                                    assert.equal(harbor.comparison,"040e259b9a2e7bdc5a96837ae33fe1a9f8c2219e");
                                    run("git",["merge-base","--is-ancestor",harbor.comparison,"HEAD"]);
                                    const gaugePath=invariants+"/twenty-fifth-harbor-gauge-changed-sources.json";
                                    const gauge=changed(harbor.comparison).includes("A\t"+gaugePath)?read(gaugePath):null;
                                    if(gauge){
                                      assert.equal(gauge.comparison,"39f177296bf206d5375bf3638f2867f20c6f06dc");
                                      run("git",["merge-base","--is-ancestor",gauge.comparison,"HEAD"]);
                                      const sevenPath=invariants+"/twenty-fifth-seven-at-rest-changed-sources.json";
                                      const seven=changed(gauge.comparison).includes("A\t"+sevenPath)?read(sevenPath):null;
                                      if(seven){
                                        assert.equal(seven.comparison,"4f683901b5c770b91cef03aa1161b1483d4aa4f9");
                                        run("git",["merge-base","--is-ancestor",seven.comparison,"HEAD"]);
                                        const hornPath=invariants+"/twenty-fifth-horn-tail-changed-sources.json";
                                        const horn=changed(seven.comparison).includes("A\t"+hornPath)?read(hornPath):null;
                                        if(horn){
                                          assert.equal(horn.comparison,"086dcd564799f214802fd50777284bb29215e184");
                                          run("git",["merge-base","--is-ancestor",horn.comparison,"HEAD"]);
                                          const computatoriumPath=invariants+"/twenty-sixth-changed-sources.json";
                                          const computatorium=changed(horn.comparison).includes("A\t"+computatoriumPath)
                                            ? read(computatoriumPath) : null;
                                          if(computatorium){
                                            assert.equal(computatorium.comparison,"f7801b4a126842e98e002dd0a997bd239efbdea7");
                                            run("git",["merge-base","--is-ancestor",computatorium.comparison,"HEAD"]);
                                            const supplementalPath=invariants+"/twenty-sixth-supplemental-changed-sources.json";
                                            const supplemental=changed(computatorium.comparison).includes("A\t"+supplementalPath)
                                              ? read(supplementalPath) : null;
                                            if(supplemental){
                                              assert.equal(supplemental.comparison,"83f3fdb7a1fa2192efa78f643cfa22f4887d13a4");
                                              run("git",["merge-base","--is-ancestor",supplemental.comparison,"HEAD"]);
                                              const correctivePath=invariants+"/twenty-sixth-corrective-changed-sources.json";
                                              const corrective=changed(supplemental.comparison).includes("A\t"+correctivePath)
                                                ? read(correctivePath) : null;
                                              if(corrective){
                                                assert.equal(corrective.comparison,"44199fd55f2fe1d340c7efa11c9a9f2e02bf7b0c");
                                                run("git",["merge-base","--is-ancestor",corrective.comparison,"HEAD"]);
                                                const aligningPath=invariants+"/twenty-sixth-aligning-changed-sources.json";
                                                const aligning=changed(corrective.comparison).includes("A\t"+aligningPath)
                                                  ? read(aligningPath) : null;
                                                if(aligning){
                                                  assert.equal(aligning.comparison,"4eb215fcaf5164a08ca1ae49ebdd7c423e7afd79");
                                                  run("git",["merge-base","--is-ancestor",aligning.comparison,"HEAD"]);
                                                  const fitmentPath=invariants+"/twenty-sixth-fitmenting-changed-sources.json";
                                                  const fitment=changed(aligning.comparison).includes("A\t"+fitmentPath)
                                                    ? read(fitmentPath) : null;
                                                  if(fitment){
                                                    assert.equal(fitment.comparison,"e26b7ce2a8c25c2fced658d93a686b77adb5dc9e");
                                                    run("git",["merge-base","--is-ancestor",fitment.comparison,"HEAD"]);
                                                    const roadPath=invariants+"/twenty-sixth-road-changed-sources.json";
                                                    const road=changed(fitment.comparison).includes("A\t"+roadPath)
                                                      ? read(roadPath) : null;
                                                    if(road){
                                                      assert.equal(road.comparison,"b8372b5e6008ad7385203bea16fdde6be0791152");
                                                      run("git",["merge-base","--is-ancestor",road.comparison,"HEAD"]);
                                                      const aperturePath=invariants+"/gobs-aperture-changed-sources.json";
                                                      const aperture=changed(road.comparison).includes("A	"+aperturePath)
                                                        ? read(aperturePath) : null;
                                                      if(aperture){
                                                        assert.equal(aperture.comparison,"0adbe141d7bc53e76a6664316d156e38ccce4e80");
                                                        run("git",["merge-base","--is-ancestor",aperture.comparison,"HEAD"]);
                                                        const waistbandPath=invariants+"/gobs-waistband-changed-sources.json";
                                                        const waistband=changed(aperture.comparison).includes("A\t"+waistbandPath)
                                                          ? read(waistbandPath) : null;
                                                        if(waistband){
                                                          assert.equal(waistband.comparison,"7e106b327365ca8bdb0aa2cc971389ad6872f9ad");
                                                          run("git",["merge-base","--is-ancestor",waistband.comparison,"HEAD"]);
                                                          const inauguralPath=invariants+"/gobs-inaugural-changed-sources.json";
                                                          const inaugural=changed(waistband.comparison).includes("A\t"+inauguralPath)
                                                            ? read(inauguralPath) : null;
                                                          if(inaugural){
                                                            assert.equal(inaugural.comparison,"93dc8d7b0835844d3c61d29c2f04312f4631beb4");
                                                            run("git",["merge-base","--is-ancestor",inaugural.comparison,"HEAD"]);
                                                            const ribbonPath=invariants+"/gobs-ribbon-changed-sources.json";
                                                            const ribbon=changed(inaugural.comparison).includes("A\t"+ribbonPath)
                                                              ? read(ribbonPath) : null;
                                                            if(ribbon){
                                                              assert.equal(ribbon.comparison,"52eb4e39453958f4866d2adf42a497f9cd50701d");
                                                              run("git",["merge-base","--is-ancestor",ribbon.comparison,"HEAD"]);
                                                              const fifthPath=invariants+"/gobs-fifth-changed-sources.json";
                                                              const fifth=changed(ribbon.comparison).includes("A\t"+fifthPath)
                                                                ? read(fifthPath) : null;
                                                              if(fifth){
                                                                assert.equal(fifth.comparison,"921496425d6c570571f5559290456a8c2b869aec");
                                                                run("git",["merge-base","--is-ancestor",fifth.comparison,"HEAD"]);
                                                                const sixthPath=invariants+"/gobs-sixth-changed-sources.json";
                                                                const sixth=changed(fifth.comparison).includes("A\t"+sixthPath)
                                                                  ? read(sixthPath) : null;
                                                                if(sixth){
                                                                  assert.equal(sixth.comparison,"38bd0b490124a7bf8c1ddbbd245690b9004c46b5");
                                                                  run("git",["merge-base","--is-ancestor",sixth.comparison,"HEAD"]);
                                                                  const seventhPath=invariants+"/gobs-seventh-changed-sources.json";
                                                                  const seventh=changed(sixth.comparison).includes("A\t"+seventhPath)
                                                                    ? read(seventhPath) : null;
                                                                  if(seventh){
                                                                    assert.equal(seventh.comparison,"c4d15c5e528ae13aa258f1a447caeb2fb0679df6");
                                                                    run("git",["merge-base","--is-ancestor",seventh.comparison,"HEAD"]);
                                                                    const soundingPath=invariants+"/gobs-sounding-changed-sources.json";
                                                                    const sounding=changed(seventh.comparison).includes("A\t"+soundingPath)
                                                                      ? read(soundingPath) : null;
                                                                    if(sounding){
                                                                      assert.equal(sounding.comparison,"c9224e1b9ce5f36bb2e1a6165951c86906621964");
                                                                      run("git",["merge-base","--is-ancestor",sounding.comparison,"HEAD"]);
                                                                      const round27Path=invariants+"/gobs-round27-changed-sources.json";
                                                                      const round27=changed(sounding.comparison).includes("A\t"+round27Path)
                                                                        ? read(round27Path) : null;
                                                                      if(round27){
                                                                        assert.equal(round27.comparison,"c785cd4f95f10d829dca9dc2e544bdff63ffaa86");
                                                                        run("git",["merge-base","--is-ancestor",round27.comparison,"HEAD"]);
                                                                        const reStandingPath=invariants+"/gobs-re-standing-changed-sources.json";
                                                                        const reStanding=changed(round27.comparison).includes("A\t"+reStandingPath)
                                                                          ? read(reStandingPath) : null;
                                                                        if(reStanding){
                                                                          assert.equal(reStanding.comparison,"fb962df8822b5d4834be3fea166047ef3c51cdb7");
                                                                          run("git",["merge-base","--is-ancestor",reStanding.comparison,"HEAD"]);
                                                                          const arrowsPath=invariants+"/gobs-two-arrows-changed-sources.json";
                                                                          const arrows=changed(reStanding.comparison).includes("A\t"+arrowsPath)
                                                                            ? read(arrowsPath) : null;
                                                                          if(arrows){
                                                                            assert.equal(arrows.comparison,"c810f1e7214b1aece0d82a61c4e559bd07200ee3");
                                                                            run("git",["merge-base","--is-ancestor",arrows.comparison,"HEAD"]);
                                                                            const originatingPath=invariants+"/gobs-twenty-eighth-changed-sources.json";
                                                                            const originating=changed(arrows.comparison).includes("A\t"+originatingPath)
                                                                              ? read(originatingPath) : null;
                                                                            if(originating){
                                                                              assert.equal(originating.comparison,"eb79639e61619a95a1b619cf81fec75508832ec7");
                                                                              run("git",["merge-base","--is-ancestor",originating.comparison,"HEAD"]);
                                                                              const volumesPath=invariants+"/gobs-twenty-eighth-supplemental-sources.json";
                                                                              const volumes=changed(originating.comparison).includes("A\t"+volumesPath)
                                                                                ? read(volumesPath) : null;
                                                                              if(volumes){
                                                                                assert.equal(volumes.comparison,"d4c065464fc494e1a7265e148e2301e5892a4ec0");
                                                                                run("git",["merge-base","--is-ancestor",volumes.comparison,"HEAD"]);
                                                                                const stringingPath=invariants+"/gobs-twenty-eighth-stringing-sources.json";
                                                                                const stringing=changed(volumes.comparison).includes("A\t"+stringingPath)
                                                                                  ? read(stringingPath) : null;
                                                                                if(stringing){
                                                                                  assert.equal(stringing.comparison,"6e1b052d4fb1b1e853d7f77745620b302f76395b");
                                                                                  run("git",["merge-base","--is-ancestor",stringing.comparison,"HEAD"]);
                                                                                  const regionalPath=invariants+"/gobs-twenty-eighth-regional-sources.json";
                                                                                  const regional=changed(stringing.comparison).includes("A\t"+regionalPath)
                                                                                    ? read(regionalPath) : null;
                                                                                  if(regional){
                                                                                    assert.equal(regional.comparison,"ffc7b8de71f55165f14a887bb7c3415dbc220e52");
                                                                                    run("git",["merge-base","--is-ancestor",regional.comparison,"HEAD"]);
                                                                                    const custodyPath=invariants+"/gobs-twenty-eighth-re-standing-sources.json";
                                                                                    const custody=changed(regional.comparison).includes("A\t"+custodyPath)
                                                                                      ? read(custodyPath) : null;
                                                                                    if(custody){
                                                                                      assert.equal(custody.comparison,"a3065f7c4ce4640dd750e935dab9e86794948e9b");
                                                                                      run("git",["merge-base","--is-ancestor",custody.comparison,"HEAD"]);
                                                                                      const seatedPath=invariants+"/gobs-bill-fourteen-seat-sources.json";
                                                                                      const seated=changed(custody.comparison).includes("A\t"+seatedPath)
                                                                                        ? read(seatedPath) : null;
                                                                                      if(seated){
                                                                                        assert.equal(seated.comparison,"b7626d36a3605f56e293aa49ecbb50a5939eebc4");
                                                                                        run("git",["merge-base","--is-ancestor",seated.comparison,"HEAD"]);
                                                                                        assert.deepEqual(changed(seated.comparison),seated.sources,
                                                                                          "Bill Fourteenth’s seated section matches its exact source inventory.");
                                                                                      }
                                                                                      assert.deepEqual(changed(custody.comparison,seated?.comparison),custody.sources,
                                                                                        "The regional custody and responsive IN-VOLUMING match their exact source inventory.");
                                                                                    }
                                                                                    assert.deepEqual(changed(regional.comparison,custody?.comparison),regional.sources,
                                                                                      "The regional SEVENTH matches its exact source inventory.");
                                                                                  }
                                                                                  assert.deepEqual(changed(stringing.comparison,regional?.comparison),stringing.sources,
                                                                                    "The Stringing addendum matches its exact source inventory.");
                                                                                }
                                                                                assert.deepEqual(changed(volumes.comparison,stringing?.comparison),volumes.sources,
                                                                                  "The supplemental Twenty-Eighth matches its exact source inventory.");
                                                                              }
                                                                              assert.deepEqual(changed(originating.comparison,volumes?.comparison),originating.sources,
                                                                                "The originating Twenty-Eighth matches its exact source inventory.");
                                                                            }
                                                                            assert.deepEqual(changed(arrows.comparison,originating?.comparison),arrows.sources,
                                                                              "Two Arrows matches its exact source inventory.");
                                                                          }
                                                                          assert.deepEqual(changed(reStanding.comparison,arrows?.comparison),reStanding.sources,
                                                                            "The Twenty-Seventh RE-STANDING matches its exact source inventory.");
                                                                        }
                                                                        assert.deepEqual(changed(round27.comparison,reStanding?.comparison),round27.sources,
                                                                          "The 27th Round matches its exact source inventory.");
                                                                      }
                                                                      assert.deepEqual(changed(sounding.comparison,round27?.comparison),sounding.sources,
                                                                        "The Sounding course matches its exact source inventory.");
                                                                    }
                                                                    assert.deepEqual(changed(seventh.comparison,sounding?.comparison),seventh.sources,
                                                                      "The Seventh constituted course matches its exact source inventory.");
                                                                  }
                                                                  assert.deepEqual(changed(sixth.comparison,seventh?.comparison),sixth.sources,
                                                                    "The Sixth finite Ribbon course matches its exact source inventory.");
                                                                }
                                                                assert.deepEqual(changed(fifth.comparison,sixth?.comparison),fifth.sources,
                                                                  "The Fifth ordinary course matches its exact source inventory.");
                                                              }
                                                              assert.deepEqual(changed(ribbon.comparison,fifth?.comparison),ribbon.sources,
                                                                "The Ribbonating correction matches its exact source inventory.");
                                                            }
                                                            assert.deepEqual(changed(inaugural.comparison,ribbon?.comparison),inaugural.sources,
                                                              "The inaugural correction matches its exact source inventory.");
                                                          }
                                                          assert.deepEqual(changed(waistband.comparison,inaugural?.comparison),waistband.sources,
                                                            "The Gobs Waistband correction matches its exact source inventory.");
                                                        }
                                                        assert.deepEqual(changed(aperture.comparison,waistband?.comparison),aperture.sources,
                                                          "The first Gobs aperture correction matches its exact source inventory.");
                                                      }
                                                      assert.deepEqual(changed(road.comparison,aperture?.comparison),road.sources,
                                                        "The Road-to-HEEx candidate matches the exact source inventory.");
                                                    }
                                                    assert.deepEqual(changed(fitment.comparison,road?.comparison),fitment.sources,
                                                      "The constitutional Fitmentings match the exact source inventory.");
                                                  }
                                                  assert.deepEqual(changed(aligning.comparison,fitment?.comparison),aligning.sources,
                                                    "The ordinary Aligning-Menting matches its exact source inventory.");
                                                }
                                                assert.deepEqual(changed(corrective.comparison,aligning?.comparison),corrective.sources,
                                                  "The Twenty-Sixth corrective composition matches its exact source inventory.");
                                              }
                                              assert.deepEqual(changed(supplemental.comparison,corrective?.comparison),supplemental.sources,
                                                "The Twenty-Sixth supplement matches its exact source inventory.");
                                            }
                                            assert.deepEqual(changed(computatorium.comparison,supplemental?.comparison),computatorium.sources,
                                              "The Twenty-Sixth matches its exact source inventory.");
                                          }
                                          assert.deepEqual(changed(horn.comparison,computatorium?.comparison),horn.sources,
                                            "Horn TUNNELING matches its exact source inventory.");
                                        }
                                        assert.deepEqual(changed(seven.comparison,horn?.comparison),seven.sources,
                                          "SEVEN THROUGH AT REST matches its exact source inventory.");
                                      }
                                      assert.deepEqual(changed(gauge.comparison,seven?.comparison),gauge.sources,
                                        "The Twenty-Fifth reciprocal Horn and Gauge match their exact source inventory.");
                                    }
                                    assert.deepEqual(changed(harbor.comparison,gauge?.comparison),harbor.sources,
                                      "The Twenty-Fifth Mouthing matches its exact source inventory.");
                                  }
                                  assert.deepEqual(changed(joints.comparison,harbor?.comparison),joints.sources,
                                    "The Twenty-Fifth three-joint work matches its exact source inventory.");
                                }
                                assert.deepEqual(changed(surfaces.comparison,joints?.comparison),surfaces.sources,
                                  "The Twenty-Fifth instrumented Surfacings match their exact source inventory.");
                              }
                              assert.deepEqual(changed(closing.comparison,surfaces?.comparison),closing.sources,
                                "The closing Twenty-Fifth matches its exact source inventory.");
                              if(mode!=="preflight")
                                run(process.execPath,[atlas+"/engineering-storybooking/follow-the-material/steering/verify-restep.mjs","--verify-closing-record"]);
                            }
                            assert.deepEqual(changed(collar.comparison,closing?.comparison),collar.sources,
                              "The Twenty-Fifth Collar registration matches its exact source inventory.");
                          }
                          assert.deepEqual(changed(illustrious.comparison,collar?.comparison),illustrious.sources,
                            "The Illustrious Twenty-Fifth matches its exact source inventory.");
                        }
                        assert.deepEqual(changed(alignment.comparison,illustrious?.comparison),alignment.sources,
                          "The Twenty-Fifth constitutional aligningmenting matches its source inventory.");
                      }
                      assert.deepEqual(changed(rest.comparison,alignment?.comparison),rest.sources,
                        "The Twenty-Fifth AT REST witness keeps its bounded source inventory.");
                    }
                    assert.deepEqual(changed(course.comparison,rest?.comparison),course.sources,
                      "The continuing Twenty-Fifth ordinary Operationing keeps its bounded source inventory.");
                  }
                  assert.deepEqual(changed(corrective.comparison,course?.comparison),corrective.sources,
                    "The original Twenty-Fifth Shellhouse correction keeps its bounded source inventory.");
                }
                assert.deepEqual(changed(groundward.comparison,corrective?.comparison),groundward.sources,
                  "The original Twenty-Fifth Groundward Return keeps its bounded source inventory.");
              }
              const inheritedHead=groundward?.comparison;
              assert.deepEqual(changed(theatre.comparison,inheritedHead),theatre.sources,
                "The Twenty-Fourth changes match their exact source manifest.");
              const conjointPath=invariants+"/twenty-fourth-conjoint-changed-sources.json";
              if(changed(theatre.comparison).includes("A\t"+conjointPath)){
                const conjoint=read(conjointPath);
                assert.equal(conjoint.comparison,"b1d0a2ca064689259d4c23ec1d1315f010466eaa");
                run("git",["merge-base","--is-ancestor",conjoint.comparison,"HEAD"]);
                const inherited=JSON.parse(run("git",["show",conjoint.comparison+":"+theatrePath],{capture:true}));
                assert.deepEqual(changed(theatre.comparison,conjoint.comparison),inherited.sources,
                  "The exact Sheet checkpoint retains its complete original inventory.");
                assert.deepEqual(changed(conjoint.comparison,inheritedHead),conjoint.sources,
                  "The conjoint Diorama changes match their exact source manifest.");
                const surfacingPath=invariants+"/twenty-fourth-reliable-surfacings-changed-sources.json";
                if(changed(conjoint.comparison).includes("A\t"+surfacingPath)){
                  const surfacing=read(surfacingPath);
                  assert.equal(surfacing.comparison,"6d083e69d33d1940525a218bf66f4b606f334e12");
                  run("git",["merge-base","--is-ancestor",surfacing.comparison,"HEAD"]);
                  const priorConjoint=JSON.parse(run("git",["show",surfacing.comparison+":"+conjointPath],{capture:true}));
                  assert.deepEqual(changed(conjoint.comparison,surfacing.comparison),priorConjoint.sources,
                    "The verified conjoint Diorama retains its exact inventory.");
                  assert.deepEqual(changed(surfacing.comparison,inheritedHead),surfacing.sources,
                    "The Reliable Surfacings match their exact changed-source inventory.");
                }
              }
            }else{
              assert.deepEqual(changed(clasped.comparison),clasped.sources,
                "The CLASPED supplement matches its own source manifest.");
            }
          }else{
            assert.deepEqual(changed(twentyThird.comparison),twentyThird.sources,
              "The Twenty-Third changes match their own manifest.");
          }
        }else{
          assert.deepEqual(changed(twentySecond.comparison),twentySecond.sources,
            "The Twenty-Second changes match their own manifest.");
        }
      }else{
        assert.deepEqual(changed(manifold.comparison),manifold.sources,
          "The manifold candidate changes match their own manifest.");
      }
    }else{
      assert.deepEqual(changed(opening),continuingFirst.sources,
        "The continuing candidate changes match their own manifest.");
    }
  }else{
    assert.deepEqual(changed(twentyFirstParent),twentyFirst.sources,
      "The Twenty-First candidate changes match their own manifest.");
  }
}else{
  assert.deepEqual(changed(twentiethC.comparison),twentiethC.sources,
    "Twentieth C changes match their own manifest.");
}
run("git",["merge-base","--is-ancestor",twentyFirstParent,engineeringHead]);
assert.deepEqual(changed(twentyFirstParent,engineeringHead),[
  "A\tdocs/engineering/retreading-engineering-mobs.md",
  "M\tAGENTS.md",
  "M\t"+invariants+"/eighteenth-conformity.mjs"
],"The exact Engineering succession retains its original three-path inventory.");

const threshold=read("priv/grounding/twentieth/twentieth-c-relationings.json");
assert.equal(threshold.revision,twentiethC.comparison);
run("git",["diff","--exit-code",threshold.revision,"--",...Object.values(threshold.inputs)]);
const continuity=read("priv/grounding/twentieth/continuing-relationings.json").source;
assert.equal(continuity.revision,continuing.comparison);
const {revision,rendering,...retainedInputs}=continuity;
run("git",["cat-file","-e",revision+":"+rendering]);
run("git",["diff","--exit-code",revision,"--",...Object.values(retainedInputs)]);
for(const record of preserve){
  const blob=run("git",["rev-parse","--verify",record.revision+":"+record.path],{capture:true}).trim();
  assert.equal(blob,record.blob,record.path);
}
run("git",["diff","--exit-code",predecessor,nineteenth.comparison,"--",...historical.map(record=>record.path)]);
run("git",["diff","--exit-code",predecessor,"--",...historical.filter(record=>!supersededMorphology.has(record.path)).map(record=>record.path),
  invariants+"/expectations.json",invariants+"/seventeenth-f-protection-register.json",
  invariants+"/seventeenth-f-conformity.mjs",atlas+"/seventeenth-f-ledger.json",atlas+"/seventeenth-f-viewer.json"]);
run(process.execPath,[atlas+"/eighteenth-filing.mjs","--check"]);
run(process.execPath,[atlas+"/nineteenth-registration.mjs"]);
run(process.execPath,[atlas+"/twentieth-sources.mjs"]);
run(process.execPath,[atlas+"/twentieth-b-sources.mjs"]);
run(process.execPath,[atlas+"/twentieth-b-continuing-sources.mjs"]);
run(process.execPath,[atlas+"/twentieth-c-sources.mjs"]);

if(mode==="local"||mode==="postflight"){
  const scratch=mkdtempSync(join(tmpdir(),"psm-eighteenth-inherited-"));
  try{
    run("git",["clone","--quiet","--shared","--no-checkout",root,scratch]);
    run("git",["checkout","--quiet","--detach",predecessor],{cwd:scratch});
    run(process.execPath,[invariants+"/seventeenth-f-conformity.mjs",mode,governance],{cwd:scratch});
  }finally{
    rmSync(scratch,{recursive:true,force:true});
  }
  run(process.execPath,["--test","test/js/eighteenth_filing_test.mjs"]);
}
if(mode==="phoenix") run(process.execPath,["test/browser/eighteenth_machine.mjs"]);
console.log("Eighteenth conformity · "+mode+" evidence. Human Furnishing acceptance is separate.");
