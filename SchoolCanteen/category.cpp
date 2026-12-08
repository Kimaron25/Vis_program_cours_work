#include "category.h"

Category::Category(int id, const QString &name, QObject *parent)
    : QObject(parent), m_id(id), m_name(name) {}

int Category::id() const { return m_id; }
QString Category::name() const { return m_name; }
