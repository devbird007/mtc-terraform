# Module: dev-repos - the workhorse

**Job:** given ONE env and a map of repos, create the actual GitHub resources.
Called twice (for_each = var.environments). Everything below exists once per env.

## Inputs (variables.tf)
| Variable | Type | Rule |
|---|---|---|
| env | string | validation: "dev" or "prod" |
| repos | map(object({lang, filename, pages})) | validation: length ≤ repo_max |
| repo_max | number, default 2 | validation: ≤ 10 |
| run_provisioners | bool, default false | gate for all local-exec provisioners |

## Resources, in dependency order

**1. github_repository.mtc_repo**
- name = `"mtc-${each.key}-${var.env}"` → mtc-infra-dev
- visibility: dev → private, else public
- auto_init = true (file pushes need an existing branch)
- resource instance keys: `infra`, `backend`, `frontend` (var.repos keys - NOT repo names)
- provisioners: `gh repo view --web` (gated) + destroy-time `rm -rf ${self.name}`

**2. github_repository_file.readme**
- repository = repo NAME (note the re-key: infra → mtc-infra-dev)
- content = templatefile(readme.tftpl, {env, lang, repo, authorname})
- authorname = data.github_user.current.name (username="" = the authenticated user = me)

**3. github_repository_file.main**
- file = each.value.filename (main.tf / main.py / main.js)
- content = `"# Hello ${each.value.lang}!"`
- `lifecycle { ignore_changes = [content] }` - later manual edits win; Terraform won't fight

**4. github_repository_pages.mtc_repo_hosting**
- for_each filter: `v.pages == true && var.env != "dev"` → today exactly one: ["frontend"] in prod
- source { branch = "main", path = "/" }
- Pages URL pattern: https://<owner>.github.io/<repo>/

**5. terraform_data.repo-clone**
- terraform_data = no-op resource used to hang provisioners on
- provisioner: `gh repo clone ${full_name}` (gated)
- depends_on: both file resources → clone happens AFTER content exists

## Output: clone-urls
```hcl
{ for k, v in github_repository.mtc_repo : v.name => {
    ssh-clone-url  = v.ssh_clone_url
    http-clone-url = v.http_clone_url
    pages-url      = try(github_repository_pages.mtc_repo_hosting[k].html_url, "No Page Configured")
} }
```
- Re-keys resource instances (infra) by full repo name (mtc-infra-dev) - consumers need real names
- try() = fallback: dev has no pages resources → "No Page Configured"
- Native type: object built with { } brackets - not a map. keys()/values() accept it fine ([[type-system]])

## Consumers
- root output repo-info (flatten + keys)
- module deploy-key for_each (dev names only)
- module info-page (prod clone-urls) - commented out

## Notes
- variables.tf validations = the course's lesson on validation blocks:
  repo_max ≤ 10 (ceiling), env whitelist via contains(), and
  length(var.repos) ≤ var.repo_max - a cross-variable reference (needs Terraform 1.9+).