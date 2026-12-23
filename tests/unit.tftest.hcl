# Unit tests run against mock providers, so they need no AWS credentials.

run "defaults" {
  command = plan

  assert {
    condition     = output.container_definition.readonlyRootFilesystem && !output.container_definition.privileged
    error_message = "Containers must be unprivileged with a read-only root filesystem by default."
  }

  assert {
    condition     = length(output.container_definition.portMappings) == 0 && length(output.container_definition.mountPoints) == 0
    error_message = "No ports or mount points must be set by default."
  }

  assert {
    condition     = !contains(keys(output.container_definition), "healthCheck") && !contains(keys(output.container_definition), "command")
    error_message = "Unset options must be left out of the definition."
  }
}

run "json_list_output" {
  command = plan

  variables {
    container_ports = [80]
    health_check    = { command = ["CMD", "true"] }
  }

  assert {
    condition     = jsondecode(output.container_definition_json_list)[0].portMappings[0].containerPort == 80
    error_message = "The JSON list output must be an array holding the container."
  }

  assert {
    condition     = output.container_definition.healthCheck.interval == 30
    error_message = "Health check interval must default to 30 seconds."
  }
}

run "rejects_non_s3_environment_files" {
  command = plan

  variables {
    environment_files = [{ type = "http", value = "x" }]
  }

  expect_failures = [var.environment_files]
}
