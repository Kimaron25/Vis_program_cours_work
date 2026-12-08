#include "reportmanager.h"
#include "revenuereport.h"
#include "popularmealsreport.h"

ReportManager::ReportManager(DataManager *dataManager, QObject *parent)
    : QObject(parent), m_strategy(nullptr), m_dataManager(dataManager) {}

QString ReportManager::getReport(const QString &type) {
    delete m_strategy;
    if (type == "revenue") {
        m_strategy = new RevenueReport(m_dataManager, this);
    } else if (type == "popular") {
        m_strategy = new PopularMealsReport(m_dataManager, this);  // ← было: PopularMealsReport(this)
    } else {
        return "Неизвестный тип отчета";
    }
    return m_strategy->generateReport();
}