import QtQuick 2.15
import QtQuick.Controls 2.5
import org.kde.plasma.plasmoid 2.0
import org.kde.plasma.core 2.0 as PlasmaCore
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.videokit.monitor 1.0 as VideoKit

PlasmoidItem {
    id: root

    // Define the StatusNotifierItem
    PlasmaCore.DataSource {
        id: statusNotifier
        engine: "statusnotifieritem"
        connectedSources: ["org.kde.videokit.monitor"]
        onSourceAdded: {
            if (source === "org.kde.videokit.monitor") {
                connectSource(source)
            }
        }
    }


    property int totalFrames: 0
    property int currentFrame: 0
    property bool wasActive: false

    Timer {
        id: updateTimer
        interval: 5000
        running: true
        repeat: true
        onTriggered:
        {
            let isActive = ffmpegMon.isActive()
            if (isActive)
            {
                if (!wasActive)
                {
                    let loaded = ffmpegMon.loadMetadata()
                    totalFrames = ffmpegMon.getValueInt("frames")
                    input = ffmpegMon.getNameInput ()
                    queue = ffmpegMon.transcodeQueueLength()
                    //console.log(`Metadata loaded: ${loaded}, totalFrames: ${totalFrames}`)
                    plasmoid.status = PlasmaCore.Types.ActiveStatus
                    wasActive = true
                    root.isActive = true
                }
                currentFrame = ffmpegMon.getCurrentFrame ()
            }
            else
            {
                if (wasActive)
                {
                    plasmoid.status = PlasmaCore.Types.PassiveStatus  // hide to overflow
                    root.isActive = false
                }
                wasActive = false
                totalFrames = 0
                currentFrame = 0
                queue=0
                input = ""
                //console.log(`isActive: ${isActive}, reset totalFrames and currentFrame`)
            }

        }
    }
    // Explicitly allow compact and full representations
    preferredRepresentation: compactRepresentation
    switchWidth: 200
    switchHeight: 100

    property string input:""
    property int    queue: 0
    property bool isActive: false // Set this based on FFmpeg process state


    Plasmoid.status: isActive ? PlasmaCore.Types.ActiveStatus : PlasmaCore.Types.PassiveStatus


    // Icon for the system tray
    Plasmoid.icon: "media-playback-start"

    Component.onCompleted: {
        plasmoid.currentRepresentation = compactRepresentation
        plasmoid.status = PlasmaCore.Types.PassiveStatus
    }

    VideoKit.FFmpegMon {
        id: ffmpegMon
    }

    compactRepresentation: Rectangle {
        id: rootRect
        implicitWidth: 32
        implicitHeight: 32
        color: "black"  // solid black background

        PlasmaComponents.Label {
            text: root.isActive ? "Encoding..." : "Idle"
        }

        Rectangle {
            id: progressBar
            height: rootRect.height / 4
            width: rootRect.width * (root.totalFrames > 0 ? root.currentFrame / root.totalFrames : 0)
            anchors.left: rootRect.left
            //anchors.verticalCenter: rootRect.verticalCenter
            y: rootRect.height / 3 - height / 2
            color: "#4F6D7A"
            radius: height / 2
        }

        Text {
            id: tinyNumber
            text: queue
            font.pixelSize: 12
            color: "lightgray"
            anchors.horizontalCenter: parent.horizontalCenter
            y: rootRect.height * 0.5
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            width: rootRect.width
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.expanded = true
        }
    }


    fullRepresentation: Rectangle {
        implicitWidth: 300
        implicitHeight: 100
        color: "lightgray"
        border.color: "black"
        border.width: 0
        radius: 0

        Column {
            anchors.fill: parent
            anchors.margins: 5
            spacing: 5

            ProgressBar {
                id: progressBar
                width: parent.width
                height: 30
                from: 0
                to: root.totalFrames
                value: root.currentFrame
                visible: root.totalFrames > 0
            }

            Text {
                id: statusText
                width: parent.width
                height: 20
                //text: root.totalFrames > 0 ? `Transcoding: ${root.currentFrame}/${root.totalFrames} frames` : "No transcoding active"
                //text: root.totalFrames > 0 ? root.input : "No transcoding active"
                text: input
                color: "black"
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.expanded = false
        }
    }

}
