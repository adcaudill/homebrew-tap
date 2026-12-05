# adcaudill/homebrew-tap

Homebrew formulae for [adcaudill](https://github.com/adcaudill)'s projects.

```sh
brew install adcaudill/tap/static-sim-cam
brew install adcaudill/tap/yawast
brew install --cask adcaudill/tap/phosphor-notes
```

| Formula | Description |
|---|---|
| [`static-sim-cam`](Formula/static-sim-cam.rb) | Command-line camera for the iOS Simulator, built for CI and AI agents ([repo](https://github.com/adcaudill/static-sim-cam)) |
| [`yawast`](Formula/yawast.rb) | Security scanner for web applications, TLS, DNS, and mail, built for automation; macOS and Linux ([repo](https://github.com/adcaudill/yawast2)) |

| Cask | Description |
|---|---|
| [`phosphor-notes`](Casks/phosphor-notes.rb) | Minimal, secure, and focused knowledge studio ([repo](https://github.com/adcaudill/phosphor-notes)) |

Formulae and casks install the projects' signed and notarized release builds
as-is. Phosphor Notes updates itself after installation, so `brew upgrade`
leaves it alone unless you pass `--greedy`.

## Maintenance

`.github/workflows/update.yml` checks for new releases daily (or run it
manually). When there's one, it verifies the download (a formula's tarball
against the release's `.sha256`; a cask's DMGs by their notarization and
Developer ID signature, as those releases publish no usable checksums),
installs and tests or audits the update, checks the installed signatures, and
opens a PR. yawast's archives (one per platform) are each checked against the
release's checksums file, and both macOS builds for their signature and
notarization. Pre-releases are skipped.
