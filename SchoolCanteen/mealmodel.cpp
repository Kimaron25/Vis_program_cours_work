#include "mealmodel.h"

MealModel::MealModel(QObject *parent) : QAbstractListModel(parent) {}

int MealModel::rowCount(const QModelIndex &parent) const {
    if (parent.isValid()) return 0;
    return m_meals.size();
}

QVariant MealModel::data(const QModelIndex &index, int role) const {
    if (!index.isValid() || index.row() >= m_meals.size()) return QVariant();

    Meal *meal = m_meals.at(index.row());
    if (role == Qt::DisplayRole) return meal->name();
    if (role == Qt::UserRole) return meal->price(); // Цена
    if (role == Qt::UserRole + 1) return meal->id();
    if (role == Qt::UserRole + 2) return meal->categoryId(); // ← ДОБАВЛЕНО
    return QVariant();
}

QHash<int, QByteArray> MealModel::roleNames() const {
    QHash<int, QByteArray> roles;
    roles[Qt::DisplayRole] = "name";
    roles[Qt::UserRole] = "price";
    roles[Qt::UserRole + 1] = "id";
    roles[Qt::UserRole + 2] = "categoryId"; // ← ДОБАВЛЕНО
    return roles;
}

void MealModel::addMeal(Meal *meal) {
    beginInsertRows(QModelIndex(), rowCount(), rowCount());
    m_meals.append(meal);
    endInsertRows();
}

void MealModel::removeMeal(int index) {
    beginRemoveRows(QModelIndex(), index, index);
    m_meals.removeAt(index);
    endRemoveRows();
}

void MealModel::clearModel() {
    beginResetModel();
    m_meals.clear();
    endResetModel();
}
