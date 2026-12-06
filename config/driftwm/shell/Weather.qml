pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// wttr.in, located by IP, refreshed every 30 minutes
Singleton {
    id: root
    property string temp: "--"
    property string feels: "--"
    property string desc: ""
    property string low: "--"
    property string high: "--"
    property string icon: "cloud"
    property string next: ""

    function iconFor(code, hour) {
        const c = +code, night = hour < 6 || hour >= 18
        if (c === 113) return night ? "moon" : "sun"
        if (c === 116) return night ? "cloud" : "cloud-sun"
        if ([143, 248, 260].includes(c)) return "cloud-fog"
        if ([200, 386, 389, 392, 395].includes(c)) return "cloud-lightning"
        if ([179, 182, 185, 227, 230, 317, 320, 323, 326, 329, 332, 335, 338, 350, 362, 365, 368, 371, 374, 377].includes(c)) return "cloud-snow"
        if ([176, 263, 266, 281, 284, 293, 296, 353].includes(c)) return "cloud-drizzle"
        if (c >= 299) return "cloud-rain"
        return "cloud"
    }
    function parse(text) {
        let j; try { j = JSON.parse(text) } catch (e) { return }
        const cc = j.current_condition[0], d = j.weather
        temp = String(Math.round(+cc.temp_C)); feels = String(Math.round(+cc.FeelsLikeC))
        desc = cc.weatherDesc[0].value.trim()
        low = String(Math.round(+d[0].mintempC)); high = String(Math.round(+d[0].maxtempC))
        icon = iconFor(cc.weatherCode, new Date().getHours())
        next = d.slice(1, 3).map(w => Qt.formatDate(new Date(w.date + "T12:00"), "ddd") + " " + Math.round(+w.avgtempC) + "°").join(" · ")
    }

    Process {
        id: p
        command: ["curl", "-sf", "--max-time", "15", "https://wttr.in/?format=j1"]
        stdout: StdioCollector { onStreamFinished: root.parse(text) }
    }
    Timer { interval: 1800000; running: true; repeat: true; triggeredOnStart: true; onTriggered: p.running = true }
}
