# Copyright (c) 2026 HostAtlas Technologies LLC. All rights reserved.
# Written by scripts/bump.sh – do not edit by hand.
class Smartdisk < Formula
  desc "Disk health: SMART, surface tests, rescue copies and secure erase"
  homepage "https://smartdisk.io/"
  version "0.8.2"

  on_macos do
    # SMART over USB reads through libusb.
    depends_on "libusb"

    on_arm do
      url "https://releases.smartdisk.io/v#{version}/smartdisk-darwin-arm64"
      sha256 "efc7877983db80a037ef56c28b913f01420a9d178a0f5c4590b9cb7d7302a401"
    end
    on_intel do
      url "https://releases.smartdisk.io/v#{version}/smartdisk-darwin-amd64"
      sha256 "6c78c0191b9ee082b4e11573d4d9e78fb10f39c65fd30e67ec240e42180aae57"
    end
  end

  on_linux do
    on_arm do
      url "https://releases.smartdisk.io/v#{version}/smartdisk-linux-arm64"
      sha256 "ce331c3a7b44b837fb6158edc3db076f18a3aae7194084c1355d81a1bb0f9b30"
    end
    on_intel do
      url "https://releases.smartdisk.io/v#{version}/smartdisk-linux-amd64"
      sha256 "623e072507f7511027c80535a9733c1db207722a2fa16e8b6b2d3f93ff85cf8b"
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
