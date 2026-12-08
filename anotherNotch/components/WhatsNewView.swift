//
//  WhatsNewView.swift
//  anotherNotch
//
//  Created by Richard Kunkli on 09/08/2024.
//

import AppKit
import Defaults
import SwiftUI

struct AnotherAppFamilyItem: Identifiable, Sendable {
    let id: String
    let name: String
    let subtitle: String
    let symbolName: String
    let accentColor: Color
    let bundleIdentifiers: [String]
    let applicationPaths: [String]
    let downloadURL: URL
    let repoURL: URL
    let isLicensed: Bool

    var isCurrentApp: Bool {
        guard let currentBundleID = Bundle.main.bundleIdentifier?.lowercased() else { return false }
        return bundleIdentifiers.contains { $0.lowercased() == currentBundleID }
    }

    var installedAppURL: URL? {
        for bundleID in bundleIdentifiers {
            if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) {
                return url
            }
        }
        for path in applicationPaths where FileManager.default.fileExists(atPath: path) {
            return URL(fileURLWithPath: path)
        }
        return nil
    }

    var isInstalled: Bool {
        installedAppURL != nil
    }

    var installedIcon: NSImage? {
        installedAppURL.map { NSWorkspace.shared.icon(forFile: $0.path) }
    }

    func openOrDownload() {
        if let appURL = installedAppURL {
            let configuration = NSWorkspace.OpenConfiguration()
            NSWorkspace.shared.openApplication(at: appURL, configuration: configuration, completionHandler: nil)
        } else {
            NSWorkspace.shared.open(downloadURL)
        }
    }
}

enum AnotherAppsFamily {
    static let lastSeenVersionKey = "LastVersionRun"
    static let sponsorsURL = URL(string: "https://github.com/sponsors/jinkun1998")!

    static let allApps: [AnotherAppFamilyItem] = [
        AnotherAppFamilyItem(
            id: "another.notch",
            name: "another.Notch",
            subtitle: "Dynamic Island & productivity hub for macOS",
            symbolName: "macbook.gen2",
            accentColor: .blue,
            bundleIdentifiers: ["com.jinkun1998.anothernotch", "com.jinkun1998.anothernotch.debug"],
            applicationPaths: ["/Applications/anotherNotch.app"],
            downloadURL: URL(string: "https://github.com/jinkun1998/another.notch/releases/latest")!,
            repoURL: URL(string: "https://github.com/jinkun1998/another.notch")!,
            isLicensed: false
        ),
        AnotherAppFamilyItem(
            id: "another.music",
            name: "another.Music",
            subtitle: "Sleek music player with notch controls, synced lyrics & AutoMix",
            symbolName: "music.note.house.fill",
            accentColor: .pink,
            bundleIdentifiers: ["com.jinkun1998.anothermusic"],
            applicationPaths: ["/Applications/anotherMusic.app"],
            downloadURL: URL(string: "https://github.com/jinkun1998/another.Music/releases/latest")!,
            repoURL: URL(string: "https://github.com/jinkun1998/another.Music")!,
            isLicensed: false
        ),
        AnotherAppFamilyItem(
            id: "another.messenger",
            name: "another.Messenger",
            subtitle: "Native desktop Messenger client for macOS",
            symbolName: "message.fill",
            accentColor: .indigo,
            bundleIdentifiers: ["com.another.messenger"],
            applicationPaths: ["/Applications/anotherMessenger.app"],
            downloadURL: URL(string: "https://github.com/jinkun1998/another.Messenger/releases/latest")!,
            repoURL: URL(string: "https://github.com/jinkun1998/another.Messenger")!,
            isLicensed: true
        ),
        AnotherAppFamilyItem(
            id: "another.mqtt",
            name: "another.MQTT",
            subtitle: "Modern, lightweight MQTT desktop client",
            symbolName: "antenna.radiowaves.left.and.right",
            accentColor: .teal,
            bundleIdentifiers: ["com.anothermqtt.desktop"],
            applicationPaths: ["/Applications/anotherMQTT.app"],
            downloadURL: URL(string: "https://github.com/jinkun1998/another.MQTT/releases/latest")!,
            repoURL: URL(string: "https://github.com/jinkun1998/another.MQTT")!,
            isLicensed: true
        )
    ]

    static var currentApp: AnotherAppFamilyItem? {
        allApps.first { $0.isCurrentApp }
    }

    static var showsSupportAndDonate: Bool {
        !(currentApp?.isLicensed ?? false)
    }

    static var siblingApps: [AnotherAppFamilyItem] {
        allApps.filter { !$0.isCurrentApp }
    }

    static var uninstalledSiblingApps: [AnotherAppFamilyItem] {
        siblingApps.filter { !$0.isInstalled }
    }

    static func markCurrentVersionSeen() {
        guard let currentVersion = Bundle.main.releaseVersionNumber, !currentVersion.isEmpty else { return }
        UserDefaults.standard.set(currentVersion, forKey: lastSeenVersionKey)
    }

    static func shouldShowPostUpdateInvite() -> Bool {
        guard let currentVersion = Bundle.main.releaseVersionNumber, !currentVersion.isEmpty else { return false }
        let savedVersion = UserDefaults.standard.string(forKey: lastSeenVersionKey) ?? ""
        guard currentVersion != savedVersion else { return false }

        UserDefaults.standard.set(currentVersion, forKey: lastSeenVersionKey)

        guard !Defaults[.suppressAnotherAppsFamilyInvite] else { return false }
        return !uninstalledSiblingApps.isEmpty
    }
}

struct AnotherAppIconView: View {
    let app: AnotherAppFamilyItem
    let size: CGFloat

    var body: some View {
        let cornerRadius = size * 0.24
        if let icon = app.installedIcon {
            Image(nsImage: icon)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        } else {
            ZStack {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [app.accentColor.opacity(0.85), app.accentColor.opacity(0.5)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                Image(systemName: app.symbolName)
                    .font(.system(size: size * 0.44, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: size, height: size)
        }
    }
}

struct AnotherAppsFamilyPopupView: View {
    let onDismiss: () -> Void

    @Default(.suppressAnotherAppsFamilyInvite) private var suppressFutureInvites
    @State private var refreshID = UUID()
    @State private var showVietQRModal = false

    var body: some View {
        VStack(spacing: 18) {
            VStack(spacing: 10) {
                HStack(spacing: 6) {
                    Image(systemName: "sparkles")
                        .font(.caption.weight(.semibold))
                    Text("Updated to \(Bundle.main.releaseVersionNumberPretty)")
                        .font(.caption.weight(.semibold))
                }
                .foregroundStyle(Color.effectiveAccent)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Color.effectiveAccent.opacity(0.14), in: Capsule())
                .overlay(Capsule().stroke(Color.effectiveAccent.opacity(0.28), lineWidth: 1))

                Text("Meet the another.* Family")
                    .font(.title2.bold())

                Text("Thanks for updating \(Bundle.main.appName)! Explore other macOS apps built to work together.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 12)
            }
            .padding(.top, 24)

            ScrollView {
                VStack(spacing: 10) {
                    ForEach(AnotherAppsFamily.siblingApps) { app in
                        AnotherAppFamilyPopupRow(app: app)
                    }

                    if AnotherAppsFamily.showsSupportAndDonate {
                        HStack(spacing: 10) {
                            Image(systemName: "heart.fill")
                                .font(.subheadline)
                                .foregroundStyle(.pink)

                            VStack(alignment: .leading, spacing: 2) {
                                Text("Support & Donate")
                                    .font(.subheadline.weight(.semibold))
                                Text("Help keep \(Bundle.main.appName) maintained.")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer(minLength: 6)

                            Button {
                                NSWorkspace.shared.open(AnotherAppsFamily.sponsorsURL)
                            } label: {
                                Label("Sponsor", systemImage: "heart.fill")
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)

                            Button {
                                showVietQRModal = true
                            } label: {
                                Label("VietQR", systemImage: "qrcode")
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                        }
                        .padding(12)
                        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(.white.opacity(0.10), lineWidth: 1)
                        )
                    }
                }
                .id(refreshID)
                .padding(.horizontal, 20)
            }

            VStack(spacing: 12) {
                Toggle("Don't show after updates", isOn: $suppressFutureInvites)
                    .toggleStyle(.checkbox)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Button(action: onDismiss) {
                    Text("Continue")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .keyboardShortcut(.defaultAction)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 22)
        }
        .frame(width: 440, height: 560)
        .background(OnboardingBackground())
        .sheet(isPresented: $showVietQRModal) {
            AnotherAppsVietQRSheet(isPresented: $showVietQRModal)
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            refreshID = UUID()
        }
    }
}

private struct AnotherAppFamilyPopupRow: View {
    let app: AnotherAppFamilyItem

    var body: some View {
        let installed = app.isInstalled
        HStack(spacing: 12) {
            AnotherAppIconView(app: app, size: 38)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(app.name)
                        .font(.headline)

                    if installed {
                        Text("Installed")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.green)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(.green.opacity(0.14), in: Capsule())
                    }
                }

                Text(LocalizedStringKey(app.subtitle))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 8)

            if installed {
                Button("Open") {
                    app.openOrDownload()
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            } else {
                Button("Download") {
                    app.openOrDownload()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
            }
        }
        .padding(12)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(.white.opacity(0.10), lineWidth: 1)
        )
    }
}

struct AnotherAppsFamilySection: View {
    @State private var refreshID = UUID()

    var body: some View {
        Section {
            ForEach(AnotherAppsFamily.siblingApps) { app in
                let installed = app.isInstalled
                HStack(spacing: 12) {
                    AnotherAppIconView(app: app, size: 32)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(app.name)
                            .font(.headline)
                        Text(LocalizedStringKey(app.subtitle))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }

                    Spacer(minLength: 8)

                    if installed {
                        HStack(spacing: 8) {
                            Label("Installed", systemImage: "checkmark.circle.fill")
                                .font(.caption)
                                .foregroundStyle(.green)

                            Button("Open") {
                                app.openOrDownload()
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                        }
                    } else {
                        Button("Download") {
                            app.openOrDownload()
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.small)
                    }
                }
                .padding(.vertical, 2)
            }
            .id(refreshID)
        } header: {
            Text("Another Apps Family")
        } footer: {
            Text("macOS apps by jinkun1998.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            refreshID = UUID()
        }
    }
}

struct AnotherAppsSupportSection: View {
    @State private var showVietQRModal = false

    var body: some View {
        if AnotherAppsFamily.showsSupportAndDonate {
            Section("Support & Donate") {
                Button {
                    NSWorkspace.shared.open(AnotherAppsFamily.sponsorsURL)
                } label: {
                    Label("GitHub Sponsors", systemImage: "heart.fill")
                }

                Button {
                    showVietQRModal = true
                } label: {
                    Label("VietQR / Bank Transfer", systemImage: "qrcode")
                }
            }
            .sheet(isPresented: $showVietQRModal) {
                AnotherAppsVietQRSheet(isPresented: $showVietQRModal)
            }
        }
    }
}

struct AnotherAppsVietQRSheet: View {
    @Binding var isPresented: Bool

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Donate via VietQR")
                    .font(.headline)
                Spacer()
                Button {
                    isPresented = false
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }

            Image("DonationVietQR")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(maxWidth: 320, maxHeight: 420)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .padding(20)
        .frame(width: 360)
    }
}

struct WhatsNewView: View {
    @Binding var isPresented: Bool

    var body: some View {
        AnotherAppsFamilyPopupView {
            isPresented = false
        }
    }
}

#Preview {
    AnotherAppsFamilyPopupView(onDismiss: {})
}
