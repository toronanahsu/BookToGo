import SwiftUI

// MARK: - Maven-Inspired Warm Editorial Palette
// Background: warm beige #F5EDE3 · Primary CTA: orange #E8522A · Text: near-black #1A1208
extension Color {

    // Backgrounds
    static let appSurface                = Color(hex: "#F5EDE3")   // main warm beige bg
    static let appSurfaceBright          = Color(hex: "#FDF8F5")   // lightest tint
    static let appSurfaceContainerLowest = Color(hex: "#FFFFFF")   // card white
    static let appSurfaceContainerLow    = Color(hex: "#FFF8F4")   // card pressed / hover
    static let appSurfaceContainer       = Color(hex: "#F5EDE3")
    static let appSurfaceContainerHigh   = Color(hex: "#EDE0D4")   // icon bg, input bg
    static let appSurfaceContainerHighest = Color(hex: "#E0D5C8")  // progress track, dividers
    static let appSurfaceDim             = Color(hex: "#D5C4B5")

    // Primary — orange CTA (#E8522A)
    static let appPrimary                = Color(hex: "#E8522A")   // buttons, active states, progress
    static let appPrimaryContainer       = Color(hex: "#C94420")   // pressed / dark orange
    static let appPrimaryFixed           = Color(hex: "#E8522A")   // section-label accent
    static let appPrimaryFixedDim        = Color(hex: "#C94420")
    static let appOnPrimary              = Color(hex: "#FFFFFF")
    static let appOnPrimaryContainer     = Color(hex: "#FFFFFF")

    // Secondary — light orange tint (used for status badges)
    static let appSecondary              = Color(hex: "#E8522A")
    static let appSecondaryContainer     = Color(hex: "#FDE8DF")   // reading badge background
    static let appOnSecondary            = Color(hex: "#FFFFFF")
    static let appOnSecondaryContainer   = Color(hex: "#1A1208")   // text on light badge

    // Tertiary
    static let appTertiary               = Color(hex: "#C94420")
    static let appTertiaryContainer      = Color(hex: "#FDE8DF")

    // Text & borders
    static let appOnSurface              = Color(hex: "#1A1208")   // --color-text-primary
    static let appOnSurfaceVariant       = Color(hex: "#6B6560")   // --color-text-secondary
    static let appOutline                = Color(hex: "#9E9890")   // --color-text-muted / icon tint
    static let appOutlineVariant         = Color(hex: "#E0D5C8")   // --color-border (card strokes)
    static let appBackground             = Color(hex: "#F5EDE3")
    static let appOnBackground           = Color(hex: "#1A1208")
    static let appInverseSurface         = Color(hex: "#1A1208")
    static let appInverseOnSurface       = Color(hex: "#F5EDE3")
    static let appInversePrimary         = Color(hex: "#FDE8DF")
}

// MARK: - Color(hex:)
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:  (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:  (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB,
                  red:     Double(r) / 255,
                  green:   Double(g) / 255,
                  blue:    Double(b) / 255,
                  opacity: Double(a) / 255)
    }
}

// MARK: - Typography
// Serif (Georgia) for display & card titles — editorial warmth
// System sans (SF Pro ≈ DM Sans) for body, labels, UI chrome
extension Font {
    /// 32pt · Serif Regular — page titles, header "Library"
    static func appDisplay()  -> Font { .custom("Georgia", size: 32) }
    /// 22pt · Serif Regular — card titles, book names
    static func appHeadline() -> Font { .custom("Georgia", size: 22) }
    /// 17pt · Serif — sub-headings, note content
    static func appTitleLg()  -> Font { .system(size: 17, weight: .semibold) }
    /// 14pt · Sans SemiBold — button labels, section titles
    static func appTitleSm()  -> Font { .system(size: 14, weight: .semibold) }
    /// 14pt · Sans Regular — body copy, descriptions
    static func appBody()     -> Font { .system(size: 14, weight: .regular)  }
    /// 12pt · Sans Medium — metadata, secondary labels
    static func appLabelMd()  -> Font { .system(size: 12, weight: .medium)   }
    /// 11pt · Sans Medium — status pills, small caps labels
    static func appLabelSm()  -> Font { .system(size: 11, weight: .medium)   }
}
