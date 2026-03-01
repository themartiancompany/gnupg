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

# This script takes the following environment variables:
# 
# BRANCHES	A whitespace-delimited list of *upstream* branches to apply patches to
# TEMP		If set, use temporary target branches (cannot be used with ONTO=ROOT)
# ONTO		If "HEAD", apply to the HEAD of upstream
# 		If "ROOT", apply to where each branch diverged from upstream
# 		If "TAG", apply to the latest tag in the remote upstream branch
# 		If "ORIGIN", apply to the HEAD of the remote target branch
# 		Otherwise, use the HEAD of the local target branch (==HEAD if TEMP)

# Basic shell built-ins to promote safe operation
set -eu -o pipefail
shopt -qs failglob

# Export environment variable to keep all build processes using bash shell
typeset -x CONFIG_SHELL=$(command -v bash)

src_branch=$(git rev-parse --abbrev-ref HEAD)

# Return to current branch on error
cleanup() { git checkout "$src_branch" ;}
trap cleanup ERR

: ${ONTO:=""}
: ${BRANCHES:="STABLE-BRANCH-2-2 STABLE-BRANCH-2-4 master"}
prefix=
if [[ ${TEMP:-} ]]; then
	if [[ ${ONTO^^} == ROOT ]]; then
		echo -e "\nERROR: ONTO=ROOT and TEMP cannot be used together"
		exit 1
	fi
	prefix=temp/
fi

tmpdir=$(mktemp -d)
rm apply-patchlog.log || true

totalfailed=0
for branch in ${BRANCHES}; do
	success=0
	failed=0
	echo -e "\nPatching $branch ..." | tee -a apply-patchlog.log
	cp -a "${branch}-freepg" $tmpdir/
	{ if [[ $prefix ]]; then
		git branch -D "${prefix}${branch}-freepg" || true
		if [[ ${ONTO^^} == TAG ]]; then
			echo -e "\nApplying onto the last tag in origin/${branch} ..."
			git checkout "$(git describe --abbrev=0 "origin/${branch}")" --
		elif [[ ${ONTO^^} == ORIGIN ]]; then
			echo -e "\nApplying onto the HEAD of origin/${branch}-freepg ..."
			git checkout "origin/${branch}-freepg" --
		else # default to HEAD
			echo -e "\nApplying onto the HEAD of origin/${branch} ..."
			git checkout "origin/${branch}" --
		fi
		echo "Creating temporary branch: ${prefix}${branch}-freepg ..."
		git checkout -b "${prefix}${branch}-freepg" --
	elif [[ ${ONTO^^} == HEAD ]]; then
		git branch -D "${branch}-freepg" || true
		echo -e "\nApplying onto the HEAD of origin/${branch} ..."
		git checkout "origin/${branch}" --
		git checkout -b "${branch}-freepg" --
	elif [[ ${ONTO^^} == ORIGIN ]]; then
		git branch -D "${branch}-freepg" || true
		echo -e "\nChecking out from origin ..."
		git checkout "${branch}-freepg" --
	else
		git checkout "${branch}-freepg" --
		if [[ ${ONTO^^} == ROOT ]]; then
			echo -e "\nResetting to upstream ..."
			git reset --hard "$(git merge-base "${prefix}${branch}-freepg" "origin/${branch}")" --
		elif [[ ${ONTO^^} == TAG ]]; then
			echo -e "\nResetting to the last tag in origin/${branch} ..."
			git reset --hard "$(git describe --abbrev=0 "origin/${branch}")" --
		fi
		# else we already have the HEAD of the target checked out, so no further action required
	fi } | tee -a apply-patchlog.log
	for patch in "$tmpdir/${branch}-freepg"/*.patch; do
		echo -e "\nApplying patchfile $patch ..." | tee -a apply-patchlog.log
		if git apply --verbose --check "$patch" 2>>apply-patchlog.log ; then
		    git am < "$patch" | tee -a apply-patchlog.log && \
		    echo -e "Successfully applied patchfile $patch" | tee -a apply-patchlog.log && \
		    let ++success
		else
		    echo -e "Failed to apply $patch; skipping" | tee -a apply-patchlog.log
		    let ++failed
		fi
		done
	echo -e "\nFinished patching $branch -- $success succeeded, $failed failed\n" | tee -a apply-patchlog.log
	git checkout "$src_branch" -- | tee -a apply-patchlog.log
	(( totalfailed += failed )) || true
done

rm -rf "$tmpdir"
if [[ $totalfailed != 0 ]]; then
	cat << EOF

------------
$totalfailed failures:
------------

EOF
	# https://stackoverflow.com/questions/39018488/bash-how-to-get-multiline-text-between-tags/39018573#39018573
	awk '/^Applying patchfile /{active=1; buf=""}; active{ buf = buf $0 ORS; if (/^Failed to apply /){print ORS buf ORS "===="; active=0; buf=""}}' apply-patchlog.log
	exit 1
else
	cat <<EOF | tee -a apply-patchlog.log

------------------------------
Successfully applied patchlogs
------------------------------

EOF
	exit 0
fi
