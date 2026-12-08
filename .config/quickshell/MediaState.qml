pragma Singleton
import Quickshell
import Quickshell.Services.Mpris
import QtQuick

// Picks which MPRIS player to show: the one you pinned in the popout
// (as long as nothing else is playing), otherwise whatever is playing.
Singleton {
    id: root
    readonly property var players: Mpris.players.values
    property var pinned: null

    readonly property var player: {
        const list = players;
        const pinnedOk = pinned && list.indexOf(pinned) >= 0;
        if (pinnedOk && pinned.isPlaying) return pinned;
        const playing = list.find(p => p.isPlaying);
        if (playing) return playing;
        if (pinnedOk) return pinned;
        return list.length ? list[0] : null;
    }

    readonly property bool playing: player?.isPlaying ?? false
    readonly property string title: player?.trackTitle ?? ""

    function niceName(p) {
        const id = (p?.identity ?? "").toLowerCase();
        if (id.includes("firefox")) return "firefox";
        if (id.includes("tor browser")) return "tor";
        if (id.includes("music player daemon") || id.includes("mpd")) return "mpd";
        return id || "player";
    }
}
