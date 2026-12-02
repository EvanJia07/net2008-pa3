terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "4.7.0"
    }
  }
}

provider "docker" {
  host = "unix:///var/run/docker.sock"
}

# Create the Docker network
resource "docker_network" "pa3_network" {
  name = "pa3-net"
}

# Create the shared output volume
resource "docker_volume" "pa3_output" {
  name = "pa3-out"
}

# Use the application image we built in Stage A
resource "docker_image" "app_image" {
  name         = "net2008-pa3:1.0"
  keep_locally = true
}

# Download the Debian image for the report container
resource "docker_image" "report_image" {
  name         = "debian:bookworm-slim"
  keep_locally = true
}

# Create the application container
resource "docker_container" "app" {
  name  = "pa3-app"
  image = docker_image.app_image.image_id

  command  = ["/data/access.log", "/out"]
  must_run = false
  networks_advanced {
    name = docker_network.pa3_network.name
  }

  volumes {
    host_path      = abspath("${path.module}/../data")
    container_path = "/data"
    read_only      = true
  }

  volumes {
    volume_name    = docker_volume.pa3_output.name
    container_path = "/out"
  }

  labels {
    label = "owner"
    value = var.student_id_last4
  }
}

# Create the report container
resource "docker_container" "report" {
  name  = "pa3-report"
  image = docker_image.report_image.image_id

  command = ["sleep", "infinity"]

  ports {
    internal = 80
    external = var.report_port
  }

  networks_advanced {
    name = docker_network.pa3_network.name
  }

  volumes {
    volume_name    = docker_volume.pa3_output.name
    container_path = "/out"
  }

  labels {
    label = "owner"
    value = var.student_id_last4
  }
}