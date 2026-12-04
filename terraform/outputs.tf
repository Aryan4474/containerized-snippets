output "network_name" {
  description = "Network created by Terraform"
  value       = docker_network.app.name
}

output "mongodb_container" {
  description = "MongoDB container name"
  value       = docker_container.mongodb.name
}

output "redis_container" {
  description = "Redis container name"
  value       = docker_container.redis.name
}

output "next_step" {
  description = "What to run after terraform apply"
  value       = "Run ./scripts/puppet-apply.sh to deploy backend + frontend, then open http://localhost:3000"
}
