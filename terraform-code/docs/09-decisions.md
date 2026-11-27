# Decisions - why the course did it this way

| Decision | Why |
|---|---|
| csv replaced locals.repos | Course progression: hardcoded → json → csv. Data-driven inputs. |
| repos.json still written | Same progression artifact. Write-only. Kept as a lesson. |
| for_each, not count | Instances addressed by NAME (dev/prod, infra/...) - stable identity. count = position (fragile). |
| One workspace "dev" for both envs | Course scope. Real projects: one workspace per env - separate state per env. |
| run_provisioners flag | Provisioners run on MY machine (browser opens, gh clone). Gate keeps plan/apply boring. |
| visibility dev=private, prod=public | Course convention: hide work in dev, show it in prod. |
| ignore_changes on file.main content | After first push, manual edits win. Terraform won't fight over the starter file. |
| auto_init = true | github_repository_file needs an existing branch. |
| ED25519 | Modern default: small, fast, no bits argument. |
| Deploy keys dev-only | Private repos need machine access; prod repos are public anyway. |
| `this` resource naming | Single-resource module convention (community module style). |
| repo_max + validations | Course lesson on validation blocks - guardrails in code. |
| try() on pages-url | Dev has no Pages resources - fallback instead of failure. |