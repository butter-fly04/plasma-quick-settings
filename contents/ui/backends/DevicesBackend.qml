/*
    SPDX-License-Identifier: GPL-2.0-or-later

    Removable-device state, built on the same Plasma data engines the stock
    devicenotifier applet has always used:

      - "hotplug"     discovers Solid device UDIs and the actions available
                      for each device (the same predicate .desktop actions).
      - "soliddevice" exposes each device's properties (Description, Icon,
                      Removable, Accessible, Free Space Text, Size Text, State,
                      File Path, Device Types, Emblems …) and the mount /
                      unmount / eject operations.

    The 6.x devicenotifier applet wraps these in a C++ `DeviceFilterControl`
    module, but that module is private to the stock applet and is not
    importable from another plasmoid ("module … is not installed").  Using the
    data engines directly gives us the same devices and operations without a
    private dependency.

    The tile/page only cares about the small `devices` array we build here, so
    if Plasma ever changes the engine payload again only this file changes.
*/
import QtQuick
import org.kde.plasma.plasma5support as P5Support

Item {
    id: root
    visible: false

    // The Solid data engines ship with Plasma5Support, so the feature is
    // always available.  If an engine is missing the list simply stays empty.
    readonly property bool available: true

    // New array on every rebuild so QML bindings (tile count, ListView) update.
    property var devices: []
    readonly property int count: devices.length
    readonly property int mountedCount: {
        let n = 0
        for (let i = 0; i < devices.length; i++) {
            if (devices[i].mounted)
                n++
        }
        return n
    }
    readonly property var model: devices

    readonly property string subtitle: {
        if (count === 0)
            return i18n("No devices")
        return i18np("One device attached", "%1 devices attached", count)
    }

    // ------------------------------------------------- device discovery
    P5Support.DataSource {
        id: hotplug
        engine: "hotplug"
        interval: 0
        connectedSources: sources

        onSourceAdded: (source) => {
            // The hotplug source only emits its payload after a connect.
            disconnectSource(source)
            connectSource(source)
            if (sd.data[source] === undefined)
                sd.connectSource(source)
            root.scheduleRebuild()
        }
        onSourceRemoved: (source) => {
            disconnectSource(source)
            root.scheduleRebuild()
        }
        onNewData: (sourceName, data) => {
            if (sd.data[sourceName] === undefined)
                sd.connectSource(sourceName)
            root.scheduleRebuild()
        }
    }

    // ------------------------------------------------- device properties
    P5Support.DataSource {
        id: sd
        engine: "soliddevice"
        interval: 0
        connectedSources: []

        onNewData: () => root.scheduleRebuild()
        onDataChanged: () => root.scheduleRebuild()
        onSourceRemoved: (source) => {
            disconnectSource(source)
            root.scheduleRebuild()
        }
    }

    // Mount/unmount/removal arrives as a burst of data changes; coalesce it.
    Timer {
        id: rebuildTimer
        interval: 50
        repeat: false
        onTriggered: root.rebuild()
    }
    function scheduleRebuild() { rebuildTimer.restart() }

    // The old devicenotifier logic: Storage Access is mounted when Accessible;
    // an optical disc counts as mounted while it is inserted.
    function isMounted(udi) {
        const d = sd.data[udi]
        if (!d)
            return false
        const types = d["Device Types"] || []
        if (types.indexOf("Storage Access") !== -1)
            return d.Accessible === true
        return types.indexOf("Storage Volume") !== -1
            && types.indexOf("OpticalDisc") !== -1
    }

    function rebuild() {
        const list = []
        const seen = ({})
        const sources = hotplug.sources || []

        for (let i = 0; i < sources.length; i++) {
            const udi = sources[i]
            if (seen[udi])
                continue
            seen[udi] = true

            const d = sd.data[udi]
            if (!d || d.Removable !== true || d.Ignored === true)
                continue

            const types = d["Device Types"] || []
            if (types.indexOf("Storage Volume") === -1
                    && types.indexOf("Storage Access") === -1
                    && types.indexOf("Portable Media Player") === -1)
                continue

            list.push({
                udi: udi,
                description: d.Description || udi,
                icon: d.Icon || "drive-removable-media",
                mounted: isMounted(udi),
                accessible: d.Accessible === true,
                removable: true,
                types: types,
                freeSpaceText: d["Free Space Text"] || "",
                sizeText: d["Size Text"] || "",
                state: d.State || 0,
                operationResult: d["Operation result"] || 0,
                filePath: d["File Path"] || "",
                device: d.Device || "",
                emblems: d.Emblems || [],
                timestamp: d.Timestamp || ""
            })
        }

        // Newest device first, like the stock applet.
        list.sort((a, b) => {
            if (a.timestamp === b.timestamp)
                return a.description.localeCompare(b.description)
            return a.timestamp < b.timestamp ? 1 : -1
        })

        root.devices = list
    }

    // ------------------------------------------------------- operations
    function operationFor(device) {
        if (!device)
            return ""
        if (device.mounted) {
            return (device.types || []).indexOf("OpticalDisc") !== -1
                ? "eject"
                : "unmount"
        }
        return "mount"
    }

    function triggerAction(device) {
        if (!device || !device.udi)
            return
        const name = root.operationFor(device)
        if (!name)
            return
        const service = sd.serviceForSource(device.udi)
        const operation = service.operationDescription(name)
        service.startOperationCall(operation)
    }

    function openInFileManager(device) {
        if (!device)
            return
        if (device.filePath) {
            Qt.openUrlExternally("file://" + encodeURI(device.filePath))
            return
        }
        // Fallback for devices without a mount path (e.g. some MTP players).
        const service = hotplug.serviceForSource(device.udi)
        const operation = service.operationDescription("invokeAction")
        operation.predicate = "openWithFileManager.desktop"
        service.startOperationCall(operation)
    }

    function triggerDefault(device) {
        if (!device)
            return
        if (device.mounted)
            root.openInFileManager(device)
        else
            root.triggerAction(device)
    }

    function unmountAll() {
        for (let i = 0; i < root.devices.length; i++) {
            const device = root.devices[i]
            if (!device.mounted)
                continue
            const service = sd.serviceForSource(device.udi)
            const operation = service.operationDescription("unmount")
            service.startOperationCall(operation)
        }
    }

    Component.onCompleted: {
        root.rebuild()
        root.scheduleRebuild()
    }
}
