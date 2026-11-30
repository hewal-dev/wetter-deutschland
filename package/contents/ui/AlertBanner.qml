import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import org.kde.kirigami as Kirigami
import "weather.js" as W

ColumnLayout {
    id: banner

    property var alerts: []

    spacing: Kirigami.Units.smallSpacing

    Repeater {
        model: banner.alerts

        delegate: Rectangle {
            id: box

            property bool open: false

            Layout.fillWidth: true
            implicitHeight: col.implicitHeight + Kirigami.Units.smallSpacing * 2
            radius: 6
            color: modelData.color

            ColumnLayout {
                id: col
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: Kirigami.Units.smallSpacing
                anchors.leftMargin: Kirigami.Units.largeSpacing
                anchors.rightMargin: Kirigami.Units.largeSpacing
                spacing: 2

                RowLayout {
                    Layout.fillWidth: true

                    Label {
                        text: "⚠  " + modelData.event
                        color: modelData.textColor
                        font.bold: true
                    }
                    Label {
                        Layout.fillWidth: true
                        text: modelData.label
                        color: modelData.textColor
                        opacity: 0.85
                        font.pointSize: Kirigami.Theme.smallFont.pointSize
                    }
                    Label {
                        text: {
                            var s = [];
                            if (modelData.onset && modelData.onset > Date.now()) s.push("ab " + W.fmtWhen(new Date(modelData.onset)));
                            if (modelData.expires) s.push("bis " + W.fmtWhen(new Date(modelData.expires)));
                            return s.join(" ");
                        }
                        color: modelData.textColor
                        font.bold: true
                    }
                    Label {
                        text: box.open ? "▴" : "▾"
                        color: modelData.textColor
                    }
                }

                Label {
                    Layout.fillWidth: true
                    visible: modelData.description !== ""
                    text: modelData.description
                    color: modelData.textColor
                    wrapMode: Text.WordWrap
                    maximumLineCount: box.open ? 20 : 2
                    elide: Text.ElideRight
                }

                Label {
                    Layout.fillWidth: true
                    visible: box.open && modelData.instruction !== ""
                    text: modelData.instruction
                    color: modelData.textColor
                    opacity: 0.9
                    wrapMode: Text.WordWrap
                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: box.open = !box.open
            }
        }
    }
}
