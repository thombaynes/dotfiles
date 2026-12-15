# asdf

Installs the runtime versions listed in `modules/zsh/runtime-versions/.tool-versions` with [asdf](https://asdf-vm.com/) and its plugins. The `asdf` binary comes from the profile's package manager (`modules/packages`: `asdf` in the Brewfile and Portlist; its MacPorts build pulls in the `go` port as a build dependency). This module runs after `zsh`, which links `.tool-versions` into `~`, and before `ergo`, whose Go CLI for the Bedrock setup needs the `golang` runtime.

Go, Terraform and OpenTofu are therefore asdf-managed, not `brew` / MacPorts packages. For each `tool version` line the module adds the plugin when missing, then installs that version. `task status` reports missing plugins and versions without installing anything. `opentofu` is the CLI for the local `infra/` project in the home repo.
