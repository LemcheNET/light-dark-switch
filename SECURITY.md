# Security policy

The widget runs one shell script as your user, inside your desktop session. It uses no network and
no elevated rights.

## Reporting a vulnerability

Report it privately through
[GitHub's private vulnerability reporting](https://github.com/LemcheNET/light-dark-switch/security/advisories/new),
not in a public issue or pull request. You will get an answer within a week.

## Supported versions

Only the latest release gets fixes.

## Verifying a release

Every `.deb` comes from the `Release` workflow on `main`, never from a laptop. It has a build
provenance attestation, which you can check with the GitHub CLI (2.49 or later):

```sh
gh release download <tag> --repo LemcheNET/light-dark-switch --pattern '*.deb'
gh attestation verify light-dark-switch_*_all.deb --repo LemcheNET/light-dark-switch
```

`SHA256SUMS` in each release lists the checksums. The apt repository is signed; `apt` checks the
signature against the key that the `lemchenet-archive-keyring` package installs.
