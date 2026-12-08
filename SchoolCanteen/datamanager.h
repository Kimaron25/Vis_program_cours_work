#ifndef DATAMANAGER_H
#define DATAMANAGER_H

#include <QObject>
#include <QList>
#include <QString>
#include <QStringList>
#include <QUrl>
#include <QJsonObject>
#include <QJsonArray>
#include <QFile>
#include <QJsonDocument>
#include <QDir>
#include <QStandardPaths>

#include "user.h"
#include "meal.h"
#include "category.h"
#include "categorymodel.h"
#include "mealmodel.h"
#include <QVariantList>
#include <QVariantMap>

class DataManager : public QObject
{
    Q_OBJECT

public:
    explicit DataManager(QObject *parent = nullptr);

    void loadData();
    Q_INVOKABLE void saveData();

    QList<User*> users() const;
    QList<Meal*> meals() const;
    QList<Category*> categories() const;

    CategoryModel* categoryModel() const;
    MealModel* mealModel() const;
    User* currentUser() const;

    void addUser(User *user);
    void addMeal(Meal *meal);

    Q_INVOKABLE void addNewMeal(const QString &name, double price, int categoryId);
    Q_INVOKABLE void removeMeal(int index);

    void addOrderToHistory(const QString &orderInfo);
    Q_INVOKABLE QStringList getOrderHistory() const;
    Q_INVOKABLE double calculateTotalRevenue() const;

    Q_INVOKABLE bool exportMenuToFile(const QUrl &fileUrl);
    Q_INVOKABLE bool importMenuFromFile(const QUrl &fileUrl);

    Q_INVOKABLE void setCurrentUser(int index);
    Q_INVOKABLE int studentCount() const;
    Q_INVOKABLE User* getStudent(int index) const;
    Q_INVOKABLE QVariantList studentList() const;

    Q_INVOKABLE void addStudent(const QString &login, double balance);
    Q_INVOKABLE void removeStudent(int index);
    Q_INVOKABLE void updateStudentBalance(int index, double newBalance);

    Q_INVOKABLE QStringList getFilteredOrders(const QString &student, const QString &date);
    Q_INVOKABLE QStringList getUniqueStudents();
    Q_INVOKABLE QStringList getUniqueDates();
    Q_INVOKABLE QString currentUserLogin() const;
    Q_INVOKABLE double currentUserBalance() const;
    Q_INVOKABLE QVariantList mealList() const;
    Q_INVOKABLE int currentUserIndex() const;

    Q_INVOKABLE bool buyMeal(int mealIndex, int userIndex, const QString &date);
    Q_INVOKABLE QVariantList getMealsSorted(const QString &sortBy);
    QList<User*> students() const;

signals:
    void currentUserChanged();
    void studentsChanged();
    void ordersChanged();

private:
    QList<User*> m_users;
    QList<Meal*> m_meals;
    QList<Category*> m_categories;
    CategoryModel *m_categoryModel;
    MealModel *m_mealModel;
    User *m_currentUser;
    QStringList m_orderHistory;
    QString m_dataPath;
    int m_currentUserIndex = 0;
};

#endif // DATAMANAGER_H