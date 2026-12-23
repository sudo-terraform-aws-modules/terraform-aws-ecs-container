<!-- prettier-ignore-start -->
# terraform-aws-ecs-container

| [![Terraform CI](https://github.com/sudo-terraform-aws-modules/terraform-aws-ecs-container/actions/workflows/main.yml/badge.svg)](https://github.com/sudo-terraform-aws-modules/terraform-aws-ecs-container/actions/workflows/main.yml) | [![Terraform](https://img.shields.io/badge/terraform-%3E%3D1.3.0-7B42BC?logo=terraform)](versions.tf) | [![License](https://img.shields.io/github/license/sudo-terraform-aws-modules/terraform-aws-ecs-container)](LICENSE) |
| --- | --- | --- |

<img width="600" alt="SUDO x AWS" src="https://github.com/user-attachments/assets/f7044ff9-afce-4811-91c6-2f3c95635abb" />

A helper module that builds a typed, validated ECS container definition. Creates no AWS resources; outputs a container definition object and JSON strings for use with the `ecs-task` module.

## Usage

### Single Container (Fargate)

```hcl
module "container" {
  source  = "sudo-terraform-aws-modules/ecs-container/aws"
  version = "2.0.0"

  name            = "app"
  image           = "nginx:latest"
  cpu             = 256
  memory          = 512
  container_ports = [80]
}

module "task" {
  source  = "sudo-terraform-aws-modules/ecs-task/aws"
  version = "2.0.0"

  name                  = "my-task"
  cpu                   = 256
  memory                = 512
  container_definitions = module.container.container_definition_json_list
}
```

### Multi-Container Task

```hcl
module "app" {
  source  = "sudo-terraform-aws-modules/ecs-container/aws"
  version = "2.0.0"

  name            = "app"
  image           = "myapp:latest"
  cpu             = 512
  memory          = 1024
  container_ports = [8080]
  environment     = [{ name = "ENV", value = "prod" }]
  log_configuration = {
    logDriver = "awslogs"
    options = {
      awslogs-group         = "/ecs/my-task"
      awslogs-region        = "us-east-1"
      awslogs-stream-prefix = "app"
    }
  }
}

module "sidecar" {
  source  = "sudo-terraform-aws-modules/ecs-container/aws"
  version = "2.0.0"

  name      = "datadog-agent"
  image     = "datadog/agent:latest"
  cpu       = 128
  memory    = 256
  essential = false
  secrets   = [{ name = "DD_API_KEY", value_from = "arn:aws:ssm:us-east-1:123456789012:parameter/datadog/api-key" }]
}

module "task" {
  source  = "sudo-terraform-aws-modules/ecs-task/aws"
  version = "2.0.0"

  name   = "my-task"
  cpu    = 640
  memory = 1280

  container_definitions = jsonencode([
    module.app.container_definition,
    module.sidecar.container_definition,
  ])
}
```

### Container with Health Check and Secrets

```hcl
module "container" {
  source  = "sudo-terraform-aws-modules/ecs-container/aws"
  version = "2.0.0"

  name            = "api"
  image           = "myapi:latest"
  cpu             = 256
  memory          = 512
  container_ports = [3000]

  secrets = [
    { name = "DB_PASSWORD", value_from = "arn:aws:secretsmanager:us-east-1:123456789012:secret:db-password" }
  ]

  health_check = {
    command  = ["CMD-SHELL", "curl -f http://localhost:3000/health || exit 1"]
    interval = 30
    timeout  = 5
    retries  = 3
  }

  stop_timeout             = 30
  readonly_root_filesystem = true
}
```

See [examples/minimal](examples/minimal) and [examples/complete](examples/complete).

## Things to know before you apply

**No port is exposed by default.** `container_ports` was `[8080]` in 1.x and is now empty. Set it explicitly if you relied on the default.

**Use `secrets` for sensitive values.** Anything in `environment` is readable in the task definition.

<!-- prettier-ignore-end -->

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.3.0 |

## Providers

No providers.

## Modules

No modules.

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_command"></a> [command](#input\_command) | (optional) Specify the custom command for the container. Overrides comamnd\_str if specified. Default uses the CMD specified in the container image. | `list(string)` | `null` | no |
| <a name="input_command_str"></a> [command\_str](#input\_command\_str) | (optional) Specify the command in string format which will be converted to list. Default: null | `string` | `null` | no |
| <a name="input_container_ports"></a> [container\_ports](#input\_container\_ports) | (optional) Container ports, use this if you don't want to specify host ports. Default: [] | `list(number)` | `[]` | no |
| <a name="input_cpu"></a> [cpu](#input\_cpu) | (optional) Specify the number of CPUs for the container. Default: 512 | `number` | `256` | no |
| <a name="input_docker_labels"></a> [docker\_labels](#input\_docker\_labels) | (optional) Docker labels to add to the container. Default: null | `map(string)` | `null` | no |
| <a name="input_entry_point"></a> [entry\_point](#input\_entry\_point) | (optional) Specify the custom entry point for the container. Default uses the ENTRYPOINT specified in container image. | `list(string)` | `null` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | (optional) Environment variables | <pre>list(object({<br/>    name  = string<br/>    value = string<br/>  }))</pre> | `[]` | no |
| <a name="input_environment_files"></a> [environment\_files](#input\_environment\_files) | (optional) Environment files | <pre>list(object({<br/>    value = string<br/>    type  = string<br/>  }))</pre> | `[]` | no |
| <a name="input_essential"></a> [essential](#input\_essential) | (optional) Specify if the container is essential | `bool` | `true` | no |
| <a name="input_health_check"></a> [health\_check](#input\_health\_check) | (optional) Container health check configuration. Default: null (uses health check from the container image) | <pre>object({<br/>    command     = list(string)<br/>    interval    = optional(number, 30)<br/>    timeout     = optional(number, 5)<br/>    retries     = optional(number, 3)<br/>    startPeriod = optional(number, null)<br/>  })</pre> | `null` | no |
| <a name="input_image"></a> [image](#input\_image) | (optional) Container Image. Default: nginx | `string` | `"nginx:latest"` | no |
| <a name="input_log_configuration"></a> [log\_configuration](#input\_log\_configuration) | The log configuration specification for the container. | `any` | `null` | no |
| <a name="input_memory"></a> [memory](#input\_memory) | The amount (in MiB) of memory to present to the container. If your container attempts to exceed the memory specified here, the container is killed. Default: 512 | `number` | `512` | no |
| <a name="input_memory_reservation"></a> [memory\_reservation](#input\_memory\_reservation) | The soft limit (in MiB) of memory to reserve for the container. When system memory is under contention, Docker attempts to keep the container memory to this soft limit. | `number` | `null` | no |
| <a name="input_mount_points"></a> [mount\_points](#input\_mount\_points) | (optional) Mount points to add to the container. source\_volume must match a volume defined in the task definition. | <pre>list(object({<br/>    source_volume  = string<br/>    container_path = string<br/>    read_only      = bool<br/>  }))</pre> | `[]` | no |
| <a name="input_name"></a> [name](#input\_name) | (optional) Container Name. Default: randomly generated name | `string` | `"default"` | no |
| <a name="input_port_mappings"></a> [port\_mappings](#input\_port\_mappings) | (optional) Use container\_ports unless you want to explicitly specify host ports which is not recommended. Default: [] | <pre>list(object({<br/>    container_port = number<br/>    host_port      = number<br/>    protocol       = string<br/>  }))</pre> | `[]` | no |
| <a name="input_privileged"></a> [privileged](#input\_privileged) | (optional) The containers should run in privileged mode? Default: false | `bool` | `false` | no |
| <a name="input_readonly_root_filesystem"></a> [readonly\_root\_filesystem](#input\_readonly\_root\_filesystem) | (optional) Specify if the root file system should be readonly. Default: true | `bool` | `true` | no |
| <a name="input_secrets"></a> [secrets](#input\_secrets) | (optional) describe your variable | <pre>list(object({<br/>    name       = string<br/>    value_from = string<br/>  }))</pre> | `[]` | no |
| <a name="input_stop_timeout"></a> [stop\_timeout](#input\_stop\_timeout) | (optional) Time (in seconds) to wait before the container is forcefully killed if it doesn't stop gracefully. Default: null (uses Docker default of 30s) | `number` | `null` | no |
| <a name="input_working_directory"></a> [working\_directory](#input\_working\_directory) | (optional) Specify the working directory for the container. Default uses the WORKDIR specified in the container image. | `string` | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_container_definition"></a> [container\_definition](#output\_container\_definition) | Container definition as a Terraform object |
| <a name="output_container_definition_json"></a> [container\_definition\_json](#output\_container\_definition\_json) | Container definition as a JSON object string (single container) |
| <a name="output_container_definition_json_list"></a> [container\_definition\_json\_list](#output\_container\_definition\_json\_list) | Container definition as a JSON array string (pass directly to ecs-task container\_definitions) |
<!-- END_TF_DOCS -->
