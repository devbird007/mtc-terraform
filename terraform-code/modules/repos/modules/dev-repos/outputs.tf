output "clone-urls" {
  value = { for k, v in github_repository.mtc_repo : v.name => {
    ssh-clone-url  = v.ssh_clone_url,
    http-clone-url = v.http_clone_url,
    pages-url      = try(github_repository_pages.mtc_repo_hosting[k].html_url, "No Page Configured")
  } }
  description = "Repository Names and URLs"
}