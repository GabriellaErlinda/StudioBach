//
//  Theme.swift
//  Studio
//
//  Shared colors, fonts, backgrounds and button styles for the app.
//  Screens should use these instead of hard-coded values so the design stays consistent.
//

import SwiftUI
import CoreText

// MARK: - Colors

enum Theme {
    /// Dark gray at the top fading into a very dark navy at the bottom.
    static let backgroundTop = Color(red: 0.08, green: 0.08, blue: 0.08)
    static let backgroundBottom = Color(red: 0.04, green: 0.035, blue: 0.09)

    /// Fill for cards, rows and secondary buttons.
    static let surface = Color(red: 0.13, green: 0.13, blue: 0.14)
    /// Slightly lighter fill used for elements that sit on a surface.
    static let surfaceRaised = Color(red: 0.18, green: 0.18, blue: 0.20)
    /// Hairline border around cards and buttons.
    static let stroke = Color.white.opacity(0.14)

    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.6)
    static let textTertiary = Color.white.opacity(0.4)

    /// Periwinkle used for the app title and highlighted labels.
    static let accentLight = Color("blue-ribbon-100")
    /// Periwinkle used for artist names and subtitles.
    static let accentText = Color("blue-ribbon-300")
    static let accent = Color("blue-ribbon-400")

    /// Main call-to-action gradient (light periwinkle blue on the left, deeper indigo on the right).
    static let accentGradient = LinearGradient(
        colors: [Color("blue-ribbon-400"), Color("blue-ribbon-600")],
        startPoint: .leading,
        endPoint: .trailing
    )

    /// Diagonal variant of the accent gradient for circles and large cards.
    static let accentGradientDiagonal = LinearGradient(
        colors: [Color("blue-ribbon-400"), Color("blue-ribbon-600")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - Fonts

enum UrbanistWeight: String {
    case regular = "Urbanist-Regular"
    case medium = "Urbanist-Medium"
    case semibold = "Urbanist-SemiBold"
    case bold = "Urbanist-Bold"
    case extraBold = "Urbanist-ExtraBold"
}

extension Font {
    /// Urbanist at `size` points. Scales with Dynamic Type relative to `textStyle`.
    static func urbanist(_ size: CGFloat, _ weight: UrbanistWeight = .regular, relativeTo textStyle: Font.TextStyle = .body) -> Font {
        .custom(weight.rawValue, size: size, relativeTo: textStyle)
    }
}

enum StudioFonts {
    /// Registers the bundled Urbanist font files. Call once at launch.
    /// Done in code because the target uses a generated Info.plist, which has no UIAppFonts key.
    static func register() {
        let urls = Bundle.main.urls(forResourcesWithExtension: "ttf", subdirectory: nil) ?? []
        for url in urls where url.lastPathComponent.hasPrefix("Urbanist") {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }
}

// MARK: - Background

/// Full-screen app background. `glow` adds the soft indigo light used behind the record button.
struct StudioBackground: View {
    var glow: Bool = false
    /// Vertical position of the glow center, from 0 (top) to 1 (bottom).
    var glowCenterY: CGFloat = 0.55

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Theme.backgroundTop, Theme.backgroundBottom],
                startPoint: .top,
                endPoint: .bottom
            )
            if glow {
                RadialGradient(
                    colors: [Color("blue-ribbon-800").opacity(0.55), Color("blue-ribbon-950").opacity(0.25), .clear],
                    center: UnitPoint(x: 0.5, y: glowCenterY),
                    startRadius: 20,
                    endRadius: 320
                )
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - Card

extension View {
    /// Dark rounded card with a hairline border.
    func studioCard(cornerRadius: CGFloat = 24, fill: Color = Theme.surface) -> some View {
        background(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(fill)
        )
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(Theme.stroke, lineWidth: 1)
        )
    }
}

// MARK: - Section label

/// Small uppercase heading used above sections ("EMOTION", "SONG REFERENCES", ...).
struct SectionLabel: View {
    let title: String
    var color: Color = Theme.textPrimary

    var body: some View {
        Text(title.uppercased())
            .font(.urbanist(15, .bold, relativeTo: .subheadline))
            .tracking(0.4)
            .foregroundStyle(color)
            .accessibilityAddTraits(.isHeader)
    }
}

// MARK: - Button styles

/// Gradient capsule used for the main action on a screen.
struct PrimaryButtonStyle: ButtonStyle {
    var fullWidth: Bool = false
    var fontSize: CGFloat = 16

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.urbanist(fontSize, .bold, relativeTo: .headline))
            .foregroundStyle(.white)
            .padding(.vertical, 16)
            .padding(.horizontal, 28)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .background(Capsule().fill(Theme.accentGradient))
            .overlay(Capsule().strokeBorder(Color.white.opacity(0.18), lineWidth: 1))
            .shadow(color: Color("blue-ribbon-600").opacity(0.35), radius: 16, y: 6)
            .contentShape(Capsule())
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

/// Dark capsule with a light border, for secondary actions.
struct SecondaryButtonStyle: ButtonStyle {
    var fontSize: CGFloat = 16

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.urbanist(fontSize, .semibold, relativeTo: .headline))
            .foregroundStyle(.white)
            .padding(.vertical, 12)
            .padding(.horizontal, 20)
            .background(Capsule().fill(Theme.surface))
            .overlay(Capsule().strokeBorder(Color.white.opacity(0.28), lineWidth: 1))
            .contentShape(Capsule())
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.8 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    static var studioPrimary: PrimaryButtonStyle { PrimaryButtonStyle() }
    static func studioPrimary(fullWidth: Bool, fontSize: CGFloat = 16) -> PrimaryButtonStyle {
        PrimaryButtonStyle(fullWidth: fullWidth, fontSize: fontSize)
    }
}

extension ButtonStyle where Self == SecondaryButtonStyle {
    static var studioSecondary: SecondaryButtonStyle { SecondaryButtonStyle() }
}

/// Lowers opacity while pressed. For custom-drawn buttons such as cards and rows.
struct PressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.7 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == PressableButtonStyle {
    static var pressable: PressableButtonStyle { PressableButtonStyle() }
}
