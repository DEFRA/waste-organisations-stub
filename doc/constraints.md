# Constraints of waste-organisations-stub

Rules that exist only in this repo, and its accepted deviations from the shared and stack rules of
the Manage Account AI toolkit. `AGENTS.md` sends an AI coding tool here before it changes code,
tests, a workflow, the Dockerfile or the local stack. Where a line here disagrees with a toolkit
rule, this file wins.

## What does not apply

- This repo is a stub backend with no user interface. The DEFRA criteria about screens, the GOV.UK Design System, browsers and WCAG do not apply.
- There is no database. The stack rule's data access section does not apply.

## Code

- The endpoints are in `WasteOrganisationsStub/Endpoints.cs`: `GET /organisations/{id}` returns the embedded file `Scenarios/_organisations_{id}.json`, or `404` when there is none; `GET /organisations` always returns `404`.
- A new scenario is a file with that name in `WasteOrganisationsStub/Scenarios/`, with an `id` that matches the name. The project embeds `Scenarios\*.json`.
- `DEFRA/epr-azure-stub` (`WasteOrganisationStubIds.cs`) refers to scenario IDs from this repo.
- Formatting is CSharpier, pinned in `dotnet-tools.json` (`dotnet tool restore`, then `dotnet csharpier check .`). It is not a gate command: CI does not run it, and on 1 December 2026 the check fails on files already on `main`. Do not reformat unrelated files as part of another change.

## Tests

- `WasteOrganisationsStub.Test` needs no running services. `global.json` selects the Microsoft.Testing.Platform runner, so tests run against the built module with `--test-modules`.
- `EmbeddedStubDataTests` expects the scenario `94bfc917-b9b6-45d7-847b-e5f500bfe198` to be embedded.

## Security, configuration and logging

- No endpoint requires authentication, including `/health/authorized`.
- Configuration is `appsettings*.json` and environment variables. `TRUSTSTORE*` environment variables hold base64 certificates, which `TrustStore.cs` imports at startup.
- Logging is configured in `appsettings*.json` and `WasteOrganisationsStub/Logging`; health-check request noise is filtered out in `ConfigureLogging`. The trace header is `x-cdp-request-id`.
- The `test` AWS keys in `compose/aws.env` are for local development only and must never be reused anywhere else.

## Continuous integration

- `.github/workflows/check-pull-request.yml` runs on pull requests to `main`. Its one job, `Run Pull Request Checks`, runs the Gate commands. A command added to the Gate commands is added to the job in the same change.
- The Docker image build also runs `dotnet build --warnaserror` and the tests. The pull request check does not build the image.
- `publish.yml` publishes on a push to `main`; `publish-hotfix.yml` is run by hand. Both use `DEFRA/cdp-build-action`.
- SonarQube Cloud is not running: its job is commented out in the workflows, and `sonarcloud.yml` still carries the project key of the CDP template (`DEFRA_cdp-dotnet-backend-template`).
- Branch ruleset `main`, read on 1 December 2026: no deletion; no force push; signed commits; a pull request with one approving review and code owner review (`.github/CODEOWNERS`), stale approvals dismissed on push, approval of unattributed changes required and every review thread resolved; merge or squash only; required status check `Run Pull Request Checks`.

## Containers and the local stack

- The `Dockerfile` uses the Defra parent images `defradigital/dotnetcore-development` (build) and `defradigital/dotnetcore` (production), each pinned by a literal tag and digest so that Dependabot can update them. Keep the two on the same version.
- The app runs as the non-root `dotnet` user from root-owned files in `/app`, on port 8085. `/home/dotnet` must stay writable for `TrustStore.cs`.
- The production stage adds `curl` for the CDP health check, and ICU with `DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=false`.
- `compose.yml` is the local stack; the service itself is `your-backend`.

## Git and pull requests

- This repo is public, `DEFRA/waste-organisations-stub`.
- A pull request follows `.github/PULL_REQUEST_TEMPLATE.md`.

## Local procedures

None.
