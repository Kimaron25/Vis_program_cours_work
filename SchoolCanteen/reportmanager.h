#ifndef REPORTMANAGER_H
#define REPORTMANAGER_H

#include <QObject>
#include "ireportstrategy.h"
#include "datamanager.h"

class ReportManager : public QObject
{
    Q_OBJECT
public:
    explicit ReportManager(DataManager *dataManager, QObject *parent = nullptr); // ← Должен принимать DataManager*

    Q_INVOKABLE QString getReport(const QString &type);

private:
    IReportStrategy *m_strategy;
    DataManager *m_dataManager;
};

#endif // REPORTMANAGER_H
