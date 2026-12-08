#include "datamanager.h"
#include <QDir>
#include <QFile>
#include <QJsonDocument>
#include <QJsonArray>
#include <QJsonObject>
#include <QDebug>
#include <QDate>
#include <QSet>

DataManager::DataManager(QObject *parent) : QObject(parent) {
    m_dataPath = QDir::currentPath() + "/data.json";
    m_categoryModel = new CategoryModel(this);
    m_mealModel = new MealModel(this);
    m_currentUser = nullptr;
    m_currentUserIndex = 0;
}

void DataManager::loadData() {
    QString path = QDir::currentPath() + "/data.json";
    QFile file(path);

    if (file.open(QIODevice::ReadOnly)) {
        QByteArray data = file.readAll();
        file.close();

        QJsonDocument doc = QJsonDocument::fromJson(data);
        QJsonObject root = doc.object();

        // Загружаем категории
        QJsonArray categoriesArray = root["categories"].toArray();
        if (categoriesArray.isEmpty()) {
            // Если категорий нет в файле, создаём по умолчанию
            Category *cat1 = new Category(1, "Завтрак");
            Category *cat2 = new Category(2, "Обед");
            Category *cat3 = new Category(3, "Перекус");
            m_categories.append(cat1); m_categories.append(cat2); m_categories.append(cat3);
            m_categoryModel->addCategory(cat1);
            m_categoryModel->addCategory(cat2);
            m_categoryModel->addCategory(cat3);
        } else {
            for (const QJsonValue &val : categoriesArray) {
                QJsonObject c = val.toObject();
                Category *cat = new Category(c["id"].toInt(), c["name"].toString());
                m_categories.append(cat);
                m_categoryModel->addCategory(cat);
            }
        }

        // Загружаем пользователей
        QSet<int> loadedIds;
        QJsonArray usersArray = root["users"].toArray();
        for (const QJsonValue &val : usersArray) {
            QJsonObject u = val.toObject();
            int id = u["id"].toInt();
            QString login = u["login"].toString();
            if (loadedIds.contains(id)) continue;
            if (login.isEmpty()) continue;
            bool exists = false;
            for (User *existing : m_users) {
                if (existing->login() == login) { exists = true; break; }
            }
            if (exists) continue;
            User *user = new User(id, login, u["role"].toString(), u["balance"].toDouble());
            m_users.append(user);
            loadedIds.insert(id);
        }
        if (!m_users.isEmpty()) {
            m_currentUser = m_users.first();
            m_currentUserIndex = 0;
        }

        // Загружаем блюда
        QSet<int> loadedMealIds;
        QJsonArray mealsArray = root["meals"].toArray();
        for (const QJsonValue &val : mealsArray) {
            QJsonObject m = val.toObject();
            int id = m["id"].toInt();
            if (loadedMealIds.contains(id)) continue;
            Meal *meal = new Meal(id, m["name"].toString(), m["price"].toDouble(), m["categoryId"].toInt());
            m_meals.append(meal);
            m_mealModel->addMeal(meal);
            loadedMealIds.insert(id);
        }

        // ЗАГРУЖАЕМ ЗАКАЗЫ
        m_orderHistory.clear();
        QJsonArray ordersArray = root["orders"].toArray();
        for (const QJsonValue &val : ordersArray) {
            m_orderHistory.append(val.toString());
        }
        emit ordersChanged();

    } else {
        // Файл не существует — создаём данные по умолчанию
        Category *cat1 = new Category(1, "Завтрак");
        Category *cat2 = new Category(2, "Обед");
        Category *cat3 = new Category(3, "Перекус");
        m_categories.append(cat1); m_categories.append(cat2); m_categories.append(cat3);
        m_categoryModel->addCategory(cat1);
        m_categoryModel->addCategory(cat2);
        m_categoryModel->addCategory(cat3);

        Meal *m1 = new Meal(1, "Каша", 50.0, 1);
        Meal *m2 = new Meal(2, "Суп", 70.0, 2);
        Meal *m3 = new Meal(3, "Булочка", 30.0, 3);
        m_meals.append(m1); m_meals.append(m2); m_meals.append(m3);
        m_mealModel->addMeal(m1);
        m_mealModel->addMeal(m2);
        m_mealModel->addMeal(m3);

        m_users.append(new User(1, "Александр Смирнов", "student", 1500.0));
        m_users.append(new User(2, "Мария Иванова", "student", 800.0));
        m_users.append(new User(3, "Дмитрий Петров", "student", 500.0));
        m_users.append(new User(4, "Елена Сидорова", "student", 1500.0));
        m_users.append(new User(5, "Иван Козлов", "student", 300.0));
        m_currentUser = m_users.first();
        m_currentUserIndex = 0;
    }
}

void DataManager::saveData() {
    QJsonObject root;
    if (m_currentUser)
        root["balance"] = m_currentUser->balance();

    // ✅ Сохраняем категории
    QJsonArray categoriesArray;
    for (Category *cat : m_categories) {
        QJsonObject c;
        c["id"] = cat->id();
        c["name"] = cat->name();
        categoriesArray.append(c);
    }
    root["categories"] = categoriesArray;

    QJsonArray usersArray;
    for (User *u : m_users) {
        QJsonObject j;
        j["id"] = u->id();
        j["login"] = u->login();
        j["role"] = u->role();
        j["balance"] = u->balance();
        usersArray.append(j);
    }
    root["users"] = usersArray;

    QJsonArray mealsArray;
    for (Meal *meal : m_meals) {
        QJsonObject m;
        m["id"] = meal->id();
        m["name"] = meal->name();
        m["price"] = meal->price();
        m["categoryId"] = meal->categoryId();
        mealsArray.append(m);
    }
    root["meals"] = mealsArray;

    QJsonArray ordersArray;
    for (const QString &o : m_orderHistory) ordersArray.append(o);
    root["orders"] = ordersArray;

    QJsonDocument doc(root);
    QFile file(QDir::currentPath() + "/data.json");
    if (file.open(QIODevice::WriteOnly)) {
        file.write(doc.toJson());
        file.close();
    }
}

QList<User*> DataManager::users() const { return m_users; }
QList<Meal*> DataManager::meals() const { return m_meals; }
QList<Category*> DataManager::categories() const { return m_categories; }
QList<User*> DataManager::students() const { return m_users; }

void DataManager::addUser(User *user) { m_users.append(user); }
void DataManager::addMeal(Meal *meal) { m_meals.append(meal); }

CategoryModel* DataManager::categoryModel() const { return m_categoryModel; }
MealModel* DataManager::mealModel() const { return m_mealModel; }
User* DataManager::currentUser() const { return m_currentUser; }

void DataManager::addNewMeal(const QString &name, double price, int categoryId) {
    int newId = m_meals.size() + 1;
    Meal *newMeal = new Meal(newId, name, price, categoryId);
    m_meals.append(newMeal);
    m_mealModel->addMeal(newMeal);
}

void DataManager::removeMeal(int index) {
    if (index < 0 || index >= m_meals.size()) return;
    Meal *mealToRemove = m_meals.takeAt(index);
    m_mealModel->removeMeal(index);
    delete mealToRemove;
}

void DataManager::addOrderToHistory(const QString &orderInfo) {
    m_orderHistory.append(orderInfo);
    emit ordersChanged();
}

QStringList DataManager::getOrderHistory() const {
    return m_orderHistory;
}

double DataManager::calculateTotalRevenue() const {
    double sum = 0;
    for (const QString &order : m_orderHistory) {
        QStringList parts = order.split("|");
        if (parts.size() >= 3) {
            bool ok;
            double price = parts[2].toDouble(&ok);
            if (ok) sum += price;
        }
    }
    return sum;
}

bool DataManager::exportMenuToFile(const QUrl &fileUrl) {
    QString path = fileUrl.toLocalFile();
    if (!path.endsWith(".json", Qt::CaseInsensitive)) path += ".json";
    QFile file(path);
    if (!file.open(QIODevice::WriteOnly)) return false;
    QJsonArray mealsArray;
    for (Meal *meal : m_meals) {
        QJsonObject m;
        m["id"] = meal->id();
        m["name"] = meal->name();
        m["price"] = meal->price();
        m["categoryId"] = meal->categoryId();
        mealsArray.append(m);
    }
    QJsonDocument doc(mealsArray);
    file.write(doc.toJson());
    file.close();
    return true;
}

bool DataManager::importMenuFromFile(const QUrl &fileUrl) {
    QString path = fileUrl.toLocalFile();
    if (!path.endsWith(".json", Qt::CaseInsensitive)) path += ".json";
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly)) return false;
    QByteArray data = file.readAll();
    file.close();
    QJsonDocument doc = QJsonDocument::fromJson(data);
    if (!doc.isArray()) return false;
    m_meals.clear();
    m_mealModel->clearModel();
    QJsonArray mealsArray = doc.array();
    for (const QJsonValue &val : mealsArray) {
        QJsonObject m = val.toObject();
        Meal *meal = new Meal(m["id"].toInt(), m["name"].toString(), m["price"].toDouble(), m["categoryId"].toInt());
        m_meals.append(meal);
        m_mealModel->addMeal(meal);
    }
    return true;
}

QStringList DataManager::getFilteredOrders(const QString &student, const QString &date) {
    QStringList result;
    for (const QString &order : m_orderHistory) {
        QStringList parts = order.split("|");
        if (parts.size() < 4) continue;
        bool matchStudent = student.isEmpty() || student == "Все" || parts[0] == student;
        bool matchDate = date.isEmpty() || date == "Все" || parts[3] == date;
        if (matchStudent && matchDate) result.append(order);
    }
    return result;
}

QStringList DataManager::getUniqueStudents() {
    QSet<QString> unique;
    for (User *u : m_users) {
        if (!u->login().isEmpty()) unique.insert(u->login());
    }
    return unique.values();
}

QStringList DataManager::getUniqueDates() {
    QSet<QString> unique;
    for (const QString &order : m_orderHistory) {
        QStringList parts = order.split("|");
        if (parts.size() >= 4) unique.insert(parts[3]);
    }
    return unique.values();
}

void DataManager::setCurrentUser(int index) {
    if (index >= 0 && index < m_users.size()) {
        m_currentUser = m_users[index];
        m_currentUserIndex = index;
        emit currentUserChanged();
    }
}

int DataManager::studentCount() const { return m_users.size(); }

User* DataManager::getStudent(int index) const {
    if (index >= 0 && index < m_users.size()) return m_users[index];
    return nullptr;
}

QVariantList DataManager::studentList() const {
    QVariantList list;
    for (int i = 0; i < m_users.size(); ++i) {
        QVariantMap map;
        map["index"] = i;
        map["login"] = m_users[i]->login();
        map["balance"] = m_users[i]->balance();
        list.append(map);
    }
    return list;
}

void DataManager::addStudent(const QString &login, double balance) {
    if (login.trimmed().isEmpty()) return;
    int newId = m_users.size() + 1;
    User *newUser = new User(newId, login.trimmed(), "student", balance);
    m_users.append(newUser);
    emit studentsChanged();
    saveData();
}

void DataManager::removeStudent(int index) {
    if (index < 0 || index >= m_users.size()) return;
    User *toRemove = m_users.takeAt(index);
    if (m_currentUser == toRemove) {
        m_currentUser = m_users.isEmpty() ? nullptr : m_users.first();
        m_currentUserIndex = 0;
        emit currentUserChanged();
    }
    delete toRemove;
    emit studentsChanged();
    saveData();
}

void DataManager::updateStudentBalance(int index, double newBalance) {
    if (index < 0 || index >= m_users.size()) return;
    m_users[index]->setBalance(newBalance);
    if (m_users[index] == m_currentUser) emit currentUserChanged();
    emit studentsChanged();
    saveData();
}

QString DataManager::currentUserLogin() const {
    return m_currentUser ? m_currentUser->login() : QString();
}

double DataManager::currentUserBalance() const {
    return m_currentUser ? m_currentUser->balance() : 0.0;
}

int DataManager::currentUserIndex() const {
    return m_currentUserIndex;
}

QVariantList DataManager::mealList() const {
    QVariantList list;
    for (int i = 0; i < m_meals.size(); ++i) {
        QVariantMap m;
        m["index"] = i;
        m["name"] = m_meals[i]->name();
        m["price"] = m_meals[i]->price();
        m["categoryId"] = m_meals[i]->categoryId();
        list.append(m);
    }
    return list;
}

bool DataManager::buyMeal(int mealIndex, int userIndex, const QString &date) {
    if (mealIndex < 0 || mealIndex >= m_meals.size()) return false;
    if (userIndex < 0 || userIndex >= m_users.size()) return false;

    User *user = m_users[userIndex];
    Meal *meal = m_meals[mealIndex];

    if (user->balance() < meal->price()) return false;

    user->setBalance(user->balance() - meal->price());

    QString orderInfo = QString("%1|%2|%3|%4")
        .arg(user->login())
        .arg(meal->name())
        .arg(meal->price())
        .arg(date);
    addOrderToHistory(orderInfo);

    emit currentUserChanged();
    emit studentsChanged();
    saveData();
    return true;
}

QVariantList DataManager::getMealsSorted(const QString &sortBy) {
    QList<Meal*> sorted = m_meals;
    if (sortBy == "price_asc")
        std::sort(sorted.begin(), sorted.end(), [](Meal*a, Meal*b){ return a->price() < b->price(); });
    else if (sortBy == "price_desc")
        std::sort(sorted.begin(), sorted.end(), [](Meal*a, Meal*b){ return a->price() > b->price(); });
    else if (sortBy == "name")
        std::sort(sorted.begin(), sorted.end(), [](Meal*a, Meal*b){ return a->name() < b->name(); });
    
    QVariantList list;
    for (int i = 0; i < sorted.size(); ++i) {
        QVariantMap m;
        m["index"] = m_meals.indexOf(sorted[i]);  // оригинальный индекс
        m["name"] = sorted[i]->name();
        m["price"] = sorted[i]->price();
        m["categoryId"] = sorted[i]->categoryId();
        list.append(m);
    }
    return list;
}