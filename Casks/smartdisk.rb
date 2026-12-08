# Copyright (c) 2026 HostAtlas Technologies LLC. All rights reserved.
# Written by scripts/bump.sh – do not edit by hand.
cask "smartdisk" do
  version "0.2.2"
  sha256 "6e8ade442d2e8f91ef9ee73b15d65f0ba066a2a71fddcfcde1067029975b2011"

  url "https://download.smartdisk.io/#{version}/SmartDisk-#{version}.dmg"
  name "SmartDisk"
  desc "Disk health: SMART, surface tests, rescue copies and secure erase"
  homepage "https://smartdisk.io/"

  livecheck do
    url "https://download.smartdisk.io/appcast.xml"
    strategy :sparkle
  end

  # The app updates itself (Sparkle).
  auto_updates true
  depends_on macos: :sonoma

  app "SmartDisk.app"
  # The engine inside the app; `smartdisk update` defers to the app.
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
