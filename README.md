# anotherNotch - Another Notch app for macOS


<p align="center">
  <img src="https://github.com/jinkun1998/another.notch/actions/workflows/cicd.yml/badge.svg" alt="Another Notch Build & Test" style="margin-right: 10px;" />
  <a href="https://github.com/jinkun1998/another.notch/releases/latest"><img src="https://img.shields.io/github/v/release/jinkun1998/another.notch?color=2997ff" alt="Latest Release" style="margin-right: 10px;" /></a>
  <a href="https://github.com/jinkun1998/another.notch/releases"><img src="https://img.shields.io/github/downloads/jinkun1998/another.notch/total?color=338cf8" alt="Total Downloads" /></a>
</p>

**Another Notch** is a free, open-source macOS menu bar app that turns your MacBook notch into a Dynamic Island-style utility. Music controls, calendar integration, quick notes, file shelf with AirDrop support, system HUD replacement, battery status, and camera features stay one hover away.

<p align="center">
  <a href="https://jinkun1998.github.io/another.notch/">Website</a> ·
  <a href="https://github.com/jinkun1998/another.notch/releases/latest">Download for macOS</a> ·
  <a href="https://github.com/jinkun1998/another.notch">Source code</a>
</p>

> **Upstream attribution:** Another Notch is a modified version of [TheBoredTeam’s original Boring Notch](https://github.com/TheBoredTeam/boring.notch). Original copyright and GPL-3.0 notices are retained. Last materially modified on August 23, 2026.

<p align="center">
  <a href="artwork/anotherNotchVideo/overall_all_features_crop.mov">
    <img src="assets/another-notch-demo.gif" alt="Another Notch overview video" />
  </a>
</p>

---
## Installation

**System Requirements:**
- macOS **14 Sonoma** or later
- Apple Silicon or Intel Mac

---

### Download and Install Manually

[Download the latest release](https://github.com/jinkun1998/another.notch/releases/latest)

Once downloaded, open the `.dmg` and move **Another Notch** to your `/Applications` folder.

> [!IMPORTANT]
> I don't have an Apple Developer account (yet 👀), so macOS will warn you that Another Notch is from an unidentified developer on first launch. This is expected behavior.
>
> You'll need to bypass this before the app will open. You only need to do this once. Use the Terminal command below.

---

#### Recommended: Terminal (Always Works)

This is the quickest and easiest method. It only requires a single command and works consistently for all users. System Settings can sometimes fail and won't work for non-admin users.

After moving Another Notch to your Applications folder, run:

```bash
xattr -dr com.apple.quarantine /Applications/anotherNotch.app
```

Then open the app normally.

---

### Homebrew

Install the cask from this repository:

```bash
brew trust --tap https://github.com/jinkun1998/another.notch
brew tap jinkun1998/another.notch https://github.com/jinkun1998/another.notch
brew install --cask another-notch
```

To update through Homebrew later:

```bash
brew upgrade --cask another-notch
```

## Usage

- Launch the app, and voilà—your notch is now the coolest part of your screen.
- Hover over the notch to see it expand and reveal all its secrets.
- Use the controls to manage your music like a rockstar.
- Switch to Quick Notes to capture, view, and organize fast notes in the notch.
- Open the Clipboard tab to search and reuse recent clipboard entries.
- Open Settings to customize the notch.

## Follow the Project

### Star History

<a href="https://star-history.com/#jinkun1998/another.notch&Date">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=jinkun1998/another.notch&type=Date&theme=dark" />
   <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=jinkun1998/another.notch&type=Date" />
   <img alt="Another Notch GitHub star history" src="https://api.star-history.com/svg?repos=jinkun1998/another.notch&type=Date" />
 </picture>
</a>

### 📋 Roadmap

- [x] Playback live activity
- [x] Playback sneak peek with configurable duration
- [x] Configurable five-button music controls
- [x] Audio source control with output device icons
- [x] Guided onboarding for Accessibility, Camera, Calendar, Reminders, and Bluetooth accessories
- [x] In-app Sparkle update checks with published appcast feeds
- [x] Calendar integration with month & daily events
- [x] Reminders integration
- [x] Mirror & webcam preview
- [x] Charging indicator and battery status
- [x] Customizable gesture controls
- [x] Shelf functionality with drag-and-drop & AirDrop
- [x] Notch sizing & custom display heights
- [x] Dynamic Island fluid morph expansion and collapse
- [x] Notch gradient and transparency controls
- [x] Modern macOS System Settings UI
- [x] System HUD replacements (volume, brightness, backlight)
- [x] Bluetooth device live activity
- [x] Searchable clipboard manager
- [x] Quick Notes capture and management module
- [x] Multi-language support
- [x] Fans control with smooth ramp control, telemetry, and threshold-based color
- [x] Lock screen music widget with Liquid Glass, audio output switcher, and customizable position/size
- [x] Multi-chat messaging in notch (Messenger, WhatsApp, Telegram, Instagram, Discord, Slack) with isolated accounts and sneak peek notifications
- [x] AirDrop Dynamic Island HUD with live thumbnail preview and Accept/Decline actions
- [ ] Extension system

## Building from Source

### Prerequisites

- **macOS 15.6 or later**
- **Xcode 26 or later**

### Installation

1. **Clone the Repository**:
   ```bash
   git clone https://github.com/jinkun1998/another.notch.git
   cd another.notch
   ```

2. **Open the Project in Xcode**:
   ```bash
   open anotherNotch.xcodeproj
   ```

3. **Build and Run**:
    - Click the "Run" button or press `Cmd + R`. Watch the magic unfold!

## Translations & Localization

Another Notch supports multiple languages. Community translations are welcome!

- **Translate Online (No Xcode required)**: [Contribute on Crowdin](https://crowdin.com/project/anothernotch).
- **Details**: See the [Translation Guide](CONTRIBUTING.md#contributing-translations).
- **Supported Locales**: English, Tiếng Việt, 简体中文, Español, Français.

## Credits & Attribution

This project is based on [Boring Notch](https://github.com/TheBoredTeam/boring.notch) by [TheBoredTeam](https://github.com/TheBoredTeam).

Clipboard history inspiration: [Maccy](https://github.com/p0deje/Maccy) by [p0deje](https://github.com/p0deje).

Notch motion inspiration: [NotchKit](https://github.com/duongductrong/NotchKit) by [duongductrong](https://github.com/duongductrong).

## Licenses

*anotherNotch* is licensed under the GNU General Public License v3.0 (GPL-3.0).

This project has been substantially modified and developed independently from the original project. It is not affiliated with or endorsed by TheBoredTeam.

See the original repository for the original project and its license:
https://github.com/TheBoredTeam/boring.notch

For a full list of third-party licenses and attributions, please see the [Third-Party Licenses](./THIRD_PARTY_LICENSES.md) file.
