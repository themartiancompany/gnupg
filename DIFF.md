# Differences between FreePG and upstream GnuPG

## Support incremental TPK updates

It is desirable to be able to distribute updates to TPKs without transferring a full TPK.
For example, a privacy-preserving keyserver may wish to distribute revoked keys without any User IDs attached.
These User IDs are not necessary to validate the revocation, however a strict reading of RFC4880 requires the User ID to be present.
RFC9580 has loosened this requirement, but upstream GnuPG has declined to implement this change.
Similarly, subkey binding signatures are not required to validate a subkey revocation.

Related patches:

* gpg: accept subkeys with a good revocation but no self-sig during import
* gpg: allow import of previously known keys, even without UIDs
* tests: add test cases for import without uid

## Do not delete data automatically

Upstream GnuPG performs "import-clean" by default during updates from keyservers.
This removes older self-signatures from keys, however it may be desirable to keep these for historical purposes.
A user may invoke "import-clean" by hand if these are not required.

Related patches:

* gpg: drop import-clean from default keyserver import options

## Treat LibrePGP as optional

Upstream GnuPG implemented the RFC4880-bis document before it had been formally accepted by the IETF.
Subsequent changes to the document (now RFC9580) were rejected by GnuPG and the old RFC4880-bis document was republished and renamed to "LibrePGP".
Upstream GnuPG now generates these "LibrePGP" artifacts by default, breaking compatibility with the OpenPGP specification.

FreePG defaults to producing OpenPGP-compatible artifacts by default.
In the 2.4 and master series of FreePG, you can use `--compliance=gnupg` or `--gnupg` (or the equivalent in `~/.gnupg/gpg.conf`) to enable production of LibrePGP artifacts.

Related patches (2.2 branch):

* Do not use OCB mode even if AEAD: OCB key preference is set.
* Do not set AEAD: OCB key preference on new keys.

Related patches (2.4 and master):

* Sync compliance mode cleanup with master (2.4 only)
* emit RSA pubkey algorithm when in compatibility mode
* Reintroduce `--openpgp` as distinct from `--rfc4880`
* Emit LibrePGP material only in `--compliance=gnupg`
* `--gpgconf-list` reports actual compliance mode
* Default to `--compliance=openpgp`

## Support systemd

Upstream GnuPG no longer officially supports systemd, even though it is used by a significant number of Linux distributions.

Related patches:

* avoid-systemd-deprecation-warning
* Add systemd support for keyboxd
* Ship sample systemd unit files
* ssh-agent emulation under systemd: inject `SSH_AUTH_SOCK` at socket start/stop
* add keyboxd systemd support

## Reduce Attack Surface when Decompressing

Upstream GnuPG exposes unnecessary attack surface of the decompression routines, even in contexts where compression is not used.

Related patches:

* Disallow compressed signatures and certificates

## Improve Cryptographic Defaults

Upstream GnuPG contains some cryptographic choices that are weaker or slower than a modern analysis would recommend.

* Augment default El Gamal key size from 2048 to 3072 bits (this aligns with RSA and DSA defaults)
* Default to AES256 over AES128 (only necessary for 2.2; 2.4 is already AES256 by default)
* Prefer SHA512 over SHA256 (SHA512 is more performant on 64-bit architectures than SHA256)

## Avoid Memory Inspection Via ptrace

`gpg-agent` may keep the user's secret key material (or passphrase) in RAM over time.
On most GNU/Linux systems, each user can use `ptrace` to inspect the RAM of any process run under their account.
This makes it relatively easy to extract the secret keys from the agent.

One hardening step that can be taken is to turn off the `PR_SET_DUMPABLE` flag for the gpg-agent process.
Upstream GnuPG declines to do this hardening, arguing that other mechanisms exist to extract the secret key.
While other weaknesses surely exist, there's no compelling reason to leave this particular door open in the default configuration.

* Avoid simple memory dumps via ptrace

## Handle Cleartext Signature Framework (CSF) Messages Correctly

The OpenPGP specification makes clear that the body of a clearsigned message does *not* include the newline before the signatures.
Upstream GnuPG's verification of CSF messages mistakenly includes the final newline in the verified message.
And, Upstream GnuPG strips a final newline when signing a message that has one.

The result of these complementary bugs is that roundtripping a message with a trailing newline through upstream GnuPG's CSF *looks* correct, but the message is subtly altered when verified with another OpenPGP implementation
Furthermore, roundtripping a message that *doesn't* have a tailing newline through upstream GnuPG's CSF implementation changes the contents of the message by adding a trailing newline.

* Fix newlines in Cleartext Signature Framework (CSF) messages

## Consistent user experience with large RSA key generation

Upstream supports generating 8192-bit RSA keys in batch mode, using the `--enable-large-rsa` flag, but not in quick or interactive mode.
While 8192-bit keys are not recommended for general use, the UX inconsistency is regarded as a bug (see https://dev.gnupg.org/T6220).

* Support large RSA keygen in non-batch mode

## Verify text-mode Signatures over binary Literal Data Packets

Upstream declines to normalize line-endings to CRLF in binary Literal Data Packets when verifying text-mode Signatures.
The OpenPGP specification is clear that text-mode signatures must be made over CRLF line-endings, and makes no exception for different formats of Literal Data Packet.

* gpg: Verify Text mode Signatures over binary Literal Data Packets

## 2.2 catch-up

For several months, upstream has declined to apply fixes to the 2.2 branch while fixing things in 2.4 and master.
FreePG aims to apply comparable fixes to the 2.2 branch to keep the bugfixing comparable.

### Interact as expected with EasyPG

GnuPG 2.2.42 and 2.4.1 both broke decades of interaction with the "easypg" package in emacs by creating a deadlock in the pattern of interaction when using the status file descriptor.
Upstream fixed the problem in 2.4.4, but did not fix it on the 2.2 branch.

* gpg: Report BEGIN_* status before examining the input.

### Import a revocation certificate for an expired trusted key without failure

GnuPG 2.2.45 and 2.4.6 introduced an error when an expired ultimately trusted key was encountered, even when importing a revocation certificate.
Upstream fixed the problem in 2.4.7, but did not fix it on the 2.2 branch.

* gpg: Do not fail with an error for a "Note:" diagnostic

### Ship Dutch Localization

Due to an oversight, the 2.2 series doesn't ship a Dutch translation.

* Ship dutch translation (po/nl.po)

### Avoid Signature Verification Denial of Service

Every version of GnuPG preceding 2.4.8/2.5.4 is subject to a denial of service attack that can block arbitrary signature verifications from succeeding.
FreePG backports the fixes from 2.4 to 2.2.

* gpg: Lookup key for merging/inserting only by primary key
* gpg: Remove a signature check function wrapper
* gpg: Fix a verification DoS due to a malicious subkey in the keyring
* gpg: Fix regression for the recent malicious subkey DoS fix
