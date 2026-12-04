import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import org.kde.kirigami as Kirigami
import "weather.js" as W

Rectangle {
    id: list

    property var days: []
    property bool darkTheme: true
    property color cardColor

    readonly property real globalMin: {
        var m = 1e9;
        for (var i = 0; i < days.length; i++) if (days[i].min !== null) m = Math.min(m, days[i].min);
        return m === 1e9 ? 0 : Math.floor(m);
    }
    readonly property real globalMax: {
        var m = -1e9;
        for (var i = 0; i < days.length; i++) if (days[i].max !== null) m = Math.max(m, days[i].max);
        return m === -1e9 ? 1 : Math.ceil(m);
    }

    radius: 8
    color: cardColor

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.smallSpacing
        spacing: 2

        Label {
            Layout.leftMargin: Kirigami.Units.smallSpacing
            text: "10 Tage"
            color: Kirigami.Theme.disabledTextColor
            font.pointSize: Kirigami.Theme.smallFont.pointSize
            font.bold: true
        }

        Repeater {
            model: list.days

            delegate: Rectangle {
                id: row

                readonly property real rowH: height
                readonly property bool sunny: modelData.symbol === "clear-day" || modelData.symbol === "partly-cloudy-day"

                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: Kirigami.Units.gridUnit * 2
                Layout.maximumHeight: Kirigami.Units.gridUnit * 3.2
                radius: 6
                color: modelData.symbol === "clear-day"
                       ? (list.darkTheme ? "#26ffb300" : "#30ffc107")
                       : (index % 2 === 0 ? Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.04) : "transparent")

                Rectangle {
                    width: 4
                    height: parent.height - 8
                    anchors.left: parent.left
                    anchors.leftMargin: 2
                    anchors.verticalCenter: parent.verticalCenter
                    radius: 2
                    color: modelData.accent
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Kirigami.Units.largeSpacing
                    anchors.rightMargin: Kirigami.Units.smallSpacing
                    spacing: Kirigami.Units.smallSpacing

                    ColumnLayout {
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 5.2
                        Layout.maximumWidth: Kirigami.Units.gridUnit * 5.2
                        spacing: 0

                        Label {
                            text: modelData.label
                            color: Kirigami.Theme.textColor
                            font.bold: true
                        }
                        Label {
                            Layout.fillWidth: true
                            text: modelData.text
                            color: Kirigami.Theme.disabledTextColor
                            font.pointSize: Kirigami.Theme.smallFont.pointSize
                            elide: Text.ElideRight
                        }
                    }

                    Image {
                        readonly property real s: Math.min(row.rowH - 4, Kirigami.Units.gridUnit * 2.2)
                        Layout.preferredWidth: s
                        Layout.preferredHeight: s
                        source: Qt.resolvedUrl("../icons/" + modelData.symbol + ".svg")
                        sourceSize.width: s * 2
                        sourceSize.height: s * 2
                        smooth: true
                    }

                    Label {
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 1.8
                        horizontalAlignment: Text.AlignRight
                        text: W.fmtTemp(modelData.min)
                        color: W.tempTextColor(modelData.min, list.darkTheme)
                    }

                    Item {
                        id: bar
                        Layout.fillWidth: true
                        Layout.minimumWidth: Kirigami.Units.gridUnit * 3
                        Layout.preferredHeight: 6

                        readonly property real span: Math.max(1, list.globalMax - list.globalMin)

                        Rectangle {
                            anchors.fill: parent
                            radius: 3
                            color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.1)
                        }

                        Rectangle {
                            x: bar.width * (modelData.min - list.globalMin) / bar.span
                            width: Math.max(6, bar.width * (modelData.max - modelData.min) / bar.span)
                            height: parent.height
                            radius: 3
                            gradient: Gradient {
                                orientation: Gradient.Horizontal
                                GradientStop { position: 0; color: W.tempColor(modelData.min) }
                                GradientStop { position: 1; color: W.tempColor(modelData.max) }
                            }
                        }
                    }

                    Label {
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 1.8
                        text: W.fmtTemp(modelData.max)
                        color: W.tempTextColor(modelData.max, list.darkTheme)
                        font.bold: true
                    }

                    RowLayout {
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 3
                        spacing: 2
                        opacity: modelData.maxProb >= 20 ? 1 : 0.75

                        Image {
                            Layout.preferredWidth: 12
                            Layout.preferredHeight: 12
                            source: Qt.resolvedUrl("../icons/drop.svg")
                            sourceSize.width: 24
                            sourceSize.height: 24
                        }
                        Label {
                            text: modelData.maxProb + " %"
                            color: modelData.maxProb >= 20 ? (list.darkTheme ? "#6fb4ff" : "#1565c0") : Kirigami.Theme.textColor
                            font.bold: modelData.maxProb >= 50
                            font.pointSize: Kirigami.Theme.smallFont.pointSize
                        }
                    }

                    RowLayout {
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 2.8
                        spacing: 2
                        opacity: modelData.sunshineMin >= 60 ? 1 : 0.75

                        Image {
                            Layout.preferredWidth: 14
                            Layout.preferredHeight: 14
                            source: Qt.resolvedUrl("../icons/sun-small.svg")
                            sourceSize.width: 28
                            sourceSize.height: 28
                        }
                        Label {
                            text: W.fmtNum(modelData.sunshineMin / 60, 1) + " h"
                            color: row.sunny || modelData.sunshineMin >= 60 ? (list.darkTheme ? "#ffc94a" : "#b26a00") : Kirigami.Theme.textColor
                            font.bold: row.sunny
                            font.pointSize: Kirigami.Theme.smallFont.pointSize
                        }
                    }
                }

                MouseArea {
                    id: hover
                    anchors.fill: parent
                    hoverEnabled: true
                }

                Rectangle {
                    anchors.fill: parent
                    radius: 6
                    color: "transparent"
                    border.color: modelData.accent
                    border.width: 1
                    visible: hover.containsMouse
                }
            }
        }
    }
}
