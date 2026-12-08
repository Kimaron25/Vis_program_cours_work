#include "ordermanager.h"

OrderManager::OrderManager(QObject *parent) : QObject(parent) {}

bool OrderManager::buyMeal(User *user, Meal *meal) {
    if (!user || !meal) return false;

    if (user->balance() >= meal->price()) {
        user->setBalance(user->balance() - meal->price());
        emit purchaseSuccess("Куплено: " + meal->name());
        return true;
    } else {
        emit purchaseFailed("Недостаточно средств!");
        return false;
    }
}
