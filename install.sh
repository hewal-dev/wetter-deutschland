#!/usr/bin/env bash
# Installiert oder aktualisiert das Plasma-Widget "Wetter Deutschland" (com.hewal.wetter) für den aktuellen Benutzer.
set -euo pipefail
cd "$(dirname "$0")"
if kpackagetool6 -t Plasma/Applet -l 2>/dev/null | grep -qx "com.hewal.wetter"; then
    kpackagetool6 -t Plasma/Applet -u package
else
    kpackagetool6 -t Plasma/Applet -i package
fi
