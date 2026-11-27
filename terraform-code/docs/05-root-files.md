# Root files (everything except main.tf)

## providers.tf
- github (integrations/github, `~> 6.0`) - owner `devbird007`, token = var.github_token
- random (hashicorp/random, `~> 3.0`) - declared but UNUSED. Vestige.
- No `required_version` block - CLI upgrades never blocked.

## backends.tf
- Active: cloud block → org `mtc-manny-2026`, workspace `dev`
- Commented: local backend (`../state/terraform.tfstate`) - pre-cloud era
- Workspace executes LOCALLY (provisioners need my machine; plan output style confirms it)

## variables.tf (root)
| Variable | Type | Notes |
|---|---|---|
| github_token | string, sensitive | feed via TF_VAR_github_token |
| deploy_key | bool, default false | the deploy-key switch |
| environments | set(string), default ["dev","prod"] | drives module.repos for_each |

## locals.tf
Original hardcoded repos map (infra/backend/frontend; lang, filename, pages).
Superseded by repos.csv. Kept as the lesson progression. All pages=false now.

## repos.csv - the source of truth
```
environment,lang,filename,pages
infra,terraform,main.tf,False
backend,python,main.py,False
frontend,javascript,main.js,True
```
- csvdecode: header row = keys; every cell verbatim string. "False" is text, not bool.
- Environment keys must stay unique (duplicate → for-expression error; no `...` grouping).

## repos.json - write-only vestige
Written by local_file.repos. Read by nobody.

## terraform.tfvars - REMOVE
Holds a github_token line. Wrong home for secrets → [[03-how-i-run-it]], then delete the file.

## files/ - var-file experiments (course lesson)
- `*.auto.tfvars` auto-load ONLY from the working directory. In files/ = never load.
- files/prod.tfvars sets `varsource` - a variable that does not exist. Only surfaces as an undeclared-variable warning if passed via -var-file.