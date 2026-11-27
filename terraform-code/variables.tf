variable "github_token" {
  description = "Github Personal Access Token"
  type        = string
  sensitive   = true
}

variable "deploy_key" {
  type    = bool
  default = false
}

variable "environments" {
  type    = set(string)
  default = ["dev", "prod"]
}