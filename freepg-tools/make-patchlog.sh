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

: ${BRANCHES:="STABLE-BRANCH-2-2 STABLE-BRANCH-2-4 master"}

for branch in ${BRANCHES}; do (
	rm -rf "${branch}-freepg.temp" || true
	mkdir -p "${branch}-freepg.temp"
	cd "${branch}-freepg.temp"
	git format-patch -k "origin/${branch}..${branch}-freepg"
); done

echo "Successfully populated patchsets"
exit 0
