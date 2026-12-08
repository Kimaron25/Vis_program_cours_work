#ifndef CATEGORYMODEL_H
#define CATEGORYMODEL_H

#include <QAbstractListModel>
#include <QList>
#include "category.h"

class CategoryModel : public QAbstractListModel
{
    Q_OBJECT

public:
    explicit CategoryModel(QObject *parent = nullptr);

    // Обязательные методы модели
    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    // Метод для добавления категорий
    void addCategory(Category *category);

private:
    QList<Category*> m_categories;
};

#endif // CATEGORYMODEL_H
