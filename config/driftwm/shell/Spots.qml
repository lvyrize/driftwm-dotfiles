pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Reads driftwm's camera and windows to know which spot (bookmark) you are on
Singleton {
    id: root
    property var bookmarks: ({})
    property string current: ""
    property var used: []
    property string _wkey: ""
    property var _wins: []

    readonly property var shown: {
        const out = []
        for (const k of Object.keys(bookmarks).sort())
            if (used.indexOf(k) >= 0 || k === current) out.push(k)
        return out.length ? out : ["1"]
    }

    function near(p, b, dx, dy) { return Math.abs(p[0] - b[0]) < dx && Math.abs(p[1] - b[1]) < dy }

    function parse(line) {
        let s
        try { const j = JSON.parse(line); s = (j.Ok || j).State } catch (e) { return }
        if (!s) return
        let cur = ""
        for (const k in bookmarks) if (near(s.camera, bookmarks[k], 900, 500)) { cur = k; break }
        if (cur !== current) current = cur
        const key = s.windows.map(w => w.position.join(",")).join(";")
        if (key !== _wkey) { _wkey = key; _wins = s.windows; recount() }
    }
    function recount() {
        const u = []
        for (const k in bookmarks)
            if (_wins.some(w => near(w.position, bookmarks[k], 1400, 800))) u.push(k)
        used = u
    }
    readonly property var names: ({ "zen": "Zen", "vesktop": "Discord", "org.vinegarhq.Sober": "Roblox", "com.anthropic.Claude": "Claude",
                                    "kitty": "Kitty", "steam": "Steam", "vex": "Vex" })
    function pretty(id) { return names[id] || (id.split(".").pop().charAt(0).toUpperCase() + id.split(".").pop().slice(1)) }
    // the window sitting at a spot: { app, title }
    function at(k) {
        const b = bookmarks[k]; if (!b) return null
        let best = null, bd = 1e9
        for (const w of _wins) {
            const d = Math.abs(w.position[0] - b[0]) + Math.abs(w.position[1] - b[1])
            if (d < bd && near(w.position, b, 1400, 800)) { bd = d; best = w }
        }
        return best ? { app: pretty(best.app_id), title: best.title } : null
    }
    function go(n) { Quickshell.execDetached([Quickshell.shellDir + "/bin/go-to-spot.sh", n]) }

    Process {
        id: sub
        running: true
        command: ["driftwm", "msg", "--json", "subscribe"]
        stdout: SplitParser { onRead: line => root.parse(line) }
        onExited: again.start()
    }
    Timer { id: again; interval: 3000; onTriggered: sub.running = true }

    Process {
        id: bm
        running: true
        command: ["driftwm", "msg", "--json", "bookmark"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { const j = JSON.parse(text); root.bookmarks = (j.Ok || j).Bookmarks; root.recount() } catch (e) {}
            }
        }
    }
    Timer { interval: 30000; running: true; repeat: true; onTriggered: bm.running = true }
}
