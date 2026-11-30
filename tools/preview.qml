// Testansicht ohne Plasma: lädt echte DWD-Daten, rendert das Wetterfenster und speichert ein PNG.
// Aufruf: QT_QPA_PLATFORM=offscreen qml6 tools/preview.qml -- <ausgabe.png> <dark|light> [alert]
import QtQuick
import QtQuick.Window
import org.kde.kirigami as Kirigami
import "../package/contents/ui"
import "../package/contents/ui/weather.js" as W

Window {
    id: win

    readonly property var args: {
        var a = Qt.application.arguments;
        var i = a.indexOf("--");
        return i >= 0 ? a.slice(i + 1) : [];
    }
    readonly property string outFile: args.length > 0 ? args[0] : "preview.png"
    readonly property bool dark: args.length > 1 ? args[1] !== "light" : true
    readonly property bool mockAlert: args.indexOf("alert") >= 0
    readonly property bool weekMode: args.indexOf("week") >= 0
    readonly property real lat: 52.52
    readonly property real lon: 13.405

    property var hours: []
    property var days: []
    property var current: null
    property var alerts: []
    property int pending: 3

    width: 920
    height: 640
    visible: true
    color: dark ? "#20232a" : "#f3f4f6"

    function getJson(url, ok) {
        var xhr = new XMLHttpRequest();
        xhr.onreadystatechange = function () {
            if (xhr.readyState !== XMLHttpRequest.DONE) return;
            if (xhr.status === 200) ok(JSON.parse(xhr.responseText));
            else console.warn("HTTP", xhr.status, url);
            win.pending--;
        };
        xhr.open("GET", url);
        xhr.send();
    }

    Component.onCompleted: {
        getJson(W.forecastUrl(lat, lon), function (j) { var r = W.processForecast(j, lat, lon); hours = r.hours; days = r.days; });
        getJson(W.currentUrl(lat, lon), function (j) { current = W.processCurrent(j); });
        getJson(W.alertsUrl(lat, lon), function (j) {
            var a = W.processAlerts(j);
            if (win.mockAlert) {
                var now = Date.now();
                a = W.processAlerts({ alerts: [{
                    severity: "moderate", event_de: "GLÄTTE",
                    description_de: "Es besteht erhöhte Glättegefahr durch gefrierenden Regen. (Testwarnung)",
                    instruction_de: "Verhalten im Straßenverkehr anpassen.",
                    onset: new Date(now - 3600000).toISOString(), expires: new Date(now + 6 * 3600000).toISOString()
                }] }).concat(a);
            }
            alerts = a;
        });
    }

    onPendingChanged: if (pending === 0) {
        if (weekMode) view.chartMode = "week";
        shot.start();
    }

    Timer {
        id: shot
        interval: 1200
        onTriggered: shotRoot.grabToImage(function (r) { r.saveToFile(win.outFile); Qt.quit(); })
    }

    Rectangle {
        id: shotRoot
        anchors.fill: parent
        color: win.color

        Kirigami.Theme.inherit: false
        Kirigami.Theme.textColor: win.dark ? "#eceff4" : "#1f2329"
        Kirigami.Theme.disabledTextColor: win.dark ? "#9aa3b0" : "#6b7280"
        Kirigami.Theme.backgroundColor: win.color

        FullView {
            id: view
            anchors.fill: parent
            anchors.margins: 8
            placeName: "Berlin"
            hours: win.hours
            days: win.days
            current: win.current
            alerts: win.alerts
            hourIndex: W.currentHourIndex(win.hours, Date.now())
            nowHour: hourIndex >= 0 ? win.hours[hourIndex] : null
            nowTemp: win.current && win.current.temperature !== null ? win.current.temperature : (nowHour ? nowHour.temperature : NaN)
            nowSymbol: W.nowSymbol(win.current, nowHour)
            nowMs: Date.now()
            lastForecast: Date.now()
            darkTheme: win.dark
        }
    }
}
