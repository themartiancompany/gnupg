#!/bin/bash
# =============================================================================
# Copyright 2024-2026 FreePG Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
# http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
# =============================================================================
#
# This script takes the following envars:
#
# BRANCHES	A whitespace-separated list of *upstream* branches to dump from
# TEMP		If set, use temporary branches instead
# ONTO		If "HEAD", base on the HEAD of upstream (default)
# 		If "TAG", base on the latest tag in the remote upstream branch
# 		If "ORIGIN", base on the HEAD of the remote target branch

# Basic shell built-ins to promote safe operation
set -eu -o pipefail
shopt -qs failglob

# Export environment variable to keep all build processes using bash shell
typeset -x CONFIG_SHELL=$(command -v bash)

: ${ONTO:=""}
: ${BRANCHES:="STABLE-BRANCH-2-2 STABLE-BRANCH-2-4 master"}
prefix=
if [[ ${TEMP:-} ]]; then
	prefix=temp/
fi

for branch in ${BRANCHES}; do (
	if [[ ${ONTO^^} == TAG ]]; then
		echo -e "\nBasing on the last tag in origin/${branch} ..."
		base="$(git describe --abbrev=0 "origin/${branch}")"
	elif [[ ${ONTO^^} == ORIGIN ]]; then
		echo -e "\nBasing on the HEAD of origin/${branch}-freepg ..."
		base="origin/${branch}-freepg"
	else # default to HEAD
		echo -e "\nBasing on the HEAD of origin/${branch} ..."
		base="origin/${branch}"
	fi
	rm -rf "temp/${branch}-freepg" || true
	mkdir -p "temp/${branch}-freepg"
	cd "temp/${branch}-freepg"
	git format-patch -k "${base}..${prefix}${branch}-freepg"
); done

echo "Successfully populated patchsets"
exit 0
