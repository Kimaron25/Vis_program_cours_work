QT += quick widgets

SOURCES += \
        category.cpp \
        categorymodel.cpp \
        datamanager.cpp \
        ireportstrategy.cpp \
        main.cpp \
        meal.cpp \
        mealmodel.cpp \
        ordermanager.cpp \
        popularmealsreport.cpp \
        reportmanager.cpp \
        revenuereport.cpp \
        user.cpp

RESOURCES += qml.qrc

QML_IMPORT_PATH =
QML_DESIGNER_IMPORT_PATH =

qnx: target.path = /tmp/$${TARGET}/bin
else: unix:!android: target.path = /opt/$${TARGET}/bin
!isEmpty(target.path): INSTALLS += target

HEADERS += \
    category.h \
    categorymodel.h \
    datamanager.h \
    ireportstrategy.h \
    meal.h \
    mealmodel.h \
    ordermanager.h \
    popularmealsreport.h \
    reportmanager.h \
    revenuereport.h \
    user.h
