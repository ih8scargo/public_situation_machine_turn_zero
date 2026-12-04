import assert from "node:assert/strict";
import { mkdtempSync, readFileSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { fileURLToPath } from "node:url";
import { spawnSync } from "node:child_process";

const root = fileURLToPath(new URL("../../../", import.meta.url));
const directory = "docs/architecture/constitutional-invariants";
const held = "3eb98bfa37b3431eed2a72486cda7059b9d9837d";
const first = "662462c87401adb4e1728086b01f88db5412515b";
const second = "0c60b2060dbafde7f9c3eb10f46922f3256a1902";
const governance = "885e34efa6288e259414961ed10263298ea3e01a";
const register = JSON.parse(readFileSync(new URL("./fourteenth-protection-register.json", import.meta.url)));
const mode = process.argv[2] ?? "preflight";
const comparison = process.argv[3] ?? governance;

function run(program, args, cwd = root) {
  const result = spawnSync(program, args, { cwd, stdio: "inherit" });
  if (result.error) throw result.error;
  assert.equal(result.status, 0, `${program} ${args.join(" ")}`);
}

function verify(candidate) {
  assert.deepEqual(candidate.lineage, { thirteenth: held, first, second, governance });
  assert.deepEqual(candidate.gates.map(row => row.id),
    Array.from({ length: 24 }, (_, i) => `FOURTEENTH-${String(i + 1).padStart(2, "0")}`));
  for (const row of candidate.gates) {
    for (const key of ["appointment", "mathematics", "implementation", "support", "authority",
      "positive", "refusal"]) assert.ok(row[key]?.trim(), `${row.id}: ${key}`);
    assert.equal(row.acceptance, "Human acceptance pending", row.id);
  }
}

assert.ok(["preflight", "local", "postflight", "phoenix"].includes(mode));
assert.equal(comparison, governance, "The appointed governing Engineering comparison stands.");
verify(register);
const omitted = structuredClone(register);
omitted.gates.splice(11, 1);
assert.throws(() => verify(omitted), /deep-equal/);
const approvedByAuthor = structuredClone(register);
approvedByAuthor.gates[0].acceptance = "accepted by author";
assert.throws(() => verify(approvedByAuthor), /FOURTEENTH-01/);
for (const base of [held, first, second, governance])
  run("git", ["merge-base", "--is-ancestor", base, "HEAD"]);

const frozen = [
  `${directory}/register.json`,
  `${directory}/round.json`,
  `${directory}/expectations-v13.json`,
  `${directory}/authority-fountain-succession.json`,
  `${directory}/thirteenth-protection-register.json`,
  `${directory}/thirteenth-changed-sources.json`,
  `${directory}/constructioning-gate.mjs`,
  "docs/architecture/inspectioning/constitutional-appliance-alignment.md",
  "docs/architecture/inspectioning/one-working-machine/second-appliance-aligning",
  "docs/architecture/inspectioning/one-working-machine/composition.json",
  "docs/architecture/inspectioning/one-working-machine/architectural-accounting/architectural-inheritance-ledger.json",
];
run("git", ["diff", "--exit-code", second, "--", ...frozen]);

if (mode === "local" || mode === "postflight") {
  const scratch = mkdtempSync(join(tmpdir(), "psm-fourteenth-inherited-"));
  try {
    run("git", ["clone", "--quiet", "--shared", "--no-checkout", root, scratch]);
    run("git", ["checkout", "--quiet", "--detach", held], scratch);
    run(process.execPath, [`${directory}/constructioning-gate.mjs`, mode, governance], scratch);
  } finally {
    rmSync(scratch, { recursive: true, force: true });
  }
  run(process.execPath, ["--test",
    "test/js/fourteenth_relationings_test.mjs",
    "test/js/fourteenth_geometry_test.mjs",
    "test/js/fourteenth_gauge_test.mjs"]);
}

if (mode === "phoenix") {
  assert.ok(process.env.FOURTEENTH_MACHINE_URL, "Supply the exact private candidate URL.");
  assert.match(process.env.FOURTEENTH_EXPECT_BUILD, /^[a-f0-9]{40}$/,
    "The ordinary connected witness requires the exact candidate build.");
  run(process.execPath, ["test/browser/fourteenth_machine.mjs"]);
}

console.log(`Fourteenth conformity · ${mode} evidence. Human acceptance is separately pending.`);
