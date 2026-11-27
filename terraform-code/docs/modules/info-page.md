# Module: info-page - portfolio repo (currently commented out)

**Job:** one public repo (`mtc-info-page`) with GitHub Pages showing an index of prod repos.

## Resources
1. github_repository.this - mtc-info-page, public, auto_init, provisioner gated
2. github_repository_pages.this - branch main, path /
3. data.github_user.current - avatar_url + name for the template
4. time_static.this - frozen timestamp; template uses its `.year` for the footer
5. github_repository_file.index - index.md from templates/index.md.tftpl (overwrite_on_create)

## The template
Markdown page: avatar image, intro, then a table built by
`%{ for repo_key, repo_value in repos ~}` - one row per repo:
Project name | Web Page link (or "No Page Configured") | GitHub link.

## Enabling checklist
1. Uncomment the module block in root main.tf
2. `repos = { for k, v in module.repos["prod"].clone-urls : k => v }` - keyed by repo name
3. `run_provisioners = false`
4. PREDICTION TO VERIFY: the template uses dot access with DASHES (`repo_value.pages-url`).
   HCL tokenizes `-` as minus → expect a parse/eval error.
   Likely fix: bracket access `repo_value["pages-url"]`. Grade it when enabled.