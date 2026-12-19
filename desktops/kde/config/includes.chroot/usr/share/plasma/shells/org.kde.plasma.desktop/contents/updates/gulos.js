// Plasma exécute ce fichier une seule fois par compte : icône de l'édition sur le menu principal.
for (const p of panels()) for (const w of p.widgets("org.kde.plasma.kickoff")) {
    w.currentConfigGroup = ["General"];
    w.writeConfig("icon", "/usr/share/gulos/icone.png");
}
