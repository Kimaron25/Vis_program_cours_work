#ifndef MEALMODEL_H
#define MEALMODEL_H

#include <QAbstractListModel>
#include <QList>
#include "meal.h"

class MealModel : public QAbstractListModel
{
    Q_OBJECT

public:
    explicit MealModel(QObject *parent = nullptr);

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    void addMeal(Meal *meal);
    void removeMeal(int index);
    void clearModel();

private:
    QList<Meal*> m_meals;
};

#endif // MEALMODEL_H
