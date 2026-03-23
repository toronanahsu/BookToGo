import SwiftUI

// MARK: - Warm Editorial Palette (Maven-inspired)
// Background: warm cream #FAF0E9 · Primary: deep warm brown #2C1B0E
// Accent label: terracotta #9B6B4B · Cards: pure white on warm ground
extension Color {

    // Surface scale — warm cream tones
    static let appSurface                = Color(hex: "#FAF0E9")
    static let appSurfaceBright          = Color(hex: "#FDF8F5")
    static let appSurfaceContainerLow    = Color(hex: "#F5E9DF")
    static let appSurfaceContainer       = Color(hex: "#EFE0D4")
    static let appSurfaceContainerHigh   = Color(hex: "#E8D5C6")
    static let appSurfaceContainerHighest = Color(hex: "#E0C9B8")
    static let appSurfaceContainerLowest = Color(hex: "#FFFFFF")
    static let appSurfaceDim             = Color(hex: "#D5BCAA")

    // Primary — deep warm brown (replaces pure black)
    static let appPrimary                = Color(hex: "#2C1B0E")
    static let appPrimaryContainer       = Color(hex: "#3D2818")
    static let appPrimaryFixed           = Color(hex: "#9B6B4B")   // terracotta — section labels
    static let appPrimaryFixedDim        = Color(hex: "#7A5030")
    static let appOnPrimary              = Color(hex: "#FAF0E9")
    static let appOnPrimaryContainer     = Color(hex: "#FFFFFF")

    // Secondary — warm sienna
    static let appSecondary              = Color(hex: "#8B6249")
    static let appSecondaryContainer     = Color(hex: "#F0D8C8")
    static let appOnSecondary            = Color(hex: "#FFFFFF")
    static let appOnSecondaryContainer   = Color(hex: "#3D2818")

    // Tertiary
    static let appTertiary               = Color(hex: "#6B4A2E")
    static let appTertiaryContainer      = Color(hex: "#C89E84")

    // On-Surface & borders
    static let appOnSurface              = Color(hex: "#2C1B0E")
    static let appOnSurfaceVariant       = Color(hex: "#7A5741")
    static let appOutline                = Color(hex: "#A08268")
    static let appOutlineVariant         = Color(hex: "#D8C4B0")
    static let appBackground             = Color(hex: "#FAF0E9")
    static let appOnBackground           = Color(hex: "#2C1B0E")
    static let appInverseSurface         = Color(hex: "#3D2818")
    static let appInverseOnSurface       = Color(hex: "#FAF0E9")
    static let appInversePrimary         = Color(hex: "#C89E84")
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

// MARK: - Typography (Poppins)
extension Font {
    static func appDisplay()  -> Font { .custom("Poppins-Bold",     size: 28) }
    static func appHeadline() -> Font { .custom("Poppins-SemiBold", size: 22) }
    static func appTitleLg()  -> Font { .custom("Poppins-SemiBold", size: 17) }
    static func appTitleSm()  -> Font { .custom("Poppins-SemiBold", size: 14) }
    static func appBody()     -> Font { .custom("Poppins-Regular",  size: 14) }
    static func appLabelMd()  -> Font { .custom("Poppins-Medium",   size: 12) }
    static func appLabelSm()  -> Font { .custom("Poppins-Medium",   size: 11) }
}
