#!/bin/bash
# Run with bash tests/version.sh. Stop at checkout without contacting SVN.
set -eu
cd "$(dirname "$0")/.."

svn() {
	[[ "$1" == checkout ]] || return 1
	echo "Reached SVN checkout"
	return 42
}
export -f svn

check_version() {
	local ref=$1 version=$2 expected=$3 output status=0
	output=$(GITHUB_REF="$ref" VERSION="$version" INPUT_DRY_RUN=true bash deploy.sh 2>&1) || status=$?

	if [[ -z "$expected" ]]; then
		[[ $status == 1 && "$output" == *"Select a tag"* && "$output" != *"Reached SVN checkout"* ]] && return 0
	else
		[[ $status == 42 && "$output" == *"VERSION is $expected"$'\n'* ]] && return 0
	fi

	echo "Unexpected result for GITHUB_REF=$ref VERSION=$version (exit $status)" >&2
	echo "$output" >&2
	exit 1
}

check_version refs/heads/main "" ""
check_version refs/pull/42/merge "" ""
check_version refs/tags/1.2.3 "" 1.2.3
check_version refs/tags/v1.2.3 "" 1.2.3
check_version refs/heads/main 1.2.3 1.2.3
check_version refs/tags/v1.2.3 2.0.0 2.0.0
