import QtQuick
import QtQuick.Layouts
import QtCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root

    readonly property var items: {
        try {
            const saved = JSON.parse(Plasmoid.configuration.items)
            return Array.isArray(saved) ? saved.filter(i => i && i.name && i.target) : []
        } catch (e) { return [] }
    }
    readonly property bool iconOnly: Plasmoid.configuration.icon !== ""
    readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical

    preferredRepresentation: compactRepresentation
    toolTipMainText: ""
    toolTipSubText: ""
    Plasmoid.backgroundHints: PlasmaCore.Types.DefaultBackground

    function quote(s) { return "'" + String(s).replace(/'/g, "'\\''") + "'" }

    function open(item) {
        let cmd
        if (item.type === "app") {
            cmd = "kstart --application " + quote(item.target.replace(/\.desktop$/, ""))
        } else if (item.type === "folder") {
            const home = StandardPaths.writableLocation(StandardPaths.HomeLocation).toString().replace(/^file:\/\//, "")
            cmd = "kioclient exec " + quote(item.target.replace(/^~(?=\/|$)/, () => decodeURIComponent(home)))
        } else {
            cmd = "kstart -- sh -c " + quote(item.target)
        }
        // Without this, a started program that logs anything is killed when the pipe to it closes.
        runner.connectSource(cmd + " >/dev/null 2>&1")
        root.expanded = false
    }

    // Not inside the menu: a ScrollView with more than its list in it shows nothing.
    FontMetrics {
        id: metrics
        font: Kirigami.Theme.defaultFont
    }

    P5Support.DataSource {
        id: runner
        engine: "executable"
        onNewData: (source, data) => {
            if (data["exit code"]) console.warn("Text Menu: failed with code", data["exit code"], source)
            disconnectSource(source)
        }
    }

    compactRepresentation: MouseArea {
        id: button
        property bool wasExpanded: false
        // Length along the panel.
        readonly property real buttonLength: (root.iconOnly ? Kirigami.Units.iconSizes.smallMedium : text.implicitWidth) + Kirigami.Units.largeSpacing * 2
        Layout.minimumWidth: root.vertical ? 0 : buttonLength
        Layout.maximumWidth: root.vertical ? Infinity : buttonLength
        Layout.minimumHeight: root.vertical ? buttonLength : 0
        Layout.maximumHeight: root.vertical ? buttonLength : Infinity
        hoverEnabled: true
        activeFocusOnTab: true
        Accessible.role: Accessible.ButtonMenu
        Accessible.name: text.text
        onPressed: wasExpanded = root.expanded
        onClicked: root.expanded = !wasExpanded
        Keys.onReturnPressed: root.expanded = !root.expanded
        Keys.onEnterPressed: root.expanded = !root.expanded
        Keys.onSpacePressed: root.expanded = !root.expanded

        Rectangle {
            anchors.fill: parent
            color: Kirigami.Theme.highlightColor
            opacity: root.expanded ? 1 : button.containsMouse || button.activeFocus ? 0.3 : 0
        }
        Kirigami.Icon {
            id: icon
            anchors.centerIn: parent
            width: Math.min(Kirigami.Units.iconSizes.smallMedium, parent.width, parent.height)
            height: width
            visible: root.iconOnly
            source: Plasmoid.configuration.icon
            selected: root.expanded
        }
        PC3.Label {
            id: text
            visible: !root.iconOnly
            anchors.centerIn: parent
            // Reads bottom to top on a vertical panel, where a name would not fit across.
            width: root.vertical ? parent.height : parent.width
            height: root.vertical ? parent.width : parent.height
            rotation: root.vertical ? -90 : 0
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            textFormat: Text.PlainText
            // Without a name the button would be invisible.
            text: Plasmoid.configuration.label.trim() || Plasmoid.title
            color: root.expanded ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
        }
    }

    fullRepresentation: PC3.ScrollView {
        id: view
        // Wide enough for the longest name, within reason.
        readonly property real longestName: Math.max(0, ...root.items.map(i => metrics.advanceWidth(i.name)))
        Layout.preferredWidth: Math.max(Kirigami.Units.gridUnit * 15, Math.min(Kirigami.Units.gridUnit * 30,
            longestName + Kirigami.Units.iconSizes.smallMedium + Kirigami.Units.gridUnit * 3))
        Layout.minimumWidth: Kirigami.Units.gridUnit * 10
        Layout.preferredHeight: root.items.length ? Math.min(list.contentHeight, Kirigami.Units.gridUnit * 30) : Kirigami.Units.gridUnit * 10
        Layout.minimumHeight: Layout.preferredHeight
        Layout.maximumHeight: Layout.preferredHeight

        ListView {
            id: list
            focus: true
            clip: true
            model: root.items
            currentIndex: -1
            keyNavigationEnabled: true
            highlight: PlasmaExtras.Highlight {}
            highlightMoveDuration: 0
            Keys.onPressed: event => {
                if (event.key === Qt.Key_Home) currentIndex = Math.min(0, count - 1)
                else if (event.key === Qt.Key_End) currentIndex = count - 1
                else return
                event.accepted = true
            }
            Keys.onReturnPressed: if (currentIndex >= 0) root.open(root.items[currentIndex])
            Keys.onEnterPressed: if (currentIndex >= 0) root.open(root.items[currentIndex])

            Connections {
                target: root
                function onExpandedChanged() {
                    list.currentIndex = -1
                    if (root.expanded) list.forceActiveFocus()
                }
            }

            delegate: PC3.ItemDelegate {
                required property var modelData
                required property int index
                width: ListView.view.width
                height: Math.round(Kirigami.Units.gridUnit * 1.75)
                text: modelData.name
                background: null
                contentItem: RowLayout {
                    spacing: Kirigami.Units.smallSpacing
                    Kirigami.Icon {
                        source: modelData.icon || ""
                        Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                        Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
                    }
                    PC3.Label {
                        text: modelData.name
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }
                onHoveredChanged: if (hovered) list.currentIndex = index
                onClicked: root.open(modelData)
            }

            PlasmaExtras.PlaceholderMessage {
                anchors.centerIn: parent
                width: parent.width - Kirigami.Units.gridUnit * 2
                visible: !root.items.length
                text: i18n("This menu is empty")
                explanation: i18n("Right-click the button and choose Configure to add programs and folders.")
            }
        }
    }
}
