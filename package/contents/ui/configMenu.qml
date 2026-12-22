import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Dialogs
import QtQuick.Layouts
import org.kde.iconthemes as KIconThemes
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5Support

KCM.ScrollViewKCM {
    id: page

    property string cfg_label
    property string cfg_labelDefault
    property string cfg_icon
    property string cfg_iconDefault
    property string cfg_items
    property string cfg_itemsDefault
    readonly property var items: {
        try {
            const saved = JSON.parse(cfg_items)
            return Array.isArray(saved) ? saved.filter(i => i && i.name && i.target) : []
        } catch (e) { return [] }
    }

    // Plasma's own prompts, so each power action asks before it happens.
    // --print-reply makes dbus-send wait: if it leaves before the prompt has started, the request is dropped.
    function prompt(method) {
        return "dbus-send --session --print-reply --dest=org.kde.LogoutPrompt /LogoutPrompt org.kde.LogoutPrompt." + method
    }
    readonly property var presets: [
        { name: i18n("System Settings"), icon: "preferences-system", type: "app", target: "systemsettings.desktop" },
        { name: i18n("Lock Screen"), icon: "system-lock-screen", type: "command", target: "dbus-send --session --print-reply --dest=org.freedesktop.ScreenSaver /ScreenSaver org.freedesktop.ScreenSaver.Lock" },
        { name: i18n("Log Out"), icon: "system-log-out", type: "command", target: prompt("promptLogout") },
        { name: i18n("Sleep"), icon: "system-suspend", type: "command", target: "systemctl suspend" },
        { name: i18n("Restart"), icon: "system-reboot", type: "command", target: prompt("promptReboot") },
        { name: i18n("Power Off"), icon: "system-shutdown", type: "command", target: prompt("promptShutDown") }
    ]

    function change(edit) {
        const copy = items.slice()
        edit(copy)
        // The list is rebuilt on every change, which would jump back to the top.
        const y = list.contentY
        cfg_items = JSON.stringify(copy)
        list.forceLayout()
        list.contentY = Math.max(list.originY, Math.min(y, list.originY + list.contentHeight - list.height))
    }
    function add(item) {
        change(l => l.push(item))
        list.positionViewAtEnd()
    }
    function move(from, to) { change(l => l.splice(to, 0, l.splice(from, 1)[0])) }
    function editItem(index) {
        editor.index = index
        const it = index < 0 ? { name: "", icon: "system-run", type: "command", target: "" } : items[index]
        editor.type = it.type
        nameField.text = it.name
        targetField.text = it.target
        editor.iconName = it.icon
        editor.open()
    }

    header: ColumnLayout {
        Kirigami.FormLayout {
            RowLayout {
                Kirigami.FormData.label: i18n("Button text:")
                QQC2.TextField {
                    text: page.cfg_label
                    placeholderText: Plasmoid.title
                    onTextEdited: page.cfg_label = text
                }
                QQC2.Button {
                    icon.name: page.cfg_icon
                    text: page.cfg_icon ? i18n("Change Icon…") : i18n("Use Icon Instead…")
                    onClicked: buttonIconDialog.open()
                }
                QQC2.ToolButton {
                    icon.name: "edit-clear"
                    enabled: page.cfg_icon !== ""
                    Accessible.name: i18n("Show text instead of an icon")
                    QQC2.ToolTip.text: Accessible.name
                    QQC2.ToolTip.visible: hovered
                    onClicked: page.cfg_icon = ""
                }
            }
        }
        RowLayout {
            QQC2.Button { text: i18n("Add Program…"); icon.name: "list-add"; onClicked: picker.open() }
            QQC2.Button { text: i18n("Add Folder…"); icon.name: "folder-new"; onClicked: folderDialog.open() }
            QQC2.Button { text: i18n("Add Command…"); icon.name: "system-run"; onClicked: page.editItem(-1) }
            QQC2.Button {
                text: i18n("Add System Option")
                icon.name: "system-shutdown"
                down: pressed || presetMenu.visible
                onClicked: presetMenu.popup(this, 0, height)
                QQC2.Menu {
                    id: presetMenu
                    Repeater {
                        model: page.presets
                        QQC2.MenuItem {
                            required property var modelData
                            text: modelData.name
                            icon.name: modelData.icon
                            onTriggered: page.add(modelData)
                        }
                    }
                }
            }
        }
    }

    view: ListView {
        id: list
        clip: true
        model: page.items
        delegate: QQC2.ItemDelegate {
            id: row
            required property var modelData
            required property int index
            width: ListView.view.width
            onDoubleClicked: page.editItem(index)
            contentItem: RowLayout {
                Kirigami.Icon { source: row.modelData.icon; implicitWidth: Kirigami.Units.iconSizes.smallMedium; implicitHeight: implicitWidth }
                QQC2.Label { text: row.modelData.name; textFormat: Text.PlainText; elide: Text.ElideRight; Layout.fillWidth: true }
                QQC2.ToolButton { icon.name: "go-up"; enabled: row.index > 0; Accessible.name: i18n("Move up"); onClicked: page.move(row.index, row.index - 1) }
                QQC2.ToolButton { icon.name: "go-down"; enabled: row.index < page.items.length - 1; Accessible.name: i18n("Move down"); onClicked: page.move(row.index, row.index + 1) }
                QQC2.ToolButton { icon.name: "document-edit"; Accessible.name: i18n("Edit"); onClicked: page.editItem(row.index) }
                QQC2.ToolButton { icon.name: "edit-delete-remove"; Accessible.name: i18n("Remove"); onClicked: page.change(l => l.splice(row.index, 1)) }
            }
        }
    }

    FolderDialog {
        id: folderDialog
        onAccepted: {
            const path = decodeURIComponent(selectedFolder.toString().replace(/^file:\/\//, ""))
            const name = path.replace(/\/+$/, "").split("/").pop() || "/"
            const known = { downloads: "folder-download", documents: "folder-documents", music: "folder-music", pictures: "folder-pictures", videos: "folder-videos", desktop: "user-desktop" }
            page.add({ name: name, icon: known[name.toLowerCase()] || "folder", type: "folder", target: path })
        }
    }

    P5Support.DataSource {
        id: apps
        engine: "apps"
        property var all: []
        // Reads the installed programs once, when the picker opens.
        function load() {
            connectedSources = sources.filter(s => s.endsWith(".desktop"))
            all = connectedSources.map(s => Object.assign({ id: s }, data[s]))
                .filter(a => a.name && a.display !== false)
                .sort((a, b) => a.name.localeCompare(b.name))
        }
    }

    Kirigami.Dialog {
        id: picker
        title: i18n("Add Program")
        standardButtons: QQC2.Dialog.Close
        preferredWidth: Kirigami.Units.gridUnit * 22
        preferredHeight: Kirigami.Units.gridUnit * 22
        onOpened: { apps.load(); search.text = ""; search.forceActiveFocus() }
        header: Kirigami.SearchField { id: search }
        ListView {
            id: appList
            clip: true
            implicitHeight: Kirigami.Units.gridUnit * 18
            model: apps.all.filter(a => a.name.toLowerCase().includes(search.text.toLowerCase()))
            delegate: QQC2.ItemDelegate {
                required property var modelData
                width: ListView.view.width
                text: modelData.name
                icon.name: modelData.iconName
                onClicked: {
                    // kstart wants the file name. The id differs for programs in subfolders, such as Wine's.
                    const file = (modelData.entryPath || modelData.id).split("/").pop()
                    page.add({ name: modelData.name, icon: modelData.iconName, type: "app", target: file })
                    picker.close()
                }
            }
        }
    }

    KIconThemes.IconDialog {
        id: buttonIconDialog
        onIconNameChanged: name => { if (name) page.cfg_icon = name }
    }

    KIconThemes.IconDialog {
        id: iconDialog
        onIconNameChanged: name => { if (name) editor.iconName = name }
    }

    Kirigami.Dialog {
        id: editor
        property int index: -1
        property string type
        property string iconName
        title: index < 0 ? i18n("Add Command") : i18n("Edit Entry")
        padding: Kirigami.Units.largeSpacing
        standardButtons: QQC2.Dialog.Ok | QQC2.Dialog.Cancel
        readonly property bool complete: nameField.text.trim() !== "" && targetField.text.trim() !== ""
        function updateOk() {
            const ok = standardButton(QQC2.Dialog.Ok)
            if (ok) ok.enabled = complete
        }
        onCompleteChanged: updateOk()
        onOpened: updateOk()
        onAccepted: {
            const it = { name: nameField.text, icon: iconName, type: type, target: targetField.text }
            page.change(l => index < 0 ? l.push(it) : l.splice(index, 1, it))
        }
        Kirigami.FormLayout {
            QQC2.TextField { id: nameField; Kirigami.FormData.label: i18n("Name:") }
            QQC2.TextField {
                id: targetField
                Kirigami.FormData.label: editor.type === "folder" ? i18n("Folder:") : editor.type === "app" ? i18n("Program:") : i18n("Command:")
            }
            QQC2.Button { Kirigami.FormData.label: i18n("Icon:"); icon.name: editor.iconName; text: i18n("Choose…"); onClicked: iconDialog.open() }
        }
    }
}
