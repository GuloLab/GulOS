// Firefox ne contacte pas Mozilla pour ses essais (Normandy), deviner la région, ni tester la connexion : docs/reseau.md
pref("app.normandy.enabled", false);
pref("browser.region.network.url", "");
pref("browser.region.update.enabled", false);
pref("network.captive-portal-service.enabled", false);
pref("network.connectivity-service.enabled", false);
