# Development and verification

## Baseline and prerequisites

Use the `development` branch and consult [the baseline Inspectioning index](architecture/inspectioning/README.md). For a fixed comparison, use `pre-appliance-shell-2026-11-27`. The running private Codex Cloud validation reported Elixir 1.18.3, Erlang/OTP 27, PostgreSQL 17 and port 4001. Use Git, Bash, Elixir 1.18.3 with OTP 27, a running PostgreSQL instance, and Node.js 22+ for verification. Use Chromium for the full browser pass. Hex, Rebar, and the project asset tools are required. Install Hex and Rebar once on a fresh environment with `mix local.hex --force` and `mix local.rebar --force` if they are missing.

Provision a development PostgreSQL role able to create and migrate its development and test databases. The stock disposable local defaults are loopback PostgreSQL on 5432, role and password `postgres`, and database names ending in `_dev` and `_test`. Use private environment settings for actual credentials. Supported variables are `PSM_DB_HOST`, `PSM_DB_USER`, `PSM_DB_PASSWORD`, `PGPORT`, `PSM_DEV_DATABASE`, and `PSM_TEST_DATABASE`. Development and test database names must differ. PostgreSQL provisioning is an environment operation. Do not point development or test at retained production data.

## Private Codex Cloud environment

Configure the repository source as `ih8scargo/public_situation_machine_turn_zero`, branch `development`. Run the commands from its checkout root. Keep the already-validated PostgreSQL provisioning and Elixir/OTP installation in the private environment. Set sensitive values in the environment settings.

| Hook | Command |
| --- | --- |
| Install after tools and PostgreSQL are available | `scripts/codex-development setup` |
| Startup | `PORT=4001 scripts/codex-development start` |
| Verification | `scripts/codex-development verify` |

Setup installs locked dependencies, builds assets and applies existing migrations to the two development-local databases. Repeated setup is safe for those databases. Startup uses `MIX_ENV=dev` and binds to loopback for a private portal or local forwarding. Use the checkout’s startup logs and `git rev-parse HEAD` to confirm the running baseline after saving and publishing environment settings. Validate again in a fresh task started from the saved environment version. Confirm the landing page, Correspondencingments, built bundles and both Diorama routes. The initial cloud run predates the published baseline and therefore has a different test count.

## Verify through the appliance

```sh
scripts/codex-development verify
```

With Phoenix running and a Chromium executable available, run both browser modes. Each command uses read-only authored staging. Leaving the mode off may exercise authored persistence.

```sh
DIORAMA_URL=http://127.0.0.1:4001/workshop/diorama-at-rest \
  DIORAMA_APERTURE=1 DIORAMA_READ_ONLY=1 BROWSER_BIN=/path/to/chrome \
  node test/browser/diorama_at_rest.mjs

DIORAMA_URL=http://127.0.0.1:4001/workshop/engineering-quarry/diorama-at-rest \
  DIORAMA_APERTURE=0 DIORAMA_READ_ONLY=1 BROWSER_BIN=/path/to/chrome \
  node test/browser/diorama_at_rest.mjs
```

Preserve differentiated TD sectioning, all four TF negative-control cases, both NAV-STEPPING comparisons and the frozen consequential operationing pose. Keep browser and numerical verification distinct from physically embodied EIGHTH correspondence and actual material acquisition.

## Separate production build and runtime

Development uses the local development database and the code-reload endpoint. A future production release uses the existing `MIX_ENV=prod` configuration and a separate datastore and credentials. For a build-only check, use a separate checkout or build job with `MIX_ENV=prod mix deps.get --only prod`, `MIX_ENV=prod mix assets.deploy` and `MIX_ENV=prod mix release`. Building alone does not start the endpoint, migrate a production database or publish a deployment.

Runtime already requires `DATABASE_URL` and `SECRET_KEY_BASE` when `MIX_ENV=prod`. Set the release host and port using `PHX_HOST` and `PORT`. Set `PHX_SERVER=true` only when running an approved release. Supply settings and credentials through the deployment environment. Production startup, migration and deployment are separate authorized operations. The development tag is for recovery and comparison. See the [dependency advisory review](dependency-advisories.md) before any production qualification.
