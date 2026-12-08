#include "popularmealsreport.h"
#include <QMap>
#include <QList>
#include <algorithm>

PopularMealsReport::PopularMealsReport(DataManager *dataManager, QObject *parent)
    : IReportStrategy(parent), m_dataManager(dataManager) {}

QString PopularMealsReport::generateReport() {
    QStringList orders = m_dataManager->getOrderHistory();

    QMap<QString, int> count;
    for (const QString &order : orders) {
        QStringList parts = order.split("|");
        if (parts.size() >= 2) {
            count[parts[1]]++;   // parts[1] = название блюда
        }
    }

    if (count.isEmpty()) {
        return "Отчет по популярным блюдам:\nЗаказов пока не было.";
    }

    // Сортировка по убыванию количества
    QList<QPair<QString, int>> items;
    for (auto it = count.begin(); it != count.end(); ++it) {
        items.append({it.key(), it.value()});
    }
    std::sort(items.begin(), items.end(),
              [](const QPair<QString,int> &a, const QPair<QString,int> &b) {
                  return a.second > b.second;
              });

    QString result = "Отчет по популярным блюдам:\n";
    int i = 1;
    for (const auto &item : items) {
        result += QString("%1. %2 — %3 раз(а)\n").arg(i++).arg(item.first).arg(item.second);
    }
    return result;
}