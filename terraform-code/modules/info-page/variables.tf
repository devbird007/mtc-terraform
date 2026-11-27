variable "repos" {
  type        = map(any)
  description = "Repos to be fed into the template file for GH Pages"
}

variable "run_provisioners" {
  type    = bool
  default = false
}