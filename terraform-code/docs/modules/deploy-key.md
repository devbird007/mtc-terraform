# Module: deploy-key - one machine key per repo

**Job:** generate an SSH key pair, give GitHub the public half, write the private half to disk.
Runs once per dev repo (3x) when deploy_key = true. Never applied yet.

## One-breath story
GitHub gets a padlock (public key). The disk gets the key (private). Whoever holds the key authenticates as that ONE repo - no personal GitHub account. Deploy key = one door; personal token = the whole building.

## Blocks
**1. tls_private_key.this** - local key factory
- ED25519: modern, small, fast (RSA would need `rsa_bits`)
- ZERO network calls - pure math inside Terraform
- Both halves stored in STATE, plaintext
- Consumed attributes: `public_key_openssh` (GitHub/ssh wire format), `private_key_openssh`

**2. github_repository_deploy_key.this** - public half → GitHub
- title = `<repo>-key` (visible: Settings → Deploy keys)
- repository = repo NAME only (owner comes from the provider block)
- `read_only = false` → the key grants fetch AND push (editor). true = fetch only (viewer)
- "The machine" = whoever holds the .pem and runs git: my laptop, CI runner, VPS
  - same mechanism as GitLab CI's SSH_PRIVATE_KEY + deploy key
- Least privilege: this project never pushes → `true` would be safer; course sets false to show the option
- GitHub UI view: the "Allow write access" checkbox

**3. local_sensitive_file.ssh_private_key** - private half → disk
- filename = `${path.root}/${repo}.pem` - path.root = ROOT module dir (beside root main.tf); path.module = this module's dir
- file_permission = "0400" - FUNCTIONAL, not cosmetic: ssh refuses group/world-readable private keys
- local_sensitive_file vs local_file: same file, but content shows (sensitive) in plan output

## Shape
```
tls_private_key.this
   ├── github_repository_deploy_key.this    public → GitHub
   └── local_sensitive_file.ssh_private_key private → disk
```
V-shape: both children depend on the key, not on each other → parallel.

## Usage
```bash
GIT_SSH_COMMAND="ssh -i ./mtc-infra-dev.pem" git clone git@github.com:devbird007/mtc-infra-dev.git
```

## Gotchas
- Private keys live in state PLAINTEXT. State-read access = key access.
- Recreating tls_private_key rotates the pair; GitHub + .pem follow (implicit dependency)
- PROVIDERS GAP: providers.tf declares only github; tls + local install as implied providers.