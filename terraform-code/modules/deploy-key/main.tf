variable "repo_name" {
  description = "The name of the repository that needs a key."
  type        = string
}

resource "tls_private_key" "this" {
  algorithm = "ED25519"
}

resource "github_repository_deploy_key" "this" {
  title      = "${var.repo_name}-key"
  repository = var.repo_name
  key        = tls_private_key.this.public_key_openssh
  read_only  = false
}

resource "local_sensitive_file" "ssh_private_key" {
  content         = tls_private_key.this.private_key_openssh
  filename        = "${path.root}/${var.repo_name}.pem"
  file_permission = "0400"
}