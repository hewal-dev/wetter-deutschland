# Wetter Deutschland

Farbiges Wetter-Widget für die KDE-Plasma-6-Leiste mit kostenlosen Daten des **Deutschen Wetterdienstes (DWD)**.
*Colorful weather widget for the KDE Plasma 6 panel, using free open data from the German Weather Service (DWD). Germany only.*

![Wochenverlauf](docs/screenshots/woche.png)

## Funktionen
- **Leiste:** farbiges Wettersymbol und Temperatur, farbiger Punkt bei amtlicher Warnung.
- **Jetzt:** Temperatur, gefühlte Temperatur, Wind und Böen, Regenchance, Luftfeuchte, Bewölkung.
- **Verlauf mit Umschalter:** 48 Stunden (Temperaturkurve, Regenbalken, Tageslicht) oder 10 Tage (Höchst-/Tiefstband, Regen- und Sonnenbalken).
- **10-Tage-Liste:** sonnige Tage auf einen Blick (gelb/orange), Regenwahrscheinlichkeit, Sonnenstunden.
- **DWD-Warnungen** in den amtlichen Warnfarben, aufklappbar mit Verhaltenshinweisen.
- **Sonne & Luftdruck:** Auf- und Untergang, Tageslänge, Sonnenstunden, Drucktendenz.
- Helles und dunkles Farbschema, Ortssuche nach Name oder Postleitzahl.

| Dunkel | Hell |
|---|---|
| ![Dunkel](docs/screenshots/dunkel.png) | ![Hell](docs/screenshots/hell.png) |

## Installation
- **KDE Store:** Rechtsklick auf die Leiste → „Widgets hinzufügen“ → „Neue Widgets holen“ → nach „Wetter Deutschland“ suchen.
- **Von Hand:** Datei `wetter-deutschland-<version>.plasmoid` aus den Releases laden und `kpackagetool6 -t Plasma/Applet -i wetter-deutschland-<version>.plasmoid` ausführen.
- **Aus dem Quellcode:** `./install.sh`

Danach das Widget in die Leiste ziehen und über „Ort einstellen“ den eigenen Ort suchen.

## Datenquellen
- Wetter, Messwerte und Warnungen: [Deutscher Wetterdienst](https://www.dwd.de) (Open Data), bereitgestellt über [Bright Sky](https://brightsky.dev).
- Ortssuche: [Open-Meteo Geocoding](https://open-meteo.com) (Daten von GeoNames).

Kein Konto und kein API-Schlüssel nötig.

## Entwicklung
- `./install.sh` – installieren/aktualisieren
- `./build.sh` – Store-Datei unter `dist/` bauen
- `qml6 tools/preview.qml -- bild.png dark|light [week] [alert]` – Fenster ohne Plasma als Bild rendern (mit `QT_QPA_PLATFORM=offscreen`)
- `python3 tools/make_icons.py package/contents/icons` – Wettersymbole neu erzeugen

## Lizenz
MIT – siehe [LICENSE](LICENSE).
