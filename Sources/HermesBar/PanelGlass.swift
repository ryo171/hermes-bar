import SwiftUI

struct PanelGlassPalette {
    let tint: [Color]
    let reflection: [Color]
    let composer: [Color]
    let transcriptShade: Color
    let edgeLight: Color
    var sheen: LinearGradient? = nil

    var edge: LinearGradient {
        LinearGradient(stops: [
            .init(color: edgeLight.opacity(0.82), location: 0),
            .init(color: edgeLight.opacity(0.24), location: 0.35),
            .init(color: .white.opacity(0.10), location: 0.7),
            .init(color: edgeLight.opacity(0.34), location: 1)
        ], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    static let clear = PanelGlassPalette(
        tint: [Theme.hex(0x20415B).opacity(0.58), Theme.hex(0x162A3E).opacity(0.48),
               Theme.hex(0x08131F).opacity(0.78)],
        reflection: [Theme.hex(0xC1F3FF).opacity(0.30), Theme.hex(0x70C4DC).opacity(0.10), .clear],
        composer: [Theme.hex(0x34576C).opacity(0.78), Theme.hex(0x10283B).opacity(0.92)],
        transcriptShade: Theme.hex(0x091624).opacity(0.61),
        edgeLight: Theme.hex(0xD2F8FF)
    )
}

enum OpalShade: String, CaseIterable, Codable, Identifiable {
    case amber, rose, lilac, glacier, jade, moonstone, coral, cobalt, orchid, champagne

    var id: Self { self }

    private struct Colors {
        let pearl: UInt32
        let flare: UInt32
        let midtone: UInt32
        let shadow: UInt32

        init(_ pearl: UInt32, _ flare: UInt32, _ midtone: UInt32, _ shadow: UInt32) {
            self.pearl = pearl
            self.flare = flare
            self.midtone = midtone
            self.shadow = shadow
        }
    }

    private var colors: Colors {
        switch self {
        // The visible Amber Silica swatches in the reference.
        case .amber: return Colors(0xFAF4EA, 0xFF7A32, 0xFFE45C, 0x1A1318)
        case .rose: return Colors(0xFFE3D8, 0xED9DC9, 0x8464A6, 0x22182C)
        case .lilac: return Colors(0xF5EDFF, 0xC6ABFF, 0x7589EC, 0x211D39)
        case .glacier: return Colors(0xE1F8FF, 0x80DEED, 0x6488D2, 0x112331)
        case .jade: return Colors(0xECF9DD, 0x93ECC5, 0x36999E, 0x122B29)
        case .moonstone: return Colors(0xF7F5FF, 0xAABDD2, 0x74829F, 0x222A38)
        case .coral: return Colors(0xFFE9D8, 0xFF9B88, 0xCE739E, 0x361C2A)
        case .cobalt: return Colors(0xE5F5FF, 0x97B7FF, 0x525EDD, 0x171C3B)
        case .orchid: return Colors(0xF9DCFF, 0xEB8EF1, 0x936AD3, 0x301831)
        case .champagne: return Colors(0xFFF6D8, 0xEAC38B, 0xB38E71, 0x2D2428)
        }
    }

    func title(ar: Bool) -> String {
        switch self {
        case .amber: return ar ? "كهرمان" : "Amber"
        case .rose: return ar ? "وردي" : "Rose"
        case .lilac: return ar ? "لافندر" : "Lilac"
        case .glacier: return ar ? "جليدي" : "Glacier"
        case .jade: return ar ? "يشم" : "Jade"
        case .moonstone: return ar ? "قمري" : "Moonstone"
        case .coral: return ar ? "مرجاني" : "Coral"
        case .cobalt: return ar ? "كوبالت" : "Cobalt"
        case .orchid: return ar ? "أوركيد" : "Orchid"
        case .champagne: return ar ? "ذهبي" : "Champagne"
        }
    }

    var swatch: LinearGradient {
        let colors = colors
        return LinearGradient(stops: [
            .init(color: Theme.hex(colors.pearl), location: 0),
            .init(color: Theme.hex(colors.flare), location: 0.30),
            .init(color: Theme.hex(colors.midtone), location: 0.60),
            .init(color: Theme.hex(colors.shadow), location: 1)
        ], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    var theme: Theme {
        let colors = colors
        let pearl = Theme.hex(colors.pearl)
        let flare = Theme.hex(colors.flare)
        let midtone = Theme.hex(colors.midtone)
        let shadow = Theme.hex(colors.shadow)
        let sheen = LinearGradient(stops: [
            .init(color: pearl.opacity(0.35), location: 0),
            .init(color: pearl.opacity(0.56), location: 0.18),
            .init(color: flare.opacity(0.28), location: 0.32),
            .init(color: midtone.opacity(0.15), location: 0.50),
            .init(color: .clear, location: 0.74)
        ], startPoint: UnitPoint(x: -0.05, y: 0), endPoint: UnitPoint(x: 0.72, y: 0.26))
        return Theme(name: Theme.opalName, label: "Opal Glass · زجاج لؤلؤي",
                     background: shadow, surface: flare.opacity(0.14), accent: pearl,
                     textPrimary: Theme.hex(0xFFF9F6), textSecondary: Theme.hex(0xE8DEED), isGlass: true,
                     panelGlass: PanelGlassPalette(
                        tint: [flare.opacity(0.28), midtone.opacity(0.34), shadow.opacity(0.96)],
                        reflection: [pearl.opacity(0.21), flare.opacity(0.14), .clear],
                        composer: [shadow.opacity(0.68), shadow.opacity(0.94)],
                        transcriptShade: shadow.opacity(0.84),
                        edgeLight: pearl,
                        sheen: sheen
                     ))
    }
}

// MARK: - Frosted-glass background

struct VisualEffectBackground: NSViewRepresentable {
    var blendsBehindWindow = true

    func makeNSView(context: Context) -> NSVisualEffectView {
        let v = NSVisualEffectView()
        v.material = .hudWindow
        v.blendingMode = blendsBehindWindow ? .behindWindow : .withinWindow
        v.state = .active
        return v
    }
    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {}
}

struct PanelThemeSurface: View {
    let theme: Theme
    var blendsBehindWindow = true
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: theme.panelCornerRadius, style: .continuous)
    }

    var body: some View {
        ZStack {
            if theme.isGlass && !reduceTransparency {
                VisualEffectBackground(blendsBehindWindow: blendsBehindWindow)
                if theme.panelGlass == nil {
                    LinearGradient(colors: [.black.opacity(min(theme.glassShade + 0.12, 0.9)),
                                            .black.opacity(theme.glassShade)],
                                   startPoint: .top, endPoint: .bottom)
                }
            } else {
                theme.background
            }
            if let glass = theme.panelGlass {
                LinearGradient(colors: glass.tint, startPoint: UnitPoint(x: 0.04, y: 0), endPoint: .bottomTrailing)
                RadialGradient(colors: glass.reflection, center: UnitPoint(x: 0.20, y: -0.02),
                               startRadius: 0, endRadius: 360)
                if let sheen = glass.sheen {
                    sheen.mask {
                        LinearGradient(stops: [
                            .init(color: .white, location: 0),
                            .init(color: .white.opacity(0.72), location: 0.23),
                            .init(color: .clear, location: 0.79)
                        ], startPoint: .top, endPoint: .bottom)
                    }
                }
            }
        }
        .clipShape(shape)
        .overlay {
            if let glass = theme.panelGlass {
                shape.strokeBorder(glass.edge, lineWidth: 1)
                shape.inset(by: 2).strokeBorder(Color.white.opacity(0.07), lineWidth: 1)
            } else {
                shape.strokeBorder(
                    LinearGradient(colors: [theme.isGlass ? .white.opacity(0.26) : theme.accent.opacity(0.25),
                                            theme.isGlass ? .white.opacity(0.07) : theme.accent.opacity(0.25)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 1)
            }
        }
        .allowsHitTesting(false)
    }
}

