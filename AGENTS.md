# waste-organisations-stub

.NET 10 stub service (ASP.NET Core minimal API), hosted on Defra's Core Delivery Platform (CDP). It serves organisation records from JSON scenario files embedded in the service, with no database.

## Repo profile

| Entry | Value |
|---|---|
| Stack rule | `csharp-dotnet` |
| Gate commands | `dotnet build WasteOrganisationsStub.Test/WasteOrganisationsStub.Test.csproj`<br>`dotnet test --test-modules WasteOrganisationsStub.Test/bin/Debug/net10.0/WasteOrganisationsStub.Test.dll --no-build` |
| Gate prerequisites | none |
| Test projects | `WasteOrganisationsStub.Test`: xUnit v3 unit test of the embedded scenario files |
| Specs folder | `specs/` |
| Spec file naming | `NNNN-<ticket-id>-slug.md` |
| Frozen artefacts | none |
| Pull request template | `.github/PULL_REQUEST_TEMPLATE.md` |
| Review lenses | none |

## Constraints

Read [doc/constraints.md](doc/constraints.md) before changing code, tests, a workflow, the
Dockerfile or the local stack. It holds the rules that exist only in this repo and its accepted
deviations from a shared or stack rule. The ones that matter most:

- Other repos request scenarios by organisation ID. Do not remove, rename or change the ID of a file in `WasteOrganisationsStub/Scenarios/` without checking who uses it.
- This repo is public and its scenario data is synthetic. Never add real organisation or personal data, or a secret.
- `Run Pull Request Checks` is the required status check on `main`. Do not rename that job without updating the branch ruleset.

## AI toolkit

This repo follows the Manage Account AI toolkit, `DEFRA/waste-manage-account-ai-toolkit`. The
skills and the shared rules live there, not in this repo. Its `shared-instructions.md` applies to
every task:

- **Claude Code:** the plugin loads it at the start of the session.
- **Codex:** read `~/.wma-ai-toolkit/shared-instructions.md` before any task.

If it is neither in your context nor at that path, or a toolkit skill is not available, stop and
ask the developer to install the toolkit:

- **Claude Code:** run `claude plugin marketplace add DEFRA/waste-manage-account-ai-toolkit`, then
  `claude plugin install wma-ai-toolkit@waste-manage-account-ai-toolkit`, in a terminal, then start
  a new session.
- **Codex:** run `install.sh` from the
  [toolkit repo](https://github.com/DEFRA/waste-manage-account-ai-toolkit); run it again to update.
