## Commented out because it costs a lot of pointless wasteful github actions runs
# module "info-page" {
#   source           = "./modules/info-page"
#   repos            = { for k, v in module.repos["prod"].clone-urls : k => v }
#   run_provisioners = false
# }

# output "info-page-url" {
#   value = module.info-page.pages-url
# }