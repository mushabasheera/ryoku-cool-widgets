pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Services.Mpris

// Picks the MPRIS player to show: the one you scrolled to, else the one playing,
// else the first. Keeps its position fresh while playing.
Item {
    id: svc
    property var pluginApi

    readonly property var players: Mpris.players ? Mpris.players.values.filter(p => p.identity !== "playerctld") : []
    property string pinned: ""      // dbusName chosen with the wheel
    readonly property var player: {
        const list = svc.players;
        if (list.length === 0)
            return null;
        const pin = list.find(p => p.dbusName === svc.pinned);
        if (pin)
            return pin;
        return list.find(p => p.isPlaying) || list[0];
    }
    function cycle(dir) {
        const list = svc.players;
        if (list.length < 2)
            return;
        let at = list.indexOf(svc.player);
        at = (at + (dir < 0 ? -1 : 1) + list.length) % list.length;
        svc.pinned = list[at].dbusName;
    }

    Timer {
        interval: 1000
        repeat: true
        running: svc.player !== null && svc.player.isPlaying
        onTriggered: svc.player.positionChanged()
    }
}
