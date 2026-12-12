/*
    SPDX-License-Identifier: GPL-2.0-or-later

    Wi-Fi hotspot control, copied from plasma-nm's network applet.

    The stock applet does not reimplement any of this in QML: it instantiates
    `PlasmaNM.Handler` and lets the C++ handler create/stop the hotspot through
    NetworkManager.  This file does exactly the same, so the hotspot name,
    password, AP/AdHoc selection and NetworkManager connection handling all
    come from plasma-nm instead of being duplicated here.

    References (plasma-nm v6.8.3):
      - applet/main.qml:      `PlasmaNM.Handler { id: handler }`
      - applet/Toolbar.qml:   hotspot button and its tooltips
      - libs/handler.cpp:     createHotspot() / stopHotspot()
*/
import QtQuick
import org.kde.plasma.networkmanagement as PlasmaNM

Item {
    id: root
    visible: false

    // If plasma-nm is not installed the Loader in Backend.qml stays in Error
    // state and the hotspot button is simply hidden/disabled.
    readonly property bool available: true

    readonly property bool supported: handler.hotspotSupported
    readonly property bool active: handler.hotspotActive

    // Same toggle choice as Toolbar.qml: the stored active-connection path is
    // the source of truth while a hotspot is running.
    function toggle() {
        if (PlasmaNM.Configuration.hotspotConnectionPath)
            handler.stopHotspot()
        else
            handler.createHotspot()
    }

    // This is the stock applet's backend, unchanged.
    PlasmaNM.Handler {
        id: handler
    }
}
