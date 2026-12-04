pragma Singleton

import QtQuick
import Quickshell
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.services
import qs.modules.nexus

Singleton {
    id: root

    // Tracks the open Nexus window; null when none
    property var openWindow: null

    function create(parent: Item, props: var): void {
        // Window already open: navigate to requested page and raise
        if (root.openWindow) {
            if (props && props.initialPageIdx !== undefined)
                root.openWindow.contentItem.nState.currentPageIdx = props.initialPageIdx;
            root.openWindow.raise();
            return;
        }
        const win = nexusComp.createObject(parent ?? dummy, props);
        if (win)
            root.openWindow = win;
    }

    QtObject {
        id: dummy
    }

    Component {
        id: nexusComp

        FloatingWindow {
            id: win

            // Reset guard only if this window is the tracked one
            function clearIfCurrent(): void {
                if (root.openWindow === win)
                    root.openWindow = null;
            }

            color: Colours.tPalette.m3surface
            surfaceFormat.opaque: false

            // Clear guard on destroy (covers onClose → destroy path)
            Component.onDestruction: clearIfCurrent()

            implicitWidth: nexus.implicitWidth
            implicitHeight: nexus.implicitHeight

            minimumSize.width: contentItem.Tokens.sizes.nexus.minWidth
            minimumSize.height: contentItem.Tokens.sizes.nexus.minHeight

            contentItem.Config.screen: screen.name
            contentItem.Tokens.screen: screen.name

            title: Tr.tr("Nexus — %1").arg(PageRegistry.pages[nexus.nState.currentPageIdx].label)

            Nexus {
                id: nexus

                anchors.fill: parent
                nState.screen: win.screen
                nState.isWindow: true
                onClose: win.destroy()
            }

            Behavior on color {
                CAnim {}
            }
        }
    }
}
