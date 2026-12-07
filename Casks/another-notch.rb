cask "another-notch" do
  version "1.5.4"
  sha256 "488a4c76404f10689f6360e11ae2297f497025c21a0702a7d9500fdcb327e629"

  url "https://github.com/jinkun1998/another.notch/releases/download/v#{version}/anotherNotch.dmg"
  name "anotherNotch"
  desc "Another Notch app for macOS"
  homepage "https://github.com/jinkun1998/another.notch"

  auto_updates true
  depends_on macos: :sonoma

  app "anotherNotch.app"
end
