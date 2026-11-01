pragma Singleton
import QtQuick
import Quickshell

QtObject {
    readonly property color bg: "#1e1e2e"
    readonly property color fg: "#cdd6f4"
    readonly property color capsule: "#45475a"
    readonly property color accent: "#89b4fa"
    readonly property color border: "#313244"
    readonly property color clock: "#a6e3a1"
    readonly property color peach: "#fab387"
    readonly property string globalFont: "JetBrainsMono Nerd Font Propo"

    // Layout scale
    readonly property int gap: 4
    readonly property int gapLarge: 8
    readonly property int gapOverlap: -4
    readonly property int margin: 8
    readonly property int padding: 12
    readonly property int popupPadding: 10

    // Corner radii
    readonly property int radiusSmall: 4
    readonly property int radiusCapsule: 6
    readonly property int radiusPopup: 8

    // Icon sizes
    readonly property int iconTiny: 8
    readonly property int iconSmall: 14
    readonly property int iconCompact: 16
    readonly property int iconMedium: 17
    readonly property int iconBase: 20
    readonly property int iconLarge: 28

    // Bar and capsule sizes
    readonly property int barWidth: 44
    readonly property int capsuleWidth: 32
    readonly property int capsuleCompact: 32
    readonly property int capsuleBase: 40
    readonly property int workspaceActive: 32
    readonly property int workspaceInactive: 20
    readonly property int pillThickness: 6
    readonly property int pillLength: 20
    readonly property int menuItemWidth: 200
    readonly property int menuItemHeight: 32

    // Type scale
    readonly property int fontSizeTiny: 8
    readonly property int fontSizeSmall: 10
    readonly property int fontSizeBase: 12
    readonly property int fontSizeMedium: 14
    readonly property int fontSizeLarge: 16
    readonly property int fontSizeClock: 24
    readonly property int clockLineSpacing: -10

    // Scroll input
    readonly property int swipeThreshold: 80
    readonly property int wheelStep: 120
    readonly property int wheelPixelStep: 60
    readonly property int wheelCooldown: 250

    // Helper to resolve application icons with normalization and fallback
    function resolveAppIcon(iconName, appName, fallback) {
        if (iconName && iconName !== "") {
            var p = Quickshell.iconPath(iconName, true);
            if (p !== "")
                return p;
        }

        if (appName && appName !== "") {
            // Normalize: lowercase and replace spaces/dots with hyphens
            var normalized = appName.toLowerCase().replace(/[\s\.]+/g, "-");
            var p2 = Quickshell.iconPath(normalized, true);
            if (p2 !== "")
                return p2;
        }

        return Quickshell.iconPath(fallback);
    }
}
