import AppKit
import Carbon.HIToolbox

// User-configurable settings, persisted as JSON at ~/.hermes/hermes-bar.json so
// it lives right next to your Hermes config.

enum AppLanguage: String, Codable, CaseIterable {
    case arabic
    case english
}

struct HotKeyCombo: Codable, Equatable {
    var keyCode: UInt32
    var cmd: Bool
    var shift: Bool
    var option: Bool
    var control: Bool

    static let `default` = HotKeyCombo(keyCode: UInt32(kVK_ANSI_H),
                                       cmd: true, shift: true, option: false, control: false)

    var carbonModifiers: UInt32 {
        var m: UInt32 = 0
        if cmd { m |= UInt32(cmdKey) }
        if shift { m |= UInt32(shiftKey) }
        if option { m |= UInt32(optionKey) }
        if control { m |= UInt32(controlKey) }
        return m
    }

    // Human-readable label, e.g. "⌘⇧H".
    var displayString: String {
        var s = ""
        if control { s += "⌃" }
        if option { s += "⌥" }
        if shift { s += "⇧" }
        if cmd { s += "⌘" }
        s += KeyNames.name(for: keyCode)
        return s
    }
}

enum PanelToolPlacement: String, Codable, CaseIterable {
    case toolbar, more, off
}

struct PanelToolConfiguration: Codable, Equatable {
    var order: [String] = []
    var placements: [String: PanelToolPlacement] = [:]

    func orderedIDs(in catalog: [String]) -> [String] {
        var seen = Set<String>()
        let available = Set(catalog)
        return (order + catalog).filter { available.contains($0) && seen.insert($0).inserted }
    }

    func placement(of id: String) -> PanelToolPlacement {
        placements[id] ?? .toolbar
    }

    init() {}

    init(legacyHidden: [String]) {
        for id in legacyHidden { placements[id] = .more }
    }
}

final class Settings: Codable {
    static let shared = Settings.load()
    static let didChangeNotification = Notification.Name("HermesBarSettingsDidChange")

    var language: AppLanguage = .arabic
    var themeName: String = Theme.defaultTheme.name
    var opalShade: OpalShade = .rose
    var showPanelHeader = false
    var showPanelCards = false
    var hotKey: HotKeyCombo = .default
    var newWindowHotKey: HotKeyCombo = HotKeyCombo(keyCode: UInt32(kVK_ANSI_N),
                                                   cmd: true, shift: true, option: false, control: false)
    var closeHotKey: HotKeyCombo = HotKeyCombo(keyCode: UInt32(kVK_ANSI_W),
                                               cmd: true, shift: false, option: true, control: false)
    var layoutName: String = "classic"
    var iconStyle: String = "winged"
    // QuickBar layout: tiny ask-bar that expands to the saved window size after
    // the first send (and never auto-grows with the answer length).
    var quickbarStartW: Double = 560
    var quickbarStartH: Double = 66
    // Avatar images shown next to messages. Empty string → built-in glyph.
    var avatarUserPath: String = ""
    var avatarAssistantPath: String = ""
    var avatarSize: Double = 30           // 22…44
    var showAvatars: Bool = true
    var thinkingStyle: String = "topWash"   // how the "thinking" animation looks
    var thinkingSpeed: Double = 1.0         // motion speed multiplier (0.3–2.0)
    var thinkingIntensity: Double = 0.6     // brightness/opacity of the lights (0.1–1.0)
    var appearanceMode: String = "system"   // system | dark | light
    var showSuggestions: Bool = true        // show the on-demand follow-up control
    var serverManagedSessions: Bool = true   // use X-Hermes-Session-Id (Hermes holds history)

    // Saving mode: talk directly to a fast model (no Hermes agent overhead).
    // Default = Groq (sub-second first-token) for near-instant quick answers.
    var directHost: String = "https://api.groq.com/openai/v1"   // any OpenAI-compatible base
    var savingModel: String = "llama-3.3-70b-versatile"        // fast + capable daily text model
    var savingVisionModel: String = ""                         // for screenshots; empty → savingModel
    var deepModel: String = ""               // empty → "hermes-agent" (Hermes decides)
    var directKey: String = ""               // direct-provider key; empty → ~/.hermes/.env
    var searchApiKey: String = ""            // Tavily key → web search works with ANY provider

    var host: String = "http://localhost:8642"
    var apiKey: String = ""     // empty → resolved from ~/.hermes/.env at request time
    var captureFullScreen: Bool = true
    // When on, the panel window is set to NSWindow.SharingType.none — invisible to
    // screenshots, screen recordings, and screen-sharing (Zoom/Meet/Teams). Only you
    // see it on the physical display. Keeps the panel out of your captures AND out of
    // the screenshot it sends to Hermes. Default on.
    var hideFromCapture: Bool = true

    // Remote (server) Hermes API-Server endpoint for Deep mode. When useServer is on,
    // Deep mode talks to the server instead of the local gateway. One-tap switch.
    var serverHost: String = ""     // e.g. https://api.rayans.dev
    var serverKey: String = ""      // the server's API_SERVER_KEY
    var useServer: Bool = false
    // Per-destination models on the server (mirrors the local pair). Empty →
    // the server's default agent ("hermes-agent"). Saving on the server is the
    // same philosophy as local Saving: stateless, no session, minimal context.
    var serverSavingModel: String = ""   // quick/cheap model on the server
    var serverDeepModel: String = ""     // deep model on the server

    // The host/key Deep mode should use right now (server when enabled + configured).
    func deepHost() -> String { (useServer && !serverHost.isEmpty) ? serverHost : host }
    func deepKey() -> String { (useServer && !serverHost.isEmpty) ? serverKey : resolvedAPIKey() }

    var panelTools = PanelToolConfiguration()

    // User-made themes (color + transparency), editable in Settings.
    var customThemes: [CustomThemeData] = []

    // Templates the user saved, and ids of built-in templates they deleted.
    var savedTemplates: [SavedTemplate] = []
    var removedTemplates: [String] = []

    // Last-fetched provider model ids — cached so the in-panel model picker works
    // without re-fetching every time.
    var cachedModels: [String] = []

    var theme: Theme { Theme.byName(themeName, opalShade: opalShade) }

    // MARK: - Persistence

    static var hermesDir: String {
        (NSHomeDirectory() as NSString).appendingPathComponent(".hermes")
    }
    private static var fileURL: URL {
        URL(fileURLWithPath: hermesDir).appendingPathComponent("hermes-bar.json")
    }

    private enum CodingKeys: String, CodingKey {
        case showPanelHeader, showPanelCards
        case language, themeName, opalShade, hotKey, newWindowHotKey, closeHotKey, layoutName, iconStyle, thinkingStyle, serverManagedSessions
        case thinkingSpeed, thinkingIntensity, appearanceMode, showSuggestions
        case directHost, savingModel, savingVisionModel, deepModel, directKey, searchApiKey
        case host, apiKey, captureFullScreen, hideFromCapture, panelTools, customThemes, cachedModels
        case savedTemplates, removedTemplates, serverHost, serverKey, useServer
        case serverSavingModel, serverDeepModel
        case quickbarStartW, quickbarStartH, avatarUserPath, avatarAssistantPath, avatarSize, showAvatars
    }

    private enum LegacyKeys: String, CodingKey { case hiddenIcons }

    init() {}

    // Decode key-by-key so older config files (missing the newer fields) still
    // load — a missing key falls back to its default instead of wiping settings.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        language = try c.decodeIfPresent(AppLanguage.self, forKey: .language) ?? .arabic
        themeName = try c.decodeIfPresent(String.self, forKey: .themeName) ?? Theme.defaultTheme.name
        opalShade = try c.decodeIfPresent(String.self, forKey: .opalShade).flatMap(OpalShade.init(rawValue:)) ?? .rose
        showPanelHeader = try c.decodeIfPresent(Bool.self, forKey: .showPanelHeader) ?? false
        showPanelCards = try c.decodeIfPresent(Bool.self, forKey: .showPanelCards) ?? false
        hotKey = try c.decodeIfPresent(HotKeyCombo.self, forKey: .hotKey) ?? .default
        newWindowHotKey = try c.decodeIfPresent(HotKeyCombo.self, forKey: .newWindowHotKey)
            ?? HotKeyCombo(keyCode: UInt32(kVK_ANSI_N), cmd: true, shift: true, option: false, control: false)
        closeHotKey = try c.decodeIfPresent(HotKeyCombo.self, forKey: .closeHotKey)
            ?? HotKeyCombo(keyCode: UInt32(kVK_ANSI_W), cmd: true, shift: false, option: true, control: false)
        layoutName = try c.decodeIfPresent(String.self, forKey: .layoutName) ?? "classic"
        iconStyle = try c.decodeIfPresent(String.self, forKey: .iconStyle) ?? "winged"
        thinkingStyle = try c.decodeIfPresent(String.self, forKey: .thinkingStyle) ?? "topWash"
        thinkingSpeed = try c.decodeIfPresent(Double.self, forKey: .thinkingSpeed) ?? 1.0
        thinkingIntensity = try c.decodeIfPresent(Double.self, forKey: .thinkingIntensity) ?? 0.6
        appearanceMode = try c.decodeIfPresent(String.self, forKey: .appearanceMode) ?? "system"
        showSuggestions = try c.decodeIfPresent(Bool.self, forKey: .showSuggestions) ?? true
        serverManagedSessions = try c.decodeIfPresent(Bool.self, forKey: .serverManagedSessions) ?? true
        directHost = try c.decodeIfPresent(String.self, forKey: .directHost) ?? "https://api.groq.com/openai/v1"
        savingModel = try c.decodeIfPresent(String.self, forKey: .savingModel) ?? "llama-3.3-70b-versatile"
        savingVisionModel = try c.decodeIfPresent(String.self, forKey: .savingVisionModel) ?? ""
        deepModel = try c.decodeIfPresent(String.self, forKey: .deepModel) ?? ""
        directKey = try c.decodeIfPresent(String.self, forKey: .directKey) ?? ""
        searchApiKey = try c.decodeIfPresent(String.self, forKey: .searchApiKey) ?? ""
        host = try c.decodeIfPresent(String.self, forKey: .host) ?? "http://localhost:8642"
        apiKey = try c.decodeIfPresent(String.self, forKey: .apiKey) ?? ""
        captureFullScreen = try c.decodeIfPresent(Bool.self, forKey: .captureFullScreen) ?? true
        hideFromCapture = try c.decodeIfPresent(Bool.self, forKey: .hideFromCapture) ?? true
        if let tools = try c.decodeIfPresent(PanelToolConfiguration.self, forKey: .panelTools) {
            panelTools = tools
        } else {
            let legacy = try decoder.container(keyedBy: LegacyKeys.self)
            panelTools = PanelToolConfiguration(legacyHidden: try legacy.decodeIfPresent([String].self, forKey: .hiddenIcons) ?? [])
        }
        customThemes = try c.decodeIfPresent([CustomThemeData].self, forKey: .customThemes) ?? []
        cachedModels = try c.decodeIfPresent([String].self, forKey: .cachedModels) ?? []
        savedTemplates = try c.decodeIfPresent([SavedTemplate].self, forKey: .savedTemplates) ?? []
        removedTemplates = try c.decodeIfPresent([String].self, forKey: .removedTemplates) ?? []
        serverHost = try c.decodeIfPresent(String.self, forKey: .serverHost) ?? ""
        serverKey = try c.decodeIfPresent(String.self, forKey: .serverKey) ?? ""
        useServer = try c.decodeIfPresent(Bool.self, forKey: .useServer) ?? false
        serverSavingModel = try c.decodeIfPresent(String.self, forKey: .serverSavingModel) ?? ""
        serverDeepModel = try c.decodeIfPresent(String.self, forKey: .serverDeepModel) ?? ""
        quickbarStartW = try c.decodeIfPresent(Double.self, forKey: .quickbarStartW) ?? 560
        quickbarStartH = try c.decodeIfPresent(Double.self, forKey: .quickbarStartH) ?? 66
        avatarUserPath = try c.decodeIfPresent(String.self, forKey: .avatarUserPath) ?? ""
        avatarAssistantPath = try c.decodeIfPresent(String.self, forKey: .avatarAssistantPath) ?? ""
        avatarSize = try c.decodeIfPresent(Double.self, forKey: .avatarSize) ?? 30
        showAvatars = try c.decodeIfPresent(Bool.self, forKey: .showAvatars) ?? true
    }

    static func load() -> Settings {
        guard let data = try? Data(contentsOf: fileURL),
              let s = try? JSONDecoder().decode(Settings.self, from: data)
        else { return Settings() }
        return s
    }

    func save() {
        try? FileManager.default.createDirectory(
            atPath: Settings.hermesDir, withIntermediateDirectories: true)
        if let data = try? JSONEncoder().encode(self) {
            try? data.write(to: Settings.fileURL)
        }
        NotificationCenter.default.post(name: Settings.didChangeNotification, object: nil)
    }

    // Resolve the API key: explicit setting wins, else read ~/.hermes/.env,
    // else fall back to Hermes' documented local-dev default.
    func resolvedAPIKey() -> String {
        if !apiKey.isEmpty { return apiKey }
        return envValue(forKeys: ["API_SERVER_KEY"]) ?? "change-me-local-dev"
    }

    // The key for Saving (direct) mode: explicit setting wins, else ~/.hermes/.env.
    func resolvedDirectKey() -> String {
        if !directKey.isEmpty { return directKey }
        return envValue(forKeys: ["GROQ_API_KEY", "OPENCODE_API_KEY", "OPENROUTER_API_KEY", "OPENROUTER_KEY"]) ?? ""
    }

    private func envValue(forKeys keys: [String]) -> String? {
        let envPath = (Settings.hermesDir as NSString).appendingPathComponent(".env")
        guard let text = try? String(contentsOfFile: envPath, encoding: .utf8) else { return nil }
        for raw in text.split(separator: "\n") {
            let line = raw.trimmingCharacters(in: .whitespaces)
            for key in keys where line.hasPrefix(key + "=") {
                return String(line.dropFirst(key.count + 1))
                    .trimmingCharacters(in: CharacterSet(charactersIn: "\"' "))
            }
        }
        return nil
    }
}
