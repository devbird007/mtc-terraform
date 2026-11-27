# Terraform type system - what this project taught me

Every claim verified in terraform console unless marked PREDICTION.

## The one rule that fixes most confusion
Expressions natively produce ONLY tuples and objects.
- `[ ... ]` → tuple
- `{ ... }` → object
- For-expressions NEVER produce maps or lists. The BRACKETS decide - not the source type.
- Verified: `{ for k, v in obj : k => v }` → object. Even over a real map source, { } brackets give an object.

Real collections appear only from:
- functions: tomap, tolist, toset, keys, values, flatten
- csvdecode's OUTER list (elements are still objects)
- declared type constraints (variable / output `type =`)
- for_each instance collections: module.repos, github_repository.mtc_repo

## tuple vs list
| | list | tuple |
|---|---|---|
| length | any | fixed at write time |
| element types | all same | each can differ |

`[1, "hello", true]` is a tuple - `type()` proves it: `tuple([number, string, bool])`.
Real lists come from functions (flatten, tolist, keys, values) - not literals.

## object vs map
| | map | object |
|---|---|---|
| keys | strings, any | fixed named attributes |
| values | all one type | each can differ |

## Native vs converted
- Native = what the expression gives birth to. Converted = what a declared type (or tomap/tolist) rebuilds.
- Conversion builds a NEW value. Terraform values are immutable - never edited.
- "Dropped" = not copied into the converted value. ABSENT ≠ null ≠ hidden.
- The declared type is the mold. Proof: repos.csv rows carry `environment`; the module declares 3 fields; the module never sees environment.
- Target decides the trim: declare map(any) and all four fields survive as entries.

## Implicit conversion - two flavors
- DIRECTED: target type known (module declares bool) → values convert toward it. `"false"` → false.
- UNIFICATION: target unknown (toset on a mixed tuple) → Terraform searches for a common type.
  - `toset([1, "hello", true])` → `toset(["1","hello","true"])` - everything became string.
  - DANGER: `toset([1, "1"])` → `toset(["1"])` - silent dedupe = silent data loss.
- Fail fast: convert explicitly at the boundary (tobool, tonumber, tostring).

## Display signatures (console AND terraform output)
| Shown | Type |
|---|---|
| `[...]` bare | tuple |
| `tolist([...])` | list |
| `toset([...])` | set |
| `{...}` bare | object |
| `tomap({...})` | map |
Strings print quoted; bools/numbers print bare. Attributes/keys print sorted lexically.

## type()
Exists - console-only since Terraform 1.1. Not usable in .tf files. Wrap anything: `type(expr)`.

## Splat expressions
- `[*]` and legacy `.*` iterate lists/sets/tuples ONLY.
- for_each resources/modules = maps of instances → splat FAILS on them. Use for expressions, or `values(x)[*]`.
- Non-list operand: treated as a single element (that's why splat on an object errors with "no attribute named ...").

## The verified pipeline (repos.csv → module input)
| Stage | Expression | Verified type |
|---|---|---|
| 1 | `file("repos.csv")` | string |
| 2 | `csvdecode(...)` | `list(object({environment, filename, lang, pages}))` - all strings |
| 3 | `{ for v in ... : v["environment"] => merge(v, {pages = lower(...)}) }` | `object({infra: {4 strings}, backend: ..., frontend: ...})` - env still inside, pages still string |
| 4 | through `type = map(object({lang, filename, pages: bool}))` | real `map(object({...}))` - env DROPPED, pages bool |

Stage 4 proof method: output block with `type` constraint (Terraform 1.15+), apply, `terraform output`.

## Worked example
The deploy-key for_each line, layer by layer: [[root-main]].