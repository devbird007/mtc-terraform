# The sandbox
~/Tutorial-Notebook/Terraform/tf-console-lab
Optional when the main project `tf console` has errors.

**Purpose:** expression playground. No backend, no providers, no tokens, no state writes during console use. A calculator.

**Why:** `terraform console` + cloud block marks vars "known after apply" → the real project's console can't answer type questions. The sandbox has no cloud block → everything resolves.

## Rebuild in 2 minutes
```bash
mkdir -p ~/Tutorial-Notebook/Terraform/tf-console-lab && cd ~/Tutorial-Notebook/Terraform/tf-console-lab
cp ~/Tutorial-Notebook/Terraform/anew-mtc-terraform/terraform-code/repos.csv .
```
main.tf = two pieces:
1. `locals { module_repos = { dev = { clone-urls = { ...3 repos × {ssh-clone-url, http-clone-url, pages-url} } }, prod = { ... } } }` - a hand-built copy of what module.repos contains
2. `variable "deploy_key" { type = bool, default = true }`

Then: `terraform init` (instant) → `terraform console`.

## Verified probe results (recorded)
- `type(local.module_repos)` → object of object of object
- `type(local.module_repos["dev"].clone-urls)` → object with 3 repo attributes
- `toset([1, "hello", true])` → `toset(["1","hello","true"])` - unification to string
- `type(csvdecode(file("repos.csv")))` → `list(object({environment, filename, lang, pages}))`
- output `repos_typed` (type = map(object({lang, filename, pages: bool}))) → `tomap({...})`, env dropped, pages bare bools
- splat failures: `local.module_repos.*.clone-urls` → "no attribute named clone-urls" (object ≠ list)
- `type(values(local.module_repos)[*].clone-urls)` → `tuple([object, object])`

## Deploy-key line sequence (rerun anytime)
```
keys(local.module_repos["dev"].clone-urls)
[for k, v in local.module_repos : keys(v.clone-urls) if k == "dev"]    # nested list trap
flatten(...)
toset(flatten(...))
var.deploy_key ? toset(flatten(...)) : []
# switch off: terraform console -var='deploy_key=false' → toset([])
```

## Housekeeping
`rm -rf` the whole dir anytime - disposable. Holds a tiny local terraform.tfstate (from the output probe); no secrets inside.