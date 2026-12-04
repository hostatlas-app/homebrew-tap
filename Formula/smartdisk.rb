# Copyright (c) 2026 HostAtlas Technologies LLC. All rights reserved.
# Written by scripts/bump.sh – do not edit by hand.
class Smartdisk < Formula
  desc "Disk health: SMART, surface tests, rescue copies and secure erase"
  homepage "https://smartdisk.io/"
  version "0.6.2"

  on_macos do
    # SMART over USB reads through libusb.
    depends_on "libusb"

    on_arm do
      url "https://releases.smartdisk.io/v#{version}/smartdisk-darwin-arm64"
      sha256 "31bcc7ceea30d07f50ab01bf2ee71ad2886d1ddfcc2788b1ddd0e02db894e6a6"
    end
    on_intel do
      url "https://releases.smartdisk.io/v#{version}/smartdisk-darwin-amd64"
      sha256 "d1c17cc2360301d764c6c20fae1b121c8d1bb3f1ee01d747c2be19418368dbd4"
    end
  end

  on_linux do
    on_arm do
      url "https://releases.smartdisk.io/v#{version}/smartdisk-linux-arm64"
      sha256 "1a07653364efe101b5db3fef4661176167313d77683bac1b7ed48ee0e38ff724"
    end
    on_intel do
      url "https://releases.smartdisk.io/v#{version}/smartdisk-linux-amd64"
      sha256 "c65b3304c713d8aec58c5934bc515c91f7a744f4b7d2fd135cb98f36f42f10be"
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
