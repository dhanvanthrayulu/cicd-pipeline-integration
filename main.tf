terraform {
  backend "local" {}

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.2"
    }
  }
}

provider "docker" {}

resource "docker_network" "app_network" {
  name   = "cicd-app-network"
  driver = "bridge"
}

data "docker_image" "flask" {
  name = "cicd-flask-image:1.0"
}

resource "docker_image" "nginx" {
  name         = "nginx:stable-alpine"
  keep_locally = true
}

resource "docker_container" "flask" {
  name  = "cicd-flask-app"
  image = data.docker_image.flask.id

  networks_advanced {
    name = docker_network.app_network.name
  }
}

resource "docker_container" "nginx" {
  name  = "cicd-nginx"
  image = docker_image.nginx.image_id

  ports {
    internal = 80
    external = 18080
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
  value = "http://localhost:18080"
}

output "health_url" {
  value = "http://localhost:18080/health"
}
