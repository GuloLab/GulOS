// Avertissement de Ghost, dans les deux langues : la page ne dépend pas de celle choisie.
import QtQuick 2.7

Rectangle {
    color: "#0B0C0E"

    Column {
        anchors.centerIn: parent
        width: Math.min(parent.width - 80, 620)
        spacing: 28

        Repeater {
            model: [
                "Ghost n'a passé aucun audit indépendant. Si votre sécurité ou votre liberté en dépendent, utilisez Tails : tails.net",
                "Ghost has had no independent audit. If your safety or your freedom depends on it, use Tails: tails.net"
            ]

            Text {
                width: parent.width
                text: modelData
                color: "#F4F5F7"
                font.pixelSize: 20
                wrapMode: Text.WordWrap
            }
        }
    }
}
