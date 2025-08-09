import QtQuick 2.15
import QtQuick.Controls 2.5
import org.kde.plasma.plasmoid 2.0
import org.kde.plasma.core 2.0 as PlasmaCore
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.videokit.monitor 1.0 as VideoKit

PlasmoidItem {
    id: root

    property int    totalFrames: 0
    property int    currentFrame: 0
    property bool   wasActive: false
    property string input:""
    property int    queue: 0
    property bool   isActive: false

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
    //preferredRepresentation: compactRepresentation

    //switchWidth: 200
    //switchHeight: 80

    Plasmoid.status: isActive ? PlasmaCore.Types.ActiveStatus : PlasmaCore.Types.PassiveStatus


    // Icon for the system tray
    Plasmoid.icon: "filmstrip"

    Component.onCompleted: {
        //plasmoid.currentRepresentation = compactRepresentation
        plasmoid.status = PlasmaCore.Types.PassiveStatus
    }

    VideoKit.FFmpegMon {
        id: ffmpegMon
    }


    compactRepresentation: Item {
        Rectangle {
            id: rootRect
            implicitWidth: 32
            implicitHeight: 32
            color: PlasmaCore.Theme.backgroundColor

            Rectangle {
                id: progressBar
                height: rootRect.height / 4
                width: rootRect.width * (root.totalFrames > 0 ? root.currentFrame / root.totalFrames : 0)
                anchors.left: rootRect.left
                y: rootRect.height / 3 - height / 2
                color: PlasmaCore.Theme.highlightColor    // theme accent
                radius: height / 2
            }

            Image {
                visible: !root.isActive
                source: "file:///usr/share/plasma/plasmoids/org.kde.videokit.monitor/contents/ui/filmstrip.svg"
                anchors.centerIn: rootRect
                fillMode: Image.PreserveAspectFit
                width: 24
                height: 24
                opacity: 0.7
            }

            Text {
                visible: root.isActive
                id: tinyNumber
                text: queue
                font.pixelSize: 12
                color: PlasmaCore.Theme.textColor
                anchors.horizontalCenter: parent.horizontalCenter
                y: rootRect.height * 0.5
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                width: rootRect.width
            }

            MouseArea {
                anchors.fill: parent
                onClicked: plasmoid.expanded = true
            }
        }
    }


    fullRepresentation: Item {

        Rectangle {
            implicitWidth: Math.max(200, statusText.paintedWidth + 10)
            implicitHeight: 200
            color: PlasmaCore.Theme.backgroundColor
            border.color: PlasmaCore.Theme.textColor
            border.width: 0
            radius: 0

            Column {
                anchors.fill: parent
                anchors.margins: 5
                spacing: 5

                PlasmaComponents.ProgressBar {
                    id: progressBar
                    width: rootRect.implicitWidth - 10 // match outer box width minus margins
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
                    text: input
                    color: PlasmaCore.Theme.textColor
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

            }

            MouseArea {
                anchors.fill: parent
                onClicked: plasmoid.expanded = false
            }
        }
    }

}
