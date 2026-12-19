// Les couleurs sont dans stylesheet-dark.css et stylesheet-light.css, écrites à la construction (crochet
// 0520-theme) : GNOME choisit seul la bonne. Ce code fait suivre les icônes et les applications GTK 3.
import Gio from 'gi://Gio';

export default class GulOS {
    enable() {
        this._reglages = new Gio.Settings({schema_id: 'org.gnome.desktop.interface'});
        this._suivi = this._reglages.connect('changed::color-scheme', () => this._suivre());
        this._suivre();
    }

    disable() {
        this._reglages.disconnect(this._suivi);
        this._reglages = null;
    }

    _suivre() {
        const mode = this._reglages.get_string('color-scheme') === 'prefer-dark' ? 'Sombre' : 'Clair';
        for (const cle of ['gtk-theme', 'icon-theme']) {
            const actuel = this._reglages.get_string(cle);
            // Un thème choisi par l'utilisateur n'est jamais remplacé.
            if (actuel.startsWith('GulOS-') && actuel !== `GulOS-${mode}`)
                this._reglages.set_string(cle, `GulOS-${mode}`);
        }
    }
}
