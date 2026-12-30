import SwiftUI

struct PanelGlassPalette {
    let tint: [Color]
    let reflection: [Color]
    let composer: [Color]
    let transcriptShade: Color
    let edgeLight: Color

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

    static let opal = PanelGlassPalette(
        tint: [Theme.hex(0x74525C).opacity(0.80), Theme.hex(0x493753).opacity(0.80),
               Theme.hex(0x111E31).opacity(0.95)],
        reflection: [Theme.hex(0xFFD8AE).opacity(0.47), Theme.hex(0xEBAFD7).opacity(0.20), .clear],
        composer: [Theme.hex(0x694858).opacity(0.92), Theme.hex(0x28344B).opacity(0.94)],
        transcriptShade: Theme.hex(0x161427).opacity(0.72),
        edgeLight: Theme.hex(0xFFE1C5)
    )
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

