import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import org.kde.kirigami as Kirigami
import "weather.js" as W

RowLayout {
    id: extras

    property color cardColor
    property var today: null
    property var hours: []
    property double nowMs: 0
    property var current: null

    readonly property var trend: W.pressureTrend(hours, nowMs)
    readonly property var pressureValue: current && current.pressure !== null ? current.pressure : (trend ? trend.value : null)

    spacing: Kirigami.Units.smallSpacing

    Repeater {
        model: [
            { label: "Aufgang", value: extras.today && extras.today.rise ? W.fmtTime(new Date(extras.today.rise)) : "–", accent: "#ffa000" },
            { label: "Untergang", value: extras.today && extras.today.set ? W.fmtTime(new Date(extras.today.set)) : "–", accent: "#ff6b3d" },
            { label: "Tageslänge", value: extras.today && extras.today.daylightMin
                                          ? Math.floor(extras.today.daylightMin / 60) + " h " + W.pad(Math.round(extras.today.daylightMin % 60)) + " min" : "–",
              accent: "#ffc94a" },
            { label: "Sonne heute", value: extras.today ? W.fmtNum(extras.today.sunshineMin / 60, 1) + " h" : "–", accent: "#ffd23f" },
            { label: "Luftdruck", value: extras.pressureValue !== null ? Math.round(extras.pressureValue) + " hPa " + (extras.trend ? extras.trend.arrow : "") : "–",
              sub: extras.trend ? extras.trend.word : "", accent: "#3fbfc4" }
        ]

        delegate: Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            implicitHeight: col.implicitHeight + Kirigami.Units.smallSpacing * 2
            radius: 8
            color: extras.cardColor

            Rectangle {
                anchors.top: parent.top
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width - 16
                height: 3
                radius: 1.5
                color: modelData.accent
            }

            ColumnLayout {
                id: col
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: Kirigami.Units.smallSpacing
                anchors.topMargin: Kirigami.Units.smallSpacing + 3
                spacing: 0

                Label {
                    Layout.fillWidth: true
                    text: modelData.label
                    color: Kirigami.Theme.disabledTextColor
                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                    elide: Text.ElideRight
                }
                Label {
                    Layout.fillWidth: true
                    text: modelData.value
                    color: Kirigami.Theme.textColor
                    font.bold: true
                    elide: Text.ElideRight
                }
                Label {
                    Layout.fillWidth: true
                    text: modelData.sub || " "
                    color: Kirigami.Theme.disabledTextColor
                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                }
            }
        }
    }
}
