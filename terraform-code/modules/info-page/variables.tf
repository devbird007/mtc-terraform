variable "github_token" {
  description = "Github Personal Access Token"
  type        = string
  sensitive   = true
}

variable "run_provisioners" {
  type    = bool
  default = false
}