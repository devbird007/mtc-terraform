# How I run it

## Daily commands

```bash
cd ~/Tutorial-Notebook/Terraform/anew-mtc-terraform/terraform-code
terraform plan            # health check - read this, not console
terraform output          # stored outputs (repo-info = the 3 dev repo names)
terraform output repo-info
terraform state list      # every instance address
terraform plan            # full error capture when things go sideways
```

Aliases in use: `tf` = terraform, `tfo` = terraform output.

## Credentials - two different doors

| Credential | Used by | Lives in | NEVER in |
|---|---|---|---|
| GitHub PAT | github provider (plan/apply) | `~/.tf-secrets` → `TF_VAR_github_token` | terraform.tfvars, any repo file |
| HCP Terraform token | terraform CLI ↔ state | `~/.terraformrc` credentials block | anything in a repo |

### GitHub PAT
- Rotate: github.com/settings/tokens → Tokens (classic) → Generate new (classic)
- Scopes: `repo` + `delete_repo` (delete_repo lets `terraform destroy` remove repos)
- Store: `~/.tf-secrets` (chmod 600), sourced from ~/.bashrc:
  `export TF_VAR_github_token="ghp_..."`
- Symptom: `401 Bad credentials` on plan = expired/revoked. New token → re-export → delete old on GitHub.
- Fine-grained alternative (least privilege): Administration: RW (repo create/delete!), Contents: RW, Pages: RW

### HCP Terraform token
- Rotate: app.terraform.io → avatar → Account Settings → Tokens → Create API token (name it, set expiry)
- Store: hand-edit the `credentials "app.terraform.io" { token = ... }` block in `~/.terraformrc`
  - `terraform logout` REFUSES manual blocks (they live in the CLI config file, not the login-managed JSON)
  - `terraform login` instead writes `~/.terraform.d/credentials.tfrc.json` (logout then works)
- chmod 600 whichever file holds the token
- Symptom: `unauthorized` on ANY command = expired
- CI option: `export TF_TOKEN_app_terraform_io=<token>` (hostname with dots → underscores)

## Terraform CLI
- v1.16.1 via apt (HashiCorp repo). Latest 1.17.2. 1.15+ required for output `type` constraints (used in [[sandbox]]).
- No `required_version` block in this config - CLI upgrades are never blocked.
- State format upgrades transparently across CLI versions.

## Known console quirk
`terraform console` + cloud block: variables show "known after apply", for_each errors at startup. NOT a config bug (plan works fine).
- Health checks → `terraform plan`
- Expression experiments → the sandbox: [[sandbox]]