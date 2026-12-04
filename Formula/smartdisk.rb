# Copyright (c) 2026 HostAtlas Technologies LLC. All rights reserved.
# Written by scripts/bump.sh – do not edit by hand.
class Smartdisk < Formula
  desc "Disk health: SMART, surface tests, rescue copies and secure erase"
  homepage "https://smartdisk.io/"
  version "0.6.1"

  on_macos do
    # SMART over USB reads through libusb.
    depends_on "libusb"

    on_arm do
      url "https://releases.smartdisk.io/v#{version}/smartdisk-darwin-arm64"
      sha256 "1e381d06641ff678122e25d4659e4ee7b747ac0585498409505944c1218e20d1"
    end
    on_intel do
      url "https://releases.smartdisk.io/v#{version}/smartdisk-darwin-amd64"
      sha256 "516eceebf083ea32b91f496e0e0d2bfa789f2d5d042be3f0901b0f807d1ae7cf"
    end
  end

  on_linux do
    on_arm do
      url "https://releases.smartdisk.io/v#{version}/smartdisk-linux-arm64"
      sha256 "b1e93fff7ae5c8927799f7add9ebd9ea6ac25ec62f6700736bd898492d2518c7"
    end
    on_intel do
      url "https://releases.smartdisk.io/v#{version}/smartdisk-linux-amd64"
      sha256 "2517e74c3bc7ae9f587d02a9987cffda65518c24f6aed769e5abb47cedc8099f"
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
