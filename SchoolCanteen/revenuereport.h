#ifndef REVENUEREPORT_H
#define REVENUEREPORT_H

#include "ireportstrategy.h"
#include "datamanager.h"

class RevenueReport : public IReportStrategy
{
public:
    explicit RevenueReport(DataManager *dataManager, QObject *parent = nullptr);
    QString generateReport() override;

private:
    DataManager *m_dataManager;
};

#endif // REVENUEREPORT_H
