#!/usr/bin/env bats
# Copyright (c) 2026 Joseph Hale
# SPDX-License-Identifier: MPL-2.0

# shellcheck source=bin/.init/copy-working-tree
source "$BATS_TEST_DIRNAME/../copy-working-tree"

setup_file() {
	unset "${!GIT_@}"
	make_project "${BATS_FILE_TMPDIR:?}/project"
	bin/init --name widget --owner 'Ada Lovelace' --repository https://github.com/acme/widget --license MIT
}

setup() {
	cd "$BATS_FILE_TMPDIR/project"
}

@test "writes the given owner, repository and license into the gemspec" {
	grep -qF 'spec.authors = ["Ada Lovelace"]' widget.gemspec
	grep -qF 'spec.homepage = "https://github.com/acme/widget"' widget.gemspec
	grep -qF 'spec.license = "MIT"' widget.gemspec
	! grep -q TODO widget.gemspec
}

@test "keeps the template's own files over the generator's" {
	grep -q '^# Widget$' README.md
	grep -q 'TargetRubyVersion: 3.3' .rubocop.yml
}

@test "tells the README to bundle add the package" {
	grep -q '^bundle add widget$' README.md
}

@test "starts a gem whose tests pass" {
	bundle exec rake test
}
