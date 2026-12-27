// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Orangena Project

// Orangena Design Tokens — Color System
// Orange-on-charcoal glass design with opaque fallback
pragma Singleton
import QtQuick

QtObject {
    // Brand Colors
    readonly property color orangePrimary: "#FF8C00"      // Primary orange
    readonly property color orangeHover: "#FFA333"        // Hover state
    readonly property color orangePressed: "#E07600"      // Pressed state
    readonly property color amberAccent: "#FFB347"        // Soft amber accent
    readonly property color orangeGlow: "#66FF8C00"       // Translucent glow

    // Backgrounds
    readonly property color backgroundDark: "#1A1A1E"     // Main background
    readonly property color backgroundDarker: "#18181C"   // Deeper background
    readonly property color surfaceGlass: "#E61E1E22"     // Glass surface (90% opacity)
    readonly property color surfaceOpaque: "#1E1E22"      // Opaque surface
    readonly property color cardGlass: "#CC2A2A2E"        // Glass card (80% opacity)
    readonly property color cardOpaque: "#2A2A2E"         // Opaque card
    readonly property color fieldBg: "#232328"            // Input field background

    // Text Colors
    readonly property color textPrimary: "#F5F1EA"        // Primary text (cream white)
    readonly property color textSecondary: "#E0DCD2"      // Secondary text
    readonly property color textMuted: "#B8AFA5"          // Muted/disabled text
    readonly property color textOnOrange: "#1A1A1E"       // Text on orange buttons

    // Semantic Colors
    readonly property color success: "#44FF44"            // Success/active green
    readonly property color warning: "#FFB347"            // Warning amber
    readonly property color error: "#CC4444"              // Error red
    readonly property color info: "#4A9EFF"               // Info blue

    // Borders & Dividers
    readonly property color borderSubtle: "#33FFFFFF"     // Subtle white border (20%)
    readonly property color borderOrange: "#66FF8C00"     // Orange border (40%)
    readonly property color borderFocus: "#FFB347"        // Focus ring
    readonly property color divider: "#22FFFFFF"          // Divider line (13%)

    // Overlays
    readonly property color overlayDark: "#CC000000"      // Dark overlay (80%)
    readonly property color overlayMedium: "#99000000"    // Medium overlay (60%)
    readonly property color overlayLight: "#66000000"     // Light overlay (40%)

    // Snapshot/Warning Backgrounds
    readonly property color snapshotBg: "#291E14"         // Snapshot action background
    readonly property color warningBg: "#2D2116"          // Warning card background
}
