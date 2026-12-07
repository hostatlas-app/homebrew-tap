#!/bin/bash
# Copyright (c) 2026 HostAtlas Technologies LLC. All rights reserved.
#
# Writes Formula/smartdisk.rb and Casks/smartdisk.rb for the latest releases
# on releases.smartdisk.io (CLI) and download.smartdisk.io (app).
#
#   scripts/bump.sh            both
#   scripts/bump.sh formula    only the CLI
#   scripts/bump.sh cask       only the app
#
# A checksum gets into this tap only after its signature checked out
# against the public keys in keys/ – the CLI's checksums.txt carries the
# release Ed25519 signature, the app's DMG Sparkle's EdDSA (Ed25519)
# signature. A taken-over bucket therefore cannot slip its own checksums in
# through this script. Needs curl and OpenSSL 3 (OPENSSL=… to pick one).
set -euo pipefail

cd "$(dirname "$0")/.."
OPENSSL="${OPENSSL:-openssl}"
CLI_BASE="${CLI_BASE:-https://releases.smartdisk.io}"
APP_BASE="${APP_BASE:-https://download.smartdisk.io}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

die()
{
  echo "bump: $*" >&2; exit 1
}
get() { curl -fsSL --retry 3 -o "$2" "$1" || die "cannot download $1"; }

# first <file>: its first line, in REPLY
first()
{
  REPLY=""
  IFS= read -r REPLY <"$1" || true
}

# check <file> <file with the base64 signature> <keys/….pub>: status only
check()
{
  tr -d '\r\n' <"$3" >"${tmp}/key.b64"
  tr -d '\r\n' <"$2" >"${tmp}/sig.b64"
  {
    printf '\060\052\060\005\006\003\053\145\160\003\041\000'
    "${OPENSSL}" base64 -d -A -in "${tmp}/key.b64"
  } >"${tmp}/key.der"
  "${OPENSSL}" base64 -d -A -in "${tmp}/sig.b64" -out "${tmp}/sig.bin"
  "${OPENSSL}" pkeyutl -verify -pubin -keyform DER -inkey "${tmp}/key.der" -rawin -in "$1" -sigfile "${tmp}/sig.bin" >/dev/null 2>&1
}

# verify <file> <file with the base64 signature> <keys/….pub>...: dies unless
# one of the keys verifies the signature
verify()
{
  local key
  for key in "${@:3}"; do
    check "$1" "$2" "${key}" && return 0
  done
  die "signature check failed for $1 – refusing to bump"
}

formula()
{
  get "${CLI_BASE}/version.json" "${tmp}/version.json"
  sed -n 's/.*"version": *"\(v[0-9][0-9.]*\)".*/\1/p' "${tmp}/version.json" >"${tmp}/tag"
  first "${tmp}/tag"
  tag="${REPLY}"
  [[ -n "${tag}" ]] || die "no version in ${CLI_BASE}/version.json"
  get "${CLI_BASE}/${tag}/checksums.txt" "${tmp}/checksums.txt"
  get "${CLI_BASE}/${tag}/checksums.txt.sig" "${tmp}/checksums.txt.sig"
  # keys/release-v0.6.pub: the release key up to v0.6.2, accepted only until
  # v0.7.0 (signed with keys/release.pub) is the latest release – then remove it.
  verify "${tmp}/checksums.txt" "${tmp}/checksums.txt.sig" keys/release.pub keys/release-v0.6.pub
  # sum <platform>: its SHA-256 from checksums.txt, in REPLY
  sum()
  {
    awk -v n="smartdisk-$1" '$2 == n { print $1 }' "${tmp}/checksums.txt" >"${tmp}/sum"
    first "${tmp}/sum"
    [[ "${REPLY}" =~ ^[0-9a-f]{64}$ ]] || die "smartdisk-$1 is not in checksums.txt of ${tag}"
  }
  sum darwin-arm64
  darwin_arm64="${REPLY}"
  sum darwin-amd64
  darwin_amd64="${REPLY}"
  sum linux-arm64
  linux_arm64="${REPLY}"
  sum linux-amd64
  linux_amd64="${REPLY}"
  version="${tag#v}"
  cat >Formula/smartdisk.rb <<EOF
# Copyright (c) 2026 HostAtlas Technologies LLC. All rights reserved.
# Written by scripts/bump.sh – do not edit by hand.
class Smartdisk < Formula
  desc "Disk health: SMART, surface tests, rescue copies and secure erase"
  homepage "https://smartdisk.io/"
  version "${version}"

  on_macos do
    # SMART over USB reads through libusb.
    depends_on "libusb"

    on_arm do
      url "${CLI_BASE}/v#{version}/smartdisk-darwin-arm64"
      sha256 "${darwin_arm64}"
    end
    on_intel do
      url "${CLI_BASE}/v#{version}/smartdisk-darwin-amd64"
      sha256 "${darwin_amd64}"
    end
  end

  on_linux do
    on_arm do
      url "${CLI_BASE}/v#{version}/smartdisk-linux-arm64"
      sha256 "${linux_arm64}"
    end
    on_intel do
      url "${CLI_BASE}/v#{version}/smartdisk-linux-amd64"
      sha256 "${linux_amd64}"
    end
  end

  def install
    bin.install Dir["smartdisk-*"].first => "smartdisk"
  end

  def caveats
    <<~EOS
      Reading SMART over USB and surface tests need root:
        sudo smartdisk
    EOS
  end

  test do
    assert_match "smartdisk v#{version}", shell_output("#{bin}/smartdisk --version")
  end
end
EOF
  echo "Formula: smartdisk ${version}"
}

cask()
{
  get "${APP_BASE}/appcast.xml" "${tmp}/appcast.xml"
  sed -n 's/.*<sparkle:shortVersionString>\([0-9][0-9.]*\)<.*/\1/p' "${tmp}/appcast.xml" >"${tmp}/version"
  sed -n 's/.*<enclosure url="\([^"]*\)".*/\1/p' "${tmp}/appcast.xml" >"${tmp}/url"
  sed -n 's/.*sparkle:edSignature="\([^"]*\)".*/\1/p' "${tmp}/appcast.xml" >"${tmp}/edsig"
  first "${tmp}/version"
  version="${REPLY}"
  first "${tmp}/url"
  url="${REPLY}"
  first "${tmp}/edsig"
  edsig="${REPLY}"
  [[ -n "${version}" ]] && [[ -n "${edsig}" ]] || die "no version or signature in ${APP_BASE}/appcast.xml"
  [[ "${url}" == "${APP_BASE}/${version}/SmartDisk-${version}.dmg" ]] || die "unexpected DMG URL ${url}"
  get "${url}" "${tmp}/app.dmg"
  printf '%s' "${edsig}" >"${tmp}/edsig"
  verify "${tmp}/app.dmg" "${tmp}/edsig" keys/sparkle.pub
  sha="$(shasum -a 256 "${tmp}/app.dmg" 2>/dev/null || sha256sum "${tmp}/app.dmg")"
  sha="${sha%% *}"
  cat >Casks/smartdisk.rb <<EOF
# Copyright (c) 2026 HostAtlas Technologies LLC. All rights reserved.
# Written by scripts/bump.sh – do not edit by hand.
cask "smartdisk" do
  version "${version}"
  sha256 "${sha}"

  url "${APP_BASE}/#{version}/SmartDisk-#{version}.dmg"
  name "SmartDisk"
  desc "Disk health: SMART, surface tests, rescue copies and secure erase"
  homepage "https://smartdisk.io/"

  livecheck do
    url "${APP_BASE}/appcast.xml"
    strategy :sparkle
  end

  # The app updates itself (Sparkle).
  auto_updates true
  depends_on macos: :sonoma

  app "SmartDisk.app"
  # The engine inside the app; \`smartdisk update\` defers to the app.
  binary "#{appdir}/SmartDisk.app/Contents/Helpers/smartdisk"

  uninstall launchctl: "io.smartdisk.SmartDisk.Helper",
            quit:      "io.smartdisk.SmartDisk"

  zap trash: [
    "~/Library/Application Support/SmartDisk",
    "~/Library/Caches/io.smartdisk.SmartDisk",
    "~/Library/HTTPStorages/io.smartdisk.SmartDisk",
    "~/Library/Preferences/io.smartdisk.SmartDisk.plist",
  ]
end
EOF
  echo "Cask: smartdisk ${version}"
}

case "${1:-all}" in
  formula) formula ;;
  cask) cask ;;
  all)
    formula
    cask
    ;;
  *) die "usage: scripts/bump.sh [formula|cask]" ;;
esac
