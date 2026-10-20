#!/usr/bin/env bats
# Copyright (c) 2026 Joseph Hale
# SPDX-License-Identifier: MPL-2.0

# shellcheck source=bin/.init/copy-working-tree
source "$BATS_TEST_DIRNAME/../copy-working-tree"

setup_file() {
	unset "${!GIT_@}"
	make_project "${BATS_FILE_TMPDIR:?}/project"
	bin/init --name widget --owner "Acme Corp" --repository https://github.com/acme/widget
}

setup() {
	cd "$BATS_FILE_TMPDIR/project"
}

@test "declares the module at the given repository" {
	grep -q '^module github.com/acme/widget$' go.mod
}

@test "names the released binaries after the package" {
	grep -q '^project_name: widget$' .goreleaser.yaml
}

@test "tells the README to go install the command" {
	grep -q '^go install github.com/acme/widget@latest$' README.md
}
