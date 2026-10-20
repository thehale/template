#!/usr/bin/env bats
# Copyright (c) 2026 Joseph Hale
# SPDX-License-Identifier: MPL-2.0

# shellcheck source=bin/.init/copy-working-tree
source "$BATS_TEST_DIRNAME/../copy-working-tree"

setup_file() {
	unset "${!GIT_@}"
	make_project "${BATS_FILE_TMPDIR:?}/project"
	bin/init --name my-widget --owner "Acme" --repository https://github.com/acme/widget --license MIT
}

setup() {
	cd "$BATS_FILE_TMPDIR/project"
}

@test "writes the given name, owner, repository and license into pyproject.toml" {
	grep -q '^name = "my-widget"$' pyproject.toml
	grep -q '^  { name = "Acme", email = ' pyproject.toml
	grep -q '^Source = "https://github.com/acme/widget"$' pyproject.toml
	grep -q '^license = "MIT"$' pyproject.toml
}

@test "builds with hatchling" {
	grep -q '^build-backend = "hatchling.build"$' pyproject.toml
}

@test "imports a hyphenated package by its module name" {
	grep -q '^from my_widget import greeting$' tests/test_greeting.py
}

@test "tells the README to pip install the package" {
	grep -q '^pip install my-widget$' README.md
}
