resource "docker_image" "web" {
  name = "cis4930-validation-web:local"

  build {
    context = "${path.module}/app"
  }

  triggers = {
    dockerfile_sha256 = filesha256("${path.module}/app/Dockerfile")
    config_sha256     = filesha256("${path.module}/app/default.conf")
  }
}

resource "docker_image" "test_client" {
  name         = "alpine:3.21"
  keep_locally = false
}

resource "docker_network" "app" {
  name = "cis4930-app-net"
}

resource "docker_container" "web" {
  name  = "web"
  image = docker_image.web.image_id

  networks_advanced {
    name    = docker_network.app.name
    aliases = ["web"]
  }

  mounts {
    target    = "/usr/share/nginx/html/index.html"
    source    = abspath("${path.module}/site/index.html")
    type      = "bind"
    read_only = true
  }

  ports {
    internal = 80
    external = 8080
    ip       = "127.0.0.1"
  }

  restart = "unless-stopped"
}

resource "docker_container" "test_client" {
  name  = "test-client"
  image = docker_image.test_client.image_id

  command = ["sh", "-c", "while true; do sleep 3600; done"]

  networks_advanced {
    name = docker_network.app.name
  }

  depends_on = [docker_container.web]
}

