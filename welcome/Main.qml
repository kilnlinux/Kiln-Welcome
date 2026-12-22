// Kiln Welcome: a short tour over a 3D Mars that turns to a new landmark on
// every slide, then setup. Every button opens a real tool.
// Look: the Kiln desktop's glass, minimal, Material 3 style (Kiln-Linux
// DECISIONS.md): a glass card over the globe, sentence case, one typeface.
// Map: NASA / JPL / USGS Viking MDIM 2.1 colour mosaic (public domain).
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Effects
import QtQuick.Layouts

ApplicationWindow {
    id: win
    width: 1000
    height: 640
    minimumWidth: 760
    minimumHeight: 560
    visible: true
    title: "Welcome to Kiln Linux"
    color: "#140b07"
    // Instrument Sans ships in /usr/share/fonts/kiln; without it the default sans is used.
    font.family: "Instrument Sans"

    // Kiln palette: Material 3 tones from the Kiln logo orange (Kiln-Linux scripts/palette.py).
    readonly property color text1: "#fff4ee"
    readonly property color text2: "#d6b8ac"
    readonly property color primary: "#ffb599"
    readonly property color textOnPrimary: "#5a1b00"
    readonly property color container: Qt.rgba(1, 0.63, 0.47, 0.22)       // tonal buttons
    readonly property color containerHover: Qt.rgba(1, 0.63, 0.47, 0.32)
    readonly property color textOnContainer: "#ffe2d4"
    readonly property color cardFill: Qt.rgba(1, 0.94, 0.91, 0.07)        // rows inside the glass
    readonly property color cardBorder: Qt.rgba(1, 0.86, 0.78, 0.07)
    readonly property color outline: Qt.rgba(1, 0.82, 0.75, 0.22)
    readonly property color glassBorder: Qt.rgba(1, 0.86, 0.78, 0.14)

    readonly property var install: ({ label: "Install Kiln", program: "sudo", args: ["-E", "calamares"] })

    // One slide each. place/lat/lon: the landmark the globe turns to (degrees east).
    readonly property var slides: [
        { title: "Welcome to Kiln",
          body: runner.live
              ? "Look around for as long as you like. Nothing on this computer changes until you install and confirm."
              : "Your system is ready. A minute on how Kiln works, then a couple of things to set up.",
          place: "Valles Marineris", lat: -13.9, lon: -59.2 },
        { title: "Everything in one place",
          body: "Apps, modules, kernels and updates live in Kiln Hub. It shows what a change will do before it asks for your password.",
          action: { label: "Open Kiln Hub", program: "kiln-hub", args: [] },
          place: "Tharsis Montes", lat: 1.0, lon: -112.0 },
        { title: "Whole features, one switch",
          body: "Gaming, printing, containers, virtualization: turn a module on and Kiln installs and sets up everything it needs. Turn it off and only what it added goes away.",
          action: { label: "Browse modules", program: "kiln-hub", args: ["--tab", "modules"] },
          place: "Olympus Mons", lat: 18.65, lon: -133.8 },
        { title: "Updates on your terms",
          body: "Kiln checks every day and tells you when updates are ready. Nothing installs by itself: you choose when, from Kiln Hub.",
          action: runner.live ? null : { label: "Check for updates", program: "kiln-hub", args: ["--tab", "updates"] },
          place: "Jezero Crater", lat: 18.4, lon: 77.5 },
        { title: "Power when you want it",
          body: "Switch between Power Saver, Balanced and Performance from the battery icon in the top bar, or with kilnctl profile set.",
          place: "Gale Crater", lat: -5.4, lon: 137.8 },
        { title: "Make it yours",
          body: "Set up your screens and pick a look. You can come back to all of this later in System Settings.",
          setup: true,
          place: "Hellas Planitia", lat: -42.4, lon: 70.5 }
    ]
    property int index: 0
    readonly property var slide: slides[index]
    readonly property bool last: index === slides.length - 1

    function start(program, args) {
        failed.text = runner.launch(program, args) ? "" : "Could not start " + program + "."
    }
    function go(i) {
        index = Math.max(0, Math.min(slides.length - 1, i))
        failed.text = ""
    }
    function next() {
        if (!last) go(index + 1)
        else if (runner.live) start(install.program, install.args)
        else Qt.quit()
    }

    // Turn the shortest way round to the landmark.
    property real lon: slides[0].lon
    property real lat: slides[0].lat
    onIndexChanged: {
        let d = ((slide.lon - lon) % 360 + 540) % 360 - 180
        lon += d
        lat = slide.lat
    }
    Behavior on lon { NumberAnimation { duration: 1600; easing.type: Easing.InOutCubic } }
    Behavior on lat { NumberAnimation { duration: 1600; easing.type: Easing.InOutCubic } }

    Shortcut { sequence: "Right"; onActivated: win.go(win.index + 1) }
    Shortcut { sequence: "Left"; onActivated: win.go(win.index - 1) }
    Shortcut { sequence: "Escape"; onActivated: Qt.quit() }

    component FocusRing: Rectangle {
        anchors.fill: parent
        anchors.margins: -3
        radius: parent.radius + 3
        color: "transparent"
        border { width: 2; color: win.primary }
    }

    // Buttons. Filled: the main action. Tonal: actions on a slide. Outlined: Back.
    component PillButton: Button {
        id: b
        property string kind: "tonal"   // filled | tonal | outlined
        implicitHeight: 40
        leftPadding: 20
        rightPadding: 20
        font.pixelSize: 14
        font.weight: Font.DemiBold
        contentItem: Label {
            text: b.text
            font: b.font
            color: b.kind === "filled" ? win.textOnPrimary : b.kind === "tonal" ? win.textOnContainer : win.text1
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        background: Rectangle {
            radius: height / 2
            color: b.kind === "filled" ? (b.down ? Qt.darker(win.primary, 1.12) : b.hovered ? Qt.lighter(win.primary, 1.06) : win.primary)
                 : b.kind === "tonal" ? (b.hovered || b.down ? win.containerHover : win.container)
                 : (b.hovered ? win.cardFill : "transparent")
            border { width: b.kind === "outlined" ? 1 : 0; color: win.outline }
            FocusRing { visible: b.visualFocus }
        }
    }

    // The scene behind the glass: a warm glow and the planet, large, on the right,
    // partly beyond the window edge.
    Item {
        id: scene
        anchors.fill: parent
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#1c110b" }
                GradientStop { position: 1.0; color: "#0e0705" }
            }
        }
        Image { id: map; source: "mars.jpg"; mipmap: true; visible: false; asynchronous: true }
        ShaderEffect {
            id: globe
            width: Math.min(win.height * 1.25, win.width * 0.9)
            height: width
            x: win.width - width * 0.70
            y: (win.height - height) / 2 + win.height * 0.08
            property variant map: map
            property real centerLon: win.lon * Math.PI / 180
            property real centerLat: win.lat * Math.PI / 180
            fragmentShader: "globe.frag.qsb"
            visible: map.status === Image.Ready
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 900 } }
        }
    }

    // Glass: the scene blurred behind the card, cut to the card's shape.
    Item {
        id: cardMask
        anchors.fill: parent
        visible: false
        layer.enabled: true
        Rectangle { x: card.x; y: card.y; width: card.width; height: card.height; radius: card.radius }
    }
    MultiEffect {
        anchors.fill: parent
        source: scene
        autoPaddingEnabled: false
        blurEnabled: true
        blurMax: 48
        blur: 1.0
        saturation: 0.4
        maskEnabled: true
        maskSource: cardMask
    }

    Rectangle {
        id: card
        x: 24
        y: 24
        width: Math.min(480, win.width * 0.52)
        height: win.height - 48
        radius: 28
        color: Qt.rgba(0.11, 0.055, 0.047, 0.42)
        border { width: 1; color: win.glassBorder }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 32
            spacing: 0

            RowLayout {
                spacing: 10
                Image {
                    source: "file:///usr/share/icons/hicolor/scalable/apps/kiln.svg"
                    sourceSize: Qt.size(28, 28)
                    Layout.preferredWidth: 28
                    Layout.preferredHeight: 28
                }
                Label { text: "Kiln Linux"; color: win.text1; font.pixelSize: 15; font.weight: Font.DemiBold }
                Label { text: "Mars"; color: win.text2; font.pixelSize: 13 }
            }

            // Slide text: fades and slides in on every change.
            ColumnLayout {
                id: text
                Layout.fillWidth: true
                Layout.topMargin: 40
                spacing: 0
                opacity: 1
                transform: Translate { id: shift }
                Label {
                    text: win.slide.title
                    color: win.text1
                    font.pixelSize: 34
                    font.weight: Font.DemiBold
                    wrapMode: Text.Wrap
                    Layout.fillWidth: true
                }
                Label {
                    text: win.slide.body
                    color: win.text2
                    font.pixelSize: 15
                    lineHeight: 1.3
                    wrapMode: Text.Wrap
                    Layout.fillWidth: true
                    Layout.topMargin: 14
                }
                PillButton {
                    visible: !!win.slide.action
                    text: win.slide.action ? win.slide.action.label : ""
                    Layout.topMargin: 22
                    onClicked: win.start(win.slide.action.program, win.slide.action.args)
                }
                // Live system, first slide: the tour is optional.
                PillButton {
                    visible: runner.live && win.index === 0
                    text: "Take the tour"
                    Layout.topMargin: 22
                    onClicked: win.go(1)
                }
                ColumnLayout {
                    visible: !!win.slide.setup
                    Layout.fillWidth: true
                    Layout.topMargin: 22
                    spacing: 8
                    Repeater {
                        model: [
                            { label: "Displays", detail: "Resolution, refresh rate, scaling", program: "kcmshell6", args: ["kcm_kscreen"] },
                            { label: "Appearance", detail: "Light or dark, colours, fonts", program: "systemsettings", args: ["kcm_lookandfeel"] }
                        ]
                        delegate: ItemDelegate {
                            id: row
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.preferredHeight: 60
                            leftPadding: 18
                            rightPadding: 18
                            background: Rectangle {
                                radius: 20
                                color: row.hovered ? Qt.rgba(1, 0.94, 0.91, 0.11) : win.cardFill
                                border { width: 1; color: win.cardBorder }
                                FocusRing { visible: row.visualFocus }
                            }
                            contentItem: RowLayout {
                                ColumnLayout {
                                    spacing: 2
                                    Layout.fillWidth: true
                                    Label { text: row.modelData.label; color: win.text1; font.pixelSize: 14; font.weight: Font.DemiBold }
                                    Label { text: row.modelData.detail; color: win.text2; font.pixelSize: 12 }
                                }
                                Label { text: "›"; color: row.hovered ? win.primary : win.text2; font.pixelSize: 22 }
                            }
                            onClicked: win.start(modelData.program, modelData.args)
                        }
                    }
                    CheckBox {
                        id: atLogin
                        visible: !runner.live
                        checked: runner.autostart()
                        onToggled: runner.setAutostart(checked)
                        Layout.topMargin: 8
                        leftPadding: 4
                        spacing: 10
                        indicator: Rectangle {
                            x: atLogin.leftPadding
                            y: (atLogin.height - height) / 2
                            implicitWidth: 18
                            implicitHeight: 18
                            radius: 6
                            color: atLogin.checked ? win.primary : "transparent"
                            border { width: atLogin.checked ? 0 : 1.5; color: win.text2 }
                            FocusRing { visible: atLogin.visualFocus }
                            Label { anchors.centerIn: parent; text: "✓"; visible: atLogin.checked; color: win.textOnPrimary; font.pixelSize: 12; font.bold: true }
                        }
                        contentItem: Label { text: "Show this at login"; color: win.text2; font.pixelSize: 13; leftPadding: atLogin.indicator.width + atLogin.spacing; verticalAlignment: Text.AlignVCenter }
                    }
                }
                Label { id: failed; color: win.primary; visible: text !== ""; Layout.topMargin: 12 }
            }
            SequentialAnimation {
                id: textIn
                NumberAnimation { target: text; property: "opacity"; to: 0; duration: 0 }
                ParallelAnimation {
                    NumberAnimation { target: text; property: "opacity"; to: 1; duration: 600; easing.type: Easing.OutCubic }
                    NumberAnimation { target: shift; property: "x"; from: 24; to: 0; duration: 600; easing.type: Easing.OutCubic }
                }
            }
            Connections { target: win; function onIndexChanged() { textIn.restart() } }

            Item { Layout.fillHeight: true }

            RowLayout {
                Layout.fillWidth: true
                spacing: 12
                PillButton {
                    kind: "outlined"
                    text: "Back"
                    visible: win.index > 0
                    onClicked: win.go(win.index - 1)
                }
                Item { Layout.fillWidth: true }
                Row {
                    spacing: 6
                    Repeater {
                        model: win.slides.length
                        delegate: Rectangle {
                            required property int index
                            width: index === win.index ? 22 : 8
                            height: 8
                            radius: 4
                            color: index === win.index ? win.primary : Qt.rgba(1, 0.86, 0.78, 0.28)
                            Behavior on width { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
                            MouseArea { anchors.fill: parent; anchors.margins: -3; cursorShape: Qt.PointingHandCursor; onClicked: win.go(parent.index) }
                        }
                    }
                }
                Item { Layout.fillWidth: true }
                PillButton {
                    id: mainButton
                    kind: "filled"
                    text: win.last ? (runner.live ? "Install Kiln" : "Done")
                        : win.index === 0 ? (runner.live ? "Install Kiln" : "Get started") : "Next"
                    onClicked: (runner.live && win.index === 0) ? win.start(win.install.program, win.install.args) : win.next()
                }
            }
        }
    }

    // Close, top right over the planet.
    Button {
        id: closeBtn
        anchors { top: parent.top; right: parent.right; margins: 24 }
        Accessible.name: "Close"
        onClicked: Qt.quit()
        contentItem: Label { text: "✕"; color: win.text1; font.pixelSize: 13; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
        background: Rectangle {
            implicitWidth: 36; implicitHeight: 36; radius: 18
            color: closeBtn.hovered ? Qt.rgba(0.11, 0.055, 0.047, 0.75) : Qt.rgba(0.11, 0.055, 0.047, 0.5)
            border { width: 1; color: win.glassBorder }
            FocusRing { visible: closeBtn.visualFocus }
        }
    }

    // Where the globe is pointing: a chip, bottom right.
    Rectangle {
        anchors { right: parent.right; bottom: parent.bottom; margins: 24 }
        width: placeLabel.implicitWidth + 28
        height: 30
        radius: 15
        color: Qt.rgba(0.11, 0.055, 0.047, 0.5)
        border { width: 1; color: win.outline }
        Label {
            id: placeLabel
            anchors.centerIn: parent
            text: win.slide.place + " · " + Math.abs(win.slide.lat).toFixed(1) + "° " + (win.slide.lat >= 0 ? "N" : "S")
                  + ", " + ((win.slide.lon + 360) % 360).toFixed(1) + "° E"
            color: win.text2
            font.pixelSize: 12
        }
    }
}
