Maintainer guidelines for FreePG's GnuPG patch set
==================================================

(WORK IN PROGRESS!)

FreePG maintainers currently need to perform the following tasks manually:

When someone submits a GnuPG patch
----------------------------------

An MR that intends to update the GnuPG codebase will add a unified-diff format patch file to one or more of the following subdirectories:

* `master-freepg`
* `STABLE-BRANCH-2-4-freepg`
* `STABLE-BRANCH-2-2-freepg`

The name of the subdirectory indicates the target branch that the patch file should be applied to.
The Merge Request MUST target the `main` branch, NOT the target branch of the patch.

It is recommended that a separate MR be opened for each patch, or for each set of patches if those patches have similar effect across multiple branches.
If an MR contains such a set, the patch files in each subdirectory should be named identically.

The patch files will be applied to the target branches in lexical order, therefore it is recommended to use monotonically increasing numbers as a prefix to the patch filename.

### Maintainer tasks

1. Check that the patch filename prefixes are monotonically increasing. If not, you can still merge the MR but you SHOULD immediately commit a `git mv` that fixes the numbering.
1. On your local machine, run `git fetch --all`.
1. Check out `main`, `git pull` the latest changes, and then run `./freepg-tools/apply-patchlog.sh` from the root of the repository.
1. Check the console log or the logfile `./apply-patchlog.log` to ensure the new patch file(s) were successfully applied.
1. If successful, run `git push origin ${BRANCH}-freepg --` for each modified branch.

You should also check to see whether any of the patches can be back- or forward-ported to other branches.
If so, copy the patch file to the target subdirectory and repeat the above process.

To apply patches only to certain branch(es), set the environment variable `BRANCHES` to a whitespace-separated list of *upstream* branch names, e.g.:

        BRANCHES="master STABLE-BRANCH-2-4" ./freepg-tools/apply-patchlog.sh

When modifying an existing GnuPG patch
--------------------------------------

Sometimes it is more convenient to modify an existing patch file instead of creating a new one.
An MR that modifies an existing patch requires the history of the target branch(es) to be rewritten.
This is done by following the same process as above, but setting the environment variable `ONTO=ROOT`, e.g.:

        BRANCHES=master ONTO=ROOT ./freepg-tools/apply-patchlog.sh

Beware that if `BRANCHES` is not supplied, this will rewrite the history of all `*-freepg` branches, not just the one with the modified patch file.
Also note that when pushing you will need to supply `--force`.

When upstream tags a new release
--------------------------------

When upstream creates a new release tag, a corresponding freepg release should be made.

1. Run `git fetch --all` on your local machine to ensure you have the latest changes.
1. Check out the `*-freepg` branch corresponding to the upstream branch with the new tag.
1. Run `git rebase $UPSTREAM_TAG` to apply the FreePG patches on top of the new upstream tag. Always rebase on the upstream *tag* and NOT the upstream branch.
1. Run `git push -f` and wait for the CI to run the test suite.
1. In the meantime, check to see if there have been any upstream changes that require reversion; if so, pause here until any reverse patches have been applied and tested.
1. Once you are happy, run `git tag -s "${UPSTREAM_TAG}-freepg" -m "${UPSTREAM_TAG}-freepg"` and then `git push --tags`.

If an interim patch release is required
---------------------------------------

Sometimes, we may wish to release an interim FreePG patch release - for example, if a downstream security fix has been added to the FreePG patches.
Releases corresponding to upstream releases have an implicit patch number of zero, which is omitted from the numbering scheme.
Interim FreePG patch releases are suffixed with nonzero patch numbers; this is similar to common linux distribution practice, e.g. Debian.

To tag an interim patch release, make sure that the latest patches have been applied as above, then:

1. Check out the appropriate `*-freepg` branch on your local machine, and `git pull` the latest changes.
1. Run `git tag -s "${UPSTREAM_TAG}-freepg-${FREEPG_PATCH}" -m "${UPSTREAM_TAG}-freepg-${FREEPG_PATCH}"` and then `git push --tags`.

Making a patchlog
-----------------

In the event of a merge conflict, it is often easiest to fix it in the target branch and then make a new patchlog from the branch.
For example, if `master-freepg` contains a fixed-up set of patches, you can extract them by incanting:

        BRANCHES=master ./freepg-tools/make-patchlog.sh

The patchlog will be written to a directory under `temp/` corresponding to the branch(es) given.
These patches can then be copied into the patch directories as necessary (but remember to normalise the patch numbering, see above).

Note that since there will be one patch file per commit, you should run `rebase -i` in the branch(es) first.

Dry run
-------

To perform a dry run, supply the environment variable `TEMP=1`, e.g.:

        BRANCHES=master TEMP=1 ./freepg-tools/apply-patchlog.sh

This will apply the current patchset against the latest upstream tags in each branch.
To perform a dry run against the HEAD of each upstream branch instead, supply `ONTO=HEAD`:

        BRANCHES=master TEMP=1 ONTO=HEAD ./freepg-tools/apply-patchlog.sh

You can also make a patchlog from the dry run branch:

        BRANCHES=master TEMP=1 ./freepg-tools/make-patchlog.sh

### Alternative targets

For testing purposes, you can apply the patchlog to various points in the upstream history by setting the `ONTO` environment variable to various values:

* If "HEAD", apply to the HEAD of upstream
* If "ROOT", apply to where each branch diverged from upstream (not applicable if TEMP is set)
* If "TAG", apply to the latest tag in the remote upstream branch
* If "ORIGIN", apply to the HEAD of the remote target branch
* Otherwise, use the HEAD of the local target branch (==HEAD if TEMP is set)

Beware that with `ONTO=ORIGIN`, patches that have already been applied to the remote target will fail; this is expected.

