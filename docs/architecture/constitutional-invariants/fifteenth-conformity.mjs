import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { mkdtempSync, readFileSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { fileURLToPath } from "node:url";

const root = fileURLToPath(new URL("../../../", import.meta.url));
const directory = "docs/architecture/constitutional-invariants";
const atlas = "docs/architecture/inspectioning/one-working-machine";
const previous = "6eb74a59378fd2825b587472545d052ab903669f";
const governance = "885e34efa6288e259414961ed10263298ea3e01a";
const register = JSON.parse(readFileSync(new URL("./fifteenth-protection-register.json", import.meta.url)));
const changes = JSON.parse(readFileSync(new URL("./fifteenth-changed-sources.json", import.meta.url)));
const mode = process.argv[2] ?? "preflight";
const comparison = process.argv[3] ?? governance;

function run(program, args, { cwd = root, env = process.env, capture = false } = {}) {
  const result = spawnSync(program, args, { cwd, env, stdio: capture ? "pipe" : "inherit", encoding: "utf8" });
  if (result.error) throw result.error;
  assert.equal(result.status, 0, result.stderr || `${program} ${args.join(" ")}`);
  return result.stdout;
}

function verify(candidate) {
  assert.equal(candidate.predecessor, previous);
  assert.equal(candidate.governance, governance);
  assert.equal(candidate.humanApproval, "pending");
  assert.deepEqual(candidate.gates.map(row => row.id), Array.from({length: 38}, (_, i) =>
    `FIFTEENTH-${String(i + 1).padStart(2, "0")}`));
  for (const row of candidate.gates) {
    for (const key of ["appointment", "mathematics", "implementation", "support", "authority", "positive", "refusal"])
      assert.ok(row[key]?.trim(), `${row.id}: ${key}`);
  }
}

assert.ok(["preflight", "local", "postflight", "phoenix"].includes(mode));
assert.equal(comparison, governance, "Exact governing Engineering comparison required.");
verify(register);
const missingContact = structuredClone(register);
missingContact.gates.splice(15, 1);
assert.throws(() => verify(missingContact), /deep-equal/);
assert.throws(() => verify({ ...register, humanApproval: "approved by tests" }), /pending/);

run("git", ["merge-base", "--is-ancestor", previous, "HEAD"]);
run("git", ["merge-base", "--is-ancestor", governance, "HEAD"]);
run("git", ["diff", "--exit-code", previous, "--",
  `${directory}/fourteenth-protection-register.json`, `${directory}/fourteenth-conformity.mjs`,
  `${directory}/round-fourteen.md`, `${directory}/round.json`, `${directory}/constructioning-gate.mjs`,
  `${directory}/register.json`, `${directory}/ninth-geometry-witness.json`,
  `${atlas}/fourteenth-geometry-authority.json`, `${atlas}/composition.json`,
  `${atlas}/fourteenth-gauge-office.json`, `${atlas}/second-appliance-aligning`,
  `${atlas}/architectural-accounting/architectural-inheritance-ledger.json`]);

assert.equal(changes.comparison, previous, "Exact changed-source predecessor required.");
const actual = run("git", ["diff", "--name-status", "--no-renames", previous, "--"], { capture: true }).trim().split("\n").sort();
assert.deepEqual(actual, changes.sources, "Exact Fifteenth changed-source inventory differs.");

if (mode === "local" || mode === "postflight") {
  const scratch = mkdtempSync(join(tmpdir(), "psm-fifteenth-inherited-"));
  try {
    run("git", ["clone", "--quiet", "--shared", "--no-checkout", root, scratch]);
    run("git", ["checkout", "--quiet", "--detach", previous], { cwd: scratch });
    run(process.execPath, [`${directory}/fourteenth-conformity.mjs`, mode, governance], { cwd: scratch });
  } finally {
    rmSync(scratch, { recursive: true, force: true });
  }
  run(process.execPath, ["--test", "test/js/fifteenth_contraption_test.mjs", "test/js/fifteenth_toy_box_test.mjs"]);
}

if (mode === "phoenix") {
  const machine = process.env.FIFTEENTH_MACHINE_URL;
  const build = process.env.FIFTEENTH_EXPECT_BUILD;
  assert.ok(machine, "Supply the disposable private Fifteenth URL.");
  assert.match(build, /^[a-f0-9]{40}$/, "Exact candidate required.");
  run(process.execPath, ["test/browser/fourteenth_machine.mjs"], {
    env: {...process.env, FOURTEENTH_MACHINE_URL: machine, FOURTEENTH_EXPECT_BUILD: build,
      FOURTEENTH_CHROMIUM_NO_SANDBOX: process.env.FIFTEENTH_CHROMIUM_NO_SANDBOX}
  });
  run(process.execPath, ["test/browser/fifteenth_machine.mjs"]);
}

console.log(`Fifteenth conformity · ${mode} evidence. Human acceptance is separately pending.`);
