import assert from "node:assert/strict";
import {spawnSync} from "node:child_process";
import {mkdtempSync, readFileSync, rmSync} from "node:fs";
import {tmpdir} from "node:os";
import {join} from "node:path";
import {fileURLToPath} from "node:url";

const root = fileURLToPath(new URL("../../../", import.meta.url));
const invariants = "docs/architecture/constitutional-invariants";
const atlas = "docs/architecture/inspectioning/one-working-machine";
const predecessor = "d97abd638e9f83c5d45fe5e491b0fd50e2e7fcba";
const governance = "885e34efa6288e259414961ed10263298ea3e01a";
const mode = process.argv[2] ?? "preflight";
const target = process.argv[3] ?? governance;
const read = name => JSON.parse(readFileSync(new URL(`./${name}.json`, import.meta.url)));

function run(program, args, {cwd = root, env = process.env, capture = false} = {}) {
  const result = spawnSync(program, args, {cwd, env, stdio: capture ? "pipe" : "inherit", encoding: "utf8"});
  if (result.error) throw result.error;
  assert.equal(result.status, 0, result.stderr || `${program} ${args.join(" ")}`);
  return result.stdout;
}

function validate(register) {
  assert.equal(register.predecessor, predecessor);
  assert.equal(register.governance, governance);
  assert.equal(register.humanAcceptance, "HELD", "Human acceptance requires its own appointment");
  const ids = Array.from({length: 20}, (_, index) => `17B-${String(index + 1).padStart(2, "0")}`);
  assert.deepEqual(register.gates.map(row => row.id), ids);
  for (const row of register.gates) {
    for (const key of ["appointment", "mathematics", "implementation", "occupiedSupport", "authority", "evidence", "remaining"])
      assert.ok(typeof row[key] === "string" && row[key].trim().length > 0, `${row.id}: ${key}`);
    assert.ok(["witnessed-in-scope", "bounded-partial", "unfurnished"].includes(row.disposition), row.id);
  }
}

assert.ok(["preflight", "local", "postflight", "phoenix"].includes(mode));
assert.equal(target, governance, "Exact governing comparison required");
const register = read("seventeenth-b-protection-register");
validate(register);
const omission = structuredClone(register);
omission.gates.splice(7, 1);
assert.throws(() => validate(omission), /deep-equal/);
assert.throws(() => validate({...register, humanAcceptance: "passed by a test"}), /own appointment/);

run("git", ["merge-base", "--is-ancestor", predecessor, "HEAD"]);
run("git", ["merge-base", "--is-ancestor", governance, "HEAD"]);
run("git", ["diff", "--exit-code", predecessor, "--", "AGENTS.md",
  "giraffe/PSM-MORPHOLOGY-AND-AGENT-RULES.md",
  `${invariants}/seventeenth-protection-register.json`, `${invariants}/seventeenth-conformity.mjs`,
  `${invariants}/seventeenth-changed-sources.json`, `${invariants}/round-seventeen.md`,
  `${atlas}/seventeenth-purchase-authority.json`, `${atlas}/seventeenth-purchase.mjs`,
  `${atlas}/seventeenth-succession.mjs`, `${atlas}/seventeenth-joints.md`,
  "lib/public_situation_machine_turn_zero/architecture/tenth_material/seventeenth_turn.ex",
  "lib/public_situation_machine_turn_zero/grounding/seventeenth_reference.ex",
  `${invariants}/sixteenth-protection-register.json`, `${invariants}/sixteenth-conformity.mjs`,
  `${invariants}/sixteenth-changed-sources.json`, `${invariants}/round-sixteen.md`,
  `${atlas}/sixteenth-approach.json`, `${atlas}/sixteenth-geometry.mjs`, `${atlas}/sixteenth-offices.mjs`,
  `${invariants}/fifteenth-protection-register.json`, `${invariants}/fifteenth-conformity.mjs`,
  `${invariants}/fifteenth-changed-sources.json`, `${invariants}/round-fifteen.md`,
  `${invariants}/fourteenth-protection-register.json`, `${invariants}/fourteenth-conformity.mjs`,
  `${invariants}/constructioning-gate.mjs`, `${invariants}/expectations.json`,
  `${invariants}/browser-constitution.mjs`, `${invariants}/verify-constitution.mjs`,
  `${atlas}/composition.json`, `${atlas}/fifteenth-contraption-authority.json`,
  `${atlas}/fifteenth-toy-box.mjs`, `${atlas}/fourteenth-geometry-authority.json`,
  "lib/public_situation_machine_turn_zero/architecture/fifteenth_contraption.ex"]);

const changes = read("seventeenth-b-changed-sources");
assert.equal(changes.comparison, predecessor);
const actual = run("git", ["diff", "--name-status", "--no-renames", predecessor, "--"], {capture: true})
  .trim().split("\n").sort();
assert.deepEqual(actual, changes.sources, "Exact Seventeenth B changed-source inventory differs");

if (mode === "local" || mode === "postflight") {
  const scratch = mkdtempSync(join(tmpdir(), "psm-seventeenth-b-inherited-"));
  try {
    run("git", ["clone", "--quiet", "--shared", "--no-checkout", root, scratch]);
    run("git", ["checkout", "--quiet", "--detach", predecessor], {cwd: scratch});
    run(process.execPath, [`${invariants}/seventeenth-conformity.mjs`, mode, governance], {cwd: scratch});
  } finally {
    rmSync(scratch, {recursive: true, force: true});
  }
}

if (mode === "postflight") {
  run(process.execPath, [`${atlas}/seventeenth-b-at-rest-plates.mjs`, "--check"]);
  run(process.execPath, [`${atlas}/seventeenth-b-support-plate.mjs`, "--check"]);
  run(process.execPath, ["--test", "test/js/seventeenth_b_at_rest_test.mjs",
    "test/js/seventeenth_b_perspectives_test.mjs", "test/js/seventeenth_b_support_test.mjs"]);
}

if (mode === "phoenix") {
  const {SEVENTEENTH_B_MACHINE_URL: machine, SEVENTEENTH_B_EXPECT_BUILD: build} = process.env;
  assert.ok(machine, "Supply the exact disposable Seventeenth B URL");
  assert.match(build, /^[a-f0-9]{40}$/, "Exact candidate required");
  const inherited = {FOURTEENTH_MACHINE_URL: machine, FOURTEENTH_EXPECT_BUILD: build,
    FOURTEENTH_CHROMIUM_NO_SANDBOX: process.env.SEVENTEENTH_B_CHROMIUM_NO_SANDBOX,
    FIFTEENTH_MACHINE_URL: machine, FIFTEENTH_EXPECT_BUILD: build,
    FIFTEENTH_CHROMIUM_NO_SANDBOX: process.env.SEVENTEENTH_B_CHROMIUM_NO_SANDBOX};
  Object.assign(inherited, {SIXTEENTH_MACHINE_URL: machine, SIXTEENTH_EXPECT_BUILD: build,
    SIXTEENTH_CHROMIUM_NO_SANDBOX: process.env.SEVENTEENTH_B_CHROMIUM_NO_SANDBOX,
    SEVENTEENTH_MACHINE_URL: machine, SEVENTEENTH_EXPECT_BUILD: build,
    SEVENTEENTH_CHROMIUM_NO_SANDBOX: process.env.SEVENTEENTH_B_CHROMIUM_NO_SANDBOX});
  for (const round of ["fourteenth", "fifteenth", "sixteenth", "seventeenth", "seventeenth_b"]) {
    run(process.execPath, [`test/browser/${round}_machine.mjs`], {env: {...process.env, ...inherited}});
  }
}

console.log(`Seventeenth B conformity · ${mode} evidence. Human acceptance remains HELD.`);
