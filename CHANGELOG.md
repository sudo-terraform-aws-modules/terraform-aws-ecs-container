# Changelog

All notable changes to this module are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the module uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [2.0.0] - 2026-12-23

### Added

- `health_check`, `stop_timeout` and `docker_labels` variables
- Examples, unit tests and CI from the SUDO module template

### Changed

- **Breaking:** `container_ports` defaults to `[]` instead of `[8080]`
- **Breaking:** requires Terraform >= 1.3.0
- `mount_points` defaults to `[]`, and `command` is left out when unset

[Unreleased]: https://github.com/sudo-terraform-aws-modules/terraform-aws-ecs-container/compare/v2.0.0...HEAD
[2.0.0]: https://github.com/sudo-terraform-aws-modules/terraform-aws-ecs-container/releases/tag/v2.0.0
