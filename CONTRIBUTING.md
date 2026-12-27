# Contributing to Light/Dark Switch

For anything larger than a fix, open an issue first. Report security problems privately, as
described in [SECURITY.md](SECURITY.md).

- **Sign your commits,** so that GitHub shows them as **Verified**, and sign them off with
  `git commit -s`. The `Signed-off-by:` line certifies the
  [Developer Certificate of Origin](https://developercertificate.org/). If an AI assistant helped,
  you have reviewed what it wrote and take responsibility for it.
- **Run `make test`** before you push. It needs no Plasma session and changes no real setting.
  Add a test in `test/test-color-mode.sh` for every behaviour of the script that you change.
- **No new runtime dependency** without an issue first.
- **Update the README** in the same pull request. In its **Status** section, say what you tested,
  how and when, and mark what you did not test as untested.
- `VERSION` and `Version` in `package/metadata.json` must agree; `make test` checks it.

| Check | What it runs |
| :-- | :-- |
| `dco` | Every commit has a `Signed-off-by:` line |
| `test` | `make test` |
| `Build and smoke-test .deb` | Builds the package, installs it with apt, checks its files and command, purges it |

Pin every GitHub action to a full commit SHA, with its version in a comment.

## Releasing (maintainers)

Raise `VERSION`, and `Version` in `package/metadata.json`, in a pull request. When it reaches `main`,
the `Release` workflow builds the `.deb`, attests its build provenance, creates the release
`v<VERSION>` and asks for a rebuild of the LemcheNET apt repository.
