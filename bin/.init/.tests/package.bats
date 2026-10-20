#!/usr/bin/env bats
# Copyright (c) 2026 Joseph Hale
# SPDX-License-Identifier: MPL-2.0

# shellcheck source=bin/.init/copy-working-tree
source "$BATS_TEST_DIRNAME/../copy-working-tree"

setup_file() {
	unset "${!GIT_@}"
	make_project "${BATS_FILE_TMPDIR:?}/project"
	bin/init --name widget --owner "Acme Corp" --repository https://github.com/acme/widget --license MIT
}

setup() {
	cd "$BATS_FILE_TMPDIR/project"
}

@test "writes the given name, repository and license into Cargo.toml" {
	grep -q '^name = "widget"$' Cargo.toml
	grep -q '^repository = "https://github.com/acme/widget"$' Cargo.toml
	grep -q '^license = "MIT"$' Cargo.toml
}

@test "tells the README to cargo add the package" {
	grep -q '^cargo add widget$' README.md
}
