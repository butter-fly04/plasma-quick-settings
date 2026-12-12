/*
    SPDX-License-Identifier: GPL-2.0-or-later

    Disks & Devices detail page.  Mirrors the stock devicenotifier applet:

      - a list of attached removable devices (USB sticks, SD cards, MTP
        players) from the same Solid backends the stock applet uses
      - each row shows the device's icon, description, mount state, and
        free space
      - clicking a mounted device opens it in the file manager; clicking an
        unmounted device mounts it
      - the mount/unmount/eject button runs the corresponding Solid operation
      - a "Safely Remove All" button appears when more than one device is
        mounted, just like the stock applet's heading button

    All state lives in backends/DevicesBackend.qml.  This file only renders
    the plain `devices` array and forwards user actions back to it.
*/
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: page

    required property var backend

    spacing: Kirigami.Units.smallSpacing

    function stateText(state) {
        if (state === 1)
            return i18n("Accessing…")
        if (state === 2)
            return i18n("Removing…")
        if (state > 2)
            return i18n("Don't unplug yet! Files are still being transferred…")
        return ""
    }

    function rowSubtitle(device) {
        const state = stateText(device.state || 0)
        if (state.length > 0)
            return state
        if (device.freeSpaceText.length > 0 && device.sizeText.length > 0)
            return i18n("%1 free of %2", device.freeSpaceText, device.sizeText)
        if (device.sizeText.length > 0)
            return device.sizeText
        return ""
    }

    RowLayout {
        Layout.fillWidth: true
        PlasmaComponents3.Label {
            text: i18n("Attached devices")
            font.bold: true
            Layout.fillWidth: true
        }
        PlasmaComponents3.ToolButton {
            icon.name: "configure"
            PlasmaComponents3.ToolTip.text: i18n("Device Auto-Mount settings…")
            PlasmaComponents3.ToolTip.visible: hovered
            onClicked: page.backend.openDevicesSettings()
        }
    }

    // Wrapped in a plain Item for the same reason as the Wi-Fi page: a nested
    // layout placeholder otherwise pushes the header/footer towards the middle.
    Item {
        visible: page.backend.devicesCount === 0
        Layout.fillWidth: true
        Layout.fillHeight: true

        Kirigami.PlaceholderMessage {
            anchors.centerIn: parent
            width: parent.width
            icon.name: "drive-removable-media-symbolic"
            text: i18n("No removable devices attached")
        }
    }

    // The popup's own ScrollView already scrolls this page, so the list is a
    // plain ListView without a nested ScrollView (avoids the empty top gap).
    ListView {
        id: deviceList
        visible: page.backend.devicesCount > 0
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        spacing: Kirigami.Units.smallSpacing / 2
        model: page.backend.devicesModel

        delegate: PlasmaComponents3.ItemDelegate {
            id: row

            required property var modelData

            readonly property bool busy: (modelData.state || 0) !== 0
            readonly property bool isOptical: (modelData.types || []).indexOf("OpticalDisc") !== -1

            width: ListView.view.width
            onClicked: page.backend.deviceTriggerDefault(row.modelData)

            contentItem: RowLayout {
                spacing: Kirigami.Units.largeSpacing

                Kirigami.Icon {
                    isMask: true
                    color: Kirigami.Theme.textColor
                    source: (row.modelData.icon || "") || "drive-removable-media"
                    fallback: "drive-removable-media"
                    Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                    Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
                    opacity: row.busy ? 0.4 : 1
                }

                ColumnLayout {
                    spacing: 0
                    Layout.fillWidth: true

                    PlasmaComponents3.Label {
                        text: row.modelData.description
                        font.bold: row.modelData.mounted
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }

                    PlasmaComponents3.Label {
                        visible: text.length > 0
                        text: page.rowSubtitle(row.modelData)
                        opacity: 0.7
                        font.pointSize: Kirigami.Theme.smallFont.pointSize
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }

                PlasmaComponents3.BusyIndicator {
                    visible: row.busy
                    running: visible
                    Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                    Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
                }

                PlasmaComponents3.ToolButton {
                    visible: !row.busy
                    icon.name: row.modelData.mounted ? "media-eject" : "media-mount"
                    PlasmaComponents3.ToolTip.text: row.modelData.mounted
                        ? (row.isOptical ? i18n("Eject") : i18n("Safely remove"))
                        : i18n("Mount")
                    PlasmaComponents3.ToolTip.visible: hovered
                    onClicked: page.backend.deviceTriggerAction(row.modelData)
                }
            }
        }
    }

    PlasmaComponents3.Button {
        text: i18n("Safely Remove All")
        icon.name: "media-eject"
        Layout.alignment: Qt.AlignRight
        visible: page.backend.devicesMountedCount > 1
        onClicked: page.backend.deviceUnmountAll()
    }
}
