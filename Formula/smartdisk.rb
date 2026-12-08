# Copyright (c) 2026 HostAtlas Technologies LLC. All rights reserved.
# Written by scripts/bump.sh – do not edit by hand.
class Smartdisk < Formula
  desc "Disk health: SMART, surface tests, rescue copies and secure erase"
  homepage "https://smartdisk.io/"
  version "0.7.0"

  on_macos do
    # SMART over USB reads through libusb.
    depends_on "libusb"

    on_arm do
      url "https://releases.smartdisk.io/v#{version}/smartdisk-darwin-arm64"
      sha256 "786f225da78278d57104609ae1356a4ec28e7d10cb3fbdac0051e1ad1926aaf6"
    end
    on_intel do
      url "https://releases.smartdisk.io/v#{version}/smartdisk-darwin-amd64"
      sha256 "81e99216c0620ca3a911e4d0e289d0919310af99c6c52746c3bfed404d96cdc6"
    end
  end

  on_linux do
    on_arm do
      url "https://releases.smartdisk.io/v#{version}/smartdisk-linux-arm64"
      sha256 "111457852f75ecde4814a6b4b48df019b6bed271686e18d62a2c6f7a4f25fdae"
    end
    on_intel do
      url "https://releases.smartdisk.io/v#{version}/smartdisk-linux-amd64"
      sha256 "26e46e30dc9f733040f274596fb49ba38d73dc02295d17d4797f7d318e739c04"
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
