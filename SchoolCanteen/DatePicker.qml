import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
    id: root
    width: 320
    height: 400
    property date initialDate: new Date()
    signal accepted(string dateStr)
    signal rejected()

    property var _viewDate: new Date(initialDate)
    property var _selectedDate: new Date(initialDate)

    function fmt(d) {
        return String(d.getDate()).padStart(2, '0') + "-" +
               String(d.getMonth() + 1).padStart(2, '0') + "-" +
               d.getFullYear()
    }

    function shiftMonth(delta) {
        var d = new Date(_viewDate)
        d.setMonth(d.getMonth() + delta)
        _viewDate = d
    }

    function dayDate(cellIndex) {
        var year = _viewDate.getFullYear()
        var month = _viewDate.getMonth()
        var firstDay = new Date(year, month, 1)
        var startOffset = (firstDay.getDay() + 6) % 7
        var dayNum = cellIndex - startOffset + 1
        if (dayNum < 1) return null
        var d = new Date(year, month, dayNum)
        if (d.getMonth() !== month) return null
        return d
    }

    onInitialDateChanged: {
        _viewDate = new Date(initialDate)
        _selectedDate = new Date(initialDate)
    }

    Column {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 10

        // Шапка: стрелки + месяц/год
        Row {
            spacing: 6
            anchors.horizontalCenter: parent.horizontalCenter
            Rectangle {
                width: 36; height: 36; radius: 8; color: "#f8f9fa"
                border.color: cBorder; border.width: 1
                Text { anchors.centerIn: parent; text: "‹"; font.pixelSize: 18; font.bold: true; color: "#1b4332" }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.shiftMonth(-1) }
            }
            Text {
                text: {
                    var names = ["Январь","Февраль","Март","Апрель","Май","Июнь",
                                 "Июль","Август","Сентябрь","Октябрь","Ноябрь","Декабрь"]
                    return names[_viewDate.getMonth()] + " " + _viewDate.getFullYear()
                }
                font.pixelSize: 15; font.bold: true; color: "#1b4332"
                width: 180
                horizontalAlignment: Text.AlignHCenter
                anchors.verticalCenter: parent.verticalCenter
            }
            Rectangle {
                width: 36; height: 36; radius: 8; color: "#f8f9fa"
                border.color: cBorder; border.width: 1
                Text { anchors.centerIn: parent; text: "›"; font.pixelSize: 18; font.bold: true; color: "#1b4332" }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.shiftMonth(1) }
            }
        }

        // Дни недели
        Row {
            spacing: 4
            anchors.horizontalCenter: parent.horizontalCenter
            Repeater {
                model: ["Пн","Вт","Ср","Чт","Пт","Сб","Вс"]
                Text {
                    width: 40; height: 24
                    text: modelData
                    font.pixelSize: 11; font.bold: true; color: "#6c757d"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }

        // Сетка дней 6×7
        Grid {
            anchors.horizontalCenter: parent.horizontalCenter
            rows: 6; columns: 7; spacing: 4
            Repeater {
                model: 42
                Rectangle {
                    width: 40; height: 36; radius: 6
                    color: {
                        var d = root.dayDate(index)
                        if (!d) return "transparent"
                        var same = (d.getDate() === root._selectedDate.getDate() &&
                                    d.getMonth() === root._selectedDate.getMonth() &&
                                    d.getFullYear() === root._selectedDate.getFullYear())
                        var today = new Date()
                        var isToday = (d.getDate() === today.getDate() &&
                                       d.getMonth() === today.getMonth() &&
                                       d.getFullYear() === today.getFullYear())
                        if (same) return "#2d6a4f"
                        if (isToday) return "#d8f3dc"
                        return "transparent"
                    }
                    Text {
                        anchors.centerIn: parent
                        text: root.dayDate(index) ? root.dayDate(index).getDate() : ""
                        font.pixelSize: 13
                        color: {
                            var d = root.dayDate(index)
                            if (!d) return "transparent"
                            var same = (d.getDate() === root._selectedDate.getDate() &&
                                        d.getMonth() === root._selectedDate.getMonth() &&
                                        d.getFullYear() === root._selectedDate.getFullYear())
                            return same ? "white" : "#1b4332"
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: root.dayDate(index) !== null
                        onClicked: root._selectedDate = root.dayDate(index)
                    }
                }
            }
        }

        // Кнопки — фиксированные размеры, чтобы не растягивались
        Row {
            spacing: 10
            anchors.horizontalCenter: parent.horizontalCenter
            Rectangle {
                width: 90; height: 36; radius: 8; color: "#f8f9fa"
                border.color: cBorder; border.width: 1
                Text { anchors.centerIn: parent; text: "Отмена"; font.pixelSize: 13; color: "#6c757d" }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.rejected() }
            }
            Rectangle {
                width: 90; height: 36; radius: 8; color: "#2d6a4f"
                Text { anchors.centerIn: parent; text: "ОК"; font.pixelSize: 13; font.bold: true; color: "white" }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.accepted(root.fmt(root._selectedDate)) }
            }
        }
    }
}