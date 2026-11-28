# Dependency advisory review · 27 November 2026

Hex 2.7.0 audited the development lockfile against the registry and reported **38 advisories affecting 13 packages**. Finding counts are advisory-to-lock matches. They do not establish that this application's routes expose every affected operation. Hex 2.4.2 only reported retirements, so its clean retirement output does not clear the security audit.

The published development lockfile preserves the verified appliance baseline. Keep this development service private. No production release is qualified at this standing.

## Recommended remediation

| Change | Verified resolution candidate | Qualification |
| --- | --- | --- |
| Housekeeping tools and test-only dependency | Hex **2.7.0** for registry-backed audit and `lazy_html` **0.1.16** | Rerun the formatter, ExUnit and HTML assertions. The test-only resolver also changes native build support packages. |
| Browser and service edge | `bandit` **1.15.0**, `phoenix` **1.8.17**, `phoenix_live_view` **1.2.15**, `phoenix_html` **4.4.0**, `plug` **1.20.4**, `plug_crypto` **2.2.1** | Prioritize the high-severity Bandit and Phoenix findings. Requalify HTTP and WebSockets, LiveView session and navigation behavior, HTML rendering, and the Human/Quarry inspectioning passes. |
| Database and numerics | `ecto` **3.14.3**, `db_connection` **2.10.3**, `postgrex` **0.23.0**, `decimal` **3.2.0** | Rerun both database setup paths and Storybooking staging, revision and transaction tests. Postgrex is a minor-version change on its 0.x series. |
| Outbound HTTP and mail | `mint` **1.11.0**, `swoosh` **1.30.0**, `idna` **8.0.0** | Test outbound HTTP, hostname handling and mail separately. The locked Swoosh 1.26.3 constraint excludes IDNA 8, so the two must move together. |

Resolution with these targets and their transitive updates left **zero Hex advisories or retirements in a scratch lockfile**. This is a resolver and audit result. The candidate was kept outside the development baseline and did not undergo appliance compatibility qualification. On a dedicated remediation branch, stage the changes by the affected operating surface, rerun `mix hex.audit` and the [development verification](development.md#verify-through-the-appliance), and qualify the resulting lock before a production build is considered.

[Hex registry audit behavior](https://hex.pm/docs/dependency-policies) · [Bandit advisory](https://osv.dev/vulnerability/EEF-CVE-2026-114213) · [LiveView session advisory](https://osv.dev/vulnerability/EEF-CVE-2026-126334) · [IDNA advisory](https://osv.dev/vulnerability/EEF-CVE-2026-117678)
