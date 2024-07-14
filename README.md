# FreePG GnuPG patchset

The FreePG GnuPG patchset is a common resource for GnuPG downstream packagers to track, maintain, and apply commonly-used patches for GnuPG that have been refused by upstream.

## Branches

FreePG maintains a mirror of the GnuPG upstream stable and development branches, together with their patched equivalents:

Upstream branch         | Patched branch
------------------------|---------------------------
`master`                | `master-freepg`
`STABLE-BRANCH-2-4`     | `STABLE-BRANCH-2-4-freepg`
`STABLE-BRANCH-2-2`     | `STABLE-BRANCH-2-2-freepg`

All other branches, including the default branch `main`, are used to maintain the FreePG patchset.
The original sources of the patches are kept in the `patches-*` subdirectories of this directory.

Patches sourced from:

* debian: https://salsa.debian.org/debian/gnupg2/-/tree/debian/unstable/debian/patches?ref_type=heads
* arch: https://gitlab.archlinux.org/archlinux/packaging/packages/gnupg
* fedora: https://src.fedoraproject.org/rpms/gnupg2/tree/rawhide

