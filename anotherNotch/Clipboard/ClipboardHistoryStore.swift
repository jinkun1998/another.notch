import AppKit
import ApplicationServices
import Combine
import Defaults
import Fuse
import Foundation
import SwiftUI
import Vision

enum ClipboardEntryKind: String, Codable {
    case text
    case url
    case image
}

struct ClipboardEntry: Codable, Identifiable, Hashable {
    let id: UUID
    let timestamp: Date
    let kind: ClipboardEntryKind
    var isPinned: Bool
    fileprivate let value: String?
    fileprivate let imageFileName: String?
    fileprivate var ocrText: String?

    enum CodingKeys: String, CodingKey {
        case id, timestamp, kind, isPinned, value, imageFileName, ocrText
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        timestamp = try container.decode(Date.self, forKey: .timestamp)
        kind = try container.decode(ClipboardEntryKind.self, forKey: .kind)
        isPinned = try container.decodeIfPresent(Bool.self, forKey: .isPinned) ?? false
        value = try container.decodeIfPresent(String.self, forKey: .value)
        imageFileName = try container.decodeIfPresent(String.self, forKey: .imageFileName)
        ocrText = try container.decodeIfPresent(String.self, forKey: .ocrText)
    }

    init(kind: ClipboardEntryKind, value: String? = nil, imageFileName: String? = nil, ocrText: String? = nil, isPinned: Bool = false) {
        id = UUID()
        timestamp = Date()
        self.kind = kind
        self.isPinned = isPinned
        self.value = value
        self.imageFileName = imageFileName
        self.ocrText = ocrText
    }

    var preview: String {
        switch kind {
        case .text, .url:
            value ?? ""
        case .image:
            "Image"
        }
    }

    var searchableText: String {
        [value, ocrText]
            .compactMap { $0 }
            .joined(separator: "\n")
    }

    var extractedText: String? {
        ocrText
    }
}

enum ClipboardEntrySearch {
    private static let fuzzy = Fuse(threshold: 0.7)
    private static let fuzzySearchLimit = 5_000

    static func results(for query: String, in entries: [ClipboardEntry], mode: ClipboardSearchMode) -> [ClipboardEntry] {
        guard !query.isEmpty else { return entries }

        switch mode {
        case .exact:
            return exact(query, in: entries)
        case .regex:
            return regex(query, in: entries)
        case .fuzzy:
            return fuzzy(query, in: entries)
        case .mixed:
            let exactResults = exact(query, in: entries)
            guard exactResults.isEmpty else { return exactResults }

            let regexResults = regex(query, in: entries)
            guard regexResults.isEmpty else { return regexResults }

            return fuzzy(query, in: entries)
        }
    }

    private static func exact(_ query: String, in entries: [ClipboardEntry]) -> [ClipboardEntry] {
        entries.filter { $0.searchableText.range(of: query, options: .caseInsensitive) != nil }
    }

    private static func regex(_ query: String, in entries: [ClipboardEntry]) -> [ClipboardEntry] {
        guard let expression = try? NSRegularExpression(pattern: query, options: .caseInsensitive) else { return [] }

        return entries.filter {
            let searchableText = $0.searchableText
            let range = NSRange(searchableText.startIndex..., in: searchableText)
            return expression.firstMatch(in: searchableText, range: range) != nil
        }
    }

    private static func fuzzy(_ query: String, in entries: [ClipboardEntry]) -> [ClipboardEntry] {
        let pattern = fuzzy.createPattern(from: query)
        return entries.enumerated()
            .compactMap { index, entry -> (entry: ClipboardEntry, score: Double, index: Int)? in
                let searchableText = String(entry.searchableText.prefix(fuzzySearchLimit))
                guard let result = fuzzy.search(pattern, in: searchableText) else { return nil }
                return (entry, result.score, index)
            }
            .sorted { lhs, rhs in
                if lhs.entry.isPinned != rhs.entry.isPinned {
                    return lhs.entry.isPinned && !rhs.entry.isPinned
                }
                return lhs.score == rhs.score ? lhs.index < rhs.index : lhs.score < rhs.score
            }
            .map { $0.entry }
    }
}

@MainActor
final class ClipboardHistoryStore: ObservableObject {
    static let shared = ClipboardHistoryStore()

    @Published private(set) var entries: [ClipboardEntry] = []
    @Published private(set) var hudEntry: ClipboardEntry?

    private let pasteboard = NSPasteboard.general
    private let fileManager = FileManager.default
    private let storageIdentifier = Bundle.main.bundleIdentifier ?? "anotherNotch"
    private let copySound = Bundle.main.url(forResource: "Knock", withExtension: "caf")
        .flatMap { NSSound(contentsOf: $0, byReference: true) }
    private var timer: Timer?
    private var lastChangeCount = NSPasteboard.general.changeCount
    private var hudTask: Task<Void, Never>?
    private var selfWriteSuppressionDeadline = Date.distantPast
    private var lastExternalApplication: NSRunningApplication?
    private var clipboardSettingCancellable: AnyCancellable?

    private var directory: URL {
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return appSupport.appendingPathComponent(storageIdentifier, isDirectory: true)
            .appendingPathComponent("ClipboardHistory", isDirectory: true)
    }

    private var metadataURL: URL {
        directory.appendingPathComponent("history.json")
    }

    private init() {
        createDirectory()
        load()
        lastExternalApplication = nonApp(NSWorkspace.shared.frontmostApplication)
        NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            let application = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
            Task { @MainActor in
                guard let self, let application = self.nonApp(application) else { return }
                self.lastExternalApplication = application
            }
        }

        clipboardSettingCancellable = Defaults.publisher(.clipboardHistoryEnabled)
            .sink { [weak self] change in
                if change.newValue {
                    self?.startMonitoring()
                } else {
                    self?.stopMonitoring()
                }
            }
    }

    func startMonitoring() {
        guard Defaults[.clipboardHistoryEnabled], timer == nil else { return }
        lastChangeCount = pasteboard.changeCount
        // ponytail: 1.5s interval directly on main thread; avoids Task allocations at idle.
        timer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.captureIfNeeded()
            }
        }
    }

    func stopMonitoring() {
        timer?.invalidate()
        timer = nil
        hudTask?.cancel()
    }

    func copy(_ entry: ClipboardEntry) {
        hudTask?.cancel()
        withAnimation(.easeOut(duration: 0.16)) {
            hudEntry = nil
        }
        selfWriteSuppressionDeadline = Date().addingTimeInterval(0.75)

        switch entry.kind {
        case .text:
            pasteboard.clearContents()
            pasteboard.setString(entry.value ?? "", forType: .string)
        case .url:
            guard let value = entry.value, let url = URL(string: value) else { return }
            pasteboard.clearContents()
            pasteboard.writeObjects([url as NSURL])
        case .image:
            guard let data = imageData(for: entry) else { return }
            pasteboard.clearContents()
            pasteboard.setData(data, forType: .png)
        }

        lastChangeCount = pasteboard.changeCount
        copySound?.play()
    }

    func pasteTarget() -> NSRunningApplication? {
        nonApp(NSWorkspace.shared.frontmostApplication) ?? lastExternalApplication
    }

    func paste(_ entry: ClipboardEntry, into application: NSRunningApplication?) async {
        guard let application,
              !application.isTerminated,
              application.bundleIdentifier != Bundle.main.bundleIdentifier
        else { return }
        guard await XPCHelperClient.shared.ensureAccessibilityAuthorization(promptIfNeeded: false) else { return }

        NSApp.keyWindow?.resignKey()
        application.activate()
        for _ in 0..<10 {
            guard !Task.isCancelled else { return }
            if NSWorkspace.shared.frontmostApplication?.processIdentifier == application.processIdentifier {
                break
            }
            try? await Task.sleep(for: .milliseconds(50))
        }
        guard !Task.isCancelled,
              NSWorkspace.shared.frontmostApplication?.processIdentifier == application.processIdentifier,
              let eventSource = CGEventSource(stateID: .combinedSessionState),
              let keyDown = CGEvent(keyboardEventSource: eventSource, virtualKey: 9, keyDown: true),
              let keyUp = CGEvent(keyboardEventSource: eventSource, virtualKey: 9, keyDown: false)
        else { return }

        do {
            try await Task.sleep(for: .milliseconds(80))
        } catch {
            return
        }
        guard NSWorkspace.shared.frontmostApplication?.processIdentifier == application.processIdentifier else { return }

        if insertText(entry) { return }

        eventSource.setLocalEventsFilterDuringSuppressionState(
            [.permitLocalMouseEvents, .permitSystemDefinedEvents],
            state: .eventSuppressionStateSuppressionInterval
        )
        let commandFlags = CGEventFlags(rawValue: CGEventFlags.maskCommand.rawValue | 0x000008)
        keyDown.flags = commandFlags
        keyUp.flags = commandFlags
        keyDown.post(tap: .cgSessionEventTap)
        keyUp.post(tap: .cgSessionEventTap)
    }

    func promote(_ entry: ClipboardEntry) {
        guard let index = entries.firstIndex(where: { $0.id == entry.id }) else { return }
        let insertionIndex = entry.isPinned ? 0 : entries.prefix { $0.isPinned }.count
        guard index != insertionIndex else { return }

        entries.remove(at: index)
        entries.insert(entry, at: insertionIndex)
        persist()
    }

    private func insertText(_ entry: ClipboardEntry) -> Bool {
        guard entry.kind != .image, let value = entry.value else { return false }

        let systemWideElement = AXUIElementCreateSystemWide()
        var focusedElement: CFTypeRef?
        guard AXUIElementCopyAttributeValue(
            systemWideElement,
            kAXFocusedUIElementAttribute as CFString,
            &focusedElement
        ) == .success,
              let focusedElement
        else { return false }

        return AXUIElementSetAttributeValue(
            focusedElement as! AXUIElement,
            kAXSelectedTextAttribute as CFString,
            value as CFTypeRef
        ) == .success
    }

    private func nonApp(_ application: NSRunningApplication?) -> NSRunningApplication? {
        guard let application,
              !application.isTerminated,
              application.processIdentifier != ProcessInfo.processInfo.processIdentifier
        else { return nil }
        return application
    }

    func delete(_ entry: ClipboardEntry) {
        entries.removeAll { $0.id == entry.id }
        removeImageFile(for: entry)
        persist()
    }

    func togglePin(_ entry: ClipboardEntry) {
        guard let index = entries.firstIndex(where: { $0.id == entry.id }) else { return }
        entries[index].isPinned.toggle()
        sortEntries()
        persist()
    }

    var hasUnpinnedEntries: Bool {
        entries.contains { !$0.isPinned }
    }

    func clear() {
        let unpinned = entries.filter { !$0.isPinned }
        unpinned.forEach { removeImageFile(for: $0) }
        entries.removeAll { !$0.isPinned }
        hudTask?.cancel()
        hudEntry = nil
        persist()
    }

    func enforceRetention() {
        trim()
    }

    func imageData(for entry: ClipboardEntry) -> Data? {
        guard let fileName = entry.imageFileName else { return nil }
        return try? Data(contentsOf: directory.appendingPathComponent(fileName))
    }

    private func captureIfNeeded() {
        guard Defaults[.clipboardHistoryEnabled], pasteboard.changeCount != lastChangeCount else { return }
        lastChangeCount = pasteboard.changeCount
        guard Date() >= selfWriteSuppressionDeadline else { return }

        if let urlValue = pasteboard.string(forType: NSPasteboard.PasteboardType("public.url")), isURL(urlValue) {
            append(kind: .url, value: urlValue)
        } else if let imageData = pngData(), imageData.count <= imageLimitBytes {
            let fileName = "\(UUID().uuidString).png"
            do {
                try imageData.write(to: directory.appendingPathComponent(fileName), options: .atomic)
                append(kind: .image, imageFileName: fileName)
            } catch {
                return
            }
        } else if let text = pasteboard.string(forType: .string), !text.isEmpty {
            append(kind: isURL(text) ? .url : .text, value: text)
        }
    }

    private var imageLimitBytes: Int {
        Defaults[.clipboardImageLimitMB] * 1_024 * 1_024
    }

    private func append(kind: ClipboardEntryKind, value: String? = nil, imageFileName: String? = nil) {
        let entry = ClipboardEntry(kind: kind, value: value, imageFileName: imageFileName)
        guard fingerprint(for: entry) != entries.first(where: { !$0.isPinned }).map({ fingerprint(for: $0) }) else {
            removeImageFile(for: entry)
            return
        }

        if let firstUnpinnedIndex = entries.firstIndex(where: { !$0.isPinned }) {
            entries.insert(entry, at: firstUnpinnedIndex)
        } else {
            entries.append(entry)
        }
        trim()
        persist()
        recognizeText(in: entry)
        showHUD(for: entry)
    }

    private func showHUD(for entry: ClipboardEntry) {
        hudTask?.cancel()
        withAnimation(.easeOut(duration: 0.16)) {
            hudEntry = entry
        }
        hudTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(2))
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.24)) {
                self?.hudEntry = nil
            }
        }
    }

    private func fingerprint(for entry: ClipboardEntry) -> String {
        if entry.kind == .image, let data = imageData(for: entry) {
            return "image:\(data.hashValue)"
        }
        return "\(entry.kind.rawValue):\(entry.value ?? "")"
    }

    private func isURL(_ value: String) -> Bool {
        guard let url = URL(string: value), let scheme = url.scheme?.lowercased() else { return false }
        return ["http", "https", "ftp", "mailto"].contains(scheme)
    }

    private func pngData() -> Data? {
        if let data = pasteboard.data(forType: .png) {
            return data
        }
        guard let image = NSImage(pasteboard: pasteboard),
              let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil)
        else { return nil }
        return NSBitmapImageRep(cgImage: cgImage).representation(using: .png, properties: [:])
    }

    private func recognizeText(in entry: ClipboardEntry) {
        guard Defaults[.clipboardOCREnabled], entry.kind == .image, let data = imageData(for: entry) else { return }

        Task.detached(priority: .utility) { [weak self] in
            guard let text = Self.recognizedText(in: data) else {
                print("🔍 OCR: no text found in image \(entry.id)")
                return
            }
            print("✅ OCR: recognized \(text.count) chars in image \(entry.id)")
            await self?.storeOCRText(text, for: entry.id)
        }
    }

    private func storeOCRText(_ text: String, for entryID: UUID) {
        guard let index = entries.firstIndex(where: { $0.id == entryID }), entries[index].ocrText != text else { return }
        var entry = entries[index]
        entry.ocrText = text
        entries[index] = entry
        persist()
    }

    nonisolated private static func recognizedText(in data: Data) -> String? {
        guard let image = NSImage(data: data),
              let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil)
        else {
            print("⚠️ OCR: failed to create CGImage from clipboard data")
            return nil
        }

        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        request.automaticallyDetectsLanguage = true

        do {
            try VNImageRequestHandler(cgImage: cgImage).perform([request])
        } catch {
            print("❌ OCR: recognition failed – \(error.localizedDescription)")
            return nil
        }

        let text = request.results?
            .compactMap { $0.topCandidates(1).first?.string }
            .joined(separator: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return text?.isEmpty == false ? text : nil
    }

    private func load() {
        guard let data = try? Data(contentsOf: metadataURL),
              let decoded = try? JSONDecoder().decode([ClipboardEntry].self, from: data)
        else { return }
        entries = decoded.filter { $0.kind != .image || imageData(for: $0) != nil }
        sortEntries()
        trim()
        entries.filter { $0.kind == .image && $0.ocrText == nil }.forEach(recognizeText)
    }

    private func sortEntries() {
        entries.sort { lhs, rhs in
            if lhs.isPinned != rhs.isPinned {
                return lhs.isPinned && !rhs.isPinned
            }
            return lhs.timestamp > rhs.timestamp
        }
    }

    private func trim() {
        let limit = Defaults[.clipboardHistoryLimit]
        while entries.count > limit {
            if let lastUnpinnedIndex = entries.lastIndex(where: { !$0.isPinned }) {
                removeImageFile(for: entries.remove(at: lastUnpinnedIndex))
            } else {
                removeImageFile(for: entries.removeLast())
            }
        }
        persist()
    }

    private func persist() {
        createDirectory()
        guard let data = try? JSONEncoder().encode(entries) else { return }
        try? data.write(to: metadataURL, options: .atomic)
    }

    private func createDirectory() {
        try? fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    private func removeImageFile(for entry: ClipboardEntry) {
        guard let fileName = entry.imageFileName else { return }
        try? fileManager.removeItem(at: directory.appendingPathComponent(fileName))
    }
}
