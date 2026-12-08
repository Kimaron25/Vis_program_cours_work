#ifndef IREPORTSTRATEGY_H
#define IREPORTSTRATEGY_H

#include <QObject>
#include <QString>

class IReportStrategy : public QObject
{
    Q_OBJECT

public:
    explicit IReportStrategy(QObject *parent = nullptr); // ← Только объявление!
    virtual ~IReportStrategy() = default;

    virtual QString generateReport() = 0;
};

#endif // IREPORTSTRATEGY_H
