import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    property alias cfg_placeName: placeField.text
    property real cfg_latitude
    property real cfg_longitude

    property alias searchText: searchField.text
    property var results: []
    property string searchState: ""

    function parseCoord(text) {
        var v = parseFloat(text.replace(",", "."));
        return isNaN(v) ? null : v;
    }

    function fmtCoord(v) { return v.toFixed(4).replace(".", ","); }

    // Ortssuche über Open-Meteo Geocoding (kostenlos, ohne Schlüssel), beschränkt auf Deutschland.
    function search() {
        var q = searchField.text.trim();
        if (q.length < 2) return;
        searchState = "Suche …";
        results = [];
        var xhr = new XMLHttpRequest();
        xhr.onreadystatechange = function () {
            if (xhr.readyState !== XMLHttpRequest.DONE) return;
            if (xhr.status !== 200) { page.searchState = "Ortssuche gerade nicht erreichbar."; return; }
            var data = null;
            try { data = JSON.parse(xhr.responseText); } catch (e) { data = null; }
            var list = data && data.results ? data.results : [];
            page.results = list;
            page.searchState = list.length ? "" : "Kein Ort in Deutschland gefunden.";
        };
        xhr.open("GET", "https://geocoding-api.open-meteo.com/v1/search?count=8&language=de&countryCode=DE&name="
                 + encodeURIComponent(q));
        xhr.send();
    }

    function choose(r) {
        cfg_latitude = Math.round(r.latitude * 10000) / 10000;
        cfg_longitude = Math.round(r.longitude * 10000) / 10000;
        placeField.text = r.name;
        latField.text = fmtCoord(cfg_latitude);
        lonField.text = fmtCoord(cfg_longitude);
        results = [];
        searchState = "Ausgewählt: " + r.name + " – mit „Anwenden“ oder „OK“ übernehmen.";
    }

    Kirigami.FormLayout {
        RowLayout {
            Kirigami.FormData.label: "Ort suchen:"

            TextField {
                id: searchField
                Layout.preferredWidth: Kirigami.Units.gridUnit * 14
                placeholderText: "z. B. Hamburg oder 10115"
                onAccepted: page.search()
            }
            Button {
                text: "Suchen"
                icon.name: "search"
                onClicked: page.search()
            }
        }

        Label {
            visible: page.searchState !== ""
            text: page.searchState
            color: Kirigami.Theme.disabledTextColor
        }

        ColumnLayout {
            visible: page.results.length > 0
            spacing: 2

            Repeater {
                model: page.results

                delegate: ItemDelegate {
                    Layout.preferredWidth: Kirigami.Units.gridUnit * 20
                    text: modelData.name + "  ·  " + [modelData.admin3, modelData.admin1].filter(function (x) { return !!x; }).join(", ")
                    onClicked: page.choose(modelData)
                }
            }
        }

        Item { Kirigami.FormData.isSection: true }

        TextField {
            id: placeField
            Kirigami.FormData.label: "Angezeigter Name:"
            placeholderText: "automatisch vom Wetterdienst"
        }

        TextField {
            id: latField
            Kirigami.FormData.label: "Breitengrad:"
            text: page.fmtCoord(page.cfg_latitude)
            onTextEdited: {
                var v = page.parseCoord(text);
                if (v !== null && v >= -90 && v <= 90) page.cfg_latitude = v;
            }
        }

        TextField {
            id: lonField
            Kirigami.FormData.label: "Längengrad:"
            text: page.fmtCoord(page.cfg_longitude)
            onTextEdited: {
                var v = page.parseCoord(text);
                if (v !== null && v >= -180 && v <= 180) page.cfg_longitude = v;
            }
        }

        Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
            wrapMode: Text.WordWrap
            color: Kirigami.Theme.disabledTextColor
            text: "Die Wetterdaten kommen kostenlos vom Deutschen Wetterdienst (über Bright Sky) "
                  + "und gelten nur für Orte in Deutschland. Die Ortssuche nutzt Open-Meteo."
        }
    }
}
