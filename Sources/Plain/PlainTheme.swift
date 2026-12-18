import SwiftUI

/// Plain's design language — calm, editorial, dependency-free.
///
/// Views reference these tokens instead of hard-coding materials, strokes,
/// radii, shadows, or ad-hoc colors. Two container flavors exist:
///
/// - `.plainPanel()` for resting cards (thin material + hairline)
/// - `.plainFloating()` for floating chrome (regular material + stronger
///   hairline + low elevation)
///
/// Radius scale: 6 for badges/chips, 8 for controls, 12 for panels.
enum PlainTheme {
    enum Radius {
        /// Badges and tiny chips.
        static let tiny: CGFloat = 6
        /// Controls: buttons, text fields, hover surfaces.
        static let small: CGFloat = 8
        /// Panels and floating chrome.
        static let panel: CGFloat = 12
    }

    enum Tint {
        /// Soft accent fill behind chips and icon tiles.
        static let chip = Color.accentColor.opacity(0.12)
        /// Stronger accent fill for active or selected chrome.
        static let chipActive = Color.accentColor.opacity(0.16)
    }

    enum Stroke {
        /// Quiet hairline for resting panels and containers.
        static let hairline = Color(nsColor: .separatorColor).opacity(0.38)
        /// Stronger hairline for persistent chrome (address bar, find bar).
        static let strong = Color(nsColor: .separatorColor).opacity(0.55)
        /// Accent outline for highlighted containers.
        static let accent = Color.accentColor.opacity(0.2)
    }

    enum Elevation: Equatable {
        case none
        case low

        var shadowColor: Color {
            switch self {
            case .none: return .clear
            case .low: return .black.opacity(0.12)
            }
        }

        var shadowRadius: CGFloat {
            switch self {
            case .none: return 0
            case .low: return 14
            }
        }

        var shadowY: CGFloat {
            switch self {
            case .none: return 0
            case .low: return 5
            }
        }
    }

    static let panelMaterial: Material = .thinMaterial
    static let floatingMaterial: Material = .regularMaterial
}

private struct PlainPanelModifier: ViewModifier {
    var cornerRadius: CGFloat
    var elevation: PlainTheme.Elevation

    func body(content: Content) -> some View {
        content
            .background(
                PlainTheme.panelMaterial,
                in: RoundedRectangle(cornerRadius: cornerRadius)
            )
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(PlainTheme.Stroke.hairline, lineWidth: 1)
            }
            .shadow(
                color: elevation.shadowColor,
                radius: elevation.shadowRadius,
                y: elevation.shadowY
            )
    }
}

private struct PlainFloatingModifier: ViewModifier {
    var cornerRadius: CGFloat

    func body(content: Content) -> some View {
        content
            .background(
                PlainTheme.floatingMaterial,
                in: RoundedRectangle(cornerRadius: cornerRadius)
            )
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(PlainTheme.Stroke.strong, lineWidth: 1)
            }
            .shadow(
                color: PlainTheme.Elevation.low.shadowColor,
                radius: PlainTheme.Elevation.low.shadowRadius,
                y: PlainTheme.Elevation.low.shadowY
            )
    }
}

extension View {
    /// Resting card/panel container: thin material, quiet hairline.
    func plainPanel(
        cornerRadius: CGFloat = PlainTheme.Radius.panel,
        elevation: PlainTheme.Elevation = .none
    ) -> some View {
        modifier(PlainPanelModifier(cornerRadius: cornerRadius, elevation: elevation))
    }

    /// Floating chrome container: regular material, stronger hairline, low elevation.
    func plainFloating(
        cornerRadius: CGFloat = PlainTheme.Radius.panel
    ) -> some View {
        modifier(PlainFloatingModifier(cornerRadius: cornerRadius))
    }
}
