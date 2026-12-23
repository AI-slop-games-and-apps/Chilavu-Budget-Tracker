#include "StorageService.h"

#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QSaveFile>
#include <QStandardPaths>

#include <array>

namespace chilavu {

namespace {

bool isValidCurrency(const QString &c) {
    return c == QLatin1String("AED") ||
           c == QLatin1String("USD") ||
           c == QLatin1String("EUR") ||
           c == QLatin1String("GBP") ||
           c == QLatin1String("INR");
}

bool isValidCategory(const QString &c) {
    return c == QLatin1String("food") ||
           c == QLatin1String("travel") ||
           c == QLatin1String("others");
}

} // namespace

QVector<Expense> StorageService::createSeedExpenses(const QString &todayDateKey) {
    struct SeedRow {
        int offsetDays;
        const char *name;
        const char *category;
        double amount;
    };

    constexpr std::array<SeedRow, 20> kSeeds = {{
        { 0, "Coffee", "food", 22.0 },
        { 0, "Metro Card", "travel", 35.0 },
        { 0, "Lunch", "food", 58.5 },
        { -1, "Groceries", "food", 124.0 },
        { -1, "Taxi Ride", "travel", 48.0 },
        { -2, "Dinner", "food", 92.0 },
        { -2, "Parking", "travel", 20.0 },
        { -3, "Fuel", "travel", 115.0 },
        { -3, "Breakfast", "food", 34.0 },
        { -4, "Pharmacy", "others", 64.5 },
        { -4, "Coffee", "food", 19.0 },
        { -5, "Shopping", "others", 145.0 },
        { -5, "Lunch", "food", 52.0 },
        { -7, "Groceries", "food", 162.0 },
        { -8, "Salik Toll", "travel", 50.0 },
        { -9, "Mobile Recharge", "others", 85.0 },
        { -10, "Dinner", "food", 118.0 },
        { -12, "Utilities", "others", 210.0 },
        { -14, "Taxi Ride", "travel", 62.0 },
        { -15, "Groceries", "food", 138.0 },
    }};

    const qint64 baseTs = QDateTime::currentMSecsSinceEpoch() - (86400LL * 1000LL * 14LL);
    const QString monthPrefix = todayDateKey.left(7);
    const QString weekStartCutoff = BudgetLogic::addDays(todayDateKey, -6);

    QVector<Expense> items;
    items.reserve(static_cast<qsizetype>(kSeeds.size()));

    for (size_t i = 0; i < kSeeds.size(); ++i) {
        const auto &row = kSeeds[i];
        const QString date = BudgetLogic::addDays(todayDateKey, row.offsetDays);
        if (!date.startsWith(monthPrefix) && date < weekStartCutoff) {
            continue;
        }
        Expense exp;
        exp.id = QStringLiteral("seed-%1").arg(i + 1);
        exp.name = QString::fromLatin1(row.name);
        exp.category = QString::fromLatin1(row.category);
        exp.amount = row.amount;
        exp.date = date;
        exp.createdAt = baseTs + static_cast<qint64>((kSeeds.size() - i) * 60000ULL);
        items.append(std::move(exp));
    }

    return items;
}

PersistedAppState StorageService::createDefaultState(const QString &todayDateKey) {
    PersistedAppState state;
    state.version = 1;
    state.setupCompleted = false;
    state.currency = QStringLiteral("AED");
    state.limits = SpendingLimits{ 150.0, 900.0, 3500.0 };
    state.expenses = createSeedExpenses(todayDateKey);
    return state;
}

QString StorageService::stateFilePath() const {
    QString dirPath = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    if (dirPath.isEmpty()) {
        dirPath = QDir::homePath() + QStringLiteral("/.local/share/chilavu-budget-tracker");
    }
    QDir().mkpath(dirPath);
    return dirPath + QStringLiteral("/chilavu-state-v1.json");
}

PersistedAppState StorageService::loadState(const QString &todayDateKey) const {
    const PersistedAppState fallback = createDefaultState(todayDateKey);
    QFile file(stateFilePath());
    if (!file.exists() || !file.open(QIODevice::ReadOnly)) {
        return fallback;
    }

    const QJsonDocument doc = QJsonDocument::fromJson(file.readAll());
    if (!doc.isObject()) {
        return fallback;
    }

    const QJsonObject root = doc.object();
    PersistedAppState state;
    state.version = 1;
    state.setupCompleted = root.value(QStringLiteral("setupCompleted")).toBool(false);

    const QString cur = root.value(QStringLiteral("currency")).toString(QStringLiteral("AED"));
    state.currency = isValidCurrency(cur) ? cur : QStringLiteral("AED");

    const QJsonObject limObj = root.value(QStringLiteral("limits")).toObject();
    const double daily = limObj.value(QStringLiteral("daily")).toDouble(150.0);
    const double weekly = limObj.value(QStringLiteral("weekly")).toDouble(900.0);
    const double monthly = limObj.value(QStringLiteral("monthly")).toDouble(3500.0);
    state.limits.daily = daily > 0.0 ? daily : 150.0;
    state.limits.weekly = weekly > 0.0 ? weekly : 900.0;
    state.limits.monthly = monthly > 0.0 ? monthly : 3500.0;

    if (root.contains(QStringLiteral("expenses")) && root.value(QStringLiteral("expenses")).isArray()) {
        const QJsonArray arr = root.value(QStringLiteral("expenses")).toArray();
        state.expenses.reserve(arr.size());
        for (const QJsonValue &val : arr) {
            if (!val.isObject()) continue;
            const QJsonObject obj = val.toObject();
            const QString id = obj.value(QStringLiteral("id")).toString();
            const QString name = obj.value(QStringLiteral("name")).toString();
            const QString cat = obj.value(QStringLiteral("category")).toString();
            const double amt = obj.value(QStringLiteral("amount")).toDouble(0.0);
            const QString date = obj.value(QStringLiteral("date")).toString();
            const qint64 created = static_cast<qint64>(obj.value(QStringLiteral("createdAt")).toDouble(0.0));

            if (id.isEmpty() || name.isEmpty() || !isValidCategory(cat) || amt <= 0.0 || date.isEmpty()) {
                continue;
            }
            state.expenses.append(Expense{ id, name, cat, BudgetLogic::roundMoney(amt), date, created });
        }
    } else {
        state.expenses = fallback.expenses;
    }

    return state;
}

bool StorageService::saveState(const PersistedAppState &state) const {
    QJsonObject root;
    root.insert(QStringLiteral("version"), 1);
    root.insert(QStringLiteral("setupCompleted"), state.setupCompleted);
    root.insert(QStringLiteral("currency"), state.currency);

    QJsonObject limObj;
    limObj.insert(QStringLiteral("daily"), state.limits.daily);
    limObj.insert(QStringLiteral("weekly"), state.limits.weekly);
    limObj.insert(QStringLiteral("monthly"), state.limits.monthly);
    root.insert(QStringLiteral("limits"), limObj);

    QJsonArray arr;
    for (const Expense &exp : state.expenses) {
        QJsonObject obj;
        obj.insert(QStringLiteral("id"), exp.id);
        obj.insert(QStringLiteral("name"), exp.name);
        obj.insert(QStringLiteral("category"), exp.category);
        obj.insert(QStringLiteral("amount"), exp.amount);
        obj.insert(QStringLiteral("date"), exp.date);
        obj.insert(QStringLiteral("createdAt"), static_cast<double>(exp.createdAt));
        arr.append(obj);
    }
    root.insert(QStringLiteral("expenses"), arr);

    QSaveFile file(stateFilePath());
    if (!file.open(QIODevice::WriteOnly)) {
        return false;
    }
    file.write(QJsonDocument(root).toJson(QJsonDocument::Compact));
    return file.commit();
}

namespace {

QString resolveExportDirectory() {
    QString dirPath = QStandardPaths::writableLocation(QStandardPaths::DownloadLocation);
    if (dirPath.isEmpty()) {
        dirPath = QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation);
    }
    if (dirPath.isEmpty()) {
        dirPath = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    }
    QDir().mkpath(dirPath);
    return dirPath;
}

} // namespace

QString StorageService::exportCsvToDevice(
    const QVector<Expense> &expenses,
    const QString &currency,
    const QString &todayDateKey) const
{
    const QString dirPath = resolveExportDirectory();
    const QString filePath = dirPath + QStringLiteral("/chilavu-budget-tracker-expenses-%1.csv").arg(todayDateKey);
    QFile file(filePath);
    if (!file.open(QIODevice::WriteOnly | QIODevice::Truncate | QIODevice::Text)) {
        return QString();
    }
    const QByteArray payload = BudgetLogic::exportExpensesCsv(expenses, currency).toUtf8();
    if (file.write(payload) != payload.size()) {
        return QString();
    }
    file.close();
    return filePath;
}

QString StorageService::exportXlsxToDevice(
    const QVector<Expense> &expenses,
    const QString &currency,
    const SpendingLimits &limits,
    const QString &todayDateKey) const
{
    const QString dirPath = resolveExportDirectory();
    const QString filePath = dirPath + QStringLiteral("/chilavu-budget-tracker-expenses-%1.xlsx").arg(todayDateKey);
    QFile file(filePath);
    if (!file.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
        return QString();
    }
    const QByteArray payload = BudgetLogic::exportExpensesXlsx(expenses, currency, limits);
    if (file.write(payload) != payload.size()) {
        return QString();
    }
    file.close();
    return filePath;
}

} // namespace chilavu
