#!/usr/bin/env bats
# Copyright (c) 2026 Joseph Hale
# SPDX-License-Identifier: MPL-2.0

# shellcheck source=bin/.init/copy-working-tree
source "$BATS_TEST_DIRNAME/../copy-working-tree"

setup_file() {
	unset "${!GIT_@}"
	make_project "${BATS_FILE_TMPDIR:?}/project"
	mark_template
	git rev-parse HEAD >"$BATS_FILE_TMPDIR/template-commit"
	bin/init --name widget --owner "Acme Corp" --repository https://github.com/acme/widget --license MIT
}

mark_template() {
	write_package_step
	printf '\t# init: echo active\n' >>bin/ci
	git add --all
	git commit --quiet --message "Add a package step and a line marked for init"
}

write_package_step() {
	cat >bin/.init/package <<SCRIPT
#!/usr/bin/env bash
set -euo pipefail
printf '%s\n%s\n%s\n%s\n' "\$PACKAGE_NAME" "\$PACKAGE_OWNER" "\$PACKAGE_REPOSITORY" "\$PACKAGE_LICENSE" >"$BATS_FILE_TMPDIR/package-env"
SCRIPT
	chmod +x bin/.init/package
}

setup() {
	cd "$BATS_FILE_TMPDIR/project"
}

@test "names the project it is given" {
	grep -q '^# Widget$' README.md
	! grep -q 'bin/init --name my-package' README.md
}

@test "removes itself" {
	[ ! -e bin/init ]
	[ ! -e bin/.init ]
}

@test "commits everything it generated" {
	[ -z "$(git status --porcelain)" ]
	[ "$(git log -1 --format=%B)" = "Scaffold widget

From template commit $(cat "$BATS_FILE_TMPDIR/template-commit")" ]
}

@test "removes its check from bin/ci" {
	! grep -q 'bin/\.init/' bin/ci
}

@test "points the license badge at a github.com repository" {
	grep -q 'badgen.net/github/license/acme/widget' README.md
	grep -q 'github.com/acme/widget/blob/main/LICENSE' README.md
}

@test "names the chosen license on the badge" {
	grep -q '\[!\[License: MIT\](' README.md
}

@test "sets the owner" {
	grep -q -- '--copyright-owner "Acme Corp"' bin/check/copyright
	grep -q '^Copyright (c) [0-9]\{4\} Acme Corp, All Rights Reserved$' README.md
}

@test "accepts a different license" {
	grep -q -- '--license MIT' bin/check/copyright
	[ "$(head -n 1 LICENSE)" = 'MIT License' ]
}

@test "runs the package step with the answers" {
	[ "$(cat "$BATS_FILE_TMPDIR/package-env")" = "widget
Acme Corp
https://github.com/acme/widget
MIT" ]
}

@test "activates lines marked for init" {
	grep -q '^	echo active$' bin/ci
	[ -x bin/ci ]
}
