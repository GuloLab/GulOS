// Couche 5 du bloqueur d'écriture : icône toujours visible dans la barre, état de chaque disque en texte et en couleur,
// déverrouillage d'une destination en retapant son numéro de série. L'état vient de « gulo-blocker liste », donc de
// /sys/block/*/ro, jamais de ce que l'icône croit avoir fait. Le journal et l'annulation au débranchement sont ceux
// de gulo-blocker.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PC3
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: racine

    readonly property bool fr: Qt.locale().name.startsWith("fr")
    function t(f, e) { return fr ? f : e }

    readonly property string commandeListe: "/usr/bin/gulo-blocker liste"
    property string bloqueur: "inconnu"   // actif, partiel (commandes directes non filtrées), inactif
    property int proteges: 0
    property int ouverts: 0
    property string aOuvrir: ""           // disque dont la série est en cours de saisie
    property string message: ""
    property bool enCours: false
    readonly property bool alerte: bloqueur !== "actif" || ouverts > 0

    Plasmoid.status: PlasmaCore.Types.ActiveStatus   // jamais rangée parmi les icônes cachées
    Plasmoid.icon: alerte ? "security-low" : "security-high"
    toolTipMainText: t("Bloqueur d'écriture", "Write blocker")
    toolTipSubText: bloqueur === "inactif" ? t("DÉSACTIVÉ : aucun disque n'est protégé", "DISABLED: no disk is protected")
        : t(proteges + " disque(s) protégé(s), " + ouverts + " inscriptible(s)", proteges + " protected disk(s), " + ouverts + " writable")
          + (bloqueur === "partiel" ? t(" ; commandes directes non filtrées", "; direct commands not filtered") : "")

    ListModel { id: modele }

    P5Support.DataSource {
        id: executable
        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source)
            if (source === racine.commandeListe) racine.lire(data.stdout)
            else racine.fini(data["exit code"], data.stderr)
        }
    }
    Timer {
        interval: 2000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: executable.connectSource(racine.commandeListe)
    }

    function lire(sortie) {
        let liste = [], etat = "inconnu"
        for (const ligne of sortie.split("\n")) {
            const c = ligne.split("\t")
            if (c[0] === "bloqueur") etat = c[1]
            else if (c[0] === "disque" && c.length === 5) liste.push({ nom: c[1], taille: Number(c[2]) * 512, serie: c[3], etat: c[4] })
        }
        bloqueur = etat
        proteges = liste.filter(d => d.etat === "protege").length
        ouverts = liste.filter(d => d.etat === "inscriptible").length
        // Mêmes disques : mise à jour sur place, pour ne pas effacer une série en cours de saisie.
        if (liste.length === modele.count && liste.every((d, i) => modele.get(i).nom === d.nom)) {
            liste.forEach((d, i) => { for (const k of ["taille", "serie", "etat"]) modele.setProperty(i, k, d[k]) })
        } else {
            modele.clear()
            liste.forEach(d => modele.append(d))
        }
        if (!liste.some(d => d.nom === aOuvrir && d.etat === "protege")) aOuvrir = ""
    }

    function agir(verbe, serie) {
        // gulo-blocker ne connaît que les séries données par udev ; tout autre caractère est refusé ici.
        if (!/^[A-Za-z0-9._:-]+$/.test(serie)) {
            message = t("Série illisible ici : utilise « sudo gulo-blocker " + verbe + " » dans un terminal.",
                        "Unreadable serial: use “sudo gulo-blocker " + verbe + "” in a terminal.")
            return
        }
        enCours = true
        message = ""
        executable.connectSource("pkexec /usr/bin/gulo-blocker " + verbe + " '" + serie + "'")
    }

    function fini(code, erreur) {
        enCours = false
        if (code === 0) aOuvrir = ""
        message = code === 0 ? "" : (code === 126 || code === 127) ? t("Annulé : mot de passe non donné.", "Cancelled: no password given.")
            : (erreur || "").trim()
        executable.connectSource(commandeListe)
    }

    function taille(o) {
        return o >= 1e9 ? (o / 1e9).toLocaleString(Qt.locale(), "f", 1) + t(" Go", " GB")
            : Math.round(o / 1e6) + t(" Mo", " MB")
    }
    function libelle(etat) {
        return etat === "protege" ? t("PROTÉGÉ", "PROTECTED") : etat === "systeme" ? t("disque de GulOS", "GulOS disk")
            : t("INSCRIPTIBLE", "WRITABLE")
    }
    function couleur(etat) {
        return etat === "protege" ? Kirigami.Theme.positiveTextColor : etat === "systeme" ? Kirigami.Theme.textColor
            : Kirigami.Theme.negativeTextColor
    }

    fullRepresentation: PlasmaExtras.Representation {
        Layout.minimumWidth: Kirigami.Units.gridUnit * 26
        Layout.minimumHeight: Kirigami.Units.gridUnit * 18
        collapseMarginsHint: true
        // Pas d'en-tête : la barre des tâches affiche déjà le nom de l'applet au-dessus.

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Kirigami.Units.smallSpacing
            spacing: Kirigami.Units.smallSpacing

            PC3.Label {
                visible: racine.bloqueur !== "actif"
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                font.bold: true
                color: Kirigami.Theme.negativeTextColor
                text: racine.bloqueur === "inactif"
                    ? racine.t("BLOQUEUR DÉSACTIVÉ (gulos.blocker=0 au démarrage) : aucun disque n'est protégé.",
                               "BLOCKER DISABLED (gulos.blocker=0 at boot): no disk is protected.")
                    : racine.t("Attention : les commandes envoyées droit aux disques (hdparm, sg, nvme) ne sont pas filtrées.",
                               "Warning: commands sent straight to disks (hdparm, sg, nvme) are not filtered.")
            }

            PC3.ScrollView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                ListView {
                    id: vue
                    model: modele
                    spacing: Kirigami.Units.largeSpacing
                    clip: true
                    delegate: ColumnLayout {
                        id: ligne
                        required property string nom
                        required property real taille
                        required property string serie
                        required property string etat
                        width: vue.width
                        spacing: Kirigami.Units.smallSpacing

                        RowLayout {
                            Layout.fillWidth: true
                            Kirigami.Icon {
                                source: ligne.nom.startsWith("nvme") ? "drive-harddisk-solidstate" : "drive-harddisk"
                                implicitWidth: Kirigami.Units.iconSizes.medium
                                implicitHeight: Kirigami.Units.iconSizes.medium
                            }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 0
                                PC3.Label {
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight
                                    font.bold: true
                                    text: ligne.nom + " · " + racine.taille(ligne.taille)
                                }
                                PC3.Label {
                                    Layout.fillWidth: true
                                    elide: Text.ElideMiddle
                                    opacity: 0.7
                                    text: racine.t("Série ", "Serial ") + ligne.serie
                                }
                            }
                            PC3.Label {
                                text: racine.libelle(ligne.etat)
                                color: racine.couleur(ligne.etat)
                                font.bold: true
                            }
                            PC3.Button {
                                visible: ligne.etat !== "systeme" && racine.aOuvrir !== ligne.nom
                                enabled: !racine.enCours && racine.bloqueur !== "inactif"
                                text: ligne.etat === "protege" ? racine.t("Déverrouiller…", "Unlock…") : racine.t("Verrouiller", "Lock")
                                onClicked: {
                                    racine.message = ""
                                    if (ligne.etat === "protege") racine.aOuvrir = ligne.nom
                                    else racine.agir("verrouiller", ligne.serie)
                                }
                            }
                        }

                        RowLayout {
                            visible: racine.aOuvrir === ligne.nom
                            Layout.fillWidth: true
                            onVisibleChanged: { saisie.text = ""; if (visible) saisie.forceActiveFocus() }
                            PC3.TextField {
                                id: saisie
                                Layout.fillWidth: true
                                placeholderText: racine.t("Retape le numéro de série de ce disque", "Type this disk's serial number again")
                                onAccepted: if (valider.enabled) valider.clicked()
                            }
                            PC3.Button {
                                id: valider
                                text: racine.t("Rendre inscriptible", "Make writable")
                                enabled: saisie.text === ligne.serie && !racine.enCours
                                onClicked: racine.agir("deverrouiller", ligne.serie)
                            }
                            PC3.Button {
                                icon.name: "dialog-cancel"
                                text: racine.t("Annuler", "Cancel")
                                display: PC3.AbstractButton.IconOnly
                                onClicked: racine.aOuvrir = ""
                            }
                        }
                    }
                }
            }

            PC3.Label {
                visible: racine.message !== ""
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                color: Kirigami.Theme.negativeTextColor
                text: racine.message
            }
            PC3.Label {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                opacity: 0.7
                font: Kirigami.Theme.smallFont
                text: racine.t("Système installé : tout disque autre que celui de GulOS est en lecture seule dès sa détection. "
                    + "Pour examiner l'ordinateur lui-même, démarrer sur la clé Hunter live. Aucune protection logicielle ne "
                    + "remplace un bloqueur matériel, ni n'empêche un SSD de réorganiser ses cellules. Un disque déverrouillé "
                    + "se referme à son débranchement et au redémarrage.",
                    "Installed system: every disk other than GulOS's own is read-only as soon as it is detected. "
                    + "To examine the computer itself, boot the Hunter live USB key. No software protection replaces a "
                    + "hardware write blocker, nor stops an SSD from reorganising its cells. An unlocked disk locks again "
                    + "when unplugged and at reboot.")
            }
        }
    }
}
