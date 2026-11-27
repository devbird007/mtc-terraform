# Root main.tf

## 1. local_file.repos
Writes repos.json from local.repos. Local snapshot only.
- Drift: state's repos.json has pages=true (frontend); locals.tf now says false → plan wants to replace it. Benign.
- repos.json is WRITE-ONLY: nothing reads it (the jsondecode line is commented). Vestige of the course's data progression: locals → json → csv.

## 2. module "repos"

```hcl
module "repos" {
  source   = "./modules/dev-repos"
  for_each = var.environments        # set: dev, prod → 2 instances
  repo_max = 5
  env      = each.key
  repos    = { for v in csvdecode(file("repos.csv")) : v["environment"] => merge(v, { pages = lower(v["pages"]) }) }
  run_provisioners = false
}
```

The `repos` line = shape adapter: CSV rows → lookup table keyed by environment.
All four stages verified in [[type-system]]. Summary:
- merge keeps the whole row (environment included) - nothing disappears here
- the module's declared type drops `environment` and converts pages string→bool at the boundary
- "dropped" = absent in the converted value. Not null. Not hidden.

## 3. module "deploy-key" - the long line

```hcl
for_each = var.deploy_key ? toset(flatten([for k, v in module.repos : keys(v.clone-urls) if k == "dev"])) : []
```

English: "If the switch is on, run this module once per dev repo name. If off, run it zero times."

Read inside-out:
1. `for k, v in module.repos : keys(v.clone-urls) if k == "dev"`
   → loop the two env instances, filter to dev, take the repo names.
   → `tuple([["mtc-infra-dev", "mtc-backend-dev", "mtc-frontend-dev"]])` - list inside a list!
2. `flatten(...)` → unwraps → `["mtc-infra-dev", "mtc-backend-dev", "mtc-frontend-dev"]`
3. `toset(...)` → for_each demands map or set. Sets are unordered, addressed by name → stable identity.
4. ternary: switch off → `[]` → zero instances.

`module.repos` is a REAL map (for_each instance collection) - which is why `keys()` works on it.

Instance addresses when on:
```
module.deploy-key["mtc-infra-dev"].tls_private_key.this
```

## 4. output "repo-info"
Same pipeline minus toset:
```hcl
flatten([for k, v in module.repos : keys(v.clone-urls) if k == "dev"])
```
→ `["mtc-infra-dev", "mtc-backend-dev", "mtc-frontend-dev"]` - seen live via `terraform output`.

## 5. module "info-page" - commented out
Enable later. One trap predicted: [[module-info-page]].