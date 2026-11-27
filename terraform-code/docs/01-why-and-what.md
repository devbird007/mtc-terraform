# Why does this exist

Learning project from the Udemy MTC Terraform course.
Goal: stop clicking in the GitHub UI. Manage repos as code.

# What it does, in plain words

Think: cookie cutter.

- Ingredients: one CSV file listing 3 apps (infra, backend, frontend)
- Mold: 2 environments (dev, prod)
- Output: 6 repos named `mtc-<app>-<env>`

| Env | Repos | Visibility | Pages |
|-----|-------|------------|-------|
| dev | mtc-infra-dev, mtc-backend-dev, mtc-frontend-dev | private | never |
| prod | mtc-infra-prod, mtc-backend-prod, mtc-frontend-prod | public | frontend only |

For each repo, Terraform:
1. Creates the repo (auto_init = true, so a branch exists for file pushes)
2. Pushes a README.md built from a template (includes my GitHub username)
3. Pushes a starter file (main.tf / main.py / main.js)
4. Enables GitHub Pages - only when pages=true AND env != dev (today: frontend-prod only)
5. Optionally clones locally / opens in browser (gated by run_provisioners, default OFF)
6. Outputs clone URLs

Two optional extras, both OFF:
- [[module-deploy-key]] - machine SSH key per dev repo
- [[module-info-page]] - public portfolio repo listing prod repos