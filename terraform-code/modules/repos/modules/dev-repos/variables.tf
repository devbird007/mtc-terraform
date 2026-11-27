variable "env" {
  type        = string
  description = "Deployment environment"

  validation {
    condition     = contains(["dev", "prod"], var.env)
    error_message = "Env must be 'dev' or 'prod'"
  }
}

variable "repo_max" {
  description = "This var controls the max no. of repos only"
  type        = number
  default     = 2
  validation {
    condition     = var.repo_max <= 10
    error_message = "Do not deploy more than 10 repositories."
  }
}

variable "repos" {
  description = "Names of the repositories"
  type = map(object({
    lang     = string
    filename = string
    pages    = bool
  }))

  validation {
    condition     = length(var.repos) <= var.repo_max
    error_message = "Please do not deploy more repos than the repo_max allows."
  }
}

variable "run_provisioners" {
  type    = bool
  default = false
}
