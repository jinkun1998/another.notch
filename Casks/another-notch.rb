cask "another-notch" do
  version "1.5.6"
  sha256 "471468c8575aee7518022d19f1f515de28617e05437b80418d2ca5f4d64fd5c2"

  url "https://github.com/jinkun1998/another.notch/releases/download/v#{version}/anotherNotch.dmg"
  name "anotherNotch"
  desc "Another Notch app for macOS"
  homepage "https://github.com/jinkun1998/another.notch"

  auto_updates true
  depends_on macos: :sonoma

  app "anotherNotch.app"
end
