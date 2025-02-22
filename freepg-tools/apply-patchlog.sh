#!/bin/bash
# =============================================================================
# Copyright 2024 FreePG Project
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

# Basic shell built-ins to promote safe operation
set -eu -o pipefail
shopt -qs failglob

# Export environment variable to keep all build processes using bash shell
typeset -x CONFIG_SHELL=$(command -v bash)

src_branch=$(git rev-parse --abbrev-ref HEAD)

# Return to current branch on error
cleanup() { git checkout "$src_branch" ;}
trap cleanup ERR

: ${BRANCHES:="STABLE-BRANCH-2-2 STABLE-BRANCH-2-4 master"}

tmpdir=$(mktemp -d)
rm apply-patchlog.log || true

for branch in ${BRANCHES}; do (
	success=0
	failed=0
	echo -e "\nPatching $branch ..."
	cp -a "${branch}-freepg" $tmpdir/
	git checkout "${branch}-freepg" --
	if [[ ${RESET:-} ]]; then
		echo -e "\nResetting to upstream ..."
		git reset --hard "$(git merge-base "${branch}-freepg" "origin/${branch}")" --
	fi
	for patch in "$tmpdir/${branch}-freepg"/*.patch; do
		echo -e "\nApplying patchfile $patch ..."
		if git apply --check "$patch" 2>>apply-patchlog.log ; then
		    git am < "$patch"  && \
		    echo -e "Successfully applied patchfile $patch"
		    let ++success
		else
		    echo -e "Failed to apply $patch; skipping"
		    let ++failed
		fi
		done
	echo -e "\nFinished patching $branch -- $success succeeded, $failed failed\n"
	git checkout "$src_branch" --
) | tee -a apply-patchlog.log; done

rm -rf "$tmpdir"
echo -e "\nSuccessfully applied patchlogs\n" | tee -a apply-patchlog.log
exit 0
