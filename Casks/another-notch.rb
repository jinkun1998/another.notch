cask "another-notch" do
  version "1.5.5"
  sha256 "1ed97eab3fe79f251be1caa4afc728afe12f93939a41552acbcc79e203442170"

  url "https://github.com/jinkun1998/another.notch/releases/download/v#{version}/anotherNotch.dmg"
  name "anotherNotch"
  desc "Another Notch app for macOS"
  homepage "https://github.com/jinkun1998/another.notch"

  auto_updates true
  depends_on macos: :sonoma

  app "anotherNotch.app"
end
