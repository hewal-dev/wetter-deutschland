import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import "weather.js" as W

PlasmoidItem {
    id: root

    property var hours: []
    property var days: []
    property var current: null
    property var alerts: []
    property string apiPlace: ""
    property double lastForecast: 0
    property double lastAlerts: 0
    property double lastAttempt: 0
    property double nowMs: Date.now()
    property bool loading: false
    property string errorText: ""

    readonly property real lat: Plasmoid.configuration.latitude
    readonly property real lon: Plasmoid.configuration.longitude
    readonly property string placeName: Plasmoid.configuration.placeName || apiPlace || "Wetter"
    // 0/0 heißt: noch kein Ort gewählt (frische Installation).
    readonly property bool hasLocation: !(lat === 0 && lon === 0)
    readonly property bool darkTheme: Kirigami.Theme.backgroundColor.hslLightness < 0.5

    readonly property int hourIndex: W.currentHourIndex(hours, nowMs)
    readonly property var nowHour: hourIndex >= 0 ? hours[hourIndex] : null
    readonly property real nowTemp: current && current.temperature !== null ? current.temperature
                                    : (nowHour && nowHour.temperature !== null ? nowHour.temperature : NaN)
    readonly property string nowSymbol: W.nowSymbol(current, nowHour)
    readonly property var topAlert: alerts.length ? alerts[0] : null
    readonly property var today: days.length ? days[0] : null

    function iconUrl(symbol) { return Qt.resolvedUrl("../icons/" + (symbol || "cloudy") + ".svg"); }

    toolTipMainText: placeName + "  " + W.fmtTemp(nowTemp)
    toolTipSubText: tooltipText()
    toolTipTextFormat: Text.RichText

    function tooltipText() {
        if (!hasLocation) return "Bitte Ort einstellen (Rechtsklick → Wetter Deutschland einrichten).";
        if (!hours.length) return errorText || "Lade Wetterdaten …";
        var parts = ["<b>" + (W.CONDITION_TEXT[nowSymbol] || "") + "</b>"];
        if (today) parts.push("Heute " + W.fmtTemp(today.min) + " bis " + W.fmtTemp(today.max)
                              + (today.maxProb >= 20 ? " · Regen " + today.maxProb + " %" : ""));
        if (days.length > 1) parts.push("Morgen: " + days[1].text + ", " + W.fmtTemp(days[1].min) + " bis " + W.fmtTemp(days[1].max));
        for (var i = 0; i < alerts.length; i++)
            parts.push('<font color="' + alerts[i].color + '"><b>⚠ ' + alerts[i].event + "</b></font>");
        return parts.join("<br>");
    }

    function getJson(url, ok, fail) {
        var xhr = new XMLHttpRequest();
        xhr.onreadystatechange = function () {
            if (xhr.readyState !== XMLHttpRequest.DONE) return;
            if (xhr.status === 200) {
                var data = null;
                try { data = JSON.parse(xhr.responseText); } catch (e) { data = null; }
                if (data) { ok(data); return; }
            }
            if (fail) fail(xhr.status);
        };
        xhr.open("GET", url);
        xhr.send();
    }

    function refreshForecast() {
        loading = true;
        lastAttempt = Date.now();
        var qLat = lat, qLon = lon;
        getJson(W.forecastUrl(qLat, qLon), function (json) {
            var r = W.processForecast(json, qLat, qLon);
            hours = r.hours;
            days = r.days;
            lastForecast = Date.now();
            nowMs = Date.now();
            errorText = "";
            loading = false;
        }, function () {
            loading = false;
            errorText = "Wetterdienst gerade nicht erreichbar – neuer Versuch in einer Minute.";
        });
        getJson(W.currentUrl(qLat, qLon), function (json) { current = W.processCurrent(json); });
    }

    function refreshAlerts() {
        getJson(W.alertsUrl(lat, lon), function (json) {
            alerts = W.processAlerts(json);
            apiPlace = W.placeFromAlerts(json);
            lastAlerts = Date.now();
        });
    }

    function refreshAll() {
        if (!hasLocation) return;
        refreshForecast();
        refreshAlerts();
    }

    onLatChanged: locationDebounce.restart()
    onLonChanged: locationDebounce.restart()

    Timer {
        id: locationDebounce
        interval: 800
        onTriggered: {
            root.hours = [];
            root.days = [];
            root.current = null;
            root.alerts = [];
            root.apiPlace = "";
            root.refreshAll();
        }
    }

    // Minütlicher Takt: hält "Jetzt" aktuell und holt neue Daten, auch nach dem Aufwachen aus dem Standby.
    Timer {
        interval: 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            var now = Date.now();
            root.nowMs = now;
            var forecastDue = now - root.lastForecast > 30 * 60000;
            var retryDue = root.errorText !== "" && now - root.lastAttempt > 55000;
            if (!root.hasLocation) return;
            if ((forecastDue && now - root.lastAttempt > 55000) || retryDue) root.refreshForecast();
            if (now - root.lastAlerts > 10 * 60000) root.refreshAlerts();
        }
    }

    compactRepresentation: MouseArea {
        id: compact

        readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
        readonly property real iconSize: vertical ? width * 0.8 : Math.min(height * 0.9, Kirigami.Units.iconSizes.large)

        Layout.minimumWidth: vertical ? -1 : layout.implicitWidth + Kirigami.Units.smallSpacing
        Layout.preferredWidth: Layout.minimumWidth
        Layout.minimumHeight: vertical ? layout.implicitHeight : -1
        Layout.preferredHeight: Layout.minimumHeight

        hoverEnabled: true
        onClicked: root.expanded = !root.expanded

        GridLayout {
            id: layout
            anchors.centerIn: parent
            flow: compact.vertical ? GridLayout.TopToBottom : GridLayout.LeftToRight
            columnSpacing: 3
            rowSpacing: 0

            Item {
                Layout.preferredWidth: compact.iconSize
                Layout.preferredHeight: compact.iconSize
                Layout.alignment: Qt.AlignCenter

                Image {
                    anchors.fill: parent
                    source: root.iconUrl(root.nowSymbol)
                    sourceSize.width: width * 2
                    sourceSize.height: height * 2
                    smooth: true
                }

                Rectangle {
                    visible: root.topAlert !== null
                    width: Math.max(7, parent.width * 0.34)
                    height: width
                    radius: width / 2
                    anchors.right: parent.right
                    anchors.top: parent.top
                    color: root.topAlert ? root.topAlert.color : "transparent"
                    border.color: Kirigami.Theme.backgroundColor
                    border.width: 1.5
                }
            }

            Label {
                Layout.alignment: Qt.AlignCenter
                text: root.hasLocation ? W.fmtTemp(root.nowTemp) : "?"
                color: Kirigami.Theme.textColor
                font.family: Kirigami.Theme.defaultFont.family
                font.pixelSize: compact.vertical ? Math.round(compact.width * 0.32)
                                                 : Math.max(12, Math.round(compact.height * 0.42))
            }
        }
    }

    fullRepresentation: FullView {
        Layout.preferredWidth: Kirigami.Units.gridUnit * 50
        Layout.preferredHeight: Kirigami.Units.gridUnit * 34
        Layout.minimumWidth: Kirigami.Units.gridUnit * 40
        Layout.minimumHeight: Kirigami.Units.gridUnit * 28

        placeName: root.placeName
        hours: root.hours
        days: root.days
        current: root.current
        alerts: root.alerts
        hourIndex: root.hourIndex
        nowHour: root.nowHour
        nowTemp: root.nowTemp
        nowSymbol: root.nowSymbol
        nowMs: root.nowMs
        lastForecast: root.lastForecast
        loading: root.loading
        errorText: root.errorText
        hasLocation: root.hasLocation
        darkTheme: root.darkTheme

        onRefreshRequested: root.refreshAll()
        onConfigureRequested: Plasmoid.internalAction("configure").trigger()
    }
}
