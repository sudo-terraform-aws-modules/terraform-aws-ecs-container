module "container" {
  source = "../../"

  name            = "api"
  image           = "public.ecr.aws/nginx/nginx:stable"
  cpu             = 256
  memory          = 512
  container_ports = [8080]
  stop_timeout    = 60

  environment = [
    { name = "LOG_LEVEL", value = "info" }
  ]

  secrets = [
    { name = "DB_PASSWORD", value_from = var.db_password_arn }
  ]

  health_check = {
    command = ["CMD-SHELL", "curl -f http://localhost:8080/health || exit 1"]
  }

  mount_points = [
    { source_volume = "data", container_path = "/data", read_only = false }
  ]

  log_configuration = {
    logDriver = "awslogs"
    options = {
      awslogs-group         = "/ecs/api"
      awslogs-region        = "eu-west-1"
      awslogs-stream-prefix = "api"
    }
  }

  docker_labels = {
    team = "platform"
  }
}
