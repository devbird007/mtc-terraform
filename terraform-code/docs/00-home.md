---
tags: [terraform, mtc-project, moc]
---

# MTC Terraform - Home

**One sentence:** Terraform creates 6 GitHub repos (3 dev = private, 3 prod = public), fills each with a README and a starter file, enables Pages for one of them, and can add deploy keys - all driven by one CSV file.

**If I forgot everything, read in this order:**
1. [[01-why-and-what]] - purpose, in plain words
2. [[02-big-picture]] - what exists, data flow
3. [[03-how-i-run-it]] - commands, tokens, credentials
4. [[module-dev-repos]] - the core module

**Reference when needed:**
- [[root-main]] - root main.tf, incl. the deploy-key for_each line
- [[root-files]] - providers, backends, variables, locals, csv/json
- [[module-deploy-key]]
- [[module-info-page]]
- [[type-system]] - the full type-system education this project gave me
- [[sandbox]] - console playground, rebuild in 2 minutes
- [[gotchas]] - every error hit, and the fix
- [[decisions]] - why the course did it this way
- [[glossary]] - concept names, one line each

**Status (last updated: Nov 2026):**
- Terraform CLI: v1.16.1 via apt (upgraded from 1.13.5; latest is 1.17.2, fine for now)
- State: HCP Terraform, org `mtc-manny-2026`, workspace `dev`, local execution
- Auth: HCP token in `~/.terraformrc`, GitHub token via `TF_VAR_github_token`
- Plan: clean
- Terraform Cloud console quirk documented: [[gotchas]] #4

**Pending hygiene + next actions:**
1. Remove the `github_token` line from `terraform.tfvars`, delete the file, use `~/.tf-secrets` instead
2. Declare `tls` + `local` providers in modules/deploy-key/providers.tf