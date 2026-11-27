# Glossary - concept names, one line each

## Expressions
- conditional (ternary): `a ? b : c` - pick one of two values.
- for expression: builds a collection from another collection; optional `if` filter.
- splat (`[*]`, `.*`): one attribute from every element of a list/set/tuple.
- values(): object/map → list of its values (enables splat on objects).
- keys(): map/object → list of names.
- flatten(): removes one nesting level.
- merge(): combine maps; later arguments win.
- try(): fallback value when an access would error.
- type(): console-only (since 1.1) - prints the exact type of any value.

## Types
- tuple: fixed-length, mixed element types. Native result of `[ ]` and `[for ...]`.
- list: open-length, one element type. From functions only.
- object: fixed NAMED attributes, mixed value types. Native result of `{ }` and `{for ... => ...}`.
- map: string keys, one value type. From tomap(), for_each instances, declared constraints.
- structural types = object + tuple. collection types = list + map + set.
- native vs converted: born-this-way vs rebuilt-by-a-declared-type.
- directed conversion: target known → values convert toward it ("false" → false).
- type unification: target unknown → Terraform finds a common type (string usually wins).
- immutable values: conversion never edits - it builds new.
- fail fast: convert explicitly at the boundary so errors happen at the cause.
- the mold: declared type = the shape conversion pours values into.

## Terraform mechanics
- for_each: one instance per map entry or set member; addressed by key.
- instance address: module.repos["dev"].github_repository.mtc_repo["infra"].
- module instance object: one module output per attribute (v.clone-urls).
- plan-time vs apply-time knowledge: for_each keys must be known at plan time.
- keyed identity: instances live at names, not positions - safe to add/remove.
- error cascade: one failed expression poisons others. Fix the FIRST error, not the last.

## Backend & credentials
- cloud block / HCP Terraform: state + runs live at app.terraform.io.
- CLI config file (~/.terraformrc): HCL, hand-edited.
- credentials file (~/.terraform.d/credentials.tfrc.json): JSON, written by terraform login.
- backend vs provider credentials: CLI↔state auth vs provider↔API auth. Different doors.
- TF_VAR_* / TF_TOKEN_*: environment-variable doors for both.

## GitHub
- deploy key: SSH credential scoped to ONE repo; read_only toggles viewer/editor.
- classic PAT scopes: repo (everything repo-ish) + delete_repo (destroy can delete).

## Patterns
- shape adapter: rows → lookup table (`{ for v in rows : v["key-field"] => ... }`).
- write-only vestige: alive in the config, read by nobody (repos.json).