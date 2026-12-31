//
//  Constants.swift
//  anotherNotch
//
//  Created by Richard Kunkli on 2024. 10. 17..
//

import Defaults
import Foundation

struct CustomVisualizer: Codable, Hashable, Equatable, Defaults.Serializable {
    let UUID: UUID
    var name: String
    var url: URL
    var speed: CGFloat = 1.0
}

enum CalendarSelectionState: Codable, Defaults.Serializable {
    case all
    case selected(Set<String>)
}

enum HideNotchOption: String, Defaults.Serializable {
    case always
    case nowPlayingOnly
    case never
}

// Define notification names at file scope
extension Notification.Name {
    static let mediaControllerChanged = Notification.Name("mediaControllerChanged")
    static let notchContentSizeChanged = Notification.Name("notchContentSizeChanged")
}

// Media controller types for selection in settings
enum MediaControllerType: String, CaseIterable, Identifiable, Defaults.Serializable {
    case nowPlaying = "Now Playing"
    case anotherMusic = "anotherMusic"
    case appleMusic = "Apple Music"
    case spotify = "Spotify"
    case youtubeMusic = "YouTube Music"
    
    var id: String { self.rawValue }
}

// Sneak peek styles for selection in settings
enum SneakPeekStyle: String, CaseIterable, Identifiable, Defaults.Serializable {
    case standard = "Default"
    case inline = "Inline"
    
    var id: String { self.rawValue }
}

enum ClosedHUDRows: String, CaseIterable, Identifiable, Defaults.Serializable {
    case one = "1 Row"
    case two = "2 Rows"

    var id: String { rawValue }
}

enum BluetoothDeviceIndicatorRows: String, CaseIterable, Identifiable, Defaults.Serializable {
    case one = "1 Row"
    case two = "2 Rows"

    var id: String { rawValue }
}

enum ClipboardSearchMode: String, CaseIterable, Identifiable, Defaults.Serializable {
    case exact = "Exact"
    case mixed = "Mixed"
    case regex = "Regex"
    case fuzzy = "Fuzzy"

    var id: String { rawValue }
}

enum SoftwareUpdateChannel: String, CaseIterable, Identifiable, Defaults.Serializable {
    case stable = "Stable"
    case beta = "Beta"

    var id: String { rawValue }
}

enum HapticFeedbackLevel: String, CaseIterable, Identifiable, Defaults.Serializable {
    case light = "Light"
    case medium = "Medium"
    case strong = "Strong"

    var id: String { rawValue }
}

// Action to perform when Option (⌥) is held while pressing media keys

enum LockscreenWidgetSize: String, CaseIterable, Identifiable, Defaults.Serializable {
    case compact = "Compact"
    case standard = "Standard"
    case large = "Large"

    var id: String { rawValue }

    var dimensions: (width: CGFloat, height: CGFloat, artworkSize: CGFloat, cornerRadius: CGFloat) {
        switch self {
        case .compact:
            return (370, 136, 48, 22)
        case .standard:
            return (430, 154, 56, 26)
        case .large:
            return (500, 176, 68, 30)
        }
    }

    var titleSize: CGFloat {
        switch self {
        case .compact: 14
        case .standard: 15
        case .large: 17
        }
    }

    var artistSize: CGFloat {
        switch self {
        case .compact: 12
        case .standard: 13
        case .large: 14
        }
    }

    var controlsSpacing: CGFloat {
        switch self {
        case .compact: 32
        case .standard: 38
        case .large: 46
        }
    }

    var transportIconSize: CGFloat {
        switch self {
        case .compact: 16
        case .standard: 18
        case .large: 20
        }
    }

    var playIconSize: CGFloat {
        switch self {
        case .compact: 18
        case .standard: 21
        case .large: 24
        }
    }

    var playButtonSize: CGFloat {
        switch self {
        case .compact: 36
        case .standard: 40
        case .large: 46
        }
    }
}

enum LockscreenWidgetPosition: String, CaseIterable, Identifiable, Defaults.Serializable {
    case leading = "Left"
    case center = "Center"
    case trailing = "Right"

    var id: String { rawValue }
}

enum OptionKeyAction: String, CaseIterable, Identifiable, Defaults.Serializable {
    case openSettings = "Open System Settings"
    case showHUD = "Show HUD"
    case none = "No Action"

    var id: String { self.rawValue }
}

extension Defaults.Keys {
    // MARK: Modules
    static let installedFeatureModuleIDs = Key<[String]>("installedFeatureModuleIDs", default: [])
    static let featureModuleTabOrder = Key<[String]>("featureModuleTabOrder", default: [])
    static let featureModuleRightSideIDs = Key<[String]>("featureModuleRightSideIDs", default: [])
    static let twoSidedFeatureModuleLayout = Key<Bool>("twoSidedFeatureModuleLayout", default: false)
    static let featureModuleStateMigrated = Key<Bool>("featureModuleStateMigrated", default: false)
    static let softwareUpdateChannel = Key<SoftwareUpdateChannel>("softwareUpdateChannel", default: .stable)

    // MARK: General
    static let menubarIcon = Key<Bool>("menubarIcon", default: true)
    static let showOnAllDisplays = Key<Bool>("showOnAllDisplays", default: false)
    static let automaticallySwitchDisplay = Key<Bool>("automaticallySwitchDisplay", default: true)
    
    // MARK: Behavior
    static let minimumHoverDuration = Key<TimeInterval>("minimumHoverDuration", default: 0.3)
    static let enableHaptics = Key<Bool>("enableHaptics", default: true)
    static let hapticFeedbackLevel = Key<HapticFeedbackLevel>("hapticFeedbackLevel", default: .light)
    static let openNotchOnHover = Key<Bool>("openNotchOnHover", default: true)
    static let extendHoverArea = Key<Bool>("extendHoverArea", default: false)
    static let notchHeightMode = Key<WindowHeightMode>(
        "notchHeightMode",
        default: WindowHeightMode.matchRealNotchSize
    )
    static let nonNotchHeightMode = Key<WindowHeightMode>(
        "nonNotchHeightMode",
        default: WindowHeightMode.matchMenuBar
    )
    static let nonNotchHeight = Key<CGFloat>("nonNotchHeight", default: 32)
    static let notchHeight = Key<CGFloat>("notchHeight", default: 32)
    //static let openLastTabByDefault = Key<Bool>("openLastTabByDefault", default: false)
    static let showOnLockScreen = Key<Bool>("showOnLockScreen", default: false)
    static let lockscreenMusicWidgetEnabled = Key<Bool>("lockscreenMusicWidgetEnabled", default: true)
    static let lockscreenMusicWidgetSize = Key<LockscreenWidgetSize>("lockscreenMusicWidgetSize", default: .standard)
    static let lockscreenMusicWidgetPosition = Key<LockscreenWidgetPosition>("lockscreenMusicWidgetPosition", default: .center)
    static let lockscreenMusicWidgetYOffset = Key<Double>("lockscreenMusicWidgetYOffset", default: 200)
    static let hideFromScreenRecording = Key<Bool>("hideFromScreenRecording", default: false)

    // MARK: Clipboard
    static let clipboardHistoryEnabled = Key<Bool>("clipboardHistoryEnabled", default: true)
    static let clipboardHistoryLimit = Key<Int>("clipboardHistoryLimit", default: 100)
    static let clipboardImageLimitMB = Key<Int>("clipboardImageLimitMB", default: 10)
    static let clipboardOCREnabled = Key<Bool>("clipboardOCREnabled", default: true)
    static let clipboardSearchMode = Key<ClipboardSearchMode>("clipboardSearchMode", default: .exact)
    static let clipboardPasteOnClick = Key<Bool>("clipboardPasteOnClick", default: false)

    // MARK: Appearance
    static let showEmojis = Key<Bool>("showEmojis", default: false)
    //static let alwaysShowTabs = Key<Bool>("alwaysShowTabs", default: true)
    static let showMirror = Key<Bool>("showMirror", default: false)
    static let mirrorShape = Key<MirrorShapeEnum>("mirrorShape", default: MirrorShapeEnum.rectangle)
    static let settingsIconInNotch = Key<Bool>("settingsIconInNotch", default: true)
    static let lightingEffect = Key<Bool>("lightingEffect", default: true)
    static let enableShadow = Key<Bool>("enableShadow", default: true)
    static let cornerRadiusScaling = Key<Bool>("cornerRadiusScaling", default: true)
    static let notchTransparency = Key<CGFloat>("notchTransparency", default: 0.8)
    static let notchGradientBlackCoverage = Key<CGFloat>("notchGradientBlackCoverage", default: 0.85)
    static let bottomCornerRadius = Key<CGFloat>("bottomCornerRadius", default: 50)
    static let notchMotionStyle = Key<NotchMotionStyle>("notchMotionStyle", default: .polished)

    static let showNotHumanFace = Key<Bool>("showNotHumanFace", default: false)
    static let tileShowLabels = Key<Bool>("tileShowLabels", default: false)
    static let showCalendar = Key<Bool>("showCalendar", default: false)
    static let hideCompletedReminders = Key<Bool>("hideCompletedReminders", default: true)
    static let sliderColor = Key<SliderColorEnum>(
        "sliderUseAlbumArtColor",
        default: SliderColorEnum.white
    )
    static let playerColorTinting = Key<Bool>("playerColorTinting", default: true)
    static let rotateAlbumArt = Key<Bool>("rotateAlbumArt", default: true)
    static let waveformMatchesAlbumArt = Key<Bool>("waveformMatchesAlbumArt", default: true)
    static let useMusicVisualizer = Key<Bool>("useMusicVisualizer", default: true)
    static let customVisualizers = Key<[CustomVisualizer]>("customVisualizers", default: [])
    static let selectedVisualizer = Key<CustomVisualizer?>("selectedVisualizer", default: nil)
    
    // MARK: Gestures
    static let enableGestures = Key<Bool>("enableGestures", default: true)
    static let closeGestureEnabled = Key<Bool>("closeGestureEnabled", default: true)
    static let gestureSensitivity = Key<CGFloat>("gestureSensitivity", default: 200.0)
    
    // MARK: Media playback
    static let coloredSpectrogram = Key<Bool>("coloredSpectrogram", default: true)
    static let enableSneakPeek = Key<Bool>("enableSneakPeek", default: true)
    static let sneakPeekStyles = Key<SneakPeekStyle>("sneakPeekStyles", default: .standard)
    static let sneakPeekDuration = Key<Double>("sneakPeekDuration", default: 2)
    static let waitInterval = Key<Double>("waitInterval", default: 3)
    static let showShuffleAndRepeat = Key<Bool>("showShuffleAndRepeat", default: false)
    static let enableLyrics = Key<Bool>("enableLyrics", default: false)
    static let requireTitleAndArtist = Key<Bool>("requireTitleAndArtist", default: true)
    static let musicControlSlots = Key<[MusicControlButton]>(
        "musicControlSlots",
        default: MusicControlButton.defaultLayout
    )
    static let musicControlSlotLimit = Key<Int>(
        "musicControlSlotLimit",
        default: MusicControlButton.defaultLayout.count
    )
    
    // MARK: Battery
    static let batteryFeatureEnabled = Key<Bool>("batteryFeatureEnabled", default: true)
    static let showPowerStatusNotifications = Key<Bool>("showPowerStatusNotifications", default: true)
    static let showBatteryIndicator = Key<Bool>("showBatteryIndicator", default: false)
    static let showBatteryPercentage = Key<Bool>("showBatteryPercentage", default: true)
    static let showPowerStatusIcons = Key<Bool>("showPowerStatusIcons", default: true)
    static let showBluetoothDeviceConnectionIndicator = Key<Bool>("showBluetoothDeviceConnectionIndicator", default: false)
    static let bluetoothDeviceIndicatorRows = Key<BluetoothDeviceIndicatorRows>("bluetoothDeviceIndicatorRows", default: .two)
    static let showBluetoothDeviceName = Key<Bool>("showBluetoothDeviceName", default: true)
    
    // MARK: Downloads
    static let enableDownloadListener = Key<Bool>("enableDownloadListener", default: true)
    static let enableSafariDownloads = Key<Bool>("enableSafariDownloads", default: true)
    static let selectedDownloadIndicatorStyle = Key<DownloadIndicatorStyle>("selectedDownloadIndicatorStyle", default: DownloadIndicatorStyle.progress)
    static let selectedDownloadIconStyle = Key<DownloadIconStyle>("selectedDownloadIconStyle", default: DownloadIconStyle.onlyAppIcon)
    
    // MARK: HUD
    static let hudReplacement = Key<Bool>("hudReplacement", default: false)
    static let replaceVolumeHUD = Key<Bool>("replaceVolumeHUD", default: true)
    static let replaceDisplayBrightnessHUD = Key<Bool>("replaceDisplayBrightnessHUD", default: true)
    static let replaceKeyboardBrightnessHUD = Key<Bool>("replaceKeyboardBrightnessHUD", default: true)
    static let closedHUDRows = Key<ClosedHUDRows>("closedHUDRows", default: .one)
    static let enableGradient = Key<Bool>("enableGradient", default: false)
    static let systemEventIndicatorShadow = Key<Bool>("systemEventIndicatorShadow", default: true)
    static let systemEventIndicatorUseAccent = Key<Bool>("systemEventIndicatorUseAccent", default: false)
    static let showOpenNotchHUD = Key<Bool>("showOpenNotchHUD", default: true)
    static let showOpenNotchHUDPercentage = Key<Bool>("showOpenNotchHUDPercentage", default: true)
    static let showClosedNotchHUDPercentage = Key<Bool>("showClosedNotchHUDPercentage", default: false)
    // Option key modifier behaviour for media keys
    static let optionKeyAction = Key<OptionKeyAction>("optionKeyAction", default: OptionKeyAction.openSettings)
    
    // MARK: Shelf
    static let boringShelf = Key<Bool>("boringShelf", default: true)
    static let openShelfByDefault = Key<Bool>("openShelfByDefault", default: true)
    static let shelfTapToOpen = Key<Bool>("shelfTapToOpen", default: true)
    static let quickShareProvider = Key<String>("quickShareProvider", default: QuickShareProvider.defaultProvider.id)
    static let copyOnDrag = Key<Bool>("copyOnDrag", default: false)
    static let autoRemoveShelfItems = Key<Bool>("autoRemoveShelfItems", default: false)
    static let expandedDragDetection = Key<Bool>("expandedDragDetection", default: true)
    
    // MARK: Calendar
    static let calendarSelectionState = Key<CalendarSelectionState>("calendarSelectionState", default: .all)
    static let showLunarCalendar = Key<Bool>("showLunarCalendar", default: false)
    static let hideAllDayEvents = Key<Bool>("hideAllDayEvents", default: false)
    static let showFullEventTitles = Key<Bool>("showFullEventTitles", default: false)
    static let autoScrollToNextEvent = Key<Bool>("autoScrollToNextEvent", default: true)
    
    // MARK: Fullscreen Media Detection
    static let hideNotchOption = Key<HideNotchOption>("hideNotchOption", default: .nowPlayingOnly)
    
    // MARK: Media Controller
    static let mediaController = Key<MediaControllerType>("mediaController", default: defaultMediaController)
    
    // MARK: Advanced Settings
    static let useCustomAccentColor = Key<Bool>("useCustomAccentColor", default: false)
    static let customAccentColorData = Key<Data?>("customAccentColorData", default: nil)
    // Show or hide the title bar
    static let hideTitleBar = Key<Bool>("hideTitleBar", default: true)
    
    // Helper to determine the default media controller based on NowPlaying deprecation status
    static var defaultMediaController: MediaControllerType {
        if MusicManager.shared.isNowPlayingDeprecated {
            return .appleMusic
        } else {
            return .nowPlaying
        }
    }

    // MARK: Chat
    static let chatEnabled = Key<Bool>("chatEnabled", default: true)
    static let chatShowNotificationsInNotch = Key<Bool>("chatShowNotificationsInNotch", default: true)
    static let chatPlaySound = Key<Bool>("chatPlaySound", default: true)
    static let chatSelectedService = Key<String>("chatSelectedService", default: "Telegram")
    static let chatInstances = Key<[ChatInstance]>("chatInstances", default: [
        ChatInstance(id: UUID(uuidString: "967D8441-F236-48FC-99F2-3AF317CAD73A")!, serviceType: .telegram, name: "Telegram"),
        ChatInstance(id: UUID(uuidString: "CB69F377-25D0-4A4A-9570-838A2EB6F96D")!, serviceType: .whatsapp, name: "WhatsApp"),
        ChatInstance(id: UUID(uuidString: "6D656D41-E0DB-4250-AEC2-E8CAE1634D21")!, serviceType: .messenger, name: "Messenger"),
        ChatInstance(id: UUID(uuidString: "5E96A192-38B4-4D6F-9C81-79A5BB673412")!, serviceType: .instagram, name: "Instagram"),
        ChatInstance(id: UUID(uuidString: "48F6A38B-50AB-4E4B-B724-01AB4C6DB03A")!, serviceType: .discord, name: "Discord"),
        ChatInstance(id: UUID(uuidString: "7BDE24F5-58CC-4E07-8457-4362E1FD45D4")!, serviceType: .slack, name: "Slack")
    ])
    static let chatActiveInstanceID = Key<String>("chatActiveInstanceID", default: "967D8441-F236-48FC-99F2-3AF317CAD73A")
    static let chatHibernateInactiveTabs = Key<Bool>("chatHibernateInactiveTabs", default: true)
    static let chatHibernateTimeoutMinutes = Key<Int>("chatHibernateTimeoutMinutes", default: 15)
    static let chatPageZoom = Key<Double>("chatPageZoom", default: 0.9)

    static let didClearLegacyURLCacheV1 = Key<Bool>("didClearLegacyURLCache_v1", default: false)
    static let suppressAnotherAppsFamilyInvite = Key<Bool>("suppressAnotherAppsFamilyInvite", default: false)
}
