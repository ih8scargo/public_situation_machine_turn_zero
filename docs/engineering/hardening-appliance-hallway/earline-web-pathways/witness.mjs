// Detached deterministic observations for the report only. This fixture has no network client.
import assert from "node:assert/strict";
import test from "node:test";

const root = "https://workshop.example.org";
const original = root + "/orientation";
const continuation = root + "/orientation-v2";
const handout = root + "/printed-checklist";
const fixtureReferences = new Set([original, continuation, handout]);
const observedAt = "2026-12-16T18:30:00Z";
const authorized = { mayCheck: true, mayOpen: true };

const versionOne = Object.freeze({
  id: "orientation-pathway/v1",
  owner: "synthetic-originator",
  href: original,
  expectedDestination: original,
  expectedAffordment: "orientation-checklist",
});

const versionTwo = Object.freeze({
  id: "orientation-continuation/v1",
  owner: "synthetic-visitor",
  alongside: versionOne.id,
  href: continuation,
  expectedDestination: continuation,
  expectedAffordment: "updated-checklist",
});

function admittedFixtureReference(value) {
  return typeof value === "string" && fixtureReferences.has(value);
}

function notice(version, context, observation) {
  if (context.mayCheck !== true) return { state: "refused", observedAt: null };
  if (!admittedFixtureReference(version.href)) return { state: "refused", observedAt: null };
  if (!observation || observation.href !== version.href) return { state: "unknown", observedAt: null };

  const result = { observedAt: observation.at, version: version.id };
  if (observation.outcome === "timeout") return { ...result, state: "timeout" };
  if (observation.outcome === "transport-failed") return { ...result, state: "inaccessible" };

  const { status } = observation;
  if ([401, 403, 429].includes(status)) return { ...result, state: "refused" };
  if ([404, 410].includes(status)) return { ...result, state: "missing" };

  if ([301, 302, 303, 307, 308].includes(status)) {
    const redirect = observation.destination;
    if (!admittedFixtureReference(redirect)) return { ...result, state: "refused" };
    return {
      ...result,
      state: redirect === version.expectedDestination ? "redirect" : "changed-destination",
      redirect,
      targetChecked: false,
    };
  }

  if (status !== 200) return { ...result, state: "unknown" };
  if (!observation.affordment) return { ...result, state: "unknown", pageReachable: true };
  if (observation.affordment !== version.expectedAffordment) {
    return { ...result, state: "changed-affordment", pageReachable: true };
  }

  return {
    ...result,
    state: "reachable",
    embed: observation.embed === "refused" ? "refused" : "unknown",
    presentation: context.mayOpen === true ? "offer-explicit-external-link" : "held",
  };
}

function collect(ref) {
  return {
    source: ref.source,
    revision: ref.revision,
    span: ref.span,
    reason: ref.reason,
  };
}

function opportunity(found) {
  return { kind: "discovered opportunity", provenance: found, addressed: false, receipt: null };
}

function observation(input) {
  return { href: original, at: observedAt, ...input };
}

test("an authorized checked page verifies only the observed affordment and date", () => {
  const result = notice(versionOne, authorized, observation({
    status: 200, affordment: "orientation-checklist",
  }));
  assert.deepEqual(result, {
    state: "reachable",
    observedAt,
    version: versionOne.id,
    embed: "unknown",
    presentation: "offer-explicit-external-link",
  });
});

test("an observed framing refusal can offer a separately elected external link", () => {
  const check = observation({
    status: 200, affordment: "orientation-checklist", embed: "refused",
  });
  assert.equal(notice(versionOne, authorized, check).embed, "refused");
  assert.equal(notice(versionOne, authorized, check).presentation, "offer-explicit-external-link");
  assert.equal(notice(versionOne, { ...authorized, mayOpen: false }, check).presentation, "held");
});

test("no check consent yields a refusal with no invented check time", () => {
  assert.deepEqual(notice(versionOne, { mayCheck: false }, observation({ status: 200 })), {
    state: "refused", observedAt: null,
  });
});

test("malformed or unrelated fixture hrefs stay refused", () => {
  for (const href of ["not-a-url", original + "?private=omitted", "https://outside.example.org/"]) {
    assert.equal(notice({ ...versionOne, href }, authorized, {}).state, "refused");
  }
});

test("redirect to an approved changed destination is recorded separately, never auto-followed", () => {
  const result = notice(versionOne, authorized, observation({
    status: 302, destination: continuation,
  }));
  assert.equal(result.state, "changed-destination");
  assert.equal(result.redirect, continuation);
  assert.equal(result.targetChecked, false);
  assert.equal(versionOne.href, original);
});

test("redirect to the already declared destination preserves a distinct redirect state", () => {
  const result = notice({ ...versionOne, expectedDestination: handout }, authorized,
    observation({ status: 307, destination: handout }));
  assert.equal(result.state, "redirect");
  assert.equal(result.targetChecked, false);
});

test("a redirect outside the fixture scope discloses no target", () => {
  const result = notice(versionOne, authorized, observation({
    status: 302, destination: "https://outside.example.org/",
  }));
  assert.equal(result.state, "refused");
  assert.equal(Object.hasOwn(result, "redirect"), false);
});

test("a changed named affordment is distinct from an unknown affordment", () => {
  const different = observation({ status: 200, affordment: "book-a-session" });
  assert.equal(notice(versionOne, authorized, different).state, "changed-affordment");
  const unknown = notice(versionOne, authorized, observation({ status: 200 }));
  assert.deepEqual([unknown.state, unknown.pageReachable], ["unknown", true]);
});

test("authorization and rate refusals remain distinct from missing", () => {
  for (const status of [401, 403, 429]) {
    assert.equal(notice(versionOne, authorized, observation({ status })).state, "refused");
  }
});

test("404 and 410 are dated missing observations, with no permanence claim", () => {
  for (const status of [404, 410]) {
    assert.deepEqual(notice(versionOne, authorized, observation({ status })), {
      state: "missing", observedAt, version: versionOne.id,
    });
  }
});

test("timeout, inaccessible, and unknown have separate observations", () => {
  assert.equal(notice(versionOne, authorized, observation({ outcome: "timeout" })).state, "timeout");
  assert.equal(notice(versionOne, authorized, observation({
    outcome: "transport-failed",
  })).state, "inaccessible");
  assert.equal(notice(versionOne, authorized, observation({ status: 503 })).state, "unknown");
  assert.equal(notice(versionOne, authorized, null).observedAt, null);
});

test("a check from another destination or version supplies no evidence for the old record", () => {
  const later = { ...observation({
    status: 200, affordment: "updated-checklist",
  }), href: continuation };
  assert.deepEqual(notice(versionOne, authorized, later), { state: "unknown", observedAt: null });
  assert.equal(notice(versionTwo, authorized, later).state, "reachable");
  assert.equal(versionTwo.alongside, versionOne.id);
  assert.notEqual(versionTwo.owner, versionOne.owner);
  assert.equal(versionOne.href, original);
});

test("an opportunity preserves overlapping lexical source spans without implying contact", () => {
  const refs = [
    { source: "public-fixture", revision: "r1", span: [0, 11], reason: "orientation" },
    { source: "public-fixture", revision: "r1", span: [0, 21], reason: "orientation checklist" },
  ];
  const found = opportunity(refs.map(collect));
  assert.deepEqual(found.provenance, refs);
  assert.equal(found.addressed, false);
  assert.equal(found.receipt, null);
});

test("a new Regarding may reorder candidates without changing source or recipient scope", () => {
  const refs = [
    { source: "fixture-a", revision: "r1", span: [0, 11], reason: "local subject" },
    { source: "fixture-b", revision: "r2", span: [3, 14], reason: "selected bearing" },
  ];
  const initial = opportunity(refs.map(collect));
  const regarded = opportunity([...refs].reverse().map(collect));
  assert.equal(regarded.provenance[0].source, "fixture-b");
  assert.deepEqual(regarded.provenance.slice().reverse(), initial.provenance);
  assert.equal(regarded.addressed, false);
  assert.equal(regarded.receipt, null);
});
