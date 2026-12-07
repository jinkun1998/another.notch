cask "another-notch" do
  version "1.5.3"
  sha256 "1cb2d884a9f64d462a1d1b1a72c7fa1fe2e71ee8512f9fbf50de6a17e965558a"

  url "https://github.com/jinkun1998/another.notch/releases/download/v#{version}/anotherNotch.dmg"
  name "anotherNotch"
  desc "Another Notch app for macOS"
  homepage "https://github.com/jinkun1998/another.notch"

  auto_updates true
  depends_on macos: :sonoma

  app "anotherNotch.app"
end
