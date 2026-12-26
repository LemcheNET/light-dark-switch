/*
 * Light/Dark Switch -- one click switches the desktop between light and dark.
 *
 * contents/code/color-mode does the switch; this shows the mode (sun or moon)
 * and calls it.
 */
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    readonly property string script: "'"
        + decodeURIComponent(Qt.resolvedUrl("../code/color-mode").toString().replace(/^file:\/\//, ""))
        + "'"

    // Read from the live colours, so a switch made anywhere else shows at once, without polling.
    readonly property bool dark: Kirigami.ColorUtils.brightnessForColor(Kirigami.Theme.backgroundColor)
                                 === Kirigami.ColorUtils.Dark
    property bool switching: false
    property string problem: ""     // what the script said when the last switch failed

    readonly property string actionText: dark ? i18n("Switch to light mode") : i18n("Switch to dark mode")
    readonly property string iconName: problem !== "" ? "data-warning-symbolic"
                                     : dark ? "weather-clear-night-symbolic" : "weather-clear-symbolic"

    Plasmoid.icon: iconName
    toolTipMainText: dark ? i18n("Dark mode") : i18n("Light mode")
    toolTipSubText: problem !== "" ? problem : actionText

    Plasma5Support.DataSource {
        id: exec

        engine: "executable"
        connectedSources: []

        onNewData: function (sourceName, data) {
            disconnectSource(sourceName);
            root.problem = data["exit code"] === 0 ? "" : (data["stderr"] || i18n("The switch failed")).trim();
            root.switching = false;
        }
    }

    function toggle() {
        if (switching) {
            return;
        }
        problem = "";
        switching = true;
        exec.connectSource(script + (dark ? " light" : " dark"));
    }

    // Runs when the widget's keyboard shortcut is pressed.
    Plasmoid.onActivated: toggle()

    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: root.actionText
            icon.name: root.dark ? "weather-clear-symbolic" : "weather-clear-night-symbolic"
            enabled: !root.switching
            onTriggered: root.toggle()
        }
    ]

    preferredRepresentation: fullRepresentation

    fullRepresentation: MouseArea {
        // A square that follows the panel's thickness.
        Layout.minimumWidth: Plasmoid.formFactor === PlasmaCore.Types.Horizontal ? height : Kirigami.Units.iconSizes.small
        Layout.minimumHeight: Plasmoid.formFactor === PlasmaCore.Types.Vertical ? width : Kirigami.Units.iconSizes.small
        Layout.maximumWidth: Plasmoid.formFactor === PlasmaCore.Types.Horizontal ? height : Infinity
        Layout.maximumHeight: Plasmoid.formFactor === PlasmaCore.Types.Vertical ? width : Infinity

        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        Accessible.role: Accessible.Button
        Accessible.name: root.actionText
        Accessible.onPressAction: root.toggle()
        onClicked: root.toggle()

        Kirigami.Icon {
            anchors.fill: parent
            source: root.iconName
            active: parent.containsMouse
            opacity: root.switching ? 0.4 : 1.0
        }
    }
}
