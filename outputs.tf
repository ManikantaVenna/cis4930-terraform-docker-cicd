output "application_url" {
  description = "URL exposed on the Linux host."
  value       = "http://127.0.0.1:8080"
}

output "network_name" {
  description = "User-defined Docker network shared by both containers."
  value       = docker_network.app.name
}

output "container_names" {
  description = "The two containers managed by Terraform."
  value       = [docker_container.web.name, docker_container.test_client.name]
}

