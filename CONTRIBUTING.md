How to contribute to FreePG's GnuPG patch set
=============================================

(WORK IN PROGRESS!)

To submit a patch to FreePG, it should meet one or more of the following criteria:

1. It is already applied by one or more GnuPG downstream distributions
1. It has been submitted to GnuPG upstream and refused

Patches should further FreePG's design goals:

1. Minimise divergence from the IETF OpenPGP specification (RFC9580 and related documents)
1. Support reading of LibrePGP artifacts for compatibility
1. Fix security issues that remain unresolved upstream
1. Support the maintenance needs of downstream distributions

The FreePG repository
---------------------

All changes should be submitted as Merge Requests to the GitLab repository at https://gitlab.com/freepg/gnupg .
The format of these changes is dependent on whether they target the GnuPG codebase, or FreePG's supporting tools and documentation.

How to submit a GnuPG patch
---------------------------

If an MR intends to update the GnuPG codebase, it should add a unified-diff format patch file to one or more of the following subdirectories:

* `master-freepg`
* `STABLE-BRANCH-2-4-freepg`
* `STABLE-BRANCH-2-2-freepg`

The name of the subdirectory indicates the target branch that the patch file should be applied to.
The Merge Request MUST target the `main` branch, NOT the target branch of the patch.
The target branch will be indirectly updated by FreePG's toolchain after the changes are merged.

It is recommended that a separate MR be opened for each patch, or for each set of patches if those patches have similar effect across multiple branches.
If an MR contains such a set, the patch files in each subdirectory should be named identically.

The patch files will be applied to the target branches in lexical order, therefore it is recommended to use monotonically increasing numbers as a prefix to the patch filename.
Please check all three of the subdirectories listed above and pick the next prefix number not already in use by any existing patch.
To resolve conflicts between MRs, the FreePG maintainers may renumber your patches.

Each patch MUST contain any GnuPG documentation changes required.

GnuPG MRs may also update DIFF.md in the `main` branch as appropriate.

How to submit a non-GnuPG patch
-------------------------------

Modifications to the FreePG toolchain, README files etc. or other non-GnuPG content should be submitted as normal merge requests into the `main` branch.

