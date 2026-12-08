#include "categorymodel.h"

CategoryModel::CategoryModel(QObject *parent) : QAbstractListModel(parent) {}

int CategoryModel::rowCount(const QModelIndex &parent) const {
    if (parent.isValid()) return 0;
    return m_categories.size();
}

QVariant CategoryModel::data(const QModelIndex &index, int role) const {
    if (!index.isValid() || index.row() >= m_categories.size()) return QVariant();

    Category *cat = m_categories.at(index.row());
    if (role == Qt::DisplayRole) return cat->name();
    if (role == Qt::UserRole) return cat->id();
    return QVariant();
}

QHash<int, QByteArray> CategoryModel::roleNames() const {
    QHash<int, QByteArray> roles;
    roles[Qt::DisplayRole] = "name";
    roles[Qt::UserRole] = "id";
    return roles;
}

void CategoryModel::addCategory(Category *category) {
    beginInsertRows(QModelIndex(), rowCount(), rowCount());
    m_categories.append(category);
    endInsertRows();
}
