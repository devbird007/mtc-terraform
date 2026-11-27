# Big Picture
![[../graph.png]]

| Env | Repo Name | Public? | Pages? |
|-----|-----------|---------|--------|
| dev | mtc-infra-dev, etc | No - private | Never |
| prod| mtc-infra-prod, etc| Yes - public | Only frontend |

Flow: `repos.csv` -> `main.tf` -> `module repos["dev"]` + `module repos["prod"]` -> GitHub API

---
# Big picture

## Inventory

| Address | Where | Job |
|---------|-------|-----|
| local_file.repos | root main.tf | writes repos.json (local snapshot) |
| module.repos["dev"] / ["prod"] | root main.tf | the cookie cutter, run twice |
| module.repos[*].github_repository.mtc_repo[*] | dev-repos | the repos |
| module.repos[*].github_repository_file.readme[*] | dev-repos | README from template |
| module.repos[*].github_repository_file.main[*] | dev-repos | starter code file |
| module.repos["prod"].github_repository_pages.mtc_repo_hosting["frontend"] | dev-repos | Pages |
| module.repos[*].terraform_data.repo-clone[*] | dev-repos | optional gh repo clone |
| module.deploy-key["<repo>"] (OFF) | root main.tf | deploy keys |
| module.info-page (commented out) | root main.tf | portfolio repo |

## Data flow

```
repos.csv
  → file()          one string
  → csvdecode()     list of objects, all values strings
  → { for v in ... : v["environment"] => merge(v, { pages = lower(...) }) }
                    object keyed by environment (shape adapter)
  → module.repos    var.repos, typed map(object({lang, filename, pages: bool}))
                    conversion boundary: env dropped, pages → bool
  → GitHub API
```

Full type story per stage: [[type-system]] (verified pipeline table).

## Dependency shape

- data.github_user → README author name
- github_repository → both file resources → terraform_data.repo-clone
- github_repository → clone-urls output → root output repo-info + deploy-key for_each
- module.repos is a REAL map (for_each instance collection) - one of the few native maps here. See [[type-system]].

Graph: 
```
terraform graph | dot -Tpng > graph.png
tf graph -type=plan | dot -Tpng > graph.png
```
Already in repo root.