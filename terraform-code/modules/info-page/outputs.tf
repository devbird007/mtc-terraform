output "pages-url" {
  value       = github_repository_pages.this.html_url
  description = "Public URL of the mtc-info-page site"
}