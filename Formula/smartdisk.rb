# Copyright (c) 2026 HostAtlas Technologies LLC. All rights reserved.
# Written by scripts/bump.sh – do not edit by hand.
class Smartdisk < Formula
  desc "Disk health: SMART, surface tests, rescue copies and secure erase"
  homepage "https://smartdisk.io/"
  version "0.8.3"

  on_macos do
    # SMART over USB reads through libusb.
    depends_on "libusb"

    on_arm do
      url "https://releases.smartdisk.io/v#{version}/smartdisk-darwin-arm64"
      sha256 "b8c7d2b3a8e280fbe04a03b85a232c0bba208b450751f0f7c2538be1d03dcf6a"
    end
    on_intel do
      url "https://releases.smartdisk.io/v#{version}/smartdisk-darwin-amd64"
      sha256 "f4fe1cdab7c1c6d7b3ba1a8cf3e86650e24add6ccbea120f63eaca0d6744b71f"
    end
  end

  on_linux do
    on_arm do
      url "https://releases.smartdisk.io/v#{version}/smartdisk-linux-arm64"
      sha256 "d7e0abb481d628842fdf5ab0c96c843a8d671664f133c1441059918a026eba8a"
    end
    on_intel do
      url "https://releases.smartdisk.io/v#{version}/smartdisk-linux-amd64"
      sha256 "8e8c6a799c2c09741ea4988e20ca7158d52b9b5d3e1dec6912adf1628118997f"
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
