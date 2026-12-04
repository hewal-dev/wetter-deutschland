# AGENTS.md — Wetter Widget

Eigenes Plasma-6-Panel-Widget `com.hewal.wetter` („Wetter Deutschland") mit DWD-Daten über Bright Sky (`api.brightsky.dev`, kostenlos, kein Schlüssel). Stand und offene Punkte: `docs/STATUS.md`.

## Aufbau
- `package/` – das Plasma-Paket (wird so installiert).
  - `contents/ui/main.qml` – Datenabruf, Takt, Leistenansicht; reicht alles an `FullView.qml` weiter.
  - `contents/ui/FullView.qml` – aufgeklapptes Fenster, **ohne** Plasmoid-Abhängigkeit (damit die Testansicht es laden kann).
  - `contents/ui/HourlyChart.qml` – Diagrammkarte mit Umschalter; Stundenverlauf selbst, Wochenverlauf über `WeekChart.qml`.
  - `contents/ui/weather.js` – Abruf-URLs, Aufbereitung, Symbole, Farben, Sonnenstand. Reines JS, mit `node` testbar (erste Zeile `.pragma library` vorher entfernen).
  - `contents/icons/*.svg` – farbige Symbole, erzeugt von `tools/make_icons.py` (nicht von Hand editieren, Generator anpassen).
- `tools/preview.qml` – Testansicht ohne Plasma.

## Befehle
```bash
./install.sh                                    # installieren bzw. aktualisieren
python3 tools/make_icons.py package/contents/icons
QT_QPA_PLATFORMTHEME=kde QT_QPA_PLATFORM=offscreen qml6 tools/preview.qml -- /pfad/bild.png dark alert
QT_QPA_PLATFORMTHEME=kde QT_QPA_PLATFORM=offscreen qml6 tools/preview.qml -- /pfad/bild.png light
QT_QPA_PLATFORMTHEME=kde QT_QPA_PLATFORM=offscreen qml6 tools/preview.qml -- /pfad/bild.png dark week   # Wochenverlauf
```
Nach `./install.sh` übernimmt eine laufende Leiste geänderte QML-Dateien erst nach Neuanmeldung oder Plasma-Neustart; zum Prüfen deshalb zuerst die Testansicht nutzen.

## Regeln
- Neue Version veröffentlichen (GitHub-Release und KDE Store): Skill `wetter-widget-release` befolgen.
- Leistenbelegung (Widgets hinzufügen/entfernen, Plasma neu starten) nur nach Rückfrage bei Hewal.
- Sichtbare Texte auf Deutsch; Farben: Sonne gelb/orange, Regen blau, Schnee weiß (Flocken mit dunklem Rand), Schneeregen blau + weiß, Gewitter violett, Warnstufen wie DWD (gelb, orange, rot, violett).
- Kein Gitter im Verlaufsdiagramm; Orientierung über Tageslicht-Band, Tagestrenner und Frostlinie.
- Karten nebeneinander: gleiche Höhe, Werte auf einer Linie.
