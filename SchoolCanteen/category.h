#ifndef CATEGORY_H
#define CATEGORY_H

#include <QObject>
#include <QString>

class Category : public QObject
{
    Q_OBJECT
    Q_PROPERTY(int id READ id CONSTANT)
    Q_PROPERTY(QString name READ name CONSTANT)

public:
    explicit Category(int id, const QString &name, QObject *parent = nullptr);

    int id() const;
    QString name() const;

private:
    int m_id;
    QString m_name;
};

#endif // CATEGORY_H
