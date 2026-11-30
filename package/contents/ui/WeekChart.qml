import QtQuick
import QtQuick.Controls
import org.kde.kirigami as Kirigami
import "weather.js" as W

// Wochenverlauf: Höchst- und Tiefstwerte je Tag als farbiges Band,
// darunter Regen- und Sonnenbalken. Sonnige Tage bekommen einen warmen Hintergrund.
Item {
    id: week

    property var days: []
    property bool darkTheme: true

    readonly property real padL: Kirigami.Units.largeSpacing
    readonly property real padR: Kirigami.Units.largeSpacing
    readonly property real slotW: (width - padL - padR) / Math.max(1, days.length)
    readonly property real iconSize: Kirigami.Units.gridUnit * 1.6
    readonly property real iconTop: Kirigami.Units.gridUnit * 1.3
    readonly property real curveTop: iconTop + iconSize + 22
    readonly property real axisY: height - 8
    readonly property real barBottom: height - 34
    readonly property real barMax: 26
    readonly property real curveBottom: barBottom - barMax - 22

    function xAt(i) { return padL + (i + 0.5) * slotW; }

    onDaysChanged: canvas.requestPaint()
    onWidthChanged: canvas.requestPaint()
    onHeightChanged: canvas.requestPaint()
    onDarkThemeChanged: canvas.requestPaint()
    onVisibleChanged: if (visible) canvas.requestPaint()

    Canvas {
        id: canvas
        anchors.fill: parent
        antialiasing: true

        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            var d = week.days;
            if (d.length < 2) return;

            var muted = Kirigami.Theme.disabledTextColor;
            var text = Kirigami.Theme.textColor;

            // Sonnige Tage warm hinterlegen
            for (var i = 0; i < d.length; i++) {
                var a = d[i].symbol === "clear-day" ? 0.16 : (d[i].symbol === "partly-cloudy-day" ? 0.07 : 0);
                if (!a) continue;
                ctx.fillStyle = "rgba(255,180,0," + (week.darkTheme ? a : a * 1.2) + ")";
                ctx.fillRect(week.xAt(i) - week.slotW / 2 + 1, week.iconTop - 4, week.slotW - 2, week.barBottom - week.iconTop + 4);
            }

            // Tagestrenner, dezent
            ctx.strokeStyle = Qt.rgba(muted.r, muted.g, muted.b, 0.18);
            ctx.lineWidth = 1;
            for (i = 1; i < d.length; i++) {
                var xs = Math.round(week.padL + i * week.slotW) + 0.5;
                ctx.beginPath();
                ctx.moveTo(xs, week.iconTop);
                ctx.lineTo(xs, week.barBottom);
                ctx.stroke();
            }

            var tmin = 1e9, tmax = -1e9;
            for (i = 0; i < d.length; i++) {
                if (d[i].min !== null) tmin = Math.min(tmin, d[i].min);
                if (d[i].max !== null) tmax = Math.max(tmax, d[i].max);
            }
            if (tmax - tmin < 6) { var mid = (tmax + tmin) / 2; tmin = mid - 3; tmax = mid + 3; }
            var top = week.curveTop, bottom = week.curveBottom;
            function yOf(t) { return bottom - (t - tmin) / (tmax - tmin) * (bottom - top); }

            // Frostgrenze
            if (tmin < 0 && tmax > 0) {
                var y0 = Math.round(yOf(0)) + 0.5;
                ctx.strokeStyle = "rgba(47,155,255,0.55)";
                for (var xd = week.padL; xd < width - week.padR; xd += 8) {
                    ctx.beginPath();
                    ctx.moveTo(xd, y0);
                    ctx.lineTo(Math.min(xd + 4, width - week.padR), y0);
                    ctx.stroke();
                }
                ctx.fillStyle = "rgba(47,155,255,0.9)";
                ctx.font = "10px sans-serif";
                ctx.textAlign = "left";
                ctx.fillText("0°", 2, y0 - 3);
            }

            var grad = ctx.createLinearGradient(0, yOf(tmax), 0, yOf(tmin));
            for (var k = 0; k <= 10; k++) grad.addColorStop(k / 10, W.tempColor(tmax - k * (tmax - tmin) / 10));

            function trace(key, reverse) {
                var n = d.length;
                for (var j = 0; j < n; j++) {
                    var idx = reverse ? n - 1 - j : j;
                    var x = week.xAt(idx), y = yOf(d[idx][key]);
                    if (j === 0) {
                        if (reverse) ctx.lineTo(x, y); else ctx.moveTo(x, y);
                        continue;
                    }
                    var prev = reverse ? idx + 1 : idx - 1;
                    var xp = week.xAt(prev), yp = yOf(d[prev][key]);
                    var xm = (xp + x) / 2;
                    ctx.bezierCurveTo(xm, yp, xm, y, x, y);
                }
            }

            // Band zwischen Tiefst- und Höchstwert
            ctx.beginPath();
            trace("max", false);
            trace("min", true);
            ctx.closePath();
            ctx.globalAlpha = 0.22;
            ctx.fillStyle = grad;
            ctx.fill();
            ctx.globalAlpha = 1;

            ctx.lineJoin = "round";
            ctx.lineCap = "round";
            ctx.strokeStyle = grad;
            ctx.beginPath();
            trace("max", false);
            ctx.lineWidth = 3;
            ctx.stroke();
            ctx.beginPath();
            trace("min", false);
            ctx.lineWidth = 2;
            ctx.globalAlpha = 0.75;
            ctx.stroke();
            ctx.globalAlpha = 1;

            // Punkte und Werte
            ctx.textAlign = "center";
            for (i = 0; i < d.length; i++) {
                var x = week.xAt(i);
                var ym = yOf(d[i].max), yn = yOf(d[i].min);
                ctx.fillStyle = W.tempColor(d[i].max);
                ctx.beginPath(); ctx.arc(x, ym, 3.5, 0, 2 * Math.PI); ctx.fill();
                ctx.fillStyle = W.tempColor(d[i].min);
                ctx.beginPath(); ctx.arc(x, yn, 3, 0, 2 * Math.PI); ctx.fill();

                ctx.font = "bold 11px sans-serif";
                ctx.fillStyle = W.tempTextColor(d[i].max, week.darkTheme);
                ctx.fillText(W.fmtTemp(d[i].max), x, ym - 8);
                ctx.font = "10px sans-serif";
                ctx.fillStyle = W.tempTextColor(d[i].min, week.darkTheme);
                ctx.fillText(W.fmtTemp(d[i].min), x, yn + 15);
            }

            // Regen- und Sonnenbalken je Tag
            var bw = Math.max(3, Math.min(10, week.slotW * 0.22));
            for (i = 0; i < d.length; i++) {
                x = week.xAt(i);
                var mm = d[i].precipSum || 0;
                if (mm >= 0.1 || d[i].maxProb >= 30) {
                    var rh = mm >= 0.1 ? Math.max(3, Math.min(1, mm / 10) * week.barMax) : 2;
                    ctx.globalAlpha = 0.35 + 0.65 * Math.min(1, d[i].maxProb / 100);
                    ctx.fillStyle = "#2f8fff";
                    ctx.fillRect(x - bw - 1, week.barBottom - rh, bw, rh);
                }
                var sh = d[i].sunshineMin / 60;
                if (sh >= 0.1) {
                    var shh = Math.max(3, Math.min(1, sh / 8) * week.barMax);
                    ctx.globalAlpha = 1;
                    ctx.fillStyle = "#ffb300";
                    ctx.fillRect(x + 1, week.barBottom - shh, bw, shh);
                }
            }
            ctx.globalAlpha = 1;

            // Werte unter den Balken
            ctx.font = "9px sans-serif";
            for (i = 0; i < d.length; i++) {
                x = week.xAt(i);
                var parts = [];
                if (d[i].precipSum >= 0.1) parts.push(W.fmtNum(d[i].precipSum, 1));
                ctx.fillStyle = week.darkTheme ? "#6fb4ff" : "#1565c0";
                ctx.textAlign = "right";
                if (parts.length) ctx.fillText(parts[0], x - 1, week.barBottom + 11);
                if (d[i].sunshineMin >= 30) {
                    ctx.fillStyle = week.darkTheme ? "#ffc94a" : "#b26a00";
                    ctx.textAlign = "left";
                    ctx.fillText(W.fmtNum(d[i].sunshineMin / 60, 0) + "h", x + 1, week.barBottom + 11);
                }
            }

            // Tagesachse
            ctx.textAlign = "center";
            for (i = 0; i < d.length; i++) {
                var dt = new Date(d[i].date);
                var lbl = i === 0 ? "Heute" : W.WEEKDAYS[dt.getDay()];
                var weekend = dt.getDay() === 0 || dt.getDay() === 6;
                ctx.font = (i === 0 || weekend ? "bold " : "") + "11px sans-serif";
                ctx.fillStyle = i === 0 || weekend ? text : muted;
                ctx.fillText(lbl, week.xAt(i), week.axisY);
            }
        }
    }

    Repeater {
        model: week.days

        delegate: Image {
            x: week.xAt(index) - width / 2
            y: week.iconTop
            width: week.iconSize
            height: week.iconSize
            source: Qt.resolvedUrl("../icons/" + modelData.symbol + ".svg")
            sourceSize.width: width * 2
            sourceSize.height: height * 2
            smooth: true
        }
    }
}
