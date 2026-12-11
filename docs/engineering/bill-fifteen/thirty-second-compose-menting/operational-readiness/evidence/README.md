# Evidence and replay

[Exact inspected executable](https://github.com/ih8scargo/public_situation_machine_turn_zero/commit/b2c15cd1c944dd6f62987b4560dd42e24c111635) · [Connected course results](connected-summary.json) · [Ordinary probe](ordinary-probe.json) · [Restart probe](restart-probe.json)

- The full recursive and architecture suites used the checked-out executable, Chromium with software rendering, a migrated disposable database and a private Cabinet. The summaries are allowlisted extracts. Full browser, session and Cabinet records retain private fixture custody.
- For replay, follow the exact [Gobbs build and fixture instructions][gobbs]. Assign the disposable AT REST fixture **4372**, set `THIRTIETH_EXPECT_BUILD` to the exact executable and `PSM_BROWSER_MACHINE_URL` to `http://127.0.0.1:4372/machine`. Set the existing Playwright/Chromium overrides when needed. Run `node test/browser/thirty_second_recursive.mjs` or `node test/browser/thirty_second_architecture.mjs` from the executable checkout.
- The supplemental [probe](ordinary-probe.mjs) requires a fresh mode-0600 location outside the repository via `PSM_SEALING_PRIVATE_RECORD`. Run it once on the fixture, restart just that process with the same isolated database, Cabinet and session secret, then run it with `recover`. The second process uses a fresh browser and tests profile Return before reinserting the previous fixture cookie. A persisted live session proves same-cookie continuity across a restart. The credential path returns 404 and remains unqualified. The only delayed response is the authorized synthetic File read used to exercise Escape.
- `sha256sum -c SHA256SUMS` from this directory verifies the published reports, probe and reduced evidence.

[gobbs]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/23fa8f836ca206881c4c05aa3cbd227b65f75c7b/docs/architecture/inspectioning/gobbs-circumambulating/README.md#verification-and-replay
