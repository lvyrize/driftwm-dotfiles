import QtQuick

// One state of the island. Fades in after the island has started growing,
// fades out quickly when leaving.
// Put the contents in `body: Component { Column { ... } }` to build them only while the page
// is open (and throw them away after it fades out): keeps the shell's memory down.
Item {
    id: pg
    property bool shown: false
    property int pad: 12
    default property alias content: col.data
    property Component body: null
    implicitHeight: col.implicitHeight + pad * 2
    height: implicitHeight
    visible: opacity > 0
    enabled: shown
    opacity: 0
    Component.onCompleted: opacity = shown ? 1 : 0
    onShownChanged: {
        anim.stop()
        pause.duration = shown ? 200 : 0
        fade.to = shown ? 1 : 0
        fade.duration = shown ? 380 : 150
        anim.start()
    }
    SequentialAnimation {
        id: anim
        PauseAnimation { id: pause }
        NumberAnimation { id: fade; target: pg; property: "opacity"; easing.type: Easing.InOutQuad }
    }
    Column {
        id: col
        x: pg.pad
        y: pg.pad
        width: pg.width - pg.pad * 2
        spacing: 6
        Loader {
            width: parent.width
            active: pg.body !== null && (pg.shown || pg.opacity > 0)
            sourceComponent: pg.body
        }
    }
}
