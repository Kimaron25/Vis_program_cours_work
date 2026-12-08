#include "user.h"

User::User(int id, const QString &login, const QString &role, double balance, QObject *parent)
    : QObject(parent), m_id(id), m_login(login), m_role(role), m_balance(balance) {}

int User::id() const { return m_id; }
QString User::login() const { return m_login; }
QString User::role() const { return m_role; }
double User::balance() const { return m_balance; }

void User::setBalance(double balance) {
    if (m_balance != balance) {
        m_balance = balance;
        emit balanceChanged();
    }
}