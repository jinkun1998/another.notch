cask "another-notch" do
  version "1.5.2"
  sha256 "e0931e995a11fcb8918959e52a35bda84bd4ce1410dc5b0f802c0c05edf78572"

  url "https://github.com/jinkun1998/another.notch/releases/download/v#{version}/anotherNotch.dmg"
  name "anotherNotch"
  desc "Another Notch app for macOS"
  homepage "https://github.com/jinkun1998/another.notch"

  auto_updates true
  depends_on macos: :sonoma

  app "anotherNotch.app"
end
