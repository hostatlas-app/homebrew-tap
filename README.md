# HostAtlas Homebrew tap

[SmartDisk](https://smartdisk.io): disk health, SMART (also over USB), surface tests, rescue copies
and secure erase.

```bash
brew install --formula hostatlas-app/tap/smartdisk  # command line (macOS, Linux)
brew install --cask hostatlas-app/tap/smartdisk     # SmartDisk for Mac (app, includes the CLI)
```

Install one of the two: the app brings its own `smartdisk` and links it like the formula does.
The app updates itself (Sparkle); the command line tool with `brew upgrade smartdisk`.

## How the versions get here

`scripts/bump.sh` reads the latest releases from `releases.smartdisk.io` and
`download.smartdisk.io` and writes `Formula/smartdisk.rb` and `Casks/smartdisk.rb`. A checksum is
only taken after its signature checks out against the public keys in `keys/`:

| | Signed file | Key |
|---|---|---|
| Formula | `checksums.txt` (Ed25519, release key) | `keys/release.pub` (v0.7.0 on); `keys/release-v0.6.pub` until v0.7.0 is out |
| Cask | the DMG itself (Sparkle EdDSA) | `keys/sparkle.pub` |

So a taken-over release bucket cannot get its own files into this tap. The **Bump** workflow
runs every hour and commits new versions; **Test** installs and tests formula and cask.

Copyright (c) 2026 HostAtlas Technologies LLC. All rights reserved.
