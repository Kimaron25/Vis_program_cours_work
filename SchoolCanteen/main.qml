import QtQuick 2.15
import QtQuick.Window 2.15
import QtQuick.Controls 2.15
import QtQuick.Dialogs 1.3

Window {
    id: win
    width: 1400
    height: 900
    visible: true
    title: "Школьная столовая"
    color: "#f5f7f6"
    onClosing: {
        dataManager.saveData()
    }

    property string currentScreen: "login"
    property string adminSection: "overview"
    property string studentSection: "menu"
    property string studentName: ""
    property double studentBalance: 0
    property double avgMealPrice: 0
    property double revenue: 0
    property int activeDay: 0
    property string selectedDate: ""
    property string adminDateFilter: ""
    property string mealCategoryFilter: "Все"
    property string mealPriceFilter: "Все"
    property string mealSearchText: ""
    property int confirmDeleteMealIndex: -1
    property var weekDates: []
    property var todayMeals: []
    property var todayOrder: null
    property var studentsModel: []
    property var ordersModel: []
    property var studentOrders: []
    property var chartData: []
    property int chartMax: 1

    readonly property color cDark: "#1b4332"
    readonly property color cGreen: "#2d6a4f"
    readonly property color cGreen2: "#40916c"
    readonly property color cChip: "#d8f3dc"
    readonly property color cMuted: "#6c757d"
    readonly property color cBorder: "#e9ecef"
    readonly property color cRed: "#e63946"
    readonly property color cRedBg: "#fde8e8"

    function refreshStudents() { studentsModel = dataManager.studentList() }
    function refreshOrders() { ordersModel = dataManager.getOrderHistory() }

    function getTodayFormatted() {
        var d = new Date()
        return String(d.getDate()).padStart(2, '0') + "-" +
               String(d.getMonth() + 1).padStart(2, '0') + "-" +
               d.getFullYear()
    }

    function parseDateDDMMYYYY(s) {
        if (!s || s.length < 10) return new Date()
        var p = s.split("-")
        return new Date(parseInt(p[2]), parseInt(p[1]) - 1, parseInt(p[0]))
    }

    function generateWeekDates() {
        var dates = []
        var today = new Date()
        var dayNames = ["ВС", "ПН", "ВТ", "СР", "ЧТ", "ПТ", "СБ"]
        var monthNames = ["января", "февраля", "марта", "апреля", "мая", "июня",
                         "июля", "августа", "сентября", "октября", "ноября", "декабря"]
        for (var i = 0; i < 5; i++) {
            var d = new Date(today)
            d.setDate(today.getDate() + i)
            dates.push({
                d: dayNames[d.getDay()],
                date: d.getDate() + " " + monthNames[d.getMonth()],
                realDate: String(d.getDate()).padStart(2, '0') + "-" +
                         String(d.getMonth() + 1).padStart(2, '0') + "-" +
                         d.getFullYear()
            })
        }
        weekDates = dates
        selectedDate = dates.length > 0 ? dates[0].realDate : getTodayFormatted()
    }

    function updateTodayMeals() {
        todayMeals = dataManager.mealList()
        var s = 0
        for (var j = 0; j < todayMeals.length; j++) s += todayMeals[j].price
        avgMealPrice = todayMeals.length > 0 ? s / todayMeals.length : 0
    }

    function updateTodayOrder() {
        if (studentName === "" || ordersModel.length === 0) { todayOrder = null; return }
        for (var i = ordersModel.length - 1; i >= 0; i--) {
            var parts = ordersModel[i].split("|")
            if (parts.length >= 4 && parts[0] === studentName && parts[3] === selectedDate) {
                todayOrder = { meal: parts[1], price: parts[2], date: parts[3] }
                return
            }
        }
        todayOrder = null
    }

    function updateStudentOrders() {
        var result = []
        for (var i = 0; i < ordersModel.length; i++) {
            var parts = ordersModel[i].split("|")
            if (parts.length >= 4 && parts[0] === studentName && parts[3] === selectedDate) {
                result.push(ordersModel[i])
            }
        }
        studentOrders = result
    }

    function updateChart() {
        var sums = {}
        for (var i = 0; i < ordersModel.length; i++) {
            var parts = ordersModel[i].split("|")
            if (parts.length >= 4) {
                var date = parts[3]
                sums[date] = (sums[date] || 0) + (parseFloat(parts[2]) || 0)
            }
        }
        var dates = Object.keys(sums).sort()
        var result = []
        var maxVal = 1
        for (var j = 0; j < dates.length; j++) {
            result.push({d: dates[j], v: Math.round(sums[dates[j]])})
            if (sums[dates[j]] > maxVal) maxVal = sums[dates[j]]
        }
        chartData = result
        chartMax = maxVal
    }

    function updateRevenue() {
        var s = 0
        for (var i = 0; i < ordersModel.length; i++) {
            var parts = ordersModel[i].split("|")
            if (parts.length >= 3) s += parseFloat(parts[2]) || 0
        }
        revenue = s
    }

    function orderMeal(mealIndex, mealPrice) {
        if (studentName === "") return
        if (studentBalance < mealPrice) { errorOv.visible = true; return }
        var ok = dataManager.buyMeal(mealIndex, dataManager.currentUserIndex(), selectedDate)
        if (ok) {
            refreshOrders()
            studentBalance = dataManager.currentUserBalance()
            updateTodayOrder()
            updateStudentOrders()
            updateChart()
            updateRevenue()
            successOv.visible = true
        } else {
            errorOv.visible = true
        }
    }

    function refreshUserInfo() {
        studentName = dataManager.currentUserLogin()
        studentBalance = dataManager.currentUserBalance()
    }

    Component.onCompleted: {
        generateWeekDates()
        refreshStudents()
        refreshOrders()
        updateTodayMeals()
        updateTodayOrder()
        updateStudentOrders()
        refreshUserInfo()
        updateChart()
        updateRevenue()
        adminDateFilter = getTodayFormatted()
    }

    Connections {
        target: dataManager
        function onStudentsChanged() {
            refreshStudents()
            refreshUserInfo()
            updateStudentOrders()
        }
        function onOrdersChanged() {
            refreshOrders()
            updateStudentOrders()
            updateChart()
            updateRevenue()
        }
        function onCurrentUserChanged() {
            refreshUserInfo()
            updateTodayOrder()
            updateStudentOrders()
        }
    }

    Connections {
        target: mealModel
        function onModelReset() { updateTodayMeals() }
        function onRowsInserted() { updateTodayMeals() }
        function onRowsRemoved() { updateTodayMeals() }
    }

    // ===== ЭКРАН 1: ВЫБОР РОЛИ =====
    Rectangle {
        anchors.fill: parent
        visible: currentScreen === "login"
        color: "#fafbfa"

        Item {
            id: headerBar
            anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right
            height: 80
            Rectangle {
                id: logoBox
                x: 40; y: 20
                width: 44; height: 44; radius: 10; color: cGreen
                Text { anchors.centerIn: parent; text: "🍴"; font.pixelSize: 22; color: "white" }
            }
            Column {
                x: logoBox.x + logoBox.width + 12; y: logoBox.y + 2; spacing: 2
                Text { text: "Школьная столовая"; font.pixelSize: 18; font.bold: true; color: cDark }
                Text { text: "Вкусно. Полезно. Вовремя."; font.pixelSize: 12; color: cMuted }
            }
            Text {
                anchors.right: parent.right; anchors.rightMargin: 40; anchors.verticalCenter: parent.verticalCenter
                text: "ШКОЛА № 42"; font.pixelSize: 12; color: cMuted
            }
            Rectangle { anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right; height: 1; color: cBorder }
        }

        Column {
            anchors.top: headerBar.bottom; anchors.topMargin: 40
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 28
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 240; height: 32; radius: 16; color: cChip
                Text { anchors.centerIn: parent; text: "ЗАБОТА О КАЖДОМ УЧЕНИКЕ"; font.pixelSize: 11; font.bold: true; color: cGreen }
            }
            Column {
                anchors.horizontalCenter: parent.horizontalCenter; spacing: 4
                Text { text: "Большая перемена —"; font.pixelSize: 48; font.bold: true; color: cDark }
                Text { text: "время подкрепиться"; font.pixelSize: 48; font.bold: true; color: cDark }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Меню на каждый день, удобные заказы и всё питание под контролем.\nВыберите, как вы хотите войти."
                font.pixelSize: 15; color: cMuted; horizontalAlignment: Text.AlignHCenter; width: 500
            }
            Row {
                spacing: 24; anchors.horizontalCenter: parent.horizontalCenter
                Rectangle {
                    width: 360; height: 220; radius: 16; color: "white"; border.color: cBorder; border.width: 1
                    Column {
                        anchors.fill: parent; anchors.margins: 24; spacing: 12
                        Rectangle { width: 48; height: 48; radius: 12; color: cChip; Text { anchors.centerIn: parent; text: "🎓"; font.pixelSize: 22 } }
                        Text { text: "Я ученик"; font.pixelSize: 22; font.bold: true; color: cDark }
                        Text { text: "Выбирайте любимые блюда\nи следите за своим балансом."; font.pixelSize: 13; color: cMuted; width: 280 }
                        Item { width: 1; height: 1 }
                        Item {
                            width: parent.width; height: 36
                            Text { anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; text: "Перейти к меню"; font.pixelSize: 14; font.bold: true; color: cGreen }
                            Text { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; text: "→"; font.pixelSize: 20; color: cGreen }
                        }
                    }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: currentScreen = "selectStudent" }
                }
                Rectangle {
                    width: 360; height: 220; radius: 16; color: "white"; border.color: cBorder; border.width: 1
                    Column {
                        anchors.fill: parent; anchors.margins: 24; spacing: 12
                        Rectangle { width: 48; height: 48; radius: 12; color: cRedBg; Text { anchors.centerIn: parent; text: "📋"; font.pixelSize: 22 } }
                        Text { text: "Я администратор"; font.pixelSize: 22; font.bold: true; color: cDark }
                        Text { text: "Управляйте меню, заказами\nи питанием всей школы."; font.pixelSize: 13; color: cMuted; width: 280 }
                        Item { width: 1; height: 1 }
                        Item {
                            width: parent.width; height: 36
                            Text { anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; text: "Открыть панель"; font.pixelSize: 14; font.bold: true; color: cGreen }
                            Text { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; text: "→"; font.pixelSize: 20; color: cGreen }
                        }
                    }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { adminSection = "overview"; currentScreen = "admin" } }
                }
            }
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Свежие продукты  ·  Сбалансированное питание  ·  Простые заказы"; font.pixelSize: 12; color: cMuted }
        }

        Item {
            anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right; height: 60
            Rectangle { anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right; height: 1; color: cBorder }
            Text { anchors.left: parent.left; anchors.leftMargin: 40; anchors.verticalCenter: parent.verticalCenter; text: "© 2025 Школьная столовая"; font.pixelSize: 12; color: cMuted }
            Text { anchors.right: parent.right; anchors.rightMargin: 40; anchors.verticalCenter: parent.verticalCenter; text: "Есть вопросы? Обратитесь к классному руководителю"; font.pixelSize: 12; color: cMuted }
        }
    }

    // ===== ЭКРАН 2: ВЫБОР УЧЕНИКА =====
    Rectangle {
        anchors.fill: parent
        visible: currentScreen === "selectStudent"
        Column {
            anchors.centerIn: parent; spacing: 24
            Text { text: "Выберите ученика"; font.pixelSize: 32; font.bold: true; color: cDark; anchors.horizontalCenter: parent.horizontalCenter }
            Text { text: "Для оформления заказа выберите свой профиль"; font.pixelSize: 16; color: cMuted; anchors.horizontalCenter: parent.horizontalCenter }
            ListView {
                width: 500; height: 450; model: studentsModel; clip: true; spacing: 12
                delegate: Rectangle {
                    width: 480; height: 70; radius: 12; color: "white"; border.color: cBorder; border.width: 1
                    Item {
                        x: 16; y: 16; width: 448; height: 38
                        Rectangle { width: 40; height: 40; radius: 20; color: cChip; Text { anchors.centerIn: parent; text: "👤"; font.pixelSize: 20 } }
                        Column {
                            x: 54; y: 0; spacing: 2
                            Text { text: modelData ? modelData.login : ""; font.pixelSize: 17; font.bold: true; color: cDark }
                            Text { text: "Баланс: " + (modelData ? modelData.balance.toFixed(0) : "0") + " ₽"; font.pixelSize: 13; color: cMuted }
                        }
                        Rectangle {
                            x: 368; y: 2; width: 80; height: 36; radius: 8; color: cGreen
                            Text { anchors.centerIn: parent; text: "Войти"; color: "white"; font.bold: true; font.pixelSize: 14 }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { if (modelData) { dataManager.setCurrentUser(modelData.index); currentScreen = "student" } } }
                        }
                    }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { if (modelData) { dataManager.setCurrentUser(modelData.index); currentScreen = "student" } } }
                }
            }
            Button { text: "← Назад"; font.pixelSize: 14; onClicked: currentScreen = "login" }
        }
    }

    // ===== ЭКРАН 3: УЧЕНИК =====
    Rectangle {
        anchors.fill: parent
        visible: currentScreen === "student"
        color: "#f5f7f6"

        Rectangle {
            id: studentSb
            width: 240; anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.left: parent.left
            color: "white"; border.color: cBorder; border.width: 1
            Item {
                anchors.fill: parent; anchors.margins: 18
                Item {
                    id: stuLogo; width: parent.width; height: 56
                    Rectangle { width: 44; height: 44; radius: 10; color: cGreen; Text { anchors.centerIn: parent; text: "🍴"; font.pixelSize: 20; color: "white" } }
                    Column {
                        x: 54; y: 4; spacing: 2
                        Text { text: "Школьная"; font.pixelSize: 15; font.bold: true; color: cDark }
                        Text { text: "столовая"; font.pixelSize: 15; font.bold: true; color: cDark }
                    }
                }
                Text { id: stuLabel; text: "ЛИЧНЫЙ КАБИНЕТ"; font.pixelSize: 11; color: cMuted; x: 0; y: stuLogo.y + stuLogo.height + 12 }
                Item {
                    id: stuMenu; x: 0; y: stuLabel.y + stuLabel.height + 12; width: parent.width; height: 180
                    Rectangle {
                        y: 0; width: parent.width; height: 46; radius: 10; color: studentSection === "menu" ? cChip : "transparent"
                        Text { text: "📋"; font.pixelSize: 17; x: 14; y: 14 }
                        Text { text: "Меню на сегодня"; font.pixelSize: 14; font.bold: studentSection === "menu"; color: studentSection === "menu" ? cGreen : cDark; x: 42; y: 15 }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: studentSection = "menu" }
                    }
                    Rectangle {
                        y: 54; width: parent.width; height: 46; radius: 10; color: studentSection === "orders" ? cChip : "transparent"
                        Text { text: "📄"; font.pixelSize: 17; x: 14; y: 14 }
                        Text { text: "Мои заказы"; font.pixelSize: 14; font.bold: studentSection === "orders"; color: studentSection === "orders" ? cGreen : cDark; x: 42; y: 15 }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: studentSection = "orders" }
                    }
                    Rectangle {
                        y: 108; width: parent.width; height: 46; radius: 10; color: studentSection === "balance" ? cChip : "transparent"
                        Text { text: "💳"; font.pixelSize: 17; x: 14; y: 14 }
                        Text { text: "Мой баланс"; font.pixelSize: 14; font.bold: studentSection === "balance"; color: studentSection === "balance" ? cGreen : cDark; x: 42; y: 15 }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: studentSection = "balance" }
                    }
                }
                Rectangle {
                    id: scheduleCard; anchors.bottom: switchRoleBtn.top; anchors.bottomMargin: 16
                    width: parent.width; height: 110; radius: 12; color: "#fafbfa"; border.color: cBorder; border.width: 1
                    Column {
                        anchors.fill: parent; anchors.margins: 14; spacing: 6
                        Text { text: "Обед по расписанию"; font.pixelSize: 13; font.bold: true; color: cDark }
                        Text { text: "Ваша перемена:"; font.pixelSize: 11; color: cMuted }
                        Text { text: "12:00–12:20"; font.pixelSize: 12; font.bold: true; color: cDark }
                        Text { text: "Не забудьте пообедать!"; font.pixelSize: 11; color: cMuted }
                    }
                }
                Rectangle {
                    id: switchRoleBtn; anchors.bottom: parent.bottom
                    width: parent.width; height: 44; radius: 10; color: cChip
                    Text { text: "↩"; font.pixelSize: 16; x: 14; y: 14 }
                    Text { text: "Сменить роль"; font.pixelSize: 14; color: cGreen; font.bold: true; x: 42; y: 15 }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: currentScreen = "login" }
                }
            }
        }

        Item {
            id: stuHeader
            anchors.top: parent.top; anchors.left: studentSb.right; anchors.right: parent.right; height: 70
            Column {
                x: 28; y: 14; spacing: 2
                Text { text: "Школа № 42"; font.pixelSize: 16; font.bold: true; color: cDark }
                Text { text: "Электронная система питания"; font.pixelSize: 12; color: cMuted }
            }
            Text { anchors.horizontalCenter: parent.horizontalCenter; anchors.verticalCenter: parent.verticalCenter; text: " "; font.pixelSize: 14; color: cMuted }
            Rectangle {
                anchors.right: parent.right; anchors.rightMargin: 28; anchors.verticalCenter: parent.verticalCenter
                width: 280; height: 46; radius: 12; color: "white"; border.color: cBorder; border.width: 1
                Column {
                    x: 14; y: 8; spacing: 2
                    Text { text: studentName.length ? studentName : "Ученик"; font.pixelSize: 13; font.bold: true; color: cDark }
                    Text { text: "Ученик · 7 «Б» класс"; font.pixelSize: 11; color: cMuted }
                }
                Rectangle {
                    anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
                    width: 70; height: 26; radius: 13; color: cChip
                    Text { anchors.centerIn: parent; text: "Ученик"; font.pixelSize: 11; color: cGreen; font.bold: true }
                }
            }
            Text {
                anchors.right: parent.right
                anchors.rightMargin: 320
                anchors.verticalCenter: parent.verticalCenter
                text: studentBalance.toFixed(0) + " ₽"
                font.pixelSize: 16
                font.bold: true
                color: cGreen
            }
            Rectangle { anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right; height: 1; color: cBorder }
        }

        Flickable {
            anchors.left: studentSb.right; anchors.top: stuHeader.bottom; anchors.bottom: parent.bottom; anchors.right: parent.right
            contentHeight: stuContent.implicitHeight + 40
            clip: true

            Column {
                id: stuContent
                anchors.left: parent.left; anchors.right: parent.right
                anchors.leftMargin: 28; anchors.rightMargin: 28
                anchors.top: parent.top; anchors.topMargin: 24
                spacing: 20

                Column {
                    width: parent.width; spacing: 20
                    visible: studentSection === "menu"

                    Column {
                        spacing: 4
                        Text { text: "Привет, " + (studentName.length ? studentName.split(" ")[0] : "друг") + "!"; font.pixelSize: 32; font.bold: true; color: cDark }
                        Text { text: "Хороший день начинается с вкусного обеда."; font.pixelSize: 14; color: cMuted }
                    }

                    Row {
                        spacing: 16
                        Rectangle {
                            width: 680; height: 70; radius: 12; color: "white"; border.color: cBorder; border.width: 1
                            Row {
                                anchors.fill: parent; anchors.margins: 12; spacing: 6
                                Repeater {
                                    model: weekDates
                                    Rectangle {
                                        width: 92; height: 46; radius: 10
                                        color: activeDay === index ? cGreen : "transparent"
                                        Text { text: modelData.d; font.pixelSize: 10; color: activeDay === index ? cChip : cMuted; x: 8; y: 8 }
                                        Text { text: modelData.date; font.pixelSize: 12; font.bold: true; color: activeDay === index ? "white" : cDark; x: 8; y: 24 }
                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                activeDay = index
                                                selectedDate = modelData.realDate
                                                updateStudentOrders()
                                                updateTodayOrder()
                                            }
                                        }
                                    }
                                }
                                Rectangle {
                                    width: 92; height: 46; radius: 10
                                    color: activeDay === -1 ? cGreen : "transparent"
                                    border.color: cBorder; border.width: 1
                                    Text {
                                        anchors.centerIn: parent
                                        text: activeDay === -1 ? "✓" : "📅"
                                        font.pixelSize: 14
                                        color: activeDay === -1 ? "white" : cDark
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        y: 6
                                    }
                                    Text {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        anchors.bottom: parent.bottom
                                        anchors.bottomMargin: 6
                                        text: activeDay === -1 ? selectedDate : "Другой"
                                        font.pixelSize: 9; font.bold: true
                                        color: activeDay === -1 ? "white" : cDark
                                        wrapMode: Text.Wrap
                                        width: parent.width - 8
                                        horizontalAlignment: Text.AlignHCenter
                                    }
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            stuDatePicker.initialDate = parseDateDDMMYYYY(selectedDate)
                                            stuDateOverlay.visible = true
                                        }
                                    }
                                }
                            }
                        }
                        Rectangle {
                            width: 340; height: 140; radius: 16; color: cGreen
                            Column {
                                anchors.fill: parent; anchors.margins: 20; spacing: 8
                                Row {
                                    spacing: 16
                                    Text { text: "Мой баланс"; font.pixelSize: 13; color: cChip }
                                    Item { width: 1; height: 1 }
                                    Text { text: "Лицевой счёт · 004271"; font.pixelSize: 11; color: cChip }
                                }
                                Item { width: 1; height: 10 }
                                Text { text: studentBalance.toFixed(0) + " ₽"; font.pixelSize: 40; font.bold: true; color: "white" }
                                Text { text: avgMealPrice > 0 ? "Хватит ещё на " + Math.floor(studentBalance / avgMealPrice) + " покупок" : "Добавьте блюда в меню"; font.pixelSize: 12; color: cChip }
                            }
                        }
                    }

                    Row {
                        spacing: 12
                        TextField {
                            id: mealSearch
                            width: 180; height: 36; font.pixelSize: 13
                            placeholderText: "🔍 Поиск блюда..."
                            onTextChanged: mealSearchText = text
                            background: Rectangle {
                                radius: 8
                                color: "white"
                                border.color: cBorder
                                border.width: 1
                            }
                        }
                        ComboBox {
                            id: categoryFilter
                            width: 140; font.pixelSize: 13
                            model: ["Все", "Завтрак", "Обед", "Перекус"]
                            onCurrentTextChanged: mealCategoryFilter = currentText
                        }
                        ComboBox {
                            id: priceFilter
                            width: 140; font.pixelSize: 13
                            model: ["Все", "До 50 ₽", "50–100 ₽", "От 100 ₽"]
                            onCurrentTextChanged: mealPriceFilter = currentText
                        }
                        ComboBox {
                            id: sortFilter
                            width: 140; font.pixelSize: 13
                            model: ["По умолч.", "По цене ↑", "По цене ↓", "По имени"]
                            onCurrentIndexChanged: {
                                if (currentIndex === 0)
                                    todayMeals = dataManager.mealList()
                                else {
                                    var mode = ["default", "price_asc", "price_desc", "name"][currentIndex]
                                    todayMeals = dataManager.getMealsSorted(mode)
                                }
                            }
                        }
                        Rectangle {
                            width: 90; height: 36; radius: 8; color: cMuted
                            Text { anchors.centerIn: parent; text: "Сброс"; color: "white"; font.pixelSize: 13 }
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    categoryFilter.currentIndex = 0
                                    priceFilter.currentIndex = 0
                                    sortFilter.currentIndex = 0
                                    mealSearch.text = ""
                                    mealCategoryFilter = "Все"
                                    mealPriceFilter = "Все"
                                    mealSearchText = ""
                                    todayMeals = dataManager.mealList()
                                }
                            }
                        }
                    }

                    Row {
                        spacing: 16
                        Rectangle {
                            width: 680; radius: 16; color: "white"; border.color: cBorder; border.width: 1
                            height: menuInner.implicitHeight + 48
                            Column {
                                id: menuInner
                                anchors.left: parent.left; anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.leftMargin: 24; anchors.rightMargin: 24; anchors.topMargin: 24
                                spacing: 16
                                Text { text: "МЕНЮ НА СЕГОДНЯ"; font.pixelSize: 11; color: cMuted }
                                Text { text: "Выберите блюдо и нажмите «Заказать»"; font.pixelSize: 18; font.bold: true; color: cDark }
                                Rectangle { width: parent.width; height: 1; color: cBorder }
                                Column {
                                    width: parent.width; spacing: 16

                                    Repeater {
                                        model: {
                                            var filtered = []
                                            for (var i = 0; i < todayMeals.length; i++) {
                                                var meal = todayMeals[i]
                                                var catMatch = (mealCategoryFilter === "Все") ||
                                                              (mealCategoryFilter === "Завтрак" && meal.categoryId === 1) ||
                                                              (mealCategoryFilter === "Обед" && meal.categoryId === 2) ||
                                                              (mealCategoryFilter === "Перекус" && meal.categoryId === 3)
                                                var priceMatch = (mealPriceFilter === "Все") ||
                                                                (mealPriceFilter === "До 50 ₽" && meal.price <= 50) ||
                                                                (mealPriceFilter === "50–100 ₽" && meal.price > 50 && meal.price <= 100) ||
                                                                (mealPriceFilter === "От 100 ₽" && meal.price > 100)
                                                var searchMatch = mealSearchText === "" ||
                                                                 meal.name.toLowerCase().indexOf(mealSearchText.toLowerCase()) !== -1
                                                if (catMatch && priceMatch && searchMatch) filtered.push(meal)
                                            }
                                            return filtered
                                        }
                                        Row {
                                            spacing: 14
                                            Rectangle {
                                                width: 36; height: 36; radius: 18; color: cChip
                                                Text { anchors.centerIn: parent; text: (index + 1 < 10 ? "0" : "") + (index + 1); font.pixelSize: 13; font.bold: true; color: cGreen }
                                            }
                                            Column {
                                                width: 420; spacing: 4
                                                Text { text: modelData.categoryId === 1 ? "завтрак" : (modelData.categoryId === 2 ? "горячее блюдо" : "напиток и дополнение"); font.pixelSize: 11; color: cMuted }
                                                Row {
                                                    spacing: 16
                                                    Text { text: modelData.name; font.pixelSize: 16; font.bold: true; color: cDark }
                                                    Item { width: 1; height: 1 }
                                                    Text { text: modelData.price + " ₽"; font.pixelSize: 13; color: cMuted }
                                                }
                                            }
                                            Rectangle {
                                                width: 120; height: 44; radius: 8; color: cGreen
                                                anchors.verticalCenter: parent.verticalCenter
                                                Text { anchors.centerIn: parent; text: "Заказать"; color: "white"; font.bold: true; font.pixelSize: 13 }
                                                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: orderMeal(modelData.index, modelData.price) }
                                            }
                                        }
                                    }

                                    Text {
                                        visible: {
                                            var count = 0
                                            for (var i = 0; i < todayMeals.length; i++) {
                                                var meal = todayMeals[i]
                                                var catMatch = (mealCategoryFilter === "Все") ||
                                                              (mealCategoryFilter === "Завтрак" && meal.categoryId === 1) ||
                                                              (mealCategoryFilter === "Обед" && meal.categoryId === 2) ||
                                                              (mealCategoryFilter === "Перекус" && meal.categoryId === 3)
                                                var priceMatch = (mealPriceFilter === "Все") ||
                                                                (mealPriceFilter === "До 50 ₽" && meal.price <= 50) ||
                                                                (mealPriceFilter === "50–100 ₽" && meal.price > 50 && meal.price <= 100) ||
                                                                (mealPriceFilter === "От 100 ₽" && meal.price > 100)
                                                var searchMatch = mealSearchText === "" ||
                                                                 meal.name.toLowerCase().indexOf(mealSearchText.toLowerCase()) !== -1
                                                if (catMatch && priceMatch && searchMatch) count++
                                            }
                                            return count === 0
                                        }
                                        text: "Блюда не найдены. Попробуйте изменить фильтры."
                                        font.pixelSize: 14; color: cMuted
                                        anchors.horizontalCenter: parent.horizontalCenter
                                    }
                                }
                            }
                        }
                        Rectangle {
                            width: 340; radius: 16; color: "white"; border.color: cBorder; border.width: 1
                            height: yourOrderCol.implicitHeight + 40
                            Column {
                                id: yourOrderCol
                                anchors.left: parent.left; anchors.right: parent.right
                                anchors.leftMargin: 20; anchors.rightMargin: 20; anchors.top: parent.top; anchors.topMargin: 20
                                spacing: 14
                                Text { text: "Ваш заказ на " + selectedDate; font.pixelSize: 18; font.bold: true; color: cDark }
                                Rectangle {
                                    width: 160; height: 26; radius: 13; color: todayOrder ? cChip : cBorder
                                    Text { anchors.centerIn: parent; text: todayOrder ? "✓ Заказ подтверждён" : "Заказ не оформлен"; font.pixelSize: 11; color: todayOrder ? cGreen : cMuted }
                                }
                                Row {
                                    visible: todayOrder !== null
                                    spacing: 16
                                    Text { text: todayOrder ? todayOrder.meal : ""; font.pixelSize: 14; font.bold: true; color: cDark }
                                    Item { width: 1; height: 1 }
                                    Text { text: (todayOrder ? todayOrder.price : "0") + " ₽"; font.pixelSize: 14; font.bold: true; color: cDark }
                                }
                                Text { visible: todayOrder !== null; text: "1 порция"; font.pixelSize: 12; color: cMuted }
                                Text {
                                    visible: todayOrder === null
                                    text: "Выберите блюдо в меню и нажмите «Заказать»."
                                    font.pixelSize: 13; color: cMuted; wrapMode: Text.Wrap; width: parent.width
                                }
                                Rectangle { visible: todayOrder !== null; width: parent.width; height: 1; color: cBorder }
                                Text { visible: todayOrder !== null; text: "Время получения"; font.pixelSize: 12; color: cMuted }
                                Text { visible: todayOrder !== null; text: "12:00–12:20"; font.pixelSize: 20; font.bold: true; color: cDark }
                                Text { visible: todayOrder !== null; text: "Столовая · 1 этаж"; font.pixelSize: 12; color: cMuted }
                                Rectangle {
                                    visible: todayOrder !== null
                                    width: parent.width; height: 36; radius: 8; color: "#f5f7f6"
                                    Row {
                                        anchors.fill: parent; anchors.margins: 10
                                        Text { text: "Номер заказа"; font.pixelSize: 12; color: cMuted }
                                        Item { width: 1; height: 1 }
                                        Text { text: "№ " + ordersModel.length; font.pixelSize: 13; font.bold: true; color: cGreen }
                                    }
                                }
                            }
                        }
                    }

                    Rectangle {
                        width: parent.width; height: 90; radius: 16; color: "#f5ebe0"
                        Column {
                            anchors.fill: parent; anchors.margins: 20; spacing: 6
                            Text { text: "Важно знать о составе"; font.pixelSize: 15; font.bold: true; color: cDark }
                            Text { text: "Обед содержит глютен, молоко и яйца. Если у вас есть пищевая аллергия, сообщите классному руководителю — мы поможем подобрать питание."; font.pixelSize: 13; color: cMuted; wrapMode: Text.Wrap; width: parent.width }
                        }
                    }
                    Text { text: "Меню составлено с учётом рекомендаций по школьному питанию."; font.pixelSize: 12; color: cMuted }
                }

                Column {
                    width: parent.width; spacing: 20
                    visible: studentSection === "orders"

                    Text { text: "Мои заказы"; font.pixelSize: 28; font.bold: true; color: cDark }
                    Text { text: "Дата: " + selectedDate; font.pixelSize: 14; color: cMuted }
                    Rectangle {
                        width: parent.width; height: 400; radius: 16; color: "white"; border.color: cBorder; border.width: 1
                        Column {
                            anchors.fill: parent; anchors.margins: 20; spacing: 12
                            Text { text: "История заказов ученика: " + studentName; font.pixelSize: 14; color: cMuted }
                            ListView {
                                width: parent.width; height: 320
                                model: studentOrders
                                clip: true
                                delegate: Rectangle {
                                    width: parent.width - 40; height: 50; radius: 8; color: "#f8f9fa"; border.color: cBorder; border.width: 1
                                    property var parts: (modelData || "").split("|")
                                    Item {
                                        x: 14; y: 12; width: parent.width - 28; height: 26
                                        Text { 
                                            text: parts[0] || ""
                                            font.pixelSize: 14; color: cDark; 
                                            width: 280; 
                                            font.bold: true
                                            elide: Text.ElideRight
                                        }
                                        Text { 
                                            text: parts[1] || ""
                                            font.pixelSize: 14; color: cDark; 
                                            x: 290; width: 220
                                            elide: Text.ElideRight
                                        }
                                        Text { 
                                            text: (parts[2] || "0") + " ₽"
                                            font.pixelSize: 14; color: cGreen; 
                                            x: 520; width: 100; 
                                            font.bold: true 
                                        }
                                        Text { 
                                            text: parts[3] || ""
                                            font.pixelSize: 14; color: cMuted; 
                                            x: 630; width: 150 
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                Column {
                    width: parent.width; spacing: 20
                    visible: studentSection === "balance"

                    Text { text: "Мой баланс"; font.pixelSize: 28; font.bold: true; color: cDark }
                    Rectangle {
                        width: parent.width; height: 200; radius: 16; color: cGreen
                        Column {
                            anchors.fill: parent; anchors.margins: 30; spacing: 12
                            Text { text: "Текущий баланс"; font.pixelSize: 16; color: cChip }
                            Text { text: studentBalance.toFixed(0) + " ₽"; font.pixelSize: 56; font.bold: true; color: "white" }
                            Text { text: "Лицевой счёт · 004271"; font.pixelSize: 14; color: cChip }
                            Text { text: "Ученик: " + studentName; font.pixelSize: 14; color: cChip }
                        }
                    }
                    Rectangle {
                        width: parent.width; height: 280; radius: 16; color: "white"; border.color: cBorder; border.width: 1
                        Column {
                            anchors.fill: parent; anchors.margins: 20; spacing: 12
                            Text { text: "История операций"; font.pixelSize: 16; font.bold: true; color: cDark }
                            Text {
                                text: studentOrders.length === 0 ? "Пока нет покупок" : "Всего операций: " + studentOrders.length
                                font.pixelSize: 12; color: cMuted
                            }
                            ListView {
                                width: parent.width; height: 200; model: studentOrders; clip: true; spacing: 8
                                delegate: Rectangle {
                                    width: 1000; height: 44; radius: 8; color: "#f8f9fa"; border.color: cBorder; border.width: 1
                                    property var parts: (modelData || "").split("|")
                                    Item {
                                        x: 14; y: 10; width: 972; height: 24
                                        Text { text: "🍽 " + (parts[1] || ""); font.pixelSize: 14; color: cDark; width: 300; font.bold: true }
                                        Text { text: "-" + (parts[2] || "0") + " ₽"; font.pixelSize: 14; color: cRed; x: 320; width: 100; font.bold: true }
                                        Text { text: parts[3] || ""; font.pixelSize: 13; color: cMuted; x: 440; width: 150 }
                                        Rectangle {
                                            x: 620; y: 0; width: 90; height: 24; radius: 12; color: cChip
                                            Text { anchors.centerIn: parent; text: "Покупка"; font.pixelSize: 11; color: cGreen; font.bold: true }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        Rectangle {
            id: stuDateOverlay
            anchors.fill: parent
            color: "#66000000"
            visible: false
            z: 100

            MouseArea {
                anchors.fill: parent
                onClicked: stuDateOverlay.visible = false
            }

            Rectangle {
                anchors.centerIn: parent
                width: 340; height: 420; radius: 16; color: "white"
                border.color: cBorder; border.width: 1

                Column {
                    anchors.fill: parent; anchors.margins: 20; spacing: 16

                    Text {
                        text: "Выберите дату"
                        font.pixelSize: 18; font.bold: true; color: cDark
                        anchors.horizontalCenter: parent.horizontalCenter
                    }

                    DatePicker {
                        id: stuDatePicker
                        initialDate: parseDateDDMMYYYY(selectedDate)
                        onAccepted: {
                            selectedDate = dateStr
                            activeDay = -1
                            updateStudentOrders()
                            updateTodayOrder()
                            stuDateOverlay.visible = false
                        }
                        onRejected: stuDateOverlay.visible = false
                    }
                }
            }
        }
    }

    // ===== ЭКРАН 4: АДМИНИСТРАТОР =====
    Rectangle {
        anchors.fill: parent
        visible: currentScreen === "admin"
        color: "#f5f7f6"

        Rectangle {
            id: sb
            width: 240; anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.left: parent.left
            color: "white"; border.color: cBorder; border.width: 1
            Item {
                anchors.fill: parent; anchors.margins: 18
                Item {
                    id: logoItem; width: parent.width; height: 50
                    Rectangle { width: 42; height: 42; radius: 12; color: cGreen; Text { anchors.centerIn: parent; text: "🍽"; font.pixelSize: 20; color: "white" } }
                    Text { text: "Школьная\nстоловая"; font.pixelSize: 14; font.bold: true; color: cDark; x: 52; y: 8 }
                }
                Text { id: managementLabel; text: "УПРАВЛЕНИЕ"; font.pixelSize: 11; color: cMuted; x: 0; y: logoItem.y + logoItem.height + 16 }
                Item {
                    id: menuItems; x: 0; y: managementLabel.y + managementLabel.height + 12; width: parent.width; height: 280
                    Rectangle {
                        y: 0; width: parent.width; height: 50; radius: 10; color: adminSection === "overview" ? cChip : "transparent"
                        Text { text: "▦"; font.pixelSize: 18; x: 16; y: 16 }
                        Text { text: "Обзор"; font.pixelSize: 15; color: adminSection === "overview" ? cGreen : cDark; font.bold: adminSection === "overview"; x: 46; y: 17 }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: adminSection = "overview" }
                    }
                    Rectangle {
                        y: 58; width: parent.width; height: 50; radius: 10; color: adminSection === "menu" ? cChip : "transparent"
                        Text { text: "📄"; font.pixelSize: 18; x: 16; y: 16 }
                        Text { text: "Меню питания"; font.pixelSize: 15; color: adminSection === "menu" ? cGreen : cDark; font.bold: adminSection === "menu"; x: 46; y: 17 }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: adminSection = "menu" }
                    }
                    Rectangle {
                        y: 116; width: parent.width; height: 50; radius: 10; color: adminSection === "orders" ? cChip : "transparent"
                        Text { text: "🧾"; font.pixelSize: 18; x: 16; y: 16 }
                        Text { text: "Заказы"; font.pixelSize: 15; color: adminSection === "orders" ? cGreen : cDark; font.bold: adminSection === "orders"; x: 46; y: 17 }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: adminSection = "orders" }
                    }
                    Rectangle {
                        y: 174; width: parent.width; height: 50; radius: 10; color: adminSection === "students" ? cChip : "transparent"
                        Text { text: "👥"; font.pixelSize: 18; x: 16; y: 16 }
                        Text { text: "Ученики"; font.pixelSize: 15; color: adminSection === "students" ? cGreen : cDark; font.bold: adminSection === "students"; x: 46; y: 17 }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: adminSection = "students" }
                    }
                    Rectangle {
                        y: 232; width: parent.width; height: 50; radius: 10; color: adminSection === "reports" ? cChip : "transparent"
                        Text { text: "📊"; font.pixelSize: 18; x: 16; y: 16 }
                        Text { text: "Отчёты"; font.pixelSize: 15; color: adminSection === "reports" ? cGreen : cDark; font.bold: adminSection === "reports"; x: 46; y: 17 }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: adminSection = "reports" }
                    }
                }
                Rectangle {
                    anchors.bottom: parent.bottom; width: parent.width; height: 44; radius: 10; color: cChip
                    Text { anchors.centerIn: parent; text: "↩  Сменить роль"; font.pixelSize: 14; color: cGreen; font.bold: true }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: currentScreen = "login" }
                }
            }
        }

        Flickable {
            anchors.left: sb.right; anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.right: parent.right
            contentHeight: contentCol.implicitHeight + 40
            clip: true

            Column {
                id: contentCol
                anchors.left: parent.left; anchors.right: parent.right; anchors.rightMargin: 28; anchors.leftMargin: 28; anchors.top: parent.top; anchors.topMargin: 24
                spacing: 20

                Row {
                    spacing: 16
                    Text { text: "Школа № 42"; font.pixelSize: 16; font.bold: true; color: cDark }
                    Text { text: "Понедельник, 12 мая"; font.pixelSize: 14; color: cMuted }
                    Item { width: 1; height: 1 }
                    Rectangle {
                        width: 260; height: 46; radius: 12; color: "white"; border.color: cBorder; border.width: 1
                        Item {
                            x: 12; y: 0; width: 236; height: 46
                            Column {
                                y: 10; spacing: 2
                                Text { text: "Елена Викторовна"; font.pixelSize: 13; font.bold: true; color: cDark }
                                Text { text: "Администратор столовой"; font.pixelSize: 11; color: cMuted }
                            }
                            Rectangle {
                                x: 170; y: 12; width: 56; height: 24; radius: 12; color: cChip
                                Text { anchors.centerIn: parent; text: "Админ"; font.pixelSize: 11; color: cGreen; font.bold: true }
                            }
                        }
                    }
                }

                Column {
                    width: parent.width; spacing: 20
                    visible: adminSection === "overview"

                    Text { text: "Обзор столовой"; font.pixelSize: 28; font.bold: true; color: cDark }
                    Text { text: "Главное о питании школы — в одном месте."; font.pixelSize: 14; color: cMuted }

                    Row {
                        spacing: 16
                        Rectangle {
                            width: 240; height: 110; radius: 14; color: "white"; border.color: cBorder; border.width: 1
                            Column {
                                anchors.fill: parent; anchors.margins: 16; spacing: 6
                                Text { text: "Блюд в меню"; font.pixelSize: 12; color: cMuted }
                                Text { text: "" + mealModel.rowCount(); font.pixelSize: 30; font.bold: true; color: cDark }
                                Text { text: "актуальное предложение"; font.pixelSize: 11; color: cGreen2 }
                            }
                        }
                        Rectangle {
                            width: 240; height: 110; radius: 14; color: "white"; border.color: cBorder; border.width: 1
                            Column {
                                anchors.fill: parent; anchors.margins: 16; spacing: 6
                                Text { text: "Учеников"; font.pixelSize: 12; color: cMuted }
                                Text { text: "" + dataManager.studentCount(); font.pixelSize: 30; font.bold: true; color: cDark }
                                Text { text: "в системе"; font.pixelSize: 11; color: cGreen2 }
                            }
                        }
                        Rectangle {
                            width: 240; height: 110; radius: 14; color: "white"; border.color: cBorder; border.width: 1
                            Column {
                                anchors.fill: parent; anchors.margins: 16; spacing: 6
                                Text { text: "Заказов"; font.pixelSize: 12; color: cMuted }
                                Text { text: "" + ordersModel.length; font.pixelSize: 30; font.bold: true; color: cDark }
                                Text { text: "всего оформлено"; font.pixelSize: 11; color: cGreen2 }
                            }
                        }
                        Rectangle {
                            width: 240; height: 110; radius: 14; color: "white"; border.color: cBorder; border.width: 1
                            Column {
                                anchors.fill: parent; anchors.margins: 16; spacing: 6
                                Text { text: "Выручка"; font.pixelSize: 12; color: cMuted }
                                Text { text: revenue.toFixed(0) + " ₽"; font.pixelSize: 30; font.bold: true; color: cDark }
                                Text { text: "по отчёту"; font.pixelSize: 11; color: cGreen2 }
                            }
                        }
                    }

                    Rectangle {
                        width: parent.width; height: 280; radius: 16; color: "white"; border.color: cBorder; border.width: 1
                        Column {
                            anchors.fill: parent; anchors.margins: 20; spacing: 12
                            Row {
                                spacing: 10
                                Text { text: "Питание в цифрах"; font.pixelSize: 17; font.bold: true; color: cDark }
                                Text { text: "Выручка по дням, ₽"; font.pixelSize: 12; color: cMuted }
                            }
                            Item {
                                width: parent.width; height: 200
                                Column {
                                    anchors.left: parent.left; anchors.top: parent.top; anchors.bottom: parent.bottom
                                    spacing: 36
                                    visible: chartData.length > 0
                                    Repeater {
                                        model: [chartMax, Math.round(chartMax/2), 0]
                                        Text { text: modelData; font.pixelSize: 10; color: cMuted; width: 40; horizontalAlignment: Text.AlignRight }
                                    }
                                }
                                Row {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.bottom: parent.bottom; anchors.top: parent.top
                                    anchors.topMargin: 10; anchors.bottomMargin: 10
                                    spacing: 16
                                    Repeater {
                                        model: chartData
                                        Item {
                                            width: 70; height: 180
                                            Text {
                                                anchors.horizontalCenter: parent.horizontalCenter
                                                anchors.bottom: barRect.top; anchors.bottomMargin: 4
                                                text: modelData.v
                                                font.pixelSize: 11; color: cMuted
                                            }
                                            Rectangle {
                                                id: barRect
                                                width: 44; radius: 6
                                                color: cGreen
                                                anchors.horizontalCenter: parent.horizontalCenter
                                                anchors.bottom: dateText.top; anchors.bottomMargin: 6
                                                height: 0
                                                property real targetH: chartMax > 0 ? (modelData.v / chartMax) * 130 : 0
                                                Behavior on height { NumberAnimation { duration: 600; easing.type: Easing.OutCubic } }
                                                Timer { interval: 50 + index*100; running: true; repeat: false; onTriggered: parent.height = parent.targetH }
                                            }
                                            Text {
                                                id: dateText
                                                anchors.horizontalCenter: parent.horizontalCenter
                                                anchors.bottom: parent.bottom
                                                text: modelData.d
                                                font.pixelSize: 10; color: cMuted
                                                wrapMode: Text.Wrap; width: 70
                                                horizontalAlignment: Text.AlignHCenter
                                            }
                                        }
                                    }
                                }
                                Text {
                                    visible: chartData.length === 0
                                    anchors.centerIn: parent
                                    text: "Пока нет заказов — диаграмма появится после первых покупок"
                                    font.pixelSize: 14; color: cMuted
                                }
                            }
                        }
                    }

                    Rectangle {
                        width: parent.width; height: 260; radius: 16; color: "white"; border.color: cBorder; border.width: 1
                        Column {
                            anchors.fill: parent; anchors.margins: 20; spacing: 10
                            Text { text: "Последние заказы"; font.pixelSize: 17; font.bold: true; color: cDark }
                            Item {
                                width: parent.width; height: 28
                                Text { text: "Ученик"; font.pixelSize: 12; font.bold: true; color: cMuted; width: 180 }
                                Text { text: "Блюдо"; font.pixelSize: 12; font.bold: true; color: cMuted; x: 180; width: 200 }
                                Text { text: "Сумма"; font.pixelSize: 12; font.bold: true; color: cMuted; x: 380; width: 120 }
                                Text { text: "Дата"; font.pixelSize: 12; font.bold: true; color: cMuted; x: 500; width: 150 }
                                Text { text: "Статус"; font.pixelSize: 12; font.bold: true; color: cMuted; x: 650; width: 120 }
                            }
                            ListView {
                                width: parent.width; height: 170; model: ordersModel; clip: true
                                delegate: Rectangle {
                                    width: parent.width; height: 48; radius: 8; color: "#f8f9fa"; border.color: cBorder; border.width: 1
                                    property var parts: (modelData || "").split("|")
                                    Item {
                                        x: 12; y: 12; width: parent.width - 24; height: 24
                                        Text { text: parts[0] || ""; font.pixelSize: 13; color: cDark; width: 180; elide: Text.ElideRight }
                                        Text { text: parts[1] || ""; font.pixelSize: 13; color: cDark; x: 180; width: 200; elide: Text.ElideRight }
                                        Text { text: (parts[2] || "0") + " ₽"; font.pixelSize: 13; color: cDark; x: 380; width: 120 }
                                        Text { text: parts[3] || ""; font.pixelSize: 13; color: cDark; x: 500; width: 150 }
                                        Text { text: "Выдано"; font.pixelSize: 13; color: cGreen; x: 650; width: 120 }
                                    }
                                }
                            }
                        }
                    }
                }

                Column {
                    width: parent.width; spacing: 16
                    visible: adminSection === "menu"
                    Text { text: "Меню питания"; font.pixelSize: 26; font.bold: true; color: cDark }
                    Rectangle {
                        width: parent.width; height: 360; radius: 16; color: "white"; border.color: cBorder; border.width: 1
                        Column {
                            anchors.fill: parent; anchors.margins: 20; spacing: 12
                            Text { text: "ДОБАВИТЬ БЛЮДО"; font.pixelSize: 12; color: cMuted }
                            Row {
                                spacing: 12
                                TextField { id: aName; placeholderText: "Название блюда"; width: 220; font.pixelSize: 14 }
                                TextField { 
                                    id: aPrice; 
                                    placeholderText: "Цена"; 
                                    width: 130; 
                                    font.pixelSize: 14;
                                    inputMethodHints: Qt.ImhFormattedNumbersOnly
                                }
                                ComboBox { id: aCat; width: 150; font.pixelSize: 14; model: ["Завтрак", "Обед", "Перекус"] }
                                Rectangle {
                                    width: 120; height: 42; radius: 10; color: cGreen
                                    Text { anchors.centerIn: parent; text: "Добавить"; color: "white"; font.bold: true; font.pixelSize: 14 }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { if (aName.text !== "" && aPrice.text !== "") { dataManager.addNewMeal(aName.text, parseFloat(aPrice.text), aCat.currentIndex + 1); aName.text = ""; aPrice.text = "" } } }
                                }
                            }
                            ListView {
                                width: parent.width; height: 220; model: mealModel; clip: true
                                delegate: Rectangle {
                                    width: parent.width; height: 48; radius: 8
                                    color: "#f8f9fa"; border.color: cBorder; border.width: 1
                                    Item {
                                        anchors.fill: parent
                                        anchors.leftMargin: 12; anchors.rightMargin: 12
                                        Text { text: model.name; font.pixelSize: 16; color: cDark; width: 220; y: 12 }
                                        Text { text: model.price + " ₽"; font.pixelSize: 15; color: cMuted; x: 230; width: 90; y: 12 }
                                        Rectangle {
                                            anchors.right: parent.right
                                            anchors.rightMargin: 0
                                            y: 2
                                            width: 80; height: 44; radius: 6; color: cRedBg
                                            Text { anchors.centerIn: parent; text: "Удалить"; color: cRed; font.bold: true; font.pixelSize: 12 }
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { confirmDeleteMealIndex = index } }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                Column {
                    width: parent.width; spacing: 16
                    visible: adminSection === "orders"
                    Text { text: "Заказы"; font.pixelSize: 26; font.bold: true; color: cDark }
                    Rectangle {
                        width: parent.width; height: 400; radius: 16; color: "white"; border.color: cBorder; border.width: 1
                        Column {
                            anchors.fill: parent; anchors.margins: 20; spacing: 12
                            Text { text: "ФИЛЬТР ЗАКАЗОВ"; font.pixelSize: 12; color: cMuted }
                            Row {
                                spacing: 12
                                ComboBox {
                                    id: fStudent
                                    width: 220; font.pixelSize: 14
                                    model: {
                                        var result = ["Все"]
                                        var students = dataManager.getUniqueStudents()
                                        for (var i = 0; i < students.length; i++) result.push(students[i])
                                        return result
                                    }
                                }
                                Rectangle {
                                    width: 180; height: 42; radius: 10; color: "white"; border.color: cBorder; border.width: 1
                                    Text {
                                        anchors.centerIn: parent
                                        text: "📅 " + (adminDateFilter.length ? adminDateFilter : "Выбрать дату")
                                        font.pixelSize: 14; color: cDark
                                    }
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            admDatePicker.initialDate = parseDateDDMMYYYY(adminDateFilter)
                                            admDateOverlay.visible = true
                                        }
                                    }
                                }
                                Rectangle {
                                    width: 130; height: 42; radius: 10; color: cGreen
                                    Text { anchors.centerIn: parent; text: "Сбросить"; color: "white"; font.bold: true; font.pixelSize: 14 }
                                    MouseArea {
                                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            fStudent.currentIndex = 0
                                            adminDateFilter = getTodayFormatted()
                                        }
                                    }
                                }
                            }
                            ListView {
                                id: ordersList
                                width: parent.width; height: 280; clip: true
                                model: {
                                    var student = fStudent.currentText
                                    var date = adminDateFilter
                                    var result = []
                                    for (var i = 0; i < ordersModel.length; i++) {
                                        var parts = ordersModel[i].split("|")
                                        if (parts.length < 4) continue
                                        var matchStudent = (student === "Все") || (parts[0] === student)
                                        var matchDate = (date === "") || (parts[3] === date)
                                        if (matchStudent && matchDate) result.push(ordersModel[i])
                                    }
                                    return result
                                }
                                delegate: Rectangle {
                                    width: 1100; height: 40; color: "transparent"
                                    property var parts: (modelData || "").split("|")
                                    Item {
                                        x: 0; y: 0; width: 1100; height: 40
                                        Text { text: parts[0] || ""; font.pixelSize: 14; color: cDark; width: 200; elide: Text.ElideRight }
                                        Text { text: parts[1] || ""; font.pixelSize: 14; color: cDark; x: 200; width: 220; elide: Text.ElideRight }
                                        Text { text: (parts[2] || "0") + " ₽"; font.pixelSize: 14; color: cDark; x: 420; width: 130 }
                                        Text { text: parts[3] || ""; font.pixelSize: 14; color: cDark; x: 550; width: 180 }
                                    }
                                }
                            }
                        }
                    }
                }

                Column {
                    width: parent.width; spacing: 16
                    visible: adminSection === "students"
                    Text { text: "Ученики"; font.pixelSize: 26; font.bold: true; color: cDark }
                    Rectangle {
                        width: parent.width; height: 420; radius: 16; color: "white"; border.color: cBorder; border.width: 1
                        Column {
                            anchors.fill: parent; anchors.margins: 20; spacing: 12
                            Text { text: "ДОБАВИТЬ УЧЕНИКА"; font.pixelSize: 12; color: cMuted }
                            Row {
                                spacing: 12
                                TextField { id: newStudentName; placeholderText: "ФИО ученика"; width: 240; font.pixelSize: 14 }
                                TextField { id: newStudentBalance; placeholderText: "Баланс"; width: 130; font.pixelSize: 14; inputMethodHints: Qt.ImhFormattedNumbersOnly }
                                Rectangle {
                                    width: 120; height: 42; radius: 10; color: cGreen
                                    Text { anchors.centerIn: parent; text: "Добавить"; color: "white"; font.bold: true; font.pixelSize: 14 }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { if (newStudentName.text !== "") { var bal = parseFloat(newStudentBalance.text) || 0; dataManager.addStudent(newStudentName.text, bal); newStudentName.text = ""; newStudentBalance.text = "" } } }
                                }
                            }
                            ListView {
                                width: parent.width; height: 280; model: studentsModel; clip: true; spacing: 8
                                delegate: Rectangle {
                                    width: parent.width; height: 64; radius: 8; color: "#f8f9fa"; border.color: cBorder; border.width: 1
                                    Item {
                                        x: 12; y: 12; width: parent.width - 24; height: 40
                                        Rectangle { width: 34; height: 34; radius: 17; color: cChip; Text { anchors.centerIn: parent; text: "👤"; font.pixelSize: 16 } }
                                        Column {
                                            x: 44; y: 2; spacing: 2
                                            Text { text: modelData ? modelData.login : ""; font.pixelSize: 15; font.bold: true; color: cDark }
                                            Text { text: "ID: " + (modelData ? modelData.index : ""); font.pixelSize: 11; color: cMuted }
                                        }
                                        Text { text: "Баланс:"; font.pixelSize: 13; color: cMuted; x: 220; y: 6 }
                                        TextField {
                                            id: balField
                                            text: modelData ? ("" + modelData.balance.toFixed(0)) : "0"
                                            x: 290; y: 4; width: 100; height: 34; font.pixelSize: 13; inputMethodHints: Qt.ImhFormattedNumbersOnly
                                        }
                                        Rectangle {
                                            x: 400; y: 4; width: 44; height: 34; radius: 6; color: cGreen
                                            Text { anchors.centerIn: parent; text: "💾"; font.pixelSize: 15 }
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { if (modelData) dataManager.updateStudentBalance(modelData.index, parseFloat(balField.text) || 0) } }
                                        }
                                        // ===== Кнопка "Удалить" привязана к правому краю =====
                                        Rectangle {
                                            anchors.right: parent.right
                                            anchors.rightMargin: 12
                                            y: 4
                                            width: 80; height: 34; radius: 6; color: cRedBg
                                            Text { anchors.centerIn: parent; text: "Удалить"; color: cRed; font.bold: true; font.pixelSize: 12 }
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { if (modelData) dataManager.removeStudent(modelData.index) } }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                Column {
                    width: parent.width; spacing: 16
                    visible: adminSection === "reports"
                    Text { text: "Отчёты и данные"; font.pixelSize: 26; font.bold: true; color: cDark }
                    Rectangle {
                        width: parent.width; height: 220; radius: 16; color: "white"; border.color: cBorder; border.width: 1
                        Column {
                            anchors.fill: parent; anchors.margins: 20; spacing: 14
                            Text { text: "ОТЧЁТЫ"; font.pixelSize: 12; color: cMuted }
                            Row {
                                spacing: 12
                                Rectangle {
                                    width: 150; height: 46; radius: 10; color: cGreen
                                    Text { anchors.centerIn: parent; text: "Выручка"; color: "white"; font.bold: true; font.pixelSize: 14 }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { reportText.text = reportManager.getReport("revenue"); reportOv.visible = true } }
                                }
                                Rectangle {
                                    width: 180; height: 46; radius: 10; color: cGreen
                                    Text { anchors.centerIn: parent; text: "Популярные блюда"; color: "white"; font.bold: true; font.pixelSize: 14 }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { reportText.text = reportManager.getReport("popular"); reportOv.visible = true } }
                                }
                            }
                            Text { id: reportText; text: ""; color: cGreen; font.pixelSize: 14; wrapMode: Text.Wrap }
                        }
                    }
                    Rectangle {
                        width: parent.width; height: 160; radius: 16; color: "white"; border.color: cBorder; border.width: 1
                        Column {
                            anchors.fill: parent; anchors.margins: 20; spacing: 14
                            Text { text: "РЕЗЕРВНЫЕ КОПИИ"; font.pixelSize: 12; color: cMuted }
                            Row {
                                spacing: 12
                                Rectangle {
                                    width: 160; height: 46; radius: 10; color: cChip
                                    Text { anchors.centerIn: parent; text: "Экспорт меню"; color: cGreen; font.bold: true; font.pixelSize: 14 }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: exportDialog.open() }
                                }
                                Rectangle {
                                    width: 160; height: 46; radius: 10; color: cChip
                                    Text { anchors.centerIn: parent; text: "Импорт меню"; color: cGreen; font.bold: true; font.pixelSize: 14 }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: importDialog.open() }
                                }
                            }
                        }
                    }
                }
            }
        }

        Rectangle {
            id: admDateOverlay
            anchors.fill: parent
            color: "#66000000"
            visible: false
            z: 100

            MouseArea {
                anchors.fill: parent
                onClicked: admDateOverlay.visible = false
            }

            Rectangle {
                anchors.centerIn: parent
                width: 340; height: 420; radius: 16; color: "white"
                border.color: cBorder; border.width: 1

                Column {
                    anchors.fill: parent; anchors.margins: 20; spacing: 16

                    Text {
                        text: "Выберите дату"
                        font.pixelSize: 18; font.bold: true; color: cDark
                        anchors.horizontalCenter: parent.horizontalCenter
                    }

                    DatePicker {
                        id: admDatePicker
                        initialDate: parseDateDDMMYYYY(adminDateFilter)
                        onAccepted: {
                            adminDateFilter = dateStr
                            admDateOverlay.visible = false
                        }
                        onRejected: admDateOverlay.visible = false
                    }
                }
            }
        }
    }

    // ===== ДИАЛОГИ =====
    Rectangle {
        id: successOv; anchors.fill: parent; color: "#66000000"; visible: false; z: 10
        Rectangle {
            anchors.centerIn: parent; width: 360; height: 160; radius: 16; color: "white"
            Column {
                anchors.fill: parent; anchors.margins: 22; spacing: 14
                Text { text: "✓ Заказ оформлен"; font.pixelSize: 20; font.bold: true; color: cGreen }
                Text { text: "Баланс: " + studentBalance.toFixed(0) + " ₽"; font.pixelSize: 14; color: cMuted }
                Item { width: 1; height: 1 }
                Rectangle {
                    width: 100; height: 40; radius: 10; color: cGreen; anchors.horizontalCenter: parent.horizontalCenter
                    Text { anchors.centerIn: parent; text: "OK"; color: "white"; font.bold: true; font.pixelSize: 15 }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: successOv.visible = false }
                }
            }
        }
    }
    Rectangle {
        id: errorOv; anchors.fill: parent; color: "#66000000"; visible: false; z: 10
        Rectangle {
            anchors.centerIn: parent; width: 360; height: 150; radius: 16; color: "white"
            Column {
                anchors.fill: parent; anchors.margins: 22; spacing: 14
                Text { text: "⚠ Недостаточно средств"; font.pixelSize: 20; font.bold: true; color: cRed }
                Text { text: "Пополните баланс в разделе «Мой баланс»."; font.pixelSize: 14; color: cMuted }
                Item { width: 1; height: 1 }
                Rectangle {
                    width: 100; height: 40; radius: 10; color: cRed; anchors.horizontalCenter: parent.horizontalCenter
                    Text { anchors.centerIn: parent; text: "OK"; color: "white"; font.bold: true; font.pixelSize: 15 }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: errorOv.visible = false }
                }
            }
        }
    }
    Rectangle {
        id: reportOv; anchors.fill: parent; color: "#66000000"; visible: false; z: 10
        Rectangle {
            anchors.centerIn: parent; width: 400; height: 240; radius: 16; color: "white"
            Column {
                anchors.fill: parent; anchors.margins: 22; spacing: 14
                Text { text: "Отчёт"; font.pixelSize: 20; font.bold: true; color: cDark }
                Text { text: reportText.text; font.pixelSize: 14; color: cMuted; wrapMode: Text.Wrap }
                Item { width: 1; height: 1 }
                Rectangle {
                    width: 100; height: 40; radius: 10; color: cGreen; anchors.horizontalCenter: parent.horizontalCenter
                    Text { anchors.centerIn: parent; text: "OK"; color: "white"; font.bold: true; font.pixelSize: 15 }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: reportOv.visible = false }
                }
            }
        }
    }

    // ===== НОВЫЙ: Подтверждение удаления блюда =====
    Rectangle {
        id: confirmDeleteOv
        anchors.fill: parent
        color: "#66000000"
        visible: confirmDeleteMealIndex !== -1
        z: 100

        MouseArea {
            anchors.fill: parent
            onClicked: confirmDeleteMealIndex = -1
        }

        Rectangle {
            anchors.centerIn: parent
            width: 380; height: 160; radius: 16; color: "white"
            border.color: cBorder; border.width: 1

            Column {
                anchors.fill: parent; anchors.margins: 22; spacing: 14
                Text {
                    text: "Удалить блюдо?"
                    font.pixelSize: 20; font.bold: true; color: cDark
                    anchors.horizontalCenter: parent.horizontalCenter
                }
                Text {
                    text: "Это действие нельзя отменить."
                    font.pixelSize: 13; color: cMuted
                    anchors.horizontalCenter: parent.horizontalCenter
                }
                Item { width: 1; height: 1 }
                Row {
                    spacing: 12
                    anchors.horizontalCenter: parent.horizontalCenter
                    Rectangle {
                        width: 110; height: 40; radius: 10; color: cMuted
                        Text { anchors.centerIn: parent; text: "Отмена"; color: "white"; font.bold: true; font.pixelSize: 14 }
                        MouseArea {
                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                            onClicked: confirmDeleteMealIndex = -1
                        }
                    }
                    Rectangle {
                        width: 110; height: 40; radius: 10; color: cRed
                        Text { anchors.centerIn: parent; text: "Удалить"; color: "white"; font.bold: true; font.pixelSize: 14 }
                        MouseArea {
                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                dataManager.removeMeal(confirmDeleteMealIndex)
                                confirmDeleteMealIndex = -1
                            }
                        }
                    }
                }
            }
        }
    }

    FileDialog { id: exportDialog; title: "Куда сохранить меню?"; selectExisting: false; nameFilters: ["JSON files (*.json)"]; onAccepted: dataManager.exportMenuToFile(exportDialog.fileUrl) }
    FileDialog { id: importDialog; title: "Откуда загрузить меню?"; selectExisting: true; selectMultiple: false; nameFilters: ["JSON files (*.json)"]; onAccepted: dataManager.importMenuFromFile(importDialog.fileUrl) }
}