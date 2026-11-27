# Gotchas - every wall hit, and the fix

## Auth
1. HCP token expired → `unauthorized` on ANY command.
   Fix: new token (app.terraform.io → Account Settings → Tokens) → hand-edit the credentials block in ~/.terraformrc (logout refuses manual blocks) → chmod 600.
2. GitHub token expired → `401 Bad credentials` on plan.
   Fix: new classic PAT (scopes repo + delete_repo) → TF_VAR_github_token via ~/.tf-secrets → delete old token on GitHub.
3. Never store tokens in terraform.tfvars. Both credential channels live outside the repo.

## Console
4. `terraform console` + cloud block → vars "known after apply", for_each errors at startup.
   NOT a config bug (plan works). Health checks = plan. Experiments = [[sandbox]].

## Types
5. csvdecode: all cells are strings. "False" is text. Module wants bool → `tobool(lower(...))` (fail fast).
6. Splat (`[*]`, `.*`) only walks lists/sets/tuples. for_each collections and objects → for expressions or `values(x)[*]`.
7. toset/tolist on mixed primitives → silent unification to string; sets dedupe → silent data loss (`toset([1,"1"])` → one element).
8. For-expressions never produce maps/lists - brackets decide: `[ ]`=tuple, `{ }`=object.
9. "Dropped" attributes = ABSENT in the converted value. Not null. Not hidden. Conversion builds a new value; the original is immutable.

## Project state
1.  deploy-key module lacks tls/local provider declarations → implied install; declare explicitly in rebuild.
2.  files/*.auto.tfvars never load (subdirectory). files/prod.tfvars has undeclared varsource.
3.  info-page template: dot access with dashes (`pages-url`) - PREDICTION: parse error when enabled; fix = bracket access.
4.  `version = " ~> 6.0"` leading space in both modules: parsed fine in practice (plan succeeded). Cosmetic, not a bug - earlier refresher overstated it.