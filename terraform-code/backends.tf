# terraform {
#   backend "local" {
#     path = "../state/terraform.tfstate"
#   }
# }

terraform {

  cloud {
    organization = "mtc-manny-2026"
    workspaces {
      name = "dev"
    }
  }
}