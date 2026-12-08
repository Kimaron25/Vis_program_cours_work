#ifndef USER_H
#define USER_H

#include <QObject>
#include <QString>

class User : public QObject
{
    Q_OBJECT
    Q_PROPERTY(int id READ id CONSTANT)
    Q_PROPERTY(QString login READ login CONSTANT)
    Q_PROPERTY(QString role READ role CONSTANT)
    Q_PROPERTY(double balance READ balance WRITE setBalance NOTIFY balanceChanged)

public:
    explicit User(int id, const QString &login, const QString &role, double balance, QObject *parent = nullptr);

    int id() const;
    QString login() const;
    QString role() const;
    double balance() const;

    void setBalance(double balance);

signals:
    void balanceChanged();

private:
    int m_id;
    QString m_login;
    QString m_role;
    double m_balance;
};

#endif // USER_H