data "terraform_remote_state" "repos" {
  backend = "remote"
  config = {
    organization = "mtc-manny-2026"
    workspaces = {
      name = "mtc-repos"
    }
  }
}

locals {
  repos = { for k, v in data.terraform_remote_state.repos.outputs.clone_urls["prod"].clone-urls : k => v }
}

resource "github_repository" "this" {
  name        = "mtc-info-page"
  description = "Repository Information for MTC"
  visibility  = "public"
  auto_init   = true

  provisioner "local-exec" {
    command = var.run_provisioners ? "gh repo view ${self.name} --web" : "echo 'skip repo view'"
  }
}

resource "github_repository_pages" "this" {
  repository = github_repository.this.name

  source {
    branch = "main"
    path   = "/"
  }
}

data "github_user" "current" {
  username = ""
}

resource "time_static" "this" {}

resource "github_repository_file" "index" {
  repository = github_repository.this.name
  branch     = "main"
  file       = "index.md"
  content = templatefile("${path.module}/templates/index.md.tftpl", {
    avatar = data.github_user.current.avatar_url
    name   = data.github_user.current.name
    date   = time_static.this.year
    repos  = local.repos
  })
  overwrite_on_create = true
}