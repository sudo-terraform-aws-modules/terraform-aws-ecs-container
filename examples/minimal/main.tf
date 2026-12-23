module "container" {
  source = "../../"

  name            = "app"
  image           = "public.ecr.aws/nginx/nginx:stable"
  container_ports = [80]
}
