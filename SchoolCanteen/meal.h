#ifndef MEAL_H
#define MEAL_H

#include <QObject>
#include <QString>

class Meal : public QObject
{
    Q_OBJECT
    Q_PROPERTY(int id READ id CONSTANT)
    Q_PROPERTY(QString name READ name CONSTANT)
    Q_PROPERTY(double price READ price CONSTANT)
    Q_PROPERTY(int categoryId READ categoryId CONSTANT)

public:
    explicit Meal(int id, const QString &name, double price, int categoryId, QObject *parent = nullptr);

    int id() const;
    QString name() const;
    double price() const;
    int categoryId() const;

private:
    int m_id;
    QString m_name;
    double m_price;
    int m_categoryId;
};

#endif // MEAL_H
