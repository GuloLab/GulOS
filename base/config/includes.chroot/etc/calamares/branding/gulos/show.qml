import QtQuick 2.0
import calamares.slideshow 1.0

Presentation {
    Slide {
        Rectangle {
            anchors.fill: parent
            color: "#0B0C0E"

            Column {
                anchors.centerIn: parent
                spacing: 18

                Image {
                    source: "logo.png"
                    width: 200
                    height: 200
                    anchors.horizontalCenter: parent.horizontalCenter
                    fillMode: Image.PreserveAspectFit
                }

                Text {
                    text: "@GULOS_NAME@"
                    color: "#F4F5F7"
                    font.pixelSize: 28
                    font.bold: true
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Rectangle {
                    width: 140
                    height: 3
                    radius: 1.5
                    color: "@GULOS_ACCENT@"
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Text {
                    text: "@GULOS_TAGLINE@"
                    color: "#9AA2B0"
                    font.pixelSize: 13
                    font.letterSpacing: 1.5
                    anchors.horizontalCenter: parent.horizontalCenter
                }
            }
        }
    }
}
