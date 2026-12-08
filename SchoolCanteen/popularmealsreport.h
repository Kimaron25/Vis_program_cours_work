#ifndef POPULARMEALSREPORT_H
#define POPULARMEALSREPORT_H

#include "ireportstrategy.h"
#include "datamanager.h"
#include <QMap>

class PopularMealsReport : public IReportStrategy
{
public:
    explicit PopularMealsReport(DataManager *dataManager, QObject *parent = nullptr);
    QString generateReport() override;

private:
    DataManager *m_dataManager;
};

#endif // POPULARMEALSREPORT_H