import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import org.kde.kirigami as Kirigami
import "weather.js" as W

// Aufgeklapptes Wetterfenster. Bekommt alle Daten von main.qml, damit es sich auch
// außerhalb von Plasma (Testansicht) laden lässt.
Item {
    id: view

    property string placeName: ""
    property var hours: []
    property var days: []
    property var current: null
    property var alerts: []
    property int hourIndex: -1
    property var nowHour: null
    property real nowTemp: NaN
    property string nowSymbol: "cloudy"
    property double nowMs: 0
    property double lastForecast: 0
    property bool loading: false
    property string errorText: ""
    property bool darkTheme: true
    property bool hasLocation: true

    property alias chartMode: chartCard.mode

    signal refreshRequested()
    signal configureRequested()

    readonly property var today: days.length ? days[0] : null
    readonly property color cardColor: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g,
                                               Kirigami.Theme.textColor.b, 0.06)

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.smallSpacing
        spacing: Kirigami.Units.smallSpacing

        RowLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            Kirigami.Heading {
                level: 2
                text: view.placeName
            }

            Label {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignBottom
                Layout.bottomMargin: 2
                elide: Text.ElideRight
                color: Kirigami.Theme.disabledTextColor
                font.pointSize: Kirigami.Theme.smallFont.pointSize
                text: {
                    var s = [];
                    if (view.lastForecast) s.push("Stand " + W.fmtTime(new Date(view.lastForecast)));
                    if (view.current && view.current.station) s.push("Messstation " + view.current.station);
                    s.push("Daten: Deutscher Wetterdienst");
                    return s.join("  ·  ");
                }
            }

            ToolButton {
                icon.name: "view-refresh"
                enabled: !view.loading
                onClicked: view.refreshRequested()
                ToolTip.text: "Aktualisieren"
                ToolTip.visible: hovered
            }

            ToolButton {
                icon.name: "configure"
                onClicked: view.configureRequested()
                ToolTip.text: "Ort einstellen"
                ToolTip.visible: hovered
            }
        }

        AlertBanner {
            Layout.fillWidth: true
            visible: view.alerts.length > 0
            alerts: view.alerts
        }

        Rectangle {
            Layout.fillWidth: true
            visible: view.errorText !== ""
            implicitHeight: errLabel.implicitHeight + Kirigami.Units.smallSpacing * 2
            radius: 6
            color: Qt.rgba(1, 0.6, 0.1, 0.18)

            Label {
                id: errLabel
                anchors.fill: parent
                anchors.margins: Kirigami.Units.smallSpacing
                text: view.errorText
                color: Kirigami.Theme.textColor
                wrapMode: Text.WordWrap
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Kirigami.Units.largeSpacing
            visible: view.hours.length > 0

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: Kirigami.Units.smallSpacing

                NowCard {
                    Layout.fillWidth: true
                    cardColor: view.cardColor
                    symbol: view.nowSymbol
                    temperature: view.nowTemp
                    current: view.current
                    hour: view.nowHour
                    today: view.today
                    darkTheme: view.darkTheme
                }

                HourlyChart {
                    id: chartCard
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumHeight: Kirigami.Units.gridUnit * 10
                    hours: view.hours
                    days: view.days
                    startIndex: Math.max(0, view.hourIndex)
                    darkTheme: view.darkTheme
                    cardColor: view.cardColor
                }

                SunExtras {
                    Layout.fillWidth: true
                    Layout.fillHeight: false
                    cardColor: view.cardColor
                    today: view.today
                    hours: view.hours
                    nowMs: view.nowMs
                    current: view.current
                }
            }

            DailyList {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 23
                Layout.fillHeight: true
                days: view.days
                darkTheme: view.darkTheme
                cardColor: view.cardColor
            }
        }

        Item {
            Layout.fillHeight: true
            visible: view.hours.length === 0
        }
    }

    ColumnLayout {
        anchors.centerIn: parent
        visible: !view.hasLocation
        spacing: Kirigami.Units.largeSpacing

        Image {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: Kirigami.Units.gridUnit * 5
            Layout.preferredHeight: Kirigami.Units.gridUnit * 5
            source: Qt.resolvedUrl("../icons/partly-cloudy-day.svg")
            sourceSize.width: width * 2
            sourceSize.height: height * 2
        }
        Kirigami.Heading {
            Layout.alignment: Qt.AlignHCenter
            level: 2
            text: "Willkommen!"
        }
        Label {
            Layout.alignment: Qt.AlignHCenter
            text: "Wähle zuerst deinen Ort in Deutschland."
            color: Kirigami.Theme.textColor
        }
        Button {
            Layout.alignment: Qt.AlignHCenter
            text: "Ort einstellen"
            icon.name: "mark-location"
            onClicked: view.configureRequested()
        }
    }

    Label {
        anchors.centerIn: parent
        visible: view.hasLocation && view.hours.length === 0 && view.errorText === ""
        text: "Lade Wetterdaten …"
        color: Kirigami.Theme.disabledTextColor
    }
}
