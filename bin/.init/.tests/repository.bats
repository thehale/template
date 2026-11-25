#!/usr/bin/env bats
# Copyright (c) 2026 Joseph Hale
# SPDX-License-Identifier: MPL-2.0

setup() {
	source "$BATS_TEST_DIRNAME/../repository"
	cd "${BATS_TEST_TMPDIR:?}"
	git init --quiet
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
