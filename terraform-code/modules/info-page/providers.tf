terraform {
  required_providers {
    github = {
      source  = "integrations/github"
      version = " ~> 6.0"
    }
    time = {
      source  = "hashicorp/time"
      version = "~> 0.9"
    }
  }
}

provider "github" {
  owner = "devbird007"
  token = var.github_token
}