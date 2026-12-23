// Clair ou sombre : suit le choix fait dans Cockpit (menu de session), sinon celui de l'appareil. Chargé avant l'affichage.
(() => {
  const systeme = matchMedia('(prefers-color-scheme: dark)');
  const appliquer = choix => {
    const style = choix || localStorage.getItem('shell:style') || 'auto';
    document.documentElement.classList.toggle('pf-v6-theme-dark', style === 'dark' || (style === 'auto' && systeme.matches));
  };
  addEventListener('storage', e => { if (e.key === 'shell:style') appliquer(); });
  addEventListener('cockpit-style', e => appliquer(e.detail?.style));
  systeme.addEventListener('change', () => appliquer());
  appliquer();
})();
