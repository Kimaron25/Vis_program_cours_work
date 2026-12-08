#include "meal.h"

Meal::Meal(int id, const QString &name, double price, int categoryId, QObject *parent)
    : QObject(parent), m_id(id), m_name(name), m_price(price), m_categoryId(categoryId) {}

int Meal::id() const { return m_id; }
QString Meal::name() const { return m_name; }
double Meal::price() const { return m_price; }
int Meal::categoryId() const { return m_categoryId; }
