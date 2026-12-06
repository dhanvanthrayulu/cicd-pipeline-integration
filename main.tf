terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.2"
    }
  }
}

provider "docker" {}

resource "docker_network" "app_network" {
  name   = "secure-app-network"
  driver = "bridge"
}

data "docker_image" "flask" {
  name = "secure-flask-app:1.0"
}

resource "docker_image" "nginx" {
  name         = "nginx:stable-alpine"
  keep_locally = true
}

resource "docker_container" "flask" {
  name  = "flask-app"
  image = data.docker_image.flask.id

  networks_advanced {
    name = docker_network.app_network.name
  }
}

resource "docker_container" "nginx" {
  name  = "secure-nginx"
  image = docker_image.nginx.image_id

  ports {
    internal = 80
    external = 8080
    ip       = "127.0.0.1"
  }

  networks_advanced {
    name = docker_network.app_network.name
  }

  mounts {
    type      = "bind"
    source    = abspath("${path.module}/nginx.conf")
    target    = "/etc/nginx/conf.d/default.conf"
    read_only = true
  }

  depends_on = [docker_container.flask]

  lifecycle {
    replace_triggered_by = [docker_container.flask]
  }
}

output "application_url" {
  value = "http://localhost:8080"
}

output "health_url" {
  value = "http://localhost:8080/health"
}
