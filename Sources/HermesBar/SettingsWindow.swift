import AppKit
import SwiftUI
import UniformTypeIdentifiers

final class SettingsWindowController: NSWindowController {
    convenience init() {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 790, height: 700),
            styleMask: [.titled, .closable, .resizable],
            backing: .buffered, defer: false)
        window.title = "Hermes Bar"
        window.contentMinSize = NSSize(width: 690, height: 520)
        window.center()
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: SettingsView())
        self.init(window: window)
    }
}

// Captures the next keypress and reports it as a HotKeyCombo.
final class HotKeyRecorder: ObservableObject {
    @Published var isRecording = false
    private var monitor: Any?
    var onCapture: ((HotKeyCombo) -> Void)?

    func start() {
        guard !isRecording else { return }
        isRecording = true
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self = self else { return event }
            let flags = event.modifierFlags
            let combo = HotKeyCombo(
                keyCode: UInt32(event.keyCode),
                cmd: flags.contains(.command),
                shift: flags.contains(.shift),
                option: flags.contains(.option),
                control: flags.contains(.control))
            self.onCapture?(combo)
            self.stop()
            return nil   // swallow the event while recording
        }
    }

    func stop() {
        isRecording = false
        if let m = monitor { NSEvent.removeMonitor(m); monitor = nil }
    }
}

final class SettingsModel: ObservableObject {
    @Published var language: AppLanguage { didSet { commit(\.language, language) } }
    @Published var themeName: String { didSet { commit(\.themeName, themeName) } }
    @Published var showPanelHeader: Bool { didSet { commit(\.showPanelHeader, showPanelHeader) } }
    @Published var showPanelCards: Bool { didSet { commit(\.showPanelCards, showPanelCards) } }
    @Published var opalShade: OpalShade { didSet { commit(\.opalShade, opalShade) } }
    @Published var host: String { didSet { commit(\.host, host) } }
    @Published var hotKey: HotKeyCombo { didSet { commit(\.hotKey, hotKey) } }
    @Published var newWindowHotKey: HotKeyCombo { didSet { commit(\.newWindowHotKey, newWindowHotKey) } }
    @Published var closeHotKey: HotKeyCombo { didSet { commit(\.closeHotKey, closeHotKey) } }
    @Published var layoutName: String { didSet { commit(\.layoutName, layoutName) } }
    @Published var iconStyle: String { didSet { commit(\.iconStyle, iconStyle) } }
    @Published var thinkingStyle: String { didSet { commit(\.thinkingStyle, thinkingStyle) } }
    @Published var thinkingSpeed: Double { didSet { commit(\.thinkingSpeed, thinkingSpeed) } }
    @Published var thinkingIntensity: Double { didSet { commit(\.thinkingIntensity, thinkingIntensity) } }
    @Published var appearanceMode: String { didSet { commit(\.appearanceMode, appearanceMode) } }
    @Published var showSuggestions: Bool { didSet { commit(\.showSuggestions, showSuggestions) } }
    @Published var serverManagedSessions: Bool { didSet { commit(\.serverManagedSessions, serverManagedSessions) } }
    @Published var serverHost: String { didSet { commit(\.serverHost, serverHost) } }
    @Published var serverKey: String { didSet { commit(\.serverKey, serverKey) } }
    @Published var useServer: Bool { didSet { commit(\.useServer, useServer) } }
    @Published var serverSavingModel: String { didSet { commit(\.serverSavingModel, serverSavingModel) } }
    @Published var serverDeepModel: String { didSet { commit(\.serverDeepModel, serverDeepModel) } }
    @Published var directHost: String { didSet { commit(\.directHost, directHost) } }
    @Published var savingModel: String { didSet { commit(\.savingModel, savingModel) } }
    @Published var savingVisionModel: String { didSet { commit(\.savingVisionModel, savingVisionModel) } }
    @Published var hideFromCapture: Bool { didSet { commit(\.hideFromCapture, hideFromCapture) } }
    @Published var deepModel: String { didSet { commit(\.deepModel, deepModel) } }
    @Published var directKey: String { didSet { commit(\.directKey, directKey) } }
    @Published var searchApiKey: String { didSet { commit(\.searchApiKey, searchApiKey) } }
    @Published var panelTools: PanelToolConfiguration { didSet { commit(\.panelTools, panelTools) } }
    @Published var quickbarStartW: Double { didSet { commit(\.quickbarStartW, quickbarStartW) } }
    @Published var quickbarStartH: Double { didSet { commit(\.quickbarStartH, quickbarStartH) } }
    @Published var avatarUserPath: String { didSet { commit(\.avatarUserPath, avatarUserPath) } }
    @Published var avatarAssistantPath: String { didSet { commit(\.avatarAssistantPath, avatarAssistantPath) } }
    @Published var avatarSize: Double { didSet { commit(\.avatarSize, avatarSize) } }
    @Published var showAvatars: Bool { didSet { commit(\.showAvatars, showAvatars) } }
    @Published var customThemes: [CustomThemeData] { didSet { commit(\.customThemes, customThemes) } }
    @Published var savedTemplates: [SavedTemplate] { didSet { commit(\.savedTemplates, savedTemplates) } }
    @Published var removedTemplates: [String] { didSet { commit(\.removedTemplates, removedTemplates) } }

    init() {
        let s = Settings.shared
        language = s.language
        themeName = s.themeName
        opalShade = s.opalShade
        showPanelHeader = s.showPanelHeader
        showPanelCards = s.showPanelCards
        host = s.host
        hotKey = s.hotKey
        newWindowHotKey = s.newWindowHotKey
        closeHotKey = s.closeHotKey
        layoutName = s.layoutName
        iconStyle = s.iconStyle
        thinkingStyle = s.thinkingStyle
        thinkingSpeed = s.thinkingSpeed
        thinkingIntensity = s.thinkingIntensity
        appearanceMode = s.appearanceMode
        showSuggestions = s.showSuggestions
        serverManagedSessions = s.serverManagedSessions
        serverHost = s.serverHost
        serverKey = s.serverKey
        useServer = s.useServer
        serverSavingModel = s.serverSavingModel
        serverDeepModel = s.serverDeepModel
        directHost = s.directHost
        savingModel = s.savingModel
        savingVisionModel = s.savingVisionModel
        hideFromCapture = s.hideFromCapture
        deepModel = s.deepModel
        directKey = s.directKey
        searchApiKey = s.searchApiKey
        panelTools = s.panelTools
        quickbarStartW = s.quickbarStartW
        quickbarStartH = s.quickbarStartH
        avatarUserPath = s.avatarUserPath
        avatarAssistantPath = s.avatarAssistantPath
        avatarSize = s.avatarSize
        showAvatars = s.showAvatars
        customThemes = s.customThemes
        savedTemplates = s.savedTemplates
        removedTemplates = s.removedTemplates
    }

    private func commit<Value>(_ key: ReferenceWritableKeyPath<Settings, Value>, _ value: Value) {
        let settings = Settings.shared
        settings[keyPath: key] = value
        settings.save()
    }
}

struct SettingsView: View {
    @StateObject private var model = SettingsModel()
    @StateObject private var recorder = HotKeyRecorder()
    @State private var hasCustomIcon = HermesIcon.hasCustomImage()
    @State private var iconPreview: NSImage? = HermesIcon.loadCustomPreview()
    @State private var modelList: [String] = []
    @State private var fetchingModels = false
    @State private var draft = CustomThemeData()   // theme being designed

    private enum Section: String, CaseIterable, Identifiable {
        case general, appearance, tools, shortcuts, connection, models

        var id: Self { self }
        var symbol: String {
            switch self {
            case .general: return "gearshape"
            case .appearance: return "paintpalette"
            case .tools: return "slider.horizontal.3"
            case .shortcuts: return "keyboard"
            case .connection: return "link"
            case .models: return "cpu"
            }
        }

        func title(ar: Bool) -> String {
            switch self {
            case .general: return ar ? "عام" : "General"
            case .appearance: return ar ? "المظهر" : "Appearance"
            case .tools: return ar ? "الأدوات" : "Tools"
            case .shortcuts: return ar ? "الاختصارات" : "Shortcuts"
            case .connection: return ar ? "الاتصال" : "Connection"
            case .models: return ar ? "المزوّد والموديلات" : "Provider & Models"
            }
        }
    }

    @State private var section: Section = .general
    private var ar: Bool { model.language == .arabic }

    private var selectedTheme: Theme {
        if model.themeName == Theme.opalName { return model.opalShade.theme }
        return model.customThemes.first(where: { $0.themeName == model.themeName })?.toTheme()
            ?? Theme.all.first(where: { $0.name == model.themeName })
            ?? Theme.defaultTheme
    }

    private func fetchModels() {
        fetchingModels = true
        HermesClient.shared.fetchModels(host: model.directHost, apiKey: Settings.shared.resolvedDirectKey()) { ids in
            modelList = ids
            fetchingModels = false
            // Cache for the in-panel model picker.
            Settings.shared.cachedModels = ids
            Settings.shared.save()
        }
    }

    // A text field + a dropdown of fetched models that fills it. Type first letters
    // in the field to FILTER the dropdown (handy with 300+ models).
    @ViewBuilder private func modelField(_ binding: Binding<String>, placeholder: String) -> some View {
        let q = binding.wrappedValue.lowercased()
        let matches = q.isEmpty ? modelList : modelList.filter { $0.lowercased().contains(q) }
        let shown = Array(matches.prefix(60))
        HStack(spacing: 6) {
            TextField(placeholder, text: binding)
                .textFieldStyle(.roundedBorder)
                .frame(width: 185)
                .help(ar ? "اكتب أول حروف الموديل لتصفية القائمة" : "Type the first letters to filter the list")
            Menu {
                if modelList.isEmpty {
                    Text(ar ? "اضغط \"اجلب الموديلات\"" : "Tap \"Fetch models\"")
                } else if shown.isEmpty {
                    Text(ar ? "لا مطابقات" : "No matches")
                } else {
                    ForEach(shown, id: \.self) { m in
                        Button(m) { binding.wrappedValue = m }
                    }
                    if matches.count > shown.count {
                        Text(ar ? "…اكتب أكثر للتصفية" : "…type more to narrow")
                    }
                }
            } label: {
                Image(systemName: "chevron.down.circle")
            }
            .frame(width: 28)
        }
    }

    var body: some View {
        HStack(spacing: 0) {
            sidebar
            Divider()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(section.title(ar: ar))
                        .font(.system(size: 26, weight: .semibold))
                        .accessibilityAddTraits(.isHeader)
                    sectionContent
                }
                .frame(maxWidth: 670, alignment: .leading)
                .padding(24)
                .frame(maxWidth: .infinity, alignment: .topLeading)
            }
            .id(section)
        }
        .frame(minWidth: 690, minHeight: 520)
        .preferredColorScheme(model.appearanceMode == "dark" ? .dark : (model.appearanceMode == "light" ? .light : nil))
        .environment(\.layoutDirection, ar ? .rightToLeft : .leftToRight)
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 5) {
            Label("Hermes Bar", systemImage: "sparkles")
                .font(.system(size: 15, weight: .semibold))
                .padding(.horizontal, 10)
                .padding(.bottom, 15)

            ForEach(Section.allCases) { item in
                Button {
                    if section != item { recorder.stop() }
                    section = item
                } label: {
                    Label(item.title(ar: ar), systemImage: item.symbol)
                        .font(.system(size: 13, weight: section == item ? .semibold : .regular))
                        .foregroundStyle(section == item ? Color.primary : Color.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 9)
                        .background {
                            if section == item {
                                RoundedRectangle(cornerRadius: 8).fill(Color.primary.opacity(0.10))
                            }
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(section == item ? .isSelected : [])
            }
            Spacer()
        }
        .padding(14)
        .frame(width: 190)
        .frame(maxHeight: .infinity, alignment: .topLeading)
        .background(.regularMaterial)
    }

    @ViewBuilder private var sectionContent: some View {
        switch section {
        case .general: generalSection
        case .appearance: appearanceSection
        case .tools: toolsSection
        case .shortcuts: shortcutsSection
        case .connection: connectionSection
        case .models: modelsSection
        }
    }

    private var generalSection: some View {
        card {
        row(ar ? "اللغة" : "Language") {
            Picker("", selection: $model.language) {
                Text("العربية").tag(AppLanguage.arabic)
                Text("English").tag(AppLanguage.english)
            }
            .labelsHidden().pickerStyle(.segmented).frame(width: 180)
        }
        row(ar ? "المظهر" : "Appearance") {
            Picker("", selection: $model.appearanceMode) {
                Text(ar ? "حسب النظام" : "System").tag("system")
                Text(ar ? "مظلم" : "Dark").tag("dark")
                Text(ar ? "مضيء" : "Light").tag("light")
            }
            .labelsHidden().pickerStyle(.segmented).frame(width: 220)
        }
        row(ar ? "اقتراحات المتابعة" : "Follow-up suggestions") {
            Toggle("", isOn: $model.showSuggestions).labelsHidden().toggleStyle(.switch)
                .help(ar ? "يعرض زر الاقتراحات. يُرسل طلب للموديل عند الضغط فقط."
                         : "Shows a button that calls the model only when clicked.")
        }
        }
    }

    private var appearanceSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            themePreview
            if model.themeName == Theme.opalName { opalShadePicker }
            card {
            row(ar ? "الثيم" : "Theme") {
                Picker("", selection: $model.themeName) {
                    ForEach(Theme.selectable) { theme in Text(theme.label).tag(theme.name) }
                }
                .labelsHidden().frame(width: 220)
            }
            row(ar ? "التخطيط" : "Layout") {
                Picker("", selection: $model.layoutName) {
                    ForEach(PanelLayout.allCases, id: \.rawValue) { l in Text(layoutLabel(l)).tag(l.rawValue) }
                }
                .labelsHidden().frame(width: 220)
            }
            if selectedTheme.panelGlass != nil &&
                (model.layoutName == PanelLayout.chat.rawValue || model.layoutName == PanelLayout.classic.rawValue) {
                Toggle(ar ? "إظهار عنوان النافذة" : "Show window header", isOn: $model.showPanelHeader)
                Toggle(ar ? "إظهار إطارات الردود والكتابة" : "Frame conversation and composer", isOn: $model.showPanelCards)
            }
            if model.layoutName == PanelLayout.quickBar.rawValue {
                row(ar ? "مقاس الشريط" : "Bar size") {
                    HStack {
                        Text(ar ? "العرض" : "W").font(.system(size: 11)).foregroundColor(.secondary)
                        Slider(value: $model.quickbarStartW, in: 380...900, step: 10).frame(width: 90)
                        Text(ar ? "الارتفاع" : "H").font(.system(size: 11)).foregroundColor(.secondary)
                        Slider(value: $model.quickbarStartH, in: 56...120, step: 2).frame(width: 70)
                    }
                }
            }
            row(ar ? "الأفاتار" : "Avatars") {
                HStack(spacing: 8) {
                    Toggle("", isOn: $model.showAvatars).labelsHidden()
                    avatarPickerButton(user: true)
                    avatarPickerButton(user: false)
                }
            }
            if model.showAvatars {
                row(ar ? "حجم الأفاتار" : "Avatar size") {
                    Slider(value: $model.avatarSize, in: 22...44, step: 1).frame(width: 160)
                }
            }
            row(ar ? "الأيقونة" : "Menu-bar icon") {
                Picker("", selection: $model.iconStyle) {
                    ForEach(IconStyle.allCases, id: \.rawValue) { i in Text(iconLabel(i)).tag(i.rawValue) }
                }
                .labelsHidden().frame(width: 220).disabled(hasCustomIcon)
            }
            row(ar ? "أنميشن التفكير" : "Thinking animation") {
                Picker("", selection: $model.thinkingStyle) {
                    ForEach(ThinkingStyle.allCases, id: \.rawValue) { s in
                        Text(ar ? s.labelAr : s.labelEn).tag(s.rawValue)
                    }
                }
                .labelsHidden().frame(width: 220)
            }
            VStack(alignment: .leading, spacing: 8) {
                row(ar ? "سرعة الأضواء" : "Light speed") {
                    HStack(spacing: 8) {
                        Slider(value: $model.thinkingSpeed, in: 0.3...2.0).frame(width: 170)
                        Text(String(format: "%.1f×", model.thinkingSpeed)).font(.system(size: 11, design: .monospaced)).frame(width: 40)
                    }
                }
                row(ar ? "شدّة الأضواء" : "Light intensity") {
                    HStack(spacing: 8) {
                        Slider(value: $model.thinkingIntensity, in: 0.1...1.0).frame(width: 170)
                        Text(String(format: "%.0f%%", model.thinkingIntensity * 100)).font(.system(size: 11, design: .monospaced)).frame(width: 40)
                    }
                }
            }
            row(ar ? "صورة مخصّصة" : "Custom image") { customImageControls }

            Divider().opacity(0.4)
            templatesSection
            Divider().opacity(0.4)
            themeCustomizer
            }
        }
    }

    private var shortcutsSection: some View {
        card {
        hotkeyRow(ar ? "إظهار/إخفاء" : "Show/Hide", model.hotKey.displayString) { model.hotKey = $0 }
        hotkeyRow(ar ? "محادثة جديدة" : "New conversation", model.newWindowHotKey.displayString) { model.newWindowHotKey = $0 }
        hotkeyRow(ar ? "إغلاق المحادثة" : "Close conversation", model.closeHotKey.displayString,
                  help: ar ? "يغلق النافذة المحدّدة نهائياً" : "Destroys the focused window for good") { model.closeHotKey = $0 }
        }
    }

    private var connectionSection: some View {
        card {
        row(ar ? "عنوان هيرميس" : "Hermes host") {
            TextField("http://localhost:8642", text: $model.host).textFieldStyle(.roundedBorder).frame(width: 220)
        }
        row(ar ? "جلسات مشتركة" : "Shared sessions") {
            Toggle("", isOn: $model.serverManagedSessions).labelsHidden().toggleStyle(.switch)
                .help(ar ? "يخلي محادثات النافذة جلسات هيرميس حقيقية تكمّلها في الديسكتوب."
                         : "Make panel chats real Hermes sessions you can continue in Desktop.")
        }
        Divider().opacity(0.4)
        row(ar ? "سيرفر هيرميس" : "Server Hermes") {
            TextField("https://api.rayans.dev", text: $model.serverHost)
                .textFieldStyle(.roundedBorder).frame(width: 220)
                .help(ar ? "رابط الـAPI Server على سيرفرك (الوضع العميق يستخدمه عند التبديل)."
                         : "Your server's API-Server URL (Deep mode uses it when switched).")
        }
        row(ar ? "مفتاح السيرفر" : "Server key") {
            SecureField("API_SERVER_KEY", text: $model.serverKey)
                .textFieldStyle(.roundedBorder).frame(width: 220)
        }
        row(ar ? "موديل توفير السيرفر" : "Server saving model") {
            TextField(ar ? "فارغ = الافتراضي" : "empty = default", text: $model.serverSavingModel)
                .textFieldStyle(.roundedBorder).frame(width: 220)
                .help(ar ? "الموديل السريع على السيرفر لوضع التوفير — فارغ يعني hermes-agent الافتراضي."
                         : "Quick model on the server for Saving mode — empty means the default hermes-agent.")
        }
        row(ar ? "موديل عمق السيرفر" : "Server deep model") {
            TextField(ar ? "فارغ = الافتراضي" : "empty = default", text: $model.serverDeepModel)
                .textFieldStyle(.roundedBorder).frame(width: 220)
                .help(ar ? "موديل الوضع العميق على السيرفر — فارغ يعني hermes-agent الافتراضي."
                         : "Deep-mode model on the server — empty means the default hermes-agent.")
        }
        row(ar ? "استخدم السيرفر" : "Use server") {
            Toggle("", isOn: $model.useServer).labelsHidden().toggleStyle(.switch)
                .disabled(model.serverHost.isEmpty)
                .help(ar ? "بدّل الوضع العميق بين المحلي والسيرفر (نفسه أيقونة «محلي/سيرفر» في اللوحة)."
                         : "Switch Deep mode between local and server (same as the Local/Server panel icon).")
        }
        }
    }

    private var modelsSection: some View {
        card {
        row(ar ? "مزوّد التوفير" : "Direct provider") {
            TextField("https://opencode.ai/zen/go/v1", text: $model.directHost)
                .textFieldStyle(.roundedBorder).frame(width: 220)
        }
        row(ar ? "مفتاح المزوّد" : "Provider key") {
            SecureField(ar ? "فاضي = من ~/.hermes/.env" : "empty = ~/.hermes/.env", text: $model.directKey)
                .textFieldStyle(.roundedBorder).frame(width: 220)
        }
        row(ar ? "الموديلات" : "Models") {
            Button(fetchingModels ? (ar ? "يجلب…" : "Fetching…") : (ar ? "اجلب الموديلات" : "Fetch models")) { fetchModels() }
                .disabled(fetchingModels)
            if !modelList.isEmpty {
                Text(ar ? "\(modelList.count) موديل" : "\(modelList.count) models").font(.system(size: 11)).foregroundColor(.secondary)
            }
        }
        row(ar ? "موديل التوفير (نصّي)" : "Saving model (text)") { modelField($model.savingModel, placeholder: "deepseek-v4-flash") }
        row(ar ? "موديل الرؤية" : "Vision model") {
            modelField($model.savingVisionModel, placeholder: ar ? "فاضي = نفس النصّي" : "empty = same as text")
        }
        row(ar ? "إخفاء اللوحة من التصوير" : "Hide panel from capture") {
            Toggle("", isOn: $model.hideFromCapture).labelsHidden().toggleStyle(.switch)
                .help(ar ? "تختفي نافذة اللوحة من لقطات الشاشة والتسجيل ومشاركة الشاشة — تشوفها إنت فقط. تبقى اللقطة اللي ترسلها لهيرميس نظيفة بدون اللوحة."
                         : "The panel vanishes from screenshots, recording, and screen-share — only you see it. Keeps the shot sent to Hermes clean of the panel.")
        }
        row(ar ? "موديل العميق" : "Deep model") {
            TextField(ar ? "فاضي = افتراضي هيرميس" : "empty = Hermes default", text: $model.deepModel).textFieldStyle(.roundedBorder).frame(width: 220)
        }
        row(ar ? "مفتاح البحث (Tavily)" : "Search key (Tavily)") {
            SecureField(ar ? "فاضي = بحث معطّل" : "empty = no search", text: $model.searchApiKey).textFieldStyle(.roundedBorder).frame(width: 220)
        }
        }
    }

    private var opalShadePicker: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text(ar ? "درجات الألوان اللؤلؤية" : "Opal color shades")
                .font(.system(size: 13, weight: .semibold))
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 75), spacing: 8)], spacing: 10) {
                ForEach(OpalShade.allCases) { shade in
                    let selected = shade == model.opalShade
                    let title = shade.title(ar: ar)
                    Button { model.opalShade = shade } label: {
                        VStack(spacing: 5) {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(shade.swatch)
                                .frame(height: 33)
                                .overlay {
                                    RoundedRectangle(cornerRadius: 8)
                                        .strokeBorder(.white.opacity(0.31))
                                }
                                .overlay(alignment: .bottomTrailing) {
                                    if selected {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.system(size: 12, weight: .semibold))
                                            .foregroundStyle(.white)
                                            .background(.black.opacity(0.78), in: Circle())
                                            .padding(4)
                                    }
                                }
                            Text(title)
                                .font(.system(size: 11, weight: selected ? .semibold : .regular))
                                .lineLimit(1)
                        }
                        .padding(4)
                        .background(selected ? Color.primary.opacity(0.10) : .clear,
                                    in: RoundedRectangle(cornerRadius: 10))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(title)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
        }
    }

    private var themePreview: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(ar ? "معاينة اللوحة" : "Panel preview", systemImage: "sparkles")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(selectedTheme.accent)
            Text(ar ? "وش تحتاج مساعدة فيه؟" : "What can I help you with?")
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(selectedTheme.textPrimary)
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(selectedTheme.surface, in: RoundedRectangle(cornerRadius: 9))
        }
        .padding(17)
        .background { PanelThemeSurface(theme: selectedTheme, blendsBehindWindow: false) }
        .padding(12)
        .background {
            LinearGradient(colors: [Theme.hex(0x475E72), Theme.hex(0xA18E8C), Theme.hex(0x39384A)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .clipShape(RoundedRectangle(cornerRadius: 20))
        }
    }

    private var orderedTools: [String] {
        model.panelTools.orderedIDs(in: PanelIcon.all.map(\.id))
    }

    private var toolsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(ar ? "حدد مكان كل أداة. «إخفاء» يشيلها من اللوحة والمزيد، وتقدر ترجعها هنا."
                    : "Choose where each tool appears. Hidden tools can be restored here.")
                .foregroundStyle(.secondary)
            HStack {
                Button(ar ? "شريط مختصر" : "Compact toolbar") { useCompactToolbar() }
                Button(ar ? "استعادة الافتراضي" : "Restore defaults") { model.panelTools = PanelToolConfiguration() }
            }
            card {
                ForEach(orderedTools, id: \.self) { id in
                    if let icon = PanelIcon.all.first(where: { $0.id == id }) {
                        toolRow(icon)
                    }
                }
            }
        }
    }

    private func toolRow(_ icon: PanelIcon) -> some View {
        let title = icon.title(ar)
        return HStack(spacing: 8) {
            Image(systemName: icon.symbol).frame(width: 21).foregroundStyle(.secondary)
            Text(title)
            Spacer(minLength: 4)
            Picker(title, selection: Binding(
                get: { model.panelTools.placement(of: icon.id) },
                set: { model.panelTools.placements[icon.id] = $0 }
            )) {
                Text(ar ? "في الشريط" : "Toolbar").tag(PanelToolPlacement.toolbar)
                Text(ar ? "في المزيد" : "More").tag(PanelToolPlacement.more)
                Text(ar ? "مخفية" : "Hidden").tag(PanelToolPlacement.off)
            }
            .labelsHidden()
            .frame(width: 110)
            toolMoveButton(icon.id, offset: -1, title: ar ? "قدّم" : "Move up", symbol: "chevron.up")
            toolMoveButton(icon.id, offset: 1, title: ar ? "أخّر" : "Move down", symbol: "chevron.down")
        }
    }

    private func toolMoveButton(_ id: String, offset: Int, title: String, symbol: String) -> some View {
        let order = orderedTools
        let index = order.firstIndex(of: id)
        let destination = index.map { $0 + offset }
        let allowed = destination.map { order.indices.contains($0) } ?? false
        return Button {
            guard let index, let destination, allowed else { return }
            var reordered = order
            reordered.swapAt(index, destination)
            model.panelTools.order = reordered
        } label: {
            Image(systemName: symbol).frame(width: 14)
        }
        .disabled(!allowed)
        .help(title)
        .accessibilityLabel(title)
    }

    private func useCompactToolbar() {
        let essentials: Set<String> = ["newchat", "mode", "screen", "attach"]
        var tools = model.panelTools
        for id in orderedTools where tools.placement(of: id) != .off {
            tools.placements[id] = essentials.contains(id) ? .toolbar : .more
        }
        model.panelTools = tools
    }

    // MARK: - Section card + shared rows

    @ViewBuilder private func card<C: View>(@ViewBuilder _ content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            content()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.primary.opacity(0.045)))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Color.primary.opacity(0.08), lineWidth: 1))
    }

    @ViewBuilder private func hotkeyRow(_ title: String, _ display: String, help: String? = nil,
                                        _ set: @escaping (HotKeyCombo) -> Void) -> some View {
        row(title) {
            HStack(spacing: 10) {
                Text(display)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .background(RoundedRectangle(cornerRadius: 8).fill(Color.secondary.opacity(0.15)))
                Button(recorder.isRecording ? (ar ? "اضغط أي مفتاح…" : "Press keys…") : (ar ? "تسجيل" : "Record")) {
                    recorder.onCapture = set
                    recorder.start()
                }
                .disabled(recorder.isRecording)
                .help(help ?? "")
            }
        }
    }

    private var customImageControls: some View {
        HStack(spacing: 10) {
            if let p = iconPreview {
                previewChip(p, bg: .white, tint: .black)
                previewChip(p, bg: Color(white: 0.16), tint: .white)
            }
            Button(ar ? "اختر صورة…" : "Choose…") { chooseCustomIcon() }
            if hasCustomIcon {
                Button(ar ? "إزالة" : "Remove") {
                    HermesIcon.removeCustomImage()
                    hasCustomIcon = false
                    iconPreview = nil
                    NotificationCenter.default.post(name: Settings.didChangeNotification, object: nil)
                }
            }
        }
    }

    // MARK: - Templates (pick a base look, then tweak)

    private var templatesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(ar ? "قوالب جاهزة" : "Templates").font(.system(size: 12, weight: .semibold))
                Spacer()
                Button(ar ? "احفظ الحالي" : "Save current") { saveCurrentTemplate() }.font(.system(size: 11))
            }
            Text(ar ? "اضغط لتطبيق قالب، أو ✕ لحذف أي قالب (حتى الجاهزة)." : "Tap to apply, ✕ to delete any template (even built-ins).")
                .font(.system(size: 11)).foregroundColor(.secondary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(visibleBuiltinTemplates) { tpl in
                        templateChipDeletable(label: tpl.title(ar), themeName: tpl.themeName, layout: tpl.layout,
                                              swatch: tpl.swatch, accent: tpl.accent,
                                              apply: { applyTemplate(tpl.themeName, tpl.layout, tpl.hidden) },
                                              delete: { model.removedTemplates.append(tpl.id) })
                    }
                    ForEach(model.savedTemplates) { st in
                        let th = Theme.byName(st.themeName, opalShade: st.opalShade)
                        templateChipDeletable(label: st.label, themeName: st.themeName, layout: st.layout,
                                              swatch: th.background, accent: th.accent,
                                              apply: { applyTemplate(st.themeName, st.layout, st.hidden, tools: st.panelTools, shade: st.opalShade) },
                                              delete: { model.savedTemplates.removeAll { $0.id == st.id } })
                    }
                }
                .padding(.vertical, 2)
            }
            if !model.savedTemplates.isEmpty {
                Text(ar ? "قوالبي (عدّل الاسم)" : "My templates (rename)").font(.system(size: 11)).foregroundColor(.secondary)
                ForEach($model.savedTemplates) { $st in
                    HStack(spacing: 8) {
                        TextField(ar ? "اسم القالب" : "Template name", text: $st.label)
                            .textFieldStyle(.roundedBorder).frame(width: 180)
                        Spacer()
                        Button(ar ? "استخدم" : "Apply") { applyTemplate(st.themeName, st.layout, st.hidden, tools: st.panelTools, shade: st.opalShade) }.font(.system(size: 11))
                        Button { model.savedTemplates.removeAll { $0.id == st.id } } label: {
                            Image(systemName: "trash").foregroundColor(.red)
                        }.buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var visibleBuiltinTemplates: [DesignTemplate] {
        DesignTemplate.all.filter { !model.removedTemplates.contains($0.id) }
    }

    private func templateChipDeletable(label: String, themeName: String, layout: String,
                                       swatch: Color, accent: Color,
                                       apply: @escaping () -> Void, delete: @escaping () -> Void) -> some View {
        let selected = model.themeName == themeName && model.layoutName == layout
        return VStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(swatch)
                .frame(width: 84, height: 48)
                .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(accent, lineWidth: 2).opacity(0.9))
                .overlay(alignment: .bottomLeading) { Circle().fill(accent).frame(width: 12, height: 12).padding(6) }
                .overlay(alignment: .topTrailing) {
                    Button { delete() } label: {
                        Image(systemName: "xmark.circle.fill").font(.system(size: 14)).foregroundColor(.white.opacity(0.85))
                    }.buttonStyle(.plain).padding(3)
                }
                .contentShape(Rectangle())
                .onTapGesture { apply() }
            Text(label).font(.system(size: 11)).lineLimit(1)
        }
        .padding(6)
        .background(RoundedRectangle(cornerRadius: 10).fill(selected ? Color.accentColor.opacity(0.18) : Color.clear))
        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(selected ? Color.accentColor : Color.clear, lineWidth: 1.5))
    }

    private func applyTemplate(_ themeName: String, _ layout: String, _ hidden: [String],
                               tools: PanelToolConfiguration? = nil, shade: OpalShade? = nil) {
        if let shade { model.opalShade = shade }
        model.themeName = themeName
        model.layoutName = layout
        model.panelTools = tools ?? PanelToolConfiguration(legacyHidden: hidden)
    }

    private func saveCurrentTemplate() {
        let name = (ar ? "قالبي " : "My Template ") + "\(model.savedTemplates.count + 1)"
        model.savedTemplates.append(SavedTemplate(label: name, themeName: model.themeName,
                                                  layout: model.layoutName, hidden: [], panelTools: model.panelTools,
                                                  opalShade: model.themeName == Theme.opalName ? model.opalShade : nil))
    }

    // MARK: - Theme customizer (colours + transparency → save as a theme)

    private var themeCustomizer: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(ar ? "صمّم ثيمك" : "Design a theme").font(.system(size: 12, weight: .semibold))
            HStack(spacing: 10) {
                TextField(ar ? "اسم الثيم" : "Theme name", text: $draft.label).textFieldStyle(.roundedBorder).frame(width: 150)
            }
            HStack(spacing: 18) {
                colorField(ar ? "الخلفية" : "Background", r: $draft.bgR, g: $draft.bgG, b: $draft.bgB)
                colorField(ar ? "التمييز" : "Accent", r: $draft.accentR, g: $draft.accentG, b: $draft.accentB)
            }
            Toggle(ar ? "زجاجي (شفاف)" : "Glass (translucent)", isOn: $draft.glass).toggleStyle(.switch)
            if draft.glass {
                HStack(spacing: 8) {
                    Text(ar ? "الشفافية" : "Transparency").font(.system(size: 11)).frame(width: 70, alignment: .leading)
                    Slider(value: $draft.opacity, in: 0.0...0.85)
                    Text(String(format: "%.0f%%", (1 - draft.opacity) * 100)).font(.system(size: 11, design: .monospaced)).frame(width: 42)
                }
            }
            HStack {
                Button(ar ? "احفظ كثيم جديد" : "Save as theme") { saveDraftTheme() }
                    .buttonStyle(.borderedProminent)
                Spacer()
            }
            if !model.customThemes.isEmpty {
                Divider().opacity(0.4)
                Text(ar ? "ثيماتي" : "My themes").font(.system(size: 11)).foregroundColor(.secondary)
                ForEach(model.customThemes) { ct in
                    HStack(spacing: 8) {
                        Circle().fill(ct.backgroundColor).frame(width: 14, height: 14)
                            .overlay(Circle().strokeBorder(Color.secondary.opacity(0.35)))
                        Circle().fill(ct.accentColor).frame(width: 14, height: 14)
                        Text(ct.label).font(.system(size: 12)).lineLimit(1)
                        Spacer()
                        Button(ar ? "استخدم" : "Apply") { model.themeName = ct.themeName }
                            .font(.system(size: 11))
                        Button { deleteTheme(ct) } label: { Image(systemName: "trash").foregroundColor(.red) }
                            .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func colorField(_ label: String, r: Binding<Double>, g: Binding<Double>, b: Binding<Double>) -> some View {
        HStack(spacing: 6) {
            ColorPicker("", selection: colorBinding(r: r, g: g, b: b), supportsOpacity: false).labelsHidden()
            Text(label).font(.system(size: 11))
        }
    }

    private func colorBinding(r: Binding<Double>, g: Binding<Double>, b: Binding<Double>) -> Binding<Color> {
        Binding(
            get: { Color(red: r.wrappedValue, green: g.wrappedValue, blue: b.wrappedValue) },
            set: { newColor in
                let ns = NSColor(newColor).usingColorSpace(.sRGB) ?? NSColor(newColor)
                r.wrappedValue = Double(ns.redComponent)
                g.wrappedValue = Double(ns.greenComponent)
                b.wrappedValue = Double(ns.blueComponent)
            }
        )
    }

    private func saveDraftTheme() {
        var t = draft
        t.id = UUID()
        if t.label.trimmingCharacters(in: .whitespaces).isEmpty { t.label = ar ? "ثيم مخصّص" : "Custom Theme" }
        model.customThemes.append(t)
        model.themeName = t.themeName            // apply the new theme immediately
        draft = CustomThemeData()                // reset the designer
    }

    private func deleteTheme(_ ct: CustomThemeData) {
        model.customThemes.removeAll { $0.id == ct.id }
        if model.themeName == ct.themeName { model.themeName = Theme.defaultTheme.name }
    }

    private func previewChip(_ img: NSImage, bg: Color, tint: Color) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 5).fill(bg)
            Image(nsImage: img)
                .resizable()
                .renderingMode(.template)
                .interpolation(.high)
                .frame(width: 18, height: 18)
                .foregroundColor(tint)
        }
        .frame(width: 26, height: 26)
        .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(Color.secondary.opacity(0.3)))
    }

    private func chooseCustomIcon() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.allowedContentTypes = [.image]
        panel.begin { resp in
            if resp == .OK, let url = panel.url, HermesIcon.installCustomImage(from: url) {
                hasCustomIcon = true
                iconPreview = HermesIcon.loadCustomPreview()
                NotificationCenter.default.post(name: Settings.didChangeNotification, object: nil)
            }
        }
    }

    private func layoutLabel(_ l: PanelLayout) -> String {
        switch l {
        case .classic: return ar ? "كلاسيكي" : "Classic"
        case .chat:    return ar ? "محادثة" : "Chat"
        case .rail:    return ar ? "شريط جانبي" : "Rail"
        case .minimal: return ar ? "تركيز" : "Minimal"
        case .aurora:  return ar ? "لوحة الشفق" : "Aurora Canvas"
        case .commandDeck: return ar ? "لوحة القيادة" : "Command Deck"
        case .palette: return ar ? "لوحة الأوامر" : "Command Palette"
        case .aiChat:  return ar ? "دردشة AI" : "AI Chat"
        case .quickBar: return ar ? "الشريط السريع" : "QuickBar"
        }
    }

    // Pick an avatar image (user or assistant). Stores the absolute path in Settings;
    // right-click clears it.
    private func avatarPickerButton(user: Bool) -> some View {
        let path = user ? model.avatarUserPath : model.avatarAssistantPath
        return Menu {
            Button(ar ? "اختر صورة…" : "Choose image…") {
                let p = NSOpenPanel()
                p.canChooseFiles = true
                p.allowedContentTypes = [.image]
                p.begin { resp in
                    if resp == .OK, let url = p.url {
                        if user { model.avatarUserPath = url.path } else { model.avatarAssistantPath = url.path }
                    }
                }
            }
            if !path.isEmpty {
                Button(ar ? "إزالة الصورة" : "Remove image") {
                    if user { model.avatarUserPath = "" } else { model.avatarAssistantPath = "" }
                }
            }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: user ? "person.crop.circle" : "sparkles")
                Text(user ? (ar ? "صورتي" : "Me") : (ar ? "هيرميس" : "Hermes"))
                    .font(.system(size: 11))
            }
        }
        .menuStyle(.borderlessButton).fixedSize()
    }

    private func iconLabel(_ i: IconStyle) -> String {
        switch i {
        case .winged: return ar ? "مجنّحة" : "Winged"
        case .spark:  return ar ? "لوحة + ومضة" : "Spark"
        case .comet:  return ar ? "مذنّب" : "Comet"
        case .prompt: return ar ? "مؤشّر أمر" : "Prompt"
        case .hermes: return ar ? "هيرميس" : "Hermes"
        }
    }

    @ViewBuilder
    private func row<Content: View>(_ title: String, @ViewBuilder _ content: () -> Content) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .frame(width: 110, alignment: ar ? .trailing : .leading)
            content()
            Spacer()
        }
    }
}

// A one-tap starting look: theme + layout + which icons stay on the surface.
struct DesignTemplate: Identifiable {
    let id: String
    let labelAr: String
    let labelEn: String
    let themeName: String
    let layout: String
    let hidden: [String]
    let swatch: Color
    let accent: Color
    func title(_ ar: Bool) -> String { ar ? labelAr : labelEn }

    static let all: [DesignTemplate] = [
        DesignTemplate(id: "graphite", labelAr: "جرافيت", labelEn: "Graphite",
                       themeName: "hb-graphite", layout: "chat", hidden: ["scrape", "spawn", "desktop"],
                       swatch: Color(red: 0.09, green: 0.09, blue: 0.11), accent: Color(red: 0.56, green: 0.64, blue: 1.0)),
        DesignTemplate(id: "glass", labelAr: "زجاجي", labelEn: "Glass",
                       themeName: "glass", layout: "classic", hidden: [],
                       swatch: Color(red: 0.16, green: 0.16, blue: 0.18), accent: Color(red: 0.42, green: 0.66, blue: 1.0)),
        DesignTemplate(id: "midnight", labelAr: "منتصف الليل", labelEn: "Midnight",
                       themeName: "midnight", layout: "rail", hidden: ["scrape", "notify"],
                       swatch: Color(red: 0.06, green: 0.07, blue: 0.15), accent: Color(red: 0.49, green: 0.55, blue: 1.0)),
        DesignTemplate(id: "mono", labelAr: "تركيز", labelEn: "Focus",
                       themeName: "mono", layout: "minimal", hidden: ["web", "scrape", "pin", "notify", "spawn", "desktop"],
                       swatch: Color(red: 0.04, green: 0.04, blue: 0.04), accent: Color(white: 0.88)),
        DesignTemplate(id: "coral", labelAr: "مرجاني", labelEn: "Coral",
                       themeName: "hb-coral", layout: "chat", hidden: ["scrape", "desktop"],
                       swatch: Color(red: 0.14, green: 0.06, blue: 0.08), accent: Color(red: 0.94, green: 0.52, blue: 0.37)),
        DesignTemplate(id: "aichat", labelAr: "دردشة AI", labelEn: "AI Chat",
                       themeName: "hb-graphite", layout: "aiChat", hidden: ["scrape", "spawn"],
                       swatch: Color(red: 0.09, green: 0.09, blue: 0.12), accent: Color(red: 0.56, green: 0.64, blue: 1.0)),
        DesignTemplate(id: "deck", labelAr: "لوحة القيادة", labelEn: "Command Deck",
                       themeName: "midnight", layout: "commandDeck", hidden: [],
                       swatch: Color(red: 0.06, green: 0.07, blue: 0.15), accent: Color(red: 0.49, green: 0.55, blue: 1.0)),
        DesignTemplate(id: "cmdpalette", labelAr: "لوحة الأوامر", labelEn: "Command Palette",
                       themeName: "hb-graphite", layout: "palette", hidden: ["spawn", "desktop"],
                       swatch: Color(red: 0.10, green: 0.10, blue: 0.13), accent: Color(red: 0.56, green: 0.64, blue: 1.0)),
    ]
}
