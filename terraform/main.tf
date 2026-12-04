# ---------------------------------------------------------------------------
# Terraform: provisions the INFRASTRUCTURE layer of Containerized Snippets
#   - private bridge network
#   - persistent volumes
#   - data tier containers (MongoDB 7.0 + Redis 7.2) with health checks
# The application tier (backend + frontend) is configured by Puppet.
# ---------------------------------------------------------------------------

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {
  host = var.docker_host
}

# ---------- Network ----------
resource "docker_network" "app" {
  name   = var.network_name
  driver = "bridge"
}

# ---------- Volumes ----------
resource "docker_volume" "mongodb_data" {
  name = "pastebin_mongodb-data"
}

resource "docker_volume" "redis_data" {
  name = "pastebin_redis-data"
}

# ---------- Images ----------
resource "docker_image" "mongodb" {
  name         = var.mongo_image
  keep_locally = true
}

resource "docker_image" "redis" {
  name         = var.redis_image
  keep_locally = true
}

# ---------- MongoDB ----------
resource "docker_container" "mongodb" {
  name    = "pastebin_mongodb"
  image   = docker_image.mongodb.image_id
  restart = "unless-stopped"

  networks_advanced {
    name    = docker_network.app.name
    aliases = ["mongodb"]
  }

  volumes {
    volume_name    = docker_volume.mongodb_data.name
    container_path = "/data/db"
  }

  healthcheck {
    test         = ["CMD", "mongosh", "--eval", "db.runCommand({ ping: 1 })"]
    interval     = "10s"
    timeout      = "5s"
    retries      = 5
    start_period = "5s"
  }

  # Block until the health check passes, so Puppet never starts the app early
  wait         = true
  wait_timeout = 120
}

# ---------- Redis ----------
resource "docker_container" "redis" {
  name    = "pastebin_redis"
  image   = docker_image.redis.image_id
  restart = "unless-stopped"

  networks_advanced {
    name    = docker_network.app.name
    aliases = ["redis"]
  }

  volumes {
    volume_name    = docker_volume.redis_data.name
    container_path = "/data"
  }

  healthcheck {
    test         = ["CMD", "redis-cli", "ping"]
    interval     = "10s"
    timeout      = "5s"
    retries      = 5
    start_period = "5s"
  }

  wait         = true
  wait_timeout = 60
}
