variable "docker_host" {
  description = "Docker daemon socket. On Docker Desktop for Mac the default usually works; otherwise use unix:///Users/<you>/.docker/run/docker.sock"
  type        = string
  default     = "unix:///var/run/docker.sock"
}

variable "network_name" {
  description = "Name of the Docker bridge network shared by all services (Puppet attaches to this)"
  type        = string
  default     = "pastebin_network"
}

variable "mongo_image" {
  description = "MongoDB image"
  type        = string
  default     = "mongo:7.0"
}

variable "redis_image" {
  description = "Redis image"
  type        = string
  default     = "redis:7.2-alpine"
}
