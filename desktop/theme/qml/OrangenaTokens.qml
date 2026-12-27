// Orangena Design Tokens (QML)
// Centralised palette, typography, spacing, and opaque-fallback helpers
// for Plasma 6 widgets, SDDM, and Kirigami applications.

pragma Singleton
import QtQuick

QtObject {
    id: tokens

    // Brand & Accent Colors
    readonly property color orangePrimary: "#FF8C00"
    readonly property color orangeVibrant: "#FF6B1A"
    readonly property color orangeHover: "#FFA333"
    readonly property color orangePressed: "#E07600"
    readonly property color amberAccent: "#FFB347"
    readonly property color dangerRed: "#E05252"
    readonly property color successGreen: "#44D97B"

    // Surface Colors (Opaque Fallback)
    readonly property color bgBase: "#1A1A1E"
    readonly property color bgRaised: "#2A2A2E"
    readonly property color bgCard: "#232328"
    readonly property color bgInput: "#141418"

    // Surface Colors (Translucent Glass)
    readonly property color glassBase: "#D91A1A1E"
    readonly property color glassRaised: "#CC2A2A2E"
    readonly property color glassCard: "#CC232328"

    // Borders
    readonly property color borderSubtle: "#33FFFFFF"
    readonly property color borderOrange: "#FF8C00"
    readonly property color borderOrangeSoft: "#66FF8C00"

    // Text
    readonly property color textPrimary: "#F5F1EA"
    readonly property color textSecondary: "#B8AFA5"
    readonly property color textMuted: "#857E77"
    readonly property color textOnOrange: "#1A1A1E"

    // Radii & Spacing
    readonly property int radiusSmall: 8
    readonly property int radiusMedium: 12
    readonly property int radiusLarge: 18
    readonly property int radiusPill: 999

    readonly property int spacingSmall: 8
    readonly property int spacingMedium: 16
    readonly property int spacingLarge: 24

    // Accessibility / Fallback flags (can be overridden by system settings)
    property bool opaqueFallback: false
    property bool reducedMotion: false

    function surfaceColor(isRaised) {
        if (opaqueFallback) {
            return isRaised ? bgRaised : bgBase
        }
        return isRaised ? glassRaised : glassBase
    }

    function animDuration(ms) {
        return reducedMotion ? 0 : ms
    }
}
