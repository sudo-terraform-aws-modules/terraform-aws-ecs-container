output "container_definitions" {
  description = "JSON array to pass to the ecs-task module"
  value       = module.container.container_definition_json_list
}
