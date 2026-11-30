# Texte für den KDE Store

## Hochladen – Schritt für Schritt
1. Auf store.kde.org anmelden, oben rechts auf das Profilbild → „Add Product“ (bzw. „Produkt hinzufügen“).
2. Titel, Kategorie, Beschreibung (unten), Lizenz und Quellcode-Link eintragen.
3. Bei „Logo“ oder „Gallery“ die drei Bilder aus `docs/screenshots/` hochladen (woche.png zuerst).
4. Unter „Files“ die Datei `dist/wetter-deutschland-<version>.plasmoid` hochladen (vorher `./build.sh`).
5. Speichern/Veröffentlichen. Nach kurzer Zeit erscheint das Widget in Plasma unter „Neue Widgets holen“.

Bei einer neuen Version: Version in `package/metadata.json` erhöhen, `./build.sh`, auf GitHub ein Release anlegen und im Store unter „Files“ die neue Datei hochladen.


**Name:** Wetter Deutschland
**Kategorie:** die Kategorie für Plasma-6-Widgets (im Store z. B. „Plasma 6 Applets“ bzw. „Plasma 6 Widgets“ unter den Plasma-Erweiterungen)
**Lizenz:** MIT
**Link zum Quellcode:** https://github.com/hewal-dev/wetter-deutschland

## Beschreibung

Farbiges, übersichtliches Wetter-Widget für die Plasma-6-Leiste – mit kostenlosen Daten des Deutschen Wetterdienstes (DWD). Kein Konto, kein API-Schlüssel.

- Leiste: farbiges Symbol + Temperatur, Warnpunkt bei amtlicher DWD-Warnung
- Jetzt: Temperatur, gefühlt, Wind/Böen, Regenchance, Luftfeuchte, Bewölkung
- Diagramm mit Umschalter: 48 Stunden oder 10 Tage (ohne Gitter, farbig nach Temperatur)
- 10-Tage-Liste: sonnige Tage auf einen Blick, Regenwahrscheinlichkeit, Sonnenstunden
- Amtliche DWD-Warnungen in Warnfarben
- Sonnenauf-/-untergang, Tageslänge, Luftdrucktendenz
- Ortssuche nach Name oder Postleitzahl, helles und dunkles Farbschema

Funktioniert nur für Orte in Deutschland.
Datenquellen: Deutscher Wetterdienst (über Bright Sky), Ortssuche über Open-Meteo.

---

Colorful weather widget for the Plasma 6 panel using free open data from the German Weather Service (DWD): current conditions, 48-hour and 10-day charts with a toggle, 10-day list, official DWD warnings, sunrise/sunset and pressure trend. Location search by name or postal code. Germany only, interface in German.
