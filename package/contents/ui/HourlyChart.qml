import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import org.kde.kirigami as Kirigami
import "weather.js" as W

Rectangle {
    id: chart

    property var hours: []
    property var days: []
    property string mode: "hours"
    property int startIndex: 0
    property bool darkTheme: true
    property color cardColor

    readonly property var pts: hours.slice(startIndex, startIndex + 49)
    readonly property real padL: Kirigami.Units.largeSpacing + 6
    readonly property real padR: Kirigami.Units.largeSpacing + 6
    readonly property real iconSize: Kirigami.Units.gridUnit * 1.4
    readonly property real iconTop: Kirigami.Units.gridUnit * 1.3
    readonly property real labelY: iconTop + iconSize + 14
    readonly property real curveTop: labelY + 10
    readonly property real axisY: height - 8
    readonly property real rainBottom: height - 24
    readonly property real rainMax: 26
    readonly property real curveBottom: rainBottom - rainMax - 6

    function xAt(i) {
        return padL + i * (width - padL - padR) / Math.max(1, pts.length - 1);
    }

    radius: 8
    color: cardColor

    onPtsChanged: canvas.requestPaint()
    onWidthChanged: canvas.requestPaint()
    onHeightChanged: canvas.requestPaint()
    onDarkThemeChanged: canvas.requestPaint()

    // Umschalter zwischen Stunden- und Wochenverlauf
    Rectangle {
        id: toggle
        x: Kirigami.Units.largeSpacing
        y: Kirigami.Units.smallSpacing - 2
        height: toggleRow.implicitHeight + 4
        width: toggleRow.implicitWidth + 4
        radius: height / 2
        color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.08)
        z: 2

        Row {
            id: toggleRow
            anchors.centerIn: parent
            spacing: 2

            Repeater {
                model: [{ key: "hours", label: "48 Stunden" }, { key: "week", label: "10 Tage" }]

                delegate: Rectangle {
                    readonly property bool active: chart.mode === modelData.key
                    width: lbl.implicitWidth + Kirigami.Units.largeSpacing * 2
                    height: lbl.implicitHeight + 4
                    radius: height / 2
                    color: active ? Kirigami.Theme.highlightColor : (ma.containsMouse ? Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.1) : "transparent")

                    Label {
                        id: lbl
                        anchors.centerIn: parent
                        text: modelData.label
                        color: parent.active ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
                        font.pointSize: Kirigami.Theme.smallFont.pointSize
                        font.bold: parent.active
                    }

                    MouseArea {
                        id: ma
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: chart.mode = modelData.key
                    }
                }
            }
        }
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: Kirigami.Units.largeSpacing
        y: Kirigami.Units.smallSpacing
        spacing: Kirigami.Units.smallSpacing

        Rectangle { width: 10; height: 10; radius: 2; color: "#2f8fff"; anchors.verticalCenter: parent.verticalCenter }
        Label {
            text: "Regen (mm)"
            color: Kirigami.Theme.disabledTextColor
            font.pointSize: Kirigami.Theme.smallFont.pointSize
        }
        Rectangle { width: 10; height: 10; radius: 2; color: chart.mode === "week" ? "#ffb300" : "#ffc94a"; opacity: chart.mode === "week" ? 1 : 0.5; anchors.verticalCenter: parent.verticalCenter }
        Label {
            text: chart.mode === "week" ? "Sonne (h)" : "Tageslicht"
            color: Kirigami.Theme.disabledTextColor
            font.pointSize: Kirigami.Theme.smallFont.pointSize
        }
    }

    Canvas {
        id: canvas
        anchors.fill: parent
        antialiasing: true
        visible: chart.mode === "hours"
        onVisibleChanged: if (visible) requestPaint()

        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            var p = chart.pts;
            if (p.length < 2) return;

            var muted = Kirigami.Theme.disabledTextColor;
            var text = Kirigami.Theme.textColor;
            var step = (width - chart.padL - chart.padR) / (p.length - 1);

            // Tageslicht als weiches Band statt Gitter
            ctx.fillStyle = chart.darkTheme ? "rgba(255,201,74,0.08)" : "rgba(255,170,0,0.10)";
            for (var i = 0; i < p.length; i++) {
                if (!p[i].daytime) continue;
                var x0 = chart.xAt(i) - step / 2, x1 = chart.xAt(i) + step / 2;
                ctx.fillRect(Math.max(chart.padL, x0), chart.iconTop - 4, Math.min(x1, width - chart.padR) - Math.max(chart.padL, x0), chart.rainBottom - chart.iconTop + 4);
            }

            // Wertebereich
            var tmin = 1e9, tmax = -1e9;
            for (i = 0; i < p.length; i++) {
                if (p[i].temperature === null) continue;
                tmin = Math.min(tmin, p[i].temperature);
                tmax = Math.max(tmax, p[i].temperature);
            }
            if (tmax - tmin < 6) { var mid = (tmax + tmin) / 2; tmin = mid - 3; tmax = mid + 3; }
            var top = chart.curveTop + 6, bottom = chart.curveBottom;
            function yOf(t) { return bottom - (t - tmin) / (tmax - tmin) * (bottom - top); }

            // Tagestrenner
            ctx.lineWidth = 1;
            for (i = 1; i < p.length; i++) {
                if (p[i].hour !== 0) continue;
                var xs = Math.round(chart.xAt(i)) + 0.5;
                ctx.strokeStyle = Qt.rgba(muted.r, muted.g, muted.b, 0.45);
                ctx.beginPath();
                ctx.moveTo(xs, chart.iconTop - 4);
                ctx.lineTo(xs, chart.rainBottom);
                ctx.stroke();
            }

            // Frostgrenze
            if (tmin < 0 && tmax > 0) {
                var y0 = Math.round(yOf(0)) + 0.5;
                ctx.strokeStyle = "rgba(47,155,255,0.55)";
                ctx.lineWidth = 1;
                for (var xd = chart.padL; xd < width - chart.padR; xd += 8) {
                    ctx.beginPath();
                    ctx.moveTo(xd, y0);
                    ctx.lineTo(Math.min(xd + 4, width - chart.padR), y0);
                    ctx.stroke();
                }
                ctx.fillStyle = "rgba(47,155,255,0.9)";
                ctx.font = "10px sans-serif";
                ctx.textAlign = "left";
                ctx.fillText("0°", 2, y0 - 3);
            }

            // Temperaturkurve, eingefärbt nach Temperatur
            var grad = ctx.createLinearGradient(0, yOf(tmax), 0, yOf(tmin));
            for (var k = 0; k <= 10; k++) grad.addColorStop(k / 10, W.tempColor(tmax - k * (tmax - tmin) / 10));

            function tracePath() {
                ctx.moveTo(chart.xAt(0), yOf(p[0].temperature));
                for (var j = 1; j < p.length; j++) {
                    var xa = chart.xAt(j - 1), ya = yOf(p[j - 1].temperature);
                    var xb = chart.xAt(j), yb = yOf(p[j].temperature);
                    var xm = (xa + xb) / 2;
                    ctx.bezierCurveTo(xm, ya, xm, yb, xb, yb);
                }
            }

            ctx.beginPath();
            tracePath();
            ctx.lineTo(chart.xAt(p.length - 1), bottom + 4);
            ctx.lineTo(chart.xAt(0), bottom + 4);
            ctx.closePath();
            ctx.globalAlpha = 0.18;
            ctx.fillStyle = grad;
            ctx.fill();
            ctx.globalAlpha = 1;

            ctx.beginPath();
            tracePath();
            ctx.lineWidth = 3;
            ctx.lineJoin = "round";
            ctx.lineCap = "round";
            ctx.strokeStyle = grad;
            ctx.stroke();

            // Jetzt-Punkt
            var nx = chart.xAt(0), ny = yOf(p[0].temperature);
            ctx.beginPath();
            ctx.arc(nx, ny, 5, 0, 2 * Math.PI);
            ctx.fillStyle = W.tempColor(p[0].temperature);
            ctx.fill();
            ctx.lineWidth = 2;
            ctx.strokeStyle = chart.darkTheme ? "#ffffff" : "#333333";
            ctx.stroke();

            // Temperaturwerte alle 3 Stunden
            ctx.font = "bold 11px sans-serif";
            ctx.textAlign = "center";
            for (i = 0; i < p.length; i++) {
                if (p[i].hour % 3 !== 0 || p[i].temperature === null) continue;
                ctx.fillStyle = W.tempTextColor(p[i].temperature, chart.darkTheme);
                ctx.fillText(W.fmtTemp(p[i].temperature), chart.xAt(i), chart.labelY);
            }

            // Regenbalken
            for (i = 0; i < p.length; i++) {
                var mm = p[i].precipitation || 0;
                var prob = p[i].probability === null ? 0 : p[i].probability;
                if (mm < 0.05 && prob < 30) continue;
                var bh = mm >= 0.05 ? Math.max(3, Math.min(1, mm / 2.5) * chart.rainMax) : 2;
                var bw = Math.max(2, step * 0.7);
                ctx.globalAlpha = 0.35 + 0.65 * Math.min(1, prob / 100);
                ctx.fillStyle = "#2f8fff";
                ctx.fillRect(chart.xAt(i) - bw / 2, chart.rainBottom - bh, bw, bh);
            }
            ctx.globalAlpha = 1;

            // Zeitachse
            ctx.textAlign = "center";
            for (i = 0; i < p.length; i++) {
                if (p[i].hour % 3 !== 0) continue;
                if (p[i].hour === 0) {
                    ctx.font = "bold 11px sans-serif";
                    ctx.fillStyle = text;
                    ctx.fillText(W.WEEKDAYS[new Date(p[i].time).getDay()], chart.xAt(i), chart.axisY);
                } else {
                    ctx.font = "10px sans-serif";
                    ctx.fillStyle = muted;
                    ctx.fillText(W.pad(p[i].hour), chart.xAt(i), chart.axisY);
                }
            }
            ctx.font = "bold 10px sans-serif";
            ctx.fillStyle = text;
            ctx.textAlign = "left";
            if (p[0].hour % 3 !== 0) ctx.fillText("Jetzt", chart.xAt(0) - 6, chart.axisY);
        }
    }

    Repeater {
        model: {
            var out = [];
            for (var i = 0; i < chart.pts.length; i++)
                if (chart.pts[i].hour % 3 === 0) out.push({ i: i, symbol: chart.pts[i].symbol });
            return out;
        }

        delegate: Image {
            visible: chart.mode === "hours"
            x: chart.xAt(modelData.i) - width / 2
            y: chart.iconTop
            width: chart.iconSize
            height: chart.iconSize
            source: Qt.resolvedUrl("../icons/" + modelData.symbol + ".svg")
            sourceSize.width: width * 2
            sourceSize.height: height * 2
            smooth: true
        }
    }

    WeekChart {
        anchors.fill: parent
        visible: chart.mode === "week"
        days: chart.days
        darkTheme: chart.darkTheme
    }
}
