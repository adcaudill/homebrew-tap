# adcaudill/homebrew-tap

Homebrew formulae for [adcaudill](https://github.com/adcaudill)'s projects.

```sh
brew install adcaudill/tap/static-sim-cam
```

| Formula | Description |
|---|---|
| [`static-sim-cam`](Formula/static-sim-cam.rb) | Command-line camera for the iOS Simulator, built for CI and AI agents ([repo](https://github.com/adcaudill/static-sim-cam)) |

Formulae install the projects' signed and notarized release builds as-is.

## Maintenance

`.github/workflows/update.yml` checks for new releases daily (or run it
manually). When there's one, it verifies the tarball against the release's
`.sha256`, installs and tests the updated formula, checks the installed
signatures, and opens a PR. Pre-releases are skipped.
