# Differences between FreePG and upstream GnuPG

## FreePG build process

Some patch files are maintained to aid the FreePG build process.
These do not directly affect GnuPG functionality.

* 0001 Add gitlab build toolchain
* 0037 Fix up version reporting (master only)

## Support incremental TPK updates

It is desirable to be able to distribute updates to TPKs without transferring a full TPK.
For example, a privacy-preserving keyserver may wish to distribute revoked keys without any User IDs attached.
These User IDs are not necessary to validate the revocation, however a strict reading of RFC4880 requires the User ID to be present.
RFC9580 has loosened this requirement, but upstream GnuPG has declined to implement this change.
Similarly, subkey binding signatures are not required to validate a subkey revocation.

Related patches:

* 0002 gpg: accept subkeys with a good revocation but no self-sig during import
* 0003 gpg: allow import of previously known keys, even without UIDs
* 0004 tests: add test cases for import without uid

## Do not delete data automatically

Upstream GnuPG performs "import-clean" by default during updates from keyservers.
This removes older self-signatures from keys, however it may be desirable to keep these for historical purposes.
A user may invoke "import-clean" by hand if these are not required.

Related patches:

* 0005 gpg: drop import-clean from default keyserver import options

## Treat LibrePGP as optional

Upstream GnuPG implemented the RFC4880-bis document before it had been formally accepted by the IETF.
Subsequent changes to the document (now RFC9580) were rejected by GnuPG and the old RFC4880-bis document was republished and renamed to "LibrePGP".
Upstream GnuPG now generates these "LibrePGP" artifacts by default, breaking compatibility with the OpenPGP specification.

FreePG defaults to producing OpenPGP-compatible artifacts by default.
In the 2.4 and master series of FreePG, you can use `--compliance=gnupg` or `--gnupg` (or the equivalent in `~/.gnupg/gpg.conf`) to enable production of LibrePGP artifacts.

Related patches (2.2 branch):

* 0006 Do not use OCB mode even if AEAD: OCB key preference is set.
* 0007 Do not set AEAD: OCB key preference on new keys.

Related patches (2.4 and master):

* 0021 Sync compliance mode cleanup with master (2.4 only)
* 0022 emit RSA pubkey algorithm when in compatibility mode
* 0023 Reintroduce `--openpgp` as distinct from `--rfc4880`
* 0024 Emit LibrePGP material only in `--compliance=gnupg`
* 0025 `--gpgconf-list` reports actual compliance mode
* 0026 Default to `--compliance=openpgp`

## Support systemd

Upstream GnuPG no longer officially supports systemd, even though it is used by a significant number of Linux distributions.

Related patches (mainly 2.4 and master):

* 0008 avoid-systemd-deprecation-warning
* 0009 Add systemd support for keyboxd
* 0010 Ship sample systemd unit files
* 0020 ssh-agent emulation under systemd: inject `SSH_AUTH_SOCK` at socket start/stop (also in 2.2 branch)
* 0029 add keyboxd systemd support

## Reduce Attack Surface when Decompressing

Upstream GnuPG exposes unnecessary attack surface of the decompression routines, even in contexts where compression is not used.

Related patches:

* 0019 Disallow compressed signatures and certificates

## Improve Cryptographic Defaults

Upstream GnuPG contains some cryptographic choices that are weaker or slower than a modern analysis would recommend.

* 0011 Augment default El Gamal key size from 2048 to 3072 bits (this aligns with RSA and DSA defaults)
* 0012 gpg: default digest algorithm SHA512 (SHA512 is more performant on 64-bit architectures than SHA256)
* 0013 Prefer SHA512 and SHA384 in personal-digest-preferences
* 0014 Default to AES256 (over AES128, only necessary for 2.2; 2.4 is already AES256 by default)

## Avoid Memory Inspection Via ptrace

`gpg-agent` may keep the user's secret key material (or passphrase) in RAM over time.
On most GNU/Linux systems, each user can use `ptrace` to inspect the RAM of any process run under their account.
This makes it relatively easy to extract the secret keys from the agent.

One hardening step that can be taken is to turn off the `PR_SET_DUMPABLE` flag for the gpg-agent process.
Upstream GnuPG declines to do this hardening, arguing that other mechanisms exist to extract the secret key.
While other weaknesses surely exist, there's no compelling reason to leave this particular door open in the default configuration.

* 0018 Avoid simple memory dumps via ptrace

## Handle Cleartext Signature Framework (CSF) Messages Correctly

The OpenPGP specification makes clear that the body of a clearsigned message does *not* include the newline before the signatures.
Upstream GnuPG's verification of CSF messages mistakenly includes the final newline in the verified message.
And, Upstream GnuPG strips a final newline when signing a message that has one.

The result of these complementary bugs is that roundtripping a message with a trailing newline through upstream GnuPG's CSF *looks* correct, but the message is subtly altered when verified with another OpenPGP implementation
Furthermore, roundtripping a message that *doesn't* have a tailing newline through upstream GnuPG's CSF implementation changes the contents of the message by adding a trailing newline.

* 0027 gpg: Fix newlines in Cleartext Signature Framework (CSF) messages

## Support keyservers

Upstream has deprecated the use of HKP keyservers in favour of WKD and LDAP.
FreePG restores this support in the master branch.

* 0028 Revert "Remove the default keyserver."

## Consistent user experience with large RSA key generation

Upstream supports generating 8192-bit RSA keys in batch mode, using the `--enable-large-rsa` flag, but not in quick or interactive mode.
While 8192-bit keys are not recommended for general use, the UX inconsistency is regarded as a bug (see https://dev.gnupg.org/T6220).

* 0033 Support large RSA keygen in non-batch mode

## Verify text-mode Signatures over binary Literal Data Packets

Upstream declines to normalize line-endings to CRLF in binary Literal Data Packets when verifying text-mode Signatures.
The OpenPGP specification is clear that text-mode signatures must be made over CRLF line-endings, and makes no exception for different formats of Literal Data Packet.

* 0034 gpg: Verify Text mode Signatures over binary Literal Data Packets

## 2.2 catch-up

For some time now, upstream has declined to apply fixes to the 2.2 branch while fixing things in 2.4 and master.
FreePG aims to apply comparable fixes to the 2.2 branch to keep the bugfixing comparable.

### Interact as expected with EasyPG

GnuPG 2.2.42 and 2.4.1 both broke decades of interaction with the "easypg" package in emacs by creating a deadlock in the pattern of interaction when using the status file descriptor.
Upstream fixed the problem in 2.4.4, but did not fix it on the 2.2 branch.

* 0015 gpg: Report BEGIN_* status before examining the input.

### Import a revocation certificate for an expired trusted key without failure

GnuPG 2.2.45 and 2.4.6 introduced an error when an expired ultimately trusted key was encountered, even when importing a revocation certificate.
Upstream fixed the problem in 2.4.7, but did not fix it on the 2.2 branch.

* 0016 gpg: Do not fail with an error for a "Note:" diagnostic

### Ship Dutch Localization

Due to an oversight, the 2.2 series doesn't ship a Dutch translation.

* 0017 Ship dutch translation (po/nl.po)

### Avoid Signature Verification Denial of Service

Every version of GnuPG preceding 2.4.8/2.5.4 is subject to a denial of service attack that can block arbitrary signature verifications from succeeding.
FreePG backports the fixes from 2.4 to 2.2.

* 0030 gpg: Lookup key for merging/inserting only by primary key
* 0031 gpg: Remove a signature check function wrapper
* 0032 gpg: Fix a verification DoS due to a malicious subkey in the keyring
* 0035 gpg: Fix regression for the recent malicious subkey DoS fix
* 0036 gpg: Fix another regression due to the T7547 fix

## gpg.fail

### Missing backports

Upstream has not backported all of the pgp.fail fixes in the master branch to the 2.2 and 2.4 branches.
FreePG backports these.

* 0038 gpg: Fix possible memory corruption in the armor parser. (2.4 only)
* 0039 gpg: Do not use a default when asking for another output fileneme.
