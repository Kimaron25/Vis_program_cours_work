#ifndef ORDERMANAGER_H
#define ORDERMANAGER_H

#include <QObject>
#include "user.h"
#include "meal.h"

class OrderManager : public QObject
{
    Q_OBJECT
public:
    explicit OrderManager(QObject *parent = nullptr);

    // Метод для покупки
    Q_INVOKABLE bool buyMeal(User *user, Meal *meal);

signals:
    void purchaseSuccess(QString message);
    void purchaseFailed(QString message);
};

#endif // ORDERMANAGER_H
