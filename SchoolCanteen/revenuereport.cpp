#include "revenuereport.h"

RevenueReport::RevenueReport(DataManager *dataManager, QObject *parent)
    : IReportStrategy(parent), m_dataManager(dataManager) {}

QString RevenueReport::generateReport() {
    double revenue = m_dataManager->calculateTotalRevenue();
    int orderCount = m_dataManager->getOrderHistory().size();
    return QString("Отчет по выручке:\nВсего заработано: %1 ₽\nКоличество заказов: %2")
            .arg(revenue, 0, 'f', 0)
            .arg(orderCount);
}