#!/usr/bin/env bats
# Copyright (c) 2026 Joseph Hale
# SPDX-License-Identifier: MPL-2.0

# shellcheck source=bin/.init/copy-working-tree
source "$BATS_TEST_DIRNAME/../copy-working-tree"

setup_file() {
	unset "${!GIT_@}"
	make_project "${BATS_FILE_TMPDIR:?}/project"
}

setup() {
	cp -R "$BATS_FILE_TMPDIR/project" "${BATS_TEST_TMPDIR:?}/project"
	cd "$BATS_TEST_TMPDIR/project"
	export MISE_TRUSTED_CONFIG_PATHS="$PWD"
	source bin/.init/repository
}

@test "refuses to start without an owner" {
	export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1

	run "$PWD/bin/init" --name widget

	[ "$status" -eq 1 ]
	[[ "$output" == *"    bin/init --owner"* ]]
	[ -z "$(git status --porcelain)" ]
}

@test "refuses to start without an email for git" {
	unset GIT_AUTHOR_EMAIL GIT_COMMITTER_EMAIL EMAIL
	export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
	export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=user.useConfigOnly GIT_CONFIG_VALUE_0=true

	run "$PWD/bin/init" --name widget --owner "Acme Corp"

	[ "$status" -eq 1 ]
	[[ "$output" == *"    git config --global user.email"* ]]
	[ -z "$(git status --porcelain)" ]
}

@test "refuses a dirty working tree" {
	echo "scratch" >notes.md

	run "$PWD/bin/init" --name widget --owner "Acme Corp"

	[ "$status" -eq 1 ]
	[[ "$output" == *"working tree has changes"* ]]
	[[ "$output" == *"    "* ]]
}

@test "refuses a license it does not know" {
	run "$PWD/bin/init" --name widget --owner "Acme Corp" --license not-a-license

	[ "$status" -eq 1 ]
	[[ "$output" == *"not-a-license"* ]]
	[ ! -e Cargo.toml ]
}

@test "refuses an argument it does not take" {
	run "$PWD/bin/init" --force

	[ "$status" -eq 1 ]
	[[ "$output" == *"Usage"* ]]
}

@test "splits a repository URL into its host and path" {
	[ "$(repository_host https://gitlab.com/acme/widget)" = "gitlab.com" ]
	[ "$(repository_path https://gitlab.com/acme/widget)" = "acme/widget" ]
}

@test "reads the repository from origin" {
	git remote add origin git@github.com:acme/widget.git

	[ "$(default_repository widget)" = "https://github.com/acme/widget" ]
}

@test "ignores an origin that names another repository" {
	git remote add origin git@github.com:thehale/template.git
	stub_gh 'echo acme'

	[ "$(default_repository widget)" = "https://github.com/acme/widget" ]
}

@test "takes the user gh is logged in as with no origin" {
	stub_gh 'echo acme'

	[ "$(default_repository widget)" = "https://github.com/acme/widget" ]
}

@test "falls back to thehale with no origin and gh logged out" {
	stub_gh 'exit 1'

	[ "$(default_repository widget)" = "https://github.com/thehale/widget" ]
}

stub_gh() {
	mkdir "$BATS_TEST_TMPDIR/stubs"
	printf '#!/usr/bin/env bash\n%s\n' "$1" >"$BATS_TEST_TMPDIR/stubs/gh"
	chmod +x "$BATS_TEST_TMPDIR/stubs/gh"
	PATH="$BATS_TEST_TMPDIR/stubs:$PATH"
}
