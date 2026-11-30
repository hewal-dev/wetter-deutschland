import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import org.kde.kirigami as Kirigami
import "weather.js" as W

Rectangle {
    id: card

    property color cardColor
    property string symbol: "cloudy"
    property real temperature: NaN
    property var current: null
    property var hour: null
    property var today: null
    property bool darkTheme: true

    readonly property var windSpeed: current && current.windSpeed !== null ? current.windSpeed : (hour ? hour.windSpeed : null)
    readonly property var windGust: current && current.windGust !== null ? current.windGust : (hour ? hour.windGust : null)
    readonly property var windDir: current && current.windDir !== null ? current.windDir : (hour ? hour.windDir : null)
    readonly property var feels: W.feelsLike(isNaN(temperature) ? null : temperature, windSpeed)

    implicitHeight: content.implicitHeight + Kirigami.Units.largeSpacing * 2
    radius: 8
    color: cardColor

    RowLayout {
        id: content
        anchors.fill: parent
        anchors.margins: Kirigami.Units.largeSpacing
        spacing: Kirigami.Units.largeSpacing

        Image {
            Layout.preferredWidth: Kirigami.Units.gridUnit * 4
            Layout.preferredHeight: Kirigami.Units.gridUnit * 4
            source: Qt.resolvedUrl("../icons/" + card.symbol + ".svg")
            sourceSize.width: width * 2
            sourceSize.height: height * 2
            smooth: true
        }

        ColumnLayout {
            spacing: 0

            Label {
                text: W.fmtTemp(card.temperature)
                color: W.tempTextColor(card.temperature, card.darkTheme)
                font.pixelSize: Kirigami.Units.gridUnit * 2.4
                font.bold: true
            }

            Label {
                text: W.CONDITION_TEXT[card.symbol] || ""
                color: Kirigami.Theme.textColor
                font.bold: true
            }

            Label {
                visible: card.feels !== null && Math.round(card.feels) !== Math.round(card.temperature)
                text: "gefühlt " + W.fmtTemp(card.feels)
                color: Kirigami.Theme.disabledTextColor
            }
        }

        Item { Layout.fillWidth: true }

        GridLayout {
            columns: 2
            columnSpacing: Kirigami.Units.largeSpacing
            rowSpacing: Kirigami.Units.smallSpacing

            Repeater {
                model: [
                    { label: "Wind", value: card.windSpeed === null ? "–" : Math.round(card.windSpeed) + " km/h " + W.windDirText(card.windDir) },
                    { label: "Böen", value: card.windGust === null ? "–" : Math.round(card.windGust) + " km/h" },
                    { label: "Regenchance", value: card.hour && card.hour.probability !== null ? card.hour.probability + " %" : "–" },
                    { label: "Regen heute", value: card.today ? W.fmtNum(card.today.precipSum, 1) + " mm" : "–" },
                    { label: "Luftfeuchte", value: card.current && card.current.humidity !== null ? Math.round(card.current.humidity) + " %" : "–" },
                    { label: "Bewölkung", value: card.current && card.current.cloud !== null ? card.current.cloud + " %"
                                                : (card.hour && card.hour.cloud !== null ? card.hour.cloud + " %" : "–") }
                ]

                delegate: ColumnLayout {
                    spacing: 0
                    Layout.minimumWidth: Kirigami.Units.gridUnit * 5

                    Label {
                        text: modelData.label
                        color: Kirigami.Theme.disabledTextColor
                        font.pointSize: Kirigami.Theme.smallFont.pointSize
                    }
                    Label {
                        text: modelData.value
                        color: Kirigami.Theme.textColor
                        font.bold: true
                    }
                }
            }
        }

        Rectangle {
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            color: Kirigami.Theme.disabledTextColor
            opacity: 0.3
        }

        ColumnLayout {
            spacing: 2

            Label {
                text: "Heute"
                color: Kirigami.Theme.disabledTextColor
                font.pointSize: Kirigami.Theme.smallFont.pointSize
            }
            Label {
                text: "▲ " + (card.today ? W.fmtTemp(card.today.max) : "–")
                color: card.today ? W.tempTextColor(card.today.max, card.darkTheme) : Kirigami.Theme.textColor
                font.bold: true
                font.pixelSize: Kirigami.Units.gridUnit * 1.1
            }
            Label {
                text: "▼ " + (card.today ? W.fmtTemp(card.today.min) : "–")
                color: card.today ? W.tempTextColor(card.today.min, card.darkTheme) : Kirigami.Theme.textColor
                font.bold: true
                font.pixelSize: Kirigami.Units.gridUnit * 1.1
            }
        }
    }
}
